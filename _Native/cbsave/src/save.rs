use crate::byond::*;
use crate::format::*;
use std::cell::RefCell;
use std::collections::{HashMap, HashSet};
use std::rc::Rc;

#[derive(Clone, Copy, PartialEq)]
enum Kind {
    Plain,
    Contents,
    Appearances,
    Filters,
    VisContents,
    Skip,
}

struct Field {
    name: String,
    id: u32,
    init: V,
    kind: Kind,
}

thread_local! {
    static SCHEMAS: RefCell<HashMap<u64, Rc<Vec<Field>>>> = RefCell::new(HashMap::new());
}

const TAG_CLIENT: u8 = 0x05;
const TAG_RESOURCE: u8 = 0x0C;
const TAG_WORLD: u8 = 0x0E;
const TAG_PLAIN_LIST: u8 = 0x0F;

fn kind_of(name: &str, is_obj: bool) -> Kind {
    match name {
        "contents" => Kind::Contents,
        "overlays" => {
            if is_obj {
                Kind::Skip
            } else {
                Kind::Appearances
            }
        }
        "underlays" => Kind::Appearances,
        "filters" => Kind::Filters,
        "vis_contents" => Kind::VisContents,
        "appearance" | "vis_locs" | "locs" | "verbs" | "vars" | "type" | "parent_type" | "loc" | "x" | "y" | "z" | "ckey" => Kind::Skip,
        _ => Kind::Plain,
    }
}

pub struct Overrides {
    pub set: Vec<(String, V)>,
    pub drop: HashSet<String>,
}

impl Overrides {
    pub fn from_values(set: &V, drop: &V) -> Overrides {
        let mut t = Text::new();
        let mut o = Overrides { set: Vec::new(), drop: HashSet::new() };
        if !is_null(set) {
            if let Some(p) = list_pairs(set) {
                let mut i = 0;
                while i + 1 < p.len() {
                    o.set.push((t.string(&p[i]), p[i + 1]));
                    i += 2;
                }
            }
        }
        if !is_null(drop) {
            if let Some(items) = list_items(drop) {
                for x in items.iter() {
                    o.drop.insert(t.string(x));
                }
            }
        }
        o
    }
    fn get(&self, name: &str) -> Option<&V> {
        self.set.iter().find(|(n, _)| n == name).map(|(_, v)| v)
    }
}

struct TypeEntry {
    path: u32,
    fields: Vec<u32>,
    slots: HashMap<u32, u16>,
}

pub struct Stats {
    pub bytes: usize,
    pub objs: usize,
    pub vars: u32,
    pub lists: u32,
    pub rscs: usize,
    pub lost: Vec<String>,
}

pub struct Saver {
    strs: Vec<Vec<u8>>,
    str_by_bytes: HashMap<Vec<u8>, u32>,
    str_by_ref: HashMap<u32, u32>,
    types: Vec<TypeEntry>,
    type_by_key: HashMap<u64, u32>,
    objs: Vec<V>,
    obj_by_key: HashMap<u64, u32>,
    rscs: Vec<V>,
    rsc_by_key: HashMap<u64, u32>,
    body: Out,
    text: Text,
    t_datum: TypeTest,
    t_image: TypeTest,
    t_obj: TypeTest,
    t_matrix: TypeTest,
    t_icon: TypeTest,
    id_type: u32,
    id_transient: u32,
    matrix_ids: [u32; 6],
    vars: u32,
    lists: u32,
    lost: Vec<String>,
}

impl Saver {
    pub fn new() -> Saver {
        Saver {
            strs: Vec::new(),
            str_by_bytes: HashMap::new(),
            str_by_ref: HashMap::new(),
            types: Vec::new(),
            type_by_key: HashMap::new(),
            objs: Vec::new(),
            obj_by_key: HashMap::new(),
            rscs: Vec::new(),
            rsc_by_key: HashMap::new(),
            body: Out::new(1 << 16),
            text: Text::new(),
            t_datum: TypeTest::new("/datum"),
            t_image: TypeTest::new("/image"),
            t_obj: TypeTest::new("/obj"),
            t_matrix: TypeTest::new("/matrix"),
            t_icon: TypeTest::new("/icon"),
            id_type: str_id("type"),
            id_transient: str_id("gfx_transient_visual"),
            matrix_ids: [str_id("a"), str_id("b"), str_id("c"), str_id("d"), str_id("e"), str_id("f")],
            vars: 0,
            lists: 0,
            lost: Vec::new(),
        }
    }

    fn intern(&mut self, b: &[u8]) -> u32 {
        if let Some(i) = self.str_by_bytes.get(b) {
            return *i;
        }
        let i = self.strs.len() as u32;
        self.strs.push(b.to_vec());
        self.str_by_bytes.insert(b.to_vec(), i);
        i
    }

    fn intern_value(&mut self, v: &V) -> u32 {
        let r = v.data();
        if let Some(i) = self.str_by_ref.get(&r) {
            return *i;
        }
        let b = self.text.bytes(v);
        let i = self.intern(&b);
        self.str_by_ref.insert(r, i);
        i
    }

    fn schema(&mut self, o: &V, tv: &V) -> Result<Rc<Vec<Field>>, String> {
        let tk = tv.key();
        if let Some(s) = SCHEMAS.with(|s| s.borrow().get(&tk).cloned()) {
            return Ok(s);
        }
        let res = call_global("CharacterSaveSchema", &[*o]).ok_or_else(|| format!("CharacterSaveSchema failed: {}", last_error()))?;
        let items = list_items(&res).unwrap_or_default();
        let is_obj = self.t_obj.test(o);
        let mut fields = Vec::with_capacity(items.len() / 2);
        let mut i = 0;
        while i + 1 < items.len() {
            let nv = items[i];
            let iv = items[i + 1];
            inc_ref(&nv);
            if !is_null(&iv) && !is_num(&iv) {
                inc_ref(&iv);
            }
            let name = self.text.string(&nv);
            let kind = kind_of(&name, is_obj);
            fields.push(Field { id: nv.data(), name, init: iv, kind });
            i += 2;
        }
        let rc = Rc::new(fields);
        SCHEMAS.with(|s| s.borrow_mut().insert(tk, rc.clone()));
        Ok(rc)
    }

    fn type_index(&mut self, tv: &V) -> u32 {
        let k = tv.key();
        if let Some(i) = self.type_by_key.get(&k) {
            return *i;
        }
        let b = self.text.bytes(tv);
        let p = self.intern(&b);
        let i = self.types.len() as u32;
        self.types.push(TypeEntry { path: p, fields: Vec::new(), slots: HashMap::new() });
        self.type_by_key.insert(k, i);
        i
    }

    fn slot(&mut self, ti: u32, name: &str) -> u16 {
        let n = self.intern(name.as_bytes());
        let t = &mut self.types[ti as usize];
        if let Some(s) = t.slots.get(&n) {
            return *s;
        }
        let s = t.fields.len() as u16;
        t.fields.push(n);
        t.slots.insert(n, s);
        s
    }

    fn obj_index(&mut self, v: &V) -> u32 {
        let k = v.key();
        if let Some(i) = self.obj_by_key.get(&k) {
            return *i;
        }
        let i = self.objs.len() as u32;
        self.objs.push(*v);
        self.obj_by_key.insert(k, i);
        i
    }

    fn rsc_index(&mut self, v: &V) -> u32 {
        let k = v.key();
        if let Some(i) = self.rsc_by_key.get(&k) {
            return *i;
        }
        let i = self.rscs.len() as u32;
        self.rscs.push(*v);
        self.rsc_by_key.insert(k, i);
        i
    }

    fn lose_quiet(&mut self, why: String) {
        if self.lost.len() < 64 && !self.lost.contains(&why) {
            self.lost.push(why);
        }
    }

    fn lose(&mut self, why: String) {
        let s = self.intern(why.as_bytes());
        self.body.u8(T_LOST);
        self.body.u32(s);
        if self.lost.len() < 64 && !self.lost.contains(&why) {
            self.lost.push(why);
        }
    }

    fn value(&mut self, v: &V, depth: u32) {
        if is_null(v) {
            self.body.u8(T_NULL);
        } else if is_num(v) {
            self.body.u8(T_NUM);
            self.body.f32(num(v));
        } else if is_str(v) {
            let s = self.intern_value(v);
            self.body.u8(T_STR);
            self.body.u32(s);
        } else if is_list(v) {
            self.list(v, depth);
        } else {
            let tag = v.tag();
            if self.t_icon.test(v) {
                let i = self.rsc_index(v);
                self.body.u8(T_ICON);
                self.body.u32(i);
            } else if tag == TAG_RESOURCE {
                let i = self.rsc_index(v);
                self.body.u8(T_RSC);
                self.body.u32(i);
            } else if tag == TAG_CLIENT || tag == TAG_WORLD {
                self.lose(format!("tag {:#04x}", tag));
            } else if self.t_matrix.test(v) {
                self.body.u8(T_MATRIX);
                let ids = self.matrix_ids;
                for id in ids.iter() {
                    let x = read(v, *id).map(|x| num(&x)).unwrap_or(0.0);
                    self.body.f32(x);
                }
            } else if self.t_datum.test(v) || self.t_image.test(v) {
                let i = self.obj_index(v);
                self.body.u8(T_REF);
                self.body.u32(i);
            } else {
                let b = self.text.bytes(v);
                if b.first() == Some(&b'/') {
                    let s = self.intern(&b);
                    self.body.u8(T_PATH);
                    self.body.u32(s);
                } else {
                    self.lose(format!("tag {:#04x} {}", tag, String::from_utf8_lossy(&b)));
                }
            }
        }
    }

    fn list(&mut self, v: &V, depth: u32) {
        self.lists += 1;
        if depth > 48 {
            self.lose("list nested too deep".into());
            return;
        }
        let pairs = list_pairs(v);
        match pairs {
            Some(p) => {
                let n = p.len() / 2;
                let assoc = (0..n).any(|i| !is_null(&p[i * 2 + 1]));
                if assoc {
                    self.body.u8(T_ALIST);
                    self.body.u32(n as u32);
                    for i in 0..n {
                        self.value(&p[i * 2], depth + 1);
                        self.value(&p[i * 2 + 1], depth + 1);
                    }
                } else {
                    self.body.u8(T_LIST);
                    self.body.u32(n as u32);
                    for i in 0..n {
                        self.value(&p[i * 2], depth + 1);
                    }
                }
            }
            None => {
                let items = list_items(v).unwrap_or_default();
                if v.tag() != TAG_PLAIN_LIST {
                    for it in items.iter() {
                        own(*it);
                    }
                }
                self.body.u8(T_LIST);
                self.body.u32(items.len() as u32);
                for it in items.iter() {
                    self.value(it, depth + 1);
                }
            }
        }
    }

    fn appearance_fields(&mut self, flat: &[V], depth: u32) {
        let n = flat.len() / 2;
        self.body.u8(T_APP);
        self.body.u32(n as u32);
        for i in 0..n {
            let name = self.text.string(&flat[i * 2]);
            let s = self.intern(name.as_bytes());
            self.body.u32(s);
            let val = flat[i * 2 + 1];
            if (name == "overlays" || name == "underlays") && is_list(&val) {
                self.appearance_list(&val, depth + 1);
            } else {
                self.value(&val, depth + 1);
            }
        }
    }

    fn appearance_list(&mut self, described: &V, depth: u32) {
        let items = if depth > 16 { Vec::new() } else { list_items(described).unwrap_or_default() };
        self.body.u8(T_LIST);
        self.body.u32(items.len() as u32);
        for f in items.iter() {
            let flat = list_items(f).unwrap_or_default();
            self.appearance_fields(&flat, depth);
        }
    }

    fn filters(&mut self, l: &V) {
        let items = list_items(l).unwrap_or_default();
        self.body.u8(T_LIST);
        self.body.u32(items.len() as u32);
        for f in items.iter() {
            let flat = match call_global("CharacterSaveFilter", &[*f]) {
                Some(x) => list_items(&x).unwrap_or_default(),
                None => {
                    let e = last_error();
                    self.lose(format!("filter: {}", e));
                    continue;
                }
            };
            let n = flat.len() / 2;
            self.body.u8(T_FILTER);
            self.body.u32(n as u32);
            for i in 0..n {
                let name = self.text.bytes(&flat[i * 2]);
                let s = self.intern(&name);
                self.body.u32(s);
                self.value(&flat[i * 2 + 1], 1);
            }
        }
    }

    fn describe_appearances(&mut self, owner: &V, name: &str) -> Option<V> {
        let n = make_str(name);
        match call_global("CharacterSaveAppearancesOf", &[*owner, n]) {
            Some(d) => {
                if list_items(&d).map(|x| x.is_empty()).unwrap_or(true) {
                    None
                } else {
                    Some(d)
                }
            }
            None => {
                let e = last_error();
                self.lose_quiet(format!("appearances: {}", e));
                None
            }
        }
    }

    fn refs(&mut self, items: &[V]) {
        self.body.u8(T_LIST);
        self.body.u32(items.len() as u32);
        for it in items.iter() {
            let i = self.obj_index(it);
            self.body.u8(T_REF);
            self.body.u32(i);
        }
    }

    fn object(&mut self, o: &V, ovr: Option<&Overrides>) -> Result<(), String> {
        let tv = read(o, self.id_type).unwrap_or(V::NULL);
        let schema = self.schema(o, &tv)?;
        let ti = self.type_index(&tv);
        self.body.u32(ti);
        let at = self.body.b.len();
        self.body.u32(0);
        let mut n: u32 = 0;
        for f in schema.iter() {
            if f.kind == Kind::Skip {
                continue;
            }
            if let Some(ov) = ovr {
                if ov.drop.contains(&f.name) {
                    continue;
                }
                if let Some(x) = ov.get(&f.name) {
                    let x = *x;
                    let s = self.slot(ti, &f.name);
                    self.body.u16(s);
                    self.value(&x, 0);
                    n += 1;
                    continue;
                }
            }
            if f.kind == Kind::Appearances {
                let name = f.name.clone();
                if let Some(d) = self.describe_appearances(o, &name) {
                    let s = self.slot(ti, &name);
                    self.body.u16(s);
                    self.appearance_list(&d, 0);
                    n += 1;
                }
                continue;
            }
            let val = match read(o, f.id) {
                Some(v) => v,
                None => continue,
            };
            match f.kind {
                Kind::Plain => {
                    if equals(&val, &f.init) {
                        continue;
                    }
                    let s = self.slot(ti, &f.name);
                    self.body.u16(s);
                    self.value(&val, 0);
                }
                Kind::Contents => {
                    let raw = list_items(&val).unwrap_or_default();
                    for x in raw.iter() {
                        own(*x);
                    }
                    let items: Vec<V> = raw.into_iter().filter(|x| self.t_datum.test(x)).collect();
                    if items.is_empty() {
                        continue;
                    }
                    let s = self.slot(ti, &f.name);
                    self.body.u16(s);
                    self.refs(&items);
                }
                Kind::VisContents => {
                    let id_t = self.id_transient;
                    let raw = list_items(&val).unwrap_or_default();
                    for x in raw.iter() {
                        own(*x);
                    }
                    let items: Vec<V> = raw
                        .into_iter()
                        .filter(|x| self.t_datum.test(x) && !read(x, id_t).map(|t| is_num(&t) && num(&t) != 0.0).unwrap_or(false))
                        .collect();
                    if items.is_empty() {
                        continue;
                    }
                    let s = self.slot(ti, &f.name);
                    self.body.u16(s);
                    self.refs(&items);
                }
                Kind::Filters => {
                    let items = list_items(&val).unwrap_or_default();
                    if items.is_empty() {
                        continue;
                    }
                    let s = self.slot(ti, &f.name);
                    self.body.u16(s);
                    self.filters(&val);
                }
                Kind::Appearances => continue,
                Kind::Skip => continue,
            }
            n += 1;
        }
        if let Some(ov) = ovr {
            let extra: Vec<(String, V)> = ov.set.iter().filter(|(k, _)| k.starts_with('@')).map(|(k, v)| (k.clone(), *v)).collect();
            for (k, v) in extra.iter() {
                let s = self.slot(ti, k);
                self.body.u16(s);
                self.value(v, 0);
                n += 1;
            }
        }
        self.vars += n;
        self.body.patch_u32(at, n);
        Ok(())
    }

    pub fn run(mut self, root: &V, ovr: &Overrides) -> Result<(Vec<u8>, Stats), String> {
        self.obj_index(root);
        let mut i = 0;
        while i < self.objs.len() {
            let o = self.objs[i];
            self.object(&o, if i == 0 { Some(ovr) } else { None })?;
            i += 1;
        }
        let mut rsc_names: Vec<u32> = Vec::with_capacity(self.rscs.len());
        if !self.rscs.is_empty() {
            let l = new_list(&self.rscs);
            let res = call_global("CharacterSaveIconNames", &[l]).ok_or_else(|| format!("CharacterSaveIconNames failed: {}", last_error()))?;
            let names = list_items(&res).unwrap_or_default();
            if names.len() != self.rscs.len() {
                return Err(format!("CharacterSaveIconNames returned {} names for {} icons", names.len(), self.rscs.len()));
            }
            for nv in names.iter() {
                let b = self.text.bytes(nv);
                rsc_names.push(self.intern(&b));
            }
        }
        let id_name = str_id("name");
        let name = read(root, id_name).map(|v| self.text.bytes(&v)).unwrap_or_default();
        let mut out = Out::new(self.body.b.len() + 4096);
        out.b.extend_from_slice(MAGIC);
        out.u32(VERSION);
        out.bytes(&name);
        out.u32(self.strs.len() as u32);
        for s in self.strs.iter() {
            out.bytes(s);
        }
        out.u32(self.types.len() as u32);
        for t in self.types.iter() {
            out.u32(t.path);
            out.u32(t.fields.len() as u32);
            for f in t.fields.iter() {
                out.u32(*f);
            }
        }
        out.u32(rsc_names.len() as u32);
        for r in rsc_names.iter() {
            out.u32(*r);
        }
        out.u32(self.objs.len() as u32);
        out.b.extend_from_slice(&self.body.b);
        let sum = checksum(&out.b);
        out.u32(sum);
        let stats = Stats { bytes: out.b.len(), objs: self.objs.len(), vars: self.vars, lists: self.lists, rscs: self.rscs.len(), lost: self.lost };
        Ok((out.b, stats))
    }
}
