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

