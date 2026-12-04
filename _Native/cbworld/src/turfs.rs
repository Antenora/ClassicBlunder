use crate::byond::{self, TypeTest, V};
use crate::format::{Reader, Val, KIND_CUSTOM_TURFS};
use crate::values::{Dec, Enc, T_TURF};
use std::collections::HashMap;

pub const BASE_VARS: [&str; 8] = ["Health", "Level", "Builder", "FlyOverAble", "isOutside", "isUnderwater", "Destructable", "EdgeOptOut"];
pub const CUSTOM_VARS: [&str; 5] = ["icon", "icon_state", "density", "opacity", "Roof"];

pub struct TurfSave {
    pub enc: Enc,
    pub custom: bool,
    pub id_type: u32,
    pub base_ids: Vec<u32>,
    pub custom_ids: Vec<u32>,
    pub id_def: u32,
    pub skipped: u32,
}

impl TurfSave {
    pub fn new(kind: u8, icon_dir: String) -> TurfSave {
        TurfSave {
            enc: Enc::new(kind, icon_dir),
            custom: kind == KIND_CUSTOM_TURFS,
            id_type: byond::str_id("type"),
            base_ids: BASE_VARS.iter().map(|s| byond::str_id(s)).collect(),
            custom_ids: CUSTOM_VARS.iter().map(|s| byond::str_id(s)).collect(),
            id_def: byond::str_id("custom_def"),
            skipped: 0,
        }
    }

    fn num_or_zero(v: &V) -> f32 {
        if byond::is_num(v) { byond::num(v) } else { 0.0 }
    }

    pub fn rows(&mut self, items: &[V]) -> Result<u32, String> {
        self.enc.begin_call();
        let mut n = 0u32;
        for t in items.iter() {
            if byond::type_byte(t) != T_TURF {
                self.skipped += 1;
                continue;
            }
            let tv = byond::read(t, self.id_type);
            let p = byond::xyz(t);
            if p.x <= 0 || p.y <= 0 || p.z <= 0 {
                self.skipped += 1;
                continue;
            }
            let pi = self.enc.path_idx(&tv);
            let mut vals: Vec<Val> = Vec::with_capacity(14);
            if self.custom {
                for (i, id) in self.custom_ids.clone().iter().enumerate() {
                    let v = byond::read(t, *id);
                    let e = self.enc.value(t, CUSTOM_VARS[i], &v);
                    byond::release(&v);
                    vals.push(e?);
                }
            }
            let health = byond::read(t, self.base_ids[0]);
            let h = TurfSave::num_or_zero(&health) as f64;
            byond::release(&health);
            vals.push(Val::Num((h + 0.5).floor() as f32));
            let level = byond::read(t, self.base_ids[1]);
            vals.push(Val::Num(TurfSave::num_or_zero(&level)));
            byond::release(&level);
            for i in 2..BASE_VARS.len() {
                let v = byond::read(t, self.base_ids[i]);
                let e = self.enc.value(t, BASE_VARS[i], &v);
                byond::release(&v);
                vals.push(e?);
            }
            if self.custom {
                let d = byond::read(t, self.id_def);
                let e = self.enc.value(t, "custom_def", &d);
                byond::release(&d);
                vals.push(e?);
            }
            let w = &mut self.enc.w;
            w.u32(pi);
            w.u16(p.x as u16);
            w.u16(p.y as u16);
            w.u16(p.z as u16);
            for v in vals.iter() {
                w.val(v);
            }
            w.rows += 1;
            n += 1;
        }
        Ok(n)
    }
}

pub struct TurfLoad {
    pub reader: Reader,
    pub offsets: Vec<usize>,
    pub custom: bool,
    pub icon_dir: String,
    pub path_vals: HashMap<u32, V>,
    pub matrix_path: V,
    pub rng: u64,
    pub offmap: u32,
    pub failed: u32,
}

pub struct Row {
    pub path: u32,
    pub x: i32,
    pub y: i32,
    pub z: i32,
    pub vals: Vec<Val>,
}

impl TurfLoad {
    pub fn open(path: &str, kind: u8, icon_dir: String, matrix_path: V) -> Result<TurfLoad, String> {
        let reader = Reader::open(path, kind)?;
        let per_row = if kind == KIND_CUSTOM_TURFS { 14 } else { 8 };
        let mut offsets = Vec::with_capacity(reader.rows as usize);
        let nstr = reader.strings.len() as u32;
        {
            let mut c = reader.cursor(reader.body_start);
            for _ in 0..reader.rows {
                offsets.push(c.pos);
                let pi = c.u32()?;
                if pi >= nstr {
                    return Err(format!("{} row {} names a missing type", path, offsets.len()));
                }
                c.u16()?;
                c.u16()?;
                c.u16()?;
                for _ in 0..per_row {
                    c.val(nstr)?;
                }
            }
            if c.pos != reader.body_end {
                return Err(format!("{} has {} unread bytes after its rows", path, reader.body_end - c.pos));
            }
        }
        let seed = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_nanos() as u64).unwrap_or(0x9E37_79B9_7F4A_7C15);
        Ok(TurfLoad {
            reader,
            offsets,
            custom: kind == KIND_CUSTOM_TURFS,
            icon_dir,
            path_vals: HashMap::new(),
            matrix_path,
            rng: seed | 1,
            offmap: 0,
            failed: 0,
        })
    }


    fn row(&self, i: usize) -> Result<Row, String> {
        let per_row = if self.custom { 14 } else { 8 };
        let nstr = self.reader.strings.len() as u32;
        let mut c = self.reader.cursor(self.offsets[i]);
        let path = c.u32()?;
        let x = c.u16()? as i32;
        let y = c.u16()? as i32;
        let z = c.u16()? as i32;
        let mut vals = Vec::with_capacity(per_row);
        for _ in 0..per_row {
            vals.push(c.val(nstr)?);
        }
        Ok(Row { path, x, y, z, vals })
    }

    pub fn rows(&mut self, start: usize, count: usize) -> Result<(Vec<V>, Vec<V>, Vec<String>), String> {
        let end = (start + count).min(self.offsets.len());
        let base_ids: Vec<u32> = BASE_VARS.iter().map(|s| byond::str_id(s)).collect();
        let custom_ids: Vec<u32> = CUSTOM_VARS.iter().map(|s| byond::str_id(s)).collect();
        let id_def = byond::str_id("custom_def");
        let id_contents = byond::str_id("contents");
        let id_builder = byond::str_id("Builder");
        let id_icon_state = byond::str_id("icon_state");
        let stars = TypeTest::new("/turf/Special/EventStars");
        let obj_turfs = TypeTest::new("/obj/Turfs");
        let mut created = Vec::with_capacity(end.saturating_sub(start));
        let mut dels = Vec::new();
        let rows: Vec<Row> = (start..end).map(|i| self.row(i)).collect::<Result<Vec<Row>, String>>()?;
        let mut path_vals = std::mem::take(&mut self.path_vals);
        let mut rng = self.rng;
        let mut offmap = 0u32;
        let mut failed = 0u32;
        let mut problems = Vec::new();
        {
            let mut dec = Dec {
                r: &self.reader,
                icon_dir: self.icon_dir.clone(),
                matrix_path: self.matrix_path,
                path_vals: &mut path_vals,
                str_vals: HashMap::new(),
                rsc_vals: HashMap::new(),
                created: None,
                problems: Vec::new(),
            };
            for row in rows.iter() {
                let loc = byond::locate(row.x, row.y, row.z);
                if byond::is_null(&loc) {
                    offmap += 1;
                    continue;
                }
                let tp = dec.path(row.path);
                if byond::is_null(&tp) {
                    failed += 1;
                    continue;
                }
                let t = byond::new_object(&tp, &[loc]);
                if byond::is_null(&t) {
                    failed += 1;
                    continue;
                }
                let base_at = if self.custom {
                    for (i, id) in custom_ids.iter().enumerate() {
                        dec.write(&t, *id, &row.vals[i]);
                    }
                    CUSTOM_VARS.len()
                } else {
                    0
                };
                for (i, id) in base_ids.iter().enumerate() {
                    dec.write(&t, *id, &row.vals[base_at + i]);
                }
                if self.custom {
                    match &row.vals[base_at + BASE_VARS.len()] {
                        Val::Str(i) => {
                            let d = dec.string(*i);
                            byond::write(&t, id_def, &d);
                        }
                        _ => {
                            let d = byond::make_str("");
                            byond::write(&t, id_def, &d);
                            byond::release(&d);
                        }
                    }
                } else {
                    if stars.test(&t) {
                        rng ^= rng << 13;
                        rng ^= rng >> 7;
                        rng ^= rng << 17;
                        let n = (rng % 2500) as u32 + 1;
                        let s = byond::make_str(&n.to_string());
                        byond::write(&t, id_icon_state, &s);
                        byond::release(&s);
                    }
                    let cl = byond::read(&t, id_contents);
                    let ci = byond::list_items(&cl);
                    for o in ci.iter() {
                        if obj_turfs.test(o) {
                            let b = byond::read(o, id_builder);
                            if !byond::is_true(&b) {
                                dels.push(*o);
                            }
                            byond::release(&b);
                        }
                    }
                    byond::release_special_items(&cl, &ci);
                    byond::release(&cl);
                }
                created.push(t);
            }
            dec.finish();
            problems.append(&mut dec.problems);
        }
        self.path_vals = path_vals;
        self.rng = rng;
        self.offmap += offmap;
        self.failed += failed;
        Ok((created, dels, problems))
    }

}
