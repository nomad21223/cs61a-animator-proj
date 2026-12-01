//// A six-fold snowflake drawn as line art.
////
//// The canvas is centred on the origin and y grows downward. Each arm is one
//// of the six 60-degree directions on an integer lattice (cos 60 = 1/2 and
//// sin 60 = 87/100). The shape slider lengthens the arms and their branches.

pub const source =
  "fn draw(shape_slider: Int) -> List(Path) {
  let arm = 210 + shape_slider * 3 / 2
  let branch = 78 + shape_slider * 3 / 5
  let hub = 28 + shape_slider / 5
  list.flatten([
    center(hub),
    arms(arm, branch),
  ])
}

fn center(r: Int) -> List(Path) {
  list.flatten([ring(r, 0), ring(r / 2, 0)])
}

fn ring(r: Int, i: Int) -> List(Path) {
  case i > 5 {
    True -> []
    False -> [
      Path(Line(vertex(r, i), vertex(r, i + 1)), 0, 8, 3),
      ..ring(r, i + 1)
    ]
  }
}

fn vertex(r: Int, i: Int) -> Point {
  let n = i % 6
  case n {
    0 -> Point(r, 0)
    1 -> Point(r * 50 / 100, r * 87 / 100)
    2 -> Point(0 - r * 50 / 100, r * 87 / 100)
    3 -> Point(0 - r, 0)
    4 -> Point(0 - r * 50 / 100, 0 - r * 87 / 100)
    _ -> Point(r * 50 / 100, 0 - r * 87 / 100)
  }
}

fn arms(arm: Int, branch: Int) -> List(Path) {
  list.flatten([
    one_arm(100, 0, arm, branch, 0),
    one_arm(50, 87, arm, branch, 2),
    one_arm(0 - 50, 87, arm, branch, 4),
    one_arm(0 - 100, 0, arm, branch, 6),
    one_arm(0 - 50, 0 - 87, arm, branch, 8),
    one_arm(50, 0 - 87, arm, branch, 10),
  ])
}

fn one_arm(dx: Int, dy: Int, arm: Int, branch: Int, t: Int) -> List(Path) {
  let tip = Point(dx * arm / 100, dy * arm / 100)
  [
    Path(Line(Point(0, 0), tip), t, t + 14, 4),
    ..side_branches(dx, dy, arm, branch, t + 8, 0)
  ]
}

fn side_branches(
  dx: Int,
  dy: Int,
  arm: Int,
  branch: Int,
  t: Int,
  i: Int,
) -> List(Path) {
  case i > 2 {
    True -> []
    False -> {
      let dist = arm * { 34 + i * 22 } / 100
      let len = branch * { 100 - i * 28 } / 100
      let origin = Point(dx * dist / 100, dy * dist / 100)
      let twigs = case i == 0 {
        True -> 1
        False -> 0
      }
      list.append(
        pair(origin, dx, dy, len, t + i * 4, twigs),
        side_branches(dx, dy, arm, branch, t, i + 1),
      )
    }
  }
}

fn pair(
  origin: Point,
  dx: Int,
  dy: Int,
  len: Int,
  t: Int,
  twigs: Int,
) -> List(Path) {
  let left = turn(dx, dy, 1)
  let right = turn(dx, dy, 0)
  let main = [
    spoke(origin, left, len, t, 2),
    spoke(origin, right, len, t, 2),
  ]
  case twigs == 1 {
    True ->
      list.append(main, list.flatten([
        little(origin, left, len, t + 4),
        little(origin, right, len, t + 4),
      ]))
    False -> main
  }
}

// A short pair halfway along a side branch, turned 60 degrees off that branch.
fn little(origin: Point, dir: Point, len: Int, t: Int) -> List(Path) {
  let mid =
    Point(origin.x + dir.x * len / 200, origin.y + dir.y * len / 200)
  let short = len * 42 / 100
  [
    spoke(mid, turn(dir.x, dir.y, 1), short, t, 1),
    spoke(mid, turn(dir.x, dir.y, 0), short, t, 1),
  ]
}

fn spoke(origin: Point, dir: Point, len: Int, t: Int, thick: Int) -> Path {
  let end =
    Point(origin.x + dir.x * len / 100, origin.y + dir.y * len / 100)
  Path(Line(origin, end), t, t + 10, thick)
}

// left == 1 rotates (dx, dy) by 60 degrees; otherwise by -60. The inputs are
// the unit directions above, and this rotation stays on that same lattice.
fn turn(dx: Int, dy: Int, left: Int) -> Point {
  case left == 1 {
    True -> Point({ dx * 50 - dy * 87 } / 100, { dx * 87 + dy * 50 } / 100)
    False -> Point({ dx * 50 + dy * 87 } / 100, { 0 - dx * 87 + dy * 50 } / 100)
  }
}
"
