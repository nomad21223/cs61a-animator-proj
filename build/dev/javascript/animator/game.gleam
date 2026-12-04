//// The Witch Forest fight as a playable mode. The loop lives in game_ffi.mjs so
//// each frame is a canvas stroke, not a round trip through the editor.

/// `on_report` is called when the fight changes, with "play", "won", "lost",
/// "beat", or "finale", Asta's remaining hearts, how many hits Ladros has taken,
/// and the round (1 while Difficulty is off).
@external(javascript, "./game_ffi.mjs", "start")
pub fn start(on_report: fn(String, Int, Int, Int) -> Nil) -> Nil

/// Leave the fight. Keys stop being captured and the loop stops.
@external(javascript, "./game_ffi.mjs", "stop")
pub fn stop() -> Nil

/// Start the fight over: three hearts, Ladros unhurt, both back at their marks.
/// The round returns to 1. Difficulty stays wherever the switch left it.
@external(javascript, "./game_ffi.mjs", "reset")
pub fn reset() -> Nil

/// Difficulty off is the original fight. On, Continue after a win opens a
/// faster round, and Try Again replays the round you lost.
@external(javascript, "./game_ffi.mjs", "setHard")
pub fn set_hard(on: Bool) -> Nil

/// Ladros is down. Difficulty on starts the next round. Off starts another
/// fight at the base pace.
@external(javascript, "./game_ffi.mjs", "continueRound")
pub fn continue_round() -> Nil

/// Play the round you just lost again. Difficulty off stays unscaled.
@external(javascript, "./game_ffi.mjs", "tryAgain")
pub fn try_again() -> Nil
