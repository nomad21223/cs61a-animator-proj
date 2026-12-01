//// Asta's first transformation, the aerial fight with Ladros, drawn in perspective.
////
//// The canvas is flat. cam projects a world point (x, y, z) onto it: a larger
//// z is farther away, so that figure is smaller. A negative thickness is a
//// pose, on screen only from its start time through its end time. Asta stays
//// on the left and Ladros on the right, and the beams cross the gap between them.

pub const source = "fn draw(shape_slider: Int) -> List(Path) {
  let horn = 18 + shape_slider * 36 / 100
  let wing = 24 + shape_slider * 70 / 100
  let w = 6 + shape_slider / 8
  list.flatten([
    forest(),
    wither(),
    rise(horn, wing, w),
    duel(horn, wing, w),
    dragon(horn, wing, w),
    meteor(horn, wing, w),
  ])
}

fn forest() -> List(Path) {
  list.flatten([
    still(Point(-480, 330), Point(480, 330), \"#4a3524\", \"#6b4a2e\", 16, 7),
    trunk(Point(-450, 330), Point(-450, -80)),
    trunk(Point(450, 330), Point(450, -20)),
    trunk(Point(-310, 330), Point(-310, 160)),
    trunk(Point(330, 330), Point(330, 140)),
    grass(Point(-380, 330)),
    grass(Point(-140, 330)),
    grass(Point(120, 330)),
    grass(Point(370, 330)),
  ])
}

fn trunk(a: Point, b: Point) -> List(Path) {
  still(a, b, \"#1a3a28\", \"#2f6b45\", 16, 7)
}

fn grass(p: Point) -> List(Path) {
  still(p, Point(p.x, p.y - 26), \"#2f6b45\", \"#2f6b45\", 4, 2)
}

fn wither() -> List(Path) {
  list.flatten([
    risen(Point(-330, 330), Point(-330, 302), \"#1a140c\", \"#1a140c\", 10, 4, 2),
    risen(Point(-278, 330), Point(-278, 294), \"#1a140c\", \"#1a140c\", 12, 4, 2),
    risen(Point(-256, 330), Point(-256, 306), \"#1a140c\", \"#1a140c\", 14, 4, 2),
  ])
}

fn rise(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    beat(-150, 90, 10, 1, 0, 170, 80, 18, -1, 2, 0, 0, 0, 0, 12),
    bolt(140, 140, 18, -360, 70, 40, 2, w),
    glide(-150, 80, 12, -90, 10, 16, 1, 1, 170, 70, 22, 190, -50, 60, -1, 1, 0, horn, wing, 12),
    bolt(160, -10, 50, -140, 30, 20, 16, w),
  ])
}

fn duel(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-90, 10, 16, -70, -50, 14, 1, 2, 190, -50, 60, 210, -90, 46, -1, 2, 0, horn, wing, 24),
    bolt(190, -70, 50, -40, -20, 18, 26, w),
    bounce(-10, -30, 20, 150, -60, 42, 30, w),
    glide(-70, -50, 14, -60, -20, 10, 1, 3, 210, -90, 46, 230, -110, 72, -1, 7, 0, horn, wing, 36),
    dark(0, -30, 12, 170, -80, 58, 38, w + 4),
    glide(-60, -20, 10, -80, -40, 12, 1, 4, 230, -110, 72, 200, -40, 40, -1, 4, 0, horn, wing, 48),
    glide(-80, -40, 12, -140, 30, 16, 1, 1, 200, -40, 40, 180, 70, 30, -1, 5, 0, horn, wing, 60),
  ])
}

fn dragon(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    heavy(150, 50, 28, -400, -60, 64, 72, w),
    heavy(150, 100, 28, -400, 20, 64, 74, w),
    maw(74),
    glide(-140, 30, 16, -160, 0, 22, -1, 1, 180, 70, 30, 200, 40, 26, -1, 2, 0, horn, wing, 72),
    bounce(-120, 20, 24, 130, 50, 28, 80, w),
  ])
}

fn meteor(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-160, 0, 22, -70, -30, 6, 1, 6, 200, 40, 26, 230, -20, 34, -1, 1, 0, horn, wing, 84),
    dark(-40, -10, 10, 200, -16, 32, 86, w + 10),
    burst(220, -8, 32, 94),
    glide(-70, -30, 6, -150, 90, 8, 1, 0, 230, -20, 34, 170, 80, 16, -1, 0, 1, horn / 2, wing / 3, 96),
    beat(-150, 90, 8, 1, 0, 170, 80, 16, -1, 0, 1, horn / 2, wing / 3, 108, 140),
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
  case i >= 2 {
    True -> []
    False -> {
      let ax = ax0 + { ax1 - ax0 } * i
      let ay = ay0 + { ay1 - ay0 } * i
      let az = az0 + { az1 - az0 } * i
      let lx = lx0 + { lx1 - lx0 } * i
      let ly = ly0 + { ly1 - ly0 } * i
      let lz = lz0 + { lz1 - lz0 } * i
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
    True -> []
    False -> {
      let ax = ax0
      let ay = ay0
      let az = az0
      let bx = ax1
      let by = ay1
      let bz = az1
      ink(cam(ax, ay, az, 0, 0), cam(bx, by, bz, 0, 0), \"#ff2d2d\", \"#1a0a10\", t0, t0 + 8, 6, 2)
    }
  }
}

fn cam(x: Int, y: Int, z: Int, dx: Int, dy: Int) -> Point {
  let depth = 70 + z
  Point({ x + dx } * 160 / depth, { y + dy } * 160 / depth)
}

fn thick(z: Int, w: Int) -> Int {
  let t = w * 160 / { 70 + z }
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
