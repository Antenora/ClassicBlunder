use crate::grid::{Chunk, Grid, MOVER_AVOID_WATER, WATER, can_enter};
use std::cmp::Reverse;
use std::collections::BinaryHeap;

pub const DIRS: [(i32, i32, u8); 8] = [
    (0, 1, 1),
    (0, -1, 2),
    (1, 0, 4),
    (-1, 0, 8),
    (1, 1, 5),
    (-1, 1, 9),
    (1, -1, 6),
    (-1, -1, 10),
];

pub struct Query {
    pub sx: i32,
    pub sy: i32,
    pub gx: i32,
    pub gy: i32,
    pub z: i32,
    pub stop: i32,
    pub mover: u32,
    pub max_nodes: usize,
    pub margin: i32,
    pub max_side: i32,
}

pub struct Found {
    pub steps: Vec<(i32, i32)>,
    pub expanded: usize,
}

pub struct Scratch {
    g: Vec<u32>,
    from: Vec<u8>,
    tile: Vec<u16>,
    heap: BinaryHeap<Reverse<(u32, u32, u32)>>,
}

impl Scratch {
    pub fn new() -> Scratch {
        Scratch { g: Vec::new(), from: Vec::new(), tile: Vec::new(), heap: BinaryHeap::new() }
    }
}

const UNKNOWN: u16 = 0xffff;

#[inline]
fn octile(dx: i32, dy: i32) -> u32 {
    let (a, b) = (dx.unsigned_abs(), dy.unsigned_abs());
    let (lo, hi) = if a < b { (a, b) } else { (b, a) };
    14 * lo + 10 * (hi - lo)
}

#[inline]
pub fn cheb(ax: i32, ay: i32, bx: i32, by: i32) -> i32 {
    (ax - bx).abs().max((ay - by).abs())
}

pub fn search<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(grid: &mut Grid, s: &mut Scratch, q: &Query, fill: &mut F) -> Option<Found> {
    if cheb(q.sx, q.sy, q.gx, q.gy) <= q.stop {
        return Some(Found { steps: Vec::new(), expanded: 0 });
    }
    let maxx = if grid.maxx > 0 { grid.maxx } else { i32::MAX / 4 };
    let maxy = if grid.maxy > 0 { grid.maxy } else { i32::MAX / 4 };
    let mut x0 = q.sx.min(q.gx) - q.margin;
    let mut x1 = q.sx.max(q.gx) + q.margin;
    let mut y0 = q.sy.min(q.gy) - q.margin;
    let mut y1 = q.sy.max(q.gy) + q.margin;
    let half = q.max_side / 2;
    if x1 - x0 + 1 > q.max_side {
        let c = (q.sx + q.gx) / 2;
        x0 = x0.max(c - half);
        x1 = x1.min(c + half);
    }
    if y1 - y0 + 1 > q.max_side {
        let c = (q.sy + q.gy) / 2;
        y0 = y0.max(c - half);
        y1 = y1.min(c + half);
    }
    x0 = x0.max(1);
    y0 = y0.max(1);
    x1 = x1.min(maxx);
    y1 = y1.min(maxy);
    if q.sx < x0 || q.sx > x1 || q.sy < y0 || q.sy > y1 {
        return None;
    }
    let w = (x1 - x0 + 1) as usize;
    let h = (y1 - y0 + 1) as usize;
    let n = w * h;
    s.g.clear();
    s.g.resize(n, u32::MAX);
    s.from.clear();
    s.from.resize(n, 0xff);
    s.tile.clear();
    s.tile.resize(n, UNKNOWN);
    s.heap.clear();
    let idx = |x: i32, y: i32| ((y - y0) as usize) * w + (x - x0) as usize;
    let hx = |x: i32, y: i32| {
        let dx = ((x - q.gx).abs() - q.stop).max(0);
        let dy = ((y - q.gy).abs() - q.stop).max(0);
        octile(dx, dy)
    };
    let start = idx(q.sx, q.sy);
    s.g[start] = 0;
    s.heap.push(Reverse((hx(q.sx, q.sy), u32::MAX, start as u32)));
    let mut expanded = 0usize;
    let mut goal_at: Option<usize> = None;
    while let Some(Reverse((_, gneg, i))) = s.heap.pop() {
        let i = i as usize;
        let gi = u32::MAX - gneg;
        if gi > s.g[i] {
            continue;
        }
        let cx = x0 + (i % w) as i32;
        let cy = y0 + (i / w) as i32;
        if cheb(cx, cy, q.gx, q.gy) <= q.stop {
            goal_at = Some(i);
            break;
        }
        expanded += 1;
        if expanded > q.max_nodes {
            break;
        }
        if s.tile[i] == UNKNOWN {
            s.tile[i] = grid.tile(cx, cy, q.z, fill);
        }
        let here = s.tile[i];
        let mut open = [false; 4];
        for (k, &(dx, dy, _)) in DIRS.iter().enumerate() {
            let nx = cx + dx;
            let ny = cy + dy;
            if nx < x0 || nx > x1 || ny < y0 || ny > y1 {
                continue;
            }
            if k >= 4 {
                let (a, b) = match k {
                    4 => (0, 2),
                    5 => (0, 3),
                    6 => (1, 2),
                    _ => (1, 3),
                };
                if !open[a] || !open[b] {
                    continue;
                }
            }
            let j = idx(nx, ny);
            if s.tile[j] == UNKNOWN {
                s.tile[j] = grid.tile(nx, ny, q.z, fill);
            }
            let there = s.tile[j];
            let is_goal_tile = nx == q.gx && ny == q.gy;
            if !is_goal_tile && !can_enter(here, there, q.mover) {
                continue;
            }
            if k < 4 {
                open[k] = true;
            }
            let mut step = if k < 4 { 10 } else { 14 };
            if q.mover & MOVER_AVOID_WATER != 0 && there & WATER != 0 {
                step *= 3;
            }
            let ng = gi + step;
            if ng < s.g[j] {
                s.g[j] = ng;
                s.from[j] = k as u8;
                s.heap.push(Reverse((ng + hx(nx, ny), u32::MAX - ng, j as u32)));
            }
        }
    }
    let end = goal_at?;
    let mut steps = Vec::new();
    let mut c = end;
    while c != start {
        let x = x0 + (c % w) as i32;
        let y = y0 + (c / w) as i32;
        steps.push((x, y));
        let k = s.from[c] as usize;
        let (dx, dy, _) = DIRS[k];
        c = idx(x - dx, y - dy);
    }
    steps.reverse();
    Some(Found { steps, expanded })
}

pub fn dir_between(ax: i32, ay: i32, bx: i32, by: i32) -> u8 {
    let dx = (bx - ax).signum();
    let dy = (by - ay).signum();
    for &(x, y, d) in DIRS.iter() {
        if x == dx && y == dy {
            return d;
        }
    }
    0
}
