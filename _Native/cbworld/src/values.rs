use crate::byond::{self, TypeTest, V};
use crate::format::{Reader, Val, Writer};
use std::collections::HashMap;

pub const T_TURF: u8 = 1;
pub const T_OBJ: u8 = 2;
pub const T_RSC: u8 = 12;
pub const T_LIST: u8 = 15;
pub const T_DATUM: u8 = 33;

pub fn is_path_type(t: u8) -> bool {
    matches!(t, 8 | 9 | 10 | 11 | 32 | 38)
}

pub struct MatrixIds {
    pub ids: [u32; 6],
    pub test: TypeTest,
}

impl MatrixIds {
    pub fn new() -> MatrixIds {
        MatrixIds { ids: ["a", "b", "c", "d", "e", "f"].map(byond::str_id), test: TypeTest::new("/matrix") }
    }
    pub fn read(&self, v: &V) -> [f32; 6] {
        let mut m = [0f32; 6];
        for (i, id) in self.ids.iter().enumerate() {
            let x = byond::read(v, *id);
            m[i] = if byond::is_num(&x) { byond::num(&x) } else { 0.0 };
        }
        m
    }
}

pub struct Enc {
    pub w: Writer,
    pub icon_dir: String,
    pub matrix: MatrixIds,
    pub text: byond::Text,
    pub path_cache: HashMap<u64, u32>,
    pub call_str: HashMap<u64, u32>,
    pub call_rsc: HashMap<u64, Option<u32>>,
    pub obj_index: HashMap<u64, u32>,
    pub blobs: u32,
    pub icons: u32,
    pub refs: u32,
}

impl Enc {
    pub fn new(kind: u8, icon_dir: String) -> Enc {
        Enc {
            w: Writer::new(kind),
            icon_dir,
            matrix: MatrixIds::new(),
            text: byond::Text::new(),
            path_cache: HashMap::new(),
            call_str: HashMap::new(),
            call_rsc: HashMap::new(),
            obj_index: HashMap::new(),
            blobs: 0,
            icons: 0,
            refs: 0,
        }
    }

    pub fn begin_call(&mut self) {
        self.call_str.clear();
        self.call_rsc.clear();
    }

    pub fn str_idx(&mut self, v: &V) -> u32 {
        let k = v.key();
        if let Some(i) = self.call_str.get(&k) {
            return *i;
        }
        let s = self.text.string(v);
        let i = self.w.strings.id(&s);
        self.call_str.insert(k, i);
        i
    }

    pub fn path_idx(&mut self, v: &V) -> u32 {
        let k = v.key();
        if let Some(i) = self.path_cache.get(&k) {
            return *i;
        }
        let s = self.text.string(v);
        let i = self.w.strings.id(&s);
        self.path_cache.insert(k, i);
        i
    }

    pub fn rsc_idx(&mut self, v: &V) -> Option<u32> {
        let k = v.key();
        if let Some(i) = self.call_rsc.get(&k) {
            return *i;
        }
        let dir = byond::make_str(&self.icon_dir);
        let r = byond::call_global("WorldIconKey", &[*v, dir]);
        let out = if byond::is_str(&r) {
            let s = self.text.string(&r);
            if s.is_empty() {
                None
            } else {
                self.icons += 1;
                Some(self.w.strings.id(&s))
            }
        } else {
            None
        };
        byond::release(&r);
        byond::release(&dir);
        self.call_rsc.insert(k, out);
        out
    }

    pub fn native(&mut self, v: &V, depth: u32) -> Option<Val> {
        if byond::is_null(v) {
            return Some(Val::Null);
        }
        if byond::is_num(v) {
            return Some(Val::Num(byond::num(v)));
        }
        if byond::is_str(v) {
            return Some(Val::Str(self.str_idx(v)));
        }
        let t = byond::type_byte(v);
        if is_path_type(t) {
            return Some(Val::Path(self.path_idx(v)));
        }
        match t {
            T_RSC => self.rsc_idx(v).map(Val::Rsc),
            T_DATUM => {
                if self.matrix.test.test(v) {
                    Some(Val::Matrix(self.matrix.read(v)))
                } else {
                    None
                }
            }
            T_LIST => {
                if depth > 16 {
                    return None;
                }
                let pairs = byond::list_pairs(v);
                self.list_value(&pairs, depth)
            }
            T_OBJ => {
                let i = *self.obj_index.get(&v.key())?;
                self.refs += 1;
                Some(Val::Ref(i))
            }
            _ => None,
        }
    }

    fn list_value(&mut self, pairs: &[V], depth: u32) -> Option<Val> {
        let assoc = pairs.chunks(2).any(|p| p.len() == 2 && !byond::is_null(&p[1]));
        if assoc {
            let mut out = Vec::with_capacity(pairs.len() / 2);
            for p in pairs.chunks(2) {
                if p.len() < 2 {
                    return None;
                }
                let k = self.native(&p[0], depth + 1)?;
                let val = self.native(&p[1], depth + 1)?;
                out.push((k, val));
            }
            Some(Val::Assoc(out))
        } else {
            let mut out = Vec::with_capacity(pairs.len() / 2);
            for p in pairs.chunks(2) {
                out.push(self.native(&p[0], depth + 1)?);
            }
            Some(Val::List(out))
        }
    }

    pub fn blob(&mut self, owner: &V, var_name: &str) -> Option<Val> {
        let n = byond::make_str(var_name);
        let r = byond::call_global("WorldValueBlob", &[*owner, n]);
        let s = if byond::is_str(&r) { self.text.string(&r) } else { String::new() };
        byond::release(&r);
        byond::release(&n);
        if s.is_empty() {
            return None;
        }
        self.blobs += 1;
        Some(Val::Blob(self.w.strings.id(&s)))
    }

    pub fn value(&mut self, owner: &V, var_name: &str, v: &V) -> Result<Val, String> {
        if let Some(x) = self.native(v, 0) {
            return Ok(x);
        }
        self.blob(owner, var_name).ok_or_else(|| format!("could not save var {} (value type {})", var_name, byond::type_byte(v)))
    }
}

pub struct Dec<'r> {
    pub r: &'r Reader,
    pub icon_dir: String,
    pub matrix_path: V,
    pub path_vals: &'r mut HashMap<u32, V>,
    pub str_vals: HashMap<u32, V>,
    pub rsc_vals: HashMap<u32, V>,
    pub created: Option<&'r [V]>,
    pub problems: Vec<String>,
}

impl<'r> Dec<'r> {
    pub fn path(&mut self, i: u32) -> V {
        if let Some(v) = self.path_vals.get(&i) {
            return *v;
        }
        let s = byond::make_str(&self.r.strings[i as usize]);
        let p = byond::call_global("WorldTextPath", &[s]);
        byond::release(&s);
        if byond::is_null(&p) && self.problems.len() < 50 {
            self.problems.push(format!("unknown type {}", self.r.strings[i as usize]));
        }
        self.path_vals.insert(i, p);
        p
    }

    pub fn string(&mut self, i: u32) -> V {
        if let Some(v) = self.str_vals.get(&i) {
            return *v;
        }
        let s = byond::make_str(&self.r.strings[i as usize]);
        self.str_vals.insert(i, s);
        s
    }

    pub fn rsc(&mut self, i: u32) -> V {
        if let Some(v) = self.rsc_vals.get(&i) {
            return *v;
        }
        let k = byond::make_str(&self.r.strings[i as usize]);
        let d = byond::make_str(&self.icon_dir);
        let res = byond::call_global("WorldIconLoad", &[k, d]);
        byond::release(&k);
        byond::release(&d);
        if byond::is_null(&res) && self.problems.len() < 50 {
            self.problems.push(format!("missing icon {}", self.r.strings[i as usize]));
        }
        self.rsc_vals.insert(i, res);
        res
    }

    pub fn value(&mut self, v: &Val) -> (V, bool) {
        match v {
            Val::Null => (V::NULL, false),
            Val::Num(f) => (byond::make_num(*f), false),
            Val::Str(i) => (self.string(*i), false),
            Val::Path(i) => (self.path(*i), false),
            Val::Rsc(i) => (self.rsc(*i), false),
            Val::Matrix(m) => {
                let args: Vec<V> = m.iter().map(|f| byond::make_num(*f)).collect();
                (byond::new_object(&self.matrix_path, &args), true)
            }
            Val::List(items) => {
                let parts: Vec<(V, bool)> = items.iter().map(|x| self.value(x)).collect();
                let vals: Vec<V> = parts.iter().map(|p| p.0).collect();
                let l = byond::new_list(&vals);
                for (pv, owned) in parts.iter() {
                    if *owned {
                        byond::release(pv);
                    }
                }
                (l, true)
            }
            Val::Assoc(pairs) => {
                let l = byond::new_list(&[]);
                for (k, x) in pairs.iter() {
                    let (kv, ko) = self.value(k);
                    let (xv, xo) = self.value(x);
                    byond::list_set(&l, &kv, &xv);
                    if ko {
                        byond::release(&kv);
                    }
                    if xo {
                        byond::release(&xv);
                    }
                }
                (l, true)
            }
            Val::Blob(i) => {
                let s = self.string(*i);
                (byond::call_global("WorldValueFromBlob", &[s]), true)
            }
            Val::Ref(i) => match self.created {
                Some(c) if (*i as usize) < c.len() => (c[*i as usize], false),
                _ => (V::NULL, false),
            },
        }
    }

    pub fn write(&mut self, o: &V, id: u32, v: &Val) {
        let (x, owned) = self.value(v);
        byond::write(o, id, &x);
        if owned {
            byond::release(&x);
        }
    }

    pub fn finish(&mut self) {
        for (_, v) in self.str_vals.drain() {
            byond::release(&v);
        }
        for (_, v) in self.rsc_vals.drain() {
            byond::release(&v);
        }
    }

    pub fn has_ref(v: &Val) -> bool {
        match v {
            Val::Ref(_) => true,
            Val::List(items) => items.iter().any(Dec::has_ref),
            Val::Assoc(pairs) => pairs.iter().any(|(k, x)| Dec::has_ref(k) || Dec::has_ref(x)),
            _ => false,
        }
    }
}
