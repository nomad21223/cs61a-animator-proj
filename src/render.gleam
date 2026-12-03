//// Convert each shape into a list of points called a RenderPath.

import shape.{type Path, type Point, ColorLine, Line}

/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// How many seconds the drawing takes from start to finish at speed 1.
/// Pass 0 to keep the times written on the paths.
@external(javascript, "./canvas.mjs", "setDuration")
pub fn set_duration(seconds: Float) -> Nil

/// The current drawing's own length, in seconds.
@external(javascript, "./canvas.mjs", "timelineSeconds")
pub fn timeline_seconds() -> Float

/// Show the frame at `fraction` of the timeline. 0 is the start and 1 is the end.
@external(javascript, "./canvas.mjs", "seekFraction")
pub fn seek_fraction(fraction: Float) -> Nil

/// Call `on_percent` with the playhead, as an integer percent of the timeline.
@external(javascript, "./canvas.mjs", "watchClock")
pub fn watch_clock(on_percent: fn(Int) -> Nil) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

pub fn render_path(path: Path, color: String) -> RenderPath {
  case path.shape {
    Line(a, b) ->
      RenderPath([a, b], path.thickness, color, path.start, path.end)
    ColorLine(a, b, stroke) ->
      RenderPath([a, b], path.thickness, stroke, path.start, path.end)
  }
}
