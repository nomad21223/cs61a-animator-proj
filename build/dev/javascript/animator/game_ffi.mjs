// Flat 2D fight. W and S move up and down, A and D move left and right.
// Ladros chases and fires fast straight beams aimed at where Asta is standing,
// then plants and releases a burst of curving beams all at once.
// The loop draws straight to #game-canvas. Vertical scale matches the old
// 1000-unit drawing world, so the fighters stay the same size. The battleground
// is wider than that square: extra stage width becomes extra arena.
//
// Asta turns smoothly toward the attack direction. Held movement keys aim him
// (S and D is down-right). A click aims at the cursor and swings. Facing left
// mirrors him; facing right does not. The sword is not part of his hurtbox.
// The swing is a wide circle. The blade is the shorter length from before, with
// its tip on that circle, and it hits Ladros where it crosses his body.
//
// Difficulty off is this fight unchanged. Difficulty on stacks a faster round
// after each win, through round 10, but only once Continue is pressed. The
// next round does not start by itself. Try Again replays the round you lost.
// Reset is what returns the round to 1 and clears the stacked speeds. Round
// 10 is 1.5× round 9 for Ladros's movement and attack rate, and 1.1× round 9
// for knockback (a 10% step instead of the usual 5%). Later rounds stay there,
// except round 15: Asta moves at triple speed, and Ladros attacks three times
// as fast and fires 50% more shots.
// From round 5 he teleports every 3 seconds, and every 1.5 seconds from round 10 on.
// Round 15 does not blink the whole fight. He teleports every 0.25 seconds for 7
// seconds, attacks for 2.5 seconds, teleports once, attacks for another 2.5
// seconds, then teleports every 0.25 seconds for 7 seconds again. After that
// second burst he teleports every 2.5 seconds for 15 seconds, and the cycle repeats.
// Teleport does not stun him. He stands still only while the curved barrage fires.
// On rounds 1-14 that plant is short. Round 15 keeps the longer one.
// Only round 10 holds the victory pose. From round 11 on, winning shows the
// Beat card and losing shows the Defeated card.

let canvas = null;
let ctx = null;
let active = false;
let looping = false;
let lastTs = 0;
let listening = false;
let reportTo = null;
let lastReport = "";

const keys = new Set();

const Y_MIN = -300;
const Y_MAX = 330;
const ARENA_Y = 450;
// Vertical half of the visible world. Horizontal half grows with the canvas.
const VIEW_HALF_Y = 500;
const ARENA_INSET = 30;
const PLAY_INSET = 110;
const SCALE = 1.25;
const SPEED = 600;
const LADROS_SPEED = 510;
const SWORD_REACH = 156;
const SWORD_REST_LEN = 72;
const SWORD_ARC0 = -1.15;
const SWORD_ARC = 2.7;
// Edge half-width of the swinging blade. The pixel sword is about this thick,
// and the tip of the centerline is what has to reach Ladros.
const SWORD_EDGE_HALF = ((6 + 2.4) * 2.15) / 2;
const SEPARATE = 46;
const SWING = 0.26;
const SWING_CD = 0.34;
const DIM = 0.4;
const IFRAMES = 0.62;
const HITS_TO_WIN = 5;
const HEARTS = 3;
const ROUND_CAP = 10;
// A body hit slides the fighter this far. Difficulty multiplies it; the sword
// is not part of the hurtbox, so a beam on the blade does not shove anyone.
const KNOCK_DIST = 160;
const KNOCK_TIME = 0.22;
const TELE_FROM_ROUND = 5;
const TELE_EVERY = 3;
const TELE_EVERY_CAP = 1.5;
const TELE_FAST_ROUND = 15;
const TELE_FAST = 0.25;
const TELE_BURST_FOR = 7;
const TELE_GAP_FOR = 2.5;
const TELE_REGULAR_EVERY = 2.5;
const TELE_REGULAR_FOR = 15;
const VOLLEY = 16;
const STRAIGHT_PER_ROUND = 1;
const BARRAGE_PER_ROUND = 6;
const STRAIGHT_SPEED = 1260;
const CURVE_SPEED = 260;
// Same reach as the slower burst, so the flight and the plant both end sooner.
const CURVE_LIFE = 3.0;
const BARRAGE_TIME = 3.5;
// Rounds 1-14 plant, fire the curves, and get moving again. The old 3.5s hold
// left him standing in the orange ring after the burst was already out.
const BARRAGE_STILL = 1.2;
const CURVE_CUT = 22;
const BEAM_TAIL = 120;
const AIM_K = 10;
// Straight bolt fill plus its outline. Curved drawCurve() edge is width 7 plus 8.
const STRAIGHT_WIDTH = 22;
const STRAIGHT_EDGE = 12;
const STRAIGHT_BEAM_HALF = (STRAIGHT_WIDTH + STRAIGHT_EDGE) / 2;
const CURVE_BEAM_HALF = (7 + 8) / 2;
// Pixel Asta, facing right, in the same chunky outlined cells as the Froakie
// evolution sprites. Ash hair with a cowlick, black headband, gold bull mark,
// green eyes, white tunic under a dark jacket, shorts, and boots. The sword is
// not in this grid: it is drawn from the hilt to the tip, and it is not part
// of the hurtbox, so a beam on the blade alone misses.
const CELL = 9;
const OX = 8;
const OY = 6;
const ASTA_ROWS = [
  "......kHk.......",
  "...kHHHHHHHk....",
  "..kHHHHHHHHHk...",
  ".kHHHHHHHHHHHk..",
  ".kBBBBgggBBBBk..",
  ".kssRRssseessk..",
  "..ksssrrssssk...",
  "...ksssssssk....",
  "kjjjjwwwwwjjjjk.",
  ".kjjjwwwwwjjjk..",
  "..kjjwwwwwjjk...",
  "...kbbbbbbbk....",
  "..knnnnnnnnnk...",
  "..knnnnnnnnnk...",
  "..knnnk.knnnk...",
  "..kkkkk.kkktk...",
];
const ASTA_COLOR = {
  k: "#1a1a1e",
  H: "#bab6ac",
  B: "#101014",
  g: "#f0c440",
  e: "#3dce70",
  R: "#e02020",
  s: "#f0b084",
  r: "#782820",
  w: "#f6f2e8",
  j: "#181c2c",
  n: "#1c284e",
  b: "#5c3a20",
  t: "#ece8dc",
};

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
let victoryT = 0;
let hard = false;
let round = 1;
let teleCd = TELE_EVERY;
let teleMode = "off";
let teleModeT = 0;
let teleBursts = 0;
let teleCount = 0;
let viewHalfX = VIEW_HALF_Y;

// Wins stack by multiplying the round so far. Round 1 is 1×. The last stack is
// round 10. On that round Ladros's movement and attack rate are 1.5× round 9,
// not the usual +30% / +10%, and knockback is 1.1× round 9 instead of another
// +5%. Player speed and projectile speed still take the usual step, then
// freeze. Past round 10 nothing grows, except round 15. Difficulty off keeps
// every multiplier at 1, including knockback.
function pace() {
  if (!hard) return { ladros: 1, player: 1, attack: 1, shot: 1, teleEvery: 0, knock: 1 };
  const r = Math.min(Math.max(round, 1), ROUND_CAP);
  const stacks = r - 1;
  let ladros = Math.pow(1.3, stacks);
  let attack = Math.pow(1.1, stacks);
  let knock = Math.pow(1.05, stacks);
  if (r >= ROUND_CAP) {
    ladros = Math.pow(1.3, ROUND_CAP - 2) * 1.5;
    attack = Math.pow(1.1, ROUND_CAP - 2) * 1.5;
    knock = Math.pow(1.05, ROUND_CAP - 2) * 1.1;
  }
  let teleEvery = 0;
  // Round is clamped above for damage and speed. Round 15 is the exception,
  // so these checks use the real round. Round 16 returns to the round-10 pace.
  if (round === TELE_FAST_ROUND) teleEvery = TELE_FAST;
  else if (r >= ROUND_CAP) teleEvery = TELE_EVERY_CAP;
  else if (r >= TELE_FROM_ROUND) teleEvery = TELE_EVERY;
  let player = Math.pow(1.15, stacks);
  const shots = shotCountsFor(r, true);
  if (round === TELE_FAST_ROUND) {
    player *= 3;
    attack *= 3;
    shots.straight = Math.round(shots.straight * 1.5);
    shots.barrage = Math.round(shots.barrage * 1.5);
  }
  return {
    ladros,
    player,
    attack,
    shot: Math.pow(1.3, stacks),
    teleEvery,
    knock,
    straightCount: shots.straight,
    barrageCount: shots.barrage,
  };
}

// Difficulty off keeps one straight beam and the original 16-curve barrage.
// Each later round adds a full extra straight beam and a clear stack of curves.
// Round 10 takes 1.5× the round 9 counts instead of one more ordinary step.
function shotCountsFor(r, hardMode) {
  if (!hardMode) return { straight: 1, barrage: VOLLEY };
  const roundN = Math.min(Math.max(r, 1), ROUND_CAP);
  const stacks = roundN - 1;
  let straight = 1 + stacks * STRAIGHT_PER_ROUND;
  let barrage = VOLLEY + stacks * BARRAGE_PER_ROUND;
  if (roundN >= ROUND_CAP) {
    straight = Math.round((1 + (ROUND_CAP - 2) * STRAIGHT_PER_ROUND) * 1.5);
    barrage = Math.round((VOLLEY + (ROUND_CAP - 2) * BARRAGE_PER_ROUND) * 1.5);
  }
  return { straight, barrage };
}

function shotCounts() {
  if (!hard) return { straight: 1, barrage: VOLLEY };
  return { straight: pace().straightCount, barrage: pace().barrageCount };
}

function boot(keepRound) {
  if (!keepRound) round = 1;
  const rates = pace();
  asta = {
    x: -170,
    y: 30,
    vx: 0,
    vy: 0,
    iframes: 0,
    kbx: 0,
    kby: 0,
    kbt: 0,
    aim: 0,
    aimTarget: 0,
  };
  ladros = { x: 170, y: -20, vx: 0, vy: 0, dim: 0, tele: 0, kbx: 0, kby: 0, kbt: 0 };
  hearts = HEARTS;
  hits = 0;
  status = "play";
  swingT = 0;
  swingCd = 0;
  swingLanded = false;
  attackCd = 0.85 / rates.attack;
  pattern = "hunt";
  patternT = 2.5 / rates.attack;
  strafe = 1;
  volleyLeft = 0;
  volleyCd = 0;
  teleCd = rates.teleEvery > 0 ? rates.teleEvery : TELE_EVERY;
  teleCount = 0;
  if (round15Tele()) resetTeleCycle();
  else teleMode = "off";
  shots = [];
  sparks = [];
  time = 0;
  victoryT = 0;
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

export function setHard(on) {
  hard = !!on;
  if (round15Tele()) resetTeleCycle();
  else {
    teleMode = "off";
    const every = pace().teleEvery;
    teleCd = every > 0 ? every : TELE_EVERY;
  }
  if (!hard && (status === "beat" || status === "finale")) {
    status = "won";
    emit();
  }
}

// Ladros is down. Difficulty on opens the next stacked round. Off starts
// another fight at the base pace, with no round growth.
export function continueRound() {
  if (!active || (status !== "won" && status !== "beat" && status !== "finale")) return;
  if (hard) startNextRound();
  else boot(false);
}

// A loss. Difficulty on replays this round. Off starts a normal unscaled fight.
export function tryAgain() {
  if (!active || status !== "lost") return;
  boot(hard);
}

function listen() {
  if (listening || typeof window === "undefined") return;
  window.addEventListener("keydown", onKey);
  window.addEventListener("keyup", onKey);
  window.addEventListener("pointerdown", onPointerDown);
  listening = true;
}

function unlisten() {
  if (!listening || typeof window === "undefined") return;
  window.removeEventListener("keydown", onKey);
  window.removeEventListener("keyup", onKey);
  window.removeEventListener("pointerdown", onPointerDown);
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

function onPointerDown(e) {
  if (!active || status !== "play" || !asta) return;
  if (e.button != null && e.button !== 0) return;
  const t = e.target;
  if (t && t.closest && t.closest("button, a, input, label, select, textarea, .controls, .game-overlay")) {
    return;
  }
  if (typeof document === "undefined") return;
  const canvasEl = document.getElementById("game-canvas");
  if (!canvasEl) return;
  const rect = canvasEl.getBoundingClientRect();
  if (rect.width < 2 || rect.height < 2) return;
  if (e.clientX < rect.left || e.clientX > rect.right || e.clientY < rect.top || e.clientY > rect.bottom) {
    return;
  }
  const x = (e.clientX - rect.left - rect.width / 2) * ((VIEW_HALF_Y * 2) / rect.height);
  const y = (e.clientY - rect.top - rect.height / 2) * ((VIEW_HALF_Y * 2) / rect.height);
  asta.aimTarget = Math.atan2(y - asta.y, x - asta.x);
  startSwing();
}

function emit() {
  const key = status + ":" + hearts + ":" + hits + ":" + round;
  if (key === lastReport) return;
  lastReport = key;
  if (reportTo) reportTo(status, hearts, hits, round);
}

function damp(v, target, dt, k) {
  return v + (target - v) * (1 - Math.exp(-k * dt));
}

function dampAngle(cur, target, dt, k) {
  let diff = target - cur;
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  return cur + diff * (1 - Math.exp(-k * dt));
}

function clamp(v, lo, hi) {
  return v < lo ? lo : v > hi ? hi : v;
}

function syncView() {
  if (!findCanvas()) return;
  const w = canvas.clientWidth;
  const h = canvas.clientHeight;
  if (w > 0 && h > 0) viewHalfX = VIEW_HALF_Y * (w / h);
}

function playHalfX() {
  return Math.max(80, viewHalfX - PLAY_INSET);
}

function arenaHalfX() {
  return Math.max(80, viewHalfX - ARENA_INSET);
}

function clampX(v) {
  const x = playHalfX();
  return clamp(v, -x, x);
}

function beginBarrage() {
  pattern = "barrage";
  patternT = hard && round === TELE_FAST_ROUND ? BARRAGE_TIME : BARRAGE_STILL;
  volleyLeft = shotCounts().barrage;
  volleyCd = 0;
  strafe = Math.random() < 0.5 ? -1 : 1;
}

function beginHunt() {
  const rates = pace();
  pattern = "hunt";
  patternT = (3.2 + Math.random() * 0.8) / rates.attack;
  volleyLeft = 0;
  attackCd = 0.35 / rates.attack;
  strafe = Math.random() < 0.5 ? -1 : 1;
}

function shove(body, dx, dy) {
  const d = Math.hypot(dx, dy) || 1;
  const dist = KNOCK_DIST * pace().knock;
  body.kbx = (dx / d) * dist;
  body.kby = (dy / d) * dist;
  body.kbt = KNOCK_TIME;
}

function spendKnock(body, dt) {
  if (body.kbt <= 0) return;
  const step = Math.min(dt, body.kbt);
  const portion = step / body.kbt;
  body.x = clampX(body.x + body.kbx * portion);
  body.y = clamp(body.y + body.kby * portion, Y_MIN, Y_MAX);
  body.kbx *= 1 - portion;
  body.kby *= 1 - portion;
  body.kbt -= step;
}

function hurtAsta(dx, dy) {
  if (asta.iframes > 0 || status !== "play") return;
  hearts -= 1;
  asta.iframes = IFRAMES;
  shove(asta, dx, dy);
  if (hearts <= 0) status = "lost";
  emit();
}

function hurtLadros() {
  if (ladros.dim > 0 || status !== "play") return;
  hits += 1;
  ladros.dim = DIM;
  let dx = ladros.x - asta.x;
  let dy = ladros.y - asta.y;
  if (Math.hypot(dx, dy) < 0.001) {
    dx = swordEnds().dir;
    dy = 0;
  }
  shove(ladros, dx, dy);
  sparks.push({ x: ladros.x, y: ladros.y, life: 0.18, kind: "hit" });
  if (hits >= HITS_TO_WIN) {
    if (hard && round === ROUND_CAP) {
      status = "finale";
      strikeVictoryPose();
    } else if (hard) {
      status = "beat";
    } else {
      status = "won";
    }
  }
  emit();
}

function strikeVictoryPose() {
  asta.x = -70;
  asta.y = 24;
  asta.vx = 0;
  asta.vy = 0;
  asta.aim = 0;
  asta.aimTarget = 0;
  asta.kbx = 0;
  asta.kby = 0;
  asta.kbt = 0;
  ladros.x = 150;
  ladros.y = 78;
  ladros.vx = 0;
  ladros.vy = 0;
  ladros.kbx = 0;
  ladros.kby = 0;
  ladros.kbt = 0;
  ladros.dim = 1;
  shots = [];
  sparks = [];
  victoryT = 0;
}

function fireStraight() {
  const rates = pace();
  const n = shotCounts().straight;
  const dx = asta.x - ladros.x;
  const dy = asta.y - ladros.y;
  const base = Math.atan2(dy, dx);
  const reach = Math.max(48, Math.hypot(dx, dy));
  const spread = n === 1 ? 0 : Math.min(0.9, (n - 1) * 0.07);
  const speed = STRAIGHT_SPEED * rates.shot;
  for (let i = 0; i < n; i++) {
    const t = n === 1 ? 0.5 : i / (n - 1);
    const ang = base + (t - 0.5) * spread;
    shots.push({
      x: ladros.x,
      y: ladros.y,
      ox: ladros.x,
      oy: ladros.y,
      aimX: ladros.x + Math.cos(ang) * reach,
      aimY: ladros.y + Math.sin(ang) * reach,
      reach,
      ang,
      speed,
      phase: "fly",
      t: 0,
      kind: "straight",
      life: Math.max(1.4, (reach + 480) / speed),
    });
  }
  attackCd = (0.72 + Math.random() * 0.28) / rates.attack;
}

function fireCurveBurst() {
  const rates = pace();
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
      speed: CURVE_SPEED * rates.shot,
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

function shotRange() {
  return Math.hypot(playHalfX() * 2, Y_MAX - Y_MIN);
}

function chaseVelocity() {
  const face = Math.atan2(asta.y - ladros.y, asta.x - ladros.x);
  const radius = 168;
  const tx = asta.x - Math.cos(face) * radius + Math.cos(face + Math.PI / 2) * strafe * 120;
  const ty = asta.y - Math.sin(face) * radius + Math.sin(face + Math.PI / 2) * strafe * 120;
  const dx = tx - ladros.x;
  const dy = ty - ladros.y;
  const d = Math.hypot(dx, dy) || 1;
  const speed = LADROS_SPEED * pace().ladros;
  return { vx: (dx / d) * speed, vy: (dy / d) * speed, dist: Math.hypot(asta.x - ladros.x, asta.y - ladros.y) };
}

function moveLadros(dt) {
  if (pattern === "barrage") {
    ladros.vx = damp(ladros.vx, 0, dt, 4);
    ladros.vy = damp(ladros.vy, 0, dt, 4);
    if (ladros.dim <= 0 && volleyLeft > 0) fireCurveBurst();
  } else {
    const chase = chaseVelocity();
    ladros.vx = damp(ladros.vx, chase.vx, dt, 4.6);
    ladros.vy = damp(ladros.vy, chase.vy, dt, 4.6);
    if (ladros.dim <= 0 && attackCd <= 0 && chase.dist > 120 && chase.dist < shotRange()) fireStraight();
  }
  ladros.x = clampX(ladros.x + ladros.vx * dt);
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
        s.speed = STRAIGHT_SPEED * pace().shot;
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
      hurtAsta(Math.cos(s.ang), Math.sin(s.ang));
      continue;
    }
    if (shotOffArena(s)) continue;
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

function shotOffArena(s) {
  const limitX = viewHalfX + 80;
  const limitY = VIEW_HALF_Y + 80;
  const outside = (x, y) => Math.abs(x) > limitX || Math.abs(y) > limitY;
  if (s.kind !== "homing" && s.phase !== "tele") {
    const span = straightDrawSpan(s);
    return outside(span[0], span[1]) && outside(span[2], span[3]);
  }
  return outside(s.x, s.y);
}

function teleportLadros() {
  const oldX = ladros.x;
  const oldY = ladros.y;
  const xLo = -playHalfX();
  const xHi = playHalfX();
  let x = oldX;
  let y = oldY;
  for (let i = 0; i < 16; i++) {
    const nx = xLo + Math.random() * (xHi - xLo);
    const ny = Y_MIN + Math.random() * (Y_MAX - Y_MIN);
    const fromAsta = Math.hypot(nx - asta.x, ny - asta.y);
    const fromOld = Math.hypot(nx - oldX, ny - oldY);
    if (fromAsta >= 180 && fromOld >= 160) {
      x = nx;
      y = ny;
      break;
    }
  }
  if (x === oldX && y === oldY) {
    x = clampX(oldX + (oldX < 0 ? 260 : -260));
    y = clamp(oldY + (oldY < 0 ? 200 : -200), Y_MIN, Y_MAX);
  }
  sparks.push({ x: oldX, y: oldY, life: 0.45, kind: "tele" });
  ladros.x = x;
  ladros.y = y;
  ladros.kbx = 0;
  ladros.kby = 0;
  ladros.kbt = 0;
  // The ring is only a flash. It does not stop movement or attacks.
  ladros.tele = 0.35;
  if (pattern === "barrage") {
    ladros.vx = 0;
    ladros.vy = 0;
  } else {
    const chase = chaseVelocity();
    ladros.vx = chase.vx;
    ladros.vy = chase.vy;
    if (ladros.dim <= 0 && attackCd <= 0 && chase.dist > 120 && chase.dist < shotRange()) fireStraight();
  }
  sparks.push({ x, y, life: 0.45, kind: "tele" });
  teleCount += 1;
}

function round15Tele() {
  return hard && round === TELE_FAST_ROUND;
}

function attackGap() {
  return round15Tele() && (teleMode === "gapA" || teleMode === "gapB");
}

function startTelePhase(phase) {
  teleMode = phase;
  if (phase === "burst") {
    teleModeT = TELE_BURST_FOR;
    teleCd = 0;
  } else if (phase === "gapA" || phase === "gapB") {
    teleModeT = TELE_GAP_FOR;
  } else {
    teleModeT = TELE_REGULAR_FOR;
    teleCd = TELE_REGULAR_EVERY;
  }
}

function resetTeleCycle() {
  teleBursts = 0;
  startTelePhase("burst");
}

function advanceRound15Teleport(dt) {
  if (teleMode === "off") resetTeleCycle();
  if (teleMode === "burst" || teleMode === "regular") {
    const every = teleMode === "burst" ? TELE_FAST : TELE_REGULAR_EVERY;
    teleCd -= dt;
    let hops = 0;
    const cap = teleMode === "burst" ? 4 : 1;
    while (teleCd <= 0 && hops < cap) {
      teleportLadros();
      teleCd += every;
      hops += 1;
    }
  }
  teleModeT -= dt;
  if (teleModeT > 0) return;
  if (teleMode === "burst") {
    teleBursts += 1;
    if (teleBursts >= 2) {
      teleBursts = 0;
      startTelePhase("regular");
    } else {
      if (pattern === "barrage") beginHunt();
      startTelePhase("gapA");
    }
  } else if (teleMode === "gapA") {
    teleportLadros();
    startTelePhase("gapB");
  } else if (teleMode === "gapB") {
    startTelePhase("burst");
  } else {
    startTelePhase("burst");
  }
}

function maybeTeleport(dt) {
  if (round15Tele()) {
    advanceRound15Teleport(dt);
    return;
  }
  const every = pace().teleEvery;
  if (every <= 0) return;
  teleCd -= dt;
  let hops = 0;
  while (teleCd <= 0 && hops < 4) {
    teleportLadros();
    teleCd += every;
    hops += 1;
  }
  if (teleCd <= 0) teleCd = every;
}

function startNextRound() {
  round += 1;
  boot(true);
}

function update(dt) {
  // Won, lost, and the beat screen wait for Continue, Try Again, or Reset.
  if (status !== "play") return;
  syncView();
  time += dt;
  swingCd = Math.max(0, swingCd - dt);
  const swingFrom = swingT;
  if (swingT > 0) swingT = Math.max(0, swingT - dt);
  asta.iframes = Math.max(0, asta.iframes - dt);
  ladros.dim = Math.max(0, ladros.dim - dt);
  ladros.tele = Math.max(0, ladros.tele - dt);
  attackCd = Math.max(0, attackCd - dt);
  patternT -= dt;
  if (patternT <= 0) {
    if (pattern === "hunt") {
      if (attackGap()) patternT = TELE_GAP_FOR;
      else beginBarrage();
    } else beginHunt();
  }

  let ix = (keys.has("d") ? 1 : 0) - (keys.has("a") ? 1 : 0);
  let iy = (keys.has("s") ? 1 : 0) - (keys.has("w") ? 1 : 0);
  if (ix !== 0 || iy !== 0) asta.aimTarget = Math.atan2(iy, ix);
  asta.aim = dampAngle(asta.aim, asta.aimTarget, dt, AIM_K);
  const mag = Math.hypot(ix, iy) || 1;
  const run = SPEED * pace().player;
  asta.vx = damp(asta.vx, (ix / mag) * run, dt, 14);
  asta.vy = damp(asta.vy, (iy / mag) * run, dt, 14);
  asta.x = clampX(asta.x + asta.vx * dt);
  asta.y = clamp(asta.y + asta.vy * dt, Y_MIN, Y_MAX);

  moveLadros(dt);
  maybeTeleport(dt);
  spendKnock(asta, dt);
  spendKnock(ladros, dt);

  const gapX = asta.x - ladros.x;
  const gapY = asta.y - ladros.y;
  const gap = Math.hypot(gapX, gapY);
  if (gap < SEPARATE && gap > 0.001) {
    asta.x = clampX(ladros.x + (gapX / gap) * SEPARATE);
    asta.y = clamp(ladros.y + (gapY / gap) * SEPARATE, Y_MIN, Y_MAX);
  }

  if (swingFrom > 0 && !swingLanded && ladros.dim <= 0 && swordHitsLadros(swingFrom, swingT)) {
    swingLanded = true;
    hurtLadros();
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
  const raw = Math.max(0, (ts - lastTs) / 1000);
  lastTs = ts;
  const dt = Math.min(0.05, raw);
  if (status === "finale") victoryT += dt;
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

function bolt(x0, y0, x1, y1, edge, fill, width, edgePad = 5) {
  ctx.beginPath();
  ctx.moveTo(x0, y0);
  ctx.lineTo(x1, y1);
  ctx.strokeStyle = edge;
  ctx.lineWidth = width + edgePad;
  ctx.stroke();
  ctx.strokeStyle = fill;
  ctx.lineWidth = width;
  ctx.stroke();
}

function aimFacing() {
  return Math.cos(asta.aim) < 0 ? -1 : 1;
}

function localToWorld(lx, ly) {
  const dir = aimFacing();
  const x = dir * lx;
  const y = ly;
  const rot = dir < 0 ? asta.aim - Math.PI : asta.aim;
  const c = Math.cos(rot);
  const s = Math.sin(rot);
  return [asta.x + (x * c - y * s) * SCALE, asta.y + (x * s + y * c) * SCALE];
}

function swordLocal(remaining = swingT, swinging = remaining > 0) {
  const [hx, hy] = handLocal();
  const ang = swinging ? SWORD_ARC0 + (1 - remaining / SWING) * SWORD_ARC : 0.35;
  const len = swinging ? SWORD_REACH : SWORD_REST_LEN;
  return {
    hx,
    hy,
    sx: hx + Math.cos(ang) * len,
    sy: hy + Math.sin(ang) * len,
  };
}

function swordEnds(remaining = swingT, swinging = remaining > 0) {
  const local = swordLocal(remaining, swinging);
  const hilt = localToWorld(local.hx, local.hy);
  const tip = localToWorld(local.sx, local.sy);
  return {
    dir: aimFacing(),
    sx: local.sx,
    sy: local.sy,
    hx: local.hx,
    hy: local.hy,
    x1: hilt[0],
    y1: hilt[1],
    x2: tip[0],
    y2: tip[1],
  };
}

// Same strokes drawLadros paints. A hit is the blade crossing one of these,
// not a bubble around his center, so the tip connects with his cloak and head.
const LADROS_INK = [
  [1, -36, -48, 36, -48, 6],
  [1, -36, -48, -28, 18, 6],
  [1, 36, -48, 28, 18, 6],
  [1, -28, 18, 28, 18, 6],
  [1, -12, -86, 12, -86, 3.5],
  [1, 12, -86, 10, -52, 3.5],
  [1, 10, -52, -12, -54, 3.5],
  [1, -12, -54, -12, -86, 3.5],
  [1, 0, -52, 0, -48, 3],
  [0, 16, -20, 48, -36, 4],
  [0, -14, -16, -46, 6, 4],
  [1, -16, 18, -22, 70, 5],
  [1, 14, 18, 20, 72, 5],
];

function ladrosWorld() {
  const dir = asta.x >= ladros.x ? 1 : -1;
  return LADROS_INK.map(([facing, x1, y1, x2, y2, width]) => {
    const d = facing === 0 ? dir : 1;
    return {
      x1: ladros.x + d * x1 * SCALE,
      y1: ladros.y + y1 * SCALE,
      x2: ladros.x + d * x2 * SCALE,
      y2: ladros.y + y2 * SCALE,
      half: ((width + 2.4) * 2.15) / 2,
    };
  });
}

function bladeMeetsLadros(blade) {
  for (const part of ladrosWorld()) {
    const hit = segmentHit(
      blade.x1,
      blade.y1,
      blade.x2,
      blade.y2,
      part.x1,
      part.y1,
      part.x2,
      part.y2,
      part.half + SWORD_EDGE_HALF,
    );
    if (hit) return true;
  }
  return false;
}

function swordHitsLadros(fromT, toT) {
  const steps = 6;
  for (let i = 0; i <= steps; i++) {
    const t = fromT + ((toT - fromT) * i) / steps;
    if (bladeMeetsLadros(swordEnds(t, true))) return true;
  }
  return false;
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

function beamHalf(kind) {
  return kind === "homing" ? CURVE_BEAM_HALF : STRAIGHT_BEAM_HALF;
}

function cellOf(col, row) {
  return [(col - OX) * CELL, (row - OY) * CELL];
}

function handLocal() {
  const [x, y] = cellOf(12, 9);
  return [x + CELL / 2, y + CELL / 2];
}

function hiltLocal() {
  return handLocal();
}

// Occupied body cells, plus the horn, the small wing, and the arm reaching the
// hilt. Sword squares are omitted on purpose.
function bodySquares() {
  const squares = [];
  for (let r = 0; r < ASTA_ROWS.length; r++) {
    const row = ASTA_ROWS[r];
    for (let c = 0; c < row.length; c++) {
      if (row[c] === ".") continue;
      squares.push(cellOf(c, r));
    }
  }
  const [hx, hy] = cellOf(8, 0);
  for (const [c, r] of [
    [0, -1],
    [1, -2],
    [1, -3],
    [2, -4],
  ]) {
    squares.push([hx + c * CELL, hy + r * CELL]);
  }
  const [wx, wy] = cellOf(1, 9);
  for (const [c, r] of [
    [0, 0],
    [-1, -1],
    [-2, -2],
    [-3, -2],
    [-2, -1],
    [-3, -3],
  ]) {
    squares.push([wx + c * CELL, wy + r * CELL]);
  }
  const [sx, sy] = handLocal();
  const [ex, ey] = hiltLocal();
  const dx = ex - sx;
  const dy = ey - sy;
  const len = Math.hypot(dx, dy) || 1;
  const n = Math.max(1, Math.round(len / (CELL * 0.8)));
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    squares.push([sx + dx * t - CELL / 2, sy + dy * t - CELL / 2]);
  }
  return squares;
}

function bodyWorld() {
  const half = (CELL * SCALE) / 2;
  return bodySquares().map(([x, y]) => {
    const a = localToWorld(x, y + CELL / 2);
    const b = localToWorld(x + CELL, y + CELL / 2);
    return { x1: a[0], y1: a[1], x2: b[0], y2: b[1], half };
  });
}

function beamReachOf(s) {
  return s.reach > 0 ? s.reach : BEAM_TAIL;
}

// Damage travels with the projectile. The drawn beam is the whole span from
// where Ladros fired to the aimed point, so it is never a short stub behind the head.
function straightHitSpan(s) {
  const c = Math.cos(s.ang);
  const sn = Math.sin(s.ang);
  const reach = beamReachOf(s);
  let tail = reach;
  if (s.ox != null && s.oy != null) {
    tail = Math.min(reach, Math.hypot(s.x - s.ox, s.y - s.oy));
  }
  return [s.x - c * tail, s.y - sn * tail, s.x, s.y];
}

function straightDrawSpan(s) {
  const c = Math.cos(s.ang);
  const sn = Math.sin(s.ang);
  const reach = beamReachOf(s);
  if (s.ox == null || s.oy == null) return straightHitSpan(s);
  const traveled = Math.hypot(s.x - s.ox, s.y - s.oy);
  if (traveled >= reach) return [s.x - c * reach, s.y - sn * reach, s.x, s.y];
  return [s.ox, s.oy, s.ox + c * reach, s.oy + sn * reach];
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
  return [straightHitSpan(s)];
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

function tone(hex, flash) {
  if (!flash) return hex;
  const n = parseInt(hex.slice(1), 16);
  const mix = (c) => Math.round(c + (255 - c) * 0.72);
  const r = mix((n >> 16) & 255);
  const g = mix((n >> 8) & 255);
  const b = mix(n & 255);
  return "#" + [r, g, b].map((c) => c.toString(16).padStart(2, "0")).join("");
}

function stamp(lx, ly, color) {
  const p0 = localToWorld(lx, ly);
  const p1 = localToWorld(lx + CELL, ly);
  const p2 = localToWorld(lx + CELL, ly + CELL);
  const p3 = localToWorld(lx, ly + CELL);
  ctx.beginPath();
  ctx.moveTo(p0[0], p0[1]);
  ctx.lineTo(p1[0], p1[1]);
  ctx.lineTo(p2[0], p2[1]);
  ctx.lineTo(p3[0], p3[1]);
  ctx.closePath();
  ctx.fillStyle = color;
  ctx.fill();
}

function paintSquares(spots, color) {
  for (const [x, y] of spots) stamp(x, y, color);
}

function drawSword(hx, hy, sx, sy, flash) {
  const dx = sx - hx;
  const dy = sy - hy;
  const len = Math.hypot(dx, dy) || 1;
  const px = -dy / len;
  const py = dx / len;
  const edge = tone("#141418", flash);
  const flat = tone("#4a4a56", flash);
  const gold = tone("#e6c15a", flash);
  const grip = tone("#6b3e22", flash);
  const n = Math.max(2, Math.round(len / (CELL * 0.55)));
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    const width = Math.max(2, 4 - Math.round(t * 2));
    const x = hx + dx * t;
    const y = hy + dy * t;
    for (let k = 0; k < width; k++) {
      const off = (k - (width - 1) / 2) * CELL;
      const rim = width > 1 && (k === 0 || k === width - 1);
      stamp(x + px * off - CELL / 2, y + py * off - CELL / 2, rim ? edge : flat);
    }
  }
  for (let k = -1; k <= 1; k++) {
    stamp(hx + px * k * CELL - CELL / 2, hy + py * k * CELL - CELL / 2, gold);
  }
  stamp(hx - (dx / len) * CELL - CELL / 2, hy - (dy / len) * CELL - CELL / 2, grip);
  stamp(hx - (dx / len) * 2 * CELL - CELL / 2, hy - (dy / len) * 2 * CELL - CELL / 2, gold);
}

function drawAsta() {
  const flash = asta.iframes > 0 && Math.sin(time * 40) > 0;
  const [wx, wy] = cellOf(1, 9);
  paintSquares(
    [
      [0, 0],
      [-1, -1],
      [-2, -2],
      [-3, -2],
      [-2, -1],
      [-3, -3],
    ].map(([c, r]) => [wx + c * CELL, wy + r * CELL]),
    tone("#1a1a22", flash),
  );
  for (let r = 0; r < ASTA_ROWS.length; r++) {
    const row = ASTA_ROWS[r];
    for (let c = 0; c < row.length; c++) {
      const ch = row[c];
      if (ch === ".") continue;
      const [x, y] = cellOf(c, r);
      stamp(x, y, tone(ASTA_COLOR[ch], flash));
    }
  }
  const [hx, hy] = cellOf(8, 0);
  paintSquares(
    [
      [0, -1],
      [1, -1],
      [1, -2],
      [2, -2],
      [2, -3],
      [3, -3],
      [3, -4],
    ].map(([c, r]) => [hx + c * CELL, hy + r * CELL]),
    tone("#1a1a22", flash),
  );
  const [ax, ay] = handLocal();
  stamp(ax - CELL / 2, ay - CELL / 2, tone("#f0b084", flash));
  if (status === "finale") {
    drawSword(ax, ay, ax + 10, ay - 170, flash);
    const [fx, fy] = cellOf(1, 13);
    paintSquares(
      [
        [0, 0],
        [-2, -2],
        [-4, -5],
        [-6, -8],
        [-5, -4],
        [-3, -1],
        [-7, -6],
      ].map(([c, r]) => [fx + c * CELL, fy + r * CELL]),
      tone("#1a1a22", flash),
    );
  } else {
    const blade = swordEnds();
    drawSword(blade.hx, blade.hy, blade.sx, blade.sy, flash);
  }
}

function drawLadrosFallen() {
  const edge = "#3a3228";
  const fill = "#16120e";
  const x = ladros.x;
  const y = ladros.y;
  ink(x, y, 1, -34, 8, 28, 18, edge, fill, 6);
  ink(x, y, 1, -34, 8, -16, 46, edge, fill, 5);
  ink(x, y, 1, 28, 18, 10, 48, edge, fill, 5);
  ink(x, y, 1, -16, 46, 18, 46, edge, fill, 5);
  ink(x, y, 1, -6, -18, 10, -22, edge, fill, 3.5);
  ink(x, y, 1, 10, -22, 8, 4, edge, fill, 3.5);
  ink(x, y, 1, 8, 4, -8, 2, edge, fill, 3.5);
  ink(x, y, 1, -8, 2, -6, -18, edge, fill, 3.5);
  ink(x, y, 1, -20, 16, -48, 34, edge, fill, 4);
  ink(x, y, 1, 14, 18, 42, 36, edge, fill, 4);
}

function drawLadros() {
  if (status === "finale") {
    drawLadrosFallen();
    return;
  }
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
  if (ladros.tele > 0) {
    ctx.beginPath();
    ctx.arc(x, y, 92, 0, Math.PI * 2);
    ctx.strokeStyle = "rgba(120, 210, 255, 0.9)";
    ctx.lineWidth = 4;
    ctx.stroke();
  }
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
      const span = straightDrawSpan(s);
      bolt(span[0], span[1], span[2], span[3], "#c46a10", "#ffd27a", STRAIGHT_WIDTH, STRAIGHT_EDGE);
    }
  }
}

function drawSparks() {
  for (const s of sparks) {
    if (s.kind === "tele") {
      const k = Math.max(0, s.life / 0.45);
      ctx.beginPath();
      ctx.arc(s.x, s.y, 26 + (1 - k) * 52, 0, Math.PI * 2);
      ctx.strokeStyle = "rgba(120, 210, 255," + (0.35 + 0.65 * k) + ")";
      ctx.lineWidth = 3;
      ctx.stroke();
      continue;
    }
    const edge = s.kind === "block" ? "#ff1a1a" : "#fff1c4";
    const fill = s.kind === "block" ? "#14080c" : "#ffd27a";
    bolt(s.x - 18, s.y - 10, s.x + 16, s.y + 8, edge, fill, 4);
    bolt(s.x, s.y - 22, s.x + 6, s.y + 16, edge, fill, 3);
  }
}

function drawArena() {
  const x0 = -arenaHalfX();
  const x1 = arenaHalfX();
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
  const scale = h / (VIEW_HALF_Y * 2);
  viewHalfX = (w / 2) / scale;
  ctx.setTransform(scale, 0, 0, scale, w / 2, h / 2);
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
    asta.kbx = 0;
    asta.kby = 0;
    asta.kbt = 0;
    ladros.kbx = 0;
    ladros.kby = 0;
    ladros.kbt = 0;
  }
  if (opts.round != null) {
    round = opts.round;
    if (round15Tele()) resetTeleCycle();
    else teleMode = "off";
  }
  if (opts.pattern) {
    pattern = opts.pattern;
    patternT = opts.pattern === "barrage" ? 3 : 4;
    volleyLeft = opts.pattern === "barrage" ? shotCounts().barrage : 0;
    volleyCd = 0;
    attackCd = 0;
  }
  if (opts.teleCd != null) teleCd = opts.teleCd;
  if (opts.aim != null) {
    asta.aim = opts.aim;
    asta.aimTarget = opts.aim;
  }
  if (opts.clearDim) ladros.dim = 0;
  if (opts.clearIframes) asta.iframes = 0;
  if (opts.clearShots) shots = [];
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
  const rates = pace();
  return {
    hearts,
    hits,
    status,
    dim: ladros.dim,
    ax: asta.x,
    ay: asta.y,
    lx: ladros.x,
    ly: ladros.y,
    avx: asta.vx,
    avy: asta.vy,
    lvx: ladros.vx,
    lvy: ladros.vy,
    swing: swingT,
    pattern,
    patternT,
    round,
    hard,
    teleCd,
    teleMode,
    teleModeT,
    teleCount,
    attackCd,
    playerMul: rates.player,
    ladrosMul: rates.ladros,
    attackMul: rates.attack,
    shotMul: rates.shot,
    knockMul: rates.knock,
    teleEvery: rates.teleEvery,
    akbt: asta.kbt,
    lkbt: ladros.kbt,
    shotSpeed: shots.length ? shots[shots.length - 1].speed : 0,
    shots: shots.length,
    homing: shots.filter((s) => s.kind === "homing").length,
    straight: shots.filter((s) => s.kind === "straight").length,
    curve: shots.reduce((n, s) => {
      if (!s.path || !s.path.length) return n;
      return Math.max(n, Math.hypot(s.x - s.path[0].x, s.y - s.path[0].y));
    }, 0),
    aim: asta.aim,
    facing: aimFacing(),
    straightCount: shotCounts().straight,
    barrageCount: shotCounts().barrage,
    beamReach: shots.reduce((n, s) => (s.kind === "straight" && s.reach ? s.reach : n), 0),
    lspeed: Math.hypot(ladros.vx, ladros.vy),
    tele: ladros.tele,
    viewHalfX,
    playHalfX: playHalfX(),
  };
}

export function snapshot() {
  const rates = pace();
  return {
    status,
    hearts,
    hits,
    round,
    hard,
    ax: asta ? asta.x : 0,
    ay: asta ? asta.y : 0,
    lx: ladros ? ladros.x : 0,
    ly: ladros ? ladros.y : 0,
    playerMul: rates.player,
    ladrosMul: rates.ladros,
    attackMul: rates.attack,
    shotMul: rates.shot,
    knockMul: rates.knock,
    teleEvery: rates.teleEvery,
    teleCd,
    attackCd,
    shots: shots ? shots.length : 0,
  };
}
