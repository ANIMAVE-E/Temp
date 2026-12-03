# Debounce and Throttle

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/debounce-and-throttle

Some browser events fire far more often than your code needs. A user typing a word fires one input event per key. Scrolling fires dozens of events a second. **Debounce and throttle** are two small wrappers that cut those calls down so the main thread and the network are not flooded.

![Raw events run the handler every time and scroll fires about 60 times a second. Debounce runs once after events stop and suits a search box. Throttle runs at most once per window and suits scroll and resize](../images/debounce-and-throttle/overview.png)

*Same events and two ways to calm them.*

This lesson covers how each wrapper works and when to pick which and the mistakes that break them. A Dibrugarh tea auction portal shows the fix and a Node demo replays real event streams on a fake clock. **Breaking Up Long Tasks** already covered work that is slow even when it runs once.

---

## 1. Understanding Debounce and Throttle

A few words cover the whole idea.

- **Debounce:** Wait until events stop for a set time and then run once.
- **Throttle:** Run at most once in each time window no matter how many events arrive.
- **Leading call:** Running on the first event of a burst.
- **Trailing call:** Running once more after the burst with the latest values.
- **Max wait:** A cap so a debounced call still runs during a very long burst.

> 💡 **Think of It Like This**
> 
> A lift in an office building does not leave the moment one person steps in. It waits a few seconds after the last person enters and then goes. That is debounce.
> 
> A metro train leaves the platform every four minutes however many people arrive. That is throttle.
> 
> **The people are events. The lift waits for quiet. The metro keeps a steady rhythm.**

---

## 2. How Debounce Works

Every new event cancels the pending timer and starts a fresh one. Only the last event in a burst gets through.

![A key is pressed and the old timer is cancelled and a new 300 ms timer starts. If another key comes before it ends the cycle repeats. If not one search goes out for the full text](../images/debounce-and-throttle/debounce.png)

*Only the quiet moment after typing triggers work.*

```js
function debounce(fn, wait) {
  let timer;
  const run = (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), wait);
  };
  run.cancel = () => clearTimeout(timer);
  return run;
}

const search = debounce((text) => fetchResults(text), 300);
input.addEventListener("input", (e) => search(e.target.value));
```

Pair a debounced search with an `AbortController` so a slow old answer cannot replace a newer one. **Request Deduplication, Cancellation and Retry** covered that.

---

## 3. How Throttle Works

Throttle lets the first event through and then ignores the rest until the window ends. A trailing call makes sure the final position is not lost.

![A scroll event arrives. If the handler has not run in the last 100 ms it runs now. Otherwise the latest event is kept and runs once when the window ends](../images/debounce-and-throttle/throttle.png)

*A steady beat during a long burst.*

- **Timer Throttle**: Runs at a fixed interval such as every 100 ms. Good for saving scroll position or sending analytics.
- **Frame Throttle**: Uses `requestAnimationFrame` so the update runs once per frame. Best for anything that moves on screen.

For visual updates prefer the frame version and add `{ passive: true }` to scroll and touch listeners so scrolling never waits for your handler. **Event Loop, Microtasks and requestAnimationFrame** explained frames.

---

## 4. Which One to Pick

Ask one question. Do you need updates during the burst or only after it?

| Event | Pick | Typical Wait |
|---|---|---|
| Search as you type | Debounce | 200 to 400 ms |
| Autosave a form | Debounce with max wait | 1 s with a 5 s cap |
| Window resize layout | Debounce or frame throttle | One frame or 150 ms |
| Scroll position or progress bar | Frame throttle | One frame |
| Infinite scroll check | Throttle | 100 to 200 ms |
| Button double clicks | Leading throttle or a disabled state | Until the request ends |

> **Golden Rule**
> 
> Debounce when only the final value matters. Throttle when the user needs to see progress while the events keep coming.

---

## 5. A Real Story: The Tea Auction That Flooded Its Server

Dibrugarh in upper Assam is ringed by tea gardens. A company there runs an online portal where buyers search lots and follow a live price chart during auctions.

Founder Rimjhim Bhuyan saw the search server struggle every auction morning. Developer Debojit Phukan opened the network panel and saw a request for every key and a scroll handler running on every event.

> 💡 **Step by Step**
> 
> - The lot search got a 300 ms debounce and an AbortController for stale requests.
> - Typing assam orthodox with one pause now sent two searches instead of fourteen.
> - The chart header that tracks scroll got a 100 ms throttle with a trailing call.
> - Scroll listeners became passive.
> - Lead Nayanmoni Sonowal added cancel on unmount so no timer fired after a page change.

![Before the fix each query sent about 14 requests and the scroll handler ran about 120 times in 2 seconds and results flickered. After it each query sent two requests and the handler ran about 21 times and results stayed stable](../images/debounce-and-throttle/story.png)

*Fewer calls and calmer screens.*

---

## 6. Replay Events in JavaScript

This demo builds both wrappers on a fake clock so the output is the same every run. It needs Node.js 18 or newer and no packages.

```js
function createClock() {
  let now = 0;
  const timers = [];
  return {
    now: () => now,
    setTimeout(fn, ms) {
      const t = { at: now + ms, fn, live: true };
      timers.push(t);
      return t;
    },
    clearTimeout(t) {
      if (t) t.live = false;
    },
    advanceTo(time) {
      for (;;) {
        const due = timers.filter((t) => t.live && t.at <= time).sort((a, b) => a.at - b.at)[0];
        if (!due) break;
        now = due.at;
        due.live = false;
        due.fn();
      }
      now = time;
    },
  };
}

function debounce(clock, fn, wait) {
  let timer = null;
  return (...args) => {
    clock.clearTimeout(timer);
    timer = clock.setTimeout(() => fn(...args), wait);
  };
}

function throttle(clock, fn, wait) {
  let last = -Infinity;
  let timer = null;
  let pending = null;
  return (...args) => {
    const left = wait - (clock.now() - last);
    if (left <= 0) {
      last = clock.now();
      fn(...args);
      return;
    }
    pending = args;
    if (!timer) {
      timer = clock.setTimeout(() => {
        timer = null;
        last = clock.now();
        fn(...pending);
      }, left);
    }
  };
}

function replay(events, makeHandler) {
  const clock = createClock();
  const calls = [];
  const handler = makeHandler(clock, (value) => calls.push({ at: clock.now(), value }));
  for (const e of events) {
    clock.advanceTo(e.at);
    handler(e.value);
  }
  clock.advanceTo(events[events.length - 1].at + 1000);
  return calls;
}

const typing = [];
let t = 0;
for (const word of ["assam", " orthodox"]) {
  for (const ch of word) {
    t += 120;
    typing.push({ at: t, value: (typing.at(-1)?.value ?? "") + ch });
  }
  t += 600;
}

const scroll = Array.from({ length: 120 }, (_, i) => ({ at: i * 16, value: i * 40 }));

const show = (label, calls) =>
  console.log(`  ${label.padEnd(22)}${String(calls.length).padEnd(6)}${calls.map((c) => c.at).slice(0, 6).join(" ")}${calls.length > 6 ? " ..." : ""}`);

console.log(`search box: ${typing.length} keystrokes typed as "assam orthodox" with one pause`);
console.log(`  ${"handler".padEnd(22)}${"calls".padEnd(6)}times in ms`);
show("raw input", replay(typing, (c, fn) => fn));
show("debounce 300 ms", replay(typing, (c, fn) => debounce(c, fn, 300)));
const searches = replay(typing, (c, fn) => debounce(c, fn, 300)).map((x) => `"${x.value}"`).join(" and ");
console.log(`  debounced searches sent: ${searches}`);

console.log(`\nprice chart scroll: ${scroll.length} scroll events over ${scroll.at(-1).at} ms`);
console.log(`  ${"handler".padEnd(22)}${"calls".padEnd(6)}times in ms`);
show("raw scroll", replay(scroll, (c, fn) => fn));
show("throttle 100 ms", replay(scroll, (c, fn) => throttle(c, fn, 100)));
show("debounce 100 ms", replay(scroll, (c, fn) => debounce(c, fn, 100)));
console.log("\ndebounce on scroll fires only after scrolling stops so the header never updates mid scroll");
```

Save it as debounce_throttle.mjs and run `node debounce_throttle.mjs` in a terminal.

```plaintext
search box: 14 keystrokes typed as "assam orthodox" with one pause
  handler               calls times in ms
  raw input             14    120 240 360 480 600 1320 ...
  debounce 300 ms       2     900 2580
  debounced searches sent: "assam" and "assam orthodox"

price chart scroll: 120 scroll events over 1904 ms
  handler               calls times in ms
  raw scroll            120   0 16 32 48 64 80 ...
  throttle 100 ms       21    0 100 200 300 400 500 ...
  debounce 100 ms       1     2004

debounce on scroll fires only after scrolling stops so the header never updates mid scroll
```

Fourteen keystrokes become two debounced searches for the two finished words. On scroll the throttle runs 21 times at a steady beat. A debounce on scroll runs once at the very end so the header would freeze while the user scrolls.

---

## 7. Common Mistakes

These look right and still fail.

- **Creating the wrapper inside a render.** A React component that calls debounce on every render gets a new timer each time. Keep it in a ref or memo.
- **No cleanup.** A pending call fires after the component is gone. Call cancel on unmount.
- **Debouncing scroll feedback.** Nothing moves until the user stops.
- **Waiting far too much.** A one second search debounce feels broken.
- **Hiding slow work.** If one call takes 300 ms the wrapper does not help. Fix the work.

---

## 8. Interview Questions

These are asked in almost every frontend round.

| Question | Short Answer |
|---|---|
| Debounce or throttle? | Debounce runs after events stop. Throttle runs at most once per window. |
| Write a debounce. | Clear the old timer and set a new one with the latest arguments. |
| What is a trailing call? | One last run after the burst so the final value is used. |
| Why add max wait? | So a long burst still triggers a run now and then. |
| How do you throttle visual updates? | Once per frame with requestAnimationFrame. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Debounce waits for quiet and runs once.
- Throttle runs at a steady rhythm during the burst.
- Use a frame throttle for anything on screen.
- Cancel stale requests and pending timers.
- Keep wrappers stable across renders.

Even calm events are slow when the page renders ten thousand rows. The next lesson **List Virtualization** renders only what is visible.
