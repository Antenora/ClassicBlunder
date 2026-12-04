use crate::byond::{self, V};
use crate::format::{Reader, Val, KIND_OBJECTS};
use crate::values::{Dec, Enc, T_LIST, T_OBJ};
use std::collections::HashMap;

#[derive(Clone)]
pub enum Init {
    Null,
    Key(u8, u32),
    Text(String),
    Matrix([f32; 6]),
    Other,
}

pub struct Field {
    pub name: String,
    pub id: u32,
    pub init: Init,
}

pub const WHOLE_OBJECT: u16 = 0xFFFF;

pub struct ObjSave {
    pub whole: u32,
    pub enc: Enc,
    pub schemas: HashMap<u64, Vec<Field>>,
    pub id_type: u32,
    pub vars_saved: u64,
    pub skipped: u32,
}

impl ObjSave {
    pub fn new(icon_dir: String, all: &[V]) -> ObjSave {
        let mut enc = Enc::new(KIND_OBJECTS, icon_dir);
        let mut i = 0u32;
        for o in all.iter() {
            if byond::type_byte(o) == T_OBJ {
                enc.obj_index.entry(o.key()).or_insert(i);
                i += 1;
            }
        }
        ObjSave { whole: 0, enc, schemas: HashMap::new(), id_type: byond::str_id("type"), vars_saved: 0, skipped: 0 }
    }

    fn schema(&mut self, o: &V, tk: u64) -> Result<(), String> {
        if self.schemas.contains_key(&tk) {
            return Ok(());
        }
        let r = byond::call_global("WorldSaveSchema", &[*o]);
        if !byond::is_list(&r) {
            byond::release(&r);
            return Err("WorldSaveSchema did not return a list".into());
        }
        let items = byond::list_items(&r);
        let mut fields = Vec::with_capacity(items.len() / 2);
        let mut text = byond::Text::new();
        let mut i = 0;
        while i + 1 < items.len() {
            let name = text.string(&items[i]);
            let iv = items[i + 1];
            let init = if byond::is_null(&iv) {
                Init::Null
            } else if byond::is_str(&iv) {
                Init::Text(text.string(&iv))
            } else if byond::is_num(&iv) || crate::values::is_path_type(byond::type_byte(&iv)) || byond::type_byte(&iv) == crate::values::T_RSC {
                Init::Key(iv.t, iv.d)
            } else if self.enc.matrix.test.test(&iv) {
                Init::Matrix(self.enc.matrix.read(&iv))
            } else {
                Init::Other
            };
            fields.push(Field { id: byond::str_id(&name), name, init });
            i += 2;
        }
        byond::release(&r);
        self.schemas.insert(tk, fields);
        Ok(())
    }

    fn pick(&mut self, o: &V, name: &str, v: &V, init: &Init, identity: &[f32; 6]) -> Result<Option<Val>, String> {
        if byond::is_list(v) {
            if byond::type_byte(v) != T_LIST {
                let li = byond::list_items(v);
                let empty = li.is_empty();
                byond::release_special_items(v, &li);
                if empty {
                    return Ok(None);
                }
                return Ok(self.enc.blob(o, name));
            }
            return self.enc.value(o, name, v).map(Some);
        }
        if byond::is_null(v) {
            return Ok(if matches!(init, Init::Null) { None } else { Some(Val::Null) });
        }
        if self.enc.matrix.test.test(v) {
            let m = self.enc.matrix.read(v);
            let same = match init {
                Init::Matrix(b) => m == *b,
                Init::Null => m == *identity,
                _ => false,
            };
            if same {
                return Ok(None);
            }
            return Ok(Some(Val::Matrix(m)));
        }
        let same = match init {
            Init::Key(t, d) => v.t == *t && v.d == *d,
            Init::Text(s) => byond::is_str(v) && self.enc.text.string(v) == *s,
            _ => false,
        };
        if same {
            return Ok(None);
        }
        self.enc.value(o, name, v).map(Some)
    }

    pub fn rows(&mut self, items: &[V]) -> Result<u32, String> {
        self.enc.begin_call();
        let mut n = 0u32;
        let identity = [1f32, 0.0, 0.0, 0.0, 1.0, 0.0];
        for o in items.iter() {
            if byond::type_byte(o) != T_OBJ {
                self.skipped += 1;
                continue;
            }
            let tv = byond::read(o, self.id_type);
            let tk = tv.key();
            self.schema(o, tk)?;
            let pi = self.enc.path_idx(&tv);
            let blobs_before = self.enc.blobs;
            let mut out: Vec<(u32, Val)> = Vec::new();
            let nfields = self.schemas.get(&tk).map(|f| f.len()).unwrap_or(0);
            for fi in 0..nfields {
                let (name, id, init) = {
                    let f = &self.schemas[&tk][fi];
                    (f.name.clone(), f.id, f.init.clone())
                };
                let v = byond::read(o, id);
                let picked = self.pick(o, &name, &v, &init, &identity);
                byond::release(&v);
                let val = match picked? {
                    Some(x) => x,
                    None => continue,
                };
                let ni = self.enc.w.strings.id(&name);
                out.push((ni, val));
            }
            if self.enc.blobs > blobs_before {
                let r = byond::call_global("WorldObjectBlob", &[*o]);
                let s = if byond::is_str(&r) { self.enc.text.string(&r) } else { String::new() };
                byond::release(&r);
                if s.is_empty() {
                    return Err("WorldObjectBlob returned nothing".into());
                }
                let bi = self.enc.w.strings.id(&s);
                let w = &mut self.enc.w;
                w.u32(pi);
                w.u16(WHOLE_OBJECT);
                w.val(&Val::Blob(bi));
                w.rows += 1;
                self.whole += 1;
                n += 1;
                continue;
            }
            let w = &mut self.enc.w;
            w.u32(pi);
            w.u16(out.len() as u16);
            for (ni, v) in out.iter() {
                w.u32(*ni);
                w.val(v);
            }
            w.rows += 1;
            self.vars_saved += out.len() as u64;
            n += 1;
        }
        Ok(n)
    }
}

pub struct ObjRow {
    pub path: u32,
    pub vars: Vec<(u32, Val)>,
    pub whole: Option<u32>,
}

pub fn read_rows(r: &Reader) -> Result<Vec<ObjRow>, String> {
    let nstr = r.strings.len() as u32;
    let mut c = r.cursor(r.body_start);
    let mut rows = Vec::with_capacity(r.rows as usize);
    for _ in 0..r.rows {
        let path = c.u32()?;
        if path >= nstr {
            return Err(format!("object row {} names a missing type", rows.len() + 1));
        }
        let n = c.u16()?;
        if n == WHOLE_OBJECT {
            match c.val(nstr)? {
                Val::Blob(i) => rows.push(ObjRow { path, vars: Vec::new(), whole: Some(i) }),
                _ => return Err(format!("object row {} is marked whole but holds no blob", rows.len() + 1)),
            }
            continue;
        }
        let mut vars = Vec::with_capacity(n as usize);
        for _ in 0..n {
            let ni = c.u32()?;
            if ni >= nstr {
                return Err(format!("object row {} names a missing var", rows.len() + 1));
            }
            vars.push((ni, c.val(nstr)?));
        }
        rows.push(ObjRow { path, vars, whole: None });
    }
    if c.pos != r.body_end {
        return Err(format!("{} unread bytes after the object rows", r.body_end - c.pos));
    }
    Ok(rows)
}

pub struct ObjLoadResult {
    pub whole: Vec<V>,
    pub created: Vec<V>,
    pub unknown_types: u32,
    pub problems: Vec<String>,
    pub refs: u32,
}

pub fn load(r: &Reader, icon_dir: String, matrix_path: V) -> Result<ObjLoadResult, String> {
    let rows = read_rows(r)?;
    let mut path_vals: HashMap<u32, V> = HashMap::new();
    let mut created: Vec<V> = Vec::with_capacity(rows.len());
    let mut unknown_types = 0u32;
    let mut var_ids: HashMap<u32, u32> = HashMap::new();
    let mut pending: Vec<(usize, u32, Val)> = Vec::new();
    let mut problems = Vec::new();
    let mut whole: Vec<V> = Vec::new();
    {
        let mut dec = Dec {
            r,
            icon_dir: icon_dir.clone(),
            matrix_path,
            path_vals: &mut path_vals,
            str_vals: HashMap::new(),
            rsc_vals: HashMap::new(),
            created: None,
            problems: Vec::new(),
        };
        for row in rows.iter() {
            if let Some(bi) = row.whole {
                let s = dec.string(bi);
                let o = byond::call_global("WorldObjectFromBlob", &[s]);
                if byond::is_null(&o) {
                    unknown_types += 1;
                    created.push(V::NULL);
                } else {
                    whole.push(o);
                    created.push(o);
                }
                continue;
            }
            let tp = dec.path(row.path);
            if byond::is_null(&tp) {
                unknown_types += 1;
                created.push(V::NULL);
                continue;
            }
            let o = byond::new_object(&tp, &[]);
            if byond::is_null(&o) {
                unknown_types += 1;
                created.push(V::NULL);
                continue;
            }
            for (ni, val) in row.vars.iter() {
                let id = *var_ids.entry(*ni).or_insert_with(|| byond::str_id(&r.strings[*ni as usize]));
                if Dec::has_ref(val) {
                    pending.push((created.len(), id, val.clone()));
                    continue;
                }
                dec.write(&o, id, val);
            }
            created.push(o);
        }
        dec.created = Some(&created);
        for (idx, id, val) in pending.iter() {
            let o = created[*idx];
            dec.write(&o, *id, val);
        }
        dec.finish();
        problems.append(&mut dec.problems);
    }
    Ok(ObjLoadResult { whole, created, unknown_types, problems, refs: pending.len() as u32 })
}
