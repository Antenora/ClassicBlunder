mod byond;
mod format;
mod objects;
mod turfs;
mod values;

use byond::V;
use objects::ObjSave;
use std::cell::RefCell;
use std::time::Instant;
use turfs::{TurfLoad, TurfSave};

thread_local! {
    static TURF_SAVE: RefCell<Option<TurfSave>> = const { RefCell::new(None) };
    static TURF_LOAD: RefCell<Option<TurfLoad>> = const { RefCell::new(None) };
    static OBJ_SAVE: RefCell<Option<ObjSave>> = const { RefCell::new(None) };
    static LAST: RefCell<String> = const { RefCell::new(String::new()) };
}

fn set_last(s: String) {
    LAST.with(|l| *l.borrow_mut() = s);
}

fn args<'a>(n: u32, a: *const V) -> &'a [V] {
    if a.is_null() || n == 0 {
        return &[];
    }
    unsafe { std::slice::from_raw_parts(a, n as usize) }
}

fn err(s: &str) -> V {
    set_last(format!("error: {}", s));
    byond::make_str(&format!("error: {}", s))
}

fn text(v: &V) -> String {
    let mut t = byond::Text::new();
    t.string(v)
}

fn arg_num(a: &[V], i: usize) -> Option<f32> {
    a.get(i).filter(|v| byond::is_num(v)).map(byond::num)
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

fn world_path(s: &str) -> String {
    let p = std::path::Path::new(s);
    if p.is_absolute() {
        return s.to_string();
    }
    match world_dir() {
        Some(d) => d.join(p).to_string_lossy().into_owned(),
        None => s.to_string(),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldNativeVersion(_n: u32, _a: *const V) -> V {
    byond::make_str(&format!("cbworld {}", format::VERSION))
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldNativeLast(_n: u32, _a: *const V) -> V {
    let s = LAST.with(|l| l.borrow().clone());
    byond::make_str(&s)
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldSaveAbort(_n: u32, _a: *const V) -> V {
    TURF_SAVE.with(|s| *s.borrow_mut() = None);
    OBJ_SAVE.with(|s| *s.borrow_mut() = None);
    V::NULL
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfSaveBegin(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let kind = arg_num(a, 0).unwrap_or(0.0) as u8;
    if kind != format::KIND_TURFS && kind != format::KIND_CUSTOM_TURFS {
        return err("WorldTurfSaveBegin needs kind 1 or 2");
    }
    let icon_dir = a.get(1).map(text).unwrap_or_default();
    TURF_SAVE.with(|s| *s.borrow_mut() = Some(TurfSave::new(kind, icon_dir)));
    byond::make_num(1.0)
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfSaveRows(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 3 {
        return err("WorldTurfSaveRows needs list, start, count");
    }
    let items = byond::list_items(&a[0]);
    let start = (arg_num(a, 1).unwrap_or(1.0) as usize).max(1) - 1;
    let count = arg_num(a, 2).unwrap_or(0.0) as usize;
    let end = (start + count).min(items.len());
    let out = if start >= end {
        byond::make_num(0.0)
    } else {
        TURF_SAVE.with(|s| match s.borrow_mut().as_mut() {
            None => err("no turf save is open"),
            Some(ts) => match ts.rows(&items[start..end]) {
                Ok(n) => byond::make_num(n as f32),
                Err(e) => err(&e),
            },
        })
    };
    out
}

fn write_on_worker(waiting: V, path: String, w: format::Writer, stats: String) {
    byond::inc_ref(&waiting);
    std::thread::spawn(move || {
        let t0 = Instant::now();
        let data = w.finish();
        let msg = match format::write_atomic(&path, &data) {
            Ok(()) => format!("ok rows={} bytes={} strings={} {} write_ms={}", w.rows, data.len(), w.strings.list.len(), stats, t0.elapsed().as_millis()),
            Err(e) => format!("error: {}", e),
        };
        let v = byond::make_str(&msg);
        byond::ret(&waiting, &v);
        byond::dec_ref(&v);
        byond::dec_ref(&waiting);
    });
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfSaveWrite(n: u32, a: *const V, waiting: V) {
    let a = args(n, a);
    let path = world_path(&a.first().map(text).unwrap_or_default());
    let ts = match TURF_SAVE.with(|s| s.borrow_mut().take()) {
        Some(t) => t,
        None => {
            byond::ret(&waiting, &err("no turf save is open"));
            return;
        }
    };
    let stats = format!("skipped={} icons={} blobs={}", ts.skipped, ts.enc.icons, ts.enc.blobs);
    write_on_worker(waiting, path, ts.enc.w, stats);
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfLoadOpen(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 4 {
        return err("WorldTurfLoadOpen needs path, kind, icon dir, /matrix");
    }
    let path = world_path(&text(&a[0]));
    let kind = arg_num(a, 1).unwrap_or(0.0) as u8;
    let icon_dir = text(&a[2]);
    let t0 = Instant::now();
    match TurfLoad::open(&path, kind, icon_dir, a[3]) {
        Ok(tl) => {
            let rows = tl.offsets.len();
            set_last(format!("open rows={} strings={} read_ms={}", rows, tl.reader.strings.len(), t0.elapsed().as_millis()));
            TURF_LOAD.with(|s| *s.borrow_mut() = Some(tl));
            byond::make_num(rows as f32)
        }
        Err(e) => err(&e),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfLoadRows(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let start = (arg_num(a, 0).unwrap_or(1.0) as usize).max(1) - 1;
    let count = arg_num(a, 1).unwrap_or(0.0) as usize;
    TURF_LOAD.with(|s| match s.borrow_mut().as_mut() {
        None => err("no turf load is open"),
        Some(tl) => match tl.rows(start, count) {
            Ok((created, dels, problems)) => {
                let c = byond::new_list(&created);
                let d = byond::new_list(&dels);
                let s = byond::make_str(&problems.join("; "));
                let out = byond::new_list(&[c, d, s]);
                byond::release(&c);
                byond::release(&d);
                byond::release(&s);
                out
            }
            Err(e) => err(&e),
        },
    })
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldTurfLoadClose(_n: u32, _a: *const V) -> V {
    match TURF_LOAD.with(|s| s.borrow_mut().take()) {
        Some(tl) => byond::make_str(&format!("offmap={} failed={}", tl.offmap, tl.failed)),
        None => byond::make_str(""),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldObjectSaveBegin(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 2 {
        return err("WorldObjectSaveBegin needs list, icon dir");
    }
    let items = byond::list_items(&a[0]);
    let icon_dir = text(&a[1]);
    OBJ_SAVE.with(|s| {
        *s.borrow_mut() = Some(ObjSave::new(icon_dir, &items));
    });
    byond::make_num(items.len() as f32)
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldObjectSaveRows(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 3 {
        return err("WorldObjectSaveRows needs list, start, count");
    }
    let items = byond::list_items(&a[0]);
    let start = (arg_num(a, 1).unwrap_or(1.0) as usize).max(1) - 1;
    let count = arg_num(a, 2).unwrap_or(0.0) as usize;
    let end = (start + count).min(items.len());
    let out = if start >= end {
        byond::make_num(0.0)
    } else {
        OBJ_SAVE.with(|s| match s.borrow_mut().as_mut() {
            None => err("no object save is open"),
            Some(os) => match os.rows(&items[start..end]) {
                Ok(n) => byond::make_num(n as f32),
                Err(e) => err(&e),
            },
        })
    };
    out
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldObjectSaveWrite(n: u32, a: *const V, waiting: V) {
    let a = args(n, a);
    let path = world_path(&a.first().map(text).unwrap_or_default());
    let os = match OBJ_SAVE.with(|s| s.borrow_mut().take()) {
        Some(o) => o,
        None => {
            byond::ret(&waiting, &err("no object save is open"));
            return;
        }
    };
    let stats = format!("vars={} types={} skipped={} icons={} blobs={} whole_objects={} refs={}", os.vars_saved, os.schemas.len(), os.skipped, os.enc.icons, os.enc.blobs, os.whole, os.enc.refs);
    write_on_worker(waiting, path, os.enc.w, stats);
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldObjectLoad(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 3 {
        return err("WorldObjectLoad needs path, icon dir, /matrix");
    }
    let path = world_path(&text(&a[0]));
    let icon_dir = text(&a[1]);
    let t0 = Instant::now();
    let r = match format::Reader::open(&path, format::KIND_OBJECTS) {
        Ok(r) => r,
        Err(e) => return err(&e),
    };
    let t1 = t0.elapsed().as_millis();
    match objects::load(&r, icon_dir, a[2]) {
        Ok(res) => {
            let msg = format!("rows={} whole_objects={} unknown_types={} refs={} read_ms={} total_ms={}{}{}", res.created.len(), res.whole.len(), res.unknown_types, res.refs, t1, t0.elapsed().as_millis(), if res.problems.is_empty() { "" } else { " problems: " }, res.problems.join("; "));
            set_last(msg.clone());
            let l = byond::new_list(&res.created);
            let wl = byond::new_list(&res.whole);
            for o in res.created.iter() {
                byond::release(o);
            }
            let s = byond::make_str(&msg);
            let out = byond::new_list(&[l, s, wl]);
            byond::release(&l);
            byond::release(&wl);
            byond::release(&s);
            out
        }
        Err(e) => err(&e),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn WorldRetire(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 3 {
        return err("WorldRetire needs source dir, destination dir, prefixes");
    }
    let src = world_path(&text(&a[0]));
    let dst = world_path(&text(&a[1]));
    let prefixes: Vec<String> = a[2..].iter().map(text).collect();
    let entries = match std::fs::read_dir(&src) {
        Ok(e) => e,
        Err(e) => return err(&format!("could not list {}: {}", src, e)),
    };
    let mut moved = 0u32;
    for e in entries.flatten() {
        let name = e.file_name().to_string_lossy().into_owned();
        let hit = prefixes.iter().any(|p| {
            if name == *p {
                return true;
            }
            name.len() > p.len() && name.starts_with(p.as_str()) && name[p.len()..].chars().all(|c| c.is_ascii_digit())
        });
        if !hit || !e.path().is_file() {
            continue;
        }
        if let Err(x) = std::fs::create_dir_all(&dst) {
            return err(&format!("could not create {}: {}", dst, x));
        }
        let target = std::path::Path::new(&dst).join(&name);
        let _ = std::fs::remove_file(&target);
        if let Err(x) = std::fs::rename(e.path(), &target) {
            return err(&format!("could not move {}: {}", name, x));
        }
        moved += 1;
    }
    byond::make_str(&format!("moved {}", moved))
}
