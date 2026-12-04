mod arena;
mod byond;
mod canvas;
mod dmi;
mod program;

use byond::V;
use program::Store;
use std::cell::RefCell;

thread_local! {
    static STORE: RefCell<Store> = RefCell::new(Store { base: world_dir(), ..Default::default() });
}

fn args<'a>(n: u32, a: *const V) -> &'a [V] {
    if a.is_null() || n == 0 {
        return &[];
    }
    unsafe { std::slice::from_raw_parts(a, n as usize) }
}

#[link(name = "kernel32")]
unsafe extern "system" {
    fn GetModuleHandleExW(flags: u32, addr: *const u16, out: *mut *mut core::ffi::c_void) -> i32;
    fn GetModuleFileNameW(module: *mut core::ffi::c_void, buf: *mut u16, size: u32) -> u32;
}

fn world_dir() -> Option<std::path::PathBuf> {
    unsafe {
        let mut h: *mut core::ffi::c_void = std::ptr::null_mut();
        if GetModuleHandleExW(6, world_dir as *const u16, &mut h) == 0 {
            return None;
        }
        let mut buf = vec![0u16; 1024];
        let n = GetModuleFileNameW(h, buf.as_mut_ptr(), buf.len() as u32) as usize;
        if n == 0 {
            return None;
        }
        let p = std::path::PathBuf::from(String::from_utf16_lossy(&buf[..n]));
        Some(p.parent()?.parent()?.to_path_buf())
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn IconRun(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.is_empty() {
        return byond::make_str("ERR missing program");
    }
    let prog = byond::text(&a[0]);
    let res = STORE.with(|s| s.borrow_mut().run(&prog));
    match res {
        Ok(t) => byond::make_str(&t),
        Err(e) => byond::make_str(&format!("ERR {}", e)),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn IconFlush(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.is_empty() {
        return byond::make_str("ERR missing path");
    }
    let path = byond::text(&a[0]);
    let res = STORE.with(|s| s.borrow_mut().flush(&path));
    match res {
        Ok(k) => byond::make_str(&k.to_string()),
        Err(e) => byond::make_str(&format!("ERR {}", e)),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn IconDrop(_n: u32, _a: *const V) -> V {
    STORE.with(|s| {
        let mut s = s.borrow_mut();
        s.pending.clear();
    });
    byond::make_str("ok")
}

#[unsafe(no_mangle)]
pub extern "C" fn IconStats(_n: u32, _a: *const V) -> V {
    let t = STORE.with(|s| {
        let s = s.borrow();
        format!(
            "sources={} source_bytes={} masks={} mask_bytes={} cells={} faces={} pending={}",
            s.sources.map.len(),
            s.sources.bytes,
            s.masks.map.len(),
            s.masks.bytes,
            s.cells.len(),
            s.faces.len(),
            s.pending.len()
        )
    });
    byond::make_str(&t)
}

#[unsafe(no_mangle)]
pub extern "C" fn IconDims(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.is_empty() {
        return byond::make_str("ERR missing path");
    }
    let path = byond::text(&a[0]);
    match STORE.with(|s| s.borrow().dims(&path)) {
        Some((w, h)) => byond::make_str(&format!("{} {}", w, h)),
        None => byond::make_str(&format!("ERR cannot read size of '{}'", path)),
    }
}
