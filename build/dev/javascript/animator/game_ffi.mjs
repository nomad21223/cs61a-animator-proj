// Flat 2D fight. W and S move up and down, A and D move left and right.
// Ladros chases and fires fast straight beams aimed at where Asta is standing,
// then plants and releases a burst of curving beams all at once.
// The loop draws straight to #game-canvas in the same 1000-unit world as the
// drawing canvas, with no perspective: both figures stay the same size.

let canvas = null;
let ctx = null;
let active = false;
let looping = false;
let lastTs = 0;
let listening = false;
let reportTo = null;
let lastReport = "";

const keys = new Set();

const X_MIN = -390;
const X_MAX = 390;
const Y_MIN = -300;
const Y_MAX = 330;
const ARENA_X = 470;
const ARENA_Y = 450;
const SCALE = 1.25;
const SPEED = 600;
const LADROS_SPEED = 510;
const BLADE = 72;
const SEPARATE = 46;
const SWING = 0.26;
const SWING_CD = 0.34;
const DIM = 0.4;
const IFRAMES = 0.62;
const HITS_TO_WIN = 5;
const HEARTS = 3;
const VOLLEY = 16;
const STRAIGHT_SPEED = 1260;
const CURVE_SPEED = 260;
// Same reach as the slower burst, so the flight and the plant both end sooner.
const CURVE_LIFE = 3.0;
const BARRAGE_TIME = 3.5;
const CURVE_CUT = 22;
const BEAM_TAIL = 120;
// Straight bolt() edge is width 8 plus 5. Curved drawCurve() edge is width 7 plus 8.
const STRAIGHT_BEAM_HALF = (8 + 5) / 2;
const CURVE_BEAM_HALF = (7 + 8) / 2;
// Asta's visible ink in local space, before SCALE and facing. The sword stroke
// (hilt to tip, and the swing flash) is left out so a beam on the blade alone misses.
const BODY_INK = [
  [-8, -78, 10, -78, 3],
  [10, -78, 8, -54, 3],
  [8, -54, -10, -56, 3],
  [-10, -56, -8, -78, 3],
  [8, -72, 28, -108, 3.5],
  [2, -66, 12, -66, 2.4, true],
  [0, -52, 0, 8, 5],
  [0, 8, -12, 36, 3.5],
  [-12, 36, -16, 72, 3.5],
  [0, 8, 12, 40, 3.5],
  [12, 40, 16, 74, 3.5],
  [-6, -10, -58, -62, 3],
  [-58, -62, -70, -8, 2.5],
  [-70, -8, -8, 8, 2.5],
];

let asta;
let ladros;
let hearts;
let hits;
let status;
let swingT;
let swingCd;
let swingLanded;
let attackCd;
let pattern;
let patternT;
let strafe;
let volleyLeft;
let volleyCd;
let shots;
let sparks;
let time;

function boot() {
  asta = { x: -170, y: 30, vx: 0, vy: 0, iframes: 0 };
  ladros = { x: 170, y: -20, vx: 0, vy: 0, dim: 0 };
  hearts = HEARTS;
  hits = 0;
  status = "play";
  swingT = 0;
  swingCd = 0;
  swingLanded = false;
  attackCd = 0.85;
  pattern = "hunt";
  patternT = 2.5;
  strafe = 1;
  volleyLeft = 0;
  volleyCd = 0;
  shots = [];
  sparks = [];
  time = 0;
  keys.clear();
  lastReport = "";
  emit();
}

export function start(onReport) {
  reportTo = onReport;
  boot();
  active = true;
  listen();
  if (!looping) {
    looping = true;
    lastTs = performance.now();
    requestAnimationFrame(frame);
  }
}

export function stop() {
  active = false;
  unlisten();
}

export function reset() {
  boot();
}

function listen() {
  if (listening || typeof window === "undefined") return;
  window.addEventListener("keydown", onKey);
  window.addEventListener("keyup", onKey);
  listening = true;
}

function unlisten() {
  if (!listening || typeof window === "undefined") return;
  window.removeEventListener("keydown", onKey);
  window.removeEventListener("keyup", onKey);
  listening = false;
  keys.clear();
}

function controlName(key) {
  switch (key) {
    case "w":
    case "W":
    case "ArrowUp":
      return "w";
    case "s":
    case "S":
    case "ArrowDown":
      return "s";
    case "a":
    case "A":
    case "ArrowLeft":
      return "a";
    case "d":
    case "D":
    case "ArrowRight":
      return "d";
    case " ":
      return "space";
    default:
      return "";
  }
}

function onKey(e) {
  if (!active) return;
  const name = controlName(e.key);
  if (!name) return;
  const tag = e.target && e.target.tagName;
  if (tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT") return;
  if (e.target && e.target.isContentEditable) return;
  e.preventDefault();
  if (e.type === "keydown") {
    keys.add(name);
    if (name === "space" && !e.repeat) startSwing();
  } else {
    keys.delete(name);
  }
}

function startSwing() {
  if (status !== "play" || swingCd > 0 || swingT > 0) return;
  swingT = SWING;
  swingCd = SWING_CD;
  swingLanded = false;
}

function emit() {
  const key = status + ":" + hearts + ":" + hits;
  if (key === lastReport) return;
  lastReport = key;
  if (reportTo) reportTo(status, hearts, hits);
}

function damp(v, target, dt, k) {
  return v + (target - v) * (1 - Math.exp(-k * dt));
}

function clamp(v, lo, hi) {
  return v < lo ? lo : v > hi ? hi : v;
}

function beginBarrage() {
  pattern = "barrage";
  patternT = BARRAGE_TIME;
  volleyLeft = VOLLEY;
  volleyCd = 0;
  strafe = Math.random() < 0.5 ? -1 : 1;
}

function beginHunt() {
  pattern = "hunt";
  patternT = 3.2 + Math.random() * 0.8;
  volleyLeft = 0;
  attackCd = 0.35;
  strafe = Math.random() < 0.5 ? -1 : 1;
}

function hurtAsta() {
  if (asta.iframes > 0 || status !== "play") return;
  hearts -= 1;
  asta.iframes = IFRAMES;
  const dx = asta.x - ladros.x;
  const dy = asta.y - ladros.y;
  const d = Math.hypot(dx, dy) || 1;
  asta.vx += (dx / d) * 140;
  asta.vy += (dy / d) * 140;
  if (hearts <= 0) status = "lost";
  emit();
}

function hurtLadros() {
  if (ladros.dim > 0 || status !== "play") return;
  hits += 1;
  ladros.dim = DIM;
  const dx = ladros.x - asta.x;
  const dy = ladros.y - asta.y;
  const d = Math.hypot(dx, dy) || 1;
  ladros.vx = (dx / d) * 320;
  ladros.vy = (dy / d) * 320;
  sparks.push({ x: ladros.x, y: ladros.y, life: 0.18, kind: "hit" });
  if (hits >= HITS_TO_WIN) status = "won";
  emit();
}

function fireStraight() {
  const dx = asta.x - ladros.x;
  const dy = asta.y - ladros.y;
  shots.push({
    x: ladros.x,
    y: ladros.y,
    ang: Math.atan2(dy, dx),
    speed: STRAIGHT_SPEED,
    phase: "fly",
    t: 0,
    kind: "straight",
    life: 1.4,
  });
  attackCd = 0.72 + Math.random() * 0.28;
}

function fireCurveBurst() {
  const n = volleyLeft;
  const base = Math.atan2(asta.y - ladros.y, asta.x - ladros.x);
  const spread = Math.PI;
  for (let i = 0; i < n; i++) {
    const t = n === 1 ? 0.5 : i / (n - 1);
    const ang = base + (t - 0.5) * spread;
    const x = ladros.x;
    const y = ladros.y;
    shots.push({
      x,
      y,
      ang,
      speed: CURVE_SPEED,
      phase: "fly",
      t: 0,
      kind: "homing",
      life: CURVE_LIFE,
      path: [{ x, y }],
    });
  }
  volleyLeft = 0;
  volleyCd = 0;
}

function moveLadros(dt) {
  if (pattern === "barrage") {
    ladros.vx = damp(ladros.vx, 0, dt, 4);
    ladros.vy = damp(ladros.vy, 0, dt, 4);
    if (ladros.dim <= 0 && volleyLeft > 0) fireCurveBurst();
  } else {
    const face = Math.atan2(asta.y - ladros.y, asta.x - ladros.x);
    const dist = Math.hypot(asta.x - ladros.x, asta.y - ladros.y);
    const radius = 168;
    const tx = asta.x - Math.cos(face) * radius + Math.cos(face + Math.PI / 2) * strafe * 120;
    const ty = asta.y - Math.sin(face) * radius + Math.sin(face + Math.PI / 2) * strafe * 120;
    const dx = tx - ladros.x;
    const dy = ty - ladros.y;
    const d = Math.hypot(dx, dy) || 1;
    ladros.vx = damp(ladros.vx, (dx / d) * LADROS_SPEED, dt, 4.6);
    ladros.vy = damp(ladros.vy, (dy / d) * LADROS_SPEED, dt, 4.6);
    if (ladros.dim <= 0 && attackCd <= 0 && dist > 120 && dist < 460) fireStraight();
  }
  ladros.x = clamp(ladros.x + ladros.vx * dt, X_MIN, X_MAX);
  ladros.y = clamp(ladros.y + ladros.vy * dt, Y_MIN, Y_MAX);
}

function updateShots(dt) {
  const keep = [];
  for (const s of shots) {
    s.t += dt;
    s.life -= dt;
    if (s.life <= 0) continue;
    if (s.phase === "tele") {
      if (swingT > 0 && aimHitsPlayer(s)) {
        sparks.push({ x: asta.x, y: asta.y, life: 0.16, kind: "block" });
        continue;
      }
      if (s.t > 0.22) {
        s.phase = "fly";
        s.speed = STRAIGHT_SPEED;
      }
      keep.push(s);
      continue;
    }
    if (s.kind === "homing") {
      const want = Math.atan2(asta.y - s.y, asta.x - s.x);
      let diff = want - s.ang;
      while (diff > Math.PI) diff -= Math.PI * 2;
      while (diff < -Math.PI) diff += Math.PI * 2;
      const maxTurn = 1.7 * dt;
      s.ang += clamp(diff, -maxTurn, maxTurn);
    }
    s.x += Math.cos(s.ang) * s.speed * dt;
    s.y += Math.sin(s.ang) * s.speed * dt;
    if (s.path) {
      const last = s.path[s.path.length - 1];
      if (Math.hypot(s.x - last.x, s.y - last.y) > 4) s.path.push({ x: s.x, y: s.y });
    }
    if (beamHitsBody(s)) {
      hurtAsta();
      continue;
    }
    if (s.x < -480 || s.x > 480 || s.y < -480 || s.y > 480) continue;
    if (s.kind === "homing") {
      const cut = swordCutsCurve(s);
      if (cut) {
        sparks.push({ x: cut.x, y: cut.y, life: 0.16, kind: "block" });
        continue;
      }
    }
    const near = Math.hypot(s.x - asta.x, s.y - asta.y);
    if (swingT > 0 && near < 40) {
      sparks.push({ x: s.x, y: s.y, life: 0.14, kind: "block" });
      continue;
    }
    keep.push(s);
  }
  shots = keep;
}

function aimHitsPlayer(s) {
  const x2 = s.x + Math.cos(s.ang) * 220;
  const y2 = s.y + Math.sin(s.ang) * 220;
  const dx = x2 - s.x;
  const dy = y2 - s.y;
  const len2 = dx * dx + dy * dy || 1;
  const t = clamp(((asta.x - s.x) * dx + (asta.y - s.y) * dy) / len2, 0, 1);
  const px = s.x + dx * t;
  const py = s.y + dy * t;
  return Math.hypot(asta.x - px, asta.y - py) < 22;
}

function update(dt) {
  if (status !== "play") return;
  time += dt;
  swingCd = Math.max(0, swingCd - dt);
  if (swingT > 0) swingT = Math.max(0, swingT - dt);
  asta.iframes = Math.max(0, asta.iframes - dt);
  ladros.dim = Math.max(0, ladros.dim - dt);
  attackCd = Math.max(0, attackCd - dt);
  patternT -= dt;
  if (patternT <= 0) {
    if (pattern === "hunt") beginBarrage();
    else beginHunt();
  }

  let ix = (keys.has("d") ? 1 : 0) - (keys.has("a") ? 1 : 0);
  let iy = (keys.has("s") ? 1 : 0) - (keys.has("w") ? 1 : 0);
  const mag = Math.hypot(ix, iy) || 1;
  asta.vx = damp(asta.vx, (ix / mag) * SPEED, dt, 14);
  asta.vy = damp(asta.vy, (iy / mag) * SPEED, dt, 14);
  asta.x = clamp(asta.x + asta.vx * dt, X_MIN, X_MAX);
  asta.y = clamp(asta.y + asta.vy * dt, Y_MIN, Y_MAX);

  moveLadros(dt);

  const gapX = asta.x - ladros.x;
  const gapY = asta.y - ladros.y;
  const gap = Math.hypot(gapX, gapY);
  if (gap < SEPARATE && gap > 0.001) {
    asta.x = clamp(ladros.x + (gapX / gap) * SEPARATE, X_MIN, X_MAX);
    asta.y = clamp(ladros.y + (gapY / gap) * SEPARATE, Y_MIN, Y_MAX);
  }

  if (swingT > 0 && !swingLanded && ladros.dim <= 0) {
    const blade = swordEnds();
    if (distToSegment(ladros.x, ladros.y, blade.x1, blade.y1, blade.x2, blade.y2) < BLADE) {
      swingLanded = true;
      hurtLadros();
    }
  }

  updateShots(dt);

  sparks = sparks.filter((s) => {
    s.life -= dt;
    return s.life > 0;
  });
}

function frame(ts) {
  if (!active) {
    looping = false;
    return;
  }
  const dt = Math.min(0.05, (ts - lastTs) / 1000);
  lastTs = ts;
  update(dt);
  draw();
  requestAnimationFrame(frame);
}

function findCanvas() {
  if (typeof document === "undefined") return false;
  const el = document.getElementById("game-canvas");
  if (!el) return false;
  if (el !== canvas) {
    canvas = el;
    ctx = canvas.getContext("2d");
  }
  return true;
}

function ensureSize() {
  const dpr = window.devicePixelRatio || 1;
  const w = Math.round(canvas.clientWidth * dpr);
  const h = Math.round(canvas.clientHeight * dpr);
  if (w > 0 && h > 0 && (canvas.width !== w || canvas.height !== h)) {
    canvas.width = w;
    canvas.height = h;
  }
}

function stroke(x, y, dir, x1, y1, x2, y2, color, width) {
  ctx.beginPath();
  ctx.moveTo(x + dir * x1 * SCALE, y + y1 * SCALE);
  ctx.lineTo(x + dir * x2 * SCALE, y + y2 * SCALE);
  ctx.strokeStyle = color;
  ctx.lineWidth = width * 2.15;
  ctx.stroke();
}

function ink(x, y, dir, x1, y1, x2, y2, edge, fill, width) {
  stroke(x, y, dir, x1, y1, x2, y2, edge, width + 2.4);
  stroke(x, y, dir, x1, y1, x2, y2, fill, width);
}

function drawCurve(points, hx, hy, edge, fill, width) {
  ctx.beginPath();
  ctx.moveTo(points[0].x, points[0].y);
  for (let i = 1; i < points.length; i++) ctx.lineTo(points[i].x, points[i].y);
  ctx.lineTo(hx, hy);
  ctx.strokeStyle = edge;
  ctx.lineWidth = width + 8;
  ctx.stroke();
  ctx.strokeStyle = fill;
  ctx.lineWidth = width;
  ctx.stroke();
}

function bolt(x0, y0, x1, y1, edge, fill, width) {
  ctx.beginPath();
  ctx.moveTo(x0, y0);
  ctx.lineTo(x1, y1);
  ctx.strokeStyle = edge;
  ctx.lineWidth = width + 5;
  ctx.stroke();
  ctx.strokeStyle = fill;
  ctx.lineWidth = width;
  ctx.stroke();
}

function swordEnds() {
  const dir = ladros.x >= asta.x ? 1 : -1;
  const u = swingT > 0 ? 1 - swingT / SWING : 0;
  const ang = swingT > 0 ? -1.15 + u * 2.7 : -0.25;
  const len = swingT > 0 ? 108 : 72;
  const sx = 12 + Math.cos(ang) * len;
  const sy = -8 + Math.sin(ang) * len * 0.62;
  return {
    dir,
    sx,
    sy,
    x1: asta.x + dir * 4 * SCALE,
    y1: asta.y - 18 * SCALE,
    x2: asta.x + dir * sx * SCALE,
    y2: asta.y + sy * SCALE,
  };
}

function distToSegment(px, py, x1, y1, x2, y2) {
  const dx = x2 - x1;
  const dy = y2 - y1;
  const len2 = dx * dx + dy * dy || 1;
  const t = clamp(((px - x1) * dx + (py - y1) * dy) / len2, 0, 1);
  return Math.hypot(px - (x1 + dx * t), py - (y1 + dy * t));
}

function segmentHit(ax, ay, bx, by, cx, cy, dx, dy, reach) {
  const d1x = bx - ax;
  const d1y = by - ay;
  const d2x = dx - cx;
  const d2y = dy - cy;
  const rx = ax - cx;
  const ry = ay - cy;
  const a = d1x * d1x + d1y * d1y;
  const e = d2x * d2x + d2y * d2y;
  const f = d2x * rx + d2y * ry;
  let s = 0;
  let t = 0;
  if (a <= 1e-8 && e <= 1e-8) {
    s = 0;
    t = 0;
  } else if (a <= 1e-8) {
    s = 0;
    t = clamp(f / e, 0, 1);
  } else {
    const c = d1x * rx + d1y * ry;
    if (e <= 1e-8) {
      t = 0;
      s = clamp(-c / a, 0, 1);
    } else {
      const b = d1x * d2x + d1y * d2y;
      const denom = a * e - b * b;
      s = denom > 1e-8 ? clamp((b * f - c * e) / denom, 0, 1) : 0;
      t = (b * s + f) / e;
      if (t < 0) {
        t = 0;
        s = clamp(-c / a, 0, 1);
      } else if (t > 1) {
        t = 1;
        s = clamp((b - c) / a, 0, 1);
      }
    }
  }
  const px = cx + d2x * t;
  const py = cy + d2y * t;
  const qx = ax + d1x * s;
  const qy = ay + d1y * s;
  if (Math.hypot(px - qx, py - qy) > reach) return null;
  return { x: px, y: py };
}

function inkHalf(width, raw) {
  const line = raw ? width * 2.15 : (width + 2.4) * 2.15;
  return line / 2;
}

function beamHalf(kind) {
  return kind === "homing" ? CURVE_BEAM_HALF : STRAIGHT_BEAM_HALF;
}

function bodyWorld() {
  const dir = swordEnds().dir;
  const x = asta.x;
  const y = asta.y;
  return BODY_INK.map((part) => {
    const [x1, y1, x2, y2, w, raw] = part;
    return {
      x1: x + dir * x1 * SCALE,
      y1: y + y1 * SCALE,
      x2: x + dir * x2 * SCALE,
      y2: y + y2 * SCALE,
      half: inkHalf(w, raw),
    };
  });
}

function beamPieces(s) {
  if (s.kind === "homing" && s.path && s.path.length) {
    const pts = s.path.slice();
    const last = pts[pts.length - 1];
    if (last.x !== s.x || last.y !== s.y) pts.push({ x: s.x, y: s.y });
    if (pts.length === 1) return [[pts[0].x, pts[0].y, pts[0].x, pts[0].y]];
    const pieces = [];
    for (let i = 1; i < pts.length; i++) {
      pieces.push([pts[i - 1].x, pts[i - 1].y, pts[i].x, pts[i].y]);
    }
    return pieces;
  }
  const c = Math.cos(s.ang);
  const sn = Math.sin(s.ang);
  return [[s.x - c * BEAM_TAIL, s.y - sn * BEAM_TAIL, s.x, s.y]];
}

function beamHitsBody(s) {
  const reachExtra = beamHalf(s.kind);
  const body = bodyWorld();
  for (const piece of beamPieces(s)) {
    for (const part of body) {
      const hit = segmentHit(
        piece[0],
        piece[1],
        piece[2],
        piece[3],
        part.x1,
        part.y1,
        part.x2,
        part.y2,
        part.half + reachExtra,
      );
      if (hit) return true;
    }
  }
  return false;
}

function swordCutsCurve(s) {
  if (swingT <= 0 || s.kind !== "homing") return null;
  const blade = swordEnds();
  const pts = (s.path && s.path.length ? s.path : []).concat([{ x: s.x, y: s.y }]);
  if (pts.length < 2) {
    const only = pts[0];
    return distToSegment(only.x, only.y, blade.x1, blade.y1, blade.x2, blade.y2) <= CURVE_CUT ? only : null;
  }
  for (let i = 1; i < pts.length; i++) {
    const hit = segmentHit(
      blade.x1,
      blade.y1,
      blade.x2,
      blade.y2,
      pts[i - 1].x,
      pts[i - 1].y,
      pts[i].x,
      pts[i].y,
      CURVE_CUT,
    );
    if (hit) return hit;
  }
  return null;
}

function drawAsta() {
  const edge = asta.iframes > 0 && Math.sin(time * 40) > 0 ? "#fff1c4" : "#ff2d2d";
  const fill = "#12080c";
  const blade = swordEnds();
  const dir = blade.dir;
  const sx = blade.sx;
  const sy = blade.sy;
  const x = asta.x;
  const y = asta.y;
  ink(x, y, dir, -8, -78, 10, -78, edge, fill, 3);
  ink(x, y, dir, 10, -78, 8, -54, edge, fill, 3);
  ink(x, y, dir, 8, -54, -10, -56, edge, fill, 3);
  ink(x, y, dir, -10, -56, -8, -78, edge, fill, 3);
  ink(x, y, dir, 8, -72, 28, -108, edge, fill, 3.5);
  ink(x, y, dir, 0, -52, 0, 8, edge, fill, 5);
  ink(x, y, dir, 0, 8, -12, 36, edge, fill, 3.5);
  ink(x, y, dir, -12, 36, -16, 72, edge, fill, 3.5);
  ink(x, y, dir, 0, 8, 12, 40, edge, fill, 3.5);
  ink(x, y, dir, 12, 40, 16, 74, edge, fill, 3.5);
  ink(x, y, dir, -6, -10, -58, -62, edge, fill, 3);
  ink(x, y, dir, -58, -62, -70, -8, edge, fill, 2.5);
  ink(x, y, dir, -70, -8, -8, 8, edge, fill, 2.5);
  ink(x, y, dir, 4, -18, sx, sy, edge, fill, swingT > 0 ? 6 : 4);
  if (swingT > 0) stroke(x, y, dir, 16, -20, sx, sy, "#fff1c4", 2.2);
  stroke(x, y, dir, 2, -66, 12, -66, edge, 2.4);
}

function drawLadros() {
  const dim = ladros.dim > 0;
  const edge = dim ? "#3a3228" : "#c46a10";
  const fill = dim ? "#16120e" : "#ffe6b0";
  const dir = asta.x >= ladros.x ? 1 : -1;
  const x = ladros.x;
  const y = ladros.y;
  ink(x, y, 1, -36, -48, 36, -48, edge, fill, 6);
  ink(x, y, 1, -36, -48, -28, 18, edge, fill, 6);
  ink(x, y, 1, 36, -48, 28, 18, edge, fill, 6);
  ink(x, y, 1, -28, 18, 28, 18, edge, fill, 6);
  ink(x, y, 1, -12, -86, 12, -86, edge, fill, 3.5);
  ink(x, y, 1, 12, -86, 10, -52, edge, fill, 3.5);
  ink(x, y, 1, 10, -52, -12, -54, edge, fill, 3.5);
  ink(x, y, 1, -12, -54, -12, -86, edge, fill, 3.5);
  ink(x, y, 1, 0, -52, 0, -48, edge, fill, 3);
  ink(x, y, dir, 16, -20, 48, -36, edge, fill, 4);
  ink(x, y, dir, -14, -16, -46, 6, edge, fill, 4);
  ink(x, y, 1, -16, 18, -22, 70, edge, fill, 5);
  ink(x, y, 1, 14, 18, 20, 72, edge, fill, 5);
  if (pattern === "barrage" && status === "play") {
    const pulse = 0.35 + 0.65 * Math.abs(Math.sin(time * 10));
    ctx.beginPath();
    ctx.arc(x, y, 78, 0, Math.PI * 2);
    ctx.strokeStyle = "rgba(255,120,40," + pulse + ")";
    ctx.lineWidth = 3;
    ctx.stroke();
  }
}

function drawShots() {
  for (const s of shots) {
    if (s.phase === "tele") {
      const pulse = 0.4 + 0.6 * Math.abs(Math.sin(time * 22));
      const x2 = s.x + Math.cos(s.ang) * 200;
      const y2 = s.y + Math.sin(s.ang) * 200;
      bolt(s.x, s.y, x2, y2, "rgba(196,106,16," + pulse + ")", "rgba(255,210,122," + pulse * 0.65 + ")", 3);
      continue;
    }
    if (s.kind === "homing" && s.path && s.path.length) {
      drawCurve(s.path, s.x, s.y, "#ff4a1a", "#ffd0a0", 7);
    } else {
      bolt(
        s.x - Math.cos(s.ang) * BEAM_TAIL,
        s.y - Math.sin(s.ang) * BEAM_TAIL,
        s.x,
        s.y,
        "#c46a10",
        "#ffd27a",
        8,
      );
    }
  }
}

function drawSparks() {
  for (const s of sparks) {
    const edge = s.kind === "block" ? "#ff1a1a" : "#fff1c4";
    const fill = s.kind === "block" ? "#14080c" : "#ffd27a";
    bolt(s.x - 18, s.y - 10, s.x + 16, s.y + 8, edge, fill, 4);
    bolt(s.x, s.y - 22, s.x + 6, s.y + 16, edge, fill, 3);
  }
}

function drawArena() {
  const x0 = -ARENA_X;
  const x1 = ARENA_X;
  const y0 = -ARENA_Y;
  const y1 = ARENA_Y;
  bolt(x0, y0, x1, y0, "#3a2a1c", "#6b4a2e", 2);
  bolt(x0, y1, x1, y1, "#3a2a1c", "#6b4a2e", 2);
  bolt(x0, y0, x0, y1, "#3a2a1c", "#6b4a2e", 2);
  bolt(x1, y0, x1, y1, "#3a2a1c", "#6b4a2e", 2);
  const yA = y0 + (y1 - y0) / 3;
  const yB = y0 + (2 * (y1 - y0)) / 3;
  bolt(x0, yA, x1, yA, "#2a2018", "#4a3524", 1.4);
  bolt(x0, yB, x1, yB, "#2a2018", "#4a3524", 1.4);
}

function draw() {
  if (!findCanvas()) return;
  ensureSize();
  const w = canvas.width;
  const h = canvas.height;
  if (w < 2 || h < 2) return;
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.clearRect(0, 0, w, h);
  ctx.setTransform(w / 1000, 0, 0, h / 1000, w / 2, h / 2);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  drawArena();
  if (ladros.y < asta.y) {
    drawLadros();
    drawAsta();
  } else {
    drawAsta();
    drawLadros();
  }
  drawShots();
  drawSparks();
}

export function bootForTest() {
  reportTo = null;
  boot();
  active = true;
}

export function tickForTest(dt, opts = {}) {
  if (opts.keys) {
    keys.clear();
    for (const k of opts.keys) keys.add(k);
  }
  if (opts.ax != null) {
    asta.x = opts.ax;
    asta.y = opts.ay;
    ladros.x = opts.lx;
    ladros.y = opts.ly;
    asta.vx = 0;
    asta.vy = 0;
    ladros.vx = 0;
    ladros.vy = 0;
  }
  if (opts.pattern) {
    pattern = opts.pattern;
    patternT = opts.pattern === "barrage" ? 3 : 4;
    volleyLeft = opts.pattern === "barrage" ? VOLLEY : 0;
    volleyCd = 0;
    attackCd = 0;
  }
  if (opts.clearDim) ladros.dim = 0;
  if (opts.clearIframes) asta.iframes = 0;
  if (opts.swing) startSwing();
  if (opts.shot) {
    shots.push({
      x: asta.x - 16,
      y: asta.y,
      ang: 0,
      speed: 480,
      phase: "fly",
      t: 0,
      kind: "straight",
      life: 2,
    });
  }
  update(dt);
  return {
    hearts,
    hits,
    status,
    dim: ladros.dim,
    ax: asta.x,
    ay: asta.y,
    lx: ladros.x,
    ly: ladros.y,
    lvx: ladros.vx,
    lvy: ladros.vy,
    swing: swingT,
    pattern,
    shots: shots.length,
    homing: shots.filter((s) => s.kind === "homing").length,
    straight: shots.filter((s) => s.kind === "straight").length,
    curve: shots.reduce((n, s) => {
      if (!s.path || !s.path.length) return n;
      return Math.max(n, Math.hypot(s.x - s.path[0].x, s.y - s.path[0].y));
    }, 0),
  };
}
