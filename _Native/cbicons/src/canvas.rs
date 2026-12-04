#[derive(Clone)]
pub struct Canvas {
    pub w: i32,
    pub h: i32,
    pub px: Vec<[u8; 4]>,
}

#[derive(Clone, Copy, PartialEq)]
pub enum Mode {
    Overlay,
    Multiply,
}

pub fn parse_color(t: &str) -> Option<[u8; 4]> {
    let s = t.strip_prefix('#')?;
    let hex = |i: usize| u8::from_str_radix(s.get(i..i + 2)?, 16).ok();
    match s.len() {
        6 => Some([hex(0)?, hex(2)?, hex(4)?, 255]),
        8 => Some([hex(0)?, hex(2)?, hex(4)?, hex(6)?]),
        _ => None,
    }
}

#[inline]
fn div255(v: u32) -> u8 {
    ((v + 127) / 255) as u8
}

#[inline]
pub fn overlay_px(d: [u8; 4], s: [u8; 4]) -> [u8; 4] {
    let sa = s[3] as u32;
    let da = d[3] as u32;
    if sa == 0 {
        return d;
    }
    if sa == 255 || da == 0 {
        return s;
    }
    let inv = 255 - sa;
    let oa = (sa * 255 + da * inv + 127) / 255;
    let mut out = [0u8; 4];
    for i in 0..3 {
        let sp = (s[i] as u32 * sa + 127) / 255;
        out[i] = ((sp * 255 + d[i] as u32 * inv + 127) / 255) as u8;
    }
    out[3] = oa as u8;
    out
}

#[inline]
pub fn multiply_px(d: [u8; 4], s: [u8; 4]) -> [u8; 4] {
    [
        div255(d[0] as u32 * s[0] as u32),
        div255(d[1] as u32 * s[1] as u32),
        div255(d[2] as u32 * s[2] as u32),
        div255(d[3] as u32 * s[3] as u32),
    ]
}

#[inline]
pub fn multiply_icon_px(d: [u8; 4], s: [u8; 4]) -> [u8; 4] {
    if d[3] == 0 {
        return d;
    }
    if s[3] == 0 {
        return s;
    }
    multiply_px(d, s)
}

impl Canvas {
    pub fn new(w: i32, h: i32) -> Canvas {
        Canvas { w, h, px: vec![[0, 0, 0, 0]; (w.max(0) * h.max(0)) as usize] }
    }

    pub fn from_rgba(w: i32, h: i32, rgba: &[u8]) -> Canvas {
        let px = rgba.chunks_exact(4).map(|c| [c[0], c[1], c[2], c[3]]).collect();
        Canvas { w, h, px }
    }

    pub fn to_rgba(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(self.px.len() * 4);
        for p in &self.px {
            out.extend_from_slice(p);
        }
        out
    }

    #[inline]
    fn idx(&self, x: i32, y: i32) -> Option<usize> {
        if x < 1 || y < 1 || x > self.w || y > self.h {
            return None;
        }
        Some(((self.h - y) * self.w + (x - 1)) as usize)
    }

    pub fn get(&self, x: i32, y: i32) -> Option<[u8; 4]> {
        self.idx(x, y).map(|i| self.px[i])
    }

    pub fn blend(&mut self, src: &Canvas, mode: Mode, x: i32, y: i32) {
        self.blend_with(src.w, src.h, |sx, sy| src.px[((src.h - sy) * src.w + (sx - 1)) as usize], mode, x, y);
    }

    pub fn blend_with(&mut self, sw: i32, sh: i32, get: impl Fn(i32, i32) -> [u8; 4], mode: Mode, x: i32, y: i32) {
        let x0 = x.max(1);
        let y0 = y.max(1);
        let x1 = (x + sw - 1).min(self.w);
        let y1 = (y + sh - 1).min(self.h);
        for dy in y0..=y1 {
            for dx in x0..=x1 {
                let sx = dx - x + 1;
                let sy = dy - y + 1;
                let di = ((self.h - dy) * self.w + (dx - 1)) as usize;
                let s = get(sx, sy);
                let d = self.px[di];
                self.px[di] = match mode {
                    Mode::Overlay => overlay_px(d, s),
                    Mode::Multiply => multiply_icon_px(d, s),
                };
            }
        }
    }

    pub fn multiply_color(&mut self, c: [u8; 4]) {
        for p in self.px.iter_mut() {
            *p = multiply_px(*p, c);
        }
    }

    pub fn map_colors(&mut self, m: &[f32; 20]) {
        for p in self.px.iter_mut() {
            let r = p[0] as f32;
            let g = p[1] as f32;
            let b = p[2] as f32;
            let a = p[3] as f32;
            let mut out = [0u8; 4];
            for c in 0..4 {
                let mut v = r * m[c];
                v += g * m[4 + c];
                v += b * m[8 + c];
                v += a * m[12 + c];
                v += 255.0f32 * m[16 + c];
                let r64 = v as f64;
                out[c] = if r64 <= 0.0 { 0 } else { (r64 + 0.5).floor().min(255.0) as u8 };
            }
            *p = out;
        }
    }

    pub fn draw_box(&mut self, c: [u8; 4], x1: i32, y1: i32, x2: i32, y2: i32) {
        let (xa, xb) = (x1.min(x2).max(1), x1.max(x2).min(self.w));
        let (ya, yb) = (y1.min(y2).max(1), y1.max(y2).min(self.h));
        for y in ya..=yb {
            for x in xa..=xb {
                let i = ((self.h - y) * self.w + (x - 1)) as usize;
                self.px[i] = c;
            }
        }
    }

    pub fn shift_wrap(&mut self, dx: i32, dy: i32) {
        if self.w <= 0 || self.h <= 0 {
            return;
        }
        let old = self.px.clone();
        for row in 0..self.h {
            for col in 0..self.w {
                let sc = (col - dx).rem_euclid(self.w);
                let sr = (row - dy).rem_euclid(self.h);
                self.px[(row * self.w + col) as usize] = old[(sr * self.w + sc) as usize];
            }
        }
    }

    pub fn pixel_text(&self, x: i32, y: i32) -> String {
        match self.get(x, y) {
            Some(p) if p[3] == 255 => format!("#{:02x}{:02x}{:02x}", p[0], p[1], p[2]),
            Some(p) if p[3] > 0 => format!("#{:02x}{:02x}{:02x}{:02x}", p[0], p[1], p[2], p[3]),
            _ => String::new(),
        }
    }
}
