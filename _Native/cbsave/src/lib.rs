mod byond;
mod format;
mod load;
mod save;

use byond::*;
use std::sync::OnceLock;
use std::time::Instant;

static EPOCH: OnceLock<Instant> = OnceLock::new();
static BASE: OnceLock<std::path::PathBuf> = OnceLock::new();

#[link(name = "kernel32")]
unsafe extern "system" {
    fn GetModuleHandleExW(flags: u32, addr: *const u16, out: *mut *mut std::ffi::c_void) -> i32;
    fn GetModuleFileNameW(h: *mut std::ffi::c_void, buf: *mut u16, n: u32) -> u32;
}

fn module_dir() -> Option<std::path::PathBuf> {
    let mut h: *mut std::ffi::c_void = std::ptr::null_mut();
    let ok = unsafe { GetModuleHandleExW(6, impl_cb_version as *const u16, &mut h) };
    if ok == 0 {
        return None;
    }
    let mut buf = vec![0u16; 1024];
    let n = unsafe { GetModuleFileNameW(h, buf.as_mut_ptr(), buf.len() as u32) } as usize;
    if n == 0 || n >= buf.len() {
        return None;
    }
    let p = std::path::PathBuf::from(String::from_utf16_lossy(&buf[..n]));
    p.parent().map(|d| d.to_path_buf())
}

fn resolve(p: String) -> String {
    let path = std::path::Path::new(&p);
    if path.is_absolute() {
        return p;
    }
    match BASE.get() {
        Some(b) => b.join(path).to_string_lossy().into_owned(),
        None => p,
    }
}

fn arg_path(a: &[V], i: usize) -> String {
    resolve(arg_text(a, i))
}

fn token_matches(dir: &std::path::Path, rel: &str, token: &str) -> bool {
    match std::fs::read(dir.join(rel)) {
        Ok(b) => {
            let t = String::from_utf8_lossy(&b);
            t.trim_start_matches('\u{feff}').trim() == token.trim()
        }
        Err(_) => false,
    }
}

fn args<'a>(n: u32, a: *const V) -> &'a [V] {
    if n == 0 || a.is_null() { &[] } else { unsafe { std::slice::from_raw_parts(a, n as usize) } }
}

fn arg_text(a: &[V], i: usize) -> String {
    a.get(i).map(|v| Text::new().string(v)).unwrap_or_default()
}

fn write_atomic(path: &str, data: &[u8]) -> Result<(), String> {
    let p = std::path::Path::new(path);
    if let Some(dir) = p.parent() {
        if !dir.as_os_str().is_empty() {
            std::fs::create_dir_all(dir).map_err(|e| format!("cannot create {}: {}", dir.display(), e))?;
        }
    }
    let tmp = format!("{}.cbtmp", path);
    std::fs::write(&tmp, data).map_err(|e| format!("cannot write {}: {}", tmp, e))?;
    std::fs::rename(&tmp, path).map_err(|e| {
        let _ = std::fs::remove_file(&tmp);
        format!("cannot replace {}: {}", path, e)
    })
}

#[unsafe(no_mangle)]
pub extern "C" fn CbVersion(n: u32, a: *const V) -> V {
    let r = impl_cb_version(n, a);
    release_owned(&r);
    r
}

fn impl_cb_version(_n: u32, _a: *const V) -> V {
    make_str(&format!("cbsave {}", format::VERSION))
}

#[unsafe(no_mangle)]
pub extern "C" fn CbFindWorld(n: u32, a: *const V) -> V {
    let r = impl_cb_find_world(n, a);
    release_owned(&r);
    r
}

fn impl_cb_find_world(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let rel = arg_text(a, 0);
    let token = arg_text(a, 1);
    if rel.is_empty() || token.is_empty() {
        return make_str("error: CbFindWorld needs a marker file and its text");
    }
    let mut tried = Vec::new();
    if let Ok(cwd) = std::env::current_dir() {
        if token_matches(&cwd, &rel, &token) {
            let _ = BASE.set(cwd.clone());
            return make_str(&format!("ok {}", cwd.display()));
        }
        tried.push(cwd.display().to_string());
    }
    if let Some(m) = module_dir() {
        let mut d = Some(m.as_path());
        for _ in 0..3 {
            match d {
                Some(dir) => {
                    if token_matches(dir, &rel, &token) {
                        let _ = BASE.set(dir.to_path_buf());
                        return make_str(&format!("ok {}", dir.display()));
                    }
                    tried.push(dir.display().to_string());
                    d = dir.parent();
                }
                None => break,
            }
        }
    }
    let seen = std::env::current_dir()
        .ok()
        .and_then(|c| std::fs::read(c.join(&rel)).ok())
        .map(|b| format!("{:?}", &b[..b.len().min(48)]))
        .unwrap_or_else(|| "nothing".into());
    make_str(&format!("error: the world folder was not found (looked in {}; the marker held {})", tried.join(", "), seen))
}

#[unsafe(no_mangle)]
pub extern "C" fn CbClock(n: u32, a: *const V) -> V {
    let r = impl_cb_clock(n, a);
    release_owned(&r);
    r
}

fn impl_cb_clock(_n: u32, _a: *const V) -> V {
    let e = EPOCH.get_or_init(Instant::now);
    make_num((e.elapsed().as_secs_f64() * 1000.0 % 1_000_000.0) as f32)
}

#[unsafe(no_mangle)]
pub extern "C" fn CbSaveMob(n: u32, a: *const V) -> V {
    let r = impl_cb_save_mob(n, a);
    release_owned(&r);
    r
}

fn impl_cb_save_mob(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 2 || is_null(&a[0]) {
        return make_str("error: CbSaveMob needs a mob and a path");
    }
    let path = arg_path(a, 1);
    let ovr = save::Overrides::from_values(a.get(2).unwrap_or(&V::NULL), a.get(3).unwrap_or(&V::NULL));
    let t0 = Instant::now();
    let (bytes, st) = match save::Saver::new().run(&a[0], &ovr) {
        Ok(x) => x,
        Err(e) => return make_str(&format!("error: {}", e)),
    };
    let walk_us = t0.elapsed().as_micros();
    let t1 = Instant::now();
    if let Err(e) = write_atomic(&path, &bytes) {
        return make_str(&format!("error: {}", e));
    }
    let write_us = t1.elapsed().as_micros();
    let lost = if st.lost.is_empty() { String::new() } else { format!(" lost=[{}]", st.lost.join("; ")) };
    make_str(&format!(
        "ok bytes={} objs={} vars={} lists={} icons={} walk_us={} write_us={}{}",
        st.bytes, st.objs, st.vars, st.lists, st.rscs, walk_us, write_us, lost
    ))
}

#[unsafe(no_mangle)]
pub extern "C" fn CbLoadMob(n: u32, a: *const V) -> V {
    let r = impl_cb_load_mob(n, a);
    release_owned(&r);
    r
}

fn impl_cb_load_mob(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let path = arg_path(a, 0);
    let t0 = Instant::now();
    let bytes = match std::fs::read(&path) {
        Ok(b) => b,
        Err(e) => return make_str(&format!("error: cannot read {}: {}", path, e)),
    };
    let read_us = t0.elapsed().as_micros();
    let t1 = Instant::now();
    match load::load(&bytes) {
        Ok((root, objs, extras, st)) => {
            if is_null(&root) {
                return make_str(&format!("error: the character's own type is missing: {}", st.missing_types.join(", ")));
            }
            let mut status = format!("ok objs={} read_us={} build_us={}", st.objs, read_us, t1.elapsed().as_micros());
            if !st.missing_types.is_empty() {
                status.push_str(&format!(" missing_types=[{}]", st.missing_types.join(", ")));
            }
            if st.dropped > 0 {
                status.push_str(&format!(" dropped={} [{}]", st.dropped, st.dropped_vars.join(", ")));
            }
            match a.get(1) {
                Some(out) if is_list(out) => {
                    list_write(out, &[root, objs, extras]);
                    make_str(&status)
                }
                _ => make_str("error: CbLoadMob needs a list to put the character in"),
            }
        }
        Err(e) => make_str(&format!("error: {}", e)),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn CbPeekName(n: u32, a: *const V) -> V {
    let r = impl_cb_peek_name(n, a);
    release_owned(&r);
    r
}

fn impl_cb_peek_name(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let path = arg_path(a, 0);
    match std::fs::read(&path) {
        Ok(b) => match format::peek_name(&b) {
            Some(name) => make_str_bytes(&name),
            None => V::NULL,
        },
        Err(_) => V::NULL,
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn CbTypeCode(n: u32, a: *const V) -> V {
    let r = impl_cb_type_code(n, a);
    release_owned(&r);
    r
}

fn impl_cb_type_code(n: u32, a: *const V) -> V {
    let a = args(n, a);
    match a.first() {
        Some(v) => make_num(v.tag() as f32),
        None => V::NULL,
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn CbPeekVar(n: u32, a: *const V) -> V {
    let r = impl_cb_peek_var(n, a);
    release_owned(&r);
    r
}

fn impl_cb_peek_var(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let path = arg_path(a, 0);
    let name = arg_text(a, 1);
    let bytes = match std::fs::read(&path) {
        Ok(b) => b,
        Err(_) => return V::NULL,
    };
    let blob = match format::parse(&bytes) {
        Ok(b) => b,
        Err(_) => return V::NULL,
    };
    match blob.root_field(name.as_bytes()) {
        Some(format::Val::Num(f)) => make_num(*f),
        Some(format::Val::Str(i)) => make_str_bytes(&blob.strs[*i as usize]),
        _ => V::NULL,
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn CbPatchRoot(n: u32, a: *const V) -> V {
    let r = impl_cb_patch_root(n, a);
    release_owned(&r);
    r
}

fn impl_cb_patch_root(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let path = arg_path(a, 0);
    let bytes = match std::fs::read(&path) {
        Ok(b) => b,
        Err(e) => return make_str(&format!("error: cannot read {}: {}", path, e)),
    };
    let mut blob = match format::parse(&bytes) {
        Ok(b) => b,
        Err(e) => return make_str(&format!("error: {}", e)),
    };
    let pairs = a.get(1).and_then(list_pairs).unwrap_or_default();
    let mut t = Text::new();
    let mut i = 0;
    while i + 1 < pairs.len() {
        let name = t.bytes(&pairs[i]);
        let v = pairs[i + 1];
        let val = if is_null(&v) {
            format::Val::Null
        } else if is_num(&v) {
            format::Val::Num(num(&v))
        } else if is_str(&v) {
            let b = t.bytes(&v);
            format::Val::Str(blob.intern(&b))
        } else {
            return make_str("error: CbPatchRoot takes numbers, text and null only");
        };
        if let Err(e) = blob.set_root_field(&name, val) {
            return make_str(&format!("error: {}", e));
        }
        i += 2;
    }
    match write_atomic(&path, &blob.encode()) {
        Ok(()) => make_str("ok"),
        Err(e) => make_str(&format!("error: {}", e)),
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn CbRetireOld(n: u32, a: *const V) -> V {
    let r = impl_cb_retire_old(n, a);
    release_owned(&r);
    r
}

fn impl_cb_retire_old(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let dir = arg_path(a, 0);
    let old = arg_path(a, 1);
    let entries = match std::fs::read_dir(&dir) {
        Ok(e) => e,
        Err(_) => return make_num(0.0),
    };
    let mut moved = 0;
    for e in entries.flatten() {
        let p = e.path();
        if !p.is_file() {
            continue;
        }
        let fname = e.file_name().to_string_lossy().into_owned();
        if fname.ends_with(".cbtmp") || format::has_magic(&p) {
            continue;
        }
        if std::fs::create_dir_all(&old).is_err() {
            break;
        }
        let dest = std::path::Path::new(&old).join(&fname);
        if dest.exists() {
            let _ = std::fs::remove_file(&dest);
        }
        if std::fs::rename(&p, &dest).is_ok() {
            moved += 1;
        }
    }
    make_num(moved as f32)
}

fn is_icon_store_name(n: &str) -> bool {
    match n.split_once('.') {
        Some((h, ext)) => {
            h.len() == 32
                && h.bytes().all(|c| c.is_ascii_hexdigit())
                && !ext.is_empty()
                && ext.bytes().all(|c| c.is_ascii_alphanumeric())
        }
        None => false,
    }
}

fn collect_icon_refs(dir: &std::path::Path, skip: &std::path::Path, refs: &mut std::collections::HashSet<String>, scanned: &mut usize) -> Result<(), String> {
    let entries = match std::fs::read_dir(dir) {
        Ok(e) => e,
        Err(_) => return Ok(()),
    };
    for e in entries.flatten() {
        let p = e.path();
        let meta = match std::fs::symlink_metadata(&p) {
            Ok(m) => m,
            Err(_) => continue,
        };
        if meta.file_type().is_symlink() {
            continue;
        }
        if meta.is_dir() {
            if std::fs::canonicalize(&p).map(|c| c == skip).unwrap_or(false) {
                continue;
            }
            collect_icon_refs(&p, skip, refs, scanned)?;
            continue;
        }
        let fname = e.file_name().to_string_lossy().into_owned();
        if fname.ends_with(".cbtmp") || !format::has_magic(&p) {
            continue;
        }
        let bytes = std::fs::read(&p).map_err(|err| format!("cannot read {}: {}", p.display(), err))?;
        let blob = format::parse(&bytes).map_err(|err| format!("{}: {}", p.display(), err))?;
        *scanned += 1;
        for r in blob.rscs.iter() {
            let name = String::from_utf8_lossy(&blob.strs[*r as usize]).into_owned();
            if let Some(file) = name.strip_prefix("h:") {
                refs.insert(file.to_ascii_lowercase());
            }
        }
    }
    Ok(())
}

#[unsafe(no_mangle)]
pub extern "C" fn CbPruneIcons(n: u32, a: *const V) -> V {
    let r = impl_cb_prune_icons(n, a);
    release_owned(&r);
    r
}

fn impl_cb_prune_icons(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let icon_dir = std::path::PathBuf::from(arg_path(a, 0));
    let dry = a.get(2).map(|v| is_num(v) && num(v) != 0.0).unwrap_or(true);
    let mut roots: Vec<std::path::PathBuf> = Vec::new();
    if let Some(l) = a.get(1) {
        let mut t = Text::new();
        for v in list_items(l).unwrap_or_default().iter() {
            roots.push(std::path::PathBuf::from(resolve(t.string(v))));
        }
    }
    if roots.is_empty() {
        return make_str("error: CbPruneIcons needs the folders that hold saves");
    }
    let skip = std::fs::canonicalize(&icon_dir).unwrap_or_else(|_| icon_dir.clone());
    let mut refs = std::collections::HashSet::new();
    let mut scanned = 0usize;
    for root in roots.iter() {
        if let Err(e) = collect_icon_refs(root, &skip, &mut refs, &mut scanned) {
            return make_str(&format!("error: nothing removed, a save could not be read: {}", e));
        }
    }
    let entries = match std::fs::read_dir(&icon_dir) {
        Ok(e) => e,
        Err(_) => return make_str(&format!("ok saves={} kept=0 removed=0", scanned)),
    };
    let mut kept = 0usize;
    let mut gone: Vec<String> = Vec::new();
    let mut failed: Vec<String> = Vec::new();
    for e in entries.flatten() {
        let p = e.path();
        if !p.is_file() {
            continue;
        }
        let fname = e.file_name().to_string_lossy().into_owned();
        if !is_icon_store_name(&fname) || refs.contains(&fname.to_ascii_lowercase()) {
            kept += 1;
            continue;
        }
        if dry {
            gone.push(fname);
        } else {
            match std::fs::remove_file(&p) {
                Ok(()) => gone.push(fname),
                Err(err) => failed.push(format!("{} ({})", fname, err)),
            }
        }
    }
    gone.sort();
    let mut s = format!("{} saves={} kept={} {}={}", if dry { "dry" } else { "ok" }, scanned, kept, if dry { "would_remove" } else { "removed" }, gone.len());
    if !gone.is_empty() {
        s.push_str(&format!(" files=[{}]", gone.join(", ")));
    }
    if !failed.is_empty() {
        s.push_str(&format!(" failed=[{}]", failed.join(", ")));
    }
    make_str(&s)
}
