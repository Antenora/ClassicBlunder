use crate::byond::*;
use crate::format::*;
use std::cell::RefCell;
use std::collections::HashMap;

thread_local! {
    static VAR_IDS: RefCell<HashMap<Vec<u8>, u32>> = RefCell::new(HashMap::new());
}

fn var_id(name: &[u8]) -> u32 {
    if let Some(i) = VAR_IDS.with(|m| m.borrow().get(name).copied()) {
        return i;
    }
    let end = name.iter().position(|c| *c == 0).unwrap_or(name.len());
    let i = str_id(&String::from_utf8_lossy(&name[..end]));
    VAR_IDS.with(|m| m.borrow_mut().insert(name.to_vec(), i));
    i
}

pub struct LoadStats {
    pub objs: usize,
    pub missing_types: Vec<String>,
    pub dropped_vars: Vec<String>,
    pub dropped: u32,
}

struct Ctx<'a> {
    blob: &'a Blob,
    strs: Vec<Option<V>>,
    paths: HashMap<u32, V>,
    rscs: Vec<V>,
    objs: Vec<V>,
    matrix_t: V,
    icon_t: V,
}

impl<'a> Ctx<'a> {
    fn s(&mut self, i: u32) -> V {
        let i = i as usize;
        if i >= self.strs.len() {
            return V::NULL;
        }
        if let Some(v) = self.strs[i] {
            return v;
        }
        let v = make_str_bytes(&self.blob.strs[i]);
        self.strs[i] = Some(v);
        v
    }

    fn conv(&mut self, x: &Val) -> V {
        match x {
            Val::Null | Val::Lost => V::NULL,
            Val::Num(f) => make_num(*f),
            Val::Str(i) => self.s(*i),
            Val::List(items) => {
                let vs: Vec<V> = items.iter().map(|it| self.conv(it)).collect();
                new_list(&vs)
            }
            Val::AList(pairs) => {
                let keys: Vec<V> = pairs.iter().map(|(k, _)| self.conv(k)).collect();
                let l = new_list(&keys);
                for (i, (_, v)) in pairs.iter().enumerate() {
                    if matches!(v, Val::Null) {
                        continue;
                    }
                    let vv = self.conv(v);
                    if !is_num(&keys[i]) {
                        list_set(&l, &keys[i], &vv);
                    }
                }
                l
            }
            Val::Ref(i) => self.objs.get(*i as usize).copied().unwrap_or(V::NULL),
            Val::Path(i) => self.paths.get(i).copied().unwrap_or(V::NULL),
            Val::Rsc(i) => self.rscs.get(*i as usize).copied().unwrap_or(V::NULL),
            Val::Matrix(m) => {
                let args: Vec<V> = m.iter().map(|f| make_num(*f)).collect();
                new_object(&self.matrix_t, &args).unwrap_or(V::NULL)
            }
            Val::App(fields) => {
                let mut flat: Vec<V> = Vec::with_capacity(fields.len() * 2);
                for (n, v) in fields.iter() {
                    flat.push(self.s(*n));
                    flat.push(self.conv(v));
                }
                let l = new_list(&flat);
                call_global("CharacterLoadAppearance", &[l]).unwrap_or(V::NULL)
            }
            Val::Filter(fields) => {
                let mut flat: Vec<V> = Vec::with_capacity(fields.len() * 2);
                for (n, v) in fields.iter() {
                    flat.push(self.s(*n));
                    flat.push(self.conv(v));
                }
                let l = new_list(&flat);
                call_global("CharacterLoadFilter", &[l]).unwrap_or(V::NULL)
            }
            Val::Icon(i) => match self.rscs.get(*i as usize) {
                Some(r) if !is_null(r) => new_object(&self.icon_t, &[*r]).unwrap_or(V::NULL),
                _ => V::NULL,
            },
        }
    }
}

fn collect_paths(x: &Val, out: &mut Vec<u32>) {
    match x {
        Val::Path(i) => {
            if !out.contains(i) {
                out.push(*i);
            }
        }
        Val::List(items) => {
            for it in items.iter() {
                collect_paths(it, out);
            }
        }
        Val::AList(pairs) => {
            for (k, v) in pairs.iter() {
                collect_paths(k, out);
                collect_paths(v, out);
            }
        }
        Val::App(fields) | Val::Filter(fields) => {
            for (_, v) in fields.iter() {
                collect_paths(v, out);
            }
        }
        _ => {}
    }
}

pub fn load(bytes: &[u8]) -> Result<(V, V, V, LoadStats), String> {
    let blob = parse(bytes)?;
    if blob.objs.is_empty() {
        return Err("the save holds no objects".into());
    }
    let mut path_ids: Vec<u32> = Vec::new();
    for o in blob.objs.iter() {
        for (_, v) in o.vals.iter() {
            collect_paths(v, &mut path_ids);
        }
    }
    let path_texts: Vec<V> = path_ids.iter().map(|i| make_str_bytes(&blob.strs[*i as usize])).collect();
    let rsc_texts: Vec<V> = blob.rscs.iter().map(|i| make_str_bytes(&blob.strs[*i as usize])).collect();
    let pl = new_list(&path_texts);
    let rl = new_list(&rsc_texts);
    let res = call_global("CharacterLoadResolve", &[pl, rl]).ok_or_else(|| format!("CharacterLoadResolve failed: {}", last_error()))?;
    let parts = list_items(&res).unwrap_or_default();
    if parts.len() != 2 {
        return Err("CharacterLoadResolve returned a bad result".into());
    }
    let pv = list_items(&parts[0]).unwrap_or_default();
    let rv = list_items(&parts[1]).unwrap_or_default();
    if pv.len() != path_ids.len() || rv.len() != blob.rscs.len() {
        return Err("CharacterLoadResolve returned the wrong number of values".into());
    }
    let mut paths = HashMap::new();
    for (i, id) in path_ids.iter().enumerate() {
        paths.insert(*id, pv[i]);
    }
    let mut ctx = Ctx { blob: &blob, strs: vec![None; blob.strs.len()], paths, rscs: rv, objs: Vec::with_capacity(blob.objs.len()), matrix_t: make_str("/matrix"), icon_t: make_str("/icon") };
    let mut stats = LoadStats { objs: 0, missing_types: Vec::new(), dropped_vars: Vec::new(), dropped: 0 };
    for o in blob.objs.iter() {
        let t = blob.types.get(o.type_idx as usize).ok_or("bad type index")?;
        let tv = ctx.s(t.path);
        match new_object(&tv, &[]) {
            Some(v) => {
                ctx.objs.push(v);
                stats.objs += 1;
            }
            None => {
                ctx.objs.push(V::NULL);
                let n = String::from_utf8_lossy(&blob.strs[t.path as usize]).into_owned();
                if stats.missing_types.len() < 32 && !stats.missing_types.contains(&n) {
                    stats.missing_types.push(n);
                }
            }
        }
    }
    let mut extras: Vec<V> = Vec::new();
    let mut extra_vals: Vec<(V, V)> = Vec::new();
    let mut late: Vec<(usize, u32, V)> = Vec::new();
    for (oi, o) in blob.objs.iter().enumerate() {
        let obj = ctx.objs[oi];
        if is_null(&obj) {
            continue;
        }
        let t = &blob.types[o.type_idx as usize];
        for (slot, val) in o.vals.iter() {
            let ni = match t.fields.get(*slot as usize) {
                Some(n) => *n,
                None => return Err("bad field slot".into()),
            };
            let name = &blob.strs[ni as usize];
            if name.first() == Some(&b'@') || name.as_slice() == b"key" {
                if oi == 0 {
                    let k = ctx.s(ni);
                    let v = ctx.conv(val);
                    extras.push(k);
                    extra_vals.push((k, v));
                }
                continue;
            }
            let v = ctx.conv(val);
            let id = var_id(name);
            match name.as_slice() {
                b"contents" | b"overlays" | b"underlays" | b"vis_contents" | b"filters" => late.push((oi, id, v)),
                _ => {
                    if !write(&obj, id, &v) {
                        stats.dropped += 1;
                        let n = String::from_utf8_lossy(name).into_owned();
                        if stats.dropped_vars.len() < 32 && !stats.dropped_vars.contains(&n) {
                            stats.dropped_vars.push(n);
                        }
                    }
                }
            }
        }
    }
    for (oi, id, v) in late.iter() {
        write(&ctx.objs[*oi], *id, v);
    }
    let ex = new_list(&extras);
    for (k, v) in extra_vals.iter() {
        list_set(&ex, k, v);
    }
    let objs = new_list(&ctx.objs);
    Ok((ctx.objs[0], objs, ex, stats))
}
