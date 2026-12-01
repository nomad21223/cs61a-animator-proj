//// Asta's first transformation, the aerial fight with Ladros, drawn in perspective.
////
//// The canvas is flat. cam projects a world point (x, y, z) onto it: a larger
//// z is farther away, so that figure is smaller and sits higher on the ground
//// plane. The first five seconds are ground only, under the title card. Five
//// poses fill each three-second move. In the sky Asta and Ladros swap sides and
//// swap back. The last shot is the cut through Ladros and the held pose: wing
//// high, sword out, Ladros small behind him over the trees.

pub const source =
  "fn draw(shape_slider: Int) -> List(Path) {
  let horn = 18 + shape_slider * 36 / 100
  let wing = 24 + shape_slider * 70 / 100
  let w = 6 + shape_slider / 8
  list.flatten([
    floor(),
    rise(horn, wing, w),
    chase(horn, wing, w),
    sky(horn, wing, w),
    clash(horn, wing, w),
    dragon(horn, wing, w),
    finish(horn, wing, w),
  ])
}

fn floor() -> List(Path) {
  list.flatten([
    rail(10),
    rail(36),
    rail(70),
    rail(110),
    still(cam(-280, 210, 10, 0, 0), cam(-90, 210, 110, 0, 0), \"#3a2a1c\", \"#5a4030\", 4, 2),
    still(cam(280, 210, 10, 0, 0), cam(90, 210, 110, 0, 0), \"#3a2a1c\", \"#5a4030\", 4, 2),
  ])
}

fn rail(z: Int) -> List(Path) {
  still(cam(-280, 210, z, 0, 0), cam(280, 210, z, 0, 0), \"#4a3524\", \"#6b4a2e\", 5, 2)
}

fn rise(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    beat(-120, 136, 12, 1, 0, 210, 114, 78, -1, 2, 0, 0, 0, 50, 66),
    beat(-120, 130, 12, 1, 0, 210, 96, 82, -1, 2, 0, horn / 2, wing / 3, 66, 82),
    bolt(180, 40, 80, -160, 70, 24, 58, w),
    glide(-120, 130, 12, -80, 20, 16, 1, 1, 210, 96, 82, 196, -40, 90, -1, 1, 0, horn, wing, 82),
    bolt(190, -10, 70, -140, 10, 22, 90, w),
  ])
}

fn chase(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-80, -170, 52, -90, 24, 10, 1, 6, 190, 70, 34, 180, 96, 28, -1, 2, 0, horn, wing, 112),
    bolt(150, 110, 30, -20, -80, 40, 120, w),
    glide(-90, 24, 10, -100, 128, 14, 1, 4, 180, 40, 28, 150, 140, 34, -1, 5, 0, horn, wing, 142),
    glide(-100, 128, 14, -92, 124, 14, 1, 2, 150, -30, 36, 230, -90, 64, 1, 1, 0, horn, wing, 172),
    glide(-92, 124, 14, -96, 100, 16, 1, 1, 230, -90, 64, 170, -10, 32, -1, 1, 0, horn, wing, 202),
  ])
}

fn clash(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-96, 90, 16, -155, 16, 22, 1, 5, 156, -16, 30, 110, 48, 22, -1, 2, 0, horn, wing, 382),
    bolt(90, 30, 22, -160, 40, 20, 390, w),
    glide(-155, 16, 22, -130, -48, 12, 1, 1, 120, 20, 24, 200, -70, 42, -1, 2, 0, horn, wing, 412),
  ])
}

fn dragon(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    heavy(190, -40, 40, -360, 20, 70, 442, w),
    heavy(190, -10, 40, -360, 70, 70, 446, w),
    maw(446),
    glide(-130, -48, 12, -150, -8, 18, 1, 1, 200, -70, 42, 230, -24, 56, -1, 2, 0, horn, wing, 442),
    glide(-150, -8, 18, -58, -16, 8, 1, 6, 230, -24, 56, 220, 4, 48, -1, 2, 0, horn, wing, 472),
  ])
}

fn finish(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-58, -16, 8, -36, 16, 6, 1, 2, 210, 8, 44, 176, 36, 34, -1, 5, 0, horn, wing, 502),
    dark(-20, 0, 10, 160, 20, 32, 508, w + 8),
    burst(170, 30, 34, 518),
    glide(-36, 16, 6, 8, -24, 10, 1, 8, 176, 36, 34, 168, -70, 64, -1, 7, 1, horn, wing, 532),
    cleave(550),
    poster(horn, wing, 562, 640),
  ])
}

fn cleave(t: Int) -> List(Path) {
  ray(24, -10, 14, 188, -62, 60, \"#ff1a1a\", \"#14080c\", t, t + 16, 16)
}

fn poster(horn: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  list.flatten([
    hill(t0, t1),
    ladros(168, -96, 78, -1, 7, 1, t0, t1),
    gold(168, -96, 78, -36, -20, -92, -78, 1, t0, t1, 6),
    ink(cam(168, -96, 78, -44, -6), cam(168, -96, 78, 52, 18), \"#ff1a1a\", \"#14080c\", t0, t1, 12, 7),
    hero(horn, wing, t0, t1),
  ])
}

fn hill(t0: Int, t1: Int) -> List(Path) {
  list.flatten([
    ink(cam(-190, 150, 18, 0, 0), cam(150, 70, 78, 0, 0), \"#145228\", \"#1f7a3a\", t0, t1, 5, 2),
    ink(cam(-150, 190, 12, 0, 0), cam(210, 100, 64, 0, 0), \"#0e3d1c\", \"#186b32\", t0, t1, 5, 2),
    ink(cam(-80, 210, 8, 0, 0), cam(250, 130, 52, 0, 0), \"#145228\", \"#228844\", t0, t1, 4, 2),
  ])
}

fn hero(horn: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  let x = 0 - 78
  let y = 22
  let z = 6
  list.flatten([
    red(x, y, z, -64, -86, -36, -76, t0, t1, 4),
    red(x, y, z, -36, -76, -32, -50, t0, t1, 4),
    red(x, y, z, -32, -50, -66, -56, t0, t1, 4),
    red(x, y, z, -66, -56, -64, -86, t0, t1, 4),
    red(x, y, z, -48, -68, -38, -66, t0, t1, 3),
    red(x, y, z, -46, -82, 0 - 72 - horn / 4, 0 - 118 - horn / 3, t0, t1, 5),
    red(x, y, z, 0 - 72 - horn / 4, 0 - 118 - horn / 3, 0 - 40 - horn / 5, 0 - 150 - horn / 2, t0, t1, 5),
    red(x, y, z, -38, -48, 10, 6, t0, t1, 7),
    red(x, y, z, -24, -34, 22, -6, t0, t1, 4),
    red(x, y, z, 6, 4, 30, 38, t0, t1, 5),
    red(x, y, z, 30, 38, 16, 82, t0, t1, 5),
    red(x, y, z, 10, 14, -6, 50, t0, t1, 5),
    red(x, y, z, -6, 50, -22, 88, t0, t1, 5),
    red(x, y, z, -20, -26, -60, 8, t0, t1, 5),
    red(x, y, z, -60, 8, -90, 38, t0, t1, 4),
    red(x, y, z, -90, 38, -102, 28, t0, t1, 3),
    red(x, y, z, -90, 38, -104, 46, t0, t1, 3),
    red(x, y, z, 2, -6, 40, 16, t0, t1, 6),
    red(x, y, z, 40, 16, 62, 28, t0, t1, 5),
    blade(x, y, z, 1, 62, 22, 200, 86, t0, t1),
    sweep(x, y, z, wing, t0, t1),
  ])
}

fn sweep(x: Int, y: Int, z: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  let span = 96 + wing / 3
  let tip = 0 - 150 - wing / 4
  list.flatten([
    red(x, y, z, -12, -18, 0 - span / 2, tip / 2, t0, t1, 5),
    red(x, y, z, 0 - span / 2, tip / 2, 0 - span, tip, t0, t1, 5),
    red(x, y, z, 0 - span, tip, 0 - span + 18, -20, t0, t1, 4),
    red(x, y, z, 0 - span + 18, -20, -6, 14, t0, t1, 4),
  ])
}

fn beat(
  ax: Int,
  ay: Int,
  az: Int,
  ad: Int,
  ap: Int,
  lx: Int,
  ly: Int,
  lz: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  case az > lz {
    True -> list.append(asta(ax, ay, az, ad, horn, wing, ap, t0, t1), ladros(lx, ly, lz, ld, lp, tone, t0, t1))
    False -> list.append(ladros(lx, ly, lz, ld, lp, tone, t0, t1), asta(ax, ay, az, ad, horn, wing, ap, t0, t1))
  }
}

fn glide(
  ax0: Int,
  ay0: Int,
  az0: Int,
  ax1: Int,
  ay1: Int,
  az1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lz0: Int,
  lx1: Int,
  ly1: Int,
  lz1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t: Int,
) -> List(Path) {
  samples(ax0, ay0, az0, ax1, ay1, az1, ad, ap, lx0, ly0, lz0, lx1, ly1, lz1, ld, lp, tone, horn, wing, t, 0)
}

fn samples(
  ax0: Int,
  ay0: Int,
  az0: Int,
  ax1: Int,
  ay1: Int,
  az1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lz0: Int,
  lx1: Int,
  ly1: Int,
  lz1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t: Int,
  i: Int,
) -> List(Path) {
  case i >= 5 {
    True -> []
    False -> {
      let ax = ax0 + { ax1 - ax0 } * i / 4
      let ay = ay0 + { ay1 - ay0 } * i / 4
      let az = az0 + { az1 - az0 } * i / 4
      let lx = lx0 + { lx1 - lx0 } * i / 4
      let ly = ly0 + { ly1 - ly0 } * i / 4
      let lz = lz0 + { lz1 - lz0 } * i / 4
      let t0 = t + i * 6
      list.append(
        list.flatten([
          beat(ax, ay, az, ad, ap, lx, ly, lz, ld, lp, tone, horn, wing, t0, t0 + 6),
          trail(ax0, ay0, az0, ax1, ay1, az1, i, t0),
        ]),
        samples(ax0, ay0, az0, ax1, ay1, az1, ad, ap, lx0, ly0, lz0, lx1, ly1, lz1, ld, lp, tone, horn, wing, t, i + 1),
      )
    }
  }
}

fn trail(
  ax0: Int,
  ay0: Int,
  az0: Int,
  ax1: Int,
  ay1: Int,
  az1: Int,
  i: Int,
  t0: Int,
) -> List(Path) {
  case i >= 1 {
    True -> {
      let p = i - 1
      let ax = ax0 + { ax1 - ax0 } * p / 4
      let ay = ay0 + { ay1 - ay0 } * p / 4
      let az = az0 + { az1 - az0 } * p / 4
      let bx = ax0 + { ax1 - ax0 } * i / 4
      let by = ay0 + { ay1 - ay0 } * i / 4
      let bz = az0 + { az1 - az0 } * i / 4
      ink(cam(ax, ay, az, 0, 0), cam(bx, by, bz, 0, 0), \"#ff2d2d\", \"#1a0a10\", t0, t0 + 5, 5, 2)
    }
    False -> []
  }
}

fn sky(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    duel(-96, 100, 16, -100, -80, 38, 1, 6, 170, -10, 32, 178, -70, 46, -1, 2, 0, horn, wing, w, 232),
    glide(-100, -80, 38, 8, -40, 30, 1, 1, 178, -70, 46, 198, -36, 40, 1, 1, 0, horn, wing, 262),
    pass_by(horn, wing),
    glide(168, -70, 34, 146, -74, 33, -1, 4, -78, -48, 40, -52, -52, 38, 1, 5, 0, horn, wing, 322),
    swap_back(horn, wing),
  ])
}

fn pass_by(horn: Int, wing: Int) -> List(Path) {
  list.flatten([
    posed(8, -40, 30, 1, 1, 198, -36, 40, 1, 1, horn, wing, 292),
    posed(20, -62, 40, 1, 1, 206, -16, 48, 1, 1, horn, wing, 298),
    posed(150, -160, 80, -1, 4, -60, -20, 150, 1, 5, horn, wing, 304),
    posed(176, -72, 36, -1, 4, -90, -42, 42, 1, 5, horn, wing, 310),
    posed(168, -70, 34, -1, 4, -78, -48, 40, 1, 5, horn, wing, 316),
  ])
}

fn swap_back(horn: Int, wing: Int) -> List(Path) {
  list.flatten([
    posed(146, -74, 33, -1, 4, -52, -52, 38, 1, 5, horn, wing, 352),
    posed(-50, -145, 75, 1, 4, 170, -20, 140, -1, 5, horn, wing, 358),
    posed(-36, -36, 26, 1, 4, 162, -26, 36, -1, 5, horn, wing, 364),
    posed(-70, -4, 20, 1, 5, 158, -18, 32, -1, 2, horn, wing, 370),
    posed(-96, 90, 16, 1, 5, 156, -16, 30, -1, 2, horn, wing, 376),
  ])
}

fn posed(
  ax: Int,
  ay: Int,
  az: Int,
  ad: Int,
  ap: Int,
  lx: Int,
  ly: Int,
  lz: Int,
  ld: Int,
  lp: Int,
  horn: Int,
  wing: Int,
  t0: Int,
) -> List(Path) {
  beat(ax, ay, az, ad, ap, lx, ly, lz, ld, lp, 0, horn, wing, t0, t0 + 6)
}

fn duel(
  ax0: Int,
  ay0: Int,
  az0: Int,
  ax1: Int,
  ay1: Int,
  az1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lz0: Int,
  lx1: Int,
  ly1: Int,
  lz1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  w: Int,
  t: Int,
) -> List(Path) {
  duel_at(ax0, ay0, az0, ax1, ay1, az1, ad, ap, lx0, ly0, lz0, lx1, ly1, lz1, ld, lp, tone, horn, wing, w, t, 0)
}

fn duel_at(
  ax0: Int,
  ay0: Int,
  az0: Int,
  ax1: Int,
  ay1: Int,
  az1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lz0: Int,
  lx1: Int,
  ly1: Int,
  lz1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  w: Int,
  t: Int,
  i: Int,
) -> List(Path) {
  case i >= 5 {
    True -> []
    False -> {
      let ax = ax0 + { ax1 - ax0 } * i / 4
      let ay = ay0 + { ay1 - ay0 } * i / 4
      let az = az0 + { az1 - az0 } * i / 4
      let lx = lx0 + { lx1 - lx0 } * i / 4
      let ly = ly0 + { ly1 - ly0 } * i / 4
      let lz = lz0 + { lz1 - lz0 } * i / 4
      let t0 = t + i * 6
      let hx = lx + ld * 108
      let tx = ax + ad * 120
      list.append(
        list.flatten([
          beat(ax, ay, az, ad, ap, lx, ly, lz, ld, lp, tone, horn, wing, t0, t0 + 6),
          trail(ax0, ay0, az0, ax1, ay1, az1, i, t0),
          sever(hx, ly - 8, lz, tx, ay - 16, az, i, t0, t0 + 6, w + 10),
        ]),
        duel_at(ax0, ay0, az0, ax1, ay1, az1, ad, ap, lx0, ly0, lz0, lx1, ly1, lz1, ld, lp, tone, horn, wing, w, t, i + 1),
      )
    }
  }
}

fn sever(
  hx: Int,
  hy: Int,
  hz: Int,
  tx: Int,
  ty: Int,
  tz: Int,
  k: Int,
  t0: Int,
  t1: Int,
  w: Int,
) -> List(Path) {
  let s = 4 - k
  let mx = hx + { tx - hx } * s / 4
  let my = hy + { ty - hy } * s / 4
  let mz = hz + { tz - hz } * s / 4
  list.flatten([
    case s > 0 {
      True -> ray(hx, hy, hz, mx, my, mz, \"#c46a10\", \"#ffd27a\", t0, t1, w)
      False -> []
    },
    case k > 0 {
      True -> ray(mx, my, mz, tx, ty, tz, \"#ff1a1a\", \"#14080c\", t0, t1, w)
      False -> []
    },
  ])
}

fn ray(
  x0: Int,
  y0: Int,
  z0: Int,
  x1: Int,
  y1: Int,
  z1: Int,
  edge: String,
  fill: String,
  t0: Int,
  t1: Int,
  w: Int,
) -> List(Path) {
  let ww = thick({ z0 + z1 } / 2, w)
  ink(cam(x0, y0, z0, 0, 0), cam(x1, y1, z1, 0, 0), edge, fill, t0, t1, ww + 8, ww)
}

fn cam(x: Int, y: Int, z: Int, dx: Int, dy: Int) -> Point {
  let depth = 62 + z
  Point({ x + dx } * 160 / depth, { y + dy } * 160 / depth)
}

fn thick(z: Int, w: Int) -> Int {
  let t = w * 160 / { 62 + z }
  case t < 2 {
    True -> 2
    False -> t
  }
}

fn asta(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  horn: Int,
  wing: Int,
  pose: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  list.flatten([
    red(x, y, z, 0 - dir * 10, -78, dir * 10, -78, t0, t1, 4),
    red(x, y, z, dir * 10, -78, dir * 8, -52, t0, t1, 4),
    red(x, y, z, dir * 8, -52, 0 - dir * 10, -54, t0, t1, 4),
    red(x, y, z, 0 - dir * 10, -54, 0 - dir * 10, -78, t0, t1, 4),
    horn_of(x, y, z, dir, horn, t0, t1),
    eye_of(x, y, z, dir, horn, t0, t1),
    red(x, y, z, 0, -52, 0, 6, t0, t1, 7),
    red(x, y, z, 0 - dir * 14, -36, dir * 16, -22, t0, t1, 4),
    red(x, y, z, 0 - dir * 8, -16, 0 - dir * 22, 34, t0, t1, 4),
    red(x, y, z, dir * 4, -12, dir * 14, 40, t0, t1, 4),
    red(x, y, z, 0, 6, 0 - dir * 16, 36, t0, t1, 5),
    red(x, y, z, 0 - dir * 16, 36, 0 - dir * 22, 74, t0, t1, 5),
    red(x, y, z, 0, 6, dir * 14, 40, t0, t1, 5),
    red(x, y, z, dir * 14, 40, dir * 18, 72, t0, t1, 5),
    case pose == 8 {
      True -> crest(x, y, z, dir, wing, t0, t1)
      False -> wing_of(x, y, z, dir, wing, t0, t1)
    },
    red(x, y, z, 0, -34, 0 - dir * 30, -4, t0, t1, 6),
    sword_of(x, y, z, dir, pose, t0, t1),
  ])
}

fn horn_of(x: Int, y: Int, z: Int, dir: Int, horn: Int, t0: Int, t1: Int) -> List(Path) {
  case horn > 0 {
    True -> list.flatten([
      red(x, y, z, dir * 8, -70, dir * { 22 + horn / 2 }, -96 - horn / 2, t0, t1, 5),
      red(x, y, z, dir * { 22 + horn / 2 }, -96 - horn / 2, dir * { 10 + horn / 3 }, -118 - horn, t0, t1, 5),
    ])
    False -> []
  }
}

fn eye_of(x: Int, y: Int, z: Int, dir: Int, horn: Int, t0: Int, t1: Int) -> List(Path) {
  case horn > 8 {
    True -> {
      let a = cam(x, y, z, dir * 2, -62)
      let b = cam(x, y, z, dir * 12, -62)
      [Path(ColorLine(a, b, \"#ff2d2d\"), t0, t1, 0 - thick(z, 4))]
    }
    False -> []
  }
}

fn wing_of(x: Int, y: Int, z: Int, dir: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  case wing > 0 {
    True -> {
      let span = 62 + wing / 4
      let tip = 0 - 58 - wing / 6
      list.flatten([
        red(x, y, z, 0 - dir * 6, -12, 0 - dir * span, tip, t0, t1, 4),
        red(x, y, z, 0 - dir * span, tip, 0 - dir * { span - 6 }, 22, t0, t1, 3),
        red(x, y, z, 0 - dir * { span - 6 }, 22, 0 - dir * 8, 6, t0, t1, 3),
      ])
    }
    False -> []
  }
}

fn sword_of(x: Int, y: Int, z: Int, dir: Int, pose: Int, t0: Int, t1: Int) -> List(Path) {
  case pose == 8 {
    True -> list.flatten([
      red(x, y, z, 0, -20, dir * 36, 8, t0, t1, 6),
      blade(x, y, z, dir, 36, 6, 150, 52, t0, t1),
    ])
    False -> case pose == 6 {
    True -> list.flatten([
      red(x, y, z, 0, -28, dir * 72, -8, t0, t1, 5),
      wedge(x, y, z, dir, 72, -8, 128, -20, t0, t1),
    ])
    False -> case pose == 2 {
      True -> list.flatten([
        red(x, y, z, 0, -30, dir * 34, 18, t0, t1, 5),
        wedge(x, y, z, dir, 34, 18, 76, 46, t0, t1),
      ])
      False -> case pose == 3 {
        True -> list.flatten([
          red(x, y, z, 0, -30, dir * 50, -4, t0, t1, 5),
          red(x, y, z, dir * 6, -36, dir * 26, -12, t0, t1, 4),
          wedge(x, y, z, dir, 26, -12, 58, -30, t0, t1),
        ])
        False -> case pose == 4 {
          True -> list.flatten([
            red(x, y, z, 0, -30, dir * 20, -52, t0, t1, 5),
            wedge(x, y, z, dir, 20, -52, 36, -82, t0, t1),
          ])
          False -> list.flatten([
            red(x, y, z, 0, -30, dir * 44, -16, t0, t1, 5),
            wedge(x, y, z, dir, 44, -16, 84, -38, t0, t1),
          ])
        }
      }
    }
  }
  }
}

fn crest(x: Int, y: Int, z: Int, dir: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  case wing > 0 {
    True -> {
      let span = 78 + wing / 4
      let tip = 0 - 100 - wing / 5
      list.flatten([
        red(x, y, z, 0 - dir * 8, -16, 0 - dir * { span / 2 }, tip / 2, t0, t1, 4),
        red(x, y, z, 0 - dir * { span / 2 }, tip / 2, 0 - dir * span, tip, t0, t1, 4),
        red(x, y, z, 0 - dir * span, tip, 0 - dir * { span - 10 }, -8, t0, t1, 3),
        red(x, y, z, 0 - dir * { span - 10 }, -8, 0 - dir * 6, 10, t0, t1, 3),
      ])
    }
    False -> []
  }
}

fn blade(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  hx: Int,
  hy: Int,
  tx: Int,
  ty: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  list.flatten([
    red(x, y, z, dir * hx, hy - 16, dir * hx, hy + 18, t0, t1, 6),
    red(x, y, z, dir * hx, hy - 12, dir * tx, ty - 10, t0, t1, 8),
    red(x, y, z, dir * hx, hy + 14, dir * tx, ty + 22, t0, t1, 8),
    red(x, y, z, dir * tx, ty - 10, dir * tx, ty + 22, t0, t1, 6),
  ])
}

fn wedge(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  hx: Int,
  hy: Int,
  tx: Int,
  ty: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  list.flatten([
    red(x, y, z, dir * hx, hy - 8, dir * hx, hy + 8, t0, t1, 4),
    red(x, y, z, dir * hx, hy - 6, dir * tx, ty - 5, t0, t1, 5),
    red(x, y, z, dir * hx, hy + 6, dir * tx, ty + 12, t0, t1, 5),
    red(x, y, z, dir * tx, ty - 5, dir * tx, ty + 12, t0, t1, 3),
  ])
}

fn red(
  x: Int,
  y: Int,
  z: Int,
  dx1: Int,
  dy1: Int,
  dx2: Int,
  dy2: Int,
  t0: Int,
  t1: Int,
  w: Int,
) -> List(Path) {
  ink(cam(x, y, z, dx1, dy1), cam(x, y, z, dx2, dy2), \"#ff2d2d\", \"#12080c\", t0, t1, thick(z, w + 5), thick(z, w))
}

fn ladros(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  list.flatten([
    gold(x, y, z, -58, -40, 58, -40, tone, t0, t1, 8),
    gold(x, y, z, -58, -40, -48, 28, tone, t0, t1, 8),
    gold(x, y, z, 58, -40, 48, 28, tone, t0, t1, 8),
    gold(x, y, z, -48, 28, 48, 28, tone, t0, t1, 8),
    gold(x, y, z, -20, -8, 22, 16, tone, t0, t1, 4),
    gold(x, y, z, 22, -8, -20, 16, tone, t0, t1, 4),
    gold(x, y, z, -58, -40, -74, -66, tone, t0, t1, 5),
    gold(x, y, z, 58, -40, 76, -58, tone, t0, t1, 5),
    gold(x, y, z, -16, -92, 16, -92, tone, t0, t1, 4),
    gold(x, y, z, 16, -92, 14, -58, tone, t0, t1, 4),
    gold(x, y, z, 14, -58, -16, -60, tone, t0, t1, 4),
    gold(x, y, z, -16, -60, -16, -92, tone, t0, t1, 4),
    gold(x, y, z, 0, -58, 0, -40, tone, t0, t1, 5),
    stones(x, y, z, tone, t0, t1),
    gold(x, y, z, -18, 28, -28, 62, tone, t0, t1, 7),
    gold(x, y, z, -28, 62, -34, 96, tone, t0, t1, 7),
    gold(x, y, z, 16, 28, 26, 64, tone, t0, t1, 7),
    gold(x, y, z, 26, 64, 30, 94, tone, t0, t1, 7),
    ladros_arm(x, y, z, dir, pose, tone, t0, t1),
    gold(x, y, z, 0 - dir * 20, -16, 0 - dir * 52, 10, tone, t0, t1, 7),
    jets(x, y, z, dir, pose, tone, t0, t1),
  ])
}

fn ladros_arm(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  case pose == 2 {
    True -> gold(x, y, z, dir * 20, -18, dir * 108, -8, tone, t0, t1, 8)
    False -> case pose == 5 {
      True -> gold(x, y, z, dir * 16, -16, dir * 24, -78, tone, t0, t1, 8)
      False -> case pose == 7 {
        True -> gold(x, y, z, dir * 16, -16, 0 - dir * 10, -96, tone, t0, t1, 8)
        False -> case pose == 4 {
          True -> gold(x, y, z, dir * 18, -16, dir * 40, -70, tone, t0, t1, 8)
          False -> gold(x, y, z, dir * 18, -16, dir * 86, -20, tone, t0, t1, 8)
        }
      }
    }
  }
}

fn stones(x: Int, y: Int, z: Int, tone: Int, t0: Int, t1: Int) -> List(Path) {
  case tone == 0 {
    True -> list.flatten([
      gold(x, y, z, -12, -84, -12, -70, 0, t0, t1, 4),
      gold(x, y, z, 10, -86, 10, -72, 0, t0, t1, 4),
    ])
    False -> list.flatten([
      gold(x, y, z, -18, -88, -4, -70, 1, t0, t1, 3),
      gold(x, y, z, 2, -90, 16, -72, 1, t0, t1, 3),
    ])
  }
}

fn jets(
  x: Int,
  y: Int,
  z: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  case pose == 1 {
    True -> case tone == 0 {
      True -> list.flatten([
        gold(x, y, z, 0 - dir * 8, 90, 0 - dir * 36, 132, 0, t0, t1, 5),
        gold(x, y, z, dir * 12, 88, dir * 8, 128, 0, t0, t1, 4),
      ])
      False -> []
    }
    False -> []
  }
}

fn gold(
  x: Int,
  y: Int,
  z: Int,
  dx1: Int,
  dy1: Int,
  dx2: Int,
  dy2: Int,
  tone: Int,
  t0: Int,
  t1: Int,
  w: Int,
) -> List(Path) {
  case tone == 0 {
    True -> ink(cam(x, y, z, dx1, dy1), cam(x, y, z, dx2, dy2), \"#f0a030\", \"#ffe6b0\", t0, t1, thick(z, w + 6), thick(z, w))
    False -> ink(cam(x, y, z, dx1, dy1), cam(x, y, z, dx2, dy2), \"#5c4a32\", \"#1c1610\", t0, t1, thick(z, w + 4), thick(z, w))
  }
}

fn bolt(x0: Int, y0: Int, z0: Int, x1: Int, y1: Int, z1: Int, t: Int, w: Int) -> List(Path) {
  beam(x0, y0, z0, x1, y1, z1, \"#ffd27a\", \"#c46a10\", t, 5, w, 16)
}

fn heavy(x0: Int, y0: Int, z0: Int, x1: Int, y1: Int, z1: Int, t: Int, w: Int) -> List(Path) {
  beam(x0, y0, z0, x1, y1, z1, \"#ffe7a8\", \"#e07010\", t, 6, w + 8, 12)
}

fn dark(x0: Int, y0: Int, z0: Int, x1: Int, y1: Int, z1: Int, t: Int, w: Int) -> List(Path) {
  beam(x0, y0, z0, x1, y1, z1, \"#14080c\", \"#ff1a1a\", t, 6, w, 12)
}

fn bounce(
  x0: Int,
  y0: Int,
  z0: Int,
  x1: Int,
  y1: Int,
  z1: Int,
  t: Int,
  w: Int,
) -> List(Path) {
  list.flatten([
    bolt(x0, y0, z0, x1, y1, z1, t, w),
    ink(cam(x0, y0, z0, 0, 0), cam(x0, y0, z0, -30, -40), \"#c46a10\", \"#ffd27a\", t, t + 10, 5, 2),
    ink(cam(x0, y0, z0, 0, 0), cam(x0, y0, z0, 24, 36), \"#c46a10\", \"#ffd27a\", t + 2, t + 12, 5, 2),
  ])
}

fn burst(x: Int, y: Int, z: Int, t: Int) -> List(Path) {
  list.flatten([
    ink(cam(x, y, z, 0, 0), cam(x, y, z, 50, -36), \"#fff1c4\", \"#ffd27a\", t, t + 14, 6, 3),
    ink(cam(x, y, z, 0, 0), cam(x, y, z, 58, 30), \"#ffe7a8\", \"#e07010\", t, t + 14, 6, 3),
    ink(cam(x, y, z, 0, 0), cam(x, y, z, -40, 16), \"#ffd27a\", \"#c46a10\", t + 2, t + 14, 5, 2),
    ink(cam(x, y, z, 0, 0), cam(x, y, z, -16, -48), \"#fff1c4\", \"#f0a030\", t + 2, t + 14, 5, 2),
  ])
}

fn maw(t: Int) -> List(Path) {
  list.flatten([
    ink(cam(-400, -40, 70, 0, 0), cam(-470, -130, 90, 0, 0), \"#e07010\", \"#ffe7a8\", t, t + 14, 12, 5),
    ink(cam(-400, 70, 70, 0, 0), cam(-470, 160, 90, 0, 0), \"#e07010\", \"#ffe7a8\", t, t + 14, 12, 5),
    ink(cam(-420, -90, 78, 0, 0), cam(-420, 120, 78, 0, 0), \"#c46a10\", \"#ffd27a\", t, t + 14, 8, 3),
  ])
}

fn beam(
  x0: Int,
  y0: Int,
  z0: Int,
  x1: Int,
  y1: Int,
  z1: Int,
  fill: String,
  edge: String,
  t: Int,
  n: Int,
  w: Int,
  life: Int,
) -> List(Path) {
  let a = cam(x0, y0, z0, 0, 0)
  let b = cam(x1, y1, z1, 0, 0)
  let ww = thick({ z0 + z1 } / 2, w)
  pieces(a.x, a.y, b.x, b.y, fill, edge, t, n, ww, life, 0)
}

fn pieces(
  x0: Int,
  y0: Int,
  x1: Int,
  y1: Int,
  fill: String,
  edge: String,
  t: Int,
  n: Int,
  w: Int,
  life: Int,
  i: Int,
) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let ax = x0 + { x1 - x0 } * i / n
      let ay = y0 + { y1 - y0 } * i / n
      let bx = x0 + { x1 - x0 } * { i + 1 } / n
      let by = y0 + { y1 - y0 } * { i + 1 } / n
      let t0 = t + i * 2
      list.append(
        ink(Point(ax, ay), Point(bx, by), edge, fill, t0, t0 + life, w + 4, w),
        pieces(x0, y0, x1, y1, fill, edge, t, n, w, life, i + 1),
      )
    }
  }
}

fn ink(
  a: Point,
  b: Point,
  outline: String,
  fill: String,
  t0: Int,
  t1: Int,
  ow: Int,
  iw: Int,
) -> List(Path) {
  [
    Path(ColorLine(a, b, outline), t0, t1, 0 - ow),
    Path(ColorLine(a, b, fill), t0, t1, 0 - iw),
  ]
}

fn still(
  a: Point,
  b: Point,
  outline: String,
  fill: String,
  ow: Int,
  iw: Int,
) -> List(Path) {
  [
    Path(ColorLine(a, b, outline), 0, 0, ow),
    Path(ColorLine(a, b, fill), 0, 0, iw),
  ]
}

fn risen(
  a: Point,
  b: Point,
  outline: String,
  fill: String,
  t: Int,
  ow: Int,
  iw: Int,
) -> List(Path) {
  [
    Path(ColorLine(a, b, outline), t, t, ow),
    Path(ColorLine(a, b, fill), t, t, iw),
  ]
}
"
