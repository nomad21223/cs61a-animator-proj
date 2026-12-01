//// The library of saved drawings. A drawing is a name and the source of its draw
//// function. The whole library is one localStorage string, and each source is
//// stored unchanged, so text typed into a drawing is still present in the value.

import examples
import gleam/int
import gleam/list
import gleam/result
import gleam/string

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── Library ───────────────────────────────────────────────────────────────────

pub type Drawing {
  Drawing(name: String, source: String)
}

pub type Library {
  Library(drawings: List(Drawing), current: String)
}

const storage_key = "drawings"

// The examples, with the first one open. Used when the browser has no library.
pub fn starter() -> Library {
  case
    list.map(examples.all, fn(pair) {
      let #(name, source) = pair
      Drawing(name, source)
    })
  {
    [Drawing(name, _), ..] as drawings -> Library(drawings, name)
    [] -> Library([], "")
  }
}

/// The saved library, or the examples when nothing usable is stored.
pub fn load() -> Library {
  case storage_get(storage_key) {
    Error(_) -> starter()
    Ok(text) ->
      case decode(text) {
        Ok(library) -> refresh_examples(library)
        Error(_) -> starter()
      }
  }
}

// A saved witch_forest from an older example is replaced by the current one.
// A saved santa_sleigh that does not yet fly away is replaced the same way.
// A saved froakie_evolution traced from an older pose is replaced when it
// lacks the reference-sprite marker. Drawings added after a library was
// saved, including snowflake and santa_sleigh, are appended. Other drawings
// are left as they were saved. The current witch-forest example is the one
// that ends on the held cut, `fn poster`.
fn refresh_examples(library: Library) -> Library {
  let drawings =
    list.map(library.drawings, fn(drawing) {
      case drawing.name {
        "witch_forest" -> refresh_source(drawing, "fn poster(")
        "santa_sleigh" -> refresh_source(drawing, "fn away(")
        "froakie_evolution" -> refresh_source(drawing, "ref-sprites")
        _ -> drawing
      }
    })
  add_missing_examples(Library(..library, drawings: drawings), examples.all)
}

fn refresh_source(drawing: Drawing, marker: String) -> Drawing {
  case string.contains(drawing.source, marker) {
    True -> drawing
    False ->
      case list.key_find(examples.all, drawing.name) {
        Ok(source) -> Drawing(drawing.name, source)
        Error(_) -> drawing
      }
  }
}

// A starter drawing that was added after this library was saved is appended.
// Existing drawings, including ones the user wrote, stay as they are.
fn add_missing_examples(
  library: Library,
  pending: List(#(String, String)),
) -> Library {
  case pending {
    [] -> library
    [#(name, source), ..rest] -> {
      let next = case
        list.find(library.drawings, fn(drawing) { drawing.name == name })
      {
        Ok(_) -> library
        Error(_) ->
          Library(
            ..library,
            drawings: list.append(library.drawings, [Drawing(name, source)]),
          )
      }
      add_missing_examples(next, rest)
    }
  }
}

/// Replace the saved library. Sources are written verbatim.
pub fn save(library: Library) -> Nil {
  storage_set(storage_key, encode(library))
}

/// The source of the open drawing, or "" when the library has none.
pub fn current_source(library: Library) -> String {
  case
    list.find(library.drawings, fn(drawing) { drawing.name == library.current })
  {
    Ok(drawing) -> drawing.source
    Error(_) -> ""
  }
}

/// Replace the open drawing's source, leaving the other drawings alone.
pub fn with_source(library: Library, source: String) -> Library {
  let drawings =
    list.map(library.drawings, fn(drawing) {
      case drawing.name == library.current {
        True -> Drawing(..drawing, source: source)
        False -> drawing
      }
    })
  Library(..library, drawings: drawings)
}

/// Make an existing drawing the open one.
pub fn focus(library: Library, name: String) -> Result(Library, Nil) {
  case list.find(library.drawings, fn(drawing) { drawing.name == name }) {
    Ok(_) -> Ok(Library(..library, current: name))
    Error(_) -> Error(Nil)
  }
}

/// Open a drawing with this name, appending one with source_if_new when the
/// name is not already in the library.
pub fn ensure(
  library: Library,
  name: String,
  source_if_new: String,
) -> Library {
  case list.find(library.drawings, fn(drawing) { drawing.name == name }) {
    Ok(_) -> Library(..library, current: name)
    Error(_) ->
      Library(
        list.append(library.drawings, [Drawing(name, source_if_new)]),
        name,
      )
  }
}

// ── Encoding ──────────────────────────────────────────────────────────────────
//
// v1\n, then a length-prefixed current name, a count, and each drawing's
// length-prefixed name and source. Lengths are grapheme counts, matching
// string.slice, and the source text itself is not escaped. The remainder of
// each chunk is sliced the same way: string.drop_start measures UTF-8 bytes
// and then cuts the JavaScript string by UTF-16 units, so a source containing
// é (or any non-ASCII character) would shift every later drawing and the
// whole library would be discarded.

fn encode(library: Library) -> String {
  "v1\n"
  <> chunk(library.current)
  <> int.to_string(list.length(library.drawings))
  <> "\n"
  <> list.fold(library.drawings, "", fn(acc, drawing) {
    acc <> chunk(drawing.name) <> chunk(drawing.source)
  })
}

fn chunk(text: String) -> String {
  int.to_string(string.length(text)) <> "\n" <> text
}

fn decode(text: String) -> Result(Library, Nil) {
  use rest <- result.try(drop_prefix(text, "v1\n"))
  use #(current, rest) <- result.try(read_chunk(rest))
  use #(count_text, rest) <- result.try(string.split_once(rest, "\n"))
  use count <- result.try(int.parse(count_text))
  use #(drawings, rest) <- result.try(read_drawings(rest, count, []))
  case rest == "" && valid(drawings) {
    False -> Error(Nil)
    True -> Ok(Library(drawings, resolve_current(drawings, current)))
  }
}

fn drop_prefix(text: String, prefix: String) -> Result(String, Nil) {
  let n = string.length(prefix)
  case string.starts_with(text, prefix) {
    True -> Ok(after(text, n))
    False -> Error(Nil)
  }
}

fn read_chunk(input: String) -> Result(#(String, String), Nil) {
  use #(len_text, rest) <- result.try(string.split_once(input, "\n"))
  use n <- result.try(int.parse(len_text))
  let text = string.slice(rest, 0, n)
  case n >= 0 && string.length(text) == n {
    False -> Error(Nil)
    True -> Ok(#(text, after(rest, n)))
  }
}

// The text that follows the first n graphemes. string.slice, not drop_start,
// so the cut stays on graphemes for characters that take more than one byte.
fn after(text: String, n: Int) -> String {
  string.slice(text, n, string.length(text) - n)
}

fn read_drawings(
  rest: String,
  count: Int,
  acc: List(Drawing),
) -> Result(#(List(Drawing), String), Nil) {
  case count {
    0 -> Ok(#(list.reverse(acc), rest))
    _ if count < 0 -> Error(Nil)
    _ -> {
      use #(name, rest) <- result.try(read_chunk(rest))
      use #(source, rest) <- result.try(read_chunk(rest))
      read_drawings(rest, count - 1, [Drawing(name, source), ..acc])
    }
  }
}

fn valid(drawings: List(Drawing)) -> Bool {
  let names = list.map(drawings, fn(drawing) { drawing.name })
  drawings != []
  && list.all(drawings, fn(drawing) { drawing.name != "" })
  && list.length(list.unique(names)) == list.length(names)
}

fn resolve_current(drawings: List(Drawing), current: String) -> String {
  case list.find(drawings, fn(drawing) { drawing.name == current }) {
    Ok(_) -> current
    Error(_) -> {
      let assert [Drawing(name, _), ..] = drawings
      name
    }
  }
}
