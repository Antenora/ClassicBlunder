use std::cell::RefCell;
use std::ffi::{CString, c_char};

#[repr(C)]
#[derive(Clone, Copy)]
pub struct V {
    t: u8,
    j1: u8,
    j2: u8,
    j3: u8,
    d: u32,
}

impl V {
    pub const NULL: V = V { t: 0, j1: 0, j2: 0, j3: 0, d: 0 };
    pub fn key(&self) -> u64 {
        ((self.t as u64) << 32) | self.d as u64
    }
    pub fn tag(&self) -> u8 {
        self.t
    }
    pub fn data(&self) -> u32 {
        self.d
    }
}

#[link(name = "byondapi")]
unsafe extern "C" {
    fn ByondValue_IsNull(v: *const V) -> bool;
    fn ByondValue_IsNum(v: *const V) -> bool;
    fn ByondValue_IsStr(v: *const V) -> bool;
    fn ByondValue_IsList(v: *const V) -> bool;
    fn ByondValue_GetNum(v: *const V) -> f32;
    fn ByondValue_SetNum(v: *mut V, f: f32);
    fn ByondValue_SetStr(v: *mut V, s: *const c_char);
    fn ByondValue_Equals(a: *const V, b: *const V) -> bool;
    fn ByondValue_IsType(v: *const V, t: *const c_char) -> bool;
    fn Byond_ReadVarByStrId(loc: *const V, id: u32, out: *mut V) -> bool;
    fn Byond_WriteVarByStrId(loc: *const V, id: u32, val: *const V) -> bool;
    fn Byond_ReadList(loc: *const V, list: *mut V, len: *mut u32) -> bool;
    fn Byond_ReadListAssoc(loc: *const V, list: *mut V, len: *mut u32) -> bool;
    fn Byond_CreateList(out: *mut V) -> bool;
    fn Byond_WriteList(loc: *const V, list: *const V, len: u32) -> bool;
    fn Byond_WriteListIndex(loc: *const V, idx: *const V, val: *const V) -> bool;
    fn Byond_ToString(v: *const V, buf: *mut c_char, len: *mut u32) -> bool;
    fn Byond_CallGlobalProc(name: *const c_char, args: *const V, n: u32, out: *mut V) -> bool;
    fn Byond_GetStrId(s: *const c_char) -> u32;
    fn Byond_AddGetStrId(s: *const c_char) -> u32;
    fn Byond_New(t: *const V, args: *const V, n: u32, out: *mut V) -> bool;
    fn Byond_LastError(buf: *mut c_char, len: *mut u32) -> bool;
    fn ByondValue_IncRef(v: *const V);
    fn ByondValue_DecRef(v: *const V);
}

thread_local! {
    static OWNED: RefCell<Vec<V>> = RefCell::new(Vec::with_capacity(4096));
}

pub fn own(v: V) -> V {
    if v.t != 0 && v.t != 0x2A {
        OWNED.with(|o| o.borrow_mut().push(v));
    }
    v
}

pub fn release_owned(keep: &V) {
    let list = OWNED.with(|o| std::mem::take(&mut *o.borrow_mut()));
    let mut kept = keep.t == 0 || keep.t == 0x2A;
    for v in list.iter() {
        if !kept && v.key() == keep.key() {
            kept = true;
            continue;
        }
        unsafe { ByondValue_DecRef(v) };
    }
}

pub fn inc_ref(v: &V) {
    unsafe { ByondValue_IncRef(v) };
}

pub fn is_null(v: &V) -> bool {
    unsafe { ByondValue_IsNull(v) }
}

pub fn is_num(v: &V) -> bool {
    unsafe { ByondValue_IsNum(v) }
}

pub fn is_str(v: &V) -> bool {
    unsafe { ByondValue_IsStr(v) }
}

pub fn is_list(v: &V) -> bool {
    unsafe { ByondValue_IsList(v) }
}

pub fn num(v: &V) -> f32 {
    unsafe { ByondValue_GetNum(v) }
}

pub fn equals(a: &V, b: &V) -> bool {
    unsafe { ByondValue_Equals(a, b) }
}

pub fn make_num(f: f32) -> V {
    let mut v = V::NULL;
    unsafe { ByondValue_SetNum(&mut v, f) };
    v
}

pub fn make_str_bytes(b: &[u8]) -> V {
    let mut v = V::NULL;
    let end = b.iter().position(|c| *c == 0).unwrap_or(b.len());
    let clean: Vec<u8> = b[..end].to_vec();
    let c = CString::new(clean).unwrap_or_default();
    unsafe { ByondValue_SetStr(&mut v, c.as_ptr()) };
    own(v)
}

pub fn make_str(s: &str) -> V {
    make_str_bytes(s.as_bytes())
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
    let c = CString::new(name).unwrap_or_default();
    let id = unsafe { Byond_GetStrId(c.as_ptr()) };
    if id == 0xffff || id == 0xffff_ffff {
        unsafe { Byond_AddGetStrId(c.as_ptr()) }
    } else {
        id
    }
}

pub fn read(o: &V, id: u32) -> Option<V> {
    let mut v = V::NULL;
    if unsafe { Byond_ReadVarByStrId(o, id, &mut v) } { Some(own(v)) } else { None }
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
            if assoc {
                for it in items.iter() {
                    own(*it);
                }
            }
            Some(items)
        } else {
            None
        }
    }
}

pub fn list_items(v: &V) -> Option<Vec<V>> {
    read_list_impl(v, false)
}

pub fn list_pairs(v: &V) -> Option<Vec<V>> {
    read_list_impl(v, true)
}

pub fn new_list(items: &[V]) -> V {
    let mut l = V::NULL;
    unsafe {
        Byond_CreateList(&mut l);
        if !items.is_empty() {
            Byond_WriteList(&l, items.as_ptr(), items.len() as u32);
        }
    }
    own(l)
}

pub fn list_write(l: &V, items: &[V]) -> bool {
    unsafe { Byond_WriteList(l, items.as_ptr(), items.len() as u32) }
}

pub fn list_set(l: &V, k: &V, val: &V) -> bool {
    unsafe { Byond_WriteListIndex(l, k, val) }
}

pub fn call_global(name: &str, args: &[V]) -> Option<V> {
    let c = CString::new(name).unwrap_or_default();
    let mut out = V::NULL;
    let ok = unsafe { Byond_CallGlobalProc(c.as_ptr(), if args.is_empty() { std::ptr::null() } else { args.as_ptr() }, args.len() as u32, &mut out) };
    if ok { Some(own(out)) } else { None }
}

pub fn new_object(t: &V, args: &[V]) -> Option<V> {
    let mut out = V::NULL;
    let ok = unsafe { Byond_New(t, if args.is_empty() { std::ptr::null() } else { args.as_ptr() }, args.len() as u32, &mut out) };
    if ok && !is_null(&out) { Some(own(out)) } else { None }
}

pub fn last_error() -> String {
    let mut buf = vec![0u8; 512];
    let mut len: u32 = buf.len() as u32;
    unsafe {
        if !Byond_LastError(buf.as_mut_ptr() as *mut c_char, &mut len) {
            buf.resize(len as usize + 16, 0);
            let mut l2: u32 = buf.len() as u32;
            Byond_LastError(buf.as_mut_ptr() as *mut c_char, &mut l2);
            len = l2;
        }
    }
    let n = (len as usize).saturating_sub(1).min(buf.len());
    String::from_utf8_lossy(&buf[..n]).into_owned()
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
            let got = &self.buf[..(len - 1) as usize];
            let end = got.iter().position(|c| *c == 0).unwrap_or(got.len());
            out.extend_from_slice(&got[..end]);
        }
    }
    pub fn bytes(&mut self, v: &V) -> Vec<u8> {
        let mut o = Vec::new();
        self.append(v, &mut o);
        o
    }
    pub fn string(&mut self, v: &V) -> String {
        String::from_utf8_lossy(&self.bytes(v)).into_owned()
    }
}
