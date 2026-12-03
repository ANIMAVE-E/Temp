# The Main Thread and Long Tasks

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/the-main-thread-and-long-tasks

Every tab gets one main thread. Your JavaScript runs there. So do style and layout and paint and the handler for every tap and key press. The thread does one thing at a time. When a single piece of work runs for more than 50 ms it is called a **long task**. While it runs a tap cannot even begin to be handled and the screen cannot change. Users feel it as a page that ignores them. Long tasks are the main reason a page that loads quickly can still feel slow to use.

![One main thread sits in the middle doing one job at a time. Around it are your JavaScript and framework rendering and style and layout and paint records and HTML parsing and input events and their handlers and some garbage collection work and timers and promise callbacks and analytics and other third party scripts](../images/the-main-thread-and-long-tasks/overview.png)

*Everything around the centre takes turns on the same thread.*

This lesson explains what runs on the main thread and why 50 ms is the line for a long task. It shows how long tasks hurt Interaction to Next Paint and how to find them. You will read how a phulkari store in Amritsar cut the delay on its filter chips from well over half a second to a few milliseconds. A JavaScript demo replays two quick taps on a busy main thread before and after the fix.

---

## 1. Understanding the Main Thread

These terms come up in every conversation about responsiveness.

- **Main thread:** The one thread in a tab that runs JavaScript and style and layout and paint and input handlers.
- **Task:** One piece of work that the event loop runs from start to end without stopping.
- **Long task:** A task that keeps the main thread busy past the 50 ms mark.
- **Blocking time:** The part of a long task beyond 50 ms. Lighthouse adds it up during page load and calls the sum Total Blocking Time.
- **Interaction to Next Paint:** A Core Web Vital that measures how long the page takes to paint after a tap or click or key press. It reports one of the slowest interactions a user had.
- **Yielding:** Ending the current task on purpose so the browser can handle input and paint before your work carries on.

> 💡 **Think of It Like This**
> 
> Think about the photocopy shop outside a college during exam week. There is one machine and one operator.
> 
> A student hands over three hundred pages of notes. The operator starts and the machine runs for twenty minutes. Behind him another student needs one copy of an admit card for an exam that starts in ten minutes. She is not asking for much. The machine is simply busy.
> 
> A wise operator copies fifty pages and then looks up. He copies the admit card in thirty seconds and goes back to the notes. The big job ends a minute later than it would have. Nobody misses an exam.
> 
> **The machine is the main thread. Three hundred pages in one go is a long task. The admit card is a tap waiting for a response. Looking up after fifty pages is yielding.**

---

## 2. What Shares the Main Thread

Almost everything that makes a page feel alive runs on this one thread.

| Work | Example | Can It Leave the Main Thread |
|---|---|---|
| Your JavaScript | Event handlers and framework rendering | Only work that never touches the DOM can move to a worker |
| Style and layout | Working out styles and box positions | No |
| Paint | Recording drawing instructions | No. Raster and compositing already happen elsewhere |
| HTML parsing | Building the DOM as bytes arrive | No |
| Third party scripts | Analytics and chat widgets and ads | Rarely |
| Garbage collection | Freeing memory your code no longer uses | Partly. Engines do much of it on helper threads |

Every row competes for the same time. A slow analytics script and your own click handler wait for each other. A busy frame of layout delays the next tap just as much as your code does.

---

## 3. Why 50 ms Is the Line

People feel a response within about 100 ms as instant. If every task stays under 50 ms then a tap that arrives at the worst moment waits at most 50 ms. That leaves the other half of the budget for the handler and the paint.

![A tap handler of 30 ms is not a long task and adds no blocking time. Parsing a big JSON reply takes 80 ms which adds 30 ms. A filter chip handler of 650 ms adds 600 ms](../images/the-main-thread-and-long-tasks/blocking.png)

*Only the part beyond 50 ms counts as blocking time.*

Total Blocking Time is a lab number from page load. Real users meet the same problem long after load whenever they tap. That is what INP measures.

---

## 4. How Long Tasks Hurt INP

Every interaction has three parts and a long task can stretch any of them.

![The shopper taps a filter chip. Input delay is the wait for the task already running. Processing time covers your handlers running to the end. Presentation delay is style and layout and paint. Then the next paint shows the response](../images/the-main-thread-and-long-tasks/inp.png)

*INP covers the whole path from the tap to the next paint.*

- **Input delay** grows when some other long task is already running as the tap arrives.
- **Processing** grows when your own handler is the long task.
- **Presentation delay** grows when the handler changes so much of the DOM that style and layout and paint take a long time.

An INP of 200 ms or less counts as good. Above 500 ms counts as poor. It is one of the three Core Web Vitals along with Largest Contentful Paint and Cumulative Layout Shift.

To find long tasks record a trace in the DevTools Performance panel. Each long task carries a red triangle and the part beyond 50 ms is shaded with red stripes. In the field Chromium based browsers report long tasks to a PerformanceObserver.

```js
const observer = new PerformanceObserver((list) => {
  for (const entry of list.getEntries()) {
    console.log(`long task ${Math.round(entry.duration)} ms at ${Math.round(entry.startTime)} ms`);
  }
});
observer.observe({ type: "longtask", buffered: true });
```

---

## 5. Breaking Up Long Tasks

The goal is never to do less useful work. The goal is to let taps and paints through while that work happens.

1. **Paint the feedback first.** Make the small visible change and then yield so the browser can show it at once.
2. **Work in slices.** Check the clock as you go and yield every few milliseconds.
3. **Drop stale work.** When a newer input arrives stop the work for the older one.
4. **Do less up front.** Render what is on screen now and the rest when it is needed.
5. **Push the rest later.** Analytics and storage writes can wait until after the paint.

```js
function yieldToMain() {
  if (globalThis.scheduler?.yield) return scheduler.yield();
  return new Promise((resolve) => setTimeout(resolve, 0));
}

async function applyFilter(chip, products) {
  markSelected(chip);
  const run = ++currentRun;
  await yieldToMain();
  const matches = [];
  let sliceStart = performance.now();
  for (const product of products) {
    if (product.tags.includes(chip)) matches.push(product);
    if (performance.now() - sliceStart > 8) {
      await yieldToMain();
      if (run !== currentRun) return;
      sliceStart = performance.now();
    }
  }
  renderFirstScreen(matches);
  setTimeout(() => sendAnalytics(chip), 0);
}
```

`scheduler.yield()` is not in every browser yet so the timer is the fallback. Pure computation with no DOM access can also move to a Web Worker. That gets its own lesson later in this module.

> **Golden Rule**
> 
> Keep every task under 50 ms. Paint the user's feedback first and do the rest in small slices.

---

## 6. A Real Story: The Filter Chips That Ignored Every Tap

Amritsar is known for phulkari embroidery and handmade juttis. A small brand there sells both online to customers across India and abroad. Shoppers browse about three thousand products and narrow them down with filter chips such as Cotton and Under 1000.

Founder Harpreet Dhillon kept getting the same message on WhatsApp. The filters do not work. Shoppers tapped a chip and nothing happened so they tapped again. Search Console showed the store's mobile INP as poor at about 680 ms.

Frontend developer Simran Arora recorded a tap in the Performance panel on a budget phone. One click task ran for about 650 ms under a red triangle. Inside it the handler filtered and sorted every product and rendered all three thousand cards. It also built an analytics event with the full product list and saved the filters to local storage. A second tap during that time simply waited in the queue.

> 💡 **Step by Step**
> 
> - She made the handler mark the chip as selected and show a thin loading bar first. Then it yielded so the browser could paint that change at once.
> - She split the filtering into slices that each stop after roughly 8 ms with a yield between them.
> - She kept a run counter so a newer tap dropped the older filter work instead of finishing it.
> - She rendered only the first screen of 24 cards and added the rest as the shopper scrolled.
> - She moved the analytics event and the storage write into later tasks after the paint.

![Chip feedback moved from after all the work to painted first. Filtering moved from one task of about 650 ms to slices of about 8 ms. A second tap used to wait for the first to finish and now drops the older work. Cards rendered went from all 3000 at once to the first screen of 24. INP on mobile went from about 680 ms to about 120 ms](../images/the-main-thread-and-long-tasks/story.png)

*Same filters and same products. No task long enough to block a tap.*

Within a month the store's mobile INP moved into the good range and the WhatsApp complaints stopped. Rendering fewer cards saved real work. Most of the gain came from cutting the rest into pieces small enough for taps to get through.

---

## 7. Replay Two Taps in Code

This demo models one main thread with a task queue and a paint every frame. A virtual clock moves forward as work is done so the output never changes. A shopper taps Cotton and then taps Under 1000 just 200 ms later.

The code needs Node.js 18 or newer and uses no packages.

```js
const FRAME_US = 16667;
const PAINT_US = 4000;
const PRODUCTS = 3000;
const FILTER_US = 100;
const CARD_US = 100;
const FIRST_SCREEN = 24;
const SLICE_US = 8000;
const LONG_TASK_US = 50000;
const TAPS = [
  { at: 0, chip: "Cotton" },
  { at: 200000, chip: "Under 1000" },
];

const ms = (us) => `${Math.round(us / 1000)} ms`;

function createThread() {
  return { now: 0, seq: 0, queue: [], dirty: false, nextFrame: FRAME_US, tasks: [], taps: [], results: null, shown: {} };
}

const post = (t, at, name, run) => t.queue.push({ at, name, run, seq: t.seq++ });
const busy = (t, us) => { t.now += us; };

function paint(t) {
  busy(t, PAINT_US);
  for (const tap of t.taps) if (tap.end !== undefined && tap.paintedAt === undefined) tap.paintedAt = t.now;
  if (t.results) {
    t.shown[t.results] = t.now;
    t.results = null;
  }
  t.dirty = false;
  t.nextFrame = (Math.floor(t.now / FRAME_US) + 1) * FRAME_US;
}

function runThread(t) {
  while (t.queue.length || t.dirty) {
    if (t.dirty && t.now >= t.nextFrame) {
      paint(t);
      continue;
    }
    const ready = t.queue.filter((q) => q.at <= t.now).sort((a, b) => a.at - b.at || a.seq - b.seq);
    if (ready.length) {
      const task = ready[0];
      t.queue.splice(t.queue.indexOf(task), 1);
      const start = t.now;
      task.run();
      t.tasks.push({ name: task.name, us: t.now - start });
      continue;
    }
    const nextTask = Math.min(...t.queue.map((q) => q.at));
    t.now = t.dirty ? Math.min(nextTask, t.nextFrame) : nextTask;
    if (!t.dirty) t.nextFrame = Math.max(t.nextFrame, Math.ceil(t.now / FRAME_US) * FRAME_US);
  }
}

function oneBigHandler(t, tap) {
  return () => {
    tap.start = t.now;
    busy(t, PRODUCTS * FILTER_US);
    busy(t, PRODUCTS * CARD_US);
    busy(t, 40000);
    busy(t, 10000);
    t.dirty = true;
    t.results = tap.chip;
    tap.end = t.now;
  };
}

function feedbackFirstHandler(t, tap, state) {
  return () => {
    tap.start = t.now;
    busy(t, 2000);
    t.dirty = true;
    tap.end = t.now;
    const run = ++state.run;
    let done = 0;
    const slice = () => {
      if (run !== state.run) return;
      const start = t.now;
      while (done < PRODUCTS && t.now - start < SLICE_US) {
        busy(t, FILTER_US);
        done++;
      }
      if (done < PRODUCTS) {
        post(t, t.now, "filter slice", slice);
        return;
      }
      post(t, t.now, "render first screen", () => {
        busy(t, FIRST_SCREEN * CARD_US);
        t.dirty = true;
        t.results = tap.chip;
        post(t, t.now, "analytics", () => busy(t, 40000));
        post(t, t.now, "save filters", () => busy(t, 10000));
      });
    };
    post(t, t.now, "filter slice", slice);
  };
}

function scenario(title, makeHandler) {
  const t = createThread();
  const state = { run: 0 };
  for (const tapAt of TAPS) {
    const tap = { ...tapAt };
    t.taps.push(tap);
    post(t, tap.at, `tap ${tap.chip}`, makeHandler(t, tap, state));
  }
  runThread(t);
  console.log(title);
  console.log(`   ${"tap".padEnd(12)}${"input delay".padStart(12)}${"processing".padStart(12)}${"to paint".padStart(10)}${"total".padStart(9)}`);
  for (const tap of t.taps) {
    const cells = [tap.start - tap.at, tap.end - tap.start, tap.paintedAt - tap.end, tap.paintedAt - tap.at].map(ms);
    console.log(`   ${tap.chip.padEnd(12)}${cells[0].padStart(12)}${cells[1].padStart(12)}${cells[2].padStart(10)}${cells[3].padStart(9)}`);
  }
  const long = t.tasks.filter((x) => x.us > LONG_TASK_US);
  const blocking = long.reduce((sum, x) => sum + x.us - LONG_TASK_US, 0);
  const worst = Math.max(...t.tasks.map((x) => x.us));
  console.log(`   tasks run ${t.tasks.length}   longest ${ms(worst)}   long tasks ${long.length}   blocking time ${ms(blocking)}`);
  const last = TAPS[TAPS.length - 1];
  console.log(`   results for ${last.chip} on screen ${ms(t.shown[last.chip] - last.at)} after its tap\n`);
}

console.log(`Budget phone model: ${FILTER_US / 1000} ms to filter one product and ${CARD_US / 1000} ms to render one card.`);
console.log(`${PRODUCTS} products. The shopper taps ${TAPS.map((x) => `${x.chip} at ${ms(x.at)}`).join(" and ")}.\n`);
scenario("A. One click handler does everything", oneBigHandler);
scenario("B. Feedback first then small slices", feedbackFirstHandler);
```

Save the file as long_tasks.mjs and run `node long_tasks.mjs` in a terminal.

```plaintext
Budget phone model: 0.1 ms to filter one product and 0.1 ms to render one card.
3000 products. The shopper taps Cotton at 0 ms and Under 1000 at 200 ms.

A. One click handler does everything
   tap          input delay  processing  to paint    total
   Cotton              0 ms      650 ms      4 ms   654 ms
   Under 1000        454 ms      650 ms      4 ms  1108 ms
   tasks run 2   longest 650 ms   long tasks 2   blocking time 1200 ms
   results for Under 1000 on screen 1108 ms after its tap

B. Feedback first then small slices
   tap          input delay  processing  to paint    total
   Cotton              0 ms        2 ms     20 ms    22 ms
   Under 1000          6 ms        2 ms      4 ms    12 ms
   tasks run 69   longest 40 ms   long tasks 0   blocking time 0 ms
   results for Under 1000 on screen 318 ms after its tap
```

Here is what each part of the code does.

1. **runThread.** Paints when a frame is due and something changed. Otherwise it runs the oldest ready task and records how long it took.
2. **oneBigHandler.** The old handler. It filters and renders every card and sends analytics and saves inside one task.
3. **feedbackFirstHandler.** The new handler. It marks the chip and then posts filter slices that stop near 8 ms. A newer tap makes older slices stop.
4. **scenario.** Prints the three parts of each interaction plus the long tasks and their blocking time.

In version A the second tap waits 454 ms before its handler even starts and takes 1108 ms in total. That is the input delay a real shopper feels. In version B neither tap waits more than a few milliseconds and no task crosses 50 ms. Results for the second chip also arrive far sooner because the older work was dropped. The costs per product are assumptions. The shape of the timeline is what a real trace shows.

Try these changes yourself.

1. Set SLICE_US to 60000 and watch long tasks and input delay return in version B.
2. Move the second tap to 700000 so it arrives after version A has finished.
3. Raise PRODUCTS to 10000 and compare the blocking time of both versions.

---

## 8. Common Mistakes

These mistakes keep the main thread busy at exactly the wrong moments.

- Doing all the work for a tap inside one handler before anything visible changes.
- Rendering thousands of rows when the screen shows twenty.
- Letting work for an old input finish after a newer input has replaced it.
- Sending analytics and writing to storage before the response is painted.
- Measuring only load metrics and never the delay on taps.
- Testing on a fast laptop where a 650 ms task on a phone takes 100 ms.

---

## 9. Interview Questions

These questions check whether you can find and fix long tasks.

| Question | Short Answer |
|---|---|
| What runs on the main thread? | JavaScript and style and layout and paint records and HTML parsing and input handlers. |
| What is a long task? | Any task longer than 50 ms. |
| Why 50 ms? | A tap arriving mid task waits at most 50 ms and the rest of a 100 ms budget is left for the response. |
| What is Total Blocking Time? | The sum of the time beyond 50 ms in every long task during page load. |
| What are the three parts of INP? | Input delay and processing and presentation delay. |
| How do you break up a long task? | Paint feedback first and then work in slices and yield between them. Drop stale work and defer what the user cannot see. |
| How do you find long tasks? | Red triangles in the DevTools Performance panel and a PerformanceObserver for the longtask type. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- One main thread runs JavaScript and rendering and input handlers.
- A task longer than 50 ms blocks taps and paints.
- Blocking time is the part of each long task beyond 50 ms.
- INP adds input delay and processing and presentation delay.
- Paint feedback first and then do the work in small slices.
- Drop stale work and defer analytics and storage writes.

The next lesson **requestIdleCallback and Scheduling Work** shows how to run less urgent work when the browser has nothing more pressing waiting.
