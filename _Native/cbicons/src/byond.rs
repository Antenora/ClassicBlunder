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
}

#[link(name = "byondapi")]
unsafe extern "C" {
    fn ByondValue_IsNull(v: *const V) -> bool;
    fn ByondValue_SetStr(v: *mut V, s: *const c_char);
    fn Byond_ToString(v: *const V, buf: *mut c_char, len: *mut u32) -> bool;
}

pub fn is_null(v: &V) -> bool {
    unsafe { ByondValue_IsNull(v) }
}

pub fn make_str(s: &str) -> V {
    let mut v = V::NULL;
    let c = CString::new(s.replace('\0', "")).unwrap_or_default();
    unsafe { ByondValue_SetStr(&mut v, c.as_ptr()) };
    v
}

pub fn text(v: &V) -> String {
    if is_null(v) {
        return String::new();
    }
    let mut buf = vec![0u8; 4096];
    let mut len: u32 = buf.len() as u32;
    unsafe {
        if !Byond_ToString(v, buf.as_mut_ptr() as *mut c_char, &mut len) {
            if len == 0 {
                return String::new();
            }
            buf.resize(len as usize + 64, 0);
            let mut len2: u32 = buf.len() as u32;
            if !Byond_ToString(v, buf.as_mut_ptr() as *mut c_char, &mut len2) {
                return String::new();
            }
            len = len2;
        }
    }
    if len == 0 {
        return String::new();
    }
    String::from_utf8_lossy(&buf[..(len - 1) as usize]).into_owned()
}
