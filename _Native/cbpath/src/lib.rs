mod astar;
mod byond;
mod field;
mod grid;

use astar::{Query, Scratch, cheb, dir_between, search};
use byond::V;
use field::Field;
use grid::{CHUNK, Chunk, Grid};
use std::cell::RefCell;
use std::collections::HashMap;
use std::time::Instant;

const DIRECT: f32 = 16.0;
const NO_ROUTE: f32 = 32.0;
const SHARED: f32 = 64.0;
const FAIL_HOLD: f32 = 20.0;
const ROUTE_TTL: f32 = 600.0;
const CROWD_MIN: usize = 3;
const CROWD_WINDOW: f32 = 20.0;
const FIELD_TTL: f32 = 20.0;
const FIELD_MIN_R: i32 = 12;
const FIELD_MAX_R: i32 = 64;
const WIDE_MARGIN: i32 = 96;

struct Route {
    goal: (i32, i32, i32),
    origin: (i32, i32),
    steps: Vec<(i32, i32)>,
    next: usize,
    direct: bool,
    made: f32,
    failed_until: f32,
    provisional: bool,
}

#[derive(Default)]
struct Stats {
    calls: u64,
    searches: u64,
    hits: u64,
    fails: u64,
    wide: u64,
    search_us: u64,
    search_max_us: u64,
    expanded: u64,
    guessed: u64,
    fields: u64,
    field_us: u64,
    field_max_us: u64,
    field_cells: u64,
    field_steps: u64,
    call_us: u64,
    call_max_us: u64,
}

struct State {
    grid: Grid,
    scratch: Scratch,
    routes: HashMap<u64, Route>,
    fields: HashMap<u64, Field>,
    demand: HashMap<u64, Vec<(u64, f32, i32, i32, i32)>>,
    detour: HashMap<u64, f32>,
    stats: Stats,
    max_nodes: usize,
    max_side: i32,
    ticks: u64,
}

thread_local! {
    static STATE: RefCell<State> = RefCell::new(State {
        grid: Grid::new(),
        scratch: Scratch::new(),
        routes: HashMap::new(),
        fields: HashMap::new(),
        demand: HashMap::new(),
        detour: HashMap::new(),
        stats: Stats::default(),
        max_nodes: 12000,
        max_side: 192,
        ticks: 0,
    });
}

fn args<'a>(n: u32, a: *const V) -> &'a [V] {
    if a.is_null() || n == 0 {
        return &[];
    }
    unsafe { std::slice::from_raw_parts(a, n as usize) }
}

fn arg_num(a: &[V], i: usize, d: f32) -> f32 {
    if i < a.len() && byond::is_num(&a[i]) { byond::num(&a[i]) } else { d }
}

fn fill_chunk(z: i32, cx: i32, cy: i32) -> Option<Box<Chunk>> {
    let v = byond::call_global(
        "CbPathChunk",
        &[byond::make_num(z as f32), byond::make_num(cx as f32), byond::make_num(cy as f32)],
    );
    let items = byond::list_items(&v);
    if !byond::is_null(&v) {
        byond::dec_ref(&v);
    }
    if items.len() != (CHUNK * CHUNK) as usize {
        return None;
    }
    let mut c = Box::new(Chunk { tiles: [0u16; (CHUNK * CHUNK) as usize], made: 0.0 });
    for (i, it) in items.iter().enumerate() {
        c.tiles[i] = if byond::is_num(it) { byond::num(it) as u16 } else { grid::BLOCKED | grid::HARD };
    }
    Some(c)
}

fn forget_all(st: &mut State) {
    st.grid.clear();
    st.routes.clear();
    st.fields.clear();
}

fn sync_version(st: &mut State, ver: f32) {
    if st.grid.version != ver {
        forget_all(st);
        st.grid.version = ver;
    }
}

fn prune(st: &mut State, now: f32) {
    st.ticks += 1;
    if st.ticks % 512 != 0 {
        return;
    }
    st.routes.retain(|_, r| now >= r.made && now - r.made < ROUTE_TTL);
    st.fields.retain(|_, f| now >= f.made && now - f.made < FIELD_TTL * 5.0);
    st.demand.retain(|_, v| v.iter().any(|e| now >= e.1 && now - e.1 < CROWD_WINDOW * 5.0));
    st.detour.retain(|_, t| now >= *t && now - *t < CROWD_WINDOW * 5.0);
}

fn query(st: &State, m: (i32, i32, i32), g: (i32, i32, i32), stop: i32, mover: u32, margin: i32) -> Query {
    Query {
        sx: m.0,
        sy: m.1,
        gx: g.0,
        gy: g.1,
        z: m.2,
        stop,
        mover,
        max_nodes: st.max_nodes,
        margin,
        max_side: st.max_side,
    }
}

fn plan(st: &mut State, key: u64, gkey: u64, m: (i32, i32, i32), g: (i32, i32, i32), stop: i32, mover: u32, now: f32) -> f32 {
    let d = cheb(m.0, m.1, g.0, g.1);
    let margin = (d / 2).clamp(12, 64);
    let t0 = Instant::now();
    let q = query(st, m, g, stop, mover, margin);
    let mut found = search(&mut st.grid, &mut st.scratch, &q, &mut fill_chunk);
    if found.is_none() && margin < WIDE_MARGIN {
        st.stats.wide += 1;
        let q = query(st, m, g, stop, mover, WIDE_MARGIN);
        found = search(&mut st.grid, &mut st.scratch, &q, &mut fill_chunk);
    }
    let us = t0.elapsed().as_micros() as u64;
    st.stats.searches += 1;
    st.stats.search_us += us;
    st.stats.search_max_us = st.stats.search_max_us.max(us);
    match found {
        Some(f) if !f.steps.is_empty() => {
            st.stats.expanded += f.expanded as u64;
            let direct = (f.steps.len() as i32) <= (d - stop).max(1);
            if !direct {
                st.detour.insert(gkey, now);
            }
            let first = f.steps[0];
            let provisional = st.grid.guessed;
            if provisional {
                st.stats.guessed += 1;
            }
            st.routes.insert(key, Route { goal: g, origin: (m.0, m.1), steps: f.steps, next: 0, direct, made: now, failed_until: 0.0, provisional });
            dir_between(m.0, m.1, first.0, first.1) as f32 + if direct { DIRECT } else { 0.0 }
        }
        Some(_) => 0.0,
        None => {
            st.detour.insert(gkey, now);
            st.stats.fails += 1;
            let hold = if st.grid.guessed { now } else { now + FAIL_HOLD };
            st.routes.insert(key, Route { goal: g, origin: (m.0, m.1), steps: Vec::new(), next: 0, direct: false, made: now, failed_until: hold, provisional: st.grid.guessed });
            NO_ROUTE
        }
    }
}

fn cached(st: &mut State, key: u64, m: (i32, i32, i32), g: (i32, i32, i32), now: f32) -> Option<f32> {
    let r = st.routes.get_mut(&key)?;
    if r.goal.2 != g.2 || cheb(r.goal.0, r.goal.1, g.0, g.1) > 1 || now < r.made || now - r.made > ROUTE_TTL {
        return None;
    }
    if r.provisional && now != r.made {
        return None;
    }
    if r.failed_until > 0.0 {
        return if now < r.failed_until { Some(NO_ROUTE) } else { None };
    }
    if (m.0, m.1) != r.origin {
        let lo = r.next.saturating_sub(1);
        let hi = (r.next + 3).min(r.steps.len());
        let at = (lo..hi).find(|&k| r.steps[k] == (m.0, m.1))?;
        r.next = at + 1;
    }
    let nxt = *r.steps.get(r.next)?;
    if cheb(m.0, m.1, nxt.0, nxt.1) != 1 {
        return None;
    }
    Some(dir_between(m.0, m.1, nxt.0, nxt.1) as f32 + if r.direct { DIRECT } else { 0.0 })
}

fn crowd(st: &mut State, gkey: u64, mkey: u64, m: (i32, i32, i32), g: (i32, i32, i32), mover: u32, now: f32) -> Option<f32> {
    let d = cheb(m.0, m.1, g.0, g.1);
    let list = st.demand.entry(gkey).or_default();
    list.retain(|e| e.0 != mkey && now >= e.1 && now - e.1 <= CROWD_WINDOW);
    list.push((mkey, now, d, m.0, m.1));
    if list.len() < CROWD_MIN {
        return None;
    }
    let need = list.iter().map(|e| e.2).max().unwrap_or(d) + 8;
    let detoured = st.detour.get(&gkey).is_some_and(|t| now >= *t && now - *t <= CROWD_WINDOW);
    if !detoured {
        return None;
    }
    let radius = need.clamp(FIELD_MIN_R, FIELD_MAX_R);
    let stale = match st.fields.get(&gkey) {
        None => true,
        Some(f) => {
            f.z != g.2
                || cheb(f.anchor.0, f.anchor.1, g.0, g.1) > 1
                || now < f.made
                || now - f.made > FIELD_TTL
                || (d < FIELD_MAX_R && !f.covers(m.0, m.1) && f.made != now)
                || (f.provisional && f.made != now)
        }
    };
    if stale {
        let t0 = Instant::now();
        let targets: Vec<(i32, i32)> = st.demand.get(&gkey).map(|v| v.iter().map(|e| (e.3, e.4)).collect()).unwrap_or_default();
        let mut f = Field::build(&mut st.grid, g.2, (g.0, g.1), mover, radius, &targets, now, &mut fill_chunk);
        f.provisional = st.grid.guessed;
        let us = t0.elapsed().as_micros() as u64;
        st.stats.fields += 1;
        st.stats.field_us += us;
        st.stats.field_max_us = st.stats.field_max_us.max(us);
        st.stats.field_cells += f.expanded as u64;
        st.fields.insert(gkey, f);
    }
    let f = st.fields.get_mut(&gkey)?;
    let (dir, direct) = f.next(&mut st.grid, m.0, m.1, &mut fill_chunk)?;
    st.stats.field_steps += 1;
    Some(dir as f32 + SHARED + if direct { DIRECT } else { 0.0 })
}

#[unsafe(no_mangle)]
pub extern "C" fn PathVersion(_n: u32, _a: *const V) -> V {
    byond::make_str("cbpath 1")
}

#[unsafe(no_mangle)]
pub extern "C" fn PathSetup(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let maxx = arg_num(a, 0, 0.0) as i32;
    let maxy = arg_num(a, 1, 0.0) as i32;
    let nodes = arg_num(a, 2, 12000.0) as usize;
    let side = arg_num(a, 3, 192.0) as i32;
    let ttl = arg_num(a, 4, 3000.0);
    let per_tick = arg_num(a, 5, 4.0) as u32;
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        let st = &mut *st;
        st.grid.maxx = maxx;
        st.grid.maxy = maxy;
        st.grid.ttl = ttl.max(10.0);
        st.grid.fill_per_tick = per_tick.max(1);
        st.max_nodes = nodes.max(256);
        st.max_side = side.clamp(32, 1024);
        forget_all(st);
        st.demand.clear();
        st.detour.clear();
    });
    byond::make_num(1.0)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathNext(n: u32, a: *const V) -> V {
    let t0 = Instant::now();
    let a = args(n, a);
    if a.len() < 6 {
        return byond::make_num(NO_ROUTE);
    }
    let mx = byond::xyz(&a[0]);
    let gx = byond::xyz(&a[1]);
    let mover = arg_num(a, 2, 1.0) as u32;
    let ver = arg_num(a, 3, 0.0);
    let now = arg_num(a, 4, 0.0);
    let stop = arg_num(a, 5, 0.0).max(0.0) as i32;
    let share = arg_num(a, 6, 1.0) != 0.0;
    if mx.z <= 0 || gx.z <= 0 || mx.z != gx.z {
        return byond::make_num(NO_ROUTE);
    }
    let m = (mx.x as i32, mx.y as i32, mx.z as i32);
    let g = (gx.x as i32, gx.y as i32, gx.z as i32);
    let mkey = a[0].key();
    let key = mkey ^ ((mover as u64) << 56);
    let gkey = a[1].key() ^ ((mover as u64) << 56);
    let out = STATE.with(|s| {
        let mut st = s.borrow_mut();
        let st = &mut *st;
        sync_version(st, ver);
        st.grid.begin(now);
        st.stats.calls += 1;
        prune(st, now);
        if cheb(m.0, m.1, g.0, g.1) <= stop {
            return 0.0;
        }
        if share {
            if let Some(r) = crowd(st, gkey, mkey, m, g, mover, now) {
                return r;
            }
        }
        if let Some(r) = cached(st, key, m, g, now) {
            st.stats.hits += 1;
            return r;
        }
        plan(st, key, gkey, m, g, stop, mover, now)
    });
    let us = t0.elapsed().as_micros() as u64;
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        st.stats.call_us += us;
        st.stats.call_max_us = st.stats.call_max_us.max(us);
    });
    byond::make_num(out)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathRouteText(n: u32, a: *const V) -> V {
    let a = args(n, a);
    if a.len() < 4 {
        return V::NULL;
    }
    let mx = byond::xyz(&a[0]);
    let gx = byond::xyz(&a[1]);
    let mover = arg_num(a, 2, 1.0) as u32;
    let stop = arg_num(a, 3, 0.0).max(0.0) as i32;
    let now = arg_num(a, 4, 0.0);
    if mx.z <= 0 || mx.z != gx.z {
        return V::NULL;
    }
    let m = (mx.x as i32, mx.y as i32, mx.z as i32);
    let g = (gx.x as i32, gx.y as i32, gx.z as i32);
    let text = STATE.with(|s| {
        let mut st = s.borrow_mut();
        let st = &mut *st;
        st.grid.unlimited(now);
        let d = cheb(m.0, m.1, g.0, g.1);
        let mut q = query(st, m, g, stop, mover, (d / 2).clamp(12, 64));
        let mut found = search(&mut st.grid, &mut st.scratch, &q, &mut fill_chunk);
        if found.is_none() {
            q.margin = WIDE_MARGIN;
            found = search(&mut st.grid, &mut st.scratch, &q, &mut fill_chunk);
        }
        match found {
            Some(f) => {
                let parts: Vec<String> = f.steps.iter().map(|(x, y)| format!("{},{}", x, y)).collect();
                format!("{};{}", f.expanded, parts.join(";"))
            }
            None => String::new(),
        }
    });
    byond::make_str(&text)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathTileFlags(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let x = arg_num(a, 0, 0.0) as i32;
    let y = arg_num(a, 1, 0.0) as i32;
    let z = arg_num(a, 2, 0.0) as i32;
    let t = STATE.with(|s| {
        let mut st = s.borrow_mut();
        let now = st.grid.now;
        st.grid.unlimited(now);
        st.grid.tile(x, y, z, &mut fill_chunk)
    });
    byond::make_num(t as f32)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathDirty(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let z = arg_num(a, 0, 0.0) as i32;
    let x1 = arg_num(a, 1, 0.0) as i32;
    let y1 = arg_num(a, 2, 0.0) as i32;
    let x2 = arg_num(a, 3, x1 as f32) as i32;
    let y2 = arg_num(a, 4, y1 as f32) as i32;
    let dropped = STATE.with(|s| {
        let mut st = s.borrow_mut();
        let st = &mut *st;
        let k = st.grid.dirty(z, x1, y1, x2, y2);
        if k > 0 {
            st.routes.clear();
            st.fields.clear();
        }
        k
    });
    byond::make_num(dropped as f32)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathForgetRoutes(_n: u32, _a: *const V) -> V {
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        st.routes.clear();
        st.fields.clear();
    });
    byond::make_num(1.0)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathReset(_n: u32, _a: *const V) -> V {
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        let st = &mut *st;
        forget_all(st);
        st.demand.clear();
        st.detour.clear();
    });
    byond::make_num(1.0)
}

#[unsafe(no_mangle)]
pub extern "C" fn PathStats(n: u32, a: *const V) -> V {
    let a = args(n, a);
    let reset = arg_num(a, 0, 0.0) != 0.0;
    let text = STATE.with(|s| {
        let mut st = s.borrow_mut();
        let t = {
            let x = &st.stats;
            format!(
                "calls={} hits={} searches={} wide={} fails={} guessed={} search_us={} search_max_us={} expanded={} fields={} field_us={} field_max_us={} field_cells={} field_steps={} call_us={} call_max_us={} fills={} fill_us={} chunks={} routes={}",
                x.calls,
                x.hits,
                x.searches,
                x.wide,
                x.fails,
                x.guessed,
                x.search_us,
                x.search_max_us,
                x.expanded,
                x.fields,
                x.field_us,
                x.field_max_us,
                x.field_cells,
                x.field_steps,
                x.call_us,
                x.call_max_us,
                st.grid.fills,
                st.grid.fill_us,
                st.grid.chunks.len(),
                st.routes.len()
            )
        };
        if reset {
            st.stats = Stats::default();
            st.grid.fills = 0;
            st.grid.fill_us = 0;
        }
        t
    });
    byond::make_str(&text)
}
