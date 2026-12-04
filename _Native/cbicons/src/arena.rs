use crate::canvas::Canvas;
use miniz_oxide::deflate::core::{CompressorOxide, TDEFLFlush, compress_to_output, create_comp_flags_from_zip_params};
use std::path::PathBuf;
use std::time::Instant;

pub struct Tex {
    mips: Vec<(usize, usize, Vec<[u8; 4]>)>,
}

impl Tex {
    fn from_canvas(c: &Canvas) -> Tex {
        let mut mips = vec![(c.w.max(1) as usize, c.h.max(1) as usize, if c.px.is_empty() { vec![[0, 0, 0, 0]] } else { c.px.clone() })];
        loop {
            let (w, h, px) = mips.last().unwrap();
            if *w < 2 || *h < 2 {
                break;
            }
            let (nw, nh) = (w / 2, h / 2);
            let mut out = Vec::with_capacity(nw * nh);
            for y in 0..nh {
                for x in 0..nw {
                    let mut acc = [0u32; 4];
                    for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                        let p = px[(y * 2 + dy) * w + x * 2 + dx];
                        let a = p[3] as u32;
                        acc[0] += p[0] as u32 * a;
                        acc[1] += p[1] as u32 * a;
                        acc[2] += p[2] as u32 * a;
                        acc[3] += a;
                    }
                    let a = acc[3].max(1);
                    out.push([(acc[0] / a) as u8, (acc[1] / a) as u8, (acc[2] / a) as u8, (acc[3] / 4) as u8]);
                }
            }
            mips.push((nw, nh, out));
        }
        Tex { mips }
    }

    #[inline]
    fn sample(&self, u: f32, v: f32, level: usize) -> [u8; 4] {
        let (w, h, px) = &self.mips[level.min(self.mips.len() - 1)];
        let fu = u - u.floor();
        let fv = v - v.floor();
        let x = ((fu * *w as f32) as usize).min(w - 1);
        let y = (((1.0 - fv) * *h as f32) as usize).min(h - 1);
        px[y * w + x]
    }

    fn size(&self) -> (f32, f32) {
        (self.mips[0].0 as f32, self.mips[0].1 as f32)
    }
}

#[derive(Clone, Copy)]
struct Vtx {
    p: [f32; 3],
    uv: [f32; 2],
}

#[derive(Clone, Copy)]
struct Tri {
    v: [Vtx; 3],
    tex: usize,
    shade: f32,
    n: [f32; 3],
    cutout: bool,
    side: Option<[f32; 2]>,
}

struct Bill {
    tex: usize,
    x: f32,
    y: f32,
    scale: f32,
}

struct Sky {
    tex: usize,
    rep: f32,
    lo: f32,
    hi: f32,
}

#[derive(Default)]
pub struct Build {
    palette: Vec<Option<Tex>>,
    rows: Vec<(usize, Vec<usize>, Vec<f32>)>,
    bills: Vec<Bill>,
    skies: Vec<Sky>,
}

fn fl(t: &str) -> Result<f32, String> {
    t.trim().parse::<f32>().map_err(|_| format!("bad number '{}'", t))
}

fn ix(t: &str) -> Result<usize, String> {
    t.trim().parse::<f64>().map(|v| v.max(0.0) as usize).map_err(|_| format!("bad index '{}'", t))
}

const TO_LIGHT: [f32; 3] = [-0.72, -0.38, 0.58];
const AMBIENT: f32 = 0.55;
const OUTER_GROUND: f32 = 14.0;
const RIM_SLOPE_REACH: f32 = 3.0;
const RIM_SLOPE_RISE: f32 = 1.35;

fn vnoise(t: f32, seed: i64, period: f32) -> f32 {
    let per = period.round().max(1.0) as i64;
    let i = t.floor() as i64;
    let f = t - t.floor();
    let u = f * f * (3.0 - 2.0 * f);
    let a = hash(i.rem_euclid(per), seed);
    let b = hash((i + 1).rem_euclid(per), seed);
    a + (b - a) * u
}

fn shade_for(n: [f32; 3]) -> f32 {
    let l = (TO_LIGHT[0] * TO_LIGHT[0] + TO_LIGHT[1] * TO_LIGHT[1] + TO_LIGHT[2] * TO_LIGHT[2]).sqrt();
    let d = (n[0] * TO_LIGHT[0] + n[1] * TO_LIGHT[1] + n[2] * TO_LIGHT[2]) / l;
    let floor = TO_LIGHT[2] / l;
    (AMBIENT + (1.0 - AMBIENT) * d.max(0.0) / floor).min(1.3)
}

fn hash(i: i64, j: i64) -> f32 {
    let mut h = (i as u64).wrapping_mul(0x9E37_79B9_7F4A_7C15) ^ (j as u64).wrapping_mul(0xC2B2_AE3D_27D4_EB4F);
    h ^= h >> 31;
    h = h.wrapping_mul(0xBF58_476D_1CE4_E5B9);
    h ^= h >> 29;
    (h & 0xFFFF) as f32 / 65535.0
}

fn quad(out: &mut Vec<Tri>, p: [[f32; 3]; 4], uv: [[f32; 2]; 4], tex: usize, n: [f32; 3]) {
    let s = shade_for(n);
    let v = |k: usize| Vtx { p: p[k], uv: uv[k] };
    out.push(Tri { v: [v(0), v(1), v(2)], tex, shade: s, n, cutout: false, side: None });
    out.push(Tri { v: [v(0), v(2), v(3)], tex, shade: s, n, cutout: false, side: None });
}

fn mark_side(out: &mut [Tri], from: usize, n: [f32; 3]) {
    for t in &mut out[from..] {
        t.side = Some([n[0], n[1]]);
    }
}

pub struct Params {
    pub w: usize,
    pub h: usize,
    pub frames: usize,
    pub delay: f32,
    pub yaw0: f32,
    pub span: f32,
    pub pitch: f32,
    pub dist: f32,
    pub fov: f32,
    pub tile_px: f32,
    pub wall: usize,
    pub rim: usize,
    pub rim_h: f32,
    pub level_h: f32,
    pub fog: f32,
    pub look_z: f32,
}

impl Build {
    pub fn op(&mut self, f: &[&str], load: &mut dyn FnMut(&str, &str, u32, u32) -> Result<Canvas, String>, full_path: &dyn Fn(&str) -> PathBuf) -> Result<Option<String>, String> {
        let need = |n: usize| -> Result<(), String> { if f.len() < n { Err(format!("short op '{}'", f.join("\t"))) } else { Ok(()) } };
        match f[0] {
            "AP" => {
                need(6)?;
                let k = ix(f[1])?;
                let c = load(f[2], f[3], ix(f[4])? as u32, ix(f[5])? as u32)?;
                if self.palette.len() <= k {
                    self.palette.resize_with(k + 1, || None);
                }
                self.palette[k] = Some(Tex::from_canvas(&c));
                Ok(None)
            }
            "AR" => {
                need(4)?;
                let y = ix(f[1])?;
                let ks = f[2].split_whitespace().map(ix).collect::<Result<Vec<_>, _>>()?;
                let hs = f[3].split_whitespace().map(fl).collect::<Result<Vec<_>, _>>()?;
                self.rows.push((y, ks, hs));
                Ok(None)
            }
            "AB" => {
                need(5)?;
                self.bills.push(Bill { tex: ix(f[1])?, x: fl(f[2])?, y: fl(f[3])?, scale: fl(f[4])? });
                Ok(None)
            }
            "AS" => {
                need(5)?;
                self.skies.push(Sky { tex: ix(f[1])?, rep: fl(f[2])?, lo: fl(f[3])?.to_radians(), hi: fl(f[4])?.to_radians() });
                Ok(None)
            }
            "A3D" => {
                need(17)?;
                let p = Params {
                    w: ix(f[2])?.clamp(16, 2048),
                    h: ix(f[3])?.clamp(16, 2048),
                    frames: ix(f[4])?.clamp(1, 128),
                    delay: fl(f[5])?,
                    yaw0: fl(f[6])?.to_radians(),
                    span: fl(f[7])?.to_radians(),
                    pitch: fl(f[8])?.clamp(5.0, 89.0).to_radians(),
                    dist: fl(f[9])?.max(1.0),
                    fov: fl(f[10])?.clamp(10.0, 120.0).to_radians(),
                    tile_px: fl(f[11])?.max(1.0),
                    wall: ix(f[12])?,
                    rim: ix(f[13])?,
                    rim_h: fl(f[14])?,
                    level_h: fl(f[15])?,
                    fog: fl(f[16])?.clamp(0.0, 1.0),
                    look_z: if f.len() > 17 { fl(f[17])? } else { 0.0 },
                };
                let out = full_path(f[1]);
                self.render(&p, &out).map(Some)
            }
            _ => Err(format!("unknown arena op '{}'", f[0])),
        }
    }

    fn tex(&self, k: usize) -> Option<&Tex> {
        self.palette.get(k).and_then(|t| t.as_ref())
    }

    fn geometry(&self, p: &Params) -> (Vec<Tri>, usize, usize, Vec<f32>) {
        let pw = self.rows.iter().map(|r| r.1.len()).max().unwrap_or(0);
        let ph = self.rows.iter().map(|r| r.0 + 1).max().unwrap_or(0);
        let mut ks = vec![usize::MAX; pw * ph];
        let mut hs = vec![0.0f32; pw * ph];
        for (y, k, h) in &self.rows {
            for x in 0..k.len().min(pw) {
                ks[y * pw + x] = k[x];
                hs[y * pw + x] = h.get(x).copied().unwrap_or(0.0) * p.level_h;
            }
        }
        let mut tris = Vec::new();
        for y in 0..ph {
            for x in 0..pw {
                let k = ks[y * pw + x];
                if k == usize::MAX || self.tex(k).is_none() {
                    continue;
                }
                let z = hs[y * pw + x];
                let (x0, y0, x1, y1) = (x as f32, y as f32, x as f32 + 1.0, y as f32 + 1.0);
                quad(&mut tris, [[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]], [[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], k, [0.0, 0.0, 1.0]);
                let nb = [(0i64, -1i64, [0.0f32, -1.0, 0.0]), (0, 1, [0.0, 1.0, 0.0]), (-1, 0, [-1.0, 0.0, 0.0]), (1, 0, [1.0, 0.0, 0.0])];
                for (dx, dy, n) in nb {
                    let (nx, ny) = (x as i64 + dx, y as i64 + dy);
                    let hn = if nx < 0 || ny < 0 || nx >= pw as i64 || ny >= ph as i64 { 0.0 } else { hs[ny as usize * pw + nx as usize] };
                    if hn >= z || self.tex(p.wall).is_none() {
                        continue;
                    }
                    let (a, b) = match (dx, dy) {
                        (0, -1) => ([x0, y0], [x1, y0]),
                        (0, 1) => ([x1, y1], [x0, y1]),
                        (-1, 0) => ([x0, y1], [x0, y0]),
                        _ => ([x1, y0], [x1, y1]),
                    };
                    let (v0, v1) = (hn / p.level_h, z / p.level_h);
                    quad(&mut tris, [[a[0], a[1], hn], [b[0], b[1], hn], [b[0], b[1], z], [a[0], a[1], z]], [[0.0, v0], [1.0, v0], [1.0, v1], [0.0, v1]], p.wall, n);
                }
            }
        }
        if self.tex(p.rim).is_some() && p.rim_h > 0.0 {
            let (fw, fh) = (pw as f32, ph as f32);
            let mut loop_pts: Vec<([f32; 2], [f32; 3])> = Vec::new();
            for i in 0..pw {
                loop_pts.push(([i as f32, 0.0], [0.0, 1.0, 0.0]));
            }
            for j in 0..ph {
                loop_pts.push(([fw, j as f32], [-1.0, 0.0, 0.0]));
            }
            for i in (1..=pw).rev() {
                loop_pts.push(([i as f32, fh], [0.0, -1.0, 0.0]));
            }
            for j in (1..=ph).rev() {
                loop_pts.push(([0.0, j as f32], [1.0, 0.0, 0.0]));
            }
            let m = loop_pts.len();
            let ridge = |k: usize| -> f32 { p.rim_h * (0.55 + 0.7 * vnoise(k as f32 / 2.7, 7, m as f32 / 2.7) + 0.3 * vnoise(k as f32 / 0.9, 13, m as f32 / 0.9)) };
            let tops: Vec<f32> = (0..m).map(ridge).collect();
            for k in 0..m {
                let (a, n) = loop_pts[k];
                let b = loop_pts[(k + 1) % m].0;
                let (ta, tb) = (tops[k], tops[(k + 1) % m]);
                let first = tris.len();
                quad(&mut tris, [[a[0], a[1], 0.0], [b[0], b[1], 0.0], [b[0], b[1], tb], [a[0], a[1], ta]], [[0.0, 0.0], [1.0, 0.0], [1.0, tb / p.level_h], [0.0, ta / p.level_h]], p.rim, n);
                let out = RIM_SLOPE_REACH;
                let pa = [a[0] - n[0] * out, a[1] - n[1] * out, ta * RIM_SLOPE_RISE];
                let pb = [b[0] - n[0] * out, b[1] - n[1] * out, tb * RIM_SLOPE_RISE];
                let e1 = [b[0] - a[0], b[1] - a[1], tb - ta];
                let e2 = [pa[0] - a[0], pa[1] - a[1], pa[2] - ta];
                let mut sn = norm(cross(e1, e2));
                if dot(sn, [n[0], n[1], 0.0]) < 0.0 {
                    sn = [-sn[0], -sn[1], -sn[2]];
                }
                quad(&mut tris, [[a[0], a[1], ta], [b[0], b[1], tb], pb, pa], [[0.0, 0.0], [1.0, 0.0], [1.0, out], [0.0, out]], p.rim, sn);
                mark_side(&mut tris, first, n);
            }
        }
        let reach = OUTER_GROUND;
        for x in 0..pw {
            let (ks_s, ks_n) = (ks[x], ks[(ph - 1) * pw + x]);
            let xf = x as f32;
            if ks_s != usize::MAX {
                quad(&mut tris, [[xf, -reach, 0.0], [xf + 1.0, -reach, 0.0], [xf + 1.0, 0.0, 0.0], [xf, 0.0, 0.0]], [[0.0, 0.0], [1.0, 0.0], [1.0, reach], [0.0, reach]], ks_s, [0.0, 0.0, 1.0]);
            }
            if ks_n != usize::MAX {
                quad(&mut tris, [[xf, ph as f32, 0.0], [xf + 1.0, ph as f32, 0.0], [xf + 1.0, ph as f32 + reach, 0.0], [xf, ph as f32 + reach, 0.0]], [[0.0, 0.0], [1.0, 0.0], [1.0, reach], [0.0, reach]], ks_n, [0.0, 0.0, 1.0]);
            }
        }
        for y in 0..ph {
            let (kw, ke) = (ks[y * pw], ks[y * pw + pw - 1]);
            let y0 = y as f32 - if y == 0 { reach } else { 0.0 };
            let y1 = y as f32 + 1.0 + if y == ph - 1 { reach } else { 0.0 };
            if kw != usize::MAX {
                quad(&mut tris, [[-reach, y0, 0.0], [0.0, y0, 0.0], [0.0, y1, 0.0], [-reach, y1, 0.0]], [[0.0, 0.0], [reach, 0.0], [reach, y1 - y0], [0.0, y1 - y0]], kw, [0.0, 0.0, 1.0]);
            }
            if ke != usize::MAX {
                quad(&mut tris, [[pw as f32, y0, 0.0], [pw as f32 + reach, y0, 0.0], [pw as f32 + reach, y1, 0.0], [pw as f32, y1, 0.0]], [[0.0, 0.0], [reach, 0.0], [reach, y1 - y0], [0.0, y1 - y0]], ke, [0.0, 0.0, 1.0]);
            }
        }
        (tris, pw, ph, hs)
    }

    fn render(&self, p: &Params, out: &PathBuf) -> Result<String, String> {
        let t_all = Instant::now();
        let (world, pw, ph, hs) = self.geometry(p);
        if pw == 0 || ph == 0 {
            return Err("arena patch is empty".to_string());
        }
        let t_geo = t_all.elapsed().as_secs_f64() * 1000.0;
        let center = [pw as f32 / 2.0, ph as f32 / 2.0, p.look_z];
        let bills: Vec<(usize, [f32; 3], f32, f32)> = self
            .bills
            .iter()
            .filter_map(|b| {
                let t = self.tex(b.tex)?;
                let (tw, th) = t.size();
                let (cx, cy) = (b.x.floor().max(0.0) as usize, b.y.floor().max(0.0) as usize);
                let z = if cx < pw && cy < ph { hs[cy * pw + cx] } else { 0.0 };
                Some((b.tex, [b.x, b.y, z], tw / p.tile_px * b.scale, th / p.tile_px * b.scale))
            })
            .collect();
        let n = p.frames;
        let threads = std::thread::available_parallelism().map(|v| v.get()).unwrap_or(4).max(1);
        let ft = threads.min(n);
        let mut frames: Vec<Option<(Vec<u8>, f64)>> = (0..n).map(|_| None).collect();
        let t_r = Instant::now();
        std::thread::scope(|s| {
            let mut start = 0usize;
            for ch in frames.chunks_mut(n.div_ceil(ft)) {
                let base = start;
                start += ch.len();
                let world = &world;
                let bills = &bills;
                s.spawn(move || {
                    for (k, slot) in ch.iter_mut().enumerate() {
                        let i = base + k;
                        let t = if n > 1 { i as f32 / n as f32 } else { 0.0 };
                        let yaw = p.yaw0 + p.span * t;
                        let t0 = Instant::now();
                        let img = self.frame(p, world, bills, center, yaw);
                        *slot = Some((img, t0.elapsed().as_secs_f64() * 1000.0));
                    }
                });
            }
        });
        let raster_wall = t_r.elapsed().as_secs_f64() * 1000.0;
        let per: Vec<f64> = frames.iter().map(|f| f.as_ref().map(|x| x.1).unwrap_or(0.0)).collect();
        let t_e = Instant::now();
        let cols = (n as f64).sqrt().ceil() as usize;
        let rows = n.div_ceil(cols);
        let (sw, sh) = (cols * p.w, rows * p.h);
        let mut sheet = vec![0u8; sw * sh * 4];
        for (i, f) in frames.iter().enumerate() {
            if let Some((img, _)) = f {
                let (cx, cy) = (i % cols, i / cols);
                for y in 0..p.h {
                    let dst = ((cy * p.h + y) * sw + cx * p.w) * 4;
                    sheet[dst..dst + p.w * 4].copy_from_slice(&img[y * p.w * 4..(y + 1) * p.w * 4]);
                }
            }
        }
        let delays = vec![format!("{}", p.delay); n].join(",");
        let desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\nstate = \"orbit\"\n\tdirs = 1\n\tframes = {}\n\tdelay = {}\n# END DMI\n", p.w, p.h, n, delays);
        let bytes = encode_png_parallel(sw, sh, &sheet, &desc, threads);
        let encode_ms = t_e.elapsed().as_secs_f64() * 1000.0;
        let t_w = Instant::now();
        if let Some(parent) = out.parent() {
            let _ = std::fs::create_dir_all(parent);
        }
        std::fs::write(out, &bytes).map_err(|e| format!("cannot write '{}': {}", out.display(), e))?;
        let write_ms = t_w.elapsed().as_secs_f64() * 1000.0;
        let avg = per.iter().sum::<f64>() / n as f64;
        let max = per.iter().cloned().fold(0.0, f64::max);
        Ok(format!(
            "frames={} w={} h={} patch={}x{} tris={} bills={} threads={} geo_ms={:.2} frame_ms_avg={:.2} frame_ms_max={:.2} raster_wall_ms={:.2} encode_ms={:.2} write_ms={:.2} total_ms={:.2} bytes={}",
            n,
            p.w,
            p.h,
            pw,
            ph,
            world.len(),
            bills.len(),
            threads,
            t_geo,
            avg,
            max,
            raster_wall,
            encode_ms,
            write_ms,
            t_all.elapsed().as_secs_f64() * 1000.0,
            bytes.len()
        ))
    }

    fn frame(&self, p: &Params, world: &[Tri], bills: &[(usize, [f32; 3], f32, f32)], center: [f32; 3], yaw: f32) -> Vec<u8> {
        let (w, h) = (p.w, p.h);
        let cp = p.pitch.cos();
        let eye = [center[0] - p.dist * yaw.sin() * cp, center[1] - p.dist * yaw.cos() * cp, center[2] + p.dist * p.pitch.sin()];
        let fwd = norm([center[0] - eye[0], center[1] - eye[1], center[2] - eye[2]]);
        let right = norm(cross(fwd, [0.0, 0.0, 1.0]));
        let up = cross(right, fwd);
        let focal = (w as f32 / 2.0) / (p.fov / 2.0).tan();
        let cam = Cam { eye, fwd, right, up, focal, cx: w as f32 / 2.0, cy: h as f32 / 2.0, near: 0.05 };
        let mut color = vec![[0u8; 4]; w * h];
        let mut depth = vec![0.0f32; w * h];
        for t in world {
            let to_eye = [eye[0] - t.v[0].p[0], eye[1] - t.v[0].p[1], eye[2] - t.v[0].p[2]];
            if dot(t.n, to_eye) <= 0.0 {
                continue;
            }
            if let Some(sd) = t.side {
                if sd[0] * to_eye[0] + sd[1] * to_eye[1] < 0.0 {
                    continue;
                }
            }
            self.raster(&cam, t, &mut color, &mut depth, w, h, p.fog, p.dist);
        }
        let rh = norm([right[0], right[1], 0.0]);
        for (k, b, bw, bh) in bills {
            let (x0, y0) = (b[0] - rh[0] * bw / 2.0, b[1] - rh[1] * bw / 2.0);
            let (x1, y1) = (b[0] + rh[0] * bw / 2.0, b[1] + rh[1] * bw / 2.0);
            let face = norm([-rh[1], rh[0], 0.0]);
            let n = if dot(face, [eye[0] - b[0], eye[1] - b[1], 0.0]) >= 0.0 { face } else { [-face[0], -face[1], 0.0] };
            let pts = [[x0, y0, b[2]], [x1, y1, b[2]], [x1, y1, b[2] + bh], [x0, y0, b[2] + bh]];
            let uv = [[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]];
            for idx in [[0usize, 1, 2], [0, 2, 3]] {
                let tri = Tri { v: [Vtx { p: pts[idx[0]], uv: uv[idx[0]] }, Vtx { p: pts[idx[1]], uv: uv[idx[1]] }, Vtx { p: pts[idx[2]], uv: uv[idx[2]] }], tex: *k, shade: 1.0, n, cutout: true, side: None };
                self.raster(&cam, &tri, &mut color, &mut depth, w, h, 0.0, p.dist);
            }
        }
        let mut out = vec![0u8; w * h * 4];
        for y in 0..h {
            for x in 0..w {
                let i = y * w + x;
                let c = if depth[i] > 0.0 { color[i] } else { self.sky_at(&cam, x as f32 + 0.5, y as f32 + 0.5) };
                out[i * 4..i * 4 + 4].copy_from_slice(&[c[0], c[1], c[2], 255]);
            }
        }
        out
    }

    fn sky_at(&self, c: &Cam, sx: f32, sy: f32) -> [u8; 4] {
        let xn = (sx - c.cx) / c.focal;
        let yn = -(sy - c.cy) / c.focal;
        let d = norm([c.fwd[0] + c.right[0] * xn + c.up[0] * yn, c.fwd[1] + c.right[1] * xn + c.up[1] * yn, c.fwd[2] + c.right[2] * xn + c.up[2] * yn]);
        let az = d[0].atan2(d[1]);
        let el = d[2].clamp(-1.0, 1.0).asin();
        let mut acc = [18.0f32, 16.0, 26.0];
        for (li, s) in self.skies.iter().enumerate() {
            let Some(t) = self.tex(s.tex) else { continue };
            let mut v = (el - s.lo) / (s.hi - s.lo).max(1e-4);
            if li == 0 && v < 0.0 {
                v = 0.0005;
            }
            if v < 0.0 {
                continue;
            }
            let px = t.sample(az / std::f32::consts::TAU * s.rep, v.min(0.9995), 0);
            blend(&mut acc, px);
        }
        [acc[0] as u8, acc[1] as u8, acc[2] as u8, 255]
    }

    fn raster(&self, c: &Cam, t: &Tri, color: &mut [[u8; 4]], depth: &mut [f32], w: usize, h: usize, fog: f32, dist: f32) {
        let Some(tex) = self.tex(t.tex) else { return };
        let mut poly: Vec<([f32; 3], [f32; 2])> = t.v.iter().map(|v| (to_cam(c, v.p), v.uv)).collect();
        if poly.iter().any(|q| q.0[2] < c.near) {
            poly = clip_near(&poly, c.near);
            if poly.len() < 3 {
                return;
            }
        }
        let scr: Vec<(f32, f32, f32, f32, f32)> = poly
            .iter()
            .map(|(q, uv)| {
                let iz = 1.0 / q[2];
                (c.cx + q[0] * c.focal * iz, c.cy - q[1] * c.focal * iz, iz, uv[0] * iz, uv[1] * iz)
            })
            .collect();
        let (tw, th) = tex.size();
        for k in 1..scr.len() - 1 {
            let (a, b, d) = (scr[0], scr[k], scr[k + 1]);
            let area = (b.0 - a.0) * (d.1 - a.1) - (d.0 - a.0) * (b.1 - a.1);
            if area.abs() < 1e-6 {
                continue;
            }
            let (ua, ub, ud) = (poly[0].1, poly[k].1, poly[k + 1].1);
            let uv_area = ((ub[0] - ua[0]) * (ud[1] - ua[1]) - (ud[0] - ua[0]) * (ub[1] - ua[1])).abs() * tw * th;
            let lod = (0.5 * (uv_area / area.abs()).max(1e-6).log2()).max(0.0);
            let level = (lod + 0.25) as usize;
            let minx = a.0.min(b.0).min(d.0).floor().max(0.0) as i32;
            let maxx = a.0.max(b.0).max(d.0).ceil().min(w as f32 - 1.0) as i32;
            let miny = a.1.min(b.1).min(d.1).floor().max(0.0) as i32;
            let maxy = a.1.max(b.1).max(d.1).ceil().min(h as f32 - 1.0) as i32;
            if minx > maxx || miny > maxy {
                continue;
            }
            let inv = 1.0 / area;
            for py in miny..=maxy {
                let fy = py as f32 + 0.5;
                for px in minx..=maxx {
                    let fx = px as f32 + 0.5;
                    let w0 = ((b.0 - fx) * (d.1 - fy) - (d.0 - fx) * (b.1 - fy)) * inv;
                    let w1 = ((d.0 - fx) * (a.1 - fy) - (a.0 - fx) * (d.1 - fy)) * inv;
                    let w2 = 1.0 - w0 - w1;
                    if w0 < -1e-5 || w1 < -1e-5 || w2 < -1e-5 {
                        continue;
                    }
                    let iz = w0 * a.2 + w1 * b.2 + w2 * d.2;
                    let i = py as usize * w + px as usize;
                    if iz <= depth[i] {
                        continue;
                    }
                    let u = (w0 * a.3 + w1 * b.3 + w2 * d.3) / iz;
                    let v = (w0 * a.4 + w1 * b.4 + w2 * d.4) / iz;
                    let s = if t.cutout { tex.sample(u.clamp(0.0, 0.9999), v.clamp(0.0, 0.9999), 0) } else { tex.sample(u, v, level) };
                    if t.cutout && s[3] < 128 {
                        continue;
                    }
                    let mut k = t.shade;
                    let mut f = 0.0;
                    if fog > 0.0 {
                        f = ((1.0 / iz - dist * 0.6) / (dist * 1.6)).clamp(0.0, 1.0) * fog;
                    }
                    k *= 1.0 - f;
                    let fc = 70.0 * f;
                    color[i] = [(s[0] as f32 * k + fc).min(255.0) as u8, (s[1] as f32 * k + fc).min(255.0) as u8, (s[2] as f32 * k + fc * 1.25).min(255.0) as u8, 255];
                    depth[i] = iz;
                }
            }
        }
    }
}

struct Cam {
    eye: [f32; 3],
    fwd: [f32; 3],
    right: [f32; 3],
    up: [f32; 3],
    focal: f32,
    cx: f32,
    cy: f32,
    near: f32,
}

#[inline]
fn blend(acc: &mut [f32; 3], s: [u8; 4]) {
    let a = s[3] as f32 / 255.0;
    for i in 0..3 {
        acc[i] = acc[i] * (1.0 - a) + s[i] as f32 * a;
    }
}

#[inline]
fn to_cam(c: &Cam, p: [f32; 3]) -> [f32; 3] {
    let d = [p[0] - c.eye[0], p[1] - c.eye[1], p[2] - c.eye[2]];
    [dot(d, c.right), dot(d, c.up), dot(d, c.fwd)]
}

fn clip_near(poly: &[([f32; 3], [f32; 2])], near: f32) -> Vec<([f32; 3], [f32; 2])> {
    let mut out = Vec::with_capacity(poly.len() + 2);
    for i in 0..poly.len() {
        let (a, b) = (poly[i], poly[(i + 1) % poly.len()]);
        let (ain, bin) = (a.0[2] >= near, b.0[2] >= near);
        if ain {
            out.push(a);
        }
        if ain != bin {
            let t = (near - a.0[2]) / (b.0[2] - a.0[2]);
            let lerp = |x: f32, y: f32| x + (y - x) * t;
            out.push(([lerp(a.0[0], b.0[0]), lerp(a.0[1], b.0[1]), near], [lerp(a.1[0], b.1[0]), lerp(a.1[1], b.1[1])]));
        }
    }
    out
}

#[inline]
fn dot(a: [f32; 3], b: [f32; 3]) -> f32 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

#[inline]
fn cross(a: [f32; 3], b: [f32; 3]) -> [f32; 3] {
    [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
}

#[inline]
fn norm(a: [f32; 3]) -> [f32; 3] {
    let l = dot(a, a).sqrt().max(1e-9);
    [a[0] / l, a[1] / l, a[2] / l]
}

fn crc_table() -> [u32; 256] {
    let mut t = [0u32; 256];
    for (n, e) in t.iter_mut().enumerate() {
        let mut c = n as u32;
        for _ in 0..8 {
            c = if c & 1 != 0 { 0xedb8_8320 ^ (c >> 1) } else { c >> 1 };
        }
        *e = c;
    }
    t
}

fn png_chunk(out: &mut Vec<u8>, t: &[u32; 256], kind: &[u8; 4], data: &[u8]) {
    out.extend_from_slice(&(data.len() as u32).to_be_bytes());
    let mut c = 0xffff_ffffu32;
    for &b in kind.iter().chain(data.iter()) {
        c = t[((c ^ b as u32) & 0xff) as usize] ^ (c >> 8);
    }
    out.extend_from_slice(kind);
    out.extend_from_slice(data);
    out.extend_from_slice(&(!c).to_be_bytes());
}

fn adler32(data: &[u8]) -> u32 {
    let (mut a, mut b) = (1u32, 0u32);
    for block in data.chunks(5552) {
        for &x in block {
            a += x as u32;
            b += a;
        }
        a %= 65521;
        b %= 65521;
    }
    (b << 16) | a
}

fn adler32_combine(a1: u32, a2: u32, len2: u64) -> u32 {
    const BASE: u64 = 65521;
    let rem = len2 % BASE;
    let mut s1 = (a1 & 0xffff) as u64;
    let mut s2 = (rem * s1) % BASE;
    s1 += (a2 & 0xffff) as u64 + BASE - 1;
    s2 += ((a1 >> 16) & 0xffff) as u64 + ((a2 >> 16) & 0xffff) as u64 + BASE - rem;
    if s1 >= BASE {
        s1 -= BASE;
    }
    if s1 >= BASE {
        s1 -= BASE;
    }
    if s2 >= BASE << 1 {
        s2 -= BASE << 1;
    }
    if s2 >= BASE {
        s2 -= BASE;
    }
    (s1 | (s2 << 16)) as u32
}

pub fn encode_png_parallel(w: usize, h: usize, rgba: &[u8], desc: &str, threads: usize) -> Vec<u8> {
    let stride = w * 4;
    let rows_per = h.div_ceil(threads.max(1)).max(32);
    let bands: Vec<(usize, usize)> = (0..h).step_by(rows_per).map(|y0| (y0, (y0 + rows_per).min(h))).collect();
    let last = bands.len() - 1;
    let mut parts: Vec<(Vec<u8>, u32, u64)> = (0..bands.len()).map(|_| (Vec::new(), 1, 0)).collect();
    std::thread::scope(|s| {
        for (bi, slot) in parts.iter_mut().enumerate() {
            let (y0, y1) = bands[bi];
            s.spawn(move || {
                let mut raw = Vec::with_capacity((stride + 1) * (y1 - y0));
                for y in y0..y1 {
                    let row = &rgba[y * stride..(y + 1) * stride];
                    raw.push(1);
                    raw.extend_from_slice(&row[..4.min(stride)]);
                    for i in 4..stride {
                        raw.push(row[i].wrapping_sub(row[i - 4]));
                    }
                }
                let mut comp = CompressorOxide::new(create_comp_flags_from_zip_params(1, -15, 0));
                let mut out = Vec::with_capacity(raw.len() / 3);
                let flush = if bi == last { TDEFLFlush::Finish } else { TDEFLFlush::Sync };
                compress_to_output(&mut comp, &raw, flush, |b: &[u8]| {
                    out.extend_from_slice(b);
                    true
                });
                *slot = (out, adler32(&raw), raw.len() as u64);
            });
        }
    });
    let mut z = vec![0x78u8, 0x01];
    let mut ad = 1u32;
    for (k, (data, a, len)) in parts.iter().enumerate() {
        z.extend_from_slice(data);
        ad = if k == 0 { *a } else { adler32_combine(ad, *a, *len) };
    }
    z.extend_from_slice(&ad.to_be_bytes());
    let t = crc_table();
    let mut out = Vec::with_capacity(z.len() + 1024);
    out.extend_from_slice(b"\x89PNG\r\n\x1a\n");
    let mut ihdr = Vec::new();
    ihdr.extend_from_slice(&(w as u32).to_be_bytes());
    ihdr.extend_from_slice(&(h as u32).to_be_bytes());
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]);
    png_chunk(&mut out, &t, b"IHDR", &ihdr);
    let mut zt = b"Description\0\0".to_vec();
    zt.extend_from_slice(&miniz_oxide::deflate::compress_to_vec_zlib(desc.as_bytes(), 6));
    png_chunk(&mut out, &t, b"zTXt", &zt);
    for piece in z.chunks(1 << 20) {
        png_chunk(&mut out, &t, b"IDAT", piece);
    }
    png_chunk(&mut out, &t, b"IEND", &[]);
    out
}
