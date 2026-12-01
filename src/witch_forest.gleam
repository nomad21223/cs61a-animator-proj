//// Asta's first transformation, the aerial fight with Ladros, drawn in perspective.
////
//// The canvas is flat. cam projects a world point (x, y, z) onto it: a larger
//// z is farther away, so that figure is smaller and sits higher on the ground
//// plane. Five poses fill each three-second move, and the whole fight runs
//// past thirty seconds. Asta stays on the left and Ladros on the right.

pub const source = "fn draw(shape_slider: Int) -> List(Path) {
  let horn = 18 + shape_slider * 36 / 100
  let wing = 24 + shape_slider * 70 / 100
  let w = 6 + shape_slider / 8
  list.flatten([
    floor(),
    rise(horn, wing, w),
    chase(horn, wing, w),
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
    beat(-120, 136, 12, 1, 0, 210, 114, 78, -1, 2, 0, 0, 0, 0, 16),
    beat(-120, 130, 12, 1, 0, 210, 96, 82, -1, 2, 0, horn / 2, wing / 3, 16, 32),
    bolt(180, 40, 80, -160, 70, 24, 8, w),
    glide(-120, 130, 12, -80, 20, 16, 1, 1, 210, 96, 82, 220, -40, 90, -1, 1, 0, horn, wing, 32),
    bolt(190, -10, 70, -140, 10, 22, 40, w),
  ])
}

fn chase(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-80, -170, 52, -90, 24, 10, 1, 6, 190, 70, 34, 180, 96, 28, -1, 2, 0, horn, wing, 62),
    bolt(150, 110, 30, -20, -80, 40, 70, w),
    glide(-90, 24, 10, -100, 128, 14, 1, 4, 180, 40, 28, 150, 140, 34, -1, 5, 0, horn, wing, 92),
    glide(-100, 128, 14, -92, 124, 14, 1, 2, 150, -30, 36, 230, -90, 64, -1, 1, 0, horn, wing, 122),
    glide(-92, 124, 14, -96, 100, 16, 1, 1, 230, -90, 64, 170, -10, 32, -1, 1, 0, horn, wing, 152),
  ])
}

fn clash(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-96, 90, 16, -155, 16, 22, 1, 5, 156, -16, 30, 110, 48, 22, -1, 2, 0, horn, wing, 182),
    bolt(90, 30, 22, -160, 40, 20, 190, w),
    glide(-155, 16, 22, -130, -48, 12, 1, 1, 120, 20, 24, 200, -70, 42, -1, 2, 0, horn, wing, 212),
  ])
}

fn dragon(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    heavy(190, -40, 40, -360, 20, 70, 242, w),
    heavy(190, -10, 40, -360, 70, 70, 246, w),
    maw(246),
    glide(-130, -48, 12, -150, -8, 18, 1, 1, 200, -70, 42, 230, -24, 56, -1, 2, 0, horn, wing, 242),
    glide(-150, -8, 18, -58, -16, 8, 1, 6, 230, -24, 56, 220, 4, 48, -1, 2, 0, horn, wing, 272),
  ])
}

fn finish(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-58, -16, 8, -36, 16, 6, 1, 2, 210, 8, 44, 176, 36, 34, -1, 5, 0, horn, wing, 302),
    dark(-20, 0, 10, 160, 20, 32, 308, w + 8),
    burst(170, 30, 34, 318),
    glide(-36, 16, 6, -115, 136, 14, 1, 0, 176, 36, 34, 190, 114, 44, -1, 0, 1, horn, wing, 332),
    beat(-115, 136, 14, 1, 0, 190, 114, 44, -1, 0, 1, horn, wing, 362, 420),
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
    red(x, y, z, 0 - dir * 12, -66, dir * 12, -66, t0, t1, 3),
    red(x, y, z, 0, -76, 0 - dir * 20, -66, t0, t1, 4),
    red(x, y, z, 0 - dir * 6, -72, 0 - dir * 26, -58, t0, t1, 3),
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
    wing_of(x, y, z, dir, wing, t0, t1),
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
      let span = 62 + wing / 3
      list.flatten([
        red(x, y, z, 0 - dir * 8, -18, 0 - dir * span, -46, t0, t1, 4),
        red(x, y, z, 0 - dir * span, -46, 0 - dir * { span - 16 }, 28, t0, t1, 3),
        red(x, y, z, 0 - dir * { span - 16 }, 28, 0 - dir * 8, -18, t0, t1, 3),
      ])
    }
    False -> []
  }
}

fn sword_of(x: Int, y: Int, z: Int, dir: Int, pose: Int, t0: Int, t1: Int) -> List(Path) {
  case pose == 6 {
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
