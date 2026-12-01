//// The Witch Forest fight as a playable mode. The loop lives in game_ffi.mjs so
//// each frame is a canvas stroke, not a round trip through the editor.

/// `on_report` is called when the fight changes, with "play", "won", or "lost",
/// Asta's remaining hearts, and how many hits Ladros has taken.
@external(javascript, "./game_ffi.mjs", "start")
pub fn start(on_report: fn(String, Int, Int) -> Nil) -> Nil

/// Leave the fight. Keys stop being captured and the loop stops.
@external(javascript, "./game_ffi.mjs", "stop")
pub fn stop() -> Nil

/// Start the fight over: three hearts, Ladros unhurt, both back at their marks.
@external(javascript, "./game_ffi.mjs", "reset")
pub fn reset() -> Nil
