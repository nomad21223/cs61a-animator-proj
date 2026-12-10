//# sourceMappingURL=app.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import * as $lustre from "../lustre/lustre.mjs";
import * as $attr from "../lustre/lustre/attribute.mjs";
import * as $effect from "../lustre/lustre/effect.mjs";
import * as $element from "../lustre/lustre/element.mjs";
import * as $html from "../lustre/lustre/element/html.mjs";
import * as $keyed from "../lustre/lustre/element/keyed.mjs";
import * as $svg from "../lustre/lustre/element/svg.mjs";
import * as $event from "../lustre/lustre/event.mjs";
import * as $builtins from "./builtins.mjs";
import * as $data from "./data.mjs";
import * as $drawing from "./drawing.mjs";
import * as $editor from "./editor.mjs";
import * as $errors from "./errors.mjs";
import * as $game from "./game.mjs";
import {
  Ok,
  Error,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  makeError,
} from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $render from "./render.mjs";
import * as $shape from "./shape.mjs";

const FILEPATH = "src/app.gleam";

export class Model extends $CustomType {
  constructor(source, code_open, error, shape_slider, speed, duration, duration_custom, scrub, scrubbing, paused, library, menu_epoch, mode, game_status, hearts, hits, hard, round) {
    super();
    this.source = source;
    this.code_open = code_open;
    this.error = error;
    this.shape_slider = shape_slider;
    this.speed = speed;
    this.duration = duration;
    this.duration_custom = duration_custom;
    this.scrub = scrub;
    this.scrubbing = scrubbing;
    this.paused = paused;
    this.library = library;
    this.menu_epoch = menu_epoch;
    this.mode = mode;
    this.game_status = game_status;
    this.hearts = hearts;
    this.hits = hits;
    this.hard = hard;
    this.round = round;
  }
}
export const Model$Model = (source, code_open, error, shape_slider, speed, duration, duration_custom, scrub, scrubbing, paused, library, menu_epoch, mode, game_status, hearts, hits, hard, round) =>
  new Model(source,
  code_open,
  error,
  shape_slider,
  speed,
  duration,
  duration_custom,
  scrub,
  scrubbing,
  paused,
  library,
  menu_epoch,
  mode,
  game_status,
  hearts,
  hits,
  hard,
  round);
export const Model$isModel = (value) => value instanceof Model;
export const Model$Model$source = (value) => value.source;
export const Model$Model$0 = (value) => value.source;
export const Model$Model$code_open = (value) => value.code_open;
export const Model$Model$1 = (value) => value.code_open;
export const Model$Model$error = (value) => value.error;
export const Model$Model$2 = (value) => value.error;
export const Model$Model$shape_slider = (value) => value.shape_slider;
export const Model$Model$3 = (value) => value.shape_slider;
export const Model$Model$speed = (value) => value.speed;
export const Model$Model$4 = (value) => value.speed;
export const Model$Model$duration = (value) => value.duration;
export const Model$Model$5 = (value) => value.duration;
export const Model$Model$duration_custom = (value) => value.duration_custom;
export const Model$Model$6 = (value) => value.duration_custom;
export const Model$Model$scrub = (value) => value.scrub;
export const Model$Model$7 = (value) => value.scrub;
export const Model$Model$scrubbing = (value) => value.scrubbing;
export const Model$Model$8 = (value) => value.scrubbing;
export const Model$Model$paused = (value) => value.paused;
export const Model$Model$9 = (value) => value.paused;
export const Model$Model$library = (value) => value.library;
export const Model$Model$10 = (value) => value.library;
export const Model$Model$menu_epoch = (value) => value.menu_epoch;
export const Model$Model$11 = (value) => value.menu_epoch;
export const Model$Model$mode = (value) => value.mode;
export const Model$Model$12 = (value) => value.mode;
export const Model$Model$game_status = (value) => value.game_status;
export const Model$Model$13 = (value) => value.game_status;
export const Model$Model$hearts = (value) => value.hearts;
export const Model$Model$14 = (value) => value.hearts;
export const Model$Model$hits = (value) => value.hits;
export const Model$Model$15 = (value) => value.hits;
export const Model$Model$hard = (value) => value.hard;
export const Model$Model$16 = (value) => value.hard;
export const Model$Model$round = (value) => value.round;
export const Model$Model$17 = (value) => value.round;

export class Drawing extends $CustomType {}
export const Mode$Drawing$const = new Drawing();
export const Mode$Drawing = () => Mode$Drawing$const;
export const Mode$isDrawing = (value) => value instanceof Drawing;

export class Game extends $CustomType {}
export const Mode$Game$const = new Game();
export const Mode$Game = () => Mode$Game$const;
export const Mode$isGame = (value) => value instanceof Game;

export class SetCode extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetCode = ($0) => new SetCode($0);
export const Msg$isSetCode = (value) => value instanceof SetCode;
export const Msg$SetCode$0 = (value) => value[0];

export class ToggleCode extends $CustomType {}
export const Msg$ToggleCode$const = new ToggleCode();
export const Msg$ToggleCode = () => Msg$ToggleCode$const;
export const Msg$isToggleCode = (value) => value instanceof ToggleCode;

export class SetShapeSlider extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetShapeSlider = ($0) => new SetShapeSlider($0);
export const Msg$isSetShapeSlider = (value) => value instanceof SetShapeSlider;
export const Msg$SetShapeSlider$0 = (value) => value[0];

export class SetSpeed extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetSpeed = ($0) => new SetSpeed($0);
export const Msg$isSetSpeed = (value) => value instanceof SetSpeed;
export const Msg$SetSpeed$0 = (value) => value[0];

export class SetDuration extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetDuration = ($0) => new SetDuration($0);
export const Msg$isSetDuration = (value) => value instanceof SetDuration;
export const Msg$SetDuration$0 = (value) => value[0];

export class SetScrub extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetScrub = ($0) => new SetScrub($0);
export const Msg$isSetScrub = (value) => value instanceof SetScrub;
export const Msg$SetScrub$0 = (value) => value[0];

export class ReleaseScrub extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$ReleaseScrub = ($0) => new ReleaseScrub($0);
export const Msg$isReleaseScrub = (value) => value instanceof ReleaseScrub;
export const Msg$ReleaseScrub$0 = (value) => value[0];

export class ClockAt extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$ClockAt = ($0) => new ClockAt($0);
export const Msg$isClockAt = (value) => value instanceof ClockAt;
export const Msg$ClockAt$0 = (value) => value[0];

export class NoteTimeline extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$NoteTimeline = ($0) => new NoteTimeline($0);
export const Msg$isNoteTimeline = (value) => value instanceof NoteTimeline;
export const Msg$NoteTimeline$0 = (value) => value[0];

export class TogglePlay extends $CustomType {}
export const Msg$TogglePlay$const = new TogglePlay();
export const Msg$TogglePlay = () => Msg$TogglePlay$const;
export const Msg$isTogglePlay = (value) => value instanceof TogglePlay;

export class ResetClock extends $CustomType {}
export const Msg$ResetClock$const = new ResetClock();
export const Msg$ResetClock = () => Msg$ResetClock$const;
export const Msg$isResetClock = (value) => value instanceof ResetClock;

export class SelectDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectDrawing = ($0) => new SelectDrawing($0);
export const Msg$isSelectDrawing = (value) => value instanceof SelectDrawing;
export const Msg$SelectDrawing$0 = (value) => value[0];

export class CreateDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$CreateDrawing = ($0) => new CreateDrawing($0);
export const Msg$isCreateDrawing = (value) => value instanceof CreateDrawing;
export const Msg$CreateDrawing$0 = (value) => value[0];

export class Opened extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$Opened = ($0) => new Opened($0);
export const Msg$isOpened = (value) => value instanceof Opened;
export const Msg$Opened$0 = (value) => value[0];

export class EnterDrawing extends $CustomType {}
export const Msg$EnterDrawing$const = new EnterDrawing();
export const Msg$EnterDrawing = () => Msg$EnterDrawing$const;
export const Msg$isEnterDrawing = (value) => value instanceof EnterDrawing;

export class EnterGame extends $CustomType {}
export const Msg$EnterGame$const = new EnterGame();
export const Msg$EnterGame = () => Msg$EnterGame$const;
export const Msg$isEnterGame = (value) => value instanceof EnterGame;

export class GameReport extends $CustomType {
  constructor($0, $1, $2, $3) {
    super();
    this[0] = $0;
    this[1] = $1;
    this[2] = $2;
    this[3] = $3;
  }
}
export const Msg$GameReport = ($0, $1, $2, $3) =>
  new GameReport($0, $1, $2, $3);
export const Msg$isGameReport = (value) => value instanceof GameReport;
export const Msg$GameReport$0 = (value) => value[0];
export const Msg$GameReport$1 = (value) => value[1];
export const Msg$GameReport$2 = (value) => value[2];
export const Msg$GameReport$3 = (value) => value[3];

export class GameReset extends $CustomType {}
export const Msg$GameReset$const = new GameReset();
export const Msg$GameReset = () => Msg$GameReset$const;
export const Msg$isGameReset = (value) => value instanceof GameReset;

export class GameContinue extends $CustomType {}
export const Msg$GameContinue$const = new GameContinue();
export const Msg$GameContinue = () => Msg$GameContinue$const;
export const Msg$isGameContinue = (value) => value instanceof GameContinue;

export class GameTryAgain extends $CustomType {}
export const Msg$GameTryAgain$const = new GameTryAgain();
export const Msg$GameTryAgain = () => Msg$GameTryAgain$const;
export const Msg$isGameTryAgain = (value) => value instanceof GameTryAgain;

export class ToggleHard extends $CustomType {}
export const Msg$ToggleHard$const = new ToggleHard();
export const Msg$ToggleHard = () => Msg$ToggleHard$const;
export const Msg$isToggleHard = (value) => value instanceof ToggleHard;

const stroke_color = "#e8d8b0";

const speed_tenths_max = 50;

const speed_tenths_min = -50;

const duration_tenths_max = 1200;

const duration_tenths_min = 5;

const max_scrub = 100;

const min_scrub = 0;

const max_shape = 100;

const min_shape = 0;

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n";

const new_drawing_option = "New drawing…";

const max_duration = 120.0;

const min_duration = 0.5;

const max_speed = 5.0;

const min_speed = -5.0;

/**
 * Your app's public address, once you've deployed it in Problem 13, such as
 * "https://your-username.github.io/animator/".
 */
export const public_url = "https://nomad21223.github.io/cs61a-animator-proj/";

/**
 * Set to True if you would like your app's URL included in the course gallery.
 */
export const include_app_in_gallery = true;

/**
 * A link to your video from Problem 14, which anyone with the link can watch.
 */
export const video_url = "https://drive.google.com/file/d/1KrGPX5vNvLKpqpCIFFvz1N9vJp_sIHFF/view?usp=sharing";

/**
 * Set to True if you would like your video included in the course gallery.
 */
export const include_video_in_gallery = false;

export function init(_) {
  let library = $data.load();
  let source = $data.current_source(library);
  return [
    new Model(
      source,
      true,
      "",
      0,
      1.0,
      1.0,
      false,
      0,
      false,
      false,
      library,
      0,
      Mode$Drawing$const,
      "play",
      3,
      0,
      false,
      1,
    ),
    $effect.batch(
      listPrepend(
        $editor.mount(source, (var0) => { return new SetCode(var0); }),
        listPrepend(
          $effect.from((dispatch) => { return dispatch(new Opened(source)); }),
          listPrepend(
            $effect.from(
              (dispatch) => {
                return $render.watch_clock(
                  (pct) => { return dispatch(new ClockAt(pct)); },
                );
              },
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ),
  ];
}

function run_source(shape_slider, source) {
  let $ = $parser.parse_program(source, $builtins.global_frame());
  if ($ instanceof Ok) {
    let program = $[0];
    let _pipe = $drawing.try_draw(shape_slider, program);
    return $result.map_error(_pipe, $errors.error_message);
  } else {
    return $;
  }
}

function rate_of(model) {
  let $ = model.paused;
  if ($) {
    return 0.0;
  } else {
    return model.speed;
  }
}

function show_drawing(paths, speed, duration, restart) {
  return $effect.from(
    (dispatch) => {
      let _pipe = $list.map(
        paths,
        (path) => { return $render.render_path(path, stroke_color); },
      );
      $render.set_drawing(_pipe);
      $render.set_speed(speed);
      $render.set_duration(duration);
      if (restart) {
        $render.reset_clock();
      } else {
        undefined;
      }
      return dispatch(new NoteTimeline($render.timeline_seconds()));
    },
  );
}

function playback_duration(model) {
  let $ = model.duration_custom;
  if ($) {
    return model.duration;
  } else {
    return 0.0;
  }
}

function speed_tenths(rate) {
  let _pipe = $float.round(rate * 10.0);
  return $int.clamp(_pipe, speed_tenths_min, speed_tenths_max);
}

function duration_tenths(seconds) {
  let _pipe = $float.round(seconds * 10.0);
  return $int.clamp(_pipe, duration_tenths_min, duration_tenths_max);
}

function seconds_on_slider(seconds) {
  return $int.to_float(duration_tenths(seconds)) / 10.0;
}

function parse_rate(text) {
  let $ = $float.parse(text);
  if ($ instanceof Ok) {
    return $;
  } else {
    let $1 = $int.parse(text);
    if ($1 instanceof Ok) {
      let n = $1[0];
      return new Ok($int.to_float(n));
    } else {
      return new Error(undefined);
    }
  }
}

function parse_scrub(text) {
  let $ = parse_rate(text);
  if ($ instanceof Ok) {
    let raw = $[0];
    return new Ok(
      (() => {
        let _pipe = $float.round(raw);
        return $int.clamp(_pipe, min_scrub, max_scrub);
      })(),
    );
  } else {
    return new Error(undefined);
  }
}

function clear_drawing(speed) {
  return $effect.from(
    (_) => {
      $render.set_drawing($List$Empty$const);
      $render.set_speed(speed);
      return $render.reset_clock();
    },
  );
}

function apply_source(model, source, clear_on_error, remount) {
  let library = $data.with_source(model.library, source);
  let model$1 = new Model(
    source,
    model.code_open,
    model.error,
    model.shape_slider,
    model.speed,
    model.duration,
    model.duration_custom,
    model.scrub,
    model.scrubbing,
    model.paused,
    library,
    model.menu_epoch,
    model.mode,
    model.game_status,
    model.hearts,
    model.hits,
    model.hard,
    model.round,
  );
  let _block;
  let $1 = run_source(model$1.shape_slider, source);
  if ($1 instanceof Ok) {
    let paths = $1[0];
    _block = [
      new Model(
        model$1.source,
        model$1.code_open,
        "",
        model$1.shape_slider,
        model$1.speed,
        model$1.duration,
        model$1.duration_custom,
        0,
        false,
        model$1.paused,
        model$1.library,
        model$1.menu_epoch,
        model$1.mode,
        model$1.game_status,
        model$1.hearts,
        model$1.hits,
        model$1.hard,
        model$1.round,
      ),
      show_drawing(paths, rate_of(model$1), playback_duration(model$1), true),
    ];
  } else {
    let message = $1[0];
    let _block$1;
    if (clear_on_error) {
      _block$1 = clear_drawing(rate_of(model$1));
    } else {
      _block$1 = $effect.none();
    }
    let draw = _block$1;
    let _block$2;
    if (clear_on_error) {
      _block$2 = new Model(
        model$1.source,
        model$1.code_open,
        message,
        model$1.shape_slider,
        model$1.speed,
        model$1.duration,
        model$1.duration_custom,
        0,
        false,
        model$1.paused,
        model$1.library,
        model$1.menu_epoch,
        model$1.mode,
        model$1.game_status,
        model$1.hearts,
        model$1.hits,
        model$1.hard,
        model$1.round,
      );
    } else {
      _block$2 = new Model(
        model$1.source,
        model$1.code_open,
        message,
        model$1.shape_slider,
        model$1.speed,
        model$1.duration,
        model$1.duration_custom,
        model$1.scrub,
        model$1.scrubbing,
        model$1.paused,
        model$1.library,
        model$1.menu_epoch,
        model$1.mode,
        model$1.game_status,
        model$1.hearts,
        model$1.hits,
        model$1.hard,
        model$1.round,
      );
    }
    let model$2 = _block$2;
    _block = [model$2, draw];
  }
  let $ = _block;
  let model$2 = $[0];
  let draw = $[1];
  let _block$1;
  if (remount) {
    _block$1 = $editor.mount(source, (var0) => { return new SetCode(var0); });
  } else {
    _block$1 = $effect.none();
  }
  let mount = _block$1;
  return [
    model$2,
    $effect.batch(
      listPrepend(
        $effect.from((_) => { return $data.save(library); }),
        listPrepend(mount, listPrepend(draw, $List$Empty$const)),
      ),
    ),
  ];
}

function open_named(model, name) {
  let $ = name === model.library.current;
  if ($) {
    return [model, $effect.none()];
  } else {
    let $1 = $data.focus(model.library, name);
    if ($1 instanceof Ok) {
      let library = $1[0];
      let source = $data.current_source(library);
      return apply_source(
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        source,
        true,
        true,
      );
    } else {
      return [model, $effect.none()];
    }
  }
}

function format_tenths(tenths) {
  let _block;
  let $ = tenths < 0;
  if ($) {
    _block = "-";
  } else {
    _block = "";
  }
  let sign = _block;
  let abs = $int.absolute_value(tenths);
  return ((sign + $int.to_string(globalThis.Math.trunc(abs / 10))) + ".") + $int.to_string(
    abs % 10,
  );
}

export function update(model, msg) {
  if (msg instanceof SetCode) {
    let text = msg[0];
    return apply_source(model, text, false, false);
  } else if (msg instanceof ToggleCode) {
    return [
      new Model(
        model.source,
        !model.code_open,
        model.error,
        model.shape_slider,
        model.speed,
        model.duration,
        model.duration_custom,
        model.scrub,
        model.scrubbing,
        model.paused,
        model.library,
        model.menu_epoch,
        model.mode,
        model.game_status,
        model.hearts,
        model.hits,
        model.hard,
        model.round,
      ),
      $effect.none(),
    ];
  } else if (msg instanceof SetShapeSlider) {
    let text = msg[0];
    let $ = $int.parse(text);
    if ($ instanceof Ok) {
      let raw = $[0];
      let shape_slider = $int.clamp(raw, min_shape, max_shape);
      let $1 = run_source(shape_slider, model.source);
      if ($1 instanceof Ok) {
        let paths = $1[0];
        return [
          new Model(
            model.source,
            model.code_open,
            "",
            shape_slider,
            model.speed,
            model.duration,
            model.duration_custom,
            model.scrub,
            model.scrubbing,
            model.paused,
            model.library,
            model.menu_epoch,
            model.mode,
            model.game_status,
            model.hearts,
            model.hits,
            model.hard,
            model.round,
          ),
          show_drawing(paths, rate_of(model), playback_duration(model), false),
        ];
      } else {
        let message = $1[0];
        return [
          new Model(
            model.source,
            model.code_open,
            message,
            shape_slider,
            model.speed,
            model.duration,
            model.duration_custom,
            model.scrub,
            model.scrubbing,
            model.paused,
            model.library,
            model.menu_epoch,
            model.mode,
            model.game_status,
            model.hearts,
            model.hits,
            model.hard,
            model.round,
          ),
          $effect.none(),
        ];
      }
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetSpeed) {
    let text = msg[0];
    let $ = parse_rate(text);
    if ($ instanceof Ok) {
      let rate = $[0];
      let tenths = speed_tenths(rate);
      let speed = $int.to_float(tenths) / 10.0;
      let _block;
      let $1 = model.paused;
      if ($1) {
        _block = 0.0;
      } else {
        _block = speed;
      }
      let send = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from((_) => { return $render.set_speed(send); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetDuration) {
    let text = msg[0];
    let $ = parse_rate(text);
    if ($ instanceof Ok) {
      let seconds = $[0];
      let duration = seconds_on_slider(seconds);
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          duration,
          true,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from((_) => { return $render.set_duration(duration); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetScrub) {
    let text = msg[0];
    let $ = parse_scrub(text);
    if ($ instanceof Ok) {
      let scrub = $[0];
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          scrub,
          true,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from(
          (_) => { return $render.seek_fraction($int.to_float(scrub) / 100.0); },
        ),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof ReleaseScrub) {
    let text = msg[0];
    let $ = parse_scrub(text);
    if ($ instanceof Ok) {
      let scrub = $[0];
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          scrub,
          false,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from(
          (_) => { return $render.seek_fraction($int.to_float(scrub) / 100.0); },
        ),
      ];
    } else {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          false,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.none(),
      ];
    }
  } else if (msg instanceof ClockAt) {
    let pct = msg[0];
    let pct$1 = $int.clamp(pct, min_scrub, max_scrub);
    let $ = model.scrubbing || (model.scrub === pct$1);
    if ($) {
      return [model, $effect.none()];
    } else {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          pct$1,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.none(),
      ];
    }
  } else if (msg instanceof NoteTimeline) {
    let seconds = msg[0];
    let $ = model.duration_custom;
    if ($) {
      return [model, $effect.none()];
    } else {
      let duration = seconds_on_slider(seconds);
      let $1 = duration_tenths(model.duration) === duration_tenths(duration);
      if ($1) {
        return [model, $effect.none()];
      } else {
        return [
          new Model(
            model.source,
            model.code_open,
            model.error,
            model.shape_slider,
            model.speed,
            duration,
            model.duration_custom,
            model.scrub,
            model.scrubbing,
            model.paused,
            model.library,
            model.menu_epoch,
            model.mode,
            model.game_status,
            model.hearts,
            model.hits,
            model.hard,
            model.round,
          ),
          $effect.from((_) => { return $render.set_duration(duration); }),
        ];
      }
    }
  } else if (msg instanceof TogglePlay) {
    let $ = model.paused;
    if ($) {
      let _block;
      let $1 = model.speed === 0.0;
      if ($1) {
        _block = 1.0;
      } else {
        _block = model.speed;
      }
      let speed = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          false,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from((_) => { return $render.set_speed(speed); }),
      ];
    } else {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          true,
          model.library,
          model.menu_epoch,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from((_) => { return $render.set_speed(0.0); }),
      ];
    }
  } else if (msg instanceof ResetClock) {
    return [
      new Model(
        model.source,
        model.code_open,
        model.error,
        model.shape_slider,
        model.speed,
        model.duration,
        model.duration_custom,
        0,
        false,
        model.paused,
        model.library,
        model.menu_epoch,
        model.mode,
        model.game_status,
        model.hearts,
        model.hits,
        model.hard,
        model.round,
      ),
      $effect.from((_) => { return $render.reset_clock(); }),
    ];
  } else if (msg instanceof SelectDrawing) {
    let value = msg[0];
    let $ = value === new_drawing_option;
    if ($) {
      return [
        model,
        $effect.from(
          (dispatch) => {
            return dispatch(new CreateDrawing($data.prompt_drawing_name()));
          },
        ),
      ];
    } else {
      return open_named(model, value);
    }
  } else if (msg instanceof CreateDrawing) {
    let raw = msg[0];
    let name = $string.trim(raw);
    let $ = (name === "") || (name === new_drawing_option);
    if ($) {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch + 1,
          model.mode,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.none(),
      ];
    } else {
      let library = $data.ensure(model.library, name, default_code);
      let source = $data.current_source(library);
      let $1 = (library.current === model.library.current) && (source === model.source);
      if ($1) {
        return [
          new Model(
            model.source,
            model.code_open,
            model.error,
            model.shape_slider,
            model.speed,
            model.duration,
            model.duration_custom,
            model.scrub,
            model.scrubbing,
            model.paused,
            model.library,
            model.menu_epoch + 1,
            model.mode,
            model.game_status,
            model.hearts,
            model.hits,
            model.hard,
            model.round,
          ),
          $effect.none(),
        ];
      } else {
        return apply_source(
          new Model(
            model.source,
            model.code_open,
            model.error,
            model.shape_slider,
            model.speed,
            model.duration,
            model.duration_custom,
            model.scrub,
            model.scrubbing,
            model.paused,
            library,
            model.menu_epoch,
            model.mode,
            model.game_status,
            model.hearts,
            model.hits,
            model.hard,
            model.round,
          ),
          source,
          true,
          true,
        );
      }
    }
  } else if (msg instanceof Opened) {
    let source = msg[0];
    return apply_source(model, source, true, false);
  } else if (msg instanceof EnterDrawing) {
    let $ = model.mode;
    if ($ instanceof Drawing) {
      return [model, $effect.none()];
    } else {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          Mode$Drawing$const,
          model.game_status,
          model.hearts,
          model.hits,
          model.hard,
          model.round,
        ),
        $effect.from(
          (_) => {
            $game.stop();
            return $render.set_speed(rate_of(model));
          },
        ),
      ];
    }
  } else if (msg instanceof EnterGame) {
    let $ = model.mode;
    if ($ instanceof Drawing) {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          Mode$Game$const,
          "play",
          3,
          0,
          model.hard,
          1,
        ),
        $effect.from(
          (dispatch) => {
            $render.set_speed(0.0);
            $game.start(
              (status, hearts, hits, round) => {
                return dispatch(new GameReport(status, hearts, hits, round));
              },
            );
            return $game.set_hard(model.hard);
          },
        ),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof GameReport) {
    let status = msg[0];
    let hearts = msg[1];
    let hits = msg[2];
    let round = msg[3];
    let $ = model.mode;
    if ($ instanceof Drawing) {
      return [model, $effect.none()];
    } else {
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          status,
          hearts,
          hits,
          model.hard,
          round,
        ),
        $effect.none(),
      ];
    }
  } else if (msg instanceof GameReset) {
    return [
      new Model(
        model.source,
        model.code_open,
        model.error,
        model.shape_slider,
        model.speed,
        model.duration,
        model.duration_custom,
        model.scrub,
        model.scrubbing,
        model.paused,
        model.library,
        model.menu_epoch,
        model.mode,
        "play",
        3,
        0,
        model.hard,
        1,
      ),
      $effect.from((_) => { return $game.reset(); }),
    ];
  } else if (msg instanceof GameContinue) {
    let $ = model.game_status;
    if ($ === "won") {
      let _block;
      let $1 = model.hard;
      if ($1) {
        _block = model.round + 1;
      } else {
        _block = 1;
      }
      let round = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          "play",
          3,
          0,
          model.hard,
          round,
        ),
        $effect.from((_) => { return $game.continue_round(); }),
      ];
    } else if ($ === "beat") {
      let _block;
      let $1 = model.hard;
      if ($1) {
        _block = model.round + 1;
      } else {
        _block = 1;
      }
      let round = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          "play",
          3,
          0,
          model.hard,
          round,
        ),
        $effect.from((_) => { return $game.continue_round(); }),
      ];
    } else if ($ === "finale") {
      let _block;
      let $1 = model.hard;
      if ($1) {
        _block = model.round + 1;
      } else {
        _block = 1;
      }
      let round = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          "play",
          3,
          0,
          model.hard,
          round,
        ),
        $effect.from((_) => { return $game.continue_round(); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof GameTryAgain) {
    let $ = model.game_status;
    if ($ === "lost") {
      let _block;
      let $1 = model.hard;
      if ($1) {
        _block = model.round;
      } else {
        _block = 1;
      }
      let round = _block;
      return [
        new Model(
          model.source,
          model.code_open,
          model.error,
          model.shape_slider,
          model.speed,
          model.duration,
          model.duration_custom,
          model.scrub,
          model.scrubbing,
          model.paused,
          model.library,
          model.menu_epoch,
          model.mode,
          "play",
          3,
          0,
          model.hard,
          round,
        ),
        $effect.from((_) => { return $game.try_again(); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else {
    let hard = !model.hard;
    return [
      new Model(
        model.source,
        model.code_open,
        model.error,
        model.shape_slider,
        model.speed,
        model.duration,
        model.duration_custom,
        model.scrub,
        model.scrubbing,
        model.paused,
        model.library,
        model.menu_epoch,
        model.mode,
        model.game_status,
        model.hearts,
        model.hits,
        hard,
        model.round,
      ),
      $effect.from((_) => { return $game.set_hard(hard); }),
    ];
  }
}

function view_slider(
  name,
  title,
  test_id,
  min,
  max,
  step,
  value,
  readout,
  on_input,
  on_commit
) {
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-head"), $List$Empty$const),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("control-name"), $List$Empty$const),
            listPrepend($html.text(name), $List$Empty$const),
          ),
          listPrepend(
            $html.span(
              listPrepend($attr.class$("control-value"), $List$Empty$const),
              listPrepend($html.text(readout), $List$Empty$const),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.input(
          listPrepend(
            $attr.class$("slider"),
            listPrepend(
              $attr.type_("range"),
              listPrepend(
                $attr.min(min),
                listPrepend(
                  $attr.max(max),
                  listPrepend(
                    $attr.step(step),
                    listPrepend(
                      $attr.value(value),
                      listPrepend(
                        $attr.attribute("title", title),
                        listPrepend(
                          $attr.attribute("data-test-id", test_id),
                          listPrepend(
                            $event.on_input(on_input),
                            listPrepend(
                              $event.on_change(on_commit),
                              $List$Empty$const,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_drawing_select(model) {
  return $html.label(
    listPrepend($attr.class$("control drawing-control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-name"), $List$Empty$const),
        listPrepend($html.text("Drawing"), $List$Empty$const),
      ),
      listPrepend(
        $keyed.div(
          listPrepend($attr.class$("drawing-menu"), $List$Empty$const),
          listPrepend(
            [
              (model.library.current + ":") + $int.to_string(model.menu_epoch),
              $html.select(
                listPrepend(
                  $attr.class$("drawing-select"),
                  listPrepend(
                    $attr.attribute(
                      "title",
                      "Choose a drawing, or create a new one",
                    ),
                    listPrepend(
                      $attr.attribute("data-test-id", "drawing-select"),
                      listPrepend(
                        $event.on_change(
                          (var0) => { return new SelectDrawing(var0); },
                        ),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
                (() => {
                  let _pipe = $list.map(
                    model.library.drawings,
                    (drawing) => {
                      return $html.option(
                        listPrepend(
                          $attr.value(drawing.name),
                          listPrepend(
                            $attr.selected(
                              drawing.name === model.library.current,
                            ),
                            $List$Empty$const,
                          ),
                        ),
                        drawing.name,
                      );
                    },
                  );
                  return $list.append(
                    _pipe,
                    listPrepend(
                      $html.option(
                        listPrepend(
                          $attr.value(new_drawing_option),
                          $List$Empty$const,
                        ),
                        new_drawing_option,
                      ),
                      $List$Empty$const,
                    ),
                  );
                })(),
              ),
            ],
            $List$Empty$const,
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function icon(name, d) {
  return $svg.svg(
    listPrepend(
      $attr.class$("icon " + name),
      listPrepend(
        $attr.attribute("viewBox", "0 0 24 24"),
        listPrepend($attr.attribute("aria-hidden", "true"), $List$Empty$const),
      ),
    ),
    listPrepend(
      $svg.path(
        listPrepend(
          $attr.attribute("d", d),
          listPrepend(
            $attr.attribute("fill", "currentColor"),
            $List$Empty$const,
          ),
        ),
      ),
      $List$Empty$const,
    ),
  );
}

function reset_icon() {
  return icon("reset-glyph", "M12 5V2L7 7l5 5V8a6 6 0 1 1-6 6H4a8 8 0 1 0 8-8z");
}

function pause_icon() {
  return icon("pause-glyph", "M6 5h4v14H6zM14 5h4v14h-4z");
}

function play_icon() {
  return icon("play-glyph", "M8 5v14l11-7z");
}

function view_transport(model) {
  let _block;
  let $1 = model.paused;
  if ($1) {
    _block = ["Play", play_icon()];
  } else {
    _block = ["Pause", pause_icon()];
  }
  let $ = _block;
  let label = $[0];
  let glyph = $[1];
  return $html.div(
    listPrepend($attr.class$("transport"), $List$Empty$const),
    listPrepend(
      $html.button(
        listPrepend(
          $attr.class$("transport-btn play-btn"),
          listPrepend(
            $attr.type_("button"),
            listPrepend(
              $attr.attribute("data-test-id", "play-toggle"),
              listPrepend(
                $attr.attribute("aria-label", label),
                listPrepend(
                  $attr.attribute("title", label),
                  listPrepend(
                    $event.on_click(Msg$TogglePlay$const),
                    $List$Empty$const,
                  ),
                ),
              ),
            ),
          ),
        ),
        listPrepend(glyph, $List$Empty$const),
      ),
      listPrepend(
        $html.button(
          listPrepend(
            $attr.class$("transport-btn reset-btn"),
            listPrepend(
              $attr.type_("button"),
              listPrepend(
                $attr.attribute("data-test-id", "reset-clock"),
                listPrepend(
                  $attr.attribute("aria-label", "Reset"),
                  listPrepend(
                    $attr.attribute(
                      "title",
                      "Jump back to the start of the drawing",
                    ),
                    listPrepend(
                      $event.on_click(Msg$ResetClock$const),
                      $List$Empty$const,
                    ),
                  ),
                ),
              ),
            ),
          ),
          listPrepend(
            reset_icon(),
            listPrepend(
              $html.span(
                listPrepend($attr.class$("btn-label"), $List$Empty$const),
                listPrepend($html.text("Reset"), $List$Empty$const),
              ),
              $List$Empty$const,
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_drawing_controls(model) {
  let speed_label = format_tenths(speed_tenths(model.speed));
  let duration_label = format_tenths(duration_tenths(model.duration));
  let scrub_label = $int.to_string(model.scrub);
  return $html.div(
    listPrepend($attr.class$("drawing-controls"), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("player-row"), $List$Empty$const),
        listPrepend(
          view_transport(model),
          listPrepend(view_drawing_select(model), $List$Empty$const),
        ),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("sliders-row"), $List$Empty$const),
          listPrepend(
            view_slider(
              "Shape",
              "Value passed to draw as shape_slider, from 0 to 100",
              "shape-slider",
              $int.to_string(min_shape),
              $int.to_string(max_shape),
              "1",
              $int.to_string(model.shape_slider),
              $int.to_string(model.shape_slider),
              (var0) => { return new SetShapeSlider(var0); },
              (var0) => { return new SetShapeSlider(var0); },
            ),
            listPrepend(
              view_slider(
                "Speed",
                "Animation speed. 1 is normal, 0 pauses, and negative plays backward",
                "speed-slider",
                format_tenths(speed_tenths(min_speed)),
                format_tenths(speed_tenths(max_speed)),
                "0.1",
                speed_label,
                speed_label + "×",
                (var0) => { return new SetSpeed(var0); },
                (var0) => { return new SetSpeed(var0); },
              ),
              $List$Empty$const,
            ),
          ),
        ),
        listPrepend(
          $html.div(
            listPrepend($attr.class$("sliders-row"), $List$Empty$const),
            listPrepend(
              view_slider(
                "Duration",
                "How long the drawing takes to play, in seconds, at speed 1",
                "duration-slider",
                format_tenths(duration_tenths(min_duration)),
                format_tenths(duration_tenths(max_duration)),
                "0.1",
                duration_label,
                duration_label + "s",
                (var0) => { return new SetDuration(var0); },
                (var0) => { return new SetDuration(var0); },
              ),
              listPrepend(
                view_slider(
                  "Scrub",
                  "Jump to this fraction of the animation and show that frame",
                  "scrub-slider",
                  $int.to_string(min_scrub),
                  $int.to_string(max_scrub),
                  "1",
                  scrub_label,
                  scrub_label + "%",
                  (var0) => { return new SetScrub(var0); },
                  (var0) => { return new ReleaseScrub(var0); },
                ),
                $List$Empty$const,
              ),
            ),
          ),
          $List$Empty$const,
        ),
      ),
    ),
  );
}

function view_game_reset() {
  return $html.button(
    listPrepend(
      $attr.class$("transport-btn reset-btn"),
      listPrepend(
        $attr.type_("button"),
        listPrepend(
          $attr.attribute("data-test-id", "reset-game"),
          listPrepend(
            $attr.attribute("aria-label", "Reset"),
            listPrepend(
              $attr.attribute(
                "title",
                "Back to round 1. Clears the stacked speeds.",
              ),
              listPrepend(
                $event.on_click(Msg$GameReset$const),
                $List$Empty$const,
              ),
            ),
          ),
        ),
      ),
    ),
    listPrepend(
      reset_icon(),
      listPrepend(
        $html.span(
          listPrepend($attr.class$("btn-label"), $List$Empty$const),
          listPrepend($html.text("Reset"), $List$Empty$const),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_difficulty(model) {
  let _block;
  let $ = model.hard;
  if ($) {
    _block = "difficulty-switch is-on";
  } else {
    _block = "difficulty-switch";
  }
  let class_name = _block;
  let _block$1;
  let $1 = model.hard;
  if ($1) {
    _block$1 = "true";
  } else {
    _block$1 = "false";
  }
  let pressed = _block$1;
  return $html.button(
    listPrepend(
      $attr.class$(class_name),
      listPrepend(
        $attr.type_("button"),
        listPrepend(
          $attr.attribute("role", "switch"),
          listPrepend(
            $attr.attribute("aria-checked", pressed),
            listPrepend(
              $attr.attribute(
                "title",
                "Continue after a win starts a faster round. Try Again replays this round. Caps at round 10.",
              ),
              listPrepend(
                $event.on_click(Msg$ToggleHard$const),
                $List$Empty$const,
              ),
            ),
          ),
        ),
      ),
    ),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("difficulty-knob"), $List$Empty$const),
        $List$Empty$const,
      ),
      listPrepend(
        $html.span(
          listPrepend($attr.class$("control-name"), $List$Empty$const),
          listPrepend($html.text("Difficulty"), $List$Empty$const),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function pip_row(filled, left) {
  if (left === 0) {
    return "";
  } else {
    let $ = filled > 0;
    if ($) {
      return "● " + pip_row(filled - 1, left - 1);
    } else {
      return "○ " + pip_row(filled, left - 1);
    }
  }
}

function heart_row(filled, left) {
  if (left === 0) {
    return "";
  } else {
    let $ = filled > 0;
    if ($) {
      return "♥ " + heart_row(filled - 1, left - 1);
    } else {
      return "♡ " + heart_row(filled, left - 1);
    }
  }
}

function view_game_bar(model) {
  return $html.div(
    listPrepend(
      $attr.class$("game-bar"),
      listPrepend($attr.attribute("role", "status"), $List$Empty$const),
    ),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("hearts"), $List$Empty$const),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("control-name"), $List$Empty$const),
            listPrepend($html.text("Asta"), $List$Empty$const),
          ),
          listPrepend(
            $html.span(
              listPrepend($attr.class$("heart-marks"), $List$Empty$const),
              listPrepend(
                $html.text(heart_row(model.hearts, 3)),
                $List$Empty$const,
              ),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.span(
          listPrepend($attr.class$("ladros-pips"), $List$Empty$const),
          listPrepend(
            $html.span(
              listPrepend($attr.class$("control-name"), $List$Empty$const),
              listPrepend($html.text("Ladros"), $List$Empty$const),
            ),
            listPrepend(
              $html.span(
                listPrepend($attr.class$("pip-marks"), $List$Empty$const),
                listPrepend(
                  $html.text(pip_row(5 - model.hits, 5)),
                  $List$Empty$const,
                ),
              ),
              $List$Empty$const,
            ),
          ),
        ),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("game-hint"), $List$Empty$const),
            listPrepend(
              $html.text(
                "W or ↑ up, S or ↓ down, A or ← left, D or → right, Space swings",
              ),
              $List$Empty$const,
            ),
          ),
          listPrepend(
            view_difficulty(model),
            listPrepend(
              (() => {
                let $ = model.hard;
                if ($) {
                  return $html.span(
                    listPrepend($attr.class$("game-round"), $List$Empty$const),
                    listPrepend(
                      $html.text("Round " + $int.to_string(model.round)),
                      $List$Empty$const,
                    ),
                  );
                } else {
                  return $element.none();
                }
              })(),
              listPrepend(view_game_reset(), $List$Empty$const),
            ),
          ),
        ),
      ),
    ),
  );
}

function mode_button(label, on, msg) {
  let _block;
  if (on) {
    _block = "mode-btn is-active";
  } else {
    _block = "mode-btn";
  }
  let class_name = _block;
  return $html.button(
    listPrepend(
      $attr.class$(class_name),
      listPrepend(
        $attr.type_("button"),
        listPrepend(
          $attr.attribute(
            "aria-pressed",
            (() => {
              if (on) {
                return "true";
              } else {
                return "false";
              }
            })(),
          ),
          listPrepend($event.on_click(msg), $List$Empty$const),
        ),
      ),
    ),
    listPrepend($html.text(label), $List$Empty$const),
  );
}

function view_mode_switch(model) {
  return $html.div(
    listPrepend(
      $attr.class$("mode-switch"),
      listPrepend($attr.attribute("role", "group"), $List$Empty$const),
    ),
    listPrepend(
      mode_button(
        "Drawing",
        model.mode instanceof Drawing,
        Msg$EnterDrawing$const,
      ),
      listPrepend(
        mode_button("Game", model.mode instanceof Game, Msg$EnterGame$const),
        $List$Empty$const,
      ),
    ),
  );
}

function view_controls(model) {
  return $html.div(
    listPrepend($attr.class$("controls"), $List$Empty$const),
    listPrepend(
      view_mode_switch(model),
      listPrepend(
        (() => {
          let $ = model.mode;
          if ($ instanceof Drawing) {
            return view_drawing_controls(model);
          } else {
            return view_game_bar(model);
          }
        })(),
        $List$Empty$const,
      ),
    ),
  );
}

function overlay_button(class_name, label, msg) {
  return $html.button(
    listPrepend(
      $attr.class$("transport-btn reset-btn " + class_name),
      listPrepend(
        $attr.type_("button"),
        listPrepend($event.on_click(msg), $List$Empty$const),
      ),
    ),
    listPrepend($html.text(label), $List$Empty$const),
  );
}

function view_finale() {
  return $html.div(
    listPrepend($attr.class$("game-overlay finale"), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("finale-banner"), $List$Empty$const),
        listPrepend(
          $html.h2(
            listPrepend($attr.class$("game-card-title"), $List$Empty$const),
            listPrepend($html.text("Victory"), $List$Empty$const),
          ),
          listPrepend(
            $html.p(
              listPrepend($attr.class$("game-card-detail"), $List$Empty$const),
              listPrepend(
                $html.text("Asta cleared level 10."),
                $List$Empty$const,
              ),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("finale-actions"), $List$Empty$const),
          listPrepend(
            overlay_button(
              "game-continue finale-continue",
              "Would you like to continue?",
              Msg$GameContinue$const,
            ),
            $List$Empty$const,
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function game_card(kind, title, detail, actions) {
  return $html.div(
    listPrepend($attr.class$("game-overlay"), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("game-card " + kind), $List$Empty$const),
        listPrepend(
          $html.h2(
            listPrepend($attr.class$("game-card-title"), $List$Empty$const),
            listPrepend($html.text(title), $List$Empty$const),
          ),
          listPrepend(
            $html.p(
              listPrepend($attr.class$("game-card-detail"), $List$Empty$const),
              listPrepend($html.text(detail), $List$Empty$const),
            ),
            listPrepend(
              $html.div(
                listPrepend(
                  $attr.class$("game-card-actions"),
                  $List$Empty$const,
                ),
                actions,
              ),
              $List$Empty$const,
            ),
          ),
        ),
      ),
      $List$Empty$const,
    ),
  );
}

function view_game_overlay(model) {
  let $ = model.mode;
  let $1 = model.game_status;
  if ($ instanceof Game) {
    if ($1 === "lost") {
      return game_card(
        "defeated",
        "Defeated",
        "Ladros hit you three times.",
        listPrepend(
          overlay_button("game-retry", "Try Again", Msg$GameTryAgain$const),
          listPrepend(
            overlay_button("game-reset", "Reset", Msg$GameReset$const),
            $List$Empty$const,
          ),
        ),
      );
    } else if ($1 === "won") {
      return game_card(
        "victory",
        "Victory",
        "You cut Ladros down.",
        listPrepend(
          overlay_button("game-continue", "Continue", Msg$GameContinue$const),
          listPrepend(
            overlay_button("game-reset", "Reset", Msg$GameReset$const),
            $List$Empty$const,
          ),
        ),
      );
    } else if ($1 === "beat") {
      return game_card(
        "victory",
        "Beat",
        "You beat Ladros.",
        listPrepend(
          overlay_button("game-continue", "Continue", Msg$GameContinue$const),
          listPrepend(
            overlay_button("game-reset", "Reset", Msg$GameReset$const),
            $List$Empty$const,
          ),
        ),
      );
    } else if ($1 === "finale") {
      return view_finale();
    } else {
      return $element.none();
    }
  } else {
    return $element.none();
  }
}

function view_error(model) {
  let $ = model.error;
  if ($ === "") {
    return $element.none();
  } else {
    let msg = $;
    return $html.pre(
      listPrepend(
        $attr.class$("output"),
        listPrepend(
          $attr.attribute("role", "alert"),
          listPrepend(
            $attr.styles(
              listPrepend(
                ["position", "absolute"],
                listPrepend(
                  ["top", "0"],
                  listPrepend(
                    ["right", "0"],
                    listPrepend(
                      ["left", "0"],
                      listPrepend(
                        ["z-index", "5"],
                        listPrepend(
                          ["max-height", "40%"],
                          listPrepend(
                            ["background", "rgba(10, 10, 20, 0.94)"],
                            listPrepend(
                              ["border-bottom", "1px solid #8a4a4a"],
                              listPrepend(
                                ["color", "#ffb4b4"],
                                $List$Empty$const,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend($html.text(msg), $List$Empty$const),
    );
  }
}

function view_game_canvas(model) {
  let $ = model.mode;
  if ($ instanceof Drawing) {
    return $element.none();
  } else {
    return $html.canvas(
      listPrepend(
        $attr.id("game-canvas"),
        listPrepend($attr.class$("canvas"), $List$Empty$const),
      ),
    );
  }
}

function view_reveal_code_drawing(model) {
  let $ = model.code_open;
  if ($) {
    return $element.none();
  } else {
    return $html.button(
      listPrepend(
        $attr.class$("icon-btn reveal-code"),
        listPrepend(
          $attr.attribute("title", "Show code"),
          listPrepend($event.on_click(Msg$ToggleCode$const), $List$Empty$const),
        ),
      ),
      listPrepend($html.text("Show code"), $List$Empty$const),
    );
  }
}

function view_reveal_code(model) {
  let $ = model.mode;
  if ($ instanceof Drawing) {
    return view_reveal_code_drawing(model);
  } else {
    return $element.none();
  }
}

function stage_attributes(model) {
  let class_name = $attr.class$("canvas-stage");
  let $ = model.mode instanceof Drawing;
  if ($) {
    let $1 = model.library.current;
    if ($1 === "witch_forest") {
      return listPrepend(
        class_name,
        listPrepend(
          $attr.attribute("data-witch-forest", "1"),
          $List$Empty$const,
        ),
      );
    } else if ($1 === "froakie_evolution") {
      return listPrepend(
        class_name,
        listPrepend($attr.attribute("data-froakie", "1"), $List$Empty$const),
      );
    } else {
      return listPrepend(class_name, $List$Empty$const);
    }
  } else {
    return listPrepend(class_name, $List$Empty$const);
  }
}

function view_anim(model) {
  return $html.div(
    listPrepend($attr.class$("canvas-area"), $List$Empty$const),
    listPrepend(
      $html.div(
        stage_attributes(model),
        listPrepend(
          view_reveal_code(model),
          listPrepend(
            $html.canvas(
              listPrepend(
                $attr.id("animation-canvas"),
                listPrepend(
                  $attr.class$(
                    (() => {
                      let $ = model.mode;
                      if ($ instanceof Drawing) {
                        return "canvas";
                      } else {
                        return "canvas is-hidden";
                      }
                    })(),
                  ),
                  $List$Empty$const,
                ),
              ),
            ),
            listPrepend(
              view_game_canvas(model),
              listPrepend(
                view_error(model),
                listPrepend(view_game_overlay(model), $List$Empty$const),
              ),
            ),
          ),
        ),
      ),
      listPrepend(view_controls(model), $List$Empty$const),
    ),
  );
}

export function view(model) {
  let _block;
  let $ = model.mode;
  let $1 = model.code_open;
  if ($ instanceof Drawing) {
    if ($1) {
      _block = "app";
    } else {
      _block = "app code-hidden";
    }
  } else {
    _block = "app mode-game code-hidden";
  }
  let app_class = _block;
  return $html.div(
    listPrepend($attr.class$(app_class), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("code-col"), $List$Empty$const),
        listPrepend($editor.view_panel(Msg$ToggleCode$const), $List$Empty$const),
      ),
      listPrepend(view_anim(model), $List$Empty$const),
    ),
  );
}

export function main() {
  let app = $lustre.application(init, update, view);
  let $ = $lustre.start(app, "#app", undefined);
  if (!($ instanceof Ok)) {
    throw makeError(
      "let_assert",
      FILEPATH,
      "app",
      1153,
      "main",
      "Pattern match failed, no pattern matched the value.",
      {
        value: $,
        start: 34241,
        end: 34290,
        pattern_start: 34252,
        pattern_end: 34257
      }
    )
  }
  return undefined;
}
