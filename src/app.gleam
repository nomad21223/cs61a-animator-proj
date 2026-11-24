//// Animator -- an application for program-generated drawings.

import builtins
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = ""

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = ""

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code =
  "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// Paths carry no colour of their own. This stroke reads on the dark canvas.
const stroke_color = "#e8d8b0"

// shape_slider is an integer in [0, 100], the range the editor reference describes.
const min_shape = 0

const max_shape = 100

// Speed is a multiple of normal speed. 1.0 is where playback starts, 0 pauses,
// and a negative rate plays the drawing backward. The step is a tenth.
const min_speed = -5.0

const max_speed = 5.0

const speed_tenths_min = -50

const speed_tenths_max = 50

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Empty when the current source draws. Otherwise the message shown to the user.
    error: String,
    // The integer passed to draw as shape_slider.
    shape_slider: Int,
    // The animation rate last sent to render.set_speed.
    speed: Float,
  )
}

pub type Msg {
  SetCode(String)

  // Layout controls
  ToggleCode

  // Slider input values arrive as the strings the range controls emit.
  SetShapeSlider(String)
  SetSpeed(String)
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  #(
    Model(source: "", code_open: True, error: "", shape_slider: 0, speed: 1.0),
    // Effects that happen automatically at the start go here.
    effect.batch([
      editor.mount(default_code, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(default_code)) }),
    ]),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// Send paths to the canvas. A new program plays from the beginning; a shape-slider
// change keeps the clock, so a finished drawing stays finished. Either way the
// current speed is applied again, so editing code does not snap playback back
// to 1.0. The canvas holds still once the last path has finished.
fn show_drawing(paths: List(Path), speed: Float, restart: Bool) -> Effect(Msg) {
  effect.from(fn(_) {
    list.map(paths, fn(path) { render.render_path(path, stroke_color) })
    |> render.set_drawing
    render.set_speed(speed)
    case restart {
      True -> render.reset_clock()
      False -> Nil
    }
  })
}

// Nearest tenth inside the speed slider's range, so the thumb, the label, and
// the rate passed to render.set_speed stay on the same steps.
fn speed_tenths(rate: Float) -> Int {
  float.round(rate *. 10.0)
  |> int.clamp(min: speed_tenths_min, max: speed_tenths_max)
}

fn parse_rate(text: String) -> Result(Float, Nil) {
  case float.parse(text) {
    Ok(rate) -> Ok(rate)
    Error(_) ->
      case int.parse(text) {
        Ok(n) -> Ok(int.to_float(n))
        Error(_) -> Error(Nil)
      }
  }
}

fn format_tenths(tenths: Int) -> String {
  let sign = case tenths < 0 {
    True -> "-"
    False -> ""
  }
  let abs = int.absolute_value(tenths)
  sign <> int.to_string(abs / 10) <> "." <> int.to_string(abs % 10)
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // After each keystroke in the editor, evaluate user code and report errors.
    SetCode(text) ->
      case run_source(model.shape_slider, text) {
        // Parsed and evaluated: play the drawing from the start.
        Ok(paths) -> #(
          Model(..model, error: "", source: text),
          show_drawing(paths, model.speed, True),
        )
        // Broken (parse or evaluation): keep the last drawing and show the error.
        Error(msg) -> #(Model(..model, error: msg, source: text), effect.none())
      }

    // The shape slider's value is the shape_slider argument of draw.
    SetShapeSlider(text) ->
      case int.parse(text) {
        Error(_) -> #(model, effect.none())
        Ok(raw) -> {
          let shape_slider = int.clamp(raw, min: min_shape, max: max_shape)
          case run_source(shape_slider, model.source) {
            Ok(paths) -> #(
              Model(..model, error: "", shape_slider: shape_slider),
              show_drawing(paths, model.speed, False),
            )
            Error(message) -> #(
              Model(..model, error: message, shape_slider: shape_slider),
              effect.none(),
            )
          }
        }
      }

    // Positive, zero, and negative rates are all meaningful: render.set_speed
    // treats them as forward, paused, and backward. A range input reports
    // whole numbers without a decimal point ("0", "-5"), which float.parse
    // rejects, so those fall back to int.parse.
    SetSpeed(text) ->
      case parse_rate(text) {
        Error(_) -> #(model, effect.none())
        Ok(rate) -> {
          let tenths = speed_tenths(rate)
          let speed = int.to_float(tenths) /. 10.0
          #(
            Model(..model, speed: speed),
            effect.from(fn(_) { render.set_speed(speed) }),
          )
        }
      }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and the animation on the
// right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    html.div([attr.class("canvas-stage")], [
      view_reveal_code(model),
      html.canvas([
        attr.id("animation-canvas"),
        attr.class("canvas"),
      ]),
      view_error(model),
    ]),
    view_controls(model),
  ])
}

// The two range controls Gradescope finds by data-test-id. shape_slider is the
// integer draw receives; speed is the rate passed to render.set_speed.
fn view_controls(model: Model) -> Element(Msg) {
  let speed_label = format_tenths(speed_tenths(model.speed))
  html.div([attr.class("controls")], [
    view_slider(
      "shape",
      "Value passed to draw as shape_slider, from 0 to 100",
      "shape-slider",
      int.to_string(min_shape),
      int.to_string(max_shape),
      "1",
      int.to_string(model.shape_slider),
      int.to_string(model.shape_slider),
      SetShapeSlider,
    ),
    view_slider(
      "speed",
      "Animation speed. 1 is normal, 0 pauses, and negative plays backward",
      "speed-slider",
      format_tenths(speed_tenths(min_speed)),
      format_tenths(speed_tenths(max_speed)),
      "0.1",
      speed_label,
      speed_label <> "×",
      SetSpeed,
    ),
  ])
}

fn view_slider(
  name: String,
  title: String,
  test_id: String,
  min: String,
  max: String,
  step: String,
  value: String,
  readout: String,
  on_input: fn(String) -> Msg,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-head")], [
      html.span([attr.class("control-name")], [html.text(name)]),
      html.span([attr.class("control-value")], [html.text(readout)]),
    ]),
    html.input([
      attr.class("slider"),
      attr.type_("range"),
      attr.min(min),
      attr.max(max),
      attr.step(step),
      attr.value(value),
      attr.attribute("title", title),
      attr.attribute("data-test-id", test_id),
      event.on_input(on_input),
      event.on_change(on_input),
    ]),
  ])
}

// The current failure, over the canvas. Nothing is rendered while the code draws.
fn view_error(model: Model) -> Element(Msg) {
  case model.error {
    "" -> element.none()
    msg ->
      html.pre(
        [
          attr.class("output"),
          attr.attribute("role", "alert"),
          attr.styles([
            #("position", "absolute"),
            #("top", "0"),
            #("right", "0"),
            #("left", "0"),
            #("z-index", "5"),
            #("max-height", "40%"),
            #("background", "rgba(10, 10, 20, 0.94)"),
            #("border-bottom", "1px solid #8a4a4a"),
            #("color", "#ffb4b4"),
          ]),
        ],
        [html.text(msg)],
      )
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
