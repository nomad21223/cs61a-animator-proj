//// Santa in a sleigh, pulled by two reindeer, then the whole group flies away.
////
//// The canvas has no separate move command. A path with negative thickness is
//// a pose: it is drawn complete while the clock is between its start and end,
//// then removed, which is how a figure changes position. The sleigh, Santa,
//// and reindeer are drawn that way. Each stroke appears in order and stays up
//// until the picture is finished. The next poses are the same outlines shifted
//// up and to the right, one step at a time, until they have left the canvas.
//// The moon and stars use ordinary thickness, so they stay behind.

pub const source =
  "fn draw(shape_slider: Int) -> List(Path) {
  let reach = 28 + shape_slider * 6 / 10
  list.flatten([
    sky(),
    build(reach),
    away(reach, 1),
  ])
}

fn sky() -> List(Path) {
  list.flatten([
    moon(),
    star(-430, -400),
    star(-250, -430),
    star(40, -410),
    star(240, -440),
    star(420, -380),
    star(-460, -240),
    star(450, -250),
    star(-20, -450),
    star(300, -230),
  ])
}

fn moon() -> List(Path) {
  [
    Path(ColorLine(Point(-90, -358), Point(-122, -342), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-122, -342), Point(-138, -310), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-138, -310), Point(-122, -278), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-122, -278), Point(-90, -262), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-90, -262), Point(-74, -280), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-74, -280), Point(-66, -310), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-66, -310), Point(-74, -340), \"#f6e7b2\"), 0, 0, 3),
    Path(ColorLine(Point(-74, -340), Point(-90, -358), \"#f6e7b2\"), 0, 0, 3),
  ]
}

fn star(x: Int, y: Int) -> List(Path) {
  [
    Path(ColorLine(Point(x - 8, y), Point(x + 8, y), \"#f7f4ff\"), 0, 0, 2),
    Path(ColorLine(Point(x, y - 8), Point(x, y + 8), \"#f7f4ff\"), 0, 0, 2),
    Path(ColorLine(Point(x - 6, y - 6), Point(x + 6, y + 6), \"#f7f4ff\"), 0, 0, 2),
    Path(ColorLine(Point(x - 6, y + 6), Point(x + 6, y - 6), \"#f7f4ff\"), 0, 0, 2),
  ]
}

fn build(reach: Int) -> List(Path) {
  list.flatten([
    sleigh(0, 20, 0, 96, 3),
    santa(0, 20, 16, 96, 3),
    harness(0, 20, 36, 96, 3),
    deer(60, 36, 0, reach, 0, 0, 20, 46, 96, 3),
    deer(250, -24, 1, reach, 1, 0, 20, 62, 96, 3),
  ])
}

fn away(reach: Int, i: Int) -> List(Path) {
  case i > 44 {
    True -> []
    False -> {
      let t = 95 + i
      let bob = case { i % 2 } == 0 {
        True -> 0
        False -> 0 - 6
      }
      list.append(
        crew(i * 22, bob - i * 16, reach, t, t + 1),
        away(reach, i + 1),
      )
    }
  }
}

fn crew(dx: Int, dy: Int, reach: Int, t0: Int, t1: Int) -> List(Path) {
  let dy = dy + 20
  list.flatten([
    sleigh(dx, dy, t0, t1, 1),
    santa(dx, dy, t0, t1, 1),
    harness(dx, dy, t0, t1, 1),
    deer(60, 36, 0, reach, 0, dx, dy, t0, t1, 1),
    deer(250, -24, 1, reach, 1, dx, dy, t0, t1, 1),
  ])
}

fn hop(pen: Int) -> Int {
  case pen <= 1 {
    True -> 0
    False -> 4
  }
}

fn sleigh(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let step = hop(pen)
  list.flatten([
    runner(dx, dy, t0, t1, pen),
    basket(dx, dy, t0 + step, t1, pen),
    scroll(dx, dy, t0 + step * 2, t1, pen),
  ])
}

fn runner(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let ink = \"#d5dbe8\"
  list.flatten([
    stroke(-350, 155, -300, 168, dx, dy, ink, 5, t0, t1, pen),
    stroke(-300, 168, -20, 158, dx, dy, ink, 5, t0, t1, pen),
    stroke(-20, 158, 30, 130, dx, dy, ink, 5, t0, t1, pen),
    stroke(30, 130, 48, 100, dx, dy, ink, 5, t0, t1, pen),
    stroke(48, 100, 28, 86, dx, dy, ink, 5, t0, t1, pen),
    stroke(28, 86, 8, 108, dx, dy, ink, 5, t0, t1, pen),
    stroke(-350, 155, -372, 136, dx, dy, ink, 5, t0, t1, pen),
    stroke(-372, 136, -348, 122, dx, dy, ink, 5, t0, t1, pen),
    stroke(-310, 125, -318, 162, dx, dy, ink, 3, t0, t1, pen),
    stroke(-20, 114, 0, 152, dx, dy, ink, 3, t0, t1, pen),
  ])
}

fn basket(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let gold = \"#f0c84a\"
  list.flatten([
    stroke(-310, 72, -30, 62, dx, dy, gold, 5, t0, t1, pen),
    stroke(-330, 125, -10, 112, dx, dy, gold, 5, t0, t1, pen),
    stroke(-330, 125, -310, 72, dx, dy, gold, 5, t0, t1, pen),
    stroke(-10, 112, -30, 62, dx, dy, gold, 5, t0, t1, pen),
    stroke(-260, 78, -270, 120, dx, dy, gold, 3, t0, t1, pen),
    stroke(-170, 72, -160, 116, dx, dy, gold, 3, t0, t1, pen),
    stroke(-90, 68, -70, 112, dx, dy, gold, 3, t0, t1, pen),
    stroke(-78, 86, -24, 80, dx, dy, gold, 4, t0, t1, pen),
    stroke(-24, 80, -16, 112, dx, dy, gold, 4, t0, t1, pen),
    stroke(-16, 112, -70, 118, dx, dy, gold, 4, t0, t1, pen),
    stroke(-70, 118, -78, 86, dx, dy, gold, 4, t0, t1, pen),
    stroke(-50, 78, -42, 116, dx, dy, \"#ff3b3b\", 3, t0, t1, pen),
    stroke(-78, 100, -16, 94, dx, dy, \"#ff3b3b\", 3, t0, t1, pen),
  ])
}

fn scroll(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let gold = \"#f0c84a\"
  list.flatten([
    stroke(-310, 72, -370, 10, dx, dy, gold, 5, t0, t1, pen),
    stroke(-370, 10, -300, 18, dx, dy, gold, 5, t0, t1, pen),
    stroke(-300, 18, -280, 72, dx, dy, gold, 5, t0, t1, pen),
    sack(dx, dy, t0, t1, pen),
    bell(18, 118, dx, dy, t0, t1, pen),
  ])
}

fn sack(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let tan = \"#d08a45\"
  list.flatten([
    stroke(-336, 78, -352, 48, dx, dy, tan, 4, t0, t1, pen),
    stroke(-352, 48, -318, 34, dx, dy, tan, 4, t0, t1, pen),
    stroke(-318, 34, -286, 52, dx, dy, tan, 4, t0, t1, pen),
    stroke(-286, 52, -300, 96, dx, dy, tan, 4, t0, t1, pen),
    stroke(-300, 96, -336, 78, dx, dy, tan, 4, t0, t1, pen),
    stroke(-338, 50, -320, 40, dx, dy, \"#f0c84a\", 3, t0, t1, pen),
  ])
}

fn santa(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let step = hop(pen)
  list.flatten([
    coat(dx, dy, t0, t1, pen),
    beard(dx, dy, t0 + step, t1, pen),
    hat(dx, dy, t0 + step * 2, t1, pen),
    arms(dx, dy, t0 + step * 3, t1, pen),
  ])
}

fn coat(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let red = \"#ff3b3b\"
  let fur = \"#fff6ea\"
  list.flatten([
    stroke(-290, 28, -310, 100, dx, dy, red, 5, t0, t1, pen),
    stroke(-310, 100, -80, 92, dx, dy, red, 5, t0, t1, pen),
    stroke(-80, 92, -100, 22, dx, dy, red, 5, t0, t1, pen),
    stroke(-100, 22, -290, 28, dx, dy, red, 5, t0, t1, pen),
    stroke(-314, 104, -74, 94, dx, dy, fur, 7, t0, t1, pen),
    stroke(-286, 30, -106, 24, dx, dy, fur, 6, t0, t1, pen),
    stroke(-304, 64, -90, 60, dx, dy, \"#f0c84a\", 6, t0, t1, pen),
    stroke(-210, 52, -188, 52, dx, dy, fur, 3, t0, t1, pen),
    stroke(-188, 52, -188, 74, dx, dy, fur, 3, t0, t1, pen),
    stroke(-188, 74, -210, 74, dx, dy, fur, 3, t0, t1, pen),
    stroke(-210, 74, -210, 52, dx, dy, fur, 3, t0, t1, pen),
    stroke(-240, 96, -226, 124, dx, dy, fur, 5, t0, t1, pen),
    stroke(-226, 124, -184, 120, dx, dy, fur, 5, t0, t1, pen),
    stroke(-184, 120, -198, 94, dx, dy, fur, 5, t0, t1, pen),
    stroke(-186, 96, -158, 126, dx, dy, fur, 5, t0, t1, pen),
    stroke(-158, 126, -116, 116, dx, dy, fur, 5, t0, t1, pen),
    stroke(-116, 116, -138, 92, dx, dy, fur, 5, t0, t1, pen),
  ])
}

fn beard(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let fur = \"#fff6ea\"
  let skin = \"#f3c7a1\"
  list.flatten([
    stroke(-262, 2, -228, -4, dx, dy, skin, 4, t0, t1, pen),
    stroke(-228, -4, -172, 2, dx, dy, skin, 4, t0, t1, pen),
    stroke(-172, 2, -152, 18, dx, dy, skin, 4, t0, t1, pen),
    stroke(-152, 18, -164, 34, dx, dy, skin, 4, t0, t1, pen),
    stroke(-164, 34, -214, 40, dx, dy, skin, 4, t0, t1, pen),
    stroke(-214, 40, -260, 26, dx, dy, skin, 4, t0, t1, pen),
    stroke(-260, 26, -262, 2, dx, dy, skin, 4, t0, t1, pen),
    stroke(-202, 10, -188, 10, dx, dy, \"#fffaf2\", 3, t0, t1, pen),
    stroke(-168, 24, -142, 20, dx, dy, fur, 4, t0, t1, pen),
    stroke(-255, 24, -286, 52, dx, dy, fur, 5, t0, t1, pen),
    stroke(-286, 52, -248, 84, dx, dy, fur, 5, t0, t1, pen),
    stroke(-248, 84, -176, 94, dx, dy, fur, 5, t0, t1, pen),
    stroke(-176, 94, -112, 66, dx, dy, fur, 5, t0, t1, pen),
    stroke(-112, 66, -136, 22, dx, dy, fur, 5, t0, t1, pen),
    stroke(-246, 36, -220, 78, dx, dy, fur, 3, t0, t1, pen),
    stroke(-196, 34, -188, 80, dx, dy, fur, 3, t0, t1, pen),
  ])
}

fn hat(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let red = \"#ff3b3b\"
  let fur = \"#fff6ea\"
  list.flatten([
    stroke(-278, -6, -140, -16, dx, dy, fur, 8, t0, t1, pen),
    stroke(-264, -8, -206, -108, dx, dy, red, 6, t0, t1, pen),
    stroke(-206, -108, -154, -14, dx, dy, red, 6, t0, t1, pen),
    stroke(-206, -108, -188, -126, dx, dy, fur, 5, t0, t1, pen),
    stroke(-188, -126, -222, -128, dx, dy, fur, 5, t0, t1, pen),
    stroke(-222, -128, -210, -106, dx, dy, fur, 5, t0, t1, pen),
  ])
}

fn arms(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let red = \"#ff3b3b\"
  let fur = \"#fff6ea\"
  list.flatten([
    stroke(-288, 40, -332, 6, dx, dy, red, 5, t0, t1, pen),
    stroke(-332, 6, -314, -30, dx, dy, red, 5, t0, t1, pen),
    stroke(-314, -30, -334, -42, dx, dy, fur, 4, t0, t1, pen),
    stroke(-334, -42, -304, -38, dx, dy, fur, 4, t0, t1, pen),
    stroke(-304, -38, -314, -30, dx, dy, fur, 4, t0, t1, pen),
    stroke(-106, 36, -36, 6, dx, dy, red, 5, t0, t1, pen),
    stroke(-36, 6, 10, -8, dx, dy, red, 5, t0, t1, pen),
    stroke(-46, 12, -20, -2, dx, dy, fur, 4, t0, t1, pen),
  ])
}

fn harness(dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let rein = \"#c9a36a\"
  list.flatten([
    stroke(10, -8, 80, 8, dx, dy, rein, 3, t0, t1, pen),
    stroke(80, 8, 150, 28, dx, dy, rein, 3, t0, t1, pen),
    stroke(80, 8, 230, -14, dx, dy, rein, 3, t0, t1, pen),
    stroke(230, -14, 340, -32, dx, dy, rein, 3, t0, t1, pen),
    stroke(10, 2, 86, 18, dx, dy, rein, 2, t0, t1, pen),
    stroke(86, 18, 154, 36, dx, dy, rein, 2, t0, t1, pen),
    stroke(86, 18, 226, -2, dx, dy, rein, 2, t0, t1, pen),
    stroke(226, -2, 336, -22, dx, dy, rein, 2, t0, t1, pen),
    bell(78, 24, dx, dy, t0, t1, pen),
  ])
}

fn bell(x: Int, y: Int, dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let gold = \"#f0c84a\"
  list.flatten([
    stroke(x - 6, y, x, y - 8, dx, dy, gold, 3, t0, t1, pen),
    stroke(x, y - 8, x + 6, y, dx, dy, gold, 3, t0, t1, pen),
    stroke(x + 6, y, x, y + 8, dx, dy, gold, 3, t0, t1, pen),
    stroke(x, y + 8, x - 6, y, dx, dy, gold, 3, t0, t1, pen),
  ])
}

fn deer(
  ox: Int,
  oy: Int,
  lead: Int,
  reach: Int,
  phase: Int,
  dx: Int,
  dy: Int,
  t0: Int,
  t1: Int,
  pen: Int,
) -> List(Path) {
  let step = hop(pen)
  list.flatten([
    torso(ox, oy, dx, dy, t0, t1, pen),
    legs(ox, oy, phase, dx, dy, t0 + step, t1, pen),
    head(ox, oy, lead, dx, dy, t0 + step * 2, t1, pen),
    antlers(ox, oy, reach, dx, dy, t0 + step * 3, t1, pen),
  ])
}

fn torso(ox: Int, oy: Int, dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let hide = \"#e7c48a\"
  list.flatten([
    stroke(ox + 4, oy + 2, ox + 36, oy - 10, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 36, oy - 10, ox + 78, oy, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 12, oy + 32, ox + 44, oy + 40, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 44, oy + 40, ox + 70, oy + 24, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 4, oy + 2, ox + 12, oy + 32, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 70, oy + 24, ox + 78, oy, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 2, oy + 8, ox - 14, oy - 6, dx, dy, hide, 3, t0, t1, pen),
    stroke(ox - 14, oy - 6, ox - 4, oy + 14, dx, dy, hide, 3, t0, t1, pen),
  ])
}

fn legs(
  ox: Int,
  oy: Int,
  phase: Int,
  dx: Int,
  dy: Int,
  t0: Int,
  t1: Int,
  pen: Int,
) -> List(Path) {
  case phase == 0 {
    True -> gallop(ox, oy, 8, 28, -18, 76, 24, 26, 28, 78, 58, 24, 64, 76, 74, 22, 108, 72, dx, dy, t0, t1, pen)
    False -> gallop(ox, oy, 10, 28, 16, 78, 26, 26, -2, 72, 56, 24, 94, 66, 74, 22, 82, 76, dx, dy, t0, t1, pen)
  }
}

fn gallop(
  ox: Int,
  oy: Int,
  ax: Int,
  ay: Int,
  bx: Int,
  by: Int,
  cx: Int,
  cy: Int,
  ex: Int,
  ey: Int,
  fx: Int,
  fy: Int,
  gx: Int,
  gy: Int,
  hx: Int,
  hy: Int,
  ix: Int,
  iy: Int,
  dx: Int,
  dy: Int,
  t0: Int,
  t1: Int,
  pen: Int,
) -> List(Path) {
  let hide = \"#e7c48a\"
  let hoof = \"#f7f3ea\"
  list.flatten([
    limb(ox, oy, ax, ay, bx, by, dx, dy, hide, hoof, t0, t1, pen),
    limb(ox, oy, cx, cy, ex, ey, dx, dy, hide, hoof, t0, t1, pen),
    limb(ox, oy, fx, fy, gx, gy, dx, dy, hide, hoof, t0, t1, pen),
    limb(ox, oy, hx, hy, ix, iy, dx, dy, hide, hoof, t0, t1, pen),
  ])
}

fn limb(
  ox: Int,
  oy: Int,
  x1: Int,
  y1: Int,
  x2: Int,
  y2: Int,
  dx: Int,
  dy: Int,
  hide: String,
  hoof: String,
  t0: Int,
  t1: Int,
  pen: Int,
) -> List(Path) {
  let mx = { x1 + x2 } / 2 + { y2 - y1 } / 8
  let my = { y1 + y2 } / 2
  list.flatten([
    stroke(ox + x1, oy + y1, ox + mx, oy + my, dx, dy, hide, 3, t0, t1, pen),
    stroke(ox + mx, oy + my, ox + x2, oy + y2, dx, dy, hide, 3, t0, t1, pen),
    stroke(ox + x2, oy + y2, ox + x2 + 10, oy + y2 + 2, dx, dy, hoof, 3, t0, t1, pen),
  ])
}

fn head(ox: Int, oy: Int, lead: Int, dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let hide = \"#e7c48a\"
  let face = list.flatten([
    stroke(ox + 74, oy + 2, ox + 96, oy - 24, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 68, oy + 18, ox + 88, oy - 6, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 96, oy - 24, ox + 102, oy - 40, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 102, oy - 40, ox + 130, oy - 32, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 130, oy - 32, ox + 150, oy - 20, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 150, oy - 20, ox + 146, oy - 12, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 146, oy - 12, ox + 124, oy - 8, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 124, oy - 8, ox + 90, oy - 2, dx, dy, hide, 4, t0, t1, pen),
    stroke(ox + 98, oy - 36, ox + 86, oy - 58, dx, dy, hide, 3, t0, t1, pen),
    stroke(ox + 86, oy - 58, ox + 108, oy - 32, dx, dy, hide, 3, t0, t1, pen),
    stroke(ox + 118, oy - 34, ox + 126, oy - 32, dx, dy, \"#fffaf2\", 3, t0, t1, pen),
  ])
  case lead == 1 {
    True -> list.append(face, nose(ox, oy, dx, dy, t0, t1, pen))
    False -> face
  }
}

fn nose(ox: Int, oy: Int, dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let red = \"#ff2438\"
  list.flatten([
    stroke(ox + 142, oy - 22, ox + 160, oy - 22, dx, dy, red, 8, t0, t1, pen),
    stroke(ox + 150, oy - 30, ox + 150, oy - 14, dx, dy, red, 8, t0, t1, pen),
  ])
}

fn antlers(ox: Int, oy: Int, reach: Int, dx: Int, dy: Int, t0: Int, t1: Int, pen: Int) -> List(Path) {
  let bone = \"#f4ead4\"
  let tip = 0 - 40 - reach
  let mid = 0 - 40 - reach / 2
  let fork = 0 - 28 - reach
  list.flatten([
    stroke(ox + 100, oy - 40, ox + 114, oy + tip, dx, dy, bone, 3, t0, t1, pen),
    stroke(ox + 106, oy + mid, ox + 130, oy + fork, dx, dy, bone, 3, t0, t1, pen),
    stroke(ox + 114, oy + tip, ox + 132, oy - 24 - reach, dx, dy, bone, 3, t0, t1, pen),
    stroke(ox + 98, oy - 38, ox + 80, oy - 42 - reach * 2 / 3, dx, dy, bone, 3, t0, t1, pen),
    stroke(ox + 90, oy - 40 - reach / 3, ox + 72, oy - 34 - reach * 2 / 3, dx, dy, bone, 3, t0, t1, pen),
  ])
}

fn stroke(
  x1: Int,
  y1: Int,
  x2: Int,
  y2: Int,
  dx: Int,
  dy: Int,
  color: String,
  w: Int,
  t0: Int,
  t1: Int,
  pen: Int,
) -> List(Path) {
  case pen <= 1 {
    True -> [
      Path(
        ColorLine(Point(x1 + dx, y1 + dy), Point(x2 + dx, y2 + dy), color),
        t0,
        t1,
        0 - w,
      ),
    ]
    False -> pieces(x1, y1, x2, y2, dx, dy, color, w, t0, t1, pen, 0)
  }
}

fn pieces(
  x1: Int,
  y1: Int,
  x2: Int,
  y2: Int,
  dx: Int,
  dy: Int,
  color: String,
  w: Int,
  t0: Int,
  t1: Int,
  steps: Int,
  i: Int,
) -> List(Path) {
  case i >= steps {
    True -> []
    False -> {
      let ax = x1 + { x2 - x1 } * i / steps
      let ay = y1 + { y2 - y1 } * i / steps
      let bx = x1 + { x2 - x1 } * { i + 1 } / steps
      let by = y1 + { y2 - y1 } * { i + 1 } / steps
      list.append(
        [
          Path(
            ColorLine(Point(ax + dx, ay + dy), Point(bx + dx, by + dy), color),
            t0 + i,
            t1,
            0 - w,
          ),
        ],
        pieces(x1, y1, x2, y2, dx, dy, color, w, t0, t1, steps, i + 1),
      )
    }
  }
}
"
