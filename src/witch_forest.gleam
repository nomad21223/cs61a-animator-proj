//// Asta's first transformation, the aerial fight with Ladros.
////
//// The canvas keeps an ordinary line after it finishes drawing. A negative
//// thickness is the exception: that line is on screen only from its start time
//// through its end time. Each pose of the two fighters is a bundle of those
//// lines, so the old position disappears when the next one begins and the
//// figures move. shape_slider lengthens the horn and the wing and thickens
//// the beams. The speed slider plays the same sequence.

pub const source = "fn draw(shape_slider: Int) -> List(Path) {
  let horn = 16 + shape_slider * 28 / 100
  let wing = 28 + shape_slider * 90 / 100
  let w = 5 + shape_slider / 8
  list.flatten([
    forest(),
    wither(),
    rise(horn, wing, w),
    chase(horn, wing, w),
    duel(horn, wing, w),
    dragon(horn, wing, w),
    meteor(horn, wing, w),
    landing(),
  ])
}

fn forest() -> List(Path) {
  list.flatten([
    still(Point(-480, 330), Point(480, 330), \"#4a3524\", \"#6b4a2e\", 16, 7),
    trunk(Point(-450, 330), Point(-450, -120)),
    trunk(Point(450, 330), Point(450, -60)),
    trunk(Point(-300, 330), Point(-300, 180)),
    trunk(Point(320, 330), Point(320, 150)),
    grass(Point(-380, 330)),
    grass(Point(-120, 330)),
    grass(Point(140, 330)),
    grass(Point(380, 330)),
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
    risen(Point(-250, 330), Point(-250, 302), \"#1a140c\", \"#1a140c\", 10, 4, 2),
    risen(Point(-228, 330), Point(-228, 294), \"#1a140c\", \"#1a140c\", 12, 4, 2),
    risen(Point(-206, 330), Point(-206, 306), \"#1a140c\", \"#1a140c\", 14, 4, 2),
  ])
}

fn rise(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    beat(-280, 260, 1, 0, 220, 250, -1, 2, 0, 0, 0, 0, 10),
    shot(128, 200, -340, 120, 0, w),
    beat(-280, 250, 1, 0, 230, 240, -1, 2, 0, horn / 2, wing / 3, 10, 20),
    shot(138, 170, -360, 60, 10, w),
    glide(-280, 250, -160, 40, 1, 1, 230, 240, 50, -120, -1, 1, 0, horn, wing, 20),
    shot(156, 222, -200, 80, 22, w),
  ])
}

fn chase(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-160, 40, -40, -150, 1, 1, 50, -120, -150, -270, -1, 1, 0, horn, wing, 32),
    shot(-80, -150, -10, -20, 34, w),
    glide(-40, -150, 110, -240, 1, 1, -150, -270, 180, -200, 1, 1, 0, horn, wing, 44),
    shot(20, -240, 150, -150, 48, w),
    glide(110, -240, 40, -130, -1, 2, 180, -200, 20, -120, -1, 2, 0, horn, wing, 56),
    shot(100, -186, 50, -140, 56, w),
    bounce(48, -136, 160, -190, 62, w),
    glide(40, -130, 220, -170, 1, 1, 20, -120, 300, -80, 1, 1, 0, horn, wing, 68),
    shot(210, -96, 70, -150, 72, w),
  ])
}

fn duel(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(220, -170, 250, -130, 1, 3, 300, -80, 360, -230, -1, 7, 0, horn, wing, 80),
    black_ray(270, -150, 340, -50, 80, w + 2),
    glide(250, -130, 340, -210, 1, 2, 360, -230, 330, -190, -1, 5, 0, horn, wing, 92),
    glide(340, -210, 310, -160, 1, 4, 330, -190, 300, -150, -1, 4, 0, horn, wing, 104),
    glide(310, -160, 150, 30, -1, 1, 300, -150, 40, 120, -1, 5, 0, horn, wing, 116),
  ])
}

fn dragon(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(150, 30, -40, 100, -1, 1, 40, 120, -20, 140, -1, 2, 0, horn, wing, 128),
    heavy(-30, 80, -470, -90, 128, w),
    heavy(-30, 125, -470, 10, 130, w),
    heavy(-30, 170, -470, 110, 132, w),
    maw(130),
    glide(-40, 100, -300, 20, -1, 2, -20, 140, -80, 110, -1, 2, 0, horn, wing, 140),
    bounce(-180, 40, -40, 130, 144, w),
  ])
}

fn meteor(horn: Int, wing: Int, w: Int) -> List(Path) {
  list.flatten([
    glide(-300, 20, 200, -40, 1, 6, -80, 110, 220, -80, 1, 1, 0, horn, wing, 152),
    black_ray(-280, 10, 210, -46, 152, w + 10),
    glide(200, -40, 230, -60, 1, 6, 220, -80, 250, -20, -1, 5, 0, horn, wing, 164),
    burst(226, -46, 168),
    glide(230, -60, 150, 30, 1, 1, 250, -20, 180, 210, -1, 5, 1, horn / 2, wing / 3, 176),
  ])
}

fn landing() -> List(Path) {
  list.flatten([
    glide(150, 30, 10, 260, 1, 0, 180, 210, 210, 270, -1, 0, 1, 0, 0, 188),
    beat(10, 260, 1, 0, 210, 270, -1, 0, 1, 0, 0, 200, 220),
  ])
}

fn beat(
  ax: Int,
  ay: Int,
  ad: Int,
  ap: Int,
  lx: Int,
  ly: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  list.append(
    asta(ax, ay, ad, horn, wing, ap, t0, t1),
    ladros(lx, ly, ld, lp, tone, t0, t1),
  )
}

fn glide(
  ax0: Int,
  ay0: Int,
  ax1: Int,
  ay1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lx1: Int,
  ly1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t: Int,
) -> List(Path) {
  samples(ax0, ay0, ax1, ay1, ad, ap, lx0, ly0, lx1, ly1, ld, lp, tone, horn, wing, t, 0)
}

fn samples(
  ax0: Int,
  ay0: Int,
  ax1: Int,
  ay1: Int,
  ad: Int,
  ap: Int,
  lx0: Int,
  ly0: Int,
  lx1: Int,
  ly1: Int,
  ld: Int,
  lp: Int,
  tone: Int,
  horn: Int,
  wing: Int,
  t: Int,
  i: Int,
) -> List(Path) {
  case i >= 4 {
    True -> []
    False -> {
      let ax = ax0 + { ax1 - ax0 } * i / 3
      let ay = ay0 + { ay1 - ay0 } * i / 3
      let lx = lx0 + { lx1 - lx0 } * i / 3
      let ly = ly0 + { ly1 - ly0 } * i / 3
      let t0 = t + i * 3
      list.append(
        list.flatten([
          beat(ax, ay, ad, ap, lx, ly, ld, lp, tone, horn, wing, t0, t0 + 3),
          trail(ax0, ay0, ax1, ay1, i, t0),
        ]),
        samples(ax0, ay0, ax1, ay1, ad, ap, lx0, ly0, lx1, ly1, ld, lp, tone, horn, wing, t, i + 1),
      )
    }
  }
}

fn trail(ax0: Int, ay0: Int, ax1: Int, ay1: Int, i: Int, t0: Int) -> List(Path) {
  case i >= 3 {
    True -> []
    False -> {
      let ax = ax0 + { ax1 - ax0 } * i / 3
      let ay = ay0 + { ay1 - ay0 } * i / 3
      let bx = ax0 + { ax1 - ax0 } * { i + 1 } / 3
      let by = ay0 + { ay1 - ay0 } * { i + 1 } / 3
      ink(Point(ax, ay), Point(bx, by), \"#ff2d2d\", \"#1a0a10\", t0, t0 + 8, 6, 2)
    }
  }
}

fn asta(
  x: Int,
  y: Int,
  dir: Int,
  horn: Int,
  wing: Int,
  pose: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  let lean = lean_of(pose)
  let hx = x + dir * lean
  let fx = x - dir * lean
  list.flatten([
    limb(Point(hx, y - 78), Point(hx, y - 50), t0, t1),
    limb(Point(hx - 14, y - 64), Point(hx + 14, y - 64), t0, t1),
    limb(Point(hx, y - 78), Point(hx - dir * 16, y - 96), t0, t1),
    limb(Point(hx, y - 78), Point(hx + dir * 4, y - 102), t0, t1),
    limb(Point(hx, y - 76), Point(hx + dir * 22, y - 86), t0, t1),
    horn_of(hx, y, dir, horn, t0, t1),
    eye_of(hx, y, dir, horn, t0, t1),
    limb(Point(hx, y - 50), Point(fx, y + 10), t0, t1),
    limb(Point(fx, y + 10), Point(fx - dir * 18, y + 64), t0, t1),
    limb(Point(fx, y + 10), Point(fx + dir * 16, y + 62), t0, t1),
    wing_of(hx, y, dir, wing, t0, t1),
    offhand(hx, y, dir, pose, t0, t1),
    main_sword(hx, y, dir, pose, t0, t1),
  ])
}

fn lean_of(pose: Int) -> Int {
  case pose == 6 {
    True -> 36
    False -> case pose == 1 {
      True -> 16
      False -> 0
    }
  }
}

fn horn_of(hx: Int, y: Int, dir: Int, horn: Int, t0: Int, t1: Int) -> List(Path) {
  case horn > 0 {
    True -> limb(Point(hx + dir * 8, y - 68), Point(hx + dir * { 8 + horn }, y - 68 - horn), t0, t1)
    False -> []
  }
}

fn eye_of(hx: Int, y: Int, dir: Int, horn: Int, t0: Int, t1: Int) -> List(Path) {
  case horn > 8 {
    True -> [Path(ColorLine(Point(hx + dir * 2, y - 58), Point(hx + dir * 14, y - 58), \"#ff2d2d\"), t0, t1, 0 - 4)]
    False -> []
  }
}

fn wing_of(hx: Int, y: Int, dir: Int, wing: Int, t0: Int, t1: Int) -> List(Path) {
  case wing > 0 {
    True -> list.flatten([
      limb(Point(hx - dir * 6, y - 24), Point(hx - dir * { 18 + wing }, y - 16 - wing / 2), t0, t1),
      limb(Point(hx - dir * 6, y - 24), Point(hx - dir * { 14 + wing * 2 / 3 }, y + 18), t0, t1),
    ])
    False -> []
  }
}

fn offhand(hx: Int, y: Int, dir: Int, pose: Int, t0: Int, t1: Int) -> List(Path) {
  case pose == 3 {
    True -> list.flatten([
      sleeve(Point(hx, y - 34), Point(hx + dir * 26, y - 8), t0, t1),
      blade_at(hx + dir * 26, y - 8, dir, t0, t1),
    ])
    False -> limb(Point(hx, y - 36), Point(hx - dir * 34, y - 4), t0, t1)
  }
}

fn main_sword(hx: Int, y: Int, dir: Int, pose: Int, t0: Int, t1: Int) -> List(Path) {
  case pose == 3 {
    True -> sleeve(Point(hx, y - 28), Point(hx + dir * 50, y - 4), t0, t1)
    False -> {
      let hand = sword_hand(hx, y, dir, pose)
      list.flatten([
        sleeve(Point(hx, y - 28), hand, t0, t1),
        blade_at(hand.x, hand.y, dir, t0, t1),
      ])
    }
  }
}

fn sword_hand(hx: Int, y: Int, dir: Int, pose: Int) -> Point {
  case pose == 6 {
    True -> Point(hx + dir * 100, y - 4)
    False -> case pose == 2 {
      True -> Point(hx + dir * 60, y + 32)
      False -> case pose == 4 {
        True -> Point(hx + dir * 28, y - 58)
        False -> Point(hx + dir * 56, y - 12)
      }
    }
  }
}

fn blade_at(x: Int, y: Int, dir: Int, t0: Int, t1: Int) -> List(Path) {
  ink(Point(x, y), Point(x + dir * 44, y - 16), \"#ff2d2d\", \"#14080c\", t0, t1, 12, 5)
}

fn limb(a: Point, b: Point, t0: Int, t1: Int) -> List(Path) {
  ink(a, b, \"#ff2d2d\", \"#14080c\", t0, t1, 9, 4)
}

fn sleeve(a: Point, b: Point, t0: Int, t1: Int) -> List(Path) {
  ink(a, b, \"#ff2d2d\", \"#0c0608\", t0, t1, 16, 8)
}

fn ladros(
  x: Int,
  y: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  let lean = case pose == 1 {
    True -> 14
    False -> case pose == 5 {
      True -> 22
      False -> 0
    }
  }
  let hx = x + dir * lean
  let fx = x - dir * lean
  let hand = ladros_hand(hx, y, dir, pose)
  list.flatten([
    plate(Point(hx - 36, y - 30), Point(hx + 36, y - 30), tone, t0, t1),
    plate(Point(hx - 36, y - 30), Point(hx - 30, y + 22), tone, t0, t1),
    plate(Point(hx + 36, y - 30), Point(hx + 30, y + 22), tone, t0, t1),
    plate(Point(hx - 30, y + 22), Point(hx + 30, y + 22), tone, t0, t1),
    plate(Point(hx, y - 72), Point(hx, y - 40), tone, t0, t1),
    plate(Point(hx, y - 40), Point(hx, y - 30), tone, t0, t1),
    stones(hx, y, tone, t0, t1),
    ladros_legs(fx, y, dir, pose, tone, t0, t1),
    plate(Point(hx + dir * 16, y - 16), hand, tone, t0, t1),
    plate(Point(hx - dir * 16, y - 12), Point(hx - dir * 48, y + 8), tone, t0, t1),
    jets(x, y, dir, pose, tone, t0, t1),
  ])
}

fn ladros_hand(hx: Int, y: Int, dir: Int, pose: Int) -> Point {
  case pose == 2 {
    True -> Point(hx + dir * 96, y - 6)
    False -> case pose == 5 {
      True -> Point(hx + dir * 18, y - 72)
      False -> case pose == 7 {
        True -> Point(hx - dir * 8, y - 90)
        False -> case pose == 4 {
          True -> Point(hx + dir * 34, y - 62)
          False -> Point(hx + dir * 76, y - 16)
        }
      }
    }
  }
}

fn ladros_legs(
  fx: Int,
  y: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  case pose == 5 {
    True -> list.flatten([
      plate(Point(fx - 12, y + 18), Point(fx - 40, y - 36), tone, t0, t1),
      plate(Point(fx + 12, y + 18), Point(fx + 44, y - 20), tone, t0, t1),
    ])
    False -> list.flatten([
      plate(Point(fx - 16, y + 22), Point(fx - 24 - dir * 8, y + 80), tone, t0, t1),
      plate(Point(fx + 14, y + 22), Point(fx + 22 + dir * 8, y + 78), tone, t0, t1),
    ])
  }
}

fn jets(
  x: Int,
  y: Int,
  dir: Int,
  pose: Int,
  tone: Int,
  t0: Int,
  t1: Int,
) -> List(Path) {
  case pose == 1 || pose == 2 {
    True -> case tone == 0 {
      True -> list.flatten([
        ink(Point(x - dir * 8, y + 72), Point(x - dir * 40, y + 118), \"#e07010\", \"#ffd27a\", t0, t1, 8, 3),
        ink(Point(x + dir * 10, y + 70), Point(x + dir * 6, y + 116), \"#c46a10\", \"#ffe7a8\", t0, t1, 7, 3),
      ])
      False -> []
    }
    False -> []
  }
}

fn stones(hx: Int, y: Int, tone: Int, t0: Int, t1: Int) -> List(Path) {
  case tone == 0 {
    True -> list.flatten([
      ink(Point(hx - 10, y - 74), Point(hx - 10, y - 62), \"#fff1c4\", \"#f0a030\", t0, t1, 5, 3),
      ink(Point(hx + 8, y - 76), Point(hx + 8, y - 64), \"#fff1c4\", \"#f0a030\", t0, t1, 5, 3),
    ])
    False -> list.flatten([
      ink(Point(hx - 16, y - 80), Point(hx - 4, y - 66), \"#5c4a32\", \"#2a241c\", t0, t1, 4, 2),
      ink(Point(hx + 2, y - 82), Point(hx + 16, y - 66), \"#5c4a32\", \"#2a241c\", t0, t1, 4, 2),
    ])
  }
}

fn plate(a: Point, b: Point, tone: Int, t0: Int, t1: Int) -> List(Path) {
  case tone == 0 {
    True -> ink(a, b, \"#f0a030\", \"#ffe6b0\", t0, t1, 14, 6)
    False -> ink(a, b, \"#5c4a32\", \"#1c1610\", t0, t1, 12, 5)
  }
}

fn shot(x0: Int, y0: Int, x1: Int, y1: Int, t: Int, w: Int) -> List(Path) {
  ray(x0, y0, x1, y1, \"#ffd27a\", \"#c46a10\", t, 5, w, 16)
}

fn heavy(x0: Int, y0: Int, x1: Int, y1: Int, t: Int, w: Int) -> List(Path) {
  ray(x0, y0, x1, y1, \"#ffe7a8\", \"#e07010\", t, 6, w + 8, 12)
}

fn black_ray(x0: Int, y0: Int, x1: Int, y1: Int, t: Int, w: Int) -> List(Path) {
  ray(x0, y0, x1, y1, \"#14080c\", \"#ff1a1a\", t, 6, w, 22)
}

fn bounce(x: Int, y: Int, bx: Int, by: Int, t: Int, w: Int) -> List(Path) {
  list.flatten([
    shot(x, y, bx, by, t, w),
    ink(Point(x, y), Point(x - 34, y - 52), \"#c46a10\", \"#ffd27a\", t, t + 10, 5, 2),
    ink(Point(x, y), Point(x + 30, y + 46), \"#c46a10\", \"#ffd27a\", t + 2, t + 12, 5, 2),
  ])
}

fn burst(x: Int, y: Int, t: Int) -> List(Path) {
  list.flatten([
    ink(Point(x, y), Point(x + 56, y - 42), \"#fff1c4\", \"#ffd27a\", t, t + 14, 6, 3),
    ink(Point(x, y), Point(x + 64, y + 36), \"#ffe7a8\", \"#e07010\", t, t + 14, 6, 3),
    ink(Point(x, y), Point(x - 46, y + 18), \"#ffd27a\", \"#c46a10\", t + 2, t + 14, 5, 2),
    ink(Point(x, y), Point(x - 18, y - 54), \"#fff1c4\", \"#f0a030\", t + 2, t + 14, 5, 2),
  ])
}

fn maw(t: Int) -> List(Path) {
  list.flatten([
    ink(Point(-400, -60), Point(-490, -160), \"#e07010\", \"#ffe7a8\", t, t + 14, 14, 6),
    ink(Point(-400, 80), Point(-490, 180), \"#e07010\", \"#ffe7a8\", t, t + 14, 14, 6),
    ink(Point(-430, -120), Point(-430, 140), \"#c46a10\", \"#ffd27a\", t, t + 14, 10, 4),
  ])
}

fn ray(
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
) -> List(Path) {
  pieces(x0, y0, x1, y1, fill, edge, t, n, w, life, 0)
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
        ink(Point(ax, ay), Point(bx, by), edge, fill, t0, t0 + life, w + 5, w),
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
