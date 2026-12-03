// The canvas animation loop. The renderer is kept out of Lustre's virtual DOM:
// Gleam computes the full curve of every path once (whenever the code or
// `shape_slider` changes) and pushes it here via `setDrawing`. A single
// requestAnimationFrame loop owns the clock and, each frame, reveals a growing
// prefix of the precomputed points straight to the 2D context. So per frame
// there is no geometry work and no vdom diffing — just canvas strokes — which
// is what lets many paths animate at high frames per second.
//
// Values cross the Gleam/JS boundary directly — no JSON: a Gleam record arrives
// as an object with named fields, and a Gleam list is iterable.


let canvas = null;
let ctx = null;
// { paths: [{ pts: Float64Array [x0,y0,...], thickness, color, start, end }] }
let drawing = null;
let rate = 1; // a multiple of normal speed; negative plays the drawing backward
let clock = 0; // the drawing's time, in tenths of a second, in [0, endClock]
let lastTs = 0;
let running = false;
let framesWithoutCanvas = 0;
// Seconds the whole timeline takes at speed 1. 0 keeps each drawing's own length.
let durationSeconds = 0;
// Reports the playhead as an integer percent, so the scrub slider can follow it.
let onClock = null;
let lastReported = -1;
let lastReportTs = 0;
// Pointer over the froakie drawing. Shake runs only while playback is paused.
let listening = null;
let pointer = { inside: false, x: 0, y: 0, over: false };
let samples = [];
let shakeAmp = 0;
let shakeTime = 0;
let hitGrid = null;

const TENTHS_PER_SECOND = 10;
// How many frames (about 10 seconds' worth) to wait for the canvas to appear
// before reporting that it hasn't.
const MAX_FRAMES_WITHOUT_CANVAS = 600;

// Replace the drawing being animated. `pathList` is the List(RenderPath) built
// by render.gleam; each path's points are packed into a flat Float64Array so
// the per-frame draw loop touches only contiguous numbers.
export function setDrawing(pathList) {
  const paths = [];
  for (const p of pathList) {
    const flat = [];
    for (const q of p.points) flat.push(q.x, q.y);
    paths.push({
      pts: new Float64Array(flat),
      thickness: p.thickness,
      color: p.color,
      start: p.start,
      end: p.end,
    });
  }
  // Keep the current clock across drawing swaps: dragging the shape slider on an
  // already-finished drawing shows the new shape complete, rather than restarting.
  // `endClock` is the moment the last path finishes drawing, past which the frame
  // loop holds time still (see frame).
  drawing = { paths, endClock: drawingEndClock(paths) };
  hitGrid = indexPokemon(paths);
  if (!running) {
    running = true;
    lastTs = performance.now();
    requestAnimationFrame(frame);
  }
}

// The clock at which every path has fully drawn — the largest per-path finish
// time (u = 1). A path finishes at its `end` time, or right at `start` when it
// has no positive duration (end ≤ start, an instant path). An empty drawing
// has nothing to finish, so time runs on unbounded (Infinity).
function drawingEndClock(paths) {
  let end = Infinity;
  for (const p of paths) {
    const finish = Math.max(p.start, p.end);
    end = end === Infinity ? finish : Math.max(end, finish);
  }
  return end;
}

export function setSpeed(r) {
  rate = r;
}

// How long the current drawing takes to play from start to finish, at speed 1.
// A non-positive value keeps the times written on the paths (tenths of a second).
export function setDuration(seconds) {
  const n = Number(seconds);
  durationSeconds = n > 0 ? n : 0;
}

// The authored length of the current drawing, in seconds. An empty drawing has
// no timeline, so this reports one second.
export function timelineSeconds() {
  if (!drawing || !Number.isFinite(drawing.endClock) || drawing.endClock <= 0) {
    return 1;
  }
  return drawing.endClock / TENTHS_PER_SECOND;
}

// Move the playhead to `fraction` of the timeline (0 is the empty canvas, 1 is
// the finished drawing) and paint that frame immediately.
export function seekFraction(fraction) {
  if (!drawing) return;
  const f = clamp(Number(fraction) || 0, 0, 1);
  const end = drawing.endClock;
  clock = Number.isFinite(end) && end > 0 ? f * end : 0;
  lastReported = -1;
  render();
}

export function watchClock(callback) {
  onClock = callback;
}

// Jump the animation back to the start (empty canvas).
export function resetClock() {
  clock = 0;
  lastReported = -1;
  if (drawing) render();
  else syncTitleCard();
}

// Clock units advanced per wall-clock second at speed 1. A chosen duration
// stretches or compresses the authored timeline so it finishes in that many
// seconds; otherwise each clock unit stays a tenth of a second.
function unitsPerSecond() {
  const end = drawing ? drawing.endClock : Infinity;
  if (durationSeconds > 0 && Number.isFinite(end) && end > 0) {
    return end / durationSeconds;
  }
  return TENTHS_PER_SECOND;
}

function frame(ts) {
  // Cap dt so a backgrounded/paused tab can't jump the clock far ahead.
  const dt = Math.min((ts - lastTs) / 1000, 0.1);
  lastTs = ts;
  // The clock runs forward, each path drawing in over its window and then
  // staying; there is no loop back to an empty canvas. It is bounded at both
  // ends: reverse rewinds only as far as the start (0), and forward stops the
  // instant the last path has fully drawn (endClock), so time never runs on past
  // a finished drawing.
  clock += dt * rate * unitsPerSecond();
  clock = clamp(clock, 0, drawing.endClock);
  stepShake(dt);
  render();
  reportProgress();
  requestAnimationFrame(frame);
}

function percentNow() {
  const end = drawing ? drawing.endClock : Infinity;
  if (!Number.isFinite(end) || end <= 0) return clock > 0 ? 100 : 0;
  return Math.round(clamp(clock / end, 0, 1) * 100);
}

function reportProgress() {
  if (!onClock) return;
  const pct = percentNow();
  const now = performance.now();
  const endpoint = pct === 0 || pct === 100;
  if (pct === lastReported) return;
  if (!endpoint && now - lastReportTs < 80) return;
  lastReported = pct;
  lastReportTs = now;
  onClock(pct);
}

// Match the backing store to the element's CSS size (× device pixel ratio) so
// the drawing stays crisp; only touched when the size actually changes.
function ensureSize() {
  const dpr = window.devicePixelRatio || 1;
  const w = Math.round(canvas.clientWidth * dpr);
  const h = Math.round(canvas.clientHeight * dpr);
  if (w > 0 && h > 0 && (canvas.width !== w || canvas.height !== h)) {
    canvas.width = w;
    canvas.height = h;
  }
}

// Find the page's canvas, which Lustre can add to the page after the first drawing
// arrives. Returns whether it is there.
function findCanvas() {
  const el = document.getElementById("animation-canvas");
  if (!el) {
    framesWithoutCanvas += 1;
    if (framesWithoutCanvas === MAX_FRAMES_WITHOUT_CANVAS) {
      console.error('The page has no <canvas id="animation-canvas"> element to draw on.');
    }
    return false;
  }
  if (el !== canvas) {
    canvas = el;
    ctx = canvas.getContext("2d");
  }
  listen(el);
  return true;
}

function render() {
  if (!findCanvas()) {
    syncTitleCard();
    return;
  }
  ensureSize();
  const w = canvas.width;
  const h = canvas.height;
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.clearRect(0, 0, w, h);
  // Draw functions work in a 0..1000 world centred on the origin: scale it to
  // fill the canvas and translate (0, 0) to the middle, so positive coordinates
  // run toward the bottom-right corner.
  ctx.setTransform(w / 1000, 0, 0, h / 1000, w / 2, h / 2);
  // A paused shake nudges the whole figure, hat included, in world units.
  const nudge = currentNudge();
  if (nudge.x !== 0 || nudge.y !== 0) ctx.translate(nudge.x, nudge.y);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  for (const p of drawing.paths) {
    // A negative thickness is a pose. It is drawn complete while the clock is
    // between start and end, then removed, so a figure can change position.
    // A positive thickness keeps the reveal: the line grows from start to end
    // and stays once it is finished.
    if (p.thickness < 0) {
      if (clock >= p.start && clock <= p.end) drawUpToU(p, 1, -p.thickness);
    } else if (clock >= p.start) {
      // `penU` clamps to 0 both before a path starts and at the very instant
      // it does, so it can't tell "not yet" from "just begun". Gate on the
      // start time instead, so a just-begun path is shown at rest at u = 0
      // rather than staying hidden until the clock advances.
      drawUpToU(p, penU(p), p.thickness);
    }
  }
  syncTitleCard();
  syncCursor();
}

// How much of a path is revealed now: its parameter u ∈ [0, 1], advancing
// linearly from its start time to its end time — 0 before it starts, 1 once
// done. A path with no positive duration (end ≤ start) appears complete the
// moment it starts.
function penU(p) {
  const duration = p.end - p.start;
  if (duration <= 0) return clock >= p.start ? 1 : 0;
  const u = (clock - p.start) / duration;
  return u < 0 ? 0 : u > 1 ? 1 : u;
}

function clamp(x, lo, hi) {
  return x < lo ? lo : x > hi ? hi : x;
}

// Stroke the first `u` fraction of a path's polyline, interpolating the final
// partial segment so the curve reveals smoothly rather than a vertex at a time.
function drawUpToU(p, u, width) {
  const pts = p.pts;
  const count = pts.length / 2;
  if (count < 2) return;
  const segs = count - 1;
  const f = u * segs;
  const k = Math.min(segs, Math.floor(f));
  ctx.beginPath();
  ctx.moveTo(pts[0], pts[1]);
  for (let i = 1; i <= k; i++) ctx.lineTo(pts[2 * i], pts[2 * i + 1]);
  const frac = f - k;
  if (k < segs && frac > 0) {
    const ax = pts[2 * k];
    const ay = pts[2 * k + 1];
    const bx = pts[2 * k + 2];
    const by = pts[2 * k + 3];
    ctx.lineTo(ax + (bx - ax) * frac, ay + (by - ay) * frac);
  }
  ctx.lineWidth = width;
  ctx.strokeStyle = p.color;
  ctx.stroke();
}

// Sparkle rays are the only long strokes. Body and hat runs stay under this.
const RAY_LIMIT = 116;
const HIT_CELL = 40;
const HIT_PAD = 8;
const SHAKE_WINDOW = 520;
const SHAKE_TRAVEL = 50;
const SHAKE_REVERSALS = 1;

// Froakie is the open drawing, and the animation canvas is the one on screen.
function pokeActive() {
  if (!canvas || canvas.classList.contains("is-hidden")) return false;
  const stage = canvas.closest(".canvas-stage");
  return !!(stage && stage.dataset.froakie === "1");
}

function listen(el) {
  if (listening === el) return;
  if (listening) {
    listening.removeEventListener("pointermove", onPointerMove);
    listening.removeEventListener("pointerleave", onPointerLeave);
    listening.removeEventListener("pointerdown", onPointerDown);
    listening.style.cursor = "";
  }
  listening = el;
  el.addEventListener("pointermove", onPointerMove);
  el.addEventListener("pointerleave", onPointerLeave);
  el.addEventListener("pointerdown", onPointerDown);
}

function onPointerMove(ev) {
  const world = eventToWorld(ev);
  if (!world) {
    pointer.inside = false;
    samples = [];
    syncCursor();
    return;
  }
  pointer.inside = true;
  pointer.x = world.x;
  pointer.y = world.y;
  syncCursor();
  // Playback ignores the pointer. A wiggle made while it plays does not
  // carry over into the pause that follows.
  if (!pokeActive() || !paused()) {
    samples = [];
    return;
  }
  if (!pointer.over) return;
  const now = performance.now();
  samples.push({ x: world.x, y: world.y, t: now });
  const cutoff = now - SHAKE_WINDOW;
  while (samples.length && samples[0].t < cutoff) samples.shift();
  if (mouseIsShaking()) beginShake();
}

function onPointerLeave() {
  pointer.inside = false;
  samples = [];
  syncCursor();
}

function onPointerDown(ev) {
  if (ev.button !== 0) return;
  if (!pokeActive() || !paused() || !drawing) return;
  const world = eventToWorld(ev);
  if (!world) return;
  pointer.inside = true;
  pointer.x = world.x;
  pointer.y = world.y;
  if (hitPokemon(world.x, world.y)) beginShake();
}

// The pause button and a speed of 0 both stop the clock. Anything else is playing.
function paused() {
  return rate === 0;
}

function eventToWorld(ev) {
  if (!canvas) return null;
  const rect = canvas.getBoundingClientRect();
  if (rect.width <= 0 || rect.height <= 0) return null;
  const cssX = ev.clientX - rect.left;
  const cssY = ev.clientY - rect.top;
  if (cssX < 0 || cssY < 0 || cssX > rect.width || cssY > rect.height) return null;
  return {
    x: (cssX / rect.width) * 1000 - 500,
    y: (cssY / rect.height) * 1000 - 500,
  };
}

// Hand over the Pokemon whenever the pointer is on its ink, playing or not.
// The shake itself is refused while the clock is moving.
function syncCursor() {
  if (!canvas) return;
  pointer.over =
    pointer.inside && pokeActive() && !!drawing && hitPokemon(pointer.x, pointer.y);
  const next = pointer.over ? "pointer" : "";
  if (canvas.style.cursor !== next) canvas.style.cursor = next;
}

function mouseIsShaking() {
  if (samples.length < 3) return false;
  let travel = 0;
  let reverses = 0;
  let prevX = 0;
  let prevY = 0;
  let hasPrev = false;
  for (let i = 1; i < samples.length; i++) {
    const dx = samples[i].x - samples[i - 1].x;
    const dy = samples[i].y - samples[i - 1].y;
    const dist = Math.hypot(dx, dy);
    if (dist < 3) continue;
    travel += dist;
    if (hasPrev && dx * prevX + dy * prevY < 0) reverses += 1;
    prevX = dx;
    prevY = dy;
    hasPrev = true;
  }
  return travel >= SHAKE_TRAVEL && reverses >= SHAKE_REVERSALS;
}

function beginShake() {
  if (shakeAmp <= 0) shakeTime = 0;
  shakeAmp = 42;
}

function stepShake(dt) {
  if (!pokeActive() || !paused()) {
    shakeAmp = 0;
    return;
  }
  if (shakeAmp <= 0) return;
  shakeTime += dt;
  shakeAmp *= Math.exp(-dt * 1.8);
  if (shakeAmp < 0.4) shakeAmp = 0;
}

function currentNudge() {
  if (shakeAmp <= 0 || !pokeActive()) return { x: 0, y: 0 };
  return {
    x: Math.sin(shakeTime * 34) * shakeAmp,
    y: Math.cos(shakeTime * 27) * shakeAmp * 0.35,
  };
}

// Bucket the short strokes so a pointer move does not walk every path.
// Long strokes are the evolution sparkles, not the Pokemon.
function indexPokemon(paths) {
  const grid = new Map();
  for (let i = 0; i < paths.length; i++) {
    const p = paths[i];
    const pts = p.pts;
    const count = pts.length / 2;
    if (count < 2) continue;
    let minX = Infinity;
    let minY = Infinity;
    let maxX = -Infinity;
    let maxY = -Infinity;
    let ray = false;
    for (let s = 0; s < count - 1; s++) {
      const x0 = pts[2 * s];
      const y0 = pts[2 * s + 1];
      const x1 = pts[2 * s + 2];
      const y1 = pts[2 * s + 3];
      if (Math.hypot(x1 - x0, y1 - y0) > RAY_LIMIT) {
        ray = true;
        break;
      }
      if (x0 < minX) minX = x0;
      if (x1 < minX) minX = x1;
      if (y0 < minY) minY = y0;
      if (y1 < minY) minY = y1;
      if (x0 > maxX) maxX = x0;
      if (x1 > maxX) maxX = x1;
      if (y0 > maxY) maxY = y0;
      if (y1 > maxY) maxY = y1;
    }
    if (ray || minX === Infinity) continue;
    const pad = Math.abs(p.thickness) / 2 + HIT_PAD;
    const x0c = Math.floor((minX - pad) / HIT_CELL);
    const x1c = Math.floor((maxX + pad) / HIT_CELL);
    const y0c = Math.floor((minY - pad) / HIT_CELL);
    const y1c = Math.floor((maxY + pad) / HIT_CELL);
    for (let cx = x0c; cx <= x1c; cx++) {
      for (let cy = y0c; cy <= y1c; cy++) {
        const key = cx + "," + cy;
        let bucket = grid.get(key);
        if (!bucket) {
          bucket = [];
          grid.set(key, bucket);
        }
        bucket.push(i);
      }
    }
  }
  return grid;
}

function hitPokemon(x, y) {
  if (!hitGrid || !drawing) return false;
  const nudge = currentNudge();
  const px = x - nudge.x;
  const py = y - nudge.y;
  const bucket = hitGrid.get(
    Math.floor(px / HIT_CELL) + "," + Math.floor(py / HIT_CELL),
  );
  if (!bucket) return false;
  for (let n = 0; n < bucket.length; n++) {
    if (pathHit(drawing.paths[bucket[n]], px, py)) return true;
  }
  return false;
}

function pathHit(p, x, y) {
  const pose = p.thickness < 0;
  if (pose) {
    if (clock < p.start || clock > p.end) return false;
  } else if (clock < p.start) {
    return false;
  }
  const u = pose ? 1 : penU(p);
  if (u <= 0) return false;
  const pts = p.pts;
  const segs = pts.length / 2 - 1;
  const drawn = u * segs;
  const full = Math.floor(drawn);
  const frac = drawn - full;
  const radius = Math.abs(p.thickness) / 2 + HIT_PAD;
  const r2 = radius * radius;
  const last = full < segs ? full : segs;
  for (let s = 0; s < last; s++) {
    if (dist2(x, y, pts[2 * s], pts[2 * s + 1], pts[2 * s + 2], pts[2 * s + 3]) <= r2) {
      return true;
    }
  }
  if (full < segs && frac > 0) {
    const x0 = pts[2 * full];
    const y0 = pts[2 * full + 1];
    const x1 = pts[2 * full + 2];
    const y1 = pts[2 * full + 3];
    if (dist2(x, y, x0, y0, x0 + (x1 - x0) * frac, y0 + (y1 - y0) * frac) <= r2) {
      return true;
    }
  }
  return false;
}

function dist2(px, py, x0, y0, x1, y1) {
  const dx = x1 - x0;
  const dy = y1 - y0;
  const len2 = dx * dx + dy * dy;
  let t = 0;
  if (len2 > 0) {
    t = ((px - x0) * dx + (py - y0) * dy) / len2;
    if (t < 0) t = 0;
    else if (t > 1) t = 1;
  }
  const ex = px - (x0 + dx * t);
  const ey = py - (y0 + dy * t);
  return ex * ex + ey * ey;
}

// The Witch Forest title card is an HTML overlay, not a path. It stays up for
// the first five seconds (clock < 50) and only while the open drawing is
// witch_forest, which app.gleam marks on the canvas stage.
function syncTitleCard() {
  if (typeof document === "undefined") return;
  const card = document.getElementById("witch-title-card");
  if (!card) return;
  const stage = document.querySelector(".canvas-stage");
  const open = !!(stage && stage.dataset.witchForest === "1");
  const show = open && clock < 50 && canvas;
  let placed = false;
  if (show) {
    const rect = canvas.getBoundingClientRect();
    placed = rect.width > 0 && rect.height > 0;
    if (placed) {
      card.style.left = rect.left + "px";
      card.style.top = rect.top + "px";
      card.style.width = rect.width + "px";
      card.style.height = rect.height + "px";
      const fade = clock <= 42 ? 1 : Math.max(0, (50 - clock) / 8);
      card.style.opacity = String(fade);
    }
  }
  card.classList.toggle("is-visible", show && placed);
  card.setAttribute("aria-hidden", show && placed ? "false" : "true");
}

