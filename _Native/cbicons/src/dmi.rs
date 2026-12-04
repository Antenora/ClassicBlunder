pub struct State {
    pub name: String,
    pub dirs: u32,
    pub frames: u32,
    pub movement: bool,
    pub first: usize,
}

pub struct Dmi {
    pub width: u32,
    pub icon_w: u32,
    pub icon_h: u32,
    pub rgba: Vec<u8>,
    pub states: Vec<State>,
}

const DIR_ORDER: [u32; 8] = [2, 1, 4, 8, 6, 10, 5, 9];

fn be32(b: &[u8]) -> u32 {
    u32::from_be_bytes([b[0], b[1], b[2], b[3]])
}

fn paeth(a: i32, b: i32, c: i32) -> i32 {
    let p = a + b - c;
    let (pa, pb, pc) = ((p - a).abs(), (p - b).abs(), (p - c).abs());
    if pa <= pb && pa <= pc {
        a
    } else if pb <= pc {
        b
    } else {
        c
    }
}

fn parse_description(desc: &str) -> (u32, u32, Vec<State>) {
    let mut iw = 32;
    let mut ih = 32;
    let mut states: Vec<State> = Vec::new();
    for line in desc.lines() {
        let s = line.trim();
        if let Some((k, v)) = s.split_once('=') {
            let k = k.trim();
            let v = v.trim();
            match k {
                "width" if states.is_empty() => iw = v.parse().unwrap_or(32),
                "height" if states.is_empty() => ih = v.parse().unwrap_or(32),
                "state" => {
                    let name = v.strip_prefix('"').and_then(|t| t.strip_suffix('"')).unwrap_or(v).to_string();
                    states.push(State { name, dirs: 1, frames: 1, movement: false, first: 0 });
                }
                "dirs" => {
                    if let Some(st) = states.last_mut() {
                        st.dirs = v.parse().unwrap_or(1).max(1);
                    }
                }
                "frames" => {
                    if let Some(st) = states.last_mut() {
                        st.frames = v.parse().unwrap_or(1).max(1);
                    }
                }
                "movement" => {
                    if let Some(st) = states.last_mut() {
                        st.movement = v != "0";
                    }
                }
                _ => {}
            }
        }
    }
    (iw, ih, states)
}

pub fn decode(bytes: &[u8]) -> Option<Dmi> {
    if bytes.len() < 8 || &bytes[..8] != b"\x89PNG\r\n\x1a\n" {
        return None;
    }
    let mut pos = 8;
    let mut ihdr: Option<(u32, u32, u8, u8, u8)> = None;
    let mut idat = Vec::new();
    let mut plte: Vec<u8> = Vec::new();
    let mut trns: Vec<u8> = Vec::new();
    let mut desc: Option<String> = None;
    while pos + 12 <= bytes.len() {
        let len = be32(&bytes[pos..]) as usize;
        if pos + 12 + len > bytes.len() {
            return None;
        }
        let ty = &bytes[pos + 4..pos + 8];
        let data = &bytes[pos + 8..pos + 8 + len];
        match ty {
            b"IHDR" if len >= 13 => ihdr = Some((be32(data), be32(&data[4..]), data[8], data[9], data[12])),
            b"IDAT" => idat.extend_from_slice(data),
            b"PLTE" => plte = data.to_vec(),
            b"tRNS" => trns = data.to_vec(),
            b"zTXt" => {
                if let Some(z) = data.iter().position(|c| *c == 0) {
                    if &data[..z] == b"Description" && z + 2 <= data.len() {
                        if let Ok(t) = miniz_oxide::inflate::decompress_to_vec_zlib(&data[z + 2..]) {
                            desc = Some(String::from_utf8_lossy(&t).into_owned());
                        }
                    }
                }
            }
            b"tEXt" => {
                if let Some(z) = data.iter().position(|c| *c == 0) {
                    if &data[..z] == b"Description" {
                        desc = Some(String::from_utf8_lossy(&data[z + 1..]).into_owned());
                    }
                }
            }
            _ => {}
        }
        pos += 12 + len;
    }
    let (w, h, depth, ctype, inter) = ihdr?;
    if inter != 0 || w == 0 || h == 0 {
        return None;
    }
    let small = depth < 8 && (ctype == 3 || ctype == 0) && (depth == 1 || depth == 2 || depth == 4);
    if depth != 8 && !small {
        return None;
    }
    let bpp: usize = match ctype {
        6 => 4,
        2 => 3,
        3 => 1,
        0 => 1,
        4 => 2,
        _ => return None,
    };
    let raw = miniz_oxide::inflate::decompress_to_vec_zlib(&idat).ok()?;
    let stride = if small { (w as usize * depth as usize).div_ceil(8) } else { w as usize * bpp };
    let dmask: u32 = (1u32 << depth.min(8)) - 1;
    if raw.len() < (stride + 1) * h as usize {
        return None;
    }
    let mut cur = vec![0u8; stride];
    let mut prev = vec![0u8; stride];
    let mut rgba = vec![0u8; w as usize * h as usize * 4];
    let fb = if small { 1 } else { bpp };
    for y in 0..h as usize {
        let base = y * (stride + 1);
        let f = raw[base];
        cur.copy_from_slice(&raw[base + 1..base + 1 + stride]);
        for i in 0..stride {
            let a = if i >= fb { cur[i - fb] as i32 } else { 0 };
            let b = prev[i] as i32;
            let c = if i >= fb { prev[i - fb] as i32 } else { 0 };
            let x = cur[i] as i32;
            cur[i] = match f {
                0 => x,
                1 => x + a,
                2 => x + b,
                3 => x + ((a + b) >> 1),
                4 => x + paeth(a, b, c),
                _ => return None,
            } as u8;
        }
        for x in 0..w as usize {
            let o = (y * w as usize + x) * 4;
            if small {
                let bit = x * depth as usize;
                let shift = 8 - depth as usize - (bit % 8);
                let v = ((cur[bit / 8] as u32) >> shift) & dmask;
                if ctype == 3 {
                    let i = v as usize;
                    if i * 3 + 3 > plte.len() {
                        return None;
                    }
                    rgba[o..o + 3].copy_from_slice(&plte[i * 3..i * 3 + 3]);
                    rgba[o + 3] = if i < trns.len() { trns[i] } else { 255 };
                } else {
                    let g = (v * 255 / dmask) as u8;
                    rgba[o] = g;
                    rgba[o + 1] = g;
                    rgba[o + 2] = g;
                    let tv = if trns.len() >= 2 { Some(u16::from_be_bytes([trns[0], trns[1]]) as u32) } else { None };
                    rgba[o + 3] = if tv == Some(v) { 0 } else { 255 };
                }
                continue;
            }
            match ctype {
                6 => rgba[o..o + 4].copy_from_slice(&cur[x * 4..x * 4 + 4]),
                2 => {
                    rgba[o..o + 3].copy_from_slice(&cur[x * 3..x * 3 + 3]);
                    let keyed = trns.len() >= 6 && rgba[o..o + 3].iter().zip(trns.chunks(2)).all(|(c, t)| *c as u16 == u16::from_be_bytes([t[0], t[1]]));
                    rgba[o + 3] = if keyed { 0 } else { 255 };
                }
                3 => {
                    let i = cur[x] as usize;
                    if i * 3 + 3 > plte.len() {
                        return None;
                    }
                    rgba[o..o + 3].copy_from_slice(&plte[i * 3..i * 3 + 3]);
                    rgba[o + 3] = if i < trns.len() { trns[i] } else { 255 };
                }
                0 => {
                    rgba[o] = cur[x];
                    rgba[o + 1] = cur[x];
                    rgba[o + 2] = cur[x];
                    let tv = if trns.len() >= 2 { Some(u16::from_be_bytes([trns[0], trns[1]])) } else { None };
                    rgba[o + 3] = if tv == Some(cur[x] as u16) { 0 } else { 255 };
                }
                _ => {
                    rgba[o] = cur[x * 2];
                    rgba[o + 1] = cur[x * 2];
                    rgba[o + 2] = cur[x * 2];
                    rgba[o + 3] = cur[x * 2 + 1];
                }
            }
        }
        std::mem::swap(&mut cur, &mut prev);
    }
    let (iw, ih, mut states) = match desc {
        Some(d) if d.contains("# BEGIN DMI") => parse_description(&d),
        _ => (w, h, vec![State { name: String::new(), dirs: 1, frames: 1, movement: false, first: 0 }]),
    };
    if iw == 0 || ih == 0 || w % iw != 0 {
        return None;
    }
    let mut n = 0usize;
    for st in states.iter_mut() {
        st.first = n;
        n += (st.dirs * st.frames) as usize;
    }
    Some(Dmi { width: w, icon_w: iw, icon_h: ih, rgba, states })
}

impl Dmi {
    pub fn find(&self, name: &str) -> Option<&State> {
        self.states.iter().find(|s| s.name == name && !s.movement).or_else(|| self.states.iter().find(|s| s.name == name))
    }

    pub fn image_index(&self, st: &State, dir: u32, frame: u32) -> usize {
        let di = if st.dirs > 1 { DIR_ORDER.iter().position(|d| *d == dir).filter(|p| (*p as u32) < st.dirs).unwrap_or(0) } else { 0 };
        let f = frame.clamp(1, st.frames) - 1;
        st.first + (f * st.dirs) as usize + di
    }

    pub fn origin(&self, index: usize) -> Option<(usize, usize)> {
        let cols = (self.width / self.icon_w) as usize;
        if cols == 0 {
            return None;
        }
        let total_rows = self.rgba.len() / (self.width as usize * 4) / self.icon_h as usize;
        let (cx, cy) = (index % cols, index / cols);
        if cy >= total_rows {
            return None;
        }
        Some((cx * self.icon_w as usize, cy * self.icon_h as usize))
    }

    #[inline]
    pub fn pixel_at(&self, ox: usize, oy: usize, sx: i32, sy: i32) -> [u8; 4] {
        let row = oy + (self.icon_h as i32 - sy) as usize;
        let col = ox + (sx - 1) as usize;
        let o = (row * self.width as usize + col) * 4;
        [self.rgba[o], self.rgba[o + 1], self.rgba[o + 2], self.rgba[o + 3]]
    }

    pub fn image(&self, index: usize) -> Option<Vec<u8>> {
        let cols = (self.width / self.icon_w) as usize;
        if cols == 0 {
            return None;
        }
        let total_rows = self.rgba.len() / (self.width as usize * 4) / self.icon_h as usize;
        let (cx, cy) = (index % cols, index / cols);
        if cy >= total_rows {
            return None;
        }
        let iw = self.icon_w as usize;
        let ih = self.icon_h as usize;
        let mut out = vec![0u8; iw * ih * 4];
        for y in 0..ih {
            let src = ((cy * ih + y) * self.width as usize + cx * iw) * 4;
            out[y * iw * 4..(y + 1) * iw * 4].copy_from_slice(&self.rgba[src..src + iw * 4]);
        }
        Some(out)
    }
}

fn chunk(out: &mut Vec<u8>, ty: &[u8], data: &[u8]) {
    out.extend_from_slice(&(data.len() as u32).to_be_bytes());
    let start = out.len();
    out.extend_from_slice(ty);
    out.extend_from_slice(data);
    let crc = crc32(&out[start..]);
    out.extend_from_slice(&crc.to_be_bytes());
}

fn crc32(data: &[u8]) -> u32 {
    let mut c: u32 = 0xffff_ffff;
    for b in data {
        c ^= *b as u32;
        for _ in 0..8 {
            c = if c & 1 != 0 { 0xedb8_8320 ^ (c >> 1) } else { c >> 1 };
        }
    }
    !c
}

pub fn encode(w: u32, h: u32, rgba: &[u8], desc: &str) -> Vec<u8> {
    let mut raw = Vec::with_capacity((w as usize * 4 + 1) * h as usize);
    for y in 0..h as usize {
        raw.push(0);
        raw.extend_from_slice(&rgba[y * w as usize * 4..(y + 1) * w as usize * 4]);
    }
    let mut out = Vec::new();
    out.extend_from_slice(b"\x89PNG\r\n\x1a\n");
    let mut ihdr = Vec::new();
    ihdr.extend_from_slice(&w.to_be_bytes());
    ihdr.extend_from_slice(&h.to_be_bytes());
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]);
    chunk(&mut out, b"IHDR", &ihdr);
    let mut z = b"Description\0\0".to_vec();
    z.extend_from_slice(&miniz_oxide::deflate::compress_to_vec_zlib(desc.as_bytes(), 6));
    chunk(&mut out, b"zTXt", &z);
    chunk(&mut out, b"IDAT", &miniz_oxide::deflate::compress_to_vec_zlib(&raw, 1));
    chunk(&mut out, b"IEND", &[]);
    out
}

pub fn encode_rows(w: u32, h: u32, rgba: &[u8], desc: &str) -> Vec<u8> {
    let stride = w as usize * 4;
    let mut raw = Vec::with_capacity((stride + 1) * h as usize);
    for y in 0..h as usize {
        let row = &rgba[y * stride..(y + 1) * stride];
        raw.push(1);
        raw.extend_from_slice(&row[..4.min(stride)]);
        for i in 4..stride {
            raw.push(row[i].wrapping_sub(row[i - 4]));
        }
    }
    let mut out = Vec::new();
    out.extend_from_slice(b"\x89PNG\r\n\x1a\n");
    let mut ihdr = Vec::new();
    ihdr.extend_from_slice(&w.to_be_bytes());
    ihdr.extend_from_slice(&h.to_be_bytes());
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]);
    chunk(&mut out, b"IHDR", &ihdr);
    let mut z = b"Description\0\0".to_vec();
    z.extend_from_slice(&miniz_oxide::deflate::compress_to_vec_zlib(desc.as_bytes(), 6));
    chunk(&mut out, b"zTXt", &z);
    chunk(&mut out, b"IDAT", &miniz_oxide::deflate::compress_to_vec_zlib(&raw, 1));
    chunk(&mut out, b"IEND", &[]);
    out
}

pub fn encode_sheet(icon_w: u32, icon_h: u32, images: &[(String, Vec<u8>)]) -> Vec<u8> {
    let n = images.len().max(1);
    let cols = n.min(16);
    let rows = n.div_ceil(cols);
    let w = cols as u32 * icon_w;
    let h = rows as u32 * icon_h;
    let mut rgba = vec![0u8; (w * h * 4) as usize];
    let mut desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\n", icon_w, icon_h);
    for (k, (name, px)) in images.iter().enumerate() {
        desc.push_str(&format!("state = \"{}\"\n\tdirs = 1\n\tframes = 1\n", name));
        let (cx, cy) = (k % cols, k / cols);
        let iw = icon_w as usize;
        for y in 0..icon_h as usize {
            let dst = ((cy * icon_h as usize + y) * w as usize + cx * iw) * 4;
            rgba[dst..dst + iw * 4].copy_from_slice(&px[y * iw * 4..(y + 1) * iw * 4]);
        }
    }
    desc.push_str("# END DMI\n");
    encode(w, h, &rgba, &desc)
}
