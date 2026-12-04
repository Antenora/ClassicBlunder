use crate::byond::{self, V};
use std::collections::HashMap;

fn lines(path: &str) -> Option<Vec<String>> {
    let b = std::fs::read(path).ok()?;
    Some(String::from_utf8_lossy(&b).replace('\r', "").split('\n').map(|l| l.to_string()).collect::<Vec<_>>())
}

fn num(s: &str) -> f32 {
    s.trim().parse::<f32>().unwrap_or(0.0)
}

pub struct PaletteInputs {
    pub palette_path: String,
    pub sheets_path: String,
    pub sheet_res: Vec<V>,
    pub icons: V,
    pub image_type: V,
    pub matrix_type: V,
}

fn icon_load(inp: &PaletteInputs, id: &str) -> V {
    let name = byond::make_str(id);
    let r = byond::call_global("MapVisIconLoad", &[name, inp.icons]);
    byond::release(&name);
    r
}

fn new_image(inp: &PaletteInputs, res: V, state: &str) -> V {
    let s = byond::make_str(state);
    let img = byond::new_object(&inp.image_type, &[res, V::NULL, s]);
    byond::release(&s);
    img
}

pub fn build(inp: &PaletteInputs) -> Result<Vec<V>, String> {
    let mut file_cache: HashMap<String, V> = HashMap::new();
    let mut out = Vec::new();
    let r = build_into(inp, &mut file_cache, &mut out);
    for v in file_cache.values() {
        byond::release(v);
    }
    match r {
        Ok(()) => Ok(out),
        Err(e) => {
            byond::release_all(&out);
            Err(e)
        }
    }
}

fn build_into(inp: &PaletteInputs, file_cache: &mut HashMap<String, V>, out: &mut Vec<V>) -> Result<(), String> {
    let mut pal = lines(&inp.palette_path).ok_or("the saved visuals are incomplete")?;
    while pal.last().map(|l| l.is_empty()).unwrap_or(false) {
        pal.pop();
    }
    let mut sheet_of: HashMap<String, usize> = HashMap::new();
    if let Some(idx) = lines(&inp.sheets_path) {
        for l in idx.iter().skip(1) {
            if let Some((id, n)) = l.split_once('\t') {
                if let Ok(n) = n.trim().parse::<usize>() {
                    if n >= 1 && n <= inp.sheet_res.len() {
                        sheet_of.insert(id.to_string(), n - 1);
                    }
                }
            }
        }
    }
    let ids: Vec<u32> = ["dir", "layer", "plane", "pixel_x", "pixel_y", "pixel_w", "pixel_z", "alpha", "blend_mode", "appearance_flags"].iter().map(|n| byond::str_id(n)).collect();
    let id_color = byond::str_id("color");
    let id_transform = byond::str_id("transform");
    out.reserve(pal.len());
    for line in pal.iter() {
        let f: Vec<&str> = line.split('\t').collect();
        if f.len() < 15 {
            return Err("a saved appearance is damaged".into());
        }
        let id = f[0];
        let img = if let Some(sn) = sheet_of.get(id) {
            if !f[1].is_empty() {
                return Err(format!("saved appearance {} names state {} inside a sheet", id, f[1]));
            }
            new_image(inp, inp.sheet_res[*sn], id)
        } else {
            let res = if id.is_empty() {
                V::NULL
            } else if let Some(r) = file_cache.get(id) {
                *r
            } else {
                let r = icon_load(inp, id);
                if byond::is_num(&r) && byond::num(&r) == 0.0 {
                    return Err(format!("saved icon {} is missing", id));
                }
                file_cache.insert(id.to_string(), r);
                r
            };
            new_image(inp, res, f[1])
        };
        if byond::is_null(&img) {
            return Err("could not create an image".into());
        }
        out.push(img);
        for (i, vid) in ids.iter().enumerate() {
            byond::write(&img, *vid, &byond::make_num(num(f[2 + i])));
        }
        let col = f[12];
        if !col.is_empty() {
            let c = if let Some(m) = col.strip_prefix('m') {
                let vals: Vec<V> = m.split(',').map(|v| byond::make_num(num(v))).collect();
                byond::new_list(&vals)
            } else {
                byond::make_str(col)
            };
            byond::write(&img, id_color, &c);
            byond::release(&c);
        }
        if !f[13].is_empty() {
            let tm: Vec<V> = f[13].split(',').map(|v| byond::make_num(num(v))).collect();
            if tm.len() == 6 {
                let m = byond::new_object(&inp.matrix_type, &tm);
                byond::write(&img, id_transform, &m);
                byond::release(&m);
            }
        }
        if !f[14].is_empty() {
            for fs in f[14].split(';') {
                let p: Vec<&str> = fs.split(',').collect();
                if p.len() < 4 {
                    return Err("a saved mask is damaged".into());
                }
                let fres = if let Some(r) = file_cache.get(p[2]) {
                    *r
                } else {
                    let r = icon_load(inp, p[2]);
                    if byond::is_num(&r) && byond::num(&r) == 0.0 {
                        return Err(format!("saved mask icon {} is missing", p[2]));
                    }
                    file_cache.insert(p[2].to_string(), r);
                    r
                };
                let done = byond::call_global("MapVisAddMask", &[img, fres, byond::make_num(num(p[0])), byond::make_num(num(p[1])), byond::make_num(num(p[3]))]);
                byond::release(&done);
            }
        }
    }
    Ok(())
}
