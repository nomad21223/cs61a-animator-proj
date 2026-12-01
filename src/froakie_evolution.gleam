//// Froakie, then Frogadier, then Greninja, drawn as original line art.
////
//// Each stage is a pose: its lines appear over a few seconds and are removed
//// when the next stage begins. Greninja is stroked in and kept, tongue scarf
//// wrapped at the neck, and a Christmas hat (red cone, white band, pompon)
//// drawn last so the finished frame is the hatted form. The shape slider
//// lengthens that hat. Nothing here is copied from a sprite or a screenshot.

pub const source =
  "fn draw(shape_slider: Int) -> List(Path) {
  let lift = shape_slider * 2 / 5
  let pom = 16 + shape_slider / 6
  list.flatten([
    ground(),
    froakie(0, 82),
    flash(76, 98),
    frogadier(90, 178),
    flash(170, 194),
    greninja(174, lift, pom),
  ])
}

fn ground() -> List(Path) {
  [Path(ColorLine(Point(-240, 372), Point(240, 372), \"#2a3c58\"), 0, 0, 4)]
}

fn froakie(t: Int, hold: Int) -> List(Path) {
  list.flatten([
    pose(
      [
        Point(0, -210),
        Point(78, -192),
        Point(132, -140),
        Point(158, -60),
        Point(150, 10),
        Point(168, 36),
        Point(230, 62),
        Point(248, 118),
        Point(276, 132),
        Point(236, 142),
        Point(262, 176),
        Point(220, 156),
        Point(168, 96),
        Point(142, 48),
        Point(128, 100),
        Point(108, 168),
        Point(128, 220),
        Point(146, 290),
        Point(198, 322),
        Point(140, 308),
        Point(162, 346),
        Point(108, 312),
        Point(72, 236),
        Point(36, 196),
        Point(0, 184),
        Point(-36, 196),
        Point(-72, 236),
        Point(-108, 312),
        Point(-162, 346),
        Point(-140, 308),
        Point(-198, 322),
        Point(-146, 290),
        Point(-128, 220),
        Point(-108, 168),
        Point(-128, 100),
        Point(-142, 48),
        Point(-168, 96),
        Point(-220, 156),
        Point(-262, 176),
        Point(-236, 142),
        Point(-276, 132),
        Point(-248, 118),
        Point(-230, 62),
        Point(-168, 36),
        Point(-150, 10),
        Point(-158, -60),
        Point(-132, -140),
        Point(-78, -192),
        Point(0, -210),
      ],
      \"#7ed6ff\",
      t,
      1,
      hold,
      11,
    ),
    pose([Point(-22, -8), Point(0, 6), Point(22, -8)], \"#b9e4ff\", t + 16, 0, hold, 4),
    pose(ring(0, 78, 36), \"#ecfaff\", t + 20, 0, hold, 5),
    eye(-46, -78, 36, t + 12, hold),
    eye(46, -78, 36, t + 14, hold),
    bubble(-118, -8, 34, t + 28, hold),
    bubble(-86, -62, 26, t + 32, hold),
    bubble(-36, -96, 22, t + 36, hold),
    bubble(36, -96, 22, t + 40, hold),
    bubble(86, -62, 26, t + 44, hold),
    bubble(118, -8, 34, t + 48, hold),
    bubble(-92, 58, 20, t + 52, hold),
    bubble(92, 58, 20, t + 56, hold),
  ])
}

fn frogadier(t: Int, hold: Int) -> List(Path) {
  list.flatten([
    pose(
      [
        Point(36, -108),
        Point(70, -72),
        Point(84, -8),
        Point(66, 56),
        Point(82, 118),
        Point(104, 156),
        Point(128, 214),
        Point(114, 292),
        Point(166, 328),
        Point(108, 314),
        Point(124, 356),
        Point(74, 322),
        Point(48, 240),
        Point(24, 172),
        Point(0, 154),
        Point(-24, 172),
        Point(-48, 240),
        Point(-74, 322),
        Point(-124, 356),
        Point(-108, 314),
        Point(-166, 328),
        Point(-114, 292),
        Point(-128, 214),
        Point(-104, 156),
        Point(-82, 118),
        Point(-66, 56),
        Point(-84, -8),
        Point(-70, -72),
        Point(-36, -108),
        Point(36, -108),
      ],
      \"#4aa3e8\",
      t,
      1,
      hold,
      11,
    ),
    pose(
      [
        Point(108, -190),
        Point(100, -157),
        Point(76, -129),
        Point(41, -111),
        Point(0, -104),
        Point(-41, -111),
        Point(-76, -129),
        Point(-100, -157),
        Point(-108, -190),
        Point(-100, -223),
        Point(-76, -251),
        Point(-41, -269),
        Point(0, -276),
        Point(41, -269),
        Point(76, -251),
        Point(100, -223),
        Point(108, -190),
      ],
      \"#7ed6ff\",
      t + 8,
      1,
      hold,
      10,
    ),
    pose(
      [
        Point(70, -60),
        Point(130, -36),
        Point(186, 18),
        Point(214, 72),
        Point(252, 84),
        Point(210, 96),
        Point(240, 124),
        Point(196, 108),
        Point(150, 36),
        Point(92, -8),
        Point(70, -60),
      ],
      \"#7ed6ff\",
      t + 16,
      0,
      hold,
      9,
    ),
    pose(
      [
        Point(-70, -52),
        Point(-124, -8),
        Point(-160, 62),
        Point(-176, 128),
        Point(-214, 142),
        Point(-172, 150),
        Point(-198, 178),
        Point(-154, 148),
        Point(-112, 72),
        Point(-78, 4),
        Point(-70, -52),
      ],
      \"#7ed6ff\",
      t + 18,
      0,
      hold,
      9,
    ),
    pose(ring(0, 36, 28), \"#ecfaff\", t + 24, 0, hold, 4),
    eye(-46, -200, 30, t + 20, hold),
    eye(46, -200, 30, t + 22, hold),
    pose([Point(-16, -156), Point(0, -146), Point(16, -156)], \"#b9e4ff\", t + 26, 0, hold, 4),
    bubble(-78, -78, 24, t + 30, hold),
    bubble(-46, -58, 28, t + 33, hold),
    bubble(-8, -72, 32, t + 36, hold),
    bubble(36, -58, 30, t + 39, hold),
    bubble(72, -24, 26, t + 42, hold),
    bubble(98, 22, 22, t + 45, hold),
    bubble(114, 70, 18, t + 48, hold),
    bubble(122, 116, 15, t + 51, hold),
    bubble(126, 158, 12, t + 54, hold),
    bubble(118, 196, 10, t + 57, hold),
  ])
}

fn greninja(t: Int, lift: Int, pom: Int) -> List(Path) {
  let tip_x = 46 + lift / 4
  let tip_y = 0 - 318 - lift
  let pom_x = tip_x + 8
  let pom_y = tip_y - 8
  list.flatten([
    grow(
      [
        Point(0, -188),
        Point(36, -176),
        Point(64, -140),
        Point(52, -100),
        Point(28, -78),
        Point(48, -62),
        Point(56, 8),
        Point(40, 70),
        Point(52, 132),
        Point(74, 176),
        Point(64, 246),
        Point(108, 292),
        Point(58, 284),
        Point(72, 322),
        Point(28, 268),
        Point(16, 190),
        Point(0, 168),
        Point(-16, 190),
        Point(-28, 268),
        Point(-72, 322),
        Point(-58, 284),
        Point(-108, 292),
        Point(-64, 246),
        Point(-74, 176),
        Point(-52, 132),
        Point(-40, 70),
        Point(-56, 8),
        Point(-48, -62),
        Point(-28, -78),
        Point(-52, -100),
        Point(-64, -140),
        Point(-36, -176),
        Point(0, -188),
      ],
      \"#9fd4ff\",
      t,
      1,
      5,
      10,
    ),
    grow(
      [
        Point(-48, -36),
        Point(-108, 16),
        Point(-150, 78),
        Point(-184, 136),
        Point(-222, 118),
        Point(-186, 146),
        Point(-228, 176),
        Point(-176, 156),
        Point(-200, 198),
        Point(-158, 158),
        Point(-112, 90),
        Point(-62, 22),
        Point(-48, -36),
      ],
      \"#9fd4ff\",
      t + 10,
      1,
      4,
      9,
    ),
    grow(
      [
        Point(50, -40),
        Point(112, -8),
        Point(168, 42),
        Point(206, 96),
        Point(246, 74),
        Point(214, 108),
        Point(258, 128),
        Point(210, 122),
        Point(236, 160),
        Point(192, 128),
        Point(150, 62),
        Point(86, 8),
        Point(50, -40),
      ],
      \"#9fd4ff\",
      t + 16,
      1,
      4,
      9,
    ),
    grow(ring(0, 48, 18), \"#ecfaff\", t + 28, 0, 3, 4),
    grow(
      [
        Point(7, -58),
        Point(31, -72),
        Point(43, -58),
        Point(42, -49),
        Point(12, -55),
        Point(-37, -74),
        Point(-75, -45),
        Point(-93, 3),
        Point(-111, 57),
        Point(-133, 119),
        Point(-151, 184),
        Point(-121, 192),
        Point(-103, 129),
        Point(-81, 67),
        Point(-63, 13),
        Point(-49, -27),
        Point(-35, -42),
        Point(4, -25),
        Point(54, -19),
        Point(73, -66),
        Point(37, -104),
        Point(-7, -86),
        Point(7, -58),
      ],
      \"#ffb0cc\",
      t + 34,
      1,
      4,
      8,
    ),
    grow(
      [
        Point(-136, 188),
        Point(-188, 220),
        Point(-136, 188),
        Point(-170, 150),
      ],
      \"#ffd6e4\",
      t + 52,
      1,
      4,
      6,
    ),
    grow(
      [
        Point(-50, -146),
        Point(-18, -156),
        Point(2, -140),
        Point(-22, -132),
        Point(-50, -146),
      ],
      \"#ff4066\",
      t + 30,
      0,
      3,
      5,
    ),
    grow(
      [
        Point(50, -146),
        Point(18, -156),
        Point(-2, -140),
        Point(22, -132),
        Point(50, -146),
      ],
      \"#ff4066\",
      t + 32,
      0,
      3,
      5,
    ),
    grow(
      [
        Point(-70, -196),
        Point(-20, -250),
        Point(tip_x, tip_y),
        Point(86, -186),
        Point(-70, -196),
      ],
      \"#e32440\",
      t + 58,
      2,
      8,
      12,
    ),
    grow(
      [Point(-20, -250), Point(tip_x - 10, tip_y + 18)],
      \"#ff7884\",
      t + 66,
      0,
      6,
      4,
    ),
    grow(
      [
        Point(-78, -188),
        Point(-30, -176),
        Point(30, -174),
        Point(84, -186),
        Point(76, -198),
        Point(24, -208),
        Point(-28, -210),
        Point(-76, -200),
        Point(-78, -188),
      ],
      \"#f6f4ee\",
      t + 68,
      1,
      5,
      14,
    ),
    grow(ring(pom_x, pom_y, pom), \"#f6f4ee\", t + 78, 1, 6, 8),
    grow(ring(pom_x, pom_y, pom * 2 / 3), \"#fffdf8\", t + 84, 0, 4, 6),
    grow(ring(pom_x, pom_y, pom / 3), \"#f6f4ee\", t + 86, 0, 4, 5),
  ])
}

fn eye(cx: Int, cy: Int, r: Int, t: Int, hold: Int) -> List(Path) {
  list.flatten([
    pose(ring(cx, cy, r), \"#f7fbff\", t, 0, hold, 5),
    pose(ring(cx, cy, r / 3), \"#0c121c\", t, 0, hold, 6),
    pose(
      [Point(cx - r / 3, cy - r / 3), Point(cx - r / 6, cy - r / 6)],
      \"#ecfaff\",
      t,
      0,
      hold,
      3,
    ),
  ])
}

fn bubble(cx: Int, cy: Int, r: Int, t: Int, hold: Int) -> List(Path) {
  pose(ring(cx, cy, r), \"#ecfaff\", t, 0, hold, 5)
}

fn flash(t0: Int, t1: Int) -> List(Path) {
  list.flatten([
    ray(-200, -160, -270, -230, t0, t1),
    ray(200, -160, 270, -230, t0, t1),
    ray(-240, 40, -320, 20, t0, t1),
    ray(240, 40, 320, 20, t0, t1),
    ray(-180, 200, -250, 270, t0, t1),
    ray(180, 200, 250, 270, t0, t1),
    ray(0, -240, 0, -310, t0, t1),
    ray(0, 220, 0, 300, t0, t1),
  ])
}

fn ray(x0: Int, y0: Int, x1: Int, y1: Int, t0: Int, t1: Int) -> List(Path) {
  [Path(ColorLine(Point(x0, y0), Point(x1, y1), \"#fff4c2\"), t0, t1, 0 - 5)]
}

fn ring(cx: Int, cy: Int, r: Int) -> List(Point) {
  let a = r * 866 / 1000
  let b = r * 500 / 1000
  [
    Point(cx + r, cy),
    Point(cx + a, cy + b),
    Point(cx + b, cy + a),
    Point(cx, cy + r),
    Point(cx - b, cy + a),
    Point(cx - a, cy + b),
    Point(cx - r, cy),
    Point(cx - a, cy - b),
    Point(cx - b, cy - a),
    Point(cx, cy - r),
    Point(cx + b, cy - a),
    Point(cx + a, cy - b),
    Point(cx + r, cy),
  ]
}

fn pose(
  pts: List(Point),
  color: String,
  t: Int,
  step: Int,
  hold: Int,
  w: Int,
) -> List(Path) {
  case pts {
    [a, b, ..rest] ->
      list.append(
        [Path(ColorLine(a, b, color), t, hold, 0 - w)],
        pose([b, ..rest], color, t + step, step, hold, w),
      )
    _ -> []
  }
}

fn grow(
  pts: List(Point),
  color: String,
  t: Int,
  step: Int,
  dur: Int,
  w: Int,
) -> List(Path) {
  case pts {
    [a, b, ..rest] ->
      list.append(
        [Path(ColorLine(a, b, color), t, t + dur, w)],
        grow([b, ..rest], color, t + step, step, dur, w),
      )
    _ -> []
  }
}
"
