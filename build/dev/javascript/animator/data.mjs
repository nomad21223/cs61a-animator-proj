//# sourceMappingURL=data.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  makeError,
} from "./gleam.mjs";

export { prompt_drawing_name, storage_get, storage_set };

const FILEPATH = "src/data.gleam";

export class Drawing extends $CustomType {
  constructor(name, source) {
    super();
    this.name = name;
    this.source = source;
  }
}
export const Drawing$Drawing = (name, source) => new Drawing(name, source);
export const Drawing$isDrawing = (value) => value instanceof Drawing;
export const Drawing$Drawing$name = (value) => value.name;
export const Drawing$Drawing$0 = (value) => value.name;
export const Drawing$Drawing$source = (value) => value.source;
export const Drawing$Drawing$1 = (value) => value.source;

export class Library extends $CustomType {
  constructor(drawings, current) {
    super();
    this.drawings = drawings;
    this.current = current;
  }
}
export const Library$Library = (drawings, current) =>
  new Library(drawings, current);
export const Library$isLibrary = (value) => value instanceof Library;
export const Library$Library$drawings = (value) => value.drawings;
export const Library$Library$0 = (value) => value.drawings;
export const Library$Library$current = (value) => value.current;
export const Library$Library$1 = (value) => value.current;

const storage_key = "drawings";

export function starter() {
  let $ = $list.map(
    $examples.all,
    (pair) => {
      let name = pair[0];
      let source = pair[1];
      return new Drawing(name, source);
    },
  );
  if ($ instanceof $Empty) {
    return new Library($List$Empty$const, "");
  } else {
    let drawings = $;
    let name = $.head.name;
    return new Library(drawings, name);
  }
}

function add_missing_examples(loop$library, loop$pending) {
  while (true) {
    let library = loop$library;
    let pending = loop$pending;
    if (pending instanceof $Empty) {
      return library;
    } else {
      let rest = pending.tail;
      let name = pending.head[0];
      let source = pending.head[1];
      let _block;
      let $ = $list.find(
        library.drawings,
        (drawing) => { return drawing.name === name; },
      );
      if ($ instanceof Ok) {
        _block = library;
      } else {
        _block = new Library(
          $list.append(
            library.drawings,
            listPrepend(new Drawing(name, source), $List$Empty$const),
          ),
          library.current,
        );
      }
      let next = _block;
      loop$library = next;
      loop$pending = rest;
    }
  }
}

function refresh_source(drawing, marker) {
  let $ = $string.contains(drawing.source, marker);
  if ($) {
    return drawing;
  } else {
    let $1 = $list.key_find($examples.all, drawing.name);
    if ($1 instanceof Ok) {
      let source = $1[0];
      return new Drawing(drawing.name, source);
    } else {
      return drawing;
    }
  }
}

function refresh_examples(library) {
  let drawings = $list.map(
    library.drawings,
    (drawing) => {
      let $ = drawing.name;
      if ($ === "witch_forest") {
        return refresh_source(drawing, "fn poster(");
      } else if ($ === "santa_sleigh") {
        return refresh_source(drawing, "fn away(");
      } else if ($ === "froakie_evolution") {
        return refresh_source(drawing, "ref-sprites");
      } else {
        return drawing;
      }
    },
  );
  return add_missing_examples(
    new Library(drawings, library.current),
    $examples.all,
  );
}

function resolve_current(drawings, current) {
  let $ = $list.find(
    drawings,
    (drawing) => { return drawing.name === current; },
  );
  if ($ instanceof Ok) {
    return current;
  } else {
    let name;
    if (drawings instanceof $Empty) {
      throw makeError(
        "let_assert",
        FILEPATH,
        "data",
        258,
        "resolve_current",
        "Pattern match failed, no pattern matched the value.",
        {
          value: drawings,
          start: 8785,
          end: 8829,
          pattern_start: 8796,
          pattern_end: 8818
        }
      )
    } else {
      name = drawings.head.name;
    }
    return name;
  }
}

function valid(drawings) {
  let names = $list.map(drawings, (drawing) => { return drawing.name; });
  return ((!(drawings instanceof $Empty)) && $list.all(
    drawings,
    (drawing) => { return drawing.name !== ""; },
  )) && ($list.length($list.unique(names)) === $list.length(names));
}

function after(text, n) {
  return $string.slice(text, n, $string.length(text) - n);
}

function read_chunk(input) {
  return $result.try$(
    $string.split_once(input, "\n"),
    (_use0) => {
      let len_text = _use0[0];
      let rest = _use0[1];
      return $result.try$(
        $int.parse(len_text),
        (n) => {
          let text = $string.slice(rest, 0, n);
          let $ = (n >= 0) && ($string.length(text) === n);
          if ($) {
            return new Ok([text, after(rest, n)]);
          } else {
            return new Error(undefined);
          }
        },
      );
    },
  );
}

function read_drawings(rest, count, acc) {
  if (count === 0) {
    return new Ok([$list.reverse(acc), rest]);
  } else if (count < 0) {
    return new Error(undefined);
  } else {
    return $result.try$(
      read_chunk(rest),
      (_use0) => {
        let name = _use0[0];
        let rest$1 = _use0[1];
        return $result.try$(
          read_chunk(rest$1),
          (_use0) => {
            let source = _use0[0];
            let rest$2 = _use0[1];
            return read_drawings(
              rest$2,
              count - 1,
              listPrepend(new Drawing(name, source), acc),
            );
          },
        );
      },
    );
  }
}

function drop_prefix(text, prefix) {
  let n = $string.length(prefix);
  let $ = $string.starts_with(text, prefix);
  if ($) {
    return new Ok(after(text, n));
  } else {
    return new Error(undefined);
  }
}

function decode(text) {
  return $result.try$(
    drop_prefix(text, "v1\n"),
    (rest) => {
      return $result.try$(
        read_chunk(rest),
        (_use0) => {
          let current = _use0[0];
          let rest$1 = _use0[1];
          return $result.try$(
            $string.split_once(rest$1, "\n"),
            (_use0) => {
              let count_text = _use0[0];
              let rest$2 = _use0[1];
              return $result.try$(
                $int.parse(count_text),
                (count) => {
                  return $result.try$(
                    read_drawings(rest$2, count, $List$Empty$const),
                    (_use0) => {
                      let drawings = _use0[0];
                      let rest$3 = _use0[1];
                      let $ = (rest$3 === "") && valid(drawings);
                      if ($) {
                        return new Ok(
                          new Library(
                            drawings,
                            resolve_current(drawings, current),
                          ),
                        );
                      } else {
                        return new Error(undefined);
                      }
                    },
                  );
                },
              );
            },
          );
        },
      );
    },
  );
}

/**
 * The saved library, or the examples when nothing usable is stored.
 */
export function load() {
  let $ = storage_get(storage_key);
  if ($ instanceof Ok) {
    let text = $[0];
    let $1 = decode(text);
    if ($1 instanceof Ok) {
      let library = $1[0];
      return refresh_examples(library);
    } else {
      return starter();
    }
  } else {
    return starter();
  }
}

function chunk(text) {
  return ($int.to_string($string.length(text)) + "\n") + text;
}

function encode(library) {
  return ((("v1\n" + chunk(library.current)) + $int.to_string(
    $list.length(library.drawings),
  )) + "\n") + $list.fold(
    library.drawings,
    "",
    (acc, drawing) => {
      return (acc + chunk(drawing.name)) + chunk(drawing.source);
    },
  );
}

/**
 * Replace the saved library. Sources are written verbatim.
 */
export function save(library) {
  return storage_set(storage_key, encode(library));
}

/**
 * The source of the open drawing, or "" when the library has none.
 */
export function current_source(library) {
  let $ = $list.find(
    library.drawings,
    (drawing) => { return drawing.name === library.current; },
  );
  if ($ instanceof Ok) {
    let drawing = $[0];
    return drawing.source;
  } else {
    return "";
  }
}

/**
 * Replace the open drawing's source, leaving the other drawings alone.
 */
export function with_source(library, source) {
  let drawings = $list.map(
    library.drawings,
    (drawing) => {
      let $ = drawing.name === library.current;
      if ($) {
        return new Drawing(drawing.name, source);
      } else {
        return drawing;
      }
    },
  );
  return new Library(drawings, library.current);
}

/**
 * Make an existing drawing the open one.
 */
export function focus(library, name) {
  let $ = $list.find(
    library.drawings,
    (drawing) => { return drawing.name === name; },
  );
  if ($ instanceof Ok) {
    return new Ok(new Library(library.drawings, name));
  } else {
    return new Error(undefined);
  }
}

/**
 * Open a drawing with this name, appending one with source_if_new when the
 * name is not already in the library.
 */
export function ensure(library, name, source_if_new) {
  let $ = $list.find(
    library.drawings,
    (drawing) => { return drawing.name === name; },
  );
  if ($ instanceof Ok) {
    return new Library(library.drawings, name);
  } else {
    return new Library(
      $list.append(
        library.drawings,
        listPrepend(new Drawing(name, source_if_new), $List$Empty$const),
      ),
      name,
    );
  }
}
