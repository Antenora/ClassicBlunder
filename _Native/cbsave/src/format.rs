pub const MAGIC: &[u8; 4] = b"CBSV";
pub const VERSION: u32 = 1;

pub const T_NULL: u8 = 0;
pub const T_NUM: u8 = 1;
pub const T_STR: u8 = 2;
pub const T_LIST: u8 = 3;
pub const T_ALIST: u8 = 4;
pub const T_REF: u8 = 5;
pub const T_PATH: u8 = 6;
pub const T_RSC: u8 = 7;
pub const T_MATRIX: u8 = 8;
pub const T_APP: u8 = 9;
pub const T_LOST: u8 = 10;
pub const T_ICON: u8 = 11;
pub const T_FILTER: u8 = 12;

pub fn checksum(b: &[u8]) -> u32 {
    let mut h: u32 = 0x811c_9dc5;
    for x in b {
        h ^= *x as u32;
        h = h.wrapping_mul(0x0100_0193);
    }
    h
}

pub struct Out {
    pub b: Vec<u8>,
}

impl Out {
    pub fn new(cap: usize) -> Out {
        Out { b: Vec::with_capacity(cap) }
    }
    pub fn u8(&mut self, x: u8) {
        self.b.push(x);
    }
    pub fn u16(&mut self, x: u16) {
        self.b.extend_from_slice(&x.to_le_bytes());
    }
    pub fn u32(&mut self, x: u32) {
        self.b.extend_from_slice(&x.to_le_bytes());
    }
    pub fn f32(&mut self, x: f32) {
        self.b.extend_from_slice(&x.to_le_bytes());
    }
    pub fn bytes(&mut self, x: &[u8]) {
        self.u32(x.len() as u32);
        self.b.extend_from_slice(x);
    }
    pub fn patch_u32(&mut self, at: usize, x: u32) {
        self.b[at..at + 4].copy_from_slice(&x.to_le_bytes());
    }
}

pub enum Val {
    Null,
    Num(f32),
    Str(u32),
    List(Vec<Val>),
    AList(Vec<(Val, Val)>),
    Ref(u32),
    Path(u32),
    Rsc(u32),
    Matrix([f32; 6]),
    App(Vec<(u32, Val)>),
    Lost,
    Icon(u32),
    Filter(Vec<(u32, Val)>),
}

pub struct ObjRec {
    pub type_idx: u32,
    pub vals: Vec<(u16, Val)>,
}

pub struct TypeRec {
    pub path: u32,
    pub fields: Vec<u32>,
}

pub struct Blob {
    pub name: Vec<u8>,
    pub strs: Vec<Vec<u8>>,
    pub types: Vec<TypeRec>,
    pub rscs: Vec<u32>,
    pub objs: Vec<ObjRec>,
}

pub struct In<'a> {
    b: &'a [u8],
    p: usize,
}

impl<'a> In<'a> {
    pub fn new(b: &'a [u8]) -> In<'a> {
        In { b, p: 0 }
    }
    fn need(&self, n: usize) -> Result<(), String> {
        if self.p + n > self.b.len() { Err(format!("truncated at byte {}", self.p)) } else { Ok(()) }
    }
    pub fn u8(&mut self) -> Result<u8, String> {
        self.need(1)?;
        let x = self.b[self.p];
        self.p += 1;
        Ok(x)
    }
    pub fn u16(&mut self) -> Result<u16, String> {
        self.need(2)?;
        let x = u16::from_le_bytes([self.b[self.p], self.b[self.p + 1]]);
        self.p += 2;
        Ok(x)
    }
    pub fn u32(&mut self) -> Result<u32, String> {
        self.need(4)?;
        let x = u32::from_le_bytes(self.b[self.p..self.p + 4].try_into().unwrap());
        self.p += 4;
        Ok(x)
    }
    pub fn f32(&mut self) -> Result<f32, String> {
        Ok(f32::from_bits(self.u32()?))
    }
    pub fn bytes(&mut self) -> Result<Vec<u8>, String> {
        let n = self.u32()? as usize;
        self.need(n)?;
        let x = self.b[self.p..self.p + n].to_vec();
        self.p += n;
        Ok(x)
    }
    fn count(&mut self, unit: usize) -> Result<usize, String> {
        let n = self.u32()? as usize;
        if n.saturating_mul(unit) > self.b.len() - self.p {
            return Err(format!("bad count {} at byte {}", n, self.p));
        }
        Ok(n)
    }
    pub fn val(&mut self, depth: u32) -> Result<Val, String> {
        if depth > 64 {
            return Err("nesting too deep".into());
        }
        let t = self.u8()?;
        Ok(match t {
            T_NULL => Val::Null,
            T_NUM => Val::Num(self.f32()?),
            T_STR => Val::Str(self.u32()?),
            T_LIST => {
                let n = self.count(1)?;
                let mut v = Vec::with_capacity(n);
                for _ in 0..n {
                    v.push(self.val(depth + 1)?);
                }
                Val::List(v)
            }
            T_ALIST => {
                let n = self.count(2)?;
                let mut v = Vec::with_capacity(n);
                for _ in 0..n {
                    let k = self.val(depth + 1)?;
                    let x = self.val(depth + 1)?;
                    v.push((k, x));
                }
                Val::AList(v)
            }
            T_REF => Val::Ref(self.u32()?),
            T_PATH => Val::Path(self.u32()?),
            T_RSC => Val::Rsc(self.u32()?),
            T_MATRIX => {
                let mut m = [0f32; 6];
                for x in m.iter_mut() {
                    *x = self.f32()?;
                }
                Val::Matrix(m)
            }
            T_APP => {
                let n = self.count(5)?;
                let mut v = Vec::with_capacity(n);
                for _ in 0..n {
                    let k = self.u32()?;
                    v.push((k, self.val(depth + 1)?));
                }
                Val::App(v)
            }
            T_FILTER => {
                let n = self.count(5)?;
                let mut v = Vec::with_capacity(n);
                for _ in 0..n {
                    let k = self.u32()?;
                    v.push((k, self.val(depth + 1)?));
                }
                Val::Filter(v)
            }
            T_ICON => Val::Icon(self.u32()?),
            T_LOST => {
                self.u32()?;
                Val::Lost
            }
            _ => return Err(format!("unknown value tag {} at byte {}", t, self.p - 1)),
        })
    }
}

pub fn parse(b: &[u8]) -> Result<Blob, String> {
    if b.len() < 16 || &b[0..4] != MAGIC {
        return Err("not a cbsave file".into());
    }
    let body = &b[..b.len() - 4];
    let want = u32::from_le_bytes(b[b.len() - 4..].try_into().unwrap());
    if checksum(body) != want {
        return Err("checksum mismatch, the file is damaged".into());
    }
    let mut r = In::new(body);
    r.p = 4;
    let ver = r.u32()?;
    if ver != VERSION {
        return Err(format!("format version {} is not supported (this build reads {})", ver, VERSION));
    }
    let name = r.bytes()?;
    let ns = r.count(4)?;
    let mut strs = Vec::with_capacity(ns);
    for _ in 0..ns {
        strs.push(r.bytes()?);
    }
    let nt = r.count(8)?;
    let mut types = Vec::with_capacity(nt);
    for _ in 0..nt {
        let path = r.u32()?;
        let nf = r.count(4)?;
        let mut fields = Vec::with_capacity(nf);
        for _ in 0..nf {
            fields.push(r.u32()?);
        }
        types.push(TypeRec { path, fields });
    }
    let nr = r.count(4)?;
    let mut rscs = Vec::with_capacity(nr);
    for _ in 0..nr {
        rscs.push(r.u32()?);
    }
    let no = r.count(8)?;
    let mut objs = Vec::with_capacity(no);
    for _ in 0..no {
        let type_idx = r.u32()?;
        let nv = r.count(3)?;
        let mut vals = Vec::with_capacity(nv);
        for _ in 0..nv {
            let slot = r.u16()?;
            vals.push((slot, r.val(0)?));
        }
        objs.push(ObjRec { type_idx, vals });
    }
    if r.p != body.len() {
        return Err(format!("{} trailing bytes", body.len() - r.p));
    }
    Ok(Blob { name, strs, types, rscs, objs })
}

pub fn peek_name(b: &[u8]) -> Option<Vec<u8>> {
    if b.len() < 16 || &b[0..4] != MAGIC {
        return None;
    }
    let mut r = In::new(b);
    r.p = 8;
    r.bytes().ok()
}

fn put_val(o: &mut Out, v: &Val) {
    match v {
        Val::Null => o.u8(T_NULL),
        Val::Lost => {
            o.u8(T_NULL);
        }
        Val::Num(f) => {
            o.u8(T_NUM);
            o.f32(*f);
        }
        Val::Str(i) => {
            o.u8(T_STR);
            o.u32(*i);
        }
        Val::List(items) => {
            o.u8(T_LIST);
            o.u32(items.len() as u32);
            for it in items.iter() {
                put_val(o, it);
            }
        }
        Val::AList(pairs) => {
            o.u8(T_ALIST);
            o.u32(pairs.len() as u32);
            for (k, x) in pairs.iter() {
                put_val(o, k);
                put_val(o, x);
            }
        }
        Val::Ref(i) => {
            o.u8(T_REF);
            o.u32(*i);
        }
        Val::Path(i) => {
            o.u8(T_PATH);
            o.u32(*i);
        }
        Val::Rsc(i) => {
            o.u8(T_RSC);
            o.u32(*i);
        }
        Val::Matrix(m) => {
            o.u8(T_MATRIX);
            for x in m.iter() {
                o.f32(*x);
            }
        }
        Val::App(fields) => {
            o.u8(T_APP);
            o.u32(fields.len() as u32);
            for (n, x) in fields.iter() {
                o.u32(*n);
                put_val(o, x);
            }
        }
        Val::Filter(fields) => {
            o.u8(T_FILTER);
            o.u32(fields.len() as u32);
            for (n, x) in fields.iter() {
                o.u32(*n);
                put_val(o, x);
            }
        }
        Val::Icon(i) => {
            o.u8(T_ICON);
            o.u32(*i);
        }
    }
}

impl Blob {
    pub fn intern(&mut self, b: &[u8]) -> u32 {
        if let Some(i) = self.strs.iter().position(|s| s.as_slice() == b) {
            return i as u32;
        }
        self.strs.push(b.to_vec());
        (self.strs.len() - 1) as u32
    }

    pub fn root_field(&self, name: &[u8]) -> Option<&Val> {
        let o = self.objs.first()?;
        let t = self.types.get(o.type_idx as usize)?;
        for (slot, v) in o.vals.iter() {
            if let Some(n) = t.fields.get(*slot as usize) {
                if self.strs[*n as usize].as_slice() == name {
                    return Some(v);
                }
            }
        }
        None
    }

    pub fn set_root_field(&mut self, name: &[u8], v: Val) -> Result<(), String> {
        let ni = self.intern(name);
        let ti = self.objs.first().ok_or("the save holds no objects")?.type_idx as usize;
        let slot = match self.types[ti].fields.iter().position(|f| *f == ni) {
            Some(s) => s as u16,
            None => {
                self.types[ti].fields.push(ni);
                (self.types[ti].fields.len() - 1) as u16
            }
        };
        let root = &mut self.objs[0];
        match root.vals.iter_mut().find(|(s, _)| *s == slot) {
            Some(e) => e.1 = v,
            None => root.vals.push((slot, v)),
        }
        Ok(())
    }

    pub fn encode(&self) -> Vec<u8> {
        let mut o = Out::new(1 << 16);
        o.b.extend_from_slice(MAGIC);
        o.u32(VERSION);
        o.bytes(&self.name);
        o.u32(self.strs.len() as u32);
        for s in self.strs.iter() {
            o.bytes(s);
        }
        o.u32(self.types.len() as u32);
        for t in self.types.iter() {
            o.u32(t.path);
            o.u32(t.fields.len() as u32);
            for f in t.fields.iter() {
                o.u32(*f);
            }
        }
        o.u32(self.rscs.len() as u32);
        for r in self.rscs.iter() {
            o.u32(*r);
        }
        o.u32(self.objs.len() as u32);
        for ob in self.objs.iter() {
            o.u32(ob.type_idx);
            o.u32(ob.vals.len() as u32);
            for (slot, v) in ob.vals.iter() {
                o.u16(*slot);
                put_val(&mut o, v);
            }
        }
        let sum = checksum(&o.b);
        o.u32(sum);
        o.b
    }
}

pub fn has_magic(path: &std::path::Path) -> bool {
    use std::io::Read;
    let mut head = [0u8; 4];
    match std::fs::File::open(path) {
        Ok(mut f) => f.read_exact(&mut head).is_ok() && &head == MAGIC,
        Err(_) => false,
    }
}
