use std::collections::HashMap;
use std::io::Write;

pub const MAGIC: &[u8; 4] = b"CBWD";
pub const TAIL: &[u8; 4] = b"END!";
pub const VERSION: u16 = 1;

pub const KIND_TURFS: u8 = 1;
pub const KIND_CUSTOM_TURFS: u8 = 2;
pub const KIND_OBJECTS: u8 = 3;

pub const TAG_NULL: u8 = 0;
pub const TAG_NUM: u8 = 1;
pub const TAG_STR: u8 = 2;
pub const TAG_PATH: u8 = 3;
pub const TAG_RSC: u8 = 4;
pub const TAG_MATRIX: u8 = 5;
pub const TAG_LIST: u8 = 6;
pub const TAG_ASSOC: u8 = 7;
pub const TAG_BLOB: u8 = 8;
pub const TAG_REF: u8 = 9;

static CRC_TABLE: std::sync::OnceLock<[u32; 256]> = std::sync::OnceLock::new();

fn crc_table() -> &'static [u32; 256] {
    CRC_TABLE.get_or_init(|| {
        let mut t = [0u32; 256];
        for i in 0..256u32 {
            let mut c = i;
            for _ in 0..8 {
                c = if c & 1 != 0 { 0xEDB8_8320 ^ (c >> 1) } else { c >> 1 };
            }
            t[i as usize] = c;
        }
        t
    })
}

pub fn crc32(data: &[u8]) -> u32 {
    let t = crc_table();
    let mut c = 0xFFFF_FFFFu32;
    for &b in data {
        c = t[((c ^ b as u32) & 0xFF) as usize] ^ (c >> 8);
    }
    c ^ 0xFFFF_FFFF
}

#[derive(Clone, Debug, PartialEq)]
pub enum Val {
    Null,
    Num(f32),
    Str(u32),
    Path(u32),
    Rsc(u32),
    Matrix([f32; 6]),
    List(Vec<Val>),
    Assoc(Vec<(Val, Val)>),
    Blob(u32),
    Ref(u32),
}

pub struct Strings {
    pub list: Vec<String>,
    index: HashMap<String, u32>,
}

impl Strings {
    pub fn new() -> Strings {
        Strings { list: Vec::new(), index: HashMap::new() }
    }
    pub fn id(&mut self, s: &str) -> u32 {
        if let Some(i) = self.index.get(s) {
            return *i;
        }
        let i = self.list.len() as u32;
        self.list.push(s.to_string());
        self.index.insert(s.to_string(), i);
        i
    }
}

pub struct Writer {
    pub kind: u8,
    pub strings: Strings,
    pub body: Vec<u8>,
    pub rows: u32,
}

impl Writer {
    pub fn new(kind: u8) -> Writer {
        Writer { kind, strings: Strings::new(), body: Vec::with_capacity(1 << 20), rows: 0 }
    }
    pub fn u8(&mut self, v: u8) {
        self.body.push(v);
    }
    pub fn u16(&mut self, v: u16) {
        self.body.extend_from_slice(&v.to_le_bytes());
    }
    pub fn u32(&mut self, v: u32) {
        self.body.extend_from_slice(&v.to_le_bytes());
    }
    pub fn f32(&mut self, v: f32) {
        self.body.extend_from_slice(&v.to_bits().to_le_bytes());
    }
    pub fn val(&mut self, v: &Val) {
        match v {
            Val::Null => self.u8(TAG_NULL),
            Val::Num(f) => {
                self.u8(TAG_NUM);
                self.f32(*f);
            }
            Val::Str(i) => {
                self.u8(TAG_STR);
                self.u32(*i);
            }
            Val::Path(i) => {
                self.u8(TAG_PATH);
                self.u32(*i);
            }
            Val::Rsc(i) => {
                self.u8(TAG_RSC);
                self.u32(*i);
            }
            Val::Matrix(m) => {
                self.u8(TAG_MATRIX);
                for f in m.iter() {
                    self.f32(*f);
                }
            }
            Val::List(items) => {
                self.u8(TAG_LIST);
                self.u32(items.len() as u32);
                for it in items.iter() {
                    self.val(it);
                }
            }
            Val::Assoc(pairs) => {
                self.u8(TAG_ASSOC);
                self.u32(pairs.len() as u32);
                for (k, v) in pairs.iter() {
                    self.val(k);
                    self.val(v);
                }
            }
            Val::Blob(i) => {
                self.u8(TAG_BLOB);
                self.u32(*i);
            }
            Val::Ref(i) => {
                self.u8(TAG_REF);
                self.u32(*i);
            }
        }
    }
    pub fn finish(&self) -> Vec<u8> {
        let mut out: Vec<u8> = Vec::with_capacity(self.body.len() + 64 + self.strings.list.iter().map(|s| s.len() + 4).sum::<usize>());
        out.extend_from_slice(MAGIC);
        out.extend_from_slice(&VERSION.to_le_bytes());
        out.push(self.kind);
        out.push(0);
        out.extend_from_slice(&(self.strings.list.len() as u32).to_le_bytes());
        for s in self.strings.list.iter() {
            out.extend_from_slice(&(s.len() as u32).to_le_bytes());
            out.extend_from_slice(s.as_bytes());
        }
        out.extend_from_slice(&self.rows.to_le_bytes());
        out.extend_from_slice(&self.body);
        let c = crc32(&out);
        out.extend_from_slice(&c.to_le_bytes());
        out.extend_from_slice(TAIL);
        out
    }
}

pub fn write_atomic(path: &str, data: &[u8]) -> Result<(), String> {
    let tmp = format!("{}.tmp", path);
    if let Some(parent) = std::path::Path::new(path).parent() {
        if !parent.as_os_str().is_empty() {
            std::fs::create_dir_all(parent).map_err(|e| format!("could not create {}: {}", parent.display(), e))?;
        }
    }
    {
        let mut f = std::fs::File::create(&tmp).map_err(|e| format!("could not create {}: {}", tmp, e))?;
        f.write_all(data).map_err(|e| format!("could not write {}: {}", tmp, e))?;
        f.sync_all().map_err(|e| format!("could not flush {}: {}", tmp, e))?;
    }
    let back = std::fs::read(&tmp).map_err(|e| format!("could not read back {}: {}", tmp, e))?;
    if back.len() != data.len() || crc32(&back) != crc32(data) {
        let _ = std::fs::remove_file(&tmp);
        return Err(format!("{} did not read back the same bytes", tmp));
    }
    std::fs::rename(&tmp, path).map_err(|e| format!("could not replace {}: {}", path, e))?;
    Ok(())
}

pub struct Reader {
    pub strings: Vec<String>,
    pub rows: u32,
    pub data: Vec<u8>,
    pub body_start: usize,
    pub body_end: usize,
}

pub struct Cursor<'a> {
    pub data: &'a [u8],
    pub pos: usize,
    pub end: usize,
}

impl<'a> Cursor<'a> {
    pub fn u8(&mut self) -> Result<u8, String> {
        if self.pos + 1 > self.end {
            return Err("truncated row data".into());
        }
        let v = self.data[self.pos];
        self.pos += 1;
        Ok(v)
    }
    pub fn u16(&mut self) -> Result<u16, String> {
        if self.pos + 2 > self.end {
            return Err("truncated row data".into());
        }
        let v = u16::from_le_bytes([self.data[self.pos], self.data[self.pos + 1]]);
        self.pos += 2;
        Ok(v)
    }
    pub fn u32(&mut self) -> Result<u32, String> {
        if self.pos + 4 > self.end {
            return Err("truncated row data".into());
        }
        let v = u32::from_le_bytes([self.data[self.pos], self.data[self.pos + 1], self.data[self.pos + 2], self.data[self.pos + 3]]);
        self.pos += 4;
        Ok(v)
    }
    pub fn f32(&mut self) -> Result<f32, String> {
        Ok(f32::from_bits(self.u32()?))
    }
    pub fn val(&mut self, nstr: u32) -> Result<Val, String> {
        let tag = self.u8()?;
        let chk = |i: u32| -> Result<u32, String> {
            if i >= nstr {
                Err(format!("string index {} out of range", i))
            } else {
                Ok(i)
            }
        };
        Ok(match tag {
            TAG_NULL => Val::Null,
            TAG_NUM => Val::Num(self.f32()?),
            TAG_STR => Val::Str(chk(self.u32()?)?),
            TAG_PATH => Val::Path(chk(self.u32()?)?),
            TAG_RSC => Val::Rsc(chk(self.u32()?)?),
            TAG_MATRIX => {
                let mut m = [0f32; 6];
                for f in m.iter_mut() {
                    *f = self.f32()?;
                }
                Val::Matrix(m)
            }
            TAG_LIST => {
                let n = self.u32()?;
                let mut items = Vec::with_capacity(n.min(1 << 16) as usize);
                for _ in 0..n {
                    items.push(self.val(nstr)?);
                }
                Val::List(items)
            }
            TAG_ASSOC => {
                let n = self.u32()?;
                let mut pairs = Vec::with_capacity(n.min(1 << 16) as usize);
                for _ in 0..n {
                    let k = self.val(nstr)?;
                    let v = self.val(nstr)?;
                    pairs.push((k, v));
                }
                Val::Assoc(pairs)
            }
            TAG_BLOB => Val::Blob(chk(self.u32()?)?),
            TAG_REF => Val::Ref(self.u32()?),
            t => return Err(format!("unknown value tag {}", t)),
        })
    }
}

impl Reader {
    pub fn open(path: &str, kind: u8) -> Result<Reader, String> {
        let data = std::fs::read(path).map_err(|e| format!("could not read {}: {}", path, e))?;
        if data.len() < 24 || &data[0..4] != MAGIC {
            return Err(format!("{} is not a world data file", path));
        }
        if &data[data.len() - 4..] != TAIL {
            return Err(format!("{} is truncated (no end marker)", path));
        }
        let stored = u32::from_le_bytes([data[data.len() - 8], data[data.len() - 7], data[data.len() - 6], data[data.len() - 5]]);
        if crc32(&data[..data.len() - 8]) != stored {
            return Err(format!("{} failed its checksum", path));
        }
        let version = u16::from_le_bytes([data[4], data[5]]);
        if version != VERSION {
            return Err(format!("{} has format version {}, this library reads {}", path, version, VERSION));
        }
        if data[6] != kind {
            return Err(format!("{} holds kind {}, expected {}", path, data[6], kind));
        }
        let end = data.len() - 8;
        let mut c = Cursor { data: &data, pos: 8, end };
        let n = c.u32()?;
        let mut strings = Vec::with_capacity(n as usize);
        for _ in 0..n {
            let len = c.u32()? as usize;
            if c.pos + len > end {
                return Err(format!("{} has a broken string table", path));
            }
            let raw = &data[c.pos..c.pos + len];
            let cut = raw.iter().position(|b| *b == 0).unwrap_or(raw.len());
            strings.push(String::from_utf8_lossy(&raw[..cut]).into_owned());
            c.pos += len;
        }
        let rows = c.u32()?;
        let body_start = c.pos;
        Ok(Reader { strings, rows, body_start, body_end: end, data })
    }
    pub fn cursor(&self, pos: usize) -> Cursor<'_> {
        Cursor { data: &self.data, pos, end: self.body_end }
    }
}
