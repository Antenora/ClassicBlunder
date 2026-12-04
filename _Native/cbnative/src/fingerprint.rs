use crate::byond::{self, Text, TypeTest, V};
use crate::md5::Md5;
use std::collections::{HashMap, HashSet};

pub const CHUNK: i64 = 16;

pub type Key = (i64, i64, i64);

pub struct Inputs {
    pub turfs: V,
    pub custom_turfs: V,
    pub tiles: V,
    pub maps: [V; 3],
    pub objects: V,
    pub maxx: i64,
    pub maxy: i64,
}

fn text2num(s: &str) -> Option<f64> {
    let t = s.trim_start();
    let b = t.as_bytes();
    let mut end = 0;
    if end < b.len() && (b[end] == b'-' || b[end] == b'+') {
        end += 1;
    }
    let ds = end;
    while end < b.len() && b[end].is_ascii_digit() {
        end += 1;
    }
    if end < b.len() && b[end] == b'.' {
        end += 1;
        while end < b.len() && b[end].is_ascii_digit() {
            end += 1;
        }
    }
    if end == ds {
        return None;
    }
    t[..end].parse::<f64>().ok()
}

fn chunk_of(x: i64, y: i64, z: i64) -> Key {
    (z, (x - 1).div_euclid(CHUNK), (y - 1).div_euclid(CHUNK))
}

pub fn key_text(k: &Key) -> String {
    format!("{},{},{}", k.0, k.1, k.2)
}

pub fn parse_key(s: &str) -> Option<Key> {
    let p: Vec<&str> = s.split(',').collect();
    if p.len() < 3 {
        return None;
    }
    Some((text2num(p[0])? as i64, text2num(p[1])? as i64, text2num(p[2])? as i64))
}

fn coord_key(s: &str) -> Option<(f64, f64, f64)> {
    let p: Vec<&str> = s.split(',').collect();
    if p.len() < 3 {
        return None;
    }
    Some((text2num(p[0]).unwrap_or(0.0), text2num(p[1]).unwrap_or(0.0), text2num(p[2]).unwrap_or(0.0)))
}

struct Ordered {
    order: Vec<Key>,
    set: HashSet<Key>,
}

impl Ordered {
    fn new() -> Ordered {
        Ordered { order: Vec::new(), set: HashSet::new() }
    }
    fn add(&mut self, k: Key) {
        if self.set.insert(k) {
            self.order.push(k);
        }
    }
}

pub struct Fingerprint {
    text: Text,
    md5: Md5,
    def_cache: HashMap<u64, String>,
    held_defs: HashMap<u64, V>,
    t_custom_turf: TypeTest,
    t_obj: TypeTest,
    t_obj_turfs: TypeTest,
    t_katie: TypeTest,
    t_custom_obj: TypeTest,
    t_turf: TypeTest,
    turf_ids: Vec<u32>,
    obj_ids: Vec<u32>,
    def_ids: Vec<u32>,
    id_roof: u32,
    id_contents: u32,
    id_loc: u32,
}

impl Fingerprint {
    pub fn new() -> Fingerprint {
        let turf_names = ["type", "icon", "icon_state", "dir", "SecondaryTurfType", "EdgeOptOut", "Lava", "Water", "Shallow"];
        let obj_names = ["type", "icon", "icon_state", "dir", "pixel_x", "pixel_y", "step_x", "step_y"];
        let def_names = [
            "kind", "name", "fname", "icon_state", "density", "opacity", "roof", "layerv", "pixelX", "pixelY", "edge", "hash", "material", "cliff", "stairs", "profile", "fixture",
        ];
        Fingerprint {
            text: Text::new(),
            md5: Md5::new(),
            def_cache: HashMap::new(),
            held_defs: HashMap::new(),
            t_custom_turf: TypeTest::new("/turf/CustomTurf"),
            t_obj: TypeTest::new("/obj"),
            t_obj_turfs: TypeTest::new("/obj/Turfs"),
            t_katie: TypeTest::new("/obj/KatieObj"),
            t_custom_obj: TypeTest::new("/obj/Turfs/CustomObj1"),
            t_turf: TypeTest::new("/turf"),
            turf_ids: turf_names.iter().map(|n| byond::str_id(n)).collect(),
            obj_ids: obj_names.iter().map(|n| byond::str_id(n)).collect(),
            def_ids: def_names.iter().map(|n| byond::str_id(n)).collect(),
            id_roof: byond::str_id("Roof"),
            id_contents: byond::str_id("contents"),
            id_loc: byond::str_id("loc"),
        }
    }

    fn fields(&mut self, o: &V, ids: &[u32], out: &mut Vec<u8>) {
        for (i, id) in ids.iter().enumerate() {
            if i > 0 {
                out.push(b'|');
            }
            let v = byond::read(o, *id);
            self.text.append(&v, out);
            byond::release(&v);
        }
    }

    fn hold_def(&mut self, d: V) {
        if byond::is_null(&d) {
            return;
        }
        if self.held_defs.contains_key(&d.key()) {
            byond::release(&d);
        } else {
            self.held_defs.insert(d.key(), d);
        }
    }

    fn def_sig(&mut self, d: &V, out: &mut Vec<u8>) {
        if byond::is_null(d) {
            out.push(b'-');
            return;
        }
        let k = d.key();
        if let Some(s) = self.def_cache.get(&k) {
            out.extend_from_slice(s.as_bytes());
            return;
        }
        let mut s = Vec::new();
        let ids = self.def_ids.clone();
        self.fields(d, &ids, &mut s);
        let st = String::from_utf8_lossy(&s).into_owned();
        out.extend_from_slice(st.as_bytes());
        self.def_cache.insert(k, st);
    }

    pub fn tile_sig(&mut self, t: &V, out: &mut Vec<u8>) {
        let ids = self.turf_ids.clone();
        self.fields(t, &ids, out);
        if self.t_custom_turf.test(t) {
            out.extend_from_slice(b"|R");
            let r = byond::read(t, self.id_roof);
            self.text.append(&r, out);
            byond::release(&r);
            out.push(b'|');
            let d = byond::call_global("BuildCustomDefForTurf", &[*t]);
            self.def_sig(&d, out);
            self.hold_def(d);
        }
        let contents = byond::read(t, self.id_contents);
        let items = byond::list_items(&contents);
        let mut os: Vec<Vec<u8>> = Vec::new();
        let oids = self.obj_ids.clone();
        for o in items.iter() {
            if !self.t_obj.test(o) {
                continue;
            }
            if !self.t_obj_turfs.test(o) && !self.t_katie.test(o) {
                continue;
            }
            let mut s = Vec::new();
            self.fields(o, &oids, &mut s);
            if self.t_custom_obj.test(o) {
                s.push(b'|');
                let d = byond::call_global("BuildCustomDefForObj", &[*o]);
                self.def_sig(&d, &mut s);
                self.hold_def(d);
            }
            let mut at = os.len();
            for (i, e) in os.iter().enumerate() {
                if s.as_slice() < e.as_slice() {
                    at = i;
                    break;
                }
            }
            os.insert(at, s);
        }
        byond::release_special_items(&contents, &items);
        byond::release(&contents);
        for s in os.iter() {
            out.extend_from_slice(b"|o");
            out.extend_from_slice(s);
        }
    }

    fn atom_chunk(&self, v: &V) -> Option<Key> {
        let p = byond::xyz(v);
        if p.z <= 0 {
            return None;
        }
        Some(chunk_of(p.x as i64, p.y as i64, p.z as i64))
    }

    pub fn scope(&mut self, inp: &Inputs) -> Vec<Key> {
        let mut s = Ordered::new();
        for list in [&inp.turfs, &inp.custom_turfs, &inp.tiles] {
            let items = byond::list_items(list);
            for t in items.iter() {
                if let Some(k) = self.atom_chunk(t) {
                    s.add(k);
                }
            }
            byond::release_special_items(list, &items);
        }
        for m in inp.maps.iter() {
            if byond::is_null(m) {
                continue;
            }
            let pairs = byond::list_pairs(m);
            let mut i = 0;
            while i + 1 < pairs.len() {
                let ks = self.text.string(&pairs[i]);
                if let Some((x, y, z)) = coord_key(&ks) {
                    s.add(chunk_of(x.floor() as i64, y.floor() as i64, z.floor() as i64));
                }
                i += 2;
            }
            byond::release_all(&pairs);
        }
        let objects = byond::list_items(&inp.objects);
        for o in objects.iter() {
            let loc = byond::read(o, self.id_loc);
            if self.t_turf.test(&loc) && (self.t_obj_turfs.test(o) || self.t_katie.test(o)) {
                if let Some(k) = self.atom_chunk(&loc) {
                    s.add(k);
                }
            }
            byond::release(&loc);
        }
        byond::release_special_items(&inp.objects, &objects);
        let cxm = (inp.maxx - 1).div_euclid(CHUNK);
        let cym = (inp.maxy - 1).div_euclid(CHUNK);
        let mut out = Ordered::new();
        for k in s.order.iter() {
            for dx in -1..=1 {
                let nx = k.1 + dx;
                if nx < 0 || nx > cxm {
                    continue;
                }
                for dy in -1..=1 {
                    let ny = k.2 + dy;
                    if ny < 0 || ny > cym {
                        continue;
                    }
                    out.add((k.0, nx, ny));
                }
            }
        }
        out.order
    }

    fn buckets(&mut self, inp: &Inputs, scope: &HashSet<Key>) -> HashMap<Key, Vec<(usize, Vec<u8>)>> {
        let mut b: HashMap<Key, Vec<(usize, Vec<u8>)>> = HashMap::new();
        let tags = [b'e', b'c', b'f'];
        for (mi, m) in inp.maps.iter().enumerate() {
            if byond::is_null(m) {
                continue;
            }
            let pairs = byond::list_pairs(m);
            let mut i = 0;
            while i + 1 < pairs.len() {
                let ks = self.text.string(&pairs[i]);
                let val = pairs[i + 1];
                i += 2;
                let p: Vec<&str> = ks.split(',').collect();
                if p.len() < 3 {
                    continue;
                }
                let (x, y, z) = match (text2num(p[0]), text2num(p[1]), text2num(p[2])) {
                    (Some(x), Some(y), Some(z)) if x != 0.0 && y != 0.0 && z != 0.0 => (x.floor() as i64, y.floor() as i64, z.floor() as i64),
                    _ => continue,
                };
                let ck = chunk_of(x, y, z);
                if !scope.contains(&ck) {
                    continue;
                }
                let slot = ((y - 1).rem_euclid(CHUNK) * CHUNK + (x - 1).rem_euclid(CHUNK)) as usize;
                let mut s = vec![b'|', tags[mi]];
                self.text.append(&val, &mut s);
                b.entry(ck).or_default().push((slot, s));
            }
            byond::release_all(&pairs);
        }
        b
    }

    pub fn hashes(&mut self, inp: &Inputs, scope: &[Key]) -> Vec<(Key, Vec<u8>)> {
        let set: HashSet<Key> = scope.iter().cloned().collect();
        let b = self.buckets(inp, &set);
        let mut res = Vec::with_capacity(scope.len());
        let n = (CHUNK * CHUNK) as usize;
        let mut sig = Vec::with_capacity(512);
        for k in scope.iter() {
            let mut slots: Vec<Option<Vec<u8>>> = vec![None; n];
            let x0 = k.1 * CHUNK;
            let y0 = k.2 * CHUNK;
            'rows: for dy in 0..CHUNK {
                let y = y0 + dy + 1;
                if y > inp.maxy {
                    break 'rows;
                }
                for dx in 0..CHUNK {
                    let x = x0 + dx + 1;
                    if x > inp.maxx {
                        break;
                    }
                    if y < 1 || x < 1 {
                        continue;
                    }
                    let t = byond::locate(x as i32, y as i32, k.0 as i32);
                    if byond::is_null(&t) {
                        continue;
                    }
                    sig.clear();
                    self.tile_sig(&t, &mut sig);
                    slots[(dy * CHUNK + dx) as usize] = Some(sig.clone());
                }
            }
            if let Some(list) = b.get(k) {
                for (slot, s) in list.iter() {
                    match &mut slots[*slot] {
                        Some(v) => v.extend_from_slice(s),
                        None => slots[*slot] = Some(s.clone()),
                    }
                }
            }
            let mut h = Vec::with_capacity(n * 8);
            for s in slots.iter() {
                match s {
                    None => h.extend_from_slice(b"--------"),
                    Some(v) => self.md5.hex8(v, &mut h),
                }
            }
            res.push((*k, h));
        }
        res
    }
}

impl Drop for Fingerprint {
    fn drop(&mut self) {
        for (_, d) in self.held_defs.drain() {
            byond::release(&d);
        }
    }
}

pub fn read_stored(path: &str) -> (Vec<Key>, HashMap<Key, Vec<u8>>) {
    let mut order = Vec::new();
    let mut map = HashMap::new();
    let raw = match std::fs::read(path) {
        Ok(r) => r,
        Err(_) => return (order, map),
    };
    for line in raw.split(|c| *c == b'\n') {
        let line: Vec<u8> = line.iter().cloned().filter(|c| *c != b'\r').collect();
        let tab = match line.iter().position(|c| *c == b'\t') {
            Some(t) => t,
            None => continue,
        };
        let ks = String::from_utf8_lossy(&line[..tab]).into_owned();
        if let Some(k) = parse_key(&ks) {
            if let std::collections::hash_map::Entry::Vacant(e) = map.entry(k) {
                e.insert(line[tab + 1..].to_vec());
                order.push(k);
            }
        }
    }
    (order, map)
}
