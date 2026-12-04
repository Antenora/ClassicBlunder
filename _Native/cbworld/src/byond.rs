use std::ffi::{CString, c_char};

#[repr(C)]
#[derive(Clone, Copy)]
pub struct V {
    pub t: u8,
    j1: u8,
    j2: u8,
    j3: u8,
    pub d: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Default)]
pub struct Xyz {
    pub x: i16,
    pub y: i16,
    pub z: i16,
    pub junk: i16,
}

impl V {
    pub const NULL: V = V { t: 0, j1: 0, j2: 0, j3: 0, d: 0 };
    pub fn key(&self) -> u64 {
        ((self.t as u64) << 32) | self.d as u64
    }
}

#[link(name = "byondapi")]
unsafe extern "C" {
    fn ByondValue_Type(v: *const V) -> u8;
    fn ByondValue_IsNull(v: *const V) -> bool;
    fn ByondValue_IsStr(v: *const V) -> bool;
    fn ByondValue_IsList(v: *const V) -> bool;
    fn ByondValue_IsTrue(v: *const V) -> bool;
    fn ByondValue_IsNum(v: *const V) -> bool;
    fn ByondValue_GetNum(v: *const V) -> f32;
    fn ByondValue_SetNum(v: *mut V, f: f32);
    fn ByondValue_SetStr(v: *mut V, s: *const c_char);
    fn ByondValue_IsType(v: *const V, t: *const c_char) -> bool;
    fn Byond_ReadVarByStrId(loc: *const V, id: u32, out: *mut V) -> bool;
    fn Byond_WriteVarByStrId(loc: *const V, id: u32, val: *const V) -> bool;
    fn Byond_ReadList(loc: *const V, list: *mut V, len: *mut u32) -> bool;
    fn Byond_ReadListAssoc(loc: *const V, list: *mut V, len: *mut u32) -> bool;
    fn Byond_CreateList(out: *mut V) -> bool;
    fn Byond_WriteListIndex(loc: *const V, idx: *const V, val: *const V) -> bool;
    fn Byond_WriteList(loc: *const V, list: *const V, len: u32) -> bool;
    fn Byond_ToString(v: *const V, buf: *mut c_char, len: *mut u32) -> bool;
    fn Byond_CallGlobalProc(name: *const c_char, args: *const V, n: u32, out: *mut V) -> bool;
    fn Byond_GetStrId(s: *const c_char) -> u32;
    fn Byond_AddGetStrId(s: *const c_char) -> u32;
    fn Byond_XYZ(v: *const V, out: *mut Xyz) -> bool;
    fn Byond_LocateXYZ(xyz: *const Xyz, out: *mut V) -> bool;
    fn Byond_New(t: *const V, args: *const V, n: u32, out: *mut V) -> bool;
    fn Byond_Return(waiting: *const V, ret: *const V) -> bool;
    fn ByondValue_IncRef(v: *const V);
    fn ByondValue_DecRef(v: *const V);
}

pub fn inc_ref(v: &V) {
    unsafe { ByondValue_IncRef(v) };
}

pub fn dec_ref(v: &V) {
    unsafe { ByondValue_DecRef(v) };
}

pub fn release(v: &V) {
    let t = unsafe { ByondValue_Type(v) };
    if matches!(t, 2 | 3 | 6 | 12 | 13 | 33 | 58) || unsafe { ByondValue_IsList(v) } {
        unsafe { ByondValue_DecRef(v) };
    }
}

pub fn release_special_items(list: &V, items: &[V]) {
    if unsafe { ByondValue_Type(list) } == 15 {
        return;
    }
    for v in items.iter() {
        release(v);
    }
}

pub fn ret(waiting: &V, val: &V) {
    unsafe { Byond_Return(waiting, val) };
}

pub fn type_byte(v: &V) -> u8 {
    unsafe { ByondValue_Type(v) }
}

pub fn is_str(v: &V) -> bool {
    unsafe { ByondValue_IsStr(v) }
}

pub fn is_true(v: &V) -> bool {
    unsafe { ByondValue_IsTrue(v) }
}

pub fn is_list(v: &V) -> bool {
    unsafe { ByondValue_IsList(v) }
}

pub fn list_set(l: &V, k: &V, val: &V) -> bool {
    unsafe { Byond_WriteListIndex(l, k, val) }
}

pub fn is_null(v: &V) -> bool {
    unsafe { ByondValue_IsNull(v) }
}

pub fn is_num(v: &V) -> bool {
    unsafe { ByondValue_IsNum(v) }
}

pub fn num(v: &V) -> f32 {
    unsafe { ByondValue_GetNum(v) }
}

pub fn make_num(f: f32) -> V {
    let mut v = V::NULL;
    unsafe { ByondValue_SetNum(&mut v, f) };
    v
}

pub fn make_str(s: &str) -> V {
    let mut v = V::NULL;
    let c = CString::new(s.replace('\0', "")).unwrap_or_default();
    unsafe { ByondValue_SetStr(&mut v, c.as_ptr()) };
    v
}

pub struct TypeTest {
    path: CString,
}

impl TypeTest {
    pub fn new(p: &str) -> TypeTest {
        TypeTest { path: CString::new(p).unwrap() }
    }
    pub fn test(&self, v: &V) -> bool {
        unsafe { ByondValue_IsType(v, self.path.as_ptr()) }
    }
}

pub fn str_id(name: &str) -> u32 {
    let c = CString::new(name).unwrap();
    let id = unsafe { Byond_GetStrId(c.as_ptr()) };
    if id == 0xffff || id == 0xffff_ffff {
        unsafe { Byond_AddGetStrId(c.as_ptr()) }
    } else {
        id
    }
}

pub fn read(o: &V, id: u32) -> V {
    let mut v = V::NULL;
    unsafe { Byond_ReadVarByStrId(o, id, &mut v) };
    v
}

pub fn write(o: &V, id: u32, val: &V) -> bool {
    unsafe { Byond_WriteVarByStrId(o, id, val) }
}

fn read_list_impl(v: &V, assoc: bool) -> Option<Vec<V>> {
    let mut len: u32 = 0;
    unsafe {
        let f = if assoc { Byond_ReadListAssoc } else { Byond_ReadList };
        if f(v, std::ptr::null_mut(), &mut len) {
            return Some(Vec::new());
        }
        if len == 0 {
            return None;
        }
        let mut items = vec![V::NULL; len as usize];
        if f(v, items.as_mut_ptr(), &mut len) {
            items.truncate(len as usize);
            Some(items)
        } else {
            None
        }
    }
}

pub fn list_items(v: &V) -> Vec<V> {
    read_list_impl(v, false).unwrap_or_default()
}

pub fn list_pairs(v: &V) -> Vec<V> {
    read_list_impl(v, true).unwrap_or_default()
}

pub fn new_list(items: &[V]) -> V {
    let mut l = V::NULL;
    unsafe {
        Byond_CreateList(&mut l);
        if !items.is_empty() {
            Byond_WriteList(&l, items.as_ptr(), items.len() as u32);
        }
    }
    l
}

pub struct Text {
    buf: Vec<u8>,
}

impl Text {
    pub fn new() -> Text {
        Text { buf: vec![0u8; 1024] }
    }
    pub fn append(&mut self, v: &V, out: &mut Vec<u8>) {
        if is_null(v) {
            return;
        }
        let mut len: u32 = self.buf.len() as u32;
        unsafe {
            if !Byond_ToString(v, self.buf.as_mut_ptr() as *mut c_char, &mut len) {
                if len == 0 {
                    return;
                }
                self.buf.resize(len as usize + 64, 0);
                let mut len2: u32 = self.buf.len() as u32;
                if !Byond_ToString(v, self.buf.as_mut_ptr() as *mut c_char, &mut len2) {
                    return;
                }
                len = len2;
            }
        }
        if len > 0 {
            let got = &self.buf[..(len as usize).min(self.buf.len())];
            let end = got.iter().position(|c| *c == 0).unwrap_or(got.len());
            out.extend_from_slice(&got[..end]);
        }
    }
    pub fn string(&mut self, v: &V) -> String {
        let mut o = Vec::new();
        self.append(v, &mut o);
        String::from_utf8_lossy(&o).into_owned()
    }
}

pub fn call_global(name: &str, args: &[V]) -> V {
    let c = CString::new(name).unwrap();
    let mut out = V::NULL;
    unsafe { Byond_CallGlobalProc(c.as_ptr(), args.as_ptr(), args.len() as u32, &mut out) };
    out
}

pub fn xyz(v: &V) -> Xyz {
    let mut p = Xyz::default();
    unsafe { Byond_XYZ(v, &mut p) };
    p
}

pub fn locate(x: i32, y: i32, z: i32) -> V {
    let p = Xyz { x: x as i16, y: y as i16, z: z as i16, junk: 0 };
    let mut out = V::NULL;
    unsafe { Byond_LocateXYZ(&p, &mut out) };
    out
}

pub fn new_object(type_path: &V, args: &[V]) -> V {
    let mut out = V::NULL;
    unsafe { Byond_New(type_path, args.as_ptr(), args.len() as u32, &mut out) };
    out
}
