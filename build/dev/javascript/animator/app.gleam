//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import game
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/element/keyed
import lustre/element/svg
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://nomad21223.github.io/cs61a-animator-proj/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = True

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url =
  "https://drive.google.com/file/d/1KrGPX5vNvLKpqpCIFFvz1N9vJp_sIHFF/view?usp=sharing"

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code =
  "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// The select option that asks for a new drawing's name. It is not itself a drawing.
const new_drawing_option = "New drawing…"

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

// Duration is how many seconds the whole drawing takes at speed 1. The step is
// a tenth, matching the speed slider. 0 on the canvas means "use the times
// written on the paths" until this slider has a real value.
const min_duration = 0.5

const max_duration = 120.0

const duration_tenths_min = 5

const duration_tenths_max = 1200

// Scrub is a percent of the timeline: 0 is the empty canvas, 100 is finished.
const min_scrub = 0

const max_scrub = 100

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
    // The animation rate last chosen on the speed slider.
    speed: Float,
    // Seconds the whole drawing takes at speed 1.
    duration: Float,
    // True once the duration slider has been moved. Until then the slider
    // shows the drawing's own length.
    duration_custom: Bool,
    // Playhead as a percent of the timeline, shown on the scrub slider.
    scrub: Int,
    // True while the scrub thumb is being dragged, so playback doesn't move it.
    scrubbing: Bool,
    // Pause holds the clock. Play resumes at speed, or at 1.0 if that is 0.
    paused: Bool,
    // Every saved drawing, and which one is open.
    library: data.Library,
    // Bumped so the drawing menu is recreated after a cancelled prompt.
    menu_epoch: Int,
    // Drawing is the animator. Game is the fight you play as Asta.
    mode: Mode,
    // "play", "won", "lost", "beat", or "finale". Hearts left, and hits Ladros has taken.
    game_status: String,
    hearts: Int,
    hits: Int,
    // Difficulty stacks a faster round after Continue. Try Again replays the
    // round you lost. Off leaves the fight unscaled.
    hard: Bool,
    round: Int,
  )
}

pub type Mode {
  Drawing
  Game
}

pub type Msg {
  SetCode(String)

  // Layout controls
  ToggleCode

  // Slider input values arrive as the strings the range controls emit.
  SetShapeSlider(String)
  SetSpeed(String)
  SetDuration(String)
  SetScrub(String)
  ReleaseScrub(String)
  // The playhead moved, as a percent of the timeline.
  ClockAt(Int)
  // The open drawing's own length, in seconds.
  NoteTimeline(Float)
  TogglePlay
  ResetClock

  // The drawing menu. Opened is the library's current source, evaluated once
  // the editor for it has been mounted.
  SelectDrawing(String)
  CreateDrawing(String)
  Opened(String)

  EnterDrawing
  EnterGame
  GameReport(String, Int, Int, Int)
  GameReset
  GameContinue
  GameTryAgain
  ToggleHard
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let library = data.load()
  let source = data.current_source(library)
  #(
    Model(
      source: source,
      code_open: True,
      error: "",
      shape_slider: 0,
      speed: 1.0,
      duration: 1.0,
      duration_custom: False,
      scrub: 0,
      scrubbing: False,
      paused: False,
      library: library,
      menu_epoch: 0,
      mode: Drawing,
      game_status: "play",
      hearts: 3,
      hits: 0,
      hard: False,
      round: 1,
    ),
    // Effects that happen automatically at the start go here.
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(Opened(source)) }),
      effect.from(fn(dispatch) {
        render.watch_clock(fn(pct) { dispatch(ClockAt(pct)) })
      }),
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

// The rate the canvas should use. Pause forces 0 without moving the slider.
fn rate_of(model: Model) -> Float {
  case model.paused {
    True -> 0.0
    False -> model.speed
  }
}

// Send paths to the canvas. A new program plays from the beginning; a shape-slider
// change keeps the clock, so a finished drawing stays finished. `duration` is the
// seconds the timeline should take at speed 1, or 0 to keep the drawing's own length.
fn show_drawing(
  paths: List(Path),
  speed: Float,
  duration: Float,
  restart: Bool,
) -> Effect(Msg) {
  effect.from(fn(dispatch) {
    list.map(paths, fn(path) { render.render_path(path, stroke_color) })
    |> render.set_drawing
    render.set_speed(speed)
    render.set_duration(duration)
    case restart {
      True -> render.reset_clock()
      False -> Nil
    }
    dispatch(NoteTimeline(render.timeline_seconds()))
  })
}

// 0 lets a drawing play at the length written on its paths.
fn playback_duration(model: Model) -> Float {
  case model.duration_custom {
    True -> model.duration
    False -> 0.0
  }
}

// Nearest tenth inside the speed slider's range, so the thumb, the label, and
// the rate passed to render.set_speed stay on the same steps.
fn speed_tenths(rate: Float) -> Int {
  float.round(rate *. 10.0)
  |> int.clamp(min: speed_tenths_min, max: speed_tenths_max)
}

fn duration_tenths(seconds: Float) -> Int {
  float.round(seconds *. 10.0)
  |> int.clamp(min: duration_tenths_min, max: duration_tenths_max)
}

fn seconds_on_slider(seconds: Float) -> Float {
  int.to_float(duration_tenths(seconds)) /. 10.0
}

fn parse_scrub(text: String) -> Result(Int, Nil) {
  case parse_rate(text) {
    Error(_) -> Error(Nil)
    Ok(raw) -> Ok(float.round(raw) |> int.clamp(min: min_scrub, max: max_scrub))
  }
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

// Replace the canvas with nothing. Opening a drawing that does not parse or
// evaluate uses this, so the previous drawing does not stay on screen.
fn clear_drawing(speed: Float) -> Effect(Msg) {
  effect.from(fn(_) {
    render.set_drawing([])
    render.set_speed(speed)
    render.reset_clock()
  })
}

// Save source into the open drawing, show it, and optionally replace the editor
// text. A failure while editing keeps the last picture; a failure while opening
// a drawing clears the canvas.
fn apply_source(
  model: Model,
  source: String,
  clear_on_error: Bool,
  remount: Bool,
) -> #(Model, Effect(Msg)) {
  let library = data.with_source(model.library, source)
  let model = Model(..model, library: library, source: source)
  let #(model, draw) = case run_source(model.shape_slider, source) {
    Ok(paths) -> #(
      Model(..model, error: "", scrub: 0, scrubbing: False),
      show_drawing(paths, rate_of(model), playback_duration(model), True),
    )
    Error(message) -> {
      let draw = case clear_on_error {
        True -> clear_drawing(rate_of(model))
        False -> effect.none()
      }
      let model = case clear_on_error {
        True -> Model(..model, error: message, scrub: 0, scrubbing: False)
        False -> Model(..model, error: message)
      }
      #(model, draw)
    }
  }
  let mount = case remount {
    True -> editor.mount(source, SetCode)
    False -> effect.none()
  }
  #(
    model,
    effect.batch([
      effect.from(fn(_) { data.save(library) }),
      mount,
      draw,
    ]),
  )
}

fn open_named(model: Model, name: String) -> #(Model, Effect(Msg)) {
  case name == model.library.current {
    True -> #(model, effect.none())
    False ->
      case data.focus(model.library, name) {
        Error(_) -> #(model, effect.none())
        Ok(library) -> {
          let source = data.current_source(library)
          apply_source(Model(..model, library: library), source, True, True)
        }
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
    // The text is saved even when it does not run, so a reload can restore it.
    SetCode(text) -> apply_source(model, text, False, False)

    Opened(source) -> apply_source(model, source, True, False)

    SelectDrawing(value) ->
      case value == new_drawing_option {
        True -> #(
          model,
          effect.from(fn(dispatch) {
            dispatch(CreateDrawing(data.prompt_drawing_name()))
          }),
        )
        False -> open_named(model, value)
      }

    // An empty name is the prompt's cancel. Choosing the name of an existing
    // drawing opens it; any other name appends a new drawing.
    CreateDrawing(raw) -> {
      let name = string.trim(raw)
      case name == "" || name == new_drawing_option {
        True -> #(
          Model(..model, menu_epoch: model.menu_epoch + 1),
          effect.none(),
        )
        False -> {
          let library = data.ensure(model.library, name, default_code)
          let source = data.current_source(library)
          case
            library.current == model.library.current && source == model.source
          {
            True -> #(
              Model(..model, menu_epoch: model.menu_epoch + 1),
              effect.none(),
            )
            False ->
              apply_source(Model(..model, library: library), source, True, True)
          }
        }
      }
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
              show_drawing(
                paths,
                rate_of(model),
                playback_duration(model),
                False,
              ),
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
          let send = case model.paused {
            True -> 0.0
            False -> speed
          }
          #(
            Model(..model, speed: speed),
            effect.from(fn(_) { render.set_speed(send) }),
          )
        }
      }

    // The duration slider sets how long the drawing takes at speed 1. The
    // playhead stays where it is; only the remaining time stretches or shrinks.
    SetDuration(text) ->
      case parse_rate(text) {
        Error(_) -> #(model, effect.none())
        Ok(seconds) -> {
          let duration = seconds_on_slider(seconds)
          #(
            Model(..model, duration: duration, duration_custom: True),
            effect.from(fn(_) { render.set_duration(duration) }),
          )
        }
      }

    // Dragging the scrub slider jumps the clock to that fraction and paints it.
    SetScrub(text) ->
      case parse_scrub(text) {
        Error(_) -> #(model, effect.none())
        Ok(scrub) -> #(
          Model(..model, scrub: scrub, scrubbing: True),
          effect.from(fn(_) {
            render.seek_fraction(int.to_float(scrub) /. 100.0)
          }),
        )
      }

    ReleaseScrub(text) ->
      case parse_scrub(text) {
        Error(_) -> #(
          Model(..model, scrubbing: False),
          effect.none(),
        )
        Ok(scrub) -> #(
          Model(..model, scrub: scrub, scrubbing: False),
          effect.from(fn(_) {
            render.seek_fraction(int.to_float(scrub) /. 100.0)
          }),
        )
      }

    ClockAt(pct) -> {
      let pct = int.clamp(pct, min: min_scrub, max: max_scrub)
      case model.scrubbing || model.scrub == pct {
        True -> #(model, effect.none())
        False -> #(Model(..model, scrub: pct), effect.none())
      }
    }

    NoteTimeline(seconds) ->
      case model.duration_custom {
        True -> #(model, effect.none())
        False -> {
          let duration = seconds_on_slider(seconds)
          case duration_tenths(model.duration) == duration_tenths(duration) {
            True -> #(model, effect.none())
            False -> #(
              Model(..model, duration: duration),
              effect.from(fn(_) { render.set_duration(duration) }),
            )
          }
        }
      }

    TogglePlay ->
      case model.paused {
        True -> {
          let speed = case model.speed == 0.0 {
            True -> 1.0
            False -> model.speed
          }
          #(
            Model(..model, paused: False, speed: speed),
            effect.from(fn(_) { render.set_speed(speed) }),
          )
        }
        False -> #(
          Model(..model, paused: True),
          effect.from(fn(_) { render.set_speed(0.0) }),
        )
      }

    ResetClock -> #(
      Model(..model, scrub: 0, scrubbing: False),
      effect.from(fn(_) { render.reset_clock() }),
    )

    EnterDrawing ->
      case model.mode {
        Drawing -> #(model, effect.none())
        Game -> #(
          Model(..model, mode: Drawing),
          effect.from(fn(_) {
            game.stop()
            render.set_speed(rate_of(model))
          }),
        )
      }

    EnterGame ->
      case model.mode {
        Game -> #(model, effect.none())
        Drawing -> #(
          Model(
            ..model,
            mode: Game,
            game_status: "play",
            hearts: 3,
            hits: 0,
            round: 1,
          ),
          effect.from(fn(dispatch) {
            render.set_speed(0.0)
            game.start(fn(status, hearts, hits, round) {
              dispatch(GameReport(status, hearts, hits, round))
            })
            game.set_hard(model.hard)
          }),
        )
      }

    GameReport(status, hearts, hits, round) ->
      case model.mode {
        Drawing -> #(model, effect.none())
        Game -> #(
          Model(
            ..model,
            game_status: status,
            hearts: hearts,
            hits: hits,
            round: round,
          ),
          effect.none(),
        )
      }

    GameReset -> #(
      Model(..model, game_status: "play", hearts: 3, hits: 0, round: 1),
      effect.from(fn(_) { game.reset() }),
    )

    // The fight reports the new round, hearts, and hits once it restarts.
    GameContinue ->
      case model.game_status {
        "won" | "beat" | "finale" -> {
          let round = case model.hard {
            True -> model.round + 1
            False -> 1
          }
          #(
            Model(
              ..model,
              game_status: "play",
              hearts: 3,
              hits: 0,
              round: round,
            ),
            effect.from(fn(_) { game.continue_round() }),
          )
        }
        _ -> #(model, effect.none())
      }

    GameTryAgain ->
      case model.game_status {
        "lost" -> {
          let round = case model.hard {
            True -> model.round
            False -> 1
          }
          #(
            Model(
              ..model,
              game_status: "play",
              hearts: 3,
              hits: 0,
              round: round,
            ),
            effect.from(fn(_) { game.try_again() }),
          )
        }
        _ -> #(model, effect.none())
      }

    ToggleHard -> {
      let hard = !model.hard
      #(Model(..model, hard: hard), effect.from(fn(_) { game.set_hard(hard) }))
    }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and the animation on the
// right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.mode, model.code_open {
    Game, _ -> "app mode-game code-hidden"
    Drawing, True -> "app"
    Drawing, False -> "app code-hidden"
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
    html.div(stage_attributes(model), [
      view_reveal_code(model),
      html.canvas([
        attr.id("animation-canvas"),
        attr.class(case model.mode {
          Game -> "canvas is-hidden"
          Drawing -> "canvas"
        }),
      ]),
      view_game_canvas(model),
      view_error(model),
      view_game_overlay(model),
    ]),
    view_controls(model),
  ])
}

fn view_game_canvas(model: Model) -> Element(Msg) {
  case model.mode {
    Drawing -> element.none()
    Game ->
      html.canvas([
        attr.id("game-canvas"),
        attr.class("canvas"),
      ])
  }
}

// The title card reads data-witch-forest. The canvas reads data-froakie to
// give that drawing a hand cursor and a paused shake. Each mark is set only
// while that drawing is open, so neither shows up on the others.
fn stage_attributes(model: Model) -> List(attr.Attribute(Msg)) {
  let class_name = attr.class("canvas-stage")
  case model.mode == Drawing {
    False -> [class_name]
    True ->
      case model.library.current {
        "witch_forest" -> [class_name, attr.attribute("data-witch-forest", "1")]
        "froakie_evolution" -> [class_name, attr.attribute("data-froakie", "1")]
        _ -> [class_name]
      }
  }
}

// Range controls. shape_slider is the integer draw receives; speed is the rate
// passed to render.set_speed. Duration is how long the drawing takes at speed 1.
// Scrub jumps to a fraction of that timeline. Gradescope finds the first two by
// data-test-id.
fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    view_mode_switch(model),
    case model.mode {
      Game -> view_game_bar(model)
      Drawing -> view_drawing_controls(model)
    },
  ])
}

fn view_drawing_controls(model: Model) -> Element(Msg) {
  let speed_label = format_tenths(speed_tenths(model.speed))
  let duration_label = format_tenths(duration_tenths(model.duration))
  let scrub_label = int.to_string(model.scrub)
  html.div([attr.class("drawing-controls")], [
    html.div([attr.class("player-row")], [
      view_transport(model),
      view_drawing_select(model),
    ]),
    html.div([attr.class("sliders-row")], [
      view_slider(
        "Shape",
        "Value passed to draw as shape_slider, from 0 to 100",
        "shape-slider",
        int.to_string(min_shape),
        int.to_string(max_shape),
        "1",
        int.to_string(model.shape_slider),
        int.to_string(model.shape_slider),
        SetShapeSlider,
        SetShapeSlider,
      ),
      view_slider(
        "Speed",
        "Animation speed. 1 is normal, 0 pauses, and negative plays backward",
        "speed-slider",
        format_tenths(speed_tenths(min_speed)),
        format_tenths(speed_tenths(max_speed)),
        "0.1",
        speed_label,
        speed_label <> "×",
        SetSpeed,
        SetSpeed,
      ),
    ]),
    html.div([attr.class("sliders-row")], [
      view_slider(
        "Duration",
        "How long the drawing takes to play, in seconds, at speed 1",
        "duration-slider",
        format_tenths(duration_tenths(min_duration)),
        format_tenths(duration_tenths(max_duration)),
        "0.1",
        duration_label,
        duration_label <> "s",
        SetDuration,
        SetDuration,
      ),
      view_slider(
        "Scrub",
        "Jump to this fraction of the animation and show that frame",
        "scrub-slider",
        int.to_string(min_scrub),
        int.to_string(max_scrub),
        "1",
        scrub_label,
        scrub_label <> "%",
        SetScrub,
        ReleaseScrub,
      ),
    ]),
  ])
}

fn view_transport(model: Model) -> Element(Msg) {
  let #(label, glyph) = case model.paused {
    True -> #("Play", play_icon())
    False -> #("Pause", pause_icon())
  }
  html.div([attr.class("transport")], [
    html.button(
      [
        attr.class("transport-btn play-btn"),
        attr.type_("button"),
        attr.attribute("data-test-id", "play-toggle"),
        attr.attribute("aria-label", label),
        attr.attribute("title", label),
        event.on_click(TogglePlay),
      ],
      [glyph],
    ),
    html.button(
      [
        attr.class("transport-btn reset-btn"),
        attr.type_("button"),
        attr.attribute("data-test-id", "reset-clock"),
        attr.attribute("aria-label", "Reset"),
        attr.attribute("title", "Jump back to the start of the drawing"),
        event.on_click(ResetClock),
      ],
      [reset_icon(), html.span([attr.class("btn-label")], [html.text("Reset")])],
    ),
  ])
}

fn icon(name: String, d: String) -> Element(Msg) {
  svg.svg(
    [
      attr.class("icon " <> name),
      attr.attribute("viewBox", "0 0 24 24"),
      attr.attribute("aria-hidden", "true"),
    ],
    [
      svg.path([
        attr.attribute("d", d),
        attr.attribute("fill", "currentColor"),
      ]),
    ],
  )
}

fn play_icon() -> Element(Msg) {
  icon("play-glyph", "M8 5v14l11-7z")
}

fn pause_icon() -> Element(Msg) {
  icon("pause-glyph", "M6 5h4v14H6zM14 5h4v14h-4z")
}

fn reset_icon() -> Element(Msg) {
  icon("reset-glyph", "M12 5V2L7 7l5 5V8a6 6 0 1 1-6 6H4a8 8 0 1 0 8-8z")
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  html.label([attr.class("control drawing-control")], [
    html.span([attr.class("control-name")], [html.text("Drawing")]),
    // Rebuild the menu whenever the open drawing changes. Setting the select's
    // value before its options exist makes the browser keep the first entry, so
    // the open drawing is marked with selected on its option instead.
    keyed.div([attr.class("drawing-menu")], [
      #(
        model.library.current <> ":" <> int.to_string(model.menu_epoch),
        html.select(
          [
            attr.class("drawing-select"),
            attr.attribute("title", "Choose a drawing, or create a new one"),
            attr.attribute("data-test-id", "drawing-select"),
            event.on_change(SelectDrawing),
          ],
          list.map(model.library.drawings, fn(drawing) {
            html.option(
              [
                attr.value(drawing.name),
                attr.selected(drawing.name == model.library.current),
              ],
              drawing.name,
            )
          })
            |> list.append([
              html.option([attr.value(new_drawing_option)], new_drawing_option),
            ]),
        ),
      ),
    ]),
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
  on_commit: fn(String) -> Msg,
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
      event.on_change(on_commit),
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
fn view_mode_switch(model: Model) -> Element(Msg) {
  html.div([attr.class("mode-switch"), attr.attribute("role", "group")], [
    mode_button("Drawing", model.mode == Drawing, EnterDrawing),
    mode_button("Game", model.mode == Game, EnterGame),
  ])
}

fn mode_button(label: String, on: Bool, msg: Msg) -> Element(Msg) {
  let class_name = case on {
    True -> "mode-btn is-active"
    False -> "mode-btn"
  }
  html.button(
    [
      attr.class(class_name),
      attr.type_("button"),
      attr.attribute("aria-pressed", case on {
        True -> "true"
        False -> "false"
      }),
      event.on_click(msg),
    ],
    [html.text(label)],
  )
}

fn view_game_bar(model: Model) -> Element(Msg) {
  html.div([attr.class("game-bar"), attr.attribute("role", "status")], [
    html.span([attr.class("hearts")], [
      html.span([attr.class("control-name")], [html.text("Asta")]),
      html.span([attr.class("heart-marks")], [
        html.text(heart_row(model.hearts, 3)),
      ]),
    ]),
    html.span([attr.class("ladros-pips")], [
      html.span([attr.class("control-name")], [html.text("Ladros")]),
      html.span([attr.class("pip-marks")], [
        html.text(pip_row(5 - model.hits, 5)),
      ]),
    ]),
    html.span([attr.class("game-hint")], [
      html.text(
        "W or ↑ up, S or ↓ down, A or ← left, D or → right, Space swings",
      ),
    ]),
    view_difficulty(model),
    case model.hard {
      True ->
        html.span([attr.class("game-round")], [
          html.text("Round " <> int.to_string(model.round)),
        ])
      False -> element.none()
    },
    view_game_reset(),
  ])
}

fn view_game_reset() -> Element(Msg) {
  html.button(
    [
      attr.class("transport-btn reset-btn"),
      attr.type_("button"),
      attr.attribute("data-test-id", "reset-game"),
      attr.attribute("aria-label", "Reset"),
      attr.attribute("title", "Back to round 1. Clears the stacked speeds."),
      event.on_click(GameReset),
    ],
    [reset_icon(), html.span([attr.class("btn-label")], [html.text("Reset")])],
  )
}

fn view_difficulty(model: Model) -> Element(Msg) {
  let class_name = case model.hard {
    True -> "difficulty-switch is-on"
    False -> "difficulty-switch"
  }
  let pressed = case model.hard {
    True -> "true"
    False -> "false"
  }
  html.button(
    [
      attr.class(class_name),
      attr.type_("button"),
      attr.attribute("role", "switch"),
      attr.attribute("aria-checked", pressed),
      attr.attribute(
        "title",
        "Continue after a win starts a faster round. Try Again replays this round. Caps at round 10.",
      ),
      event.on_click(ToggleHard),
    ],
    [
      html.span([attr.class("difficulty-knob")], []),
      html.span([attr.class("control-name")], [html.text("Difficulty")]),
    ],
  )
}

fn heart_row(filled: Int, left: Int) -> String {
  case left {
    0 -> ""
    _ ->
      case filled > 0 {
        True -> "♥ " <> heart_row(filled - 1, left - 1)
        False -> "♡ " <> heart_row(filled, left - 1)
      }
  }
}

fn pip_row(filled: Int, left: Int) -> String {
  case left {
    0 -> ""
    _ ->
      case filled > 0 {
        True -> "● " <> pip_row(filled - 1, left - 1)
        False -> "○ " <> pip_row(filled, left - 1)
      }
  }
}

fn view_game_overlay(model: Model) -> Element(Msg) {
  case model.mode, model.game_status {
    Game, "lost" ->
      game_card("defeated", "Defeated", "Ladros hit you three times.", [
        overlay_button("game-retry", "Try Again", GameTryAgain),
        overlay_button("game-reset", "Reset", GameReset),
      ])
    Game, "won" ->
      game_card("victory", "Victory", "You cut Ladros down.", [
        overlay_button("game-continue", "Continue", GameContinue),
        overlay_button("game-reset", "Reset", GameReset),
      ])
    Game, "beat" ->
      game_card("victory", "Beat", "You beat Ladros.", [
        overlay_button("game-continue", "Continue", GameContinue),
        overlay_button("game-reset", "Reset", GameReset),
      ])
    Game, "finale" -> view_finale()
    _, _ -> element.none()
  }
}

fn view_finale() -> Element(Msg) {
  html.div([attr.class("game-overlay finale")], [
    html.div([attr.class("finale-banner")], [
      html.h2([attr.class("game-card-title")], [html.text("Victory")]),
      html.p([attr.class("game-card-detail")], [
        html.text("Asta cleared level 10."),
      ]),
    ]),
    html.div([attr.class("finale-actions")], [
      overlay_button(
        "game-continue finale-continue",
        "Would you like to continue?",
        GameContinue,
      ),
    ]),
  ])
}

fn game_card(
  kind: String,
  title: String,
  detail: String,
  actions: List(Element(Msg)),
) -> Element(Msg) {
  html.div([attr.class("game-overlay")], [
    html.div([attr.class("game-card " <> kind)], [
      html.h2([attr.class("game-card-title")], [html.text(title)]),
      html.p([attr.class("game-card-detail")], [html.text(detail)]),
      html.div([attr.class("game-card-actions")], actions),
    ]),
  ])
}

fn overlay_button(class_name: String, label: String, msg: Msg) -> Element(Msg) {
  html.button(
    [
      attr.class("transport-btn reset-btn " <> class_name),
      attr.type_("button"),
      event.on_click(msg),
    ],
    [html.text(label)],
  )
}

fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.mode {
    Game -> element.none()
    Drawing -> view_reveal_code_drawing(model)
  }
}

fn view_reveal_code_drawing(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("Show code")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
