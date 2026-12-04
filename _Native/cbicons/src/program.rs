use crate::canvas::{Canvas, Mode, parse_color};
use crate::dmi::{self, Dmi};
use std::collections::HashMap;
use std::path::Path;

pub struct Face {
    pub layers: Vec<Option<Canvas>>,
    pub teeth: [i32; 32],
}

pub struct Cached<T> {
    pub item: Option<T>,
    pub bytes: usize,
    pub used: u64,
}

pub struct Lru<T> {
    pub map: HashMap<String, Cached<T>>,
    pub bytes: usize,
    pub cap: usize,
    pub clock: u64,
}

impl<T> Default for Lru<T> {
    fn default() -> Self {
        Lru { map: HashMap::new(), bytes: 0, cap: 0, clock: 0 }
    }
}

impl<T> Lru<T> {
    fn touch(&mut self, key: &str) -> bool {
        self.clock += 1;
        let c = self.clock;
        match self.map.get_mut(key) {
            Some(e) => {
                e.used = c;
                true
            }
            None => false,
        }
    }

    fn insert(&mut self, key: &str, item: Option<T>, bytes: usize) {
        self.clock += 1;
        while self.bytes + bytes > self.cap && !self.map.is_empty() {
            let oldest = self.map.iter().min_by_key(|(_, e)| e.used).map(|(k, _)| k.clone());
            match oldest {
                Some(k) => {
                    if let Some(e) = self.map.remove(&k) {
                        self.bytes -= e.bytes;
                    }
                }
                None => break,
            }
        }
        self.bytes += bytes;
        self.map.insert(key.to_string(), Cached { item, bytes, used: self.clock });
    }

    fn get(&self, key: &str) -> Option<&T> {
        self.map.get(key).and_then(|e| e.item.as_ref())
    }
}

pub struct Mask {
    pub w: i32,
    pub h: i32,
    pub alpha: Vec<u8>,
}

pub const SOURCE_CAP: usize = 160 * 1024 * 1024;
pub const MASK_CAP: usize = 96 * 1024 * 1024;
pub const CELL_CAP: usize = 32768;

#[derive(Default)]
pub struct Store {
    pub base: Option<std::path::PathBuf>,
    pub sources: Lru<Dmi>,
    pub masks: Lru<Mask>,
    pub cells: HashMap<(String, i32, i32), Vec<u8>>,
    pub faces: HashMap<String, Face>,
    pub pending: Vec<(String, Canvas)>,
}

const PNG_SIGNATURE: [u8; 8] = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];

pub fn png_dims(bytes: &[u8]) -> Option<(u32, u32)> {
    if bytes.len() < 24 || bytes[..8] != PNG_SIGNATURE || &bytes[12..16] != b"IHDR" {
        return None;
    }
    Some((u32::from_be_bytes([bytes[16], bytes[17], bytes[18], bytes[19]]), u32::from_be_bytes([bytes[20], bytes[21], bytes[22], bytes[23]])))
}

const REGS: usize = 16;

fn num(t: &str) -> Result<i32, String> {
    t.trim().parse::<f64>().map(|v| v as i32).map_err(|_| format!("bad number '{}'", t))
}

fn reg(t: &str) -> Result<usize, String> {
    let r = num(t)?;
    if r < 0 || r as usize >= REGS {
        return Err(format!("bad register '{}'", t));
    }
    Ok(r as usize)
}

fn mode(t: &str) -> Result<Mode, String> {
    match t {
        "o" => Ok(Mode::Overlay),
        "m" => Ok(Mode::Multiply),
        _ => Err(format!("bad mode '{}'", t)),
    }
}

fn color(t: &str) -> Result<[u8; 4], String> {
    if t == "-" {
        return Ok([0, 0, 0, 0]);
    }
    parse_color(t).ok_or_else(|| format!("bad color '{}'", t))
}

impl Store {
    pub fn full_path(&self, path: &str) -> std::path::PathBuf {
        match &self.base {
            Some(b) if !Path::new(path).is_absolute() => b.join(path),
            _ => Path::new(path).to_path_buf(),
        }
    }

    fn source(&mut self, path: &str) -> Option<&Dmi> {
        if self.sources.cap == 0 {
            self.sources.cap = SOURCE_CAP;
        }
        if !self.sources.touch(path) {
            let d = std::fs::read(self.full_path(path)).ok().and_then(|b| dmi::decode(&b));
            let bytes = d.as_ref().map(|x| x.rgba.len()).unwrap_or(0) + 256;
            self.sources.insert(path, d, bytes);
        }
        self.sources.get(path)
    }

    fn mask_cell(&mut self, path: &str, x: i32, y: i32) -> Result<Vec<u8>, String> {
        let key = (path.to_string(), x, y);
        if let Some(c) = self.cells.get(&key) {
            return Ok(c.clone());
        }
        if self.masks.cap == 0 {
            self.masks.cap = MASK_CAP;
        }
        if !self.masks.touch(path) {
            let m = std::fs::read(self.full_path(path)).ok().and_then(|b| dmi::decode(&b)).map(|d| {
                let w = d.width as i32;
                let h = (d.rgba.len() / 4 / d.width as usize) as i32;
                let alpha = d.rgba.chunks_exact(4).map(|p| p[3]).collect::<Vec<u8>>();
                Mask { w, h, alpha }
            });
            let bytes = m.as_ref().map(|x| x.alpha.len()).unwrap_or(0) + 256;
            self.masks.insert(path, m, bytes);
        }
        let m = self.masks.get(path).ok_or_else(|| format!("cannot read mask '{}'", path))?;
        let mut cell = vec![0u8; 1024];
        for cy in 1..=32 {
            for cx in 1..=32 {
                let sx = cx - x + 1;
                let sy = cy - y + 1;
                if sx < 1 || sy < 1 || sx > m.w || sy > m.h {
                    continue;
                }
                cell[((32 - cy) * 32 + (cx - 1)) as usize] = m.alpha[((m.h - sy) * m.w + (sx - 1)) as usize];
            }
        }
        if self.cells.len() >= CELL_CAP {
            self.cells.clear();
        }
        self.cells.insert(key, cell.clone());
        Ok(cell)
    }

    pub fn dims(&self, path: &str) -> Option<(u32, u32)> {
        let mut f = std::fs::File::open(self.full_path(path)).ok()?;
        let mut head = [0u8; 24];
        std::io::Read::read_exact(&mut f, &mut head).ok()?;
        png_dims(&head)
    }

    fn load(&mut self, path: &str, state: &str, dir: u32, frame: u32) -> Result<Canvas, String> {
        let d = self.source(path).ok_or_else(|| format!("cannot read icon '{}'", path))?;
        let st = match d.find(state).or_else(|| d.states.first()) {
            Some(s) => s,
            None => return Ok(Canvas::new(0, 0)),
        };
        let idx = d.image_index(st, dir, frame);
        let px = d.image(idx).ok_or_else(|| format!("image {} missing in '{}'", idx, path))?;
        Ok(Canvas::from_rgba(d.icon_w as i32, d.icon_h as i32, &px))
    }

    fn face_strip(&self, id: &str, state: &str) -> Result<Option<(Canvas, i32)>, String> {
        let f = self.faces.get(id).ok_or_else(|| format!("unknown face sheet '{}'", id))?;
        let (k, x, lip) = if let Some(rest) = state.strip_prefix("n1x") {
            (1usize, rest.parse::<i32>().map_err(|_| format!("bad state '{}'", state))?, true)
        } else if let Some(rest) = state.strip_prefix('k') {
            let (ks, xs) = rest.split_once('x').ok_or_else(|| format!("bad state '{}'", state))?;
            (ks.parse::<usize>().map_err(|_| format!("bad state '{}'", state))?, xs.parse::<i32>().map_err(|_| format!("bad state '{}'", state))?, false)
        } else {
            return Err(format!("bad state '{}'", state));
        };
        if !(0..32).contains(&x) || k == 0 {
            return Ok(None);
        }
        let layer = match f.layers.get(k - 1) {
            Some(Some(c)) => c,
            _ => return Ok(None),
        };
        let mut c = Canvas::new(layer.w, layer.h);
        let col = x + 1;
        let top = if lip { 33 - f.teeth[x as usize] } else { layer.h + 1 };
        for y in 1..=layer.h {
            if y >= top {
                continue;
            }
            if let Some(p) = layer.get(col, y) {
                let i = ((layer.h - y) * layer.w + (col - 1)) as usize;
                c.px[i] = p;
            }
        }
        Ok(Some((c, col)))
    }

    pub fn run(&mut self, prog: &str) -> Result<String, String> {
        let mut regs: Vec<Canvas> = (0..REGS).map(|_| Canvas::new(0, 0)).collect();
        let mut out = String::new();
        let mut arena = crate::arena::Build::default();
        for line in prog.split('\n') {
            if line.is_empty() {
                continue;
            }
            let f: Vec<&str> = line.split('\t').collect();
            let need = |n: usize| -> Result<(), String> { if f.len() < n { Err(format!("short op '{}'", line)) } else { Ok(()) } };
            match f[0] {
                "N" => {
                    need(4)?;
                    regs[reg(f[1])?] = Canvas::new(num(f[2])?, num(f[3])?);
                }
                "L" => {
                    need(6)?;
                    let c = self.load(f[2], f[3], num(f[4])? as u32, num(f[5])? as u32)?;
                    regs[reg(f[1])?] = c;
                }
                "K" => {
                    need(5)?;
                    let r = reg(f[1])?;
                    let cell = self.mask_cell(f[2], num(f[3])?, num(f[4])?)?;
                    let mut c = Canvas::new(32, 32);
                    for (i, a) in cell.iter().enumerate() {
                        c.px[i] = [255, 255, 255, *a];
                    }
                    regs[r] = c;
                }
                "T" => {
                    need(4)?;
                    let r = reg(f[1])?;
                    regs[r].shift_wrap(num(f[2])?, num(f[3])?);
                }
                "P" => {
                    need(3)?;
                    let c = regs[reg(f[2])?].clone();
                    regs[reg(f[1])?] = c;
                }
                "B" => {
                    need(6)?;
                    let (a, b) = (reg(f[1])?, reg(f[2])?);
                    let src = regs[b].clone();
                    regs[a].blend(&src, mode(f[3])?, num(f[4])?, num(f[5])?);
                }
                "BF" => {
                    need(9)?;
                    let a = reg(f[1])?;
                    let (m, x, y) = (mode(f[6])?, num(f[7])?, num(f[8])?);
                    let (dir, frame) = (num(f[4])? as u32, num(f[5])? as u32);
                    let d = self.source(f[2]).ok_or_else(|| format!("cannot read icon '{}'", f[2]))?;
                    if let Some(st) = d.find(f[3]).or_else(|| d.states.first()) {
                        let idx = d.image_index(st, dir, frame);
                        let (ox, oy) = d.origin(idx).ok_or_else(|| format!("image {} missing in '{}'", idx, f[2]))?;
                        regs[a].blend_with(d.icon_w as i32, d.icon_h as i32, |sx, sy| d.pixel_at(ox, oy, sx, sy), m, x, y);
                    }
                }
                "BT" => {
                    need(7)?;
                    let a = reg(f[1])?;
                    if let Some((strip, _)) = self.face_strip(f[2], f[3])? {
                        regs[a].blend(&strip, mode(f[4])?, num(f[5])?, num(f[6])?);
                    }
                }
                "C" => {
                    need(3)?;
                    let c = color(f[2])?;
                    regs[reg(f[1])?].multiply_color(c);
                }
                "M" => {
                    let vals: Vec<f32> = f[2..].iter().map(|t| t.trim().parse::<f64>().map(|v| v as f32).map_err(|_| format!("bad matrix value '{}'", t))).collect::<Result<_, _>>()?;
                    let m: [f32; 20] = match vals.len() {
                        20 => vals.as_slice().try_into().map_err(|_| "matrix".to_string())?,
                        12 => [vals[0], vals[1], vals[2], 0.0, vals[3], vals[4], vals[5], 0.0, vals[6], vals[7], vals[8], 0.0, 0.0, 0.0, 0.0, 1.0, vals[9], vals[10], vals[11], 0.0],
                        9 => [vals[0], vals[1], vals[2], 0.0, vals[3], vals[4], vals[5], 0.0, vals[6], vals[7], vals[8], 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0],
                        _ => return Err(format!("matrix needs 9, 12 or 20 values: '{}'", line)),
                    };
                    regs[reg(f[1])?].map_colors(&m);
                }
                "D" => {
                    need(7)?;
                    let c = color(f[2])?;
                    regs[reg(f[1])?].draw_box(c, num(f[3])?, num(f[4])?, num(f[5])?, num(f[6])?);
                }
                "G" => {
                    need(4)?;
                    let r = reg(f[1])?;
                    out.push_str(&regs[r].pixel_text(num(f[2])?, num(f[3])?));
                    out.push('\n');
                }
                "O" => {
                    need(3)?;
                    let c = regs[reg(f[1])?].clone();
                    if c.w != 32 || c.h != 32 {
                        return Err(format!("output '{}' is {}x{}, not 32x32", f[2], c.w, c.h));
                    }
                    self.pending.push((f[2].to_string(), c));
                }
                "W" => {
                    need(3)?;
                    let c = &regs[reg(f[1])?];
                    if c.w <= 0 || c.h <= 0 {
                        return Err(format!("cannot write an empty icon to '{}'", f[2]));
                    }
                    let desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\nstate = \"\"\n\tdirs = 1\n\tframes = 1\n# END DMI\n", c.w, c.h);
                    let bytes = dmi::encode_rows(c.w as u32, c.h as u32, &c.to_rgba(), &desc);
                    let full = self.full_path(f[2]);
                    if let Some(parent) = full.parent() {
                        let _ = std::fs::create_dir_all(parent);
                    }
                    std::fs::write(&full, &bytes).map_err(|e| format!("cannot write '{}': {}", full.display(), e))?;
                }
                "SF" => {
                    need(4)?;
                    let c = regs[reg(f[1])?].clone();
                    let k = num(f[3])?;
                    if !(1..=64).contains(&k) {
                        return Err(format!("bad face row {}", k));
                    }
                    let face = self.faces.entry(f[2].to_string()).or_insert_with(|| Face { layers: Vec::new(), teeth: [0; 32] });
                    if face.layers.len() < k as usize {
                        face.layers.resize(k as usize, None);
                    }
                    face.layers[k as usize - 1] = Some(c);
                }
                "ST" => {
                    need(34)?;
                    let face = self.faces.entry(f[1].to_string()).or_insert_with(|| Face { layers: Vec::new(), teeth: [0; 32] });
                    for i in 0..32 {
                        face.teeth[i] = num(f[2 + i])?;
                    }
                }
                "P3D" => {
                    need(13)?;
                    let prefix = f[1];
                    let w = num(f[2])?;
                    let h = num(f[3])?;
                    let fnum = |s: &str| -> Result<f64, String> {
                        s.trim().parse::<f64>().map_err(|_| format!("bad float '{}'", s))
                    };
                    let half_w = fnum(f[4])?;
                    let half_h = fnum(f[5])?;
                    let d0 = fnum(f[6])?;
                    let cam_z = fnum(f[7])?;
                    let focal = fnum(f[8])?;
                    let cy_off = fnum(f[9])?;
                    let rel_y_far = fnum(f[10])?;
                    let wz = fnum(f[11])?;
                    let max_step = fnum(f[12])?.clamp(48.0, 2048.0);
                    let (mask, fog, disps, size) = build_p3d_maps(w, h, half_w, half_h, d0, cam_z, focal, cy_off, rel_y_far, wz, max_step);
                    let write_canvas = |c: &Canvas, path: &str| -> Result<(), String> {
                        let desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\nstate = \"\"\n\tdirs = 1\n\tframes = 1\n# END DMI\n", c.w, c.h);
                        let bytes = dmi::encode_rows(c.w as u32, c.h as u32, &c.to_rgba(), &desc);
                        let full = self.full_path(path);
                        if let Some(parent) = full.parent() {
                            let _ = std::fs::create_dir_all(parent);
                        }
                        std::fs::write(&full, &bytes).map_err(|e| format!("cannot write '{}': {}", full.display(), e))
                    };
                    write_canvas(&mask, &format!("{}_m.dmi", prefix))?;
                    write_canvas(&fog, &format!("{}_f.dmi", prefix))?;
                    let passes = disps.len();
                    for (j, d) in disps.iter().enumerate() {
                        write_canvas(d, &format!("{}_d{}.dmi", prefix, j))?;
                    }
                    out.push_str(&format!("{} {}\n", passes, size));
                }
                "P3DB" => {
                    need(14)?;
                    let prefix = f[1];
                    let w = num(f[2])?;
                    let h = num(f[3])?;
                    let fnum = |s: &str| -> Result<f64, String> {
                        s.trim().parse::<f64>().map_err(|_| format!("bad float '{}'", s))
                    };
                    let half_w = fnum(f[4])?;
                    let half_h = fnum(f[5])?;
                    let d0 = fnum(f[6])?;
                    let cam_z = fnum(f[7])?;
                    let focal = fnum(f[8])?;
                    let cy_off = fnum(f[9])?;
                    let rel_y_far = fnum(f[10])?;
                    let wz = fnum(f[11])?;
                    let n_bands = num(f[12])?.clamp(2, 12) as usize;
                    let max_step = fnum(f[13])?.clamp(48.0, 2048.0);
                    let (full_mask, fog, bands) = build_p3d_bands(w, h, half_w, half_h, d0, cam_z, focal, cy_off, rel_y_far, wz, n_bands, max_step);
                    let write_canvas = |c: &Canvas, path: &str| -> Result<(), String> {
                        let desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\nstate = \"\"\n\tdirs = 1\n\tframes = 1\n# END DMI\n", c.w, c.h);
                        let bytes = dmi::encode_rows(c.w as u32, c.h as u32, &c.to_rgba(), &desc);
                        let full = self.full_path(path);
                        if let Some(parent) = full.parent() {
                            let _ = std::fs::create_dir_all(parent);
                        }
                        std::fs::write(&full, &bytes).map_err(|e| format!("cannot write '{}': {}", full.display(), e))
                    };
                    let bw = w.max(1);
                    let bh = h.max(1);
                    let mut blank = Canvas::new(bw, bh);
                    // Put alpha=1 in all 4 corners so BYOND never trims/discards the WxH base canvas
                    let corners = [0usize, (bw - 1) as usize, ((bh - 1) * bw) as usize, ((bh - 1) * bw + (bw - 1)) as usize];
                    for idx in corners {
                        blank.px[idx] = [0, 0, 0, 1];
                    }
                    write_canvas(&blank, &format!("{}_blank.dmi", prefix))?;
                    write_canvas(&full_mask, &format!("{}_m.dmi", prefix))?;
                    write_canvas(&fog, &format!("{}_f.dmi", prefix))?;
                    out.push_str(&format!("{}\n", bands.len()));
                    for (bi, b) in bands.iter().enumerate() {
                        write_canvas(&b.mask, &format!("{}_b{}_m.dmi", prefix, bi))?;
                        for (j, d) in b.disps.iter().enumerate() {
                            write_canvas(d, &format!("{}_b{}_d{}.dmi", prefix, bi, j))?;
                        }
                        out.push_str(&format!("{:.6} {:.6} {} {} {}\n", b.sx, b.sy, b.ty, b.disps.len(), b.size));
                    }
                }
                "AP" | "AR" | "AB" | "AS" | "A3D" => {
                    let base = self.base.clone();
                    let full = move |p: &str| -> std::path::PathBuf {
                        match &base {
                            Some(b) if !Path::new(p).is_absolute() => b.join(p),
                            _ => Path::new(p).to_path_buf(),
                        }
                    };
                    let mut load = |p: &str, s: &str, d: u32, fr: u32| self.load(p, s, d, fr);
                    if let Some(t) = arena.op(&f, &mut load, &full)? {
                        out.push_str(&t);
                        out.push('\n');
                    }
                }
                _ => return Err(format!("unknown op '{}'", f[0])),
            }
        }
        Ok(out)
    }

    pub fn flush(&mut self, path: &str) -> Result<usize, String> {
        if self.pending.is_empty() {
            return Ok(0);
        }
        let images: Vec<(String, Vec<u8>)> = self.pending.drain(..).map(|(n, c)| (n, c.to_rgba())).collect();
        let bytes = dmi::encode_sheet(32, 32, &images);
        let full = match &self.base {
            Some(b) if !Path::new(path).is_absolute() => b.join(path),
            _ => Path::new(path).to_path_buf(),
        };
        if let Some(parent) = full.parent() {
            let _ = std::fs::create_dir_all(parent);
        }
        std::fs::write(&full, &bytes).map_err(|e| format!("cannot write '{}': {}", full.display(), e))?;
        Ok(images.len())
    }
}

const P3D_CP: f64 = 0.8988;
const P3D_SP: f64 = 0.4384;

#[inline]
fn p3d_fwd_sy(rel_y: f64, d0: f64, cam_z: f64, focal: f64, cy_off: f64, wz: f64) -> (f64, f64) {
    let dy = (d0 + rel_y).max(48.0);
    let zg = dy * P3D_CP + cam_z * P3D_SP;
    let yg = dy * P3D_SP - cam_z * P3D_CP;
    let sc = focal / zg;
    (cy_off + (yg + wz) * sc, sc)
}

#[inline]
fn p3d_inv_y(sy: f64, d0: f64, cam_z: f64, focal: f64, cy_off: f64, wz: f64) -> Option<(f64, f64)> {
    let uy = (sy - cy_off) / focal;
    let denom = P3D_SP - uy * P3D_CP;
    if denom <= 1e-6 {
        return None;
    }
    let dy = (cam_z * (P3D_CP + uy * P3D_SP) - wz) / denom;
    if dy < 48.0 {
        return None;
    }
    let rel_y = dy - d0;
    let zg = dy * P3D_CP + cam_z * P3D_SP;
    if zg <= 1e-6 {
        return None;
    }
    Some((rel_y, focal / zg))
}

#[inline]
fn p3d_sample_field(fx: &[f32], fy: &[f32], w: i32, h: i32, x: f64, y: f64) -> (f64, f64) {
    let hw = w as f64 * 0.5;
    let hh = h as f64 * 0.5;
    // Pixel centers are at (px - 0.5 - hw, py - 0.5 - hh) with px in 1..=w, py in 1..=h
    let u = (x + hw - 0.5).clamp(0.0, (w - 1) as f64);
    let v = (y + hh - 0.5).clamp(0.0, (h - 1) as f64);
    let x0 = u.floor() as i32;
    let y0 = v.floor() as i32;
    let x1 = (x0 + 1).min(w - 1);
    let y1 = (y0 + 1).min(h - 1);
    let tx = u - x0 as f64;
    let ty = v - y0 as f64;
    let r0 = ((h - 1 - y0) * w) as usize;
    let r1 = ((h - 1 - y1) * w) as usize;
    let i00 = r0 + x0 as usize;
    let i10 = r0 + x1 as usize;
    let i01 = r1 + x0 as usize;
    let i11 = r1 + x1 as usize;
    let bx0 = fx[i00] as f64 + (fx[i10] as f64 - fx[i00] as f64) * tx;
    let bx1 = fx[i01] as f64 + (fx[i11] as f64 - fx[i01] as f64) * tx;
    let by0 = fy[i00] as f64 + (fy[i10] as f64 - fy[i00] as f64) * tx;
    let by1 = fy[i01] as f64 + (fy[i11] as f64 - fy[i01] as f64) * tx;
    (bx0 + (bx1 - bx0) * ty, by0 + (by1 - by0) * ty)
}

fn build_p3d_maps(
    w: i32,
    h: i32,
    half_w: f64,
    half_h: f64,
    d0: f64,
    cam_z: f64,
    focal: f64,
    cy_off: f64,
    rel_y_far: f64,
    wz: f64,
    max_step: f64,
) -> (Canvas, Canvas, Vec<Canvas>, i32) {
    let w = w.max(1);
    let h = h.max(1);
    let wf = w as f64;
    let hf = h as f64;
    let hw_tex = wf * 0.5;
    let hh_tex = hf * 0.5;
    let active_hw = (half_w + 24.0).min(hw_tex);
    let active_hh = (half_h + 24.0).min(hh_tex);
    let fog_start = rel_y_far * 0.50;
    let fog_span = (rel_y_far - fog_start).max(64.0);
    let fade_start = rel_y_far - 80.0;

    let mut mask = Canvas::new(w, h);
    let mut fog = Canvas { w, h, px: vec![[255, 255, 255, 255]; (w * h) as usize] };
    let mut max_abs: f64 = 1.0;

    for py in 1..=h {
        let sy = py as f64 - 0.5 - hh_tex;
        let row_base = ((h - py) * w) as usize;
        let Some((rel_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else {
            continue;
        };
        if rel_y > rel_y_far || rel_y < -hh_tex || rel_y > hh_tex {
            continue;
        }
        let fog_f = ((rel_y - fog_start) / fog_span).clamp(0.0, 0.85);
        let fr = (255.0 - 137.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let fg = (255.0 - 171.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let fb = (255.0 - 127.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let hor_a = if rel_y > fade_start {
            (255.0 * (1.0 - ((rel_y - fade_start) / 80.0).clamp(0.0, 1.0))).round().clamp(0.0, 255.0)
        } else {
            255.0
        };

        if sy.abs() <= active_hh {
            let dy_abs = (sy - rel_y).abs();
            let sx_edge = active_hw.min(hw_tex * sc);
            let dx_abs = (sx_edge / sc - sx_edge).abs();
            max_abs = max_abs.max(dy_abs).max(dx_abs);
        }

        let inv_sc = 1.0 / sc;
        let edge_fade_start = (hw_tex - 16.0).max(0.0);
        for px in 1..=w {
            let sx = px as f64 - 0.5 - hw_tex;
            let rel_x_abs = (sx * inv_sc).abs();
            if rel_x_abs > hw_tex {
                continue;
            }
            let mut a = hor_a;
            if rel_x_abs > edge_fade_start {
                let k = (1.0 - (rel_x_abs - edge_fade_start) / 16.0).clamp(0.0, 1.0);
                a *= k;
            }
            let idx = row_base + (px - 1) as usize;
            fog.px[idx] = [fr, fg, fb, 255];
            mask.px[idx] = [255, 255, 255, a.round().clamp(0.0, 255.0) as u8];
        }
    }

    // Choose enough passes so per-pass size <= max_step (<= 112px -> <0.88px/step -> ZERO backward fold-back!)
    let passes = ((max_abs / (max_step - 4.0).max(32.0)).ceil() as usize).clamp(1, 8);
    let pf = passes as f64;
    let size = ((max_abs / pf) * (128.0 / 127.0) + 4.0).ceil().clamp(1.0, 2048.0);
    let (sy_min_cam, _) = p3d_fwd_sy(48.0 - d0, d0, cam_z, focal, cy_off, wz);
    let sy_lo = sy_min_cam.max(-hh_tex);
    let (sy_max_hor, _) = p3d_fwd_sy((rel_y_far + 24.0).min(hh_tex), d0, cam_z, focal, cy_off, wz);
    let sy_hi = sy_max_hor.min(hh_tex);

    let total_px = (w * h) as usize;
    let mut cur_x = vec![0.0f32; total_px];
    let mut cur_y = vec![0.0f32; total_px];
    if passes > 1 {
        for py in 1..=h {
            let qy = (py as f64 - 0.5 - hh_tex) as f32;
            let row_base = ((h - py) * w) as usize;
            for px in 1..=w {
                cur_x[row_base + (px - 1) as usize] = (px as f64 - 0.5 - hw_tex) as f32;
                cur_y[row_base + (px - 1) as usize] = qy;
            }
        }
    }

    let mut disps = Vec::with_capacity(passes);
    for j in 0..passes {
        let mut c = Canvas { w, h, px: vec![[128, 128, 128, 255]; total_px] };
        let t = (passes - 1 - j) as f64 / pf;
        let is_last = j + 1 == passes;
        let y_of = |sy: f64| -> Option<f64> {
            let (ry, _) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz)?;
            Some((1.0 - t) * sy + t * ry)
        };
        let y_lo = y_of(sy_lo).unwrap_or(-hh_tex);
        let y_hi = y_of(sy_hi).unwrap_or(hh_tex);

        for py in 1..=h {
            let qy = py as f64 - 0.5 - hh_tex;
            let sy = if t == 0.0 {
                qy
            } else {
                if qy < y_lo || qy > y_hi {
                    continue;
                }
                let mut lo = sy_lo;
                let mut hi = sy_hi;
                for _ in 0..22 {
                    let mid = 0.5 * (lo + hi);
                    match y_of(mid) {
                        Some(ym) if ym < qy => lo = mid,
                        Some(_) => hi = mid,
                        None => lo = mid,
                    }
                }
                0.5 * (lo + hi)
            };
            let Some((rel_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else {
                continue;
            };
            if rel_y > rel_y_far + 24.0 || rel_y < -hh_tex - 24.0 {
                continue;
            }
            let row_base = ((h - py) * w) as usize;
            if is_last && passes > 1 {
                // Final pass: refine against actual quantized output of passes 0..K-2,
                // clamping r monotonically so sample_x never folds backward.
                    let inv_sc = 1.0 / sc;
                    let dy0 = (sy - rel_y) / pf;
                    let dx_scale = (inv_sc - 1.0) / pf;
                    // Smooth analytic Jacobian of passes 0..K-2 (never hits zero on quantized plateaus)
                    let (ry_p, _) = p3d_inv_y(sy + 0.5, d0, cam_z, focal, cy_off, wz).unwrap_or((rel_y + 1.0, sc));
                    let (ry_m, _) = p3d_inv_y(sy - 0.5, d0, cam_z, focal, cy_off, wz).unwrap_or((rel_y - 1.0, sc));
                    let dry_dsy = (ry_p - ry_m).max(0.2);
                    let w_prev = (pf - 1.0) / pf;
                    let dxd = (inv_sc / (w_prev + (1.0 / pf) * inv_sc)).max(0.15);
                    let dyd = (dry_dsy / (w_prev + (1.0 / pf) * dry_dsy)).max(0.15);
                    let mut prev_r: Option<i32> = None;
                    let mut prev_gx = f64::NEG_INFINITY;
                    for px in 1..=w {
                        let sx = px as f64 - 0.5 - hw_tex;
                        let rel_x = sx * inv_sc;
                        let mut dx = sx * dx_scale;
                        let mut dy = dy0;
                        if sx.abs() <= active_hw && sy.abs() <= active_hh && rel_x.abs() <= hw_tex {
                            for _ in 0..5 {
                                let (gx, gy) = p3d_sample_field(&cur_x, &cur_y, w, h, sx + dx, sy - dy);
                                dy -= (0.5 * (rel_y - gy) / dyd).clamp(-2.5, 2.5);
                                dx += (0.5 * (rel_x - gx) / dxd).clamp(-2.5, 2.5);
                            }
                        }
                        let base_r = (128.0 + (dx / size) * 128.0).floor().clamp(0.0, 254.0) as i32;
                        let base_g = (128.0 + (dy / size) * 128.0).floor().clamp(0.0, 254.0) as i32;
                        let mut best_r = (128.0 + (dx / size) * 128.0).round().clamp(0.0, 255.0) as i32;
                        let mut best_g = (128.0 + (dy / size) * 128.0).round().clamp(0.0, 255.0) as i32;
                        let mut best_gx = prev_gx;
                        if sx.abs() <= active_hw && sy.abs() <= active_hh && rel_x.abs() <= hw_tex {
                            let s_inv = size / 128.0;
                            let min_r = prev_r.map(|pr| pr - 1).unwrap_or(0);
                            let mut best_cost = f64::INFINITY;
                            for dr in 0..=2 {
                                let ri = base_r + dr;
                                if ri < min_r || ri > 255 {
                                    continue;
                                }
                                let dx_q = (ri as f64 - 128.0) * s_inv;
                                for dg in 0..=1 {
                                    let gi = base_g + dg;
                                    if gi < 0 || gi > 255 {
                                        continue;
                                    }
                                    let dy_q = (gi as f64 - 128.0) * s_inv;
                                    let (gx, gy) = p3d_sample_field(&cur_x, &cur_y, w, h, sx + dx_q, sy - dy_q);
                                    let mono_pen = if gx < prev_gx { 1e6 + (prev_gx - gx) * 1e4 } else { 0.0 };
                                    let ex = (gx - rel_x) * sc;
                                    let ey = gy - rel_y;
                                    let cost = ex * ex + ey * ey + mono_pen;
                                    if cost < best_cost {
                                        best_cost = cost;
                                        best_r = ri;
                                        best_g = gi;
                                        best_gx = gx;
                                    }
                                }
                            }
                            prev_gx = best_gx;
                        } else {
                            if let Some(pr) = prev_r {
                                if best_r < pr - 1 {
                                    best_r = pr - 1;
                                }
                            }
                            prev_gx = f64::NEG_INFINITY;
                        }
                        prev_r = Some(best_r);
                        c.px[row_base + (px - 1) as usize] = [best_r as u8, best_g as u8, 128, 255];
                    }
            } else {
                let dy_step = (sy - rel_y) / pf;
                let g = (128.0 + (dy_step / size) * 128.0).round().clamp(0.0, 255.0) as u8;
                let x_coeff = (1.0 - t) + t / sc;
                if x_coeff <= 1e-6 {
                    continue;
                }
                let scale_r = (((1.0 / sc - 1.0) / x_coeff) / pf / size) * 128.0;
                for px in 1..=w {
                    let qx = px as f64 - 0.5 - hw_tex;
                    let r = (128.0 + qx * scale_r).round().clamp(0.0, 255.0) as u8;
                    c.px[row_base + (px - 1) as usize] = [r, g, 128, 255];
                }
            }
        }

        if !is_last {
            // Propagate exact quantized displacement field to track what the GPU actually samples
            let mut next_x = vec![0.0f32; total_px];
            let mut next_y = vec![0.0f32; total_px];
            let s_inv = size / 128.0;
            for py in 1..=h {
                let qy = py as f64 - 0.5 - hh_tex;
                let row_base = ((h - py) * w) as usize;
                for px in 1..=w {
                    let qx = px as f64 - 0.5 - hw_tex;
                    let idx = row_base + (px - 1) as usize;
                    let p = c.px[idx];
                    let dx_q = (p[0] as f64 - 128.0) * s_inv;
                    let dy_q = (p[1] as f64 - 128.0) * s_inv;
                    let (nx, ny) = p3d_sample_field(&cur_x, &cur_y, w, h, qx + dx_q, qy - dy_q);
                    next_x[idx] = nx as f32;
                    next_y[idx] = ny as f32;
                }
            }
            cur_x = next_x;
            cur_y = next_y;
        }

        disps.push(c);
    }

    (mask, fog, disps, size as i32)
}

struct P3dBand {
    sx: f64,
    sy: f64,
    ty: i32,
    size: i32,
    mask: Canvas,
    disps: Vec<Canvas>,
}

fn build_p3d_bands(
    w: i32,
    h: i32,
    half_w: f64,
    half_h: f64,
    d0: f64,
    cam_z: f64,
    focal: f64,
    cy_off: f64,
    rel_y_far: f64,
    wz: f64,
    min_bands: usize,
    max_step: f64,
) -> (Canvas, Canvas, Vec<P3dBand>) {
    let w = w.max(1);
    let h = h.max(1);
    let wf = w as f64;
    let hf = h as f64;
    let hw_tex = wf * 0.5;
    let hh_tex = hf * 0.5;
    let active_hw = (half_w + 24.0).min(hw_tex);
    let active_hh = (half_h + 24.0).min(hh_tex);
    let fog_start = rel_y_far * 0.50;
    let fog_span = (rel_y_far - fog_start).max(64.0);
    let fade_start = rel_y_far - 80.0;
    let total_px = (w * h) as usize;

    let mut full_mask = Canvas::new(w, h);
    let mut fog = Canvas { w, h, px: vec![[255, 255, 255, 255]; total_px] };
    let mut valid_rows: Vec<(i32, f64, f64, f64)> = Vec::new(); // (py, sy, rel_y, sc)

    for py in 1..=h {
        let sy = py as f64 - 0.5 - hh_tex;
        let row_base = ((h - py) * w) as usize;
        let Some((rel_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else {
            continue;
        };
        if rel_y > rel_y_far || rel_y < -hh_tex || rel_y > hh_tex {
            continue;
        }
        valid_rows.push((py, sy, rel_y, sc));

        let fog_f = ((rel_y - fog_start) / fog_span).clamp(0.0, 0.85);
        let fr = (255.0 - 137.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let fg = (255.0 - 171.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let fb = (255.0 - 127.0 * fog_f).round().clamp(0.0, 255.0) as u8;
        let hor_a = if rel_y > fade_start {
            (255.0 * (1.0 - ((rel_y - fade_start) / 80.0).clamp(0.0, 1.0))).round().clamp(0.0, 255.0)
        } else {
            255.0
        };
        let inv_sc = 1.0 / sc;
        let edge_fade_start = (hw_tex - 16.0).max(0.0);
        for px in 1..=w {
            let sx = px as f64 - 0.5 - hw_tex;
            let rel_x_abs = (sx * inv_sc).abs();
            if rel_x_abs > hw_tex {
                continue;
            }
            let mut a = hor_a;
            if rel_x_abs > edge_fade_start {
                let k = (1.0 - (rel_x_abs - edge_fade_start) / 16.0).clamp(0.0, 1.0);
                a *= k;
            }
            let idx = row_base + (px - 1) as usize;
            fog.px[idx] = [fr, fg, fb, 255];
            full_mask.px[idx] = [255, 255, 255, a.round().clamp(0.0, 255.0) as u8];
        }
    }

    if valid_rows.is_empty() {
        return (full_mask, fog, Vec::new());
    }

    let py_min_all = valid_rows.first().unwrap().0;
    let py_max_all = valid_rows.last().unwrap().0;
    let max_tex_sx = (6144.0 / wf).max(1.0);
    let max_tex_sy = (6144.0 / hf).max(1.0);

    let vis_rows: Vec<(i32, f64, f64, f64)> = valid_rows
        .iter()
        .copied()
        .filter(|&(_, sy, _, _)| sy.abs() <= active_hh)
        .collect();
    let rows_ref = if vis_rows.is_empty() { &valid_rows } else { &vis_rows };
    let n_rows = rows_ref.len();
    let ln_lo = rows_ref.first().unwrap().3.ln();
    let ln_hi = rows_ref.last().unwrap().3.ln();

    // Helper: pick clip-safe (s_x, s_y, t_y, max_abs_b) for a slice rows_ref[r0..=r1].
    // s_x = sc_min guarantees |u| = |sx * (s_x / sc)| <= |sx| <= hw_tex (NEVER clips horizontally!).
    // Uses t_y = 0 whenever possible (pure centered scale); only uses bounded integer t_y within
    // |t_y| <= floor(hh_tex * (1 - s_y)) when elevated camera (wz != 0) would otherwise need >1 pass,
    // guaranteeing the scaled layer stays strictly inside [-hh_tex, +hh_tex] with ZERO center shift.
    let step_budget = (max_step - 4.0).max(32.0);
    let solve_band_scales = |r0: usize, r1: usize| -> (f64, f64, i32, f64) {
        let mut sc_min = f64::INFINITY;
        let mut max_ry_abs = 1.0f64;
        for &(_, _, ry, sc) in &rows_ref[r0..=r1] {
            sc_min = sc_min.min(sc);
            max_ry_abs = max_ry_abs.max(ry.abs());
        }
        let s_x = sc_min.clamp(0.25, max_tex_sx);

        let (_, sy_a, ry_a, _) = rows_ref[r0];
        let (_, sy_b, ry_b, _) = rows_ref[r1];
        let nat_sy = if (ry_b - ry_a).abs() > 1.0 {
            ((sy_b - sy_a) / (ry_b - ry_a)).clamp(0.32, max_tex_sy)
        } else {
            0.5
        };
        let clip_sy_max = ((hh_tex - 1.5).max(1.0) / max_ry_abs).min(max_tex_sy).min(2.6);
        let sy_floor = nat_sy.min(1.0).min(clip_sy_max);
        let sy_ceil = clip_sy_max.max(sy_floor);

        let mut best_sy = nat_sy.clamp(sy_floor, sy_ceil);
        let mut best_ty = 0i32;
        let mut best_dy = f64::INFINITY;
        for k in 0..=48 {
            let c_sy = if k == 0 {
                nat_sy.clamp(sy_floor, sy_ceil)
            } else {
                sy_floor + ((k - 1) as f64 / 47.0) * (sy_ceil - sy_floor)
            };
            let mut mdy = 0.0f64;
            for &(_, sy, ry, _) in &rows_ref[r0..=r1] {
                mdy = mdy.max((sy - ry * c_sy).abs());
            }
            if mdy < best_dy {
                best_dy = mdy;
                best_sy = c_sy;
            }
        }

        // If t_y = 0 exceeds 1-pass budget (e.g. elevated cliff camera), allow bounded center-safe integer t_y
        if best_dy > step_budget {
            let sy_lo_t = nat_sy.min(0.95).max(0.28);
            let sy_hi_t = 0.96f64.max(sy_lo_t);
            for k in 0..=32 {
                let c_sy = if k == 0 {
                    nat_sy.clamp(sy_lo_t, sy_hi_t)
                } else {
                    sy_lo_t + ((k - 1) as f64 / 31.0) * (sy_hi_t - sy_lo_t)
                };
                let max_ty_safe = ((hh_tex * (1.0 - c_sy)).floor() - 1.0).max(0.0);
                if max_ty_safe < 1.0 {
                    continue;
                }
                let mut diff_min = f64::INFINITY;
                let mut diff_max = f64::NEG_INFINITY;
                for &(_, sy, ry, _) in &rows_ref[r0..=r1] {
                    let d = sy - ry * c_sy;
                    diff_min = diff_min.min(d);
                    diff_max = diff_max.max(d);
                }
                let cand_ty = (0.5 * (diff_min + diff_max)).round().clamp(-max_ty_safe, max_ty_safe) as i32;
                let mut mdy = 0.0f64;
                let mut clip_ok = true;
                for &(_, sy, ry, _) in &rows_ref[r0..=r1] {
                    let v = ry * c_sy + cand_ty as f64;
                    if v.abs() > hh_tex - 1.0 {
                        clip_ok = false;
                        break;
                    }
                    mdy = mdy.max((sy - v).abs());
                }
                if clip_ok && mdy < best_dy {
                    best_dy = mdy;
                    best_sy = c_sy;
                    best_ty = cand_ty;
                }
            }
        }

        let s_y = best_sy;
        let t_y = best_ty;
        let mut max_abs_b = 1.0f64;
        for &(_, sy, ry, sc) in &rows_ref[r0..=r1] {
            let dy_abs = (sy - (ry * s_y + t_y as f64)).abs();
            let sx_edge = active_hw.min(hw_tex * sc);
            let dx_abs = (sx_edge * (s_x / sc - 1.0)).abs();
            max_abs_b = max_abs_b.max(dy_abs).max(dx_abs);
        }
        (s_x, s_y, t_y, max_abs_b)
    };

    let build_splits = |nb: usize| -> Vec<usize> {
        let mut split_idx: Vec<usize> = Vec::with_capacity(nb + 1);
        split_idx.push(0);
        for bi in 1..nb {
            let target_ln = ln_lo + (ln_hi - ln_lo) * (bi as f64 / nb as f64);
            let mut best_i = (*split_idx.last().unwrap() + 1).min(n_rows - (nb - bi));
            let mut best_d = f64::INFINITY;
            for i in best_i..=(n_rows - (nb - bi)) {
                let d = (rows_ref[i].3.ln() - target_ln).abs();
                if d < best_d {
                    best_d = d;
                    best_i = i;
                }
            }
            split_idx.push(best_i);
        }
        split_idx.push(n_rows);
        split_idx
    };

    // Auto-select minimum band count in [min_bands..=12] where EVERY band fits in 1 single pass (size <= max_step)
    let start_nb = min_bands.clamp(2, 12).min(n_rows).max(1);
    let max_nb = 12usize.min(n_rows).max(start_nb);
    let mut chosen_nb = max_nb;
    let mut split_idx = build_splits(max_nb);
    for cand_nb in start_nb..=max_nb {
        let cand_splits = build_splits(cand_nb);
        let mut worst = 0.0f64;
        for bi in 0..cand_nb {
            let (_, _, _, mab) = solve_band_scales(cand_splits[bi], cand_splits[bi + 1] - 1);
            worst = worst.max(mab);
        }
        if worst <= step_budget {
            chosen_nb = cand_nb;
            split_idx = cand_splits;
            break;
        }
    }
    let nb = chosen_nb;

    let mut bands = Vec::with_capacity(nb);
    for bi in 0..nb {
        let r0 = split_idx[bi];
        let r1 = split_idx[bi + 1] - 1;
        let py0 = if bi == 0 { py_min_all } else { rows_ref[r0].0 };
        let py1 = if bi + 1 == nb { py_max_all } else { rows_ref[r1 + 1].0 - 1 };

        let (s_x, s_y, t_y, max_abs_b) = solve_band_scales(r0, r1);
        let ty_f = t_y as f64;
        let passes = ((max_abs_b / step_budget).ceil() as usize).clamp(1, 3);
        let pf = passes as f64;
        let size = ((max_abs_b / pf) * (128.0 / 127.0) + 2.0).ceil().clamp(1.0, 2048.0);

        // Disjoint binary row mask [py0..=py1] (fog + horizon/edge alpha fade run ONCE on p3d_warp_master!)
        let mut mask = Canvas::new(w, h);
        for py in py0..=py1 {
            let rb = ((h - py) * w) as usize;
            mask.px[rb..rb + w as usize].copy_from_slice(&full_mask.px[rb..rb + w as usize]);
        }

        // Pad disp rows slightly beyond [py0..=py1] so bilinear edges never hit neutral gray
        let pad_py0 = (py0 - 12).max(1);
        let pad_py1 = (py1 + 12).min(h);
        let sy_lo_pad = (pad_py0 as f64 - 0.5 - hh_tex).max(p3d_fwd_sy(48.0 - d0, d0, cam_z, focal, cy_off, wz).0);
        let sy_hi_pad = (pad_py1 as f64 - 0.5 - hh_tex).min(p3d_fwd_sy((rel_y_far + 24.0).min(hh_tex), d0, cam_z, focal, cy_off, wz).0);

        let mut disps = Vec::with_capacity(passes);
        for j in 0..passes {
            let mut c = Canvas { w, h, px: vec![[128, 128, 128, 255]; total_px] };
            let t = (passes - 1 - j) as f64 / pf;
            let y_of = |sy: f64| -> Option<f64> {
                let (ry, _) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz)?;
                Some((1.0 - t) * sy + t * (ry * s_y + ty_f))
            };
            let y_lo = y_of(sy_lo_pad).unwrap_or(-hh_tex);
            let y_hi = y_of(sy_hi_pad).unwrap_or(hh_tex);
            let loop_py0 = if t == 0.0 { pad_py0 } else { 1 };
            let loop_py1 = if t == 0.0 { pad_py1 } else { h };

            for py in loop_py0..=loop_py1 {
                let qy = py as f64 - 0.5 - hh_tex;
                let sy = if t == 0.0 {
                    qy
                } else {
                    if qy < y_lo || qy > y_hi {
                        continue;
                    }
                    let mut lo = sy_lo_pad;
                    let mut hi = sy_hi_pad;
                    for _ in 0..22 {
                        let mid = 0.5 * (lo + hi);
                        match y_of(mid) {
                            Some(ym) if ym < qy => lo = mid,
                            Some(_) => hi = mid,
                            None => lo = mid,
                        }
                    }
                    0.5 * (lo + hi)
                };
                let Some((rel_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else {
                    continue;
                };
                if rel_y > rel_y_far + 32.0 || rel_y < -hh_tex - 32.0 {
                    continue;
                }
                let dy_step = (sy - (rel_y * s_y + ty_f)) / pf;
                let g = (128.0 + (dy_step / size) * 128.0).round().clamp(0.0, 255.0) as u8;
                let ratio_x = s_x / sc;
                let x_coeff = (1.0 - t) + t * ratio_x;
                if x_coeff <= 1e-6 {
                    continue;
                }
                let scale_r = (((ratio_x - 1.0) / x_coeff) / pf / size) * 128.0;
                let row_base = ((h - py) * w) as usize;
                for px in 1..=w {
                    let qx = px as f64 - 0.5 - hw_tex;
                    let r = (128.0 + qx * scale_r).round().clamp(0.0, 255.0) as u8;
                    c.px[row_base + (px - 1) as usize] = [r, g, 128, 255];
                }
            }
            disps.push(c);
        }

        bands.push(P3dBand { sx: s_x, sy: s_y, ty: t_y, size: size as i32, mask, disps });
    }

    (full_mask, fog, bands)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn p3d_multipass_is_monotonic_and_subpixel_accurate() {
        for &(w, h, hw_avail) in &[(1440, 800, 21.0), (1920, 1080, 29.0)] {
            let half_w = w as f64 * 0.5;
            let half_h = h as f64 * 0.5;
            let d0 = (half_h * 1.28).max(360.0);
            let cam_z = d0 * 0.4877;
            let rel_y_far = (h as f64 * 0.5 - 32.0).min((half_h * 1.10).max(288.0));
            let zg_far = (d0 + rel_y_far) * P3D_CP + cam_z * P3D_SP;
            let sc_far = (1.08f64).max((half_w * 1.06) / (hw_avail * 32.0));
            let focal = sc_far * zg_far;
            let cy_off = -half_h * 0.12;
            let wz = 0.0;

            let (mask, _fog, disps, size) = build_p3d_maps(w, h, half_w, half_h, d0, cam_z, focal, cy_off, rel_y_far, wz, 108.0);
            assert!(size <= 112, "size {} exceeded monotonic fold-back limit on {}x{}", size, w, h);

            // Simulate exact chained GPU displace pipeline
            let total = (w * h) as usize;
            let mut fx = vec![0.0f32; total];
            let mut fy = vec![0.0f32; total];
            let hw = w as f64 * 0.5;
            let hh = h as f64 * 0.5;
            for py in 1..=h {
                let qy = (py as f64 - 0.5 - hh) as f32;
                let rb = ((h - py) * w) as usize;
                for px in 1..=w {
                    fx[rb + (px - 1) as usize] = (px as f64 - 0.5 - hw) as f32;
                    fy[rb + (px - 1) as usize] = qy;
                }
            }
            let s_inv = size as f64 / 128.0;
            for d in &disps {
                let mut nx = vec![0.0f32; total];
                let mut ny = vec![0.0f32; total];
                for py in 1..=h {
                    let qy = py as f64 - 0.5 - hh;
                    let rb = ((h - py) * w) as usize;
                    for px in 1..=w {
                        let qx = px as f64 - 0.5 - hw;
                        let idx = rb + (px - 1) as usize;
                        let p = d.px[idx];
                        let (sx, sy) = p3d_sample_field(&fx, &fy, w, h, qx + (p[0] as f64 - 128.0) * s_inv, qy - (p[1] as f64 - 128.0) * s_inv);
                        nx[idx] = sx as f32;
                        ny[idx] = sy as f32;
                    }
                }
                fx = nx;
                fy = ny;
            }

            // Check ZERO horizontal fold-back and sub-pixel accuracy on visible ground
            let mut foldbacks = 0usize;
            let mut max_err = 0.0f64;
            let mut worst_info = String::new();
            for py in 4..=(h - 4) {
                let sy = py as f64 - 0.5 - hh;
                let Some((exp_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else { continue; };
                if exp_y > rel_y_far - 4.0 || exp_y < -hh + 4.0 { continue; }
                let rb = ((h - py) * w) as usize;
                let mut prev_x = -1e9f64;
                for px in 4..=(w - 4) {
                    let idx = rb + (px - 1) as usize;
                    if mask.px[idx][3] < 200 {
                        prev_x = -1e9;
                        continue;
                    }
                    let sx = px as f64 - 0.5 - hw;
                    let exp_x = sx / sc;
                    if exp_x.abs() > hw - 8.0 {
                        prev_x = -1e9;
                        continue;
                    }
                    let gx = fx[idx] as f64;
                    let gy = fy[idx] as f64;
                    if prev_x > -1e8 && gx < prev_x - 0.05 {
                        foldbacks += 1;
                    }
                    prev_x = gx;
                    // Measure error in SCREEN pixels (source_err_x * sc, source_err_y * d(sy)/d(rel_y))
                    let err_sx = (gx - exp_x).abs() * sc;
                    let (sy_p, _) = p3d_fwd_sy(exp_y + 1.0, d0, cam_z, focal, cy_off, wz);
                    let dsy_dry = (sy_p - sy).abs().max(0.05);
                    let err_sy = (gy - exp_y).abs() * dsy_dry;
                    let e = err_sx.max(err_sy);
                    if e > max_err {
                        max_err = e;
                        worst_info = format!("px={} py={} sx={:.1} sy={:.1} sc={:.2} exp=({:.1},{:.1}) got=({:.1},{:.1}) err_s=({:.2},{:.2})", px, py, sx, sy, sc, exp_x, exp_y, gx, gy, err_sx, err_sy);
                    }
                }
            }
            assert_eq!(foldbacks, 0, "detected {} horizontal foldbacks on {}x{} (passes={}, size={})", foldbacks, w, h, disps.len(), size);
            assert!(max_err < 2.2, "max_screen_err={:.3} [{}] on {}x{} (passes={}, size={})", max_err, worst_info, w, h, disps.len(), size);
            eprintln!("PASS {}x{}: passes={}, size={}, foldbacks=0, max_screen_err={:.3}px", w, h, disps.len(), size, max_err);
        }
    }

    #[test]
    fn p3d_bands_are_single_pass_and_subpixel_accurate() {
        for &(w, h, hw_avail) in &[(1440, 800, 21.0), (1920, 1080, 29.0)] {
            for &wz in &[0.0f64, -32.0f64] {
                let half_w = w as f64 * 0.5;
                let half_h = h as f64 * 0.5;
                let d0 = (half_h * 1.28).max(360.0);
                let cam_z = d0 * 0.4877;
                let rel_y_far = (h as f64 * 0.5 - 32.0).min((half_h * 1.10).max(288.0));
                let zg_far = (d0 + rel_y_far) * P3D_CP + cam_z * P3D_SP;
                let sc_far = (1.08f64).max((half_w * 1.06) / (hw_avail * 32.0));
                let focal = sc_far * zg_far;
                let cy_off = -half_h * 0.12;

                let (_fmask, _fog, bands) = build_p3d_bands(w, h, half_w, half_h, d0, cam_z, focal, cy_off, rel_y_far, wz, 5, 112.0);
                assert!(bands.len() >= 5 && bands.len() <= 12);
                let hw = w as f64 * 0.5;
                let hh = h as f64 * 0.5;
                let mut max_err = 0.0f64;
                let mut max_u_over = 0.0f64;
                let mut max_v_over = 0.0f64;
                let mut foldbacks = 0usize;
                for (bi, b) in bands.iter().enumerate() {
                    if wz == 0.0 {
                        eprintln!("BAND {} ({}x{}): sx={:.3} sy={:.3} ty={} passes={} size={}", bi, w, h, b.sx, b.sy, b.ty, b.disps.len(), b.size);
                    }
                    assert_eq!(b.disps.len(), 1, "expected 1-pass crisp band on {}x{} wz={} band {}", w, h, wz, bi);
                    assert!(b.size <= 112, "band {} size {} > 112 on {}x{} wz={}", bi, b.size, w, h, wz);
                    if b.ty != 0 {
                        assert!(b.sy < 1.0 && (b.ty as f64).abs() <= hh * (1.0 - b.sy) + 0.01, "ty={} breaks symmetric bbox on band {}", b.ty, bi);
                    }
                    let s_inv = b.size as f64 / 128.0;
                    let d = &b.disps[0];
                    for py in 4..=(h - 4) {
                        let sy = py as f64 - 0.5 - hh;
                        let rb = ((h - py) * w) as usize;
                        let mut prev_x = -1e9f64;
                        let Some((exp_y, sc)) = p3d_inv_y(sy, d0, cam_z, focal, cy_off, wz) else { continue; };
                        let (sy_p, _) = p3d_fwd_sy(exp_y + 1.0, d0, cam_z, focal, cy_off, wz);
                        let dsy_dry = (sy_p - sy).abs().max(0.05);
                        for px in 4..=(w - 4) {
                            let idx = rb + (px - 1) as usize;
                            if b.mask.px[idx][3] < 200 {
                                prev_x = -1e9;
                                continue;
                            }
                            let sx = px as f64 - 0.5 - hw;
                            let exp_x = sx / sc;
                            let p = d.px[idx];
                            let u = sx + (p[0] as f64 - 128.0) * s_inv;
                            let v = sy - (p[1] as f64 - 128.0) * s_inv;
                            max_u_over = max_u_over.max(u.abs() - hw);
                            max_v_over = max_v_over.max(v.abs() - hh);
                            let gx = u / b.sx;
                            let gy = (v - b.ty as f64) / b.sy;
                            if prev_x > -1e8 && gx < prev_x - 0.02 {
                                foldbacks += 1;
                            }
                            prev_x = gx;
                            let ex = (gx - exp_x).abs() * sc;
                            let ey = (gy - exp_y).abs() * dsy_dry;
                            max_err = max_err.max(ex).max(ey);
                        }
                    }
                }
                assert_eq!(foldbacks, 0, "band foldbacks={} on {}x{} wz={}", foldbacks, w, h, wz);
                assert!(max_u_over <= 1.0, "horizontal clip overflow={:.2}px on {}x{} wz={}", max_u_over, w, h, wz);
                assert!(max_v_over <= 1.0, "vertical clip overflow={:.2}px on {}x{} wz={}", max_v_over, w, h, wz);
                assert!(max_err < 1.2, "band max_err={:.3} on {}x{} wz={}", max_err, w, h, wz);
                eprintln!("PASS BANDS {}x{} wz={}: {}x1-pass, clip_over=({:.2},{:.2}), foldbacks=0, max_screen_err={:.3}px", w, h, wz, bands.len(), max_u_over, max_v_over, max_err);
            }
        }
    }
}
