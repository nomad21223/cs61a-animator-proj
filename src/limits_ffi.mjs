// The interpreter's limits. Counting steps uses mutation, and both limits end an
// evaluation by unwinding the JavaScript stack, so this is written in JavaScript.

// The most steps a whole evaluation may spend, across every branch. The Witch
// Forest fight is one long drawing with a pose every fraction of a second, so
// the budget covers that scene. A program that spent the whole budget on the
// interpreter's slowest operations would still finish in a fraction of a second.
const STEP_LIMIT = 2000000;

const OUT_OF_STEPS = {};

let steps = 0;

export function charge(cost) {
  steps += Math.max(cost, 0);
  if (steps > STEP_LIMIT) throw OUT_OF_STEPS;
}

export function guarded(evaluate, stepError, recursionError) {
  steps = 0;
  try {
    return evaluate();
  } catch (error) {
    if (error === OUT_OF_STEPS) return stepError;
    // A stack overflow is a RangeError in Chrome and Safari, and an InternalError
    // in Firefox.
    if (error instanceof RangeError || error?.name === "InternalError") {
      return recursionError;
    }
    throw error;
  }
}
