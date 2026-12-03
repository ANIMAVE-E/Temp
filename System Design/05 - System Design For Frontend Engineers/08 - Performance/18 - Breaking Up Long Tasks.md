# Breaking Up Long Tasks

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/breaking-up-long-tasks

The browser runs your JavaScript and handles taps and paints the screen on one main thread. While one piece of script runs nothing else can happen. **Breaking up long tasks** means cutting big jobs into small pieces so the page can answer the user in between.

![One long task of 1200 ms makes a tap wait for the whole job and the page feels frozen. Many short tasks of about 8 ms let a tap run between two pieces and the page stays responsive](../images/breaking-up-long-tasks/overview.png)

*The work is the same and only the slicing changes.*

This lesson covers what a long task is and how to find one and the ways to yield. A Yamunanagar plywood portal shows the fix and a Node demo compares three strategies. **Interaction to Next Paint Optimization** already showed how long tasks hurt INP.

---

## 1. Understanding Long Tasks

A few terms make the rest easy.

- **Task:** One unit of work the main thread runs from start to end without stopping.
- **Long task:** Any task over 50 ms. The browser cannot react to input while it runs.
- **Yield:** Ending the current task on purpose so the browser can handle input and paint.
- **Time budget:** How long one piece may run before it yields.
- **Blocking time:** The part of each long task beyond 50 ms added up.

> 💡 **Think of It Like This**
> 
> A clerk at a railway reservation counter has to type a full group booking of forty names. If he types all forty in one go the queue waits fifteen minutes.
> 
> A better clerk types five names and then serves the person who only needs a platform ticket. Then he types five more.
> 
> **The clerk is the main thread. The group booking is the long task. The quick customer is a tap that gets served between the pieces.**

---

## 2. Finding Long Tasks

You cannot fix what you have not seen.

1. Record the Performance panel with CPU slowdown. Long tasks have red corners on the main track.
2. In the field use a `PerformanceObserver` for `long-animation-frame` entries. They name the script that ran.
3. Look for loops over big arrays and JSON parsing and sorting and rendering huge lists in one go.

**Browser DevTools Performance Panel** covered how to read the main track.

---

## 3. Yield Inside Long Loops

The core pattern is simple. Do some work and check the clock and yield when the budget runs out.

![Start the job and do work until the budget is used. If work is left yield so input and paint can run and then carry on. When nothing is left show the result](../images/breaking-up-long-tasks/yield.png)

*A loop with a pause button built in.*

```js
function yieldToMain() {
  if (globalThis.scheduler?.yield) return scheduler.yield();
  return new Promise((resolve) => setTimeout(resolve, 0));
}

async function parseRows(rows, onRow) {
  let deadline = performance.now() + 8;
  for (const row of rows) {
    onRow(row);
    if (performance.now() > deadline) {
      await yieldToMain();
      deadline = performance.now() + 8;
    }
  }
}
```

- **scheduler.yield**: Yields and then continues ahead of other queued tasks so your job does not fall to the back of the line. Support is still growing.
- **setTimeout 0**: Works everywhere. The rest of the job goes to the back of the task queue and nested timers can be delayed by a few ms.

A time budget beats a fixed chunk size. Two thousand rows may take 20 ms on a laptop and 120 ms on a budget phone. Checking the clock adapts to both.

---

## 4. Split Work Inside Event Handlers

A click handler that does everything at once delays the next paint. Show feedback first and do the heavy part after a yield.

![The user taps Apply filter. The handler updates the button and shows a spinner and then yields so the frame can paint. It then filters rows in small pieces and shows the filtered list](../images/breaking-up-long-tasks/handler.png)

*Feedback first and work second.*

| Job | Better Home |
|---|---|
| Analytics and logging after a click | After a yield or in idle time |
| Filtering a few thousand rows | Chunked loop with yields |
| Parsing a huge file or image work | A web worker off the main thread |
| Rendering thousands of rows | List virtualization |

**requestIdleCallback and Scheduling Work** covered idle time. **Web Workers and OffscreenCanvas** covered moving work off the main thread.

> **Golden Rule**
> 
> Keep every task under 50 ms. Yield by time and not by count and always paint feedback before the heavy work.

---

## 5. A Real Story: The Price List That Froze the Portal

Yamunanagar in Haryana is a hub of plywood and veneer factories. A company there runs a web portal where dealers upload price lists and place bulk orders.

Founder Kamini Mittal heard that the portal froze for a second after every price list upload. Developer Lalit Chhabra recorded the Performance panel and found one task of about 1200 ms parsing twenty thousand rows.

> 💡 **Step by Step**
> 
> - The parse loop got an 8 ms time budget with `scheduler.yield` and a `setTimeout` fallback.
> - A progress bar updated between pieces so dealers saw it moving.
> - The Cancel button now answered at once because taps ran between pieces.
> - Lead Sonia Batra moved the price comparison maths into a web worker.
> - Field data with long animation frames confirmed no task above 50 ms during import.

![Before the fix the longest task was about 1200 ms and a tap on Cancel waited about 900 ms. After it the longest task was about 8 ms and Cancel answered in about 5 ms while the import took about 1.4 s with a progress bar](../images/breaking-up-long-tasks/story.png)

*A little more total time bought a page that never freezes.*

---

## 6. Compare Strategies in JavaScript

This demo parses twenty thousand rows three ways and sends a tap at 300 ms. It needs Node.js 18 or newer and no packages.

```js
const ROWS = 20000;
const MS_PER_ROW = 0.06;
const YIELD_COST = 1;
const TAP_AT = 300;
const HANDLER_MS = 12;
const LONG = 50;

function run(label, plan) {
  const tasks = plan();
  let clock = 0;
  let tapStart = null;
  const starts = [];
  for (const ms of tasks) {
    if (tapStart === null && clock >= TAP_AT) {
      tapStart = clock;
      clock += HANDLER_MS + YIELD_COST;
    }
    starts.push(clock);
    clock += ms + (tasks.length > 1 ? YIELD_COST : 0);
  }
  if (tapStart === null) tapStart = Math.max(clock, TAP_AT);
  const longest = Math.max(...tasks);
  const long = tasks.filter((ms) => ms > LONG).length;
  const blocking = tasks.reduce((s, ms) => s + Math.max(0, ms - LONG), 0);
  return { label, tasks: tasks.length, longest, long, blocking, wait: Math.round(tapStart - TAP_AT), total: Math.round(clock) };
}

const oneLoop = () => [ROWS * MS_PER_ROW];
const fixedChunks = (size) => () => Array.from({ length: Math.ceil(ROWS / size) }, (_, i) => Math.min(size, ROWS - i * size) * MS_PER_ROW);
const timeBudget = (budget) => () => {
  const perTask = Math.floor(budget / MS_PER_ROW);
  return fixedChunks(perTask)();
};

const rows = [
  run("one loop", oneLoop),
  run("chunks of 2000 rows", fixedChunks(2000)),
  run("yield every 8 ms", timeBudget(8)),
];

const pad = (v, n) => String(v).padEnd(n);
const r1 = (n) => Math.round(n * 10) / 10;
console.log(`parse ${ROWS} rows at ${MS_PER_ROW} ms each and a tap arrives at ${TAP_AT} ms`);
console.log(`${pad("strategy", 22)}${pad("tasks", 7)}${pad("longest", 10)}${pad("long tasks", 12)}${pad("blocking", 11)}${pad("tap waits", 11)}all done`);
for (const r of rows) {
  console.log(`${pad(r.label, 22)}${pad(r.tasks, 7)}${pad(`${r1(r.longest)} ms`, 10)}${pad(r.long, 12)}${pad(`${r1(r.blocking)} ms`, 11)}${pad(`${r.wait} ms`, 11)}${r.total} ms`);
}
console.log(`\neach yield costs about ${YIELD_COST} ms in this model so splitting adds a little total time`);
console.log("rough model and not a browser");
```

Save it as long_tasks.mjs and run `node long_tasks.mjs` in a terminal.

```plaintext
parse 20000 rows at 0.06 ms each and a tap arrives at 300 ms
strategy              tasks  longest   long tasks  blocking   tap waits  all done
one loop              1      1200 ms   1           1150 ms    900 ms     1200 ms
chunks of 2000 rows   10     120 ms    10          700 ms     63 ms      1223 ms
yield every 8 ms      151    8 ms      0           0 ms       5 ms       1364 ms

each yield costs about 1 ms in this model so splitting adds a little total time
rough model and not a browser
```

One loop makes the tap wait 900 ms. Fixed chunks of 2000 rows still leave ten long tasks. An 8 ms budget leaves none and the tap waits 5 ms while the whole job takes about 160 ms longer. It is a rough model and not a browser.

---

## 7. Common Mistakes

These undo the split.

- **Chunks by count.** A size that is fine on a laptop is still long on a cheap phone.
- **Yielding with a microtask.** An awaited resolved promise does not let input or paint run.
- **Yielding too often.** Thousands of tiny tasks add overhead. Aim for a few ms per piece.
- **Heavy work before feedback.** The user sees nothing happen after a tap.
- **Splitting what belongs in a worker.** Pure number crunching should leave the main thread.

---

## 8. Interview Questions

These check that you understand the main thread.

| Question | Short Answer |
|---|---|
| What is a long task? | Any main thread task over 50 ms. |
| Why does await on a resolved promise not yield? | Microtasks run before the browser gets a turn so input still waits. |
| Time budget or fixed chunk size? | Time budget because device speed varies. |
| scheduler.yield or setTimeout? | scheduler.yield keeps your place in line with setTimeout as the fallback. |
| When do you use a worker instead? | When the work needs no DOM and runs long on its own. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Long tasks over 50 ms block taps and paint.
- Find them in the Performance panel and with long animation frames.
- Yield on a time budget with scheduler.yield and a setTimeout fallback.
- Paint feedback first in event handlers.
- Move pure computation to a web worker.

Some long tasks come from events that fire too often. The next lesson **Debounce and Throttle** calms them down.
