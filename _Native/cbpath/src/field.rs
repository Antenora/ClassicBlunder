use crate::astar::DIRS;
use crate::grid::{Chunk, Grid, MOVER_AVOID_WATER, WATER, can_enter};
use std::cmp::Reverse;
use std::collections::BinaryHeap;

const UNKNOWN: u16 = 0xffff;
const FAR: u32 = u32::MAX;
const SLACK: u32 = 60;

pub struct Field {
    pub z: i32,
    pub anchor: (i32, i32),
    pub mover: u32,
    pub made: f32,
    pub expanded: usize,
    pub complete: bool,
    pub provisional: bool,
    x0: i32,
    y0: i32,
    w: i32,
    h: i32,
    dist: Vec<u32>,
    tile: Vec<u16>,
}

#[inline]
fn step_cost(k: usize, to: u16, mover: u32) -> u32 {
    let base = if k < 4 { 10 } else { 14 };
    if mover & MOVER_AVOID_WATER != 0 && to & WATER != 0 { base * 3 } else { base }
}

#[inline]
fn octile(dx: i32, dy: i32) -> u32 {
    let (a, b) = (dx.unsigned_abs(), dy.unsigned_abs());
    let (lo, hi) = if a < b { (a, b) } else { (b, a) };
    14 * lo + 10 * (hi - lo)
}

impl Field {
    fn inside(&self, x: i32, y: i32) -> bool {
        x >= self.x0 && y >= self.y0 && x < self.x0 + self.w && y < self.y0 + self.h
    }

    fn at(&self, x: i32, y: i32) -> usize {
        ((y - self.y0) * self.w + (x - self.x0)) as usize
    }

    fn tile_of<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(&mut self, grid: &mut Grid, x: i32, y: i32, fill: &mut F) -> u16 {
        let i = self.at(x, y);
        if self.tile[i] == UNKNOWN {
            self.tile[i] = grid.tile(x, y, self.z, fill);
        }
        self.tile[i]
    }

    fn passable<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(&mut self, grid: &mut Grid, fx: i32, fy: i32, k: usize, fill: &mut F) -> bool {
        let (dx, dy, _) = DIRS[k];
        let (tx, ty) = (fx + dx, fy + dy);
        if !self.inside(tx, ty) || !self.inside(fx, fy) {
            return false;
        }
        let from = self.tile_of(grid, fx, fy, fill);
        if k >= 4 {
            for (ox, oy) in [(fx + dx, fy), (fx, fy + dy)] {
                if !self.inside(ox, oy) {
                    return false;
                }
                let o = self.tile_of(grid, ox, oy, fill);
                if !can_enter(from, o, self.mover) {
                    return false;
                }
            }
        }
        if (tx, ty) == self.anchor {
            return true;
        }
        let to = self.tile_of(grid, tx, ty, fill);
        can_enter(from, to, self.mover)
    }

    pub fn build<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(grid: &mut Grid, z: i32, anchor: (i32, i32), mover: u32, radius: i32, targets: &[(i32, i32)], now: f32, fill: &mut F) -> Field {
        let maxx = if grid.maxx > 0 { grid.maxx } else { anchor.0 + radius };
        let maxy = if grid.maxy > 0 { grid.maxy } else { anchor.1 + radius };
        let x0 = (anchor.0 - radius).max(1);
        let y0 = (anchor.1 - radius).max(1);
        let x1 = (anchor.0 + radius).min(maxx);
        let y1 = (anchor.1 + radius).min(maxy);
        let w = (x1 - x0 + 1).max(1);
        let h = (y1 - y0 + 1).max(1);
        let n = (w * h) as usize;
        let mut f = Field { z, anchor, mover, made: now, expanded: 0, complete: false, provisional: false, x0, y0, w, h, dist: vec![FAR; n], tile: vec![UNKNOWN; n] };
        if !f.inside(anchor.0, anchor.1) {
            return f;
        }
        let mut heap: BinaryHeap<Reverse<(u32, u32)>> = BinaryHeap::new();
        let a = f.at(anchor.0, anchor.1);
        f.dist[a] = 0;
        heap.push(Reverse((0, a as u32)));
        let mut wanted: Vec<usize> = targets.iter().filter(|t| f.inside(t.0, t.1)).map(|t| f.at(t.0, t.1)).collect();
        let mut limit = u32::MAX;
        while let Some(Reverse((d, i))) = heap.pop() {
            let i = i as usize;
            if d > f.dist[i] {
                continue;
            }
            if d > limit {
                return f;
            }
            if !wanted.is_empty() {
                wanted.retain(|&w| w != i);
                if wanted.is_empty() && !targets.is_empty() {
                    limit = d + SLACK;
                }
            }
            f.expanded += 1;
            let cx = f.x0 + (i as i32 % f.w);
            let cy = f.y0 + (i as i32 / f.w);
            let here = f.tile_of(grid, cx, cy, fill);
            for k in 0..8 {
                let (dx, dy, _) = DIRS[k];
                let (nx, ny) = (cx - dx, cy - dy);
                if !f.inside(nx, ny) {
                    continue;
                }
                if !f.passable(grid, nx, ny, k, fill) {
                    continue;
                }
                let j = f.at(nx, ny);
                let nd = d + step_cost(k, here, mover);
                if nd < f.dist[j] {
                    f.dist[j] = nd;
                    heap.push(Reverse((nd, j as u32)));
                }
            }
        }
        f.complete = true;
        f
    }

    pub fn covers(&self, x: i32, y: i32) -> bool {
        self.inside(x, y)
    }

    pub fn reaches(&self, x: i32, y: i32) -> bool {
        self.inside(x, y) && self.dist[self.at(x, y)] != FAR
    }

    pub fn next<F: FnMut(i32, i32, i32) -> Option<Box<Chunk>>>(&mut self, grid: &mut Grid, x: i32, y: i32, fill: &mut F) -> Option<(u8, bool)> {
        if !self.reaches(x, y) {
            return None;
        }
        let here = self.dist[self.at(x, y)];
        let mut best: Option<(u32, usize)> = None;
        for k in 0..8 {
            let (dx, dy, _) = DIRS[k];
            let (nx, ny) = (x + dx, y + dy);
            if !self.inside(nx, ny) {
                continue;
            }
            let dn = self.dist[self.at(nx, ny)];
            if dn == FAR || dn >= here {
                continue;
            }
            if !self.passable(grid, x, y, k, fill) {
                continue;
            }
            let to = self.tile_of(grid, nx, ny, fill);
            let v = dn + step_cost(k, to, self.mover);
            if best.is_none_or(|(b, _)| v < b) {
                best = Some((v, k));
            }
        }
        let (_, k) = best?;
        let direct = here <= octile(x - self.anchor.0, y - self.anchor.1) + 10;
        Some((DIRS[k].2, direct))
    }
}
