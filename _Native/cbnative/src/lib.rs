mod byond;
mod fingerprint;
mod md5;
mod palette;
mod sheets;

use byond::V;
use fingerprint::{Fingerprint, Inputs};
use std::cell::RefCell;
use std::time::Instant;

thread_local! {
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

fn inputs(a: &[V]) -> Option<Inputs> {
    if a.len() < 9 {
        return None;
    }
    Some(Inputs {
        turfs: a[0],
        custom_turfs: a[1],
        tiles: a[2],
        maps: [a[3], a[4], a[5]],
        objects: a[6],
        maxx: byond::num(&a[7]) as i64,
        maxy: byond::num(&a[8]) as i64,
    })
}

#[unsafe(no_mangle)]
pub extern "C" fn MapVisChunkText(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let inp = match inputs(a) {
        Some(i) => i,
        None => return V::NULL,
    };
    let t0 = Instant::now();
    let mut f = Fingerprint::new();
    let scope = f.scope(&inp);
    let t1 = t0.elapsed().as_millis();
    let h = f.hashes(&inp, &scope);
    let mut out: Vec<u8> = Vec::with_capacity(h.len() * 2100);
    for (i, (k, v)) in h.iter().enumerate() {
        if i > 0 {
            out.push(b'\n');
        }
        out.extend_from_slice(fingerprint::key_text(k).as_bytes());
        out.push(b'\t');
        out.extend_from_slice(v);
    }
    set_last(format!("chunks={} scope_ms={} total_ms={}", h.len(), t1, t0.elapsed().as_millis()));
    byond::make_str(&String::from_utf8_lossy(&out))
}

#[unsafe(no_mangle)]
pub extern "C" fn MapVisDirty(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let inp = match inputs(a) {
        Some(i) => i,
        None => return V::NULL,
    };
    if a.len() < 10 {
        return V::NULL;
    }
    let t0 = Instant::now();
    let mut f = Fingerprint::new();
    let path = world_path(&a[9]);
    let (stored_order, stored) = fingerprint::read_stored(&path);
    let mut scope = f.scope(&inp);
    let mut seen: std::collections::HashSet<fingerprint::Key> = scope.iter().cloned().collect();
    for k in stored_order.iter() {
        if seen.insert(*k) {
            scope.push(*k);
        }
    }
    let t1 = t0.elapsed().as_millis();
    let h = f.hashes(&inp, &scope);
    let mut dirty_keys: Vec<V> = Vec::new();
    let mut dirty_tiles: Vec<V> = Vec::new();
    let chunk = fingerprint::CHUNK;
    for (k, hv) in h.iter() {
        let sv = stored.get(k);
        if sv.map(|s| s.as_slice() == hv.as_slice()).unwrap_or(false) {
            continue;
        }
        dirty_keys.push(byond::make_str(&fingerprint::key_text(k)));
        let x0 = k.1 * chunk;
        let y0 = k.2 * chunk;
        for i in 0..(chunk * chunk) as usize {
            let a8 = i * 8;
            if let Some(s) = sv {
                if s.len() >= a8 + 8 && hv.len() >= a8 + 8 && s[a8..a8 + 8] == hv[a8..a8 + 8] {
                    continue;
                }
            }
            let x = x0 + (i as i64 % chunk) + 1;
            let y = y0 + (i as i64 / chunk) + 1;
            if x < 1 || y < 1 || x > inp.maxx || y > inp.maxy {
                continue;
            }
            dirty_tiles.push(byond::make_num(x as f32));
            dirty_tiles.push(byond::make_num(y as f32));
            dirty_tiles.push(byond::make_num(k.0 as f32));
        }
    }
    let total = h.len();
    set_last(format!("chunks={} stored={} dirty_chunks={} dirty_tiles={} scope_ms={} total_ms={}", total, stored.len(), dirty_keys.len(), dirty_tiles.len() / 3, t1, t0.elapsed().as_millis()));
    let dk = byond::new_list(&dirty_keys);
    byond::release_all(&dirty_keys);
    let dt = byond::new_list(&dirty_tiles);
    let res = byond::new_list(&[dk, dt, byond::make_num(total as f32)]);
    byond::release(&dk);
    byond::release(&dt);
    res
}

fn f_text(v: &V) -> String {
    let mut t = byond::Text::new();
    t.string(v)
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

fn world_path(v: &V) -> String {
    let s = f_text(v);
    let p = std::path::Path::new(&s);
    if p.is_absolute() {
        return s;
    }
    match world_dir() {
        Some(d) => d.join(p).to_string_lossy().into_owned(),
        None => s,
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn NativeWorldDir(_n: u32, _a: *const V) -> V {
    byond::make_str(&world_dir().map(|d| d.to_string_lossy().into_owned()).unwrap_or_default())
}

#[unsafe(no_mangle)]
pub extern "C" fn NativeLast(_n: u32, _a: *const V) -> V {
    let s = LAST.with(|l| l.borrow().clone());
    byond::make_str(&s)
}

#[unsafe(no_mangle)]
pub extern "C" fn MapVisTileSigText(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.is_empty() {
        return V::NULL;
    }
    let mut f = Fingerprint::new();
    let mut out = Vec::new();
    f.tile_sig(&a[0], &mut out);
    byond::make_str(&String::from_utf8_lossy(&out))
}

#[unsafe(no_mangle)]
pub extern "C" fn MapVisBuildSheets(n: u32, a: *const V, waiting: V) {
    let a = args(n, a);
    if a.len() < 2 {
        let v = byond::make_str("error: missing arguments");
        byond::ret(&waiting, &v);
        byond::release(&v);
        return;
    }
    let icons_dir = world_path(&a[0]);
    let gen_dir = world_path(&a[1]);
    byond::inc_ref(&waiting);
    std::thread::spawn(move || {
        let t0 = Instant::now();
        let msg = match sheets::build(std::path::Path::new(&icons_dir), std::path::Path::new(&gen_dir)) {
            Ok(r) => format!("ok sheets={} packed={} kept_as_files={} bytes={} ms={}", r.sheets, r.packed, r.skipped, r.bytes, t0.elapsed().as_millis()),
            Err(e) => format!("error: {}", e),
        };
        let v = byond::make_str(&msg);
        byond::ret(&waiting, &v);
        byond::dec_ref(&v);
        byond::dec_ref(&waiting);
    });
}

#[unsafe(no_mangle)]
pub extern "C" fn MapVisPalette(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 6 {
        set_last("error: missing arguments".into());
        return V::NULL;
    }
    let t0 = Instant::now();
    let inp = palette::PaletteInputs {
        palette_path: world_path(&a[0]),
        sheets_path: world_path(&a[1]),
        sheet_res: byond::list_items(&a[2]),
        icons: a[3],
        image_type: a[4],
        matrix_type: a[5],
    };
    let built = palette::build(&inp);
    byond::release_special_items(&a[2], &inp.sheet_res);
    match built {
        Ok(imgs) => {
            set_last(format!("ok images={} ms={}", imgs.len(), t0.elapsed().as_millis()));
            let l = byond::new_list(&imgs);
            byond::release_all(&imgs);
            l
        }
        Err(e) => {
            set_last(format!("error: {}", e));
            V::NULL
        }
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn sheets_round_trip() {
        let icons = std::path::Path::new("C:/GenClaude/realboot/Saves/MapVisuals/icons");
        let src_gen = std::path::Path::new("C:/GenClaude/realboot/Saves/MapVisuals/g5");
        if !icons.exists() || !src_gen.exists() {
            return;
        }
        let gdir = std::env::temp_dir().join("cbnative_sheet_test");
        let _ = std::fs::remove_dir_all(&gdir);
        std::fs::create_dir_all(&gdir).unwrap();
        std::fs::copy(src_gen.join("palette.txt"), gdir.join("palette.txt")).unwrap();
        std::fs::copy(src_gen.join("tiles.txt"), gdir.join("tiles.txt")).unwrap();
        let t0 = std::time::Instant::now();
        let r = crate::sheets::build(icons, &gdir).unwrap();
        eprintln!("sheets={} packed={} skipped={} bytes={} ms={}", r.sheets, r.packed, r.skipped, r.bytes, t0.elapsed().as_millis());
        let idx = std::fs::read_to_string(gdir.join("sheets.txt")).unwrap();
        let mut sheets = std::collections::HashMap::new();
        let mut checked = 0;
        for l in idx.lines().skip(1) {
            let (id, n) = l.split_once(char::from(9u8)).unwrap();
            let sheet = sheets.entry(n.to_string()).or_insert_with(|| crate::sheets::decode(&std::fs::read(gdir.join("sheets").join(format!("s{}.dmi", n))).unwrap()).unwrap());
            let src = crate::sheets::decode(&std::fs::read(icons.join(format!("{}.dmi", id))).unwrap()).unwrap();
            let mut k = 0usize;
            let mut found = false;
            for (name, st) in sheet.states.iter() {
                if name == id {
                    found = true;
                    assert_eq!(st.frames, src.states[0].1.frames);
                    assert_eq!(st.extra, src.states[0].1.extra);
                    let cols = sheet.width as usize / 32;
                    let spr = src.width as usize / 32;
                    for fr in 0..st.frames as usize {
                        let (dx, dy) = (((k + fr) % cols) * 32, ((k + fr) / cols) * 32);
                        let (sx, sy) = ((fr % spr) * 32, (fr / spr) * 32);
                        for y in 0..32 {
                            let a = &sheet.rgba[((dy + y) * sheet.width as usize + dx) * 4..((dy + y) * sheet.width as usize + dx) * 4 + 128];
                            let b = &src.rgba[((sy + y) * src.width as usize + sx) * 4..((sy + y) * src.width as usize + sx) * 4 + 128];
                            assert_eq!(a, b, "pixel mismatch in {} frame {}", id, fr);
                        }
                    }
                    break;
                }
                k += st.frames as usize;
            }
            assert!(found, "state {} missing", id);
            checked += 1;
        }
        eprintln!("checked {} packed icons pixel for pixel", checked);
        assert_eq!(checked, r.packed);
    }
}
