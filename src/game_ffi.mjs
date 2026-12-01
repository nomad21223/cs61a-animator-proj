// Playable Witch Forest fight. Asta is the player. Ladros hunts him and fires
// beams. The loop draws straight to #game-canvas, same 1000-unit world as the
// drawing canvas, so a frame is a handful of strokes.

let canvas = null;
let ctx = null;
let active = false;
let looping = false;
let lastTs = 0;
let listening = false;
let reportTo = null;
let lastReport = "";

const keys = new Set();

const X_MIN = -190;
const X_MAX = 190;
const Z_MIN = 16;
const Z_MAX = 92;
const MELEE = 54;
const SEPARATE = 32;
const SWING = 0.28;
const SWING_CD = 0.32;
const DIM = 0.55;
const IFRAMES = 1.05;
const HITS_TO_WIN = 5;
const HEARTS = 3;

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
let beam;
let sparks;
let time;

function boot() {
  asta = { x: -70, z: 42, vx: 0, vz: 0, iframes: 0 };
  ladros = { x: 130, z: 62, vx: 0, vz: 0, dim: 0 };
  hearts = HEARTS;
  hits = 0;
  status = "play";
  swingT = 0;
  swingCd = 0;
  swingLanded = false;
  attackCd = 1.6;
  pattern = "close";
  patternT = 1;
  strafe = 1;
  beam = null;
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

// Keep a close figure inside the canvas. A small z is large on screen, so the
// same world x would otherwise walk off the left or right edge.
function xLimit(z) {
  const depth = 62 + z;
  const room = (400 * depth) / 160 - 96;
  return clamp(room, 72, X_MAX);
}

function segDist(px, pz, x1, z1, x2, z2) {
  const dx = x2 - x1;
  const dz = z2 - z1;
  const len2 = dx * dx + dz * dz || 1;
  const t = clamp(((px - x1) * dx + (pz - z1) * dz) / len2, 0, 1);
  return Math.hypot(px - (x1 + dx * t), pz - (z1 + dz * t));
}

function beamCrossesPlayer() {
  if (!beam) return false;
  const end = beam.phase === "tele" ? beam.range : Math.max(beam.dist, 8);
  const x2 = beam.x + Math.cos(beam.ang) * end;
  const z2 = beam.z + Math.sin(beam.ang) * end;
  return segDist(asta.x, asta.z, beam.x, beam.z, x2, z2) < 24;
}

function blockBeam(x, z) {
  sparks.push({ x, z, life: 0.22, kind: "block" });
  beam = null;
}

function pickPattern() {
  const roll = Math.random();
  if (roll < 0.42) pattern = "close";
  else if (roll < 0.78) pattern = "strafe";
  else pattern = "kite";
  patternT = 0.75 + Math.random() * 1.15;
  strafe = Math.random() < 0.5 ? -1 : 1;
}

function hurtAsta() {
  if (asta.iframes > 0 || status !== "play") return;
  hearts -= 1;
  asta.iframes = IFRAMES;
  const dx = asta.x - ladros.x;
  const dz = asta.z - ladros.z;
  const d = Math.hypot(dx, dz) || 1;
  asta.vx += (dx / d) * 90;
  asta.vz += (dz / d) * 50;
  if (hearts <= 0) status = "lost";
  emit();
}

function hurtLadros() {
  if (ladros.dim > 0 || status !== "play") return;
  hits += 1;
  ladros.dim = DIM;
  beam = null;
  attackCd = Math.max(attackCd, 0.45);
  const dx = ladros.x - asta.x;
  const dz = ladros.z - asta.z;
  const d = Math.hypot(dx, dz) || 1;
  ladros.vx = (dx / d) * 170;
  ladros.vz = (dz / d) * 100;
  sparks.push({ x: ladros.x, z: ladros.z, life: 0.18, kind: "hit" });
  if (hits >= HITS_TO_WIN) status = "won";
  emit();
}

function launchBeam() {
  const dx = asta.x - ladros.x;
  const dz = asta.z - ladros.z;
  const d = Math.hypot(dx, dz) || 1;
  beam = {
    x: ladros.x,
    z: ladros.z,
    ang: Math.atan2(dz, dx),
    phase: "tele",
    t: 0,
    dist: 0,
    range: d + 36,
  };
  attackCd = 2.2 + Math.random() * 1.1;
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
  if (patternT <= 0) pickPattern();

  const wantX = (keys.has("d") ? 1 : 0) - (keys.has("a") ? 1 : 0);
  const wantZ = (keys.has("w") ? 1 : 0) - (keys.has("s") ? 1 : 0);
  asta.vx = damp(asta.vx, wantX * 155, dt, 10);
  asta.vz = damp(asta.vz, wantZ * 92, dt, 10);
  asta.z = clamp(asta.z + asta.vz * dt, Z_MIN, Z_MAX);
  asta.x = clamp(asta.x + asta.vx * dt, -xLimit(asta.z), xLimit(asta.z));

  const orbit = Math.atan2(ladros.z - asta.z, ladros.x - asta.x);
  let radius = 88;
  let ang = orbit + strafe * 0.8;
  if (pattern === "close") radius = 64;
  if (pattern === "kite") radius = 118;
  if (pattern === "strafe") ang = orbit + strafe * 1.5;
  const tx = asta.x + Math.cos(ang) * radius;
  const tz = clamp(asta.z + Math.sin(ang) * 22, Z_MIN, Z_MAX);
  const dx = tx - ladros.x;
  const dz = tz - ladros.z;
  const d = Math.hypot(dx, dz) || 1;
  const spd = pattern === "close" ? 78 : 64;
  ladros.vx = damp(ladros.vx, (dx / d) * spd, dt, 2.6);
  ladros.vz = damp(ladros.vz, (dz / d) * spd * 0.7, dt, 2.6);
  ladros.x = clamp(ladros.x + ladros.vx * dt, -xLimit(ladros.z), xLimit(ladros.z));
  ladros.z = clamp(ladros.z + ladros.vz * dt, Z_MIN, Z_MAX);

  const gapX = asta.x - ladros.x;
  const gapZ = asta.z - ladros.z;
  const gap = Math.hypot(gapX, gapZ);
  if (gap < SEPARATE && gap > 0.001) {
    asta.z = clamp(ladros.z + (gapZ / gap) * SEPARATE, Z_MIN, Z_MAX);
    asta.x = clamp(ladros.x + (gapX / gap) * SEPARATE, -xLimit(asta.z), xLimit(asta.z));
  }

  if (swingT > 0 && !swingLanded && ladros.dim <= 0) {
    const reach = Math.hypot(asta.x - ladros.x, asta.z - ladros.z);
    if (reach < MELEE) {
      swingLanded = true;
      hurtLadros();
    }
  }

  if (!beam && ladros.dim <= 0 && attackCd <= 0 && status === "play") {
    const reach = Math.hypot(asta.x - ladros.x, asta.z - ladros.z);
    if (reach > 70 && reach < 230) launchBeam();
  }

  if (beam && status === "play" && swingT > 0 && beamCrossesPlayer()) {
    blockBeam(asta.x, asta.z);
  }

  if (beam && status === "play") {
    beam.t += dt;
    if (beam.phase === "tele") {
      if (beam.t > 0.72) {
        beam.phase = "fly";
        beam.t = 0;
      }
    } else {
      beam.dist += 150 * dt;
      const hx = beam.x + Math.cos(beam.ang) * beam.dist;
      const hz = beam.z + Math.sin(beam.ang) * beam.dist;
      if (Math.hypot(hx - asta.x, hz - asta.z) < 18) {
        if (swingT > 0) blockBeam(hx, hz);
        else hurtAsta();
        beam = null;
      } else if (beam.dist > beam.range) {
        beam = null;
      }
    }
  }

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

function project(x, z, lx, ly) {
  const depth = 62 + z;
  const s = 160 / depth;
  return [(x + lx) * s, (140 + ly) * s, s];
}

function stroke(x, z, dir, x1, y1, x2, y2, color, width) {
  const a = project(x, z, dir * x1, y1);
  const b = project(x, z, dir * x2, y2);
  ctx.beginPath();
  ctx.moveTo(a[0], a[1]);
  ctx.lineTo(b[0], b[1]);
  ctx.strokeStyle = color;
  ctx.lineWidth = Math.max(2.2, width * a[2]);
  ctx.stroke();
}

function ink(x, z, dir, x1, y1, x2, y2, edge, fill, width) {
  stroke(x, z, dir, x1, y1, x2, y2, edge, width + 3.5);
  stroke(x, z, dir, x1, y1, x2, y2, fill, width);
}

function worldLine(x0, z0, y0, x1, z1, y1, edge, fill, width) {
  const a = project(x0, z0, 0, y0);
  const b = project(x1, z1, 0, y1);
  const s = (a[2] + b[2]) / 2;
  ctx.beginPath();
  ctx.moveTo(a[0], a[1]);
  ctx.lineTo(b[0], b[1]);
  ctx.strokeStyle = edge;
  ctx.lineWidth = Math.max(2.2, (width + 4) * s);
  ctx.stroke();
  ctx.strokeStyle = fill;
  ctx.lineWidth = Math.max(1.6, width * s);
  ctx.stroke();
}

function drawAsta() {
  const edge = asta.iframes > 0 && Math.sin(time * 40) > 0 ? "#fff1c4" : "#ff2d2d";
  const fill = "#12080c";
  const dir = ladros.x >= asta.x ? 1 : -1;
  const u = swingT > 0 ? 1 - swingT / SWING : 0;
  const ang = swingT > 0 ? -1.15 + u * 2.7 : -0.25;
  const len = swingT > 0 ? 108 : 72;
  const sx = 12 + Math.cos(ang) * len;
  const sy = -8 + Math.sin(ang) * len * 0.62;
  ink(asta.x, asta.z, dir, -8, -78, 10, -78, edge, fill, 3);
  ink(asta.x, asta.z, dir, 10, -78, 8, -54, edge, fill, 3);
  ink(asta.x, asta.z, dir, 8, -54, -10, -56, edge, fill, 3);
  ink(asta.x, asta.z, dir, -10, -56, -8, -78, edge, fill, 3);
  ink(asta.x, asta.z, dir, 8, -72, 28, -108, edge, fill, 3.5);
  ink(asta.x, asta.z, dir, 0, -52, 0, 8, edge, fill, 5);
  ink(asta.x, asta.z, dir, 0, 8, -12, 36, edge, fill, 3.5);
  ink(asta.x, asta.z, dir, -12, 36, -16, 72, edge, fill, 3.5);
  ink(asta.x, asta.z, dir, 0, 8, 12, 40, edge, fill, 3.5);
  ink(asta.x, asta.z, dir, 12, 40, 16, 74, edge, fill, 3.5);
  ink(asta.x, asta.z, dir, -6, -10, -58, -62, edge, fill, 3);
  ink(asta.x, asta.z, dir, -58, -62, -70, -8, edge, fill, 2.5);
  ink(asta.x, asta.z, dir, -70, -8, -8, 8, edge, fill, 2.5);
  ink(asta.x, asta.z, dir, 4, -18, sx, sy, edge, fill, swingT > 0 ? 6 : 4);
  if (swingT > 0) stroke(asta.x, asta.z, dir, 16, -20, sx, sy, "#fff1c4", 2.2);
  stroke(asta.x, asta.z, dir, 2, -66, 12, -66, edge, 2.4);
}

function drawLadros() {
  const dim = ladros.dim > 0;
  const edge = dim ? "#3a3228" : "#c46a10";
  const fill = dim ? "#16120e" : "#ffe6b0";
  const dir = asta.x >= ladros.x ? 1 : -1;
  const x = ladros.x;
  const z = ladros.z;
  ink(x, z, 1, -36, -48, 36, -48, edge, fill, 6);
  ink(x, z, 1, -36, -48, -28, 18, edge, fill, 6);
  ink(x, z, 1, 36, -48, 28, 18, edge, fill, 6);
  ink(x, z, 1, -28, 18, 28, 18, edge, fill, 6);
  ink(x, z, 1, -12, -86, 12, -86, edge, fill, 3.5);
  ink(x, z, 1, 12, -86, 10, -52, edge, fill, 3.5);
  ink(x, z, 1, 10, -52, -12, -54, edge, fill, 3.5);
  ink(x, z, 1, -12, -54, -12, -86, edge, fill, 3.5);
  ink(x, z, 1, 0, -52, 0, -48, edge, fill, 3);
  ink(x, z, dir, 16, -20, 48, -36, edge, fill, 4);
  ink(x, z, dir, -14, -16, -46, 6, edge, fill, 4);
  ink(x, z, 1, -16, 18, -22, 70, edge, fill, 5);
  ink(x, z, 1, 14, 18, 20, 72, edge, fill, 5);
}

function drawBeam() {
  if (!beam) return;
  if (beam.phase === "tele") {
    const pulse = 0.45 + 0.55 * Math.abs(Math.sin(time * 18));
    const tx = beam.x + Math.cos(beam.ang) * beam.range;
    const tz = beam.z + Math.sin(beam.ang) * beam.range;
    worldLine(beam.x, beam.z, -20, tx, tz, -20, "rgba(196,106,16," + pulse + ")", "rgba(255,210,122," + pulse * 0.7 + ")", 3);
    return;
  }
  const hx = beam.x + Math.cos(beam.ang) * beam.dist;
  const hz = beam.z + Math.sin(beam.ang) * beam.dist;
  const tail = Math.max(0, beam.dist - 36);
  const tx = beam.x + Math.cos(beam.ang) * tail;
  const tz = beam.z + Math.sin(beam.ang) * tail;
  worldLine(tx, tz, -16, hx, hz, -16, "#c46a10", "#ffd27a", 8);
}

function drawSparks() {
  for (const s of sparks) {
    const edge = s.kind === "block" ? "#ff1a1a" : "#fff1c4";
    const fill = s.kind === "block" ? "#14080c" : "#ffd27a";
    worldLine(s.x - 16, s.z, -28, s.x + 18, s.z, -10, edge, fill, 4);
    worldLine(s.x, s.z, -46, s.x + 8, s.z, 4, edge, fill, 3);
  }
}

function drawGround() {
  const rails = [18, 40, 64, 90];
  for (const z of rails) {
    worldLine(-240, z, 70, 240, z, 70, "#4a3524", "#6b4a2e", 2.4);
  }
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
  drawGround();
  const farLadros = ladros.z >= asta.z;
  if (farLadros) drawLadros();
  drawAsta();
  if (!farLadros) drawLadros();
  drawBeam();
  drawSparks();
}

// Used by the node check. Not part of the page.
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
    asta.z = opts.az;
    ladros.x = opts.lx;
    ladros.z = opts.lz;
    asta.vx = 0;
    asta.vz = 0;
    ladros.vx = 0;
    ladros.vz = 0;
  }
  if (opts.clearDim) ladros.dim = 0;
  if (opts.clearIframes) asta.iframes = 0;
  if (opts.swing) startSwing();
  if (opts.beam) {
    beam = {
      x: asta.x - 30,
      z: asta.z,
      ang: 0,
      phase: "fly",
      t: 0,
      dist: 30,
      range: 80,
    };
  }
  update(dt);
  return {
    hearts,
    hits,
    status,
    dim: ladros.dim,
    ax: asta.x,
    az: asta.z,
    lx: ladros.x,
    lz: ladros.z,
    swing: swingT,
    beam: beam ? beam.phase : "",
  };
}
