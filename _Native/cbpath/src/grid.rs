use std::collections::HashMap;

pub const CHUNK: i32 = 16;
pub const BLOCKED: u16 = 1;
pub const COVERED: u16 = 2;
pub const STAIRS: u16 = 4;
pub const WATER: u16 = 8;
pub const HARD: u16 = 16;

pub const MOVER_DENSE: u32 = 1;
pub const MOVER_EXEMPT: u32 = 2;
pub const MOVER_AVOID_WATER: u32 = 4;

#[inline]
pub fn elev(t: u16) -> u16 {
    t >> 8
}

pub struct Chunk {
    pub tiles: [u16; (CHUNK * CHUNK) as usize],
    pub made: f32,
}

pub struct Grid {
    pub chunks: HashMap<u64, Box<Chunk>>,
    pub version: f32,
    pub maxx: i32,
    pub maxy: i32,
    pub fills: u64,
    pub fill_us: u64,
    pub now: f32,
    pub ttl: f32,
    pub refresh_left: u32,
    pub fill_left: u32,
    pub fill_tick: f32,
    pub fill_per_tick: u32,
    pub guessed: bool,
}

fn chunk_key(z: i32, cx: i32, cy: i32) -> u64 {
    ((z as u64) << 40) | ((cx as u64 & 0xfffff) << 20) | (cy as u64 & 0xfffff)
}

impl Grid {
    pub fn new() -> Grid {
        Grid { chunks: HashMap::new(), version: f32::NAN, maxx: 0, maxy: 0, fills: 0, fill_us: 0, now: 0.0, ttl: 3000.0, refresh_left: 2, fill_left: 4, fill_tick: f32::NAN, fill_per_tick: 4, guessed: false }
    }

    pub fn clear(&mut self) {
        self.chunks.clear();
    }

    pub fn begin(&mut self, now: f32) {
        self.now = now;
        self.refresh_left = 2;
        self.guessed = false;
        if self.fill_tick != now {
            self.fill_tick = now;
            self.fill_left = self.fill_per_tick;
        }
    }

    pub fn unlimited(&mut self, now: f32) {
        self.now = now;
        self.refresh_left = 2;
        self.guessed = false;
        self.fill_left = u32::MAX;
        self.fill_tick = f32::NAN;
    }

    pub fn dirty(&mut self, z: i32, x1: i32, y1: i32, x2: i32, y2: i32) -> usize {
        let (ax, bx) = (x1.min(x2) - 1, x1.max(x2) - 1);
        let (ay, by) = (y1.min(y2) - 1, y1.max(y2) - 1);
        let mut n = 0;
        for cx in ax.div_euclid(CHUNK)..=bx.div_euclid(CHUNK) {
            for cy in ay.div_euclid(CHUNK)..=by.div_euclid(CHUNK) {
                if self.chunks.remove(&chunk_key(z, cx, cy)).is_some() {
                    n += 1;
                }
            }
        }
        n
    }

    pub fn tile<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(&mut self, x: i32, y: i32, z: i32, fill: &mut F) -> u16 {
        if x < 1 || y < 1 || (self.maxx > 0 && x > self.maxx) || (self.maxy > 0 && y > self.maxy) {
            return BLOCKED | HARD;
        }
        let cx = (x - 1).div_euclid(CHUNK);
        let cy = (y - 1).div_euclid(CHUNK);
        let k = chunk_key(z, cx, cy);
        let stale = match self.chunks.get(&k) {
            Some(c) => {
                let old = self.now - c.made > self.ttl || self.now < c.made;
                if old && self.refresh_left > 0 && self.fill_left > 0 {
                    self.refresh_left -= 1;
                    true
                } else {
                    false
                }
            }
            None => {
                if self.fill_left == 0 {
                    self.guessed = true;
                    return 0;
                }
                true
            }
        };
        if stale {
            self.fill_left = self.fill_left.saturating_sub(1);
            let t0 = std::time::Instant::now();
            let c = fill(z, cx, cy);
            self.fill_us += t0.elapsed().as_micros() as u64;
            self.fills += 1;
            match c {
                Some(mut c) => {
                    c.made = self.now;
                    self.chunks.insert(k, c);
                }
                None => return BLOCKED | HARD,
            }
        }
        let c = &self.chunks[&k];
        let lx = (x - 1) - cx * CHUNK;
        let ly = (y - 1) - cy * CHUNK;
        c.tiles[(ly * CHUNK + lx) as usize]
    }
}

#[inline]
pub fn can_enter(from: u16, to: u16, mover: u32) -> bool {
    if to & HARD != 0 {
        return false;
    }
    if mover & MOVER_DENSE != 0 && to & BLOCKED != 0 {
        return false;
    }
    if mover & MOVER_EXEMPT != 0 {
        return true;
    }
    let covered = to & COVERED != 0;
    if !covered && elev(from) == elev(to) {
        return true;
    }
    if to & STAIRS != 0 {
        return true;
    }
    if !covered && from & STAIRS != 0 {
        return true;
    }
    false
}
