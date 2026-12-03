# Event Loop, Microtasks and requestAnimationFrame

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/event-loop-microtasks-and-requestanimationframe

A page has one main thread and it can do one thing at a time. Clicks and timers and network replies and your own promise callbacks all want a turn on it. Drawing the next frame wants a turn too. The **event loop** is the rule that decides who goes next. It runs one task and then every **microtask** that is waiting. Only after that may it draw a frame. Getting this order wrong produces some of the most confusing bugs on the frontend. A progress bar stays stuck while the code is clearly running. A cancel button does nothing until it is too late.

![The loop takes one task from a queue and runs it until the call stack is empty. Then it runs every microtask including new ones. If a new frame is due it runs frame callbacks and then style and layout and paint. Then it takes the next task](../images/event-loop-microtasks-and-requestanimationframe/overview.png)

*One task then all microtasks then maybe a frame. Over and over.*

This lesson explains one turn of the event loop and the difference between tasks and microtasks. It shows where requestAnimationFrame fits and why awaiting a promise never lets the browser paint. You will read how a marks import for a school in Dehradun froze its own progress bar. A JavaScript demo models the loop and replays the import before and after the fix.

---

## 1. Understanding the Event Loop

These words describe how work takes turns on the main thread.

- **Call stack:** The functions running right now. While it is not empty nothing else on the main thread can run.
- **Task:** One unit of work such as a click handler or a timer callback or a message. Older articles call it a macrotask.
- **Microtask:** A small callback that runs as soon as the current task finishes. Promise callbacks and the code after an `await` are microtasks.
- **Event loop:** The cycle that picks a task and runs it and drains the microtasks and then maybe draws a frame.
- **Frame:** One picture on the screen. Most screens show 60 a second and many phones show 90 or 120.
- **requestAnimationFrame:** A way to ask the browser to call a function just before it draws the next frame.

> 💡 **Think of It Like This**
> 
> Think about a small bank branch with one cashier and a token machine at the door. Customers take a token and wait. A display above the counter shows the token being served.
> 
> The cashier serves one token at a time. While she serves you she also finishes every small follow up you raise. Update my passbook. Also deposit this cheque. Only when you have nothing more does she call the next token.
> 
> A clerk refreshes the display board every so often and only between customers. If you hand him a note that says show this on the next refresh he does it just before he updates the board.
> 
> If one customer keeps raising one more follow up the queue never moves and the board never changes. Everyone else stares at an old token number.
> 
> **The cashier is the main thread. Each token is a task. Your follow ups are microtasks. The board refresh is rendering. The note for the clerk is requestAnimationFrame.**

---

## 2. One Turn of the Loop

The event loop repeats the same few steps for as long as the page is open.

1. **Pick a task.** Take the oldest ready task from a task queue. A click or a timer or a message from a worker.
2. **Run it to the end.** JavaScript runs until the call stack is empty. Nothing can interrupt it halfway.
3. **Drain the microtasks.** Run every queued microtask. Microtasks added along the way also run in this same pass.
4. **Maybe render.** If a frame is due run the requestAnimationFrame callbacks and then style and layout and paint.
5. **Go round again.** Pick the next task.

At 60 frames a second a frame is due about every 16.7 ms. A 120 Hz phone leaves only about 8 ms. A frame can only be drawn between tasks. A task that runs for 300 ms holds back every frame and every click for those 300 ms.

---

## 3. Tasks and Microtasks

Both are callbacks waiting for a turn. They differ in when that turn comes.

![Tasks hold clicks and keys and timers and messages and one runs in each turn of the loop. Microtasks hold promise callbacks and await and queueMicrotask and they run right after the current task until none are left. Frame callbacks hold requestAnimationFrame and run once per frame just before style and layout](../images/event-loop-microtasks-and-requestanimationframe/queues.png)

*Three queues with three different rules for when they run.*

Here is a snippet that touches all three.

```js
console.log("script start");
setTimeout(() => console.log("setTimeout 0"), 0);
requestAnimationFrame(() => console.log("requestAnimationFrame"));
Promise.resolve().then(() => console.log("promise then"));
queueMicrotask(() => console.log("queueMicrotask"));
console.log("script end");
```

In a browser the console prints these lines.

```plaintext
script start
script end
promise then
queueMicrotask
setTimeout 0
requestAnimationFrame
```

The first four lines always come in this order. The script is the current task so it finishes first. The two microtasks run the moment it ends. The last two lines can swap places. The timer waits as a task and the frame callback waits for the next frame. Which one wins depends on where the browser is in its frame.

An `await` follows the same rule. The code after it resumes as a microtask. So an async function that only awaits values already at hand never gives the browser a chance to paint. It only looks like it is pausing.

The extreme case is a microtask that keeps queuing another one.

![A microtask runs and queues one more microtask. The queue never empties so no task runs and no frame is drawn](../images/event-loop-microtasks-and-requestanimationframe/starve.png)

*A chain of microtasks can freeze a page as badly as an endless loop.*

> **Golden Rule**
> 
> Awaiting a promise does not let the browser paint. Only ending the current task does.

---

## 4. Where requestAnimationFrame Fits

requestAnimationFrame calls you just before the browser draws the next frame. That is the right moment for visual changes. Your styles land in that frame and nothing is drawn twice.

- **setTimeout for Animation**: Runs on its own clock and drifts against the screen. Some frames get two updates and some get none. It keeps firing in background tabs where browsers throttle it.
- **requestAnimationFrame**: Runs once per frame at the refresh rate of the screen. Many updates in one frame collapse into one paint. Browsers pause it in background tabs.

The callback receives a timestamp. Use it to work out how far along the animation should be instead of assuming a fixed frame length. A frame callback that asks for another frame gets it in the next frame and never in the same one.

```js
function slideIn(el, durationMs) {
  let start;
  function frame(time) {
    start ??= time;
    const t = Math.min((time - start) / durationMs, 1);
    el.style.transform = `translateX(${(1 - t) * 100}%)`;
    if (t < 1) requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
}
```

---

## 5. A Real Story: The Marks Import That Froze at Zero

Dehradun is home to many well known boarding schools. A startup there sells a school management app to schools across Uttarakhand. Before every report card season the office staff import marks from spreadsheets.

Principal Gaurav Rawat of a large school complained after the half yearly exams. His office uploaded a sheet with marks for six thousand students. The progress bar sat at zero for about three seconds and then jumped to full. The Cancel button did nothing. One clerk thought the app had hung and uploaded the sheet again. Every student got two sets of marks.

Frontend developer Kaveri Bisht opened the import code. Each row went through an async validateRow function and the loop awaited it. validateRow only checked the numbers. Nothing in it waited for the network or a timer.

```js
async function importMarks(rows, bar) {
  for (let i = 0; i < rows.length; i++) {
    await validateRow(rows[i]);
    saveRow(rows[i]);
    bar.style.width = `${((i + 1) * 100) / rows.length}%`;
  }
}
```

Every await resumed as a microtask. The whole import ran as one long stretch of microtasks after the click. No frame could be drawn in between. The click on Cancel sat in the task queue until the import was over.

> 💡 **Step by Step**
> 
> - She made validateRow a plain function because it never waited for anything.
> - She split the import into chunks of 20 rows and ended the task after each chunk with a zero delay timer.
> - She moved the progress bar update into requestAnimationFrame so it changed at most once per frame.
> - She checked a cancelled flag at the start of each chunk so Cancel stopped the import within one chunk.
> - She disabled the Upload button while an import was running so nobody could start a second one.

```js
async function importMarks(rows, bar) {
  for (let i = 0; i < rows.length; i += 20) {
    if (cancelled) return;
    for (const row of rows.slice(i, i + 20)) {
      validateRow(row);
      saveRow(row);
    }
    const done = Math.min(i + 20, rows.length);
    requestAnimationFrame(() => {
      bar.style.width = `${(done * 100) / rows.length}%`;
    });
    await new Promise((resolve) => setTimeout(resolve, 0));
  }
}
```

![Awaiting every row meant 6000 awaits that all resume as microtasks. No frame was drawn until the whole import ended so progress jumped from 0 to 100 percent and Cancel waited until the import was done. A new task every 20 rows meant 300 small chunks that are each a task. Frames are drawn between chunks so progress moves one step at a time and Cancel works within one chunk](../images/event-loop-microtasks-and-requestanimationframe/story.png)

*The awaits never ended the task. The timer does.*

The import now takes a little longer in total because frames are drawn in between. Nobody noticed. The bar moved smoothly and Cancel answered at once. The next lesson looks at long stretches of work like this one in more depth.

---

## 6. Model the Event Loop in Code

This demo is a small model of the event loop with a task queue and a microtask queue and frame callbacks. A virtual clock moves forward as work is done so the output is the same on every run. It first replays the snippet from section 3. Then it replays the marks import before and after the fix.

The code needs Node.js 18 or newer and uses no packages.

```js
const FRAME_US = 16667;
const ROWS = 6000;
const ROW_US = 500;
const CHUNK = 20;
const CANCEL_AT_US = 1000000;

function createLoop() {
  return { now: 0, seq: 0, tasks: [], micro: [], frames: [], nextFrame: FRAME_US, painted: [], screen: {} };
}

const ms = (us) => `${Math.round(us / 1000)} ms`;
const work = (loop, us) => { loop.now += us; };
const queueTask = (loop, at, name, fn) => loop.tasks.push({ at, name, fn, seq: loop.seq++ });
const queueMicro = (loop, fn) => loop.micro.push(fn);
const requestFrame = (loop, fn) => loop.frames.push(fn);

function render(loop) {
  const callbacks = loop.frames;
  loop.frames = [];
  for (const fn of callbacks) {
    fn();
    drainMicrotasks(loop);
  }
  const shown = JSON.stringify(loop.screen);
  const last = loop.painted[loop.painted.length - 1];
  if (!last || last.shown !== shown) loop.painted.push({ at: loop.now, shown, screen: { ...loop.screen } });
  loop.frameCount = (loop.frameCount ?? 0) + 1;
  loop.nextFrame = (Math.floor(loop.now / FRAME_US) + 1) * FRAME_US;
}

function drainMicrotasks(loop) {
  while (loop.micro.length) loop.micro.shift()();
}

function run(loop, untilUs) {
  while (loop.now < untilUs) {
    const ready = loop.tasks.filter((t) => t.at <= loop.now).sort((a, b) => a.at - b.at || a.seq - b.seq);
    if (loop.now >= loop.nextFrame && (loop.frames.length || loop.dirty)) {
      render(loop);
      loop.dirty = false;
      continue;
    }
    if (ready.length) {
      const task = ready[0];
      loop.tasks.splice(loop.tasks.indexOf(task), 1);
      task.fn();
      drainMicrotasks(loop);
      loop.dirty = true;
      continue;
    }
    const nextTask = Math.min(...loop.tasks.map((t) => t.at), Infinity);
    loop.now = Math.min(nextTask, Math.max(loop.nextFrame, loop.now + 1), untilUs);
    if (loop.now >= loop.nextFrame && !loop.frames.length && !loop.dirty) loop.nextFrame += FRAME_US;
  }
}

function orderPuzzle() {
  const loop = createLoop();
  const out = [];
  queueTask(loop, 0, "script", () => {
    out.push("script start");
    queueTask(loop, 0, "timer", () => out.push("setTimeout 0"));
    requestFrame(loop, () => out.push("requestAnimationFrame"));
    queueMicro(loop, () => out.push("promise then"));
    queueMicro(loop, () => out.push("queueMicrotask"));
    out.push("script end");
  });
  run(loop, 40000);
  console.log("Order for the mixed snippet in this model");
  out.forEach((line, i) => console.log(`   ${i + 1}. ${line}`));
  console.log("");
}

function importWithAwait(loop, ui) {
  let i = 0;
  const step = () => {
    if (ui.cancelled) return;
    if (i >= ROWS) {
      ui.doneAt = loop.now;
      return;
    }
    work(loop, ROW_US);
    i++;
    loop.screen.progress = `${Math.floor((i * 100) / ROWS)}%`;
    queueMicro(loop, step);
  };
  step();
  ui.rowsDone = () => i;
}

function importInChunks(loop, ui) {
  let i = 0;
  const chunk = () => {
    if (ui.cancelled) return;
    const end = Math.min(i + CHUNK, ROWS);
    while (i < end) {
      work(loop, ROW_US);
      i++;
    }
    const pct = `${Math.floor((i * 100) / ROWS)}%`;
    requestFrame(loop, () => { loop.screen.progress = pct; });
    if (i < ROWS) queueTask(loop, loop.now, "next chunk", chunk);
    else ui.doneAt = loop.now;
  };
  chunk();
  ui.rowsDone = () => i;
}

function scenario(name, startImport) {
  const loop = createLoop();
  const ui = { cancelled: false };
  loop.screen.progress = "0%";
  loop.painted.push({ at: 0, shown: JSON.stringify(loop.screen), screen: { ...loop.screen } });
  queueTask(loop, 1000, "click Import", () => startImport(loop, ui));
  queueTask(loop, CANCEL_AT_US, "click Cancel", () => {
    ui.cancelHandledAt = loop.now;
    if (ui.doneAt !== undefined) return;
    ui.cancelled = true;
    loop.screen.progress = "cancelled";
  });
  run(loop, 4000000);
  console.log(name);
  const paints = loop.painted.map((p) => `${p.screen.progress} at ${ms(p.at)}`);
  const shownPaints = paints.length > 8 ? [...paints.slice(0, 4), "...", ...paints.slice(-3)] : paints;
  console.log(`   progress painted   ${shownPaints.join(", ")}`);
  console.log(`   distinct paints    ${loop.painted.length}`);
  const late = ui.doneAt !== undefined && ui.doneAt <= ui.cancelHandledAt ? " after the import had finished" : "";
  console.log(`   Cancel clicked     ${ms(CANCEL_AT_US)} and handled at ${ms(ui.cancelHandledAt)}${late}`);
  console.log(`   rows imported      ${ui.rowsDone()} of ${ROWS}\n`);
}

orderPuzzle();
console.log(`Import of ${ROWS} rows at ${ROW_US / 1000} ms per row. Cancel is clicked at ${ms(CANCEL_AT_US)}.\n`);
scenario("A. await inside the loop for every row", importWithAwait);
scenario(`B. a new task every ${CHUNK} rows and progress in requestAnimationFrame`, importInChunks);
```

Save the file as event_loop.mjs and run `node event_loop.mjs` in a terminal.

```plaintext
Order for the mixed snippet in this model
   1. script start
   2. script end
   3. promise then
   4. queueMicrotask
   5. setTimeout 0
   6. requestAnimationFrame

Import of 6000 rows at 0.5 ms per row. Cancel is clicked at 1000 ms.

A. await inside the loop for every row
   progress painted   0% at 0 ms, 100% at 3001 ms
   distinct paints    2
   Cancel clicked     1000 ms and handled at 3001 ms after the import had finished
   rows imported      6000 of 6000

B. a new task every 20 rows and progress in requestAnimationFrame
   progress painted   0% at 0 ms, 1% at 41 ms, 2% at 71 ms, 3% at 91 ms, ..., 32% at 971 ms, 33% at 991 ms, cancelled at 1017 ms
   distinct paints    35
   Cancel clicked     1000 ms and handled at 1001 ms
   rows imported      2000 of 6000
```

Here is what each part of the code does.

1. **run.** One turn at a time. It renders when a frame is due and something changed. Otherwise it runs the oldest ready task and drains the microtasks.
2. **render.** Runs the frame callbacks and records what the screen shows.
3. **importWithAwait.** The old import. Each row queues the next step as a microtask.
4. **importInChunks.** The new import. Each chunk ends its task and asks for a frame to show progress.
5. **scenario.** Clicks Import at 1 ms and Cancel at 1000 ms and prints every distinct paint.

Version A paints only twice. The bar shows 0% and then 100% three seconds later. Cancel is handled after all 6000 rows are saved. Version B paints dozens of times and stops at 2000 rows one millisecond after the click. Real browsers schedule frames in more complex ways. The order of tasks and microtasks and frames is the part this model gets right.

Try these changes yourself.

1. Set CHUNK to 200 and see the frames thin out because each chunk now takes 100 ms.
2. In importInChunks swap the timer task for queueMicro and watch version B freeze like version A.
3. Move CANCEL_AT_US to 3500000 and see Cancel arrive after both imports have finished.

---

## 7. Common Mistakes

These mistakes come from a fuzzy picture of the loop.

- Believing that an await gives the browser a chance to paint.
- Writing a promise chain that keeps queuing microtasks and starves rendering.
- Animating with setTimeout or setInterval instead of requestAnimationFrame.
- Updating the same element many times in one frame when only the last value is ever seen.
- Writing styles in a frame callback and then reading layout in the same callback.
- Expecting frame callbacks to keep running in a background tab.

---

## 8. Interview Questions

These questions check whether the order of the loop is clear in your head.

| Question | Short Answer |
|---|---|
| What is the event loop? | The cycle that runs one task on the main thread and then all microtasks and then draws a frame when one is due. |
| Task or microtask? | A task is one unit such as a click or a timer. Microtasks run right after the current task and all of them run before the next task. |
| What creates microtasks? | Promise callbacks and code after await and queueMicrotask and MutationObserver. |
| Which runs first between setTimeout 0 and Promise then? | The promise callback. It is a microtask and runs before the next task. |
| When does requestAnimationFrame run? | Once per frame right before the browser works out styles and layout and paints. |
| Why can a progress bar stay stuck in an async loop? | Awaits resume as microtasks and no frame is drawn until the microtask queue is empty. |
| What happens to requestAnimationFrame in a background tab? | Browsers pause it until the tab is visible again. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- The main thread runs one task at a time and each task runs to the end.
- After every task the loop runs all microtasks including new ones.
- A frame can be drawn only between tasks.
- Promise callbacks and code after await are microtasks.
- Frame callbacks fire right before each paint.
- To let the browser paint you must end the task.

The next lesson **The Main Thread and Long Tasks** shows how to find tasks that hog the main thread and how to break them up.
