use std::collections::{HashMap, HashSet};
use std::path::Path;

pub const SHEET_FRAMES: usize = 512;
pub const SHEET_COLS: usize = 32;
const REGION: i64 = 64;

pub struct State {
    pub dirs: u32,
    pub frames: u32,
    pub extra: Vec<String>,
}

pub struct Dmi {
    pub width: u32,
    pub height: u32,
    pub icon_w: u32,
    pub icon_h: u32,
    pub rgba: Vec<u8>,
    pub states: Vec<(String, State)>,
}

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

fn parse_description(desc: &str) -> (u32, u32, Vec<(String, State)>) {
    let mut iw = 32;
    let mut ih = 32;
    let mut states: Vec<(String, State)> = Vec::new();
    for line in desc.lines() {
        let s = line.trim();
        if let Some((k, v)) = s.split_once('=') {
            let k = k.trim();
            let v = v.trim();
            match k {
                "width" if states.is_empty() => iw = v.parse().unwrap_or(32),
                "height" if states.is_empty() => ih = v.parse().unwrap_or(32),
                "state" => {
                    let name = v.trim_matches('"').to_string();
                    states.push((name, State { dirs: 1, frames: 1, extra: Vec::new() }));
                }
                "dirs" if !states.is_empty() => states.last_mut().unwrap().1.dirs = v.parse().unwrap_or(1),
                "frames" if !states.is_empty() => states.last_mut().unwrap().1.frames = v.parse().unwrap_or(1),
                _ if !states.is_empty() => states.last_mut().unwrap().1.extra.push(format!("{} = {}", k, v)),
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
    if inter != 0 {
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
    for y in 0..h as usize {
        let base = y * (stride + 1);
        let f = raw[base];
        cur.copy_from_slice(&raw[base + 1..base + 1 + stride]);
        for i in 0..stride {
            let a = if i >= bpp { cur[i - bpp] as i32 } else { 0 };
            let b = prev[i] as i32;
            let c = if i >= bpp { prev[i - bpp] as i32 } else { 0 };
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
                    rgba[o + 3] = 255;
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
                    rgba[o + 3] = 255;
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
    let (iw, ih, states) = parse_description(&desc?);
    Some(Dmi { width: w, height: h, icon_w: iw, icon_h: ih, rgba, states })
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
    chunk(&mut out, b"IDAT", &miniz_oxide::deflate::compress_to_vec_zlib(&raw, 6));
    chunk(&mut out, b"IEND", &[]);
    out
}

fn text_lines(path: &Path) -> Vec<String> {
    match std::fs::read(path) {
        Ok(b) => String::from_utf8_lossy(&b).replace('\r', "").split('\n').filter(|l| !l.is_empty()).map(|l| l.to_string()).collect(),
        Err(_) => Vec::new(),
    }
}

pub struct BuildResult {
    pub sheets: usize,
    pub packed: usize,
    pub skipped: usize,
    pub bytes: usize,
}

pub fn build(icons_dir: &Path, gen_dir: &Path) -> Result<BuildResult, String> {
    let pal = text_lines(&gen_dir.join("palette.txt"));
    let tiles = text_lines(&gen_dir.join("tiles.txt"));
    if pal.is_empty() {
        return Err("palette.txt is empty or missing".into());
    }
    let mut rec_id: Vec<String> = Vec::with_capacity(pal.len());
    let mut states_used: HashMap<String, HashSet<String>> = HashMap::new();
    let mut mask_ids: HashSet<String> = HashSet::new();
    for line in pal.iter() {
        let f: Vec<&str> = line.split('\t').collect();
        let id = f.first().cloned().unwrap_or("").to_string();
        let st = f.get(1).cloned().unwrap_or("").to_string();
        if !id.is_empty() {
            states_used.entry(id.clone()).or_default().insert(st);
        }
        if let Some(fl) = f.get(14) {
            for fs in fl.split(';') {
                let p: Vec<&str> = fs.split(',').collect();
                if p.len() >= 3 && !p[2].is_empty() {
                    mask_ids.insert(p[2].to_string());
                }
            }
        }
        rec_id.push(id);
    }
    let mut placed: Vec<((i64, i64, i64), usize, Vec<usize>)> = Vec::new();
    for (i, line) in tiles.iter().enumerate() {
        let f: Vec<&str> = line.split('\t').collect();
        let c: Vec<i64> = f.first().unwrap_or(&"").split(',').filter_map(|v| v.trim().parse().ok()).collect();
        if c.len() < 3 {
            continue;
        }
        let mut idx = Vec::new();
        for col in [1usize, 2usize] {
            if let Some(s) = f.get(col) {
                for v in s.split(',') {
                    if let Ok(n) = v.trim().parse::<usize>() {
                        idx.push(n);
                    }
                }
            }
        }
        placed.push(((c[2], (c[1] - 1).div_euclid(REGION), (c[0] - 1).div_euclid(REGION)), i, idx));
    }
    placed.sort_by(|a, b| a.0.cmp(&b.0).then(a.1.cmp(&b.1)));
    let mut order: Vec<String> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    for (_, _, idx) in placed.iter() {
        for n in idx.iter() {
            if *n >= 1 && *n <= rec_id.len() {
                let id = &rec_id[*n - 1];
                if !id.is_empty() && seen.insert(id.clone()) {
                    order.push(id.clone());
                }
            }
        }
    }
    for id in rec_id.iter() {
        if !id.is_empty() && seen.insert(id.clone()) {
            order.push(id.clone());
        }
    }
    struct Item {
        id: String,
        dmi: Dmi,
    }
    let mut groups: Vec<((u32, u32), Vec<Item>)> = Vec::new();
    let mut skipped = 0;
    for id in order.iter() {
        if mask_ids.contains(id) {
            skipped += 1;
            continue;
        }
        let only_blank = states_used.get(id).map(|s| s.len() == 1 && s.contains("")).unwrap_or(false);
        if !only_blank {
            skipped += 1;
            continue;
        }
        let bytes = match std::fs::read(icons_dir.join(format!("{}.dmi", id))) {
            Ok(b) => b,
            Err(_) => {
                skipped += 1;
                continue;
            }
        };
        let d = match decode(&bytes) {
            Some(d) => d,
            None => {
                skipped += 1;
                continue;
            }
        };
        if d.states.len() != 1 || !d.states[0].0.is_empty() || d.states[0].1.dirs != 1 || d.icon_w == 0 || d.icon_h == 0 || d.width % d.icon_w != 0 {
            skipped += 1;
            continue;
        }
        let per_row = (d.width / d.icon_w) as usize;
        let rows = (d.height / d.icon_h) as usize;
        if (d.states[0].1.frames as usize) > per_row * rows || d.states[0].1.frames as usize > SHEET_FRAMES {
            skipped += 1;
            continue;
        }
        let key = (d.icon_w, d.icon_h);
        match groups.iter_mut().find(|g| g.0 == key) {
            Some(g) => g.1.push(Item { id: id.clone(), dmi: d }),
            None => groups.push((key, vec![Item { id: id.clone(), dmi: d }])),
        }
    }
    let sheet_dir = gen_dir.join("sheets");
    let _ = std::fs::remove_dir_all(&sheet_dir);
    std::fs::create_dir_all(&sheet_dir).map_err(|e| format!("cannot create {}: {}", sheet_dir.display(), e))?;
    let mut index: Vec<String> = Vec::new();
    let mut sheet_no = 0usize;
    let mut packed = 0usize;
    let mut total_bytes = 0usize;
    for ((iw, ih), items) in groups.iter() {
        let (iw, ih) = (*iw as usize, *ih as usize);
        let mut start = 0;
        while start < items.len() {
            let mut end = start;
            let mut frames = 0usize;
            while end < items.len() {
                let f = items[end].dmi.states[0].1.frames as usize;
                if frames + f > SHEET_FRAMES && end > start {
                    break;
                }
                frames += f;
                end += 1;
            }
            sheet_no += 1;
            let cols = SHEET_COLS.min(frames.max(1));
            let rows = frames.div_ceil(cols);
            let w = cols * iw;
            let h = rows * ih;
            let mut rgba = vec![0u8; w * h * 4];
            let mut desc = format!("# BEGIN DMI\nversion = 4.0\n\twidth = {}\n\theight = {}\n", iw, ih);
            let mut k = 0usize;
            for it in items[start..end].iter() {
                let st = &it.dmi.states[0].1;
                desc.push_str(&format!("state = \"{}\"\n\tdirs = 1\n\tframes = {}\n", it.id, st.frames));
                for e in st.extra.iter() {
                    desc.push('\t');
                    desc.push_str(e);
                    desc.push('\n');
                }
                let per_row = it.dmi.width as usize / iw;
                for fr in 0..st.frames as usize {
                    let sx = (fr % per_row) * iw;
                    let sy = (fr / per_row) * ih;
                    let dx = (k % cols) * iw;
                    let dy = (k / cols) * ih;
                    for y in 0..ih {
                        let so = ((sy + y) * it.dmi.width as usize + sx) * 4;
                        let dofs = ((dy + y) * w + dx) * 4;
                        rgba[dofs..dofs + iw * 4].copy_from_slice(&it.dmi.rgba[so..so + iw * 4]);
                    }
                    k += 1;
                }
                index.push(format!("{}\t{}", it.id, sheet_no));
                packed += 1;
            }
            desc.push_str("# END DMI\n");
            let png = encode(w as u32, h as u32, &rgba, &desc);
            total_bytes += png.len();
            std::fs::write(sheet_dir.join(format!("s{}.dmi", sheet_no)), &png).map_err(|e| format!("cannot write sheet {}: {}", sheet_no, e))?;
            start = end;
        }
    }
    let idx_text = format!("sheets\t{}\n{}", sheet_no, index.join("\n"));
    std::fs::write(gen_dir.join("sheets.txt"), idx_text).map_err(|e| format!("cannot write sheets.txt: {}", e))?;
    Ok(BuildResult { sheets: sheet_no, packed, skipped, bytes: total_bytes })
}
