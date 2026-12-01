//// Asta's first transformation, against Ladros in the Witches' Forest.
////
//// Two line sprites face each other on the dark canvas. Asta is black with a
//// red outline; Ladros is gold-orange. Beams grow from each of them, meet in
//// the middle, and Asta's black beams cut through. shape_slider spreads the
//// horn, the wing, and the black sleeve, and thickens the beams.

pub const source = "fn draw(shape_slider: Int) -> List(Path) {
  let w = 5 + shape_slider / 10
  list.flatten([
    forest(),
    ladros(),
    asta(shape_slider),
    volley(w),
    answer(shape_slider, w),
  ])
}

fn forest() -> List(Path) {
  list.flatten([
    edge(Point(-470, 300), Point(470, 300), \"#4a3524\", \"#6b4a2e\", 0, 0, 14, 6),
    trunk(Point(-430, 300), Point(-430, -60)),
    trunk(Point(430, 300), Point(430, -100)),
    grass(Point(-400, 300), \"#2f6b45\"),
    grass(Point(-80, 300), \"#2f6b45\"),
    grass(Point(80, 300), \"#2f6b45\"),
    grass(Point(360, 300), \"#2f6b45\"),
  ])
}

fn trunk(a: Point, b: Point) -> List(Path) {
  edge(a, b, \"#1a3a28\", \"#2f6b45\", 0, 0, 16, 7)
}

fn grass(p: Point, color: String) -> List(Path) {
  edge(p, Point(p.x, p.y - 28), color, color, 0, 0, 4, 2)
}

fn asta(s: Int) -> List(Path) {
  list.flatten([
    limb(Point(-300, 16), Point(-236, 16)),
    limb(Point(-300, 16), Point(-300, 72)),
    limb(Point(-236, 16), Point(-236, 72)),
    limb(Point(-300, 72), Point(-236, 72)),
    limb(Point(-268, 72), Point(-268, 168)),
    limb(Point(-268, 168), Point(-312, 300)),
    limb(Point(-268, 168), Point(-224, 300)),
    limb(Point(-268, 104), Point(-352, 156)),
    limb(Point(-268, 100), Point(-168, 52)),
    horn(s),
    wing(s),
    sleeve(s),
    eye(s),
    wither(s),
  ])
}

fn horn(s: Int) -> List(Path) {
  case s > 0 {
    True -> limb(Point(-244, 14), Point(-244 + s, 14 - s))
    False -> []
  }
}

fn wing(s: Int) -> List(Path) {
  case s > 0 {
    True ->
      list.flatten([
        limb(Point(-312, 96), Point(-312 - s * 3 / 2, 96 - s)),
        limb(Point(-312, 96), Point(-332 - s, 48)),
      ])
    False -> []
  }
}

fn sleeve(s: Int) -> List(Path) {
  case s > 0 {
    True -> limb(Point(-268, 112), Point(-180 + s / 8, 78))
    False -> []
  }
}

fn eye(s: Int) -> List(Path) {
  case s > 40 {
    True -> [Path(ColorLine(Point(-262, 40), Point(-248, 40), \"#ff2d2d\"), 0, 0, 5)]
    False -> []
  }
}

fn wither(s: Int) -> List(Path) {
  case s > 20 {
    True ->
      list.flatten([
        edge(Point(-200, 300), Point(-200, 278), \"#1a140c\", \"#1a140c\", 0, 0, 4, 2),
        edge(Point(-176, 300), Point(-176, 270), \"#1a140c\", \"#1a140c\", 0, 0, 4, 2),
        edge(Point(-154, 300), Point(-154, 282), \"#1a140c\", \"#1a140c\", 0, 0, 4, 2),
      ])
    False -> []
  }
}

fn ladros() -> List(Path) {
  list.flatten([
    bulk(Point(200, -70), Point(310, -70)),
    bulk(Point(200, -70), Point(200, 16)),
    bulk(Point(310, -70), Point(310, 16)),
    bulk(Point(200, 16), Point(310, 16)),
    bulk(Point(255, 16), Point(255, 168)),
    bulk(Point(255, 168), Point(180, 320)),
    bulk(Point(255, 168), Point(340, 320)),
    bulk(Point(255, 64), Point(130, 28)),
    bulk(Point(255, 78), Point(350, 130)),
  ])
}

fn volley(w: Int) -> List(Path) {
  list.flatten([
    beam(Point(130, 28), Point(-20, -36), \"#ffd27a\", \"#c46a10\", 10, 24, w),
    beam(Point(130, 28), Point(8, 56), \"#ffd27a\", \"#c46a10\", 16, 30, w),
    beam(Point(130, 28), Point(-36, 108), \"#ffd27a\", \"#c46a10\", 22, 36, w),
    beam(Point(130, 28), Point(-8, 16), \"#ffe7a8\", \"#e07010\", 28, 48, w + 10),
  ])
}

fn answer(s: Int, w: Int) -> List(Path) {
  let bw = w + s / 20
  list.flatten([
    beam(Point(-168, 52), Point(70, -16), \"#1a0a10\", \"#ff2d2d\", 32, 48, bw),
    beam(Point(-168, 52), Point(78, 78), \"#1a0a10\", \"#ff2d2d\", 36, 52, bw),
    beam(Point(-168, 52), Point(240, 36), \"#0c0608\", \"#ff1a1a\", 52, 74, bw + 8),
    scrap(Point(36, -24), Point(78, -68), 42),
    scrap(Point(24, 64), Point(74, 112), 44),
    scrap(Point(-4, 12), Point(48, -16), 46),
  ])
}

fn scrap(a: Point, b: Point, t: Int) -> List(Path) {
  beam(a, b, \"#ffd27a\", \"#c46a10\", t, t + 6, 3)
}

fn limb(a: Point, b: Point) -> List(Path) {
  edge(a, b, \"#ff2d2d\", \"#14080c\", 0, 0, 10, 4)
}

fn bulk(a: Point, b: Point) -> List(Path) {
  edge(a, b, \"#f0a030\", \"#ffe6b0\", 0, 0, 14, 6)
}

fn beam(
  a: Point,
  b: Point,
  fill: String,
  edge_color: String,
  t0: Int,
  t1: Int,
  w: Int,
) -> List(Path) {
  edge(a, b, edge_color, fill, t0, t1, w + 5, w)
}

fn edge(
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
    Path(ColorLine(a, b, outline), t0, t1, ow),
    Path(ColorLine(a, b, fill), t0, t1, iw),
  ]
}
"
