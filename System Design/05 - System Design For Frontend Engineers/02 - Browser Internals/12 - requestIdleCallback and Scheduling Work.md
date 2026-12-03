# requestIdleCallback and Scheduling Work

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/requestidlecallback-and-scheduling-work

Every page has work that no user is waiting on. Analytics events need sending. A search index could be built before the first search. If all of it runs the moment the page loads it steals the main thread from the very first taps. **requestIdleCallback** lets you hand such work to the browser and say run this when nothing more urgent is waiting. Used well it keeps chores out of the user's way. Used badly it either never runs or causes the very long tasks it was meant to avoid.

![During an animation each frame runs input and tasks then frame callbacks then style and layout and paint. Time left before the next frame is an idle period. On a quiet page the browser gives idle periods of at most 50 ms each](../images/requestidlecallback-and-scheduling-work/overview.png)

*Idle time is whatever the frame leaves over.*

This lesson explains when the browser is idle and how requestIdleCallback hands that time to your code. It covers the deadline object and the timeout option and what work belongs in idle time. It also shows how scheduler.postTask adds clear priorities. You will read how a textbook marketplace in Bhopal stopped its own chores from swallowing the first taps. A demo then replays those chores three ways.

---

## 1. Understanding Idle Time and Scheduling

These words come up whenever people talk about running work at the right moment.

- **Idle period:** A stretch of time when the main thread has no input to handle and no frame to draw.
- **requestIdleCallback:** A browser function that queues a callback for a later idle period.
- **Deadline object:** The argument your idle callback receives. Its `timeRemaining()` method says how many milliseconds of this idle period are left.
- **Timeout:** An optional limit in milliseconds. If no idle period comes in time the callback runs anyway as a normal task.
- **Priority:** How urgent a piece of work is compared with everything else waiting for the main thread.
- **scheduler.postTask:** A newer browser API that queues a task with one of three named priorities.

> 💡 **Think of It Like This**
> 
> Think about the owner of a kirana store in your colony. Customers walk in all day for milk and bread and a packet of chips. Serving them always comes first.
> 
> He also has chores. The shelves need refilling and the ledger needs updating. He does these only when the counter is empty. Each chore takes a minute or two so he can drop it the moment the bell on the door rings. Counting the whole godown is never one of them.
> 
> One chore cannot wait forever. The order for the distributor must go out by six in the evening. If the shop stays busy all day he sends it at half past five anyway and a customer waits a minute.
> 
> **The empty counter is an idle period. A short chore is a slice of idle work that checks the time. The bell is user input. The six o'clock order is a chore with a timeout.**

---

## 2. When the Browser Is Idle

Idle time comes from two places. Both depend on what the page is doing right now.

| Situation | Idle Time You Get |
|---|---|
| A frame finishes early during an animation | The gap before the next frame. Often only a few milliseconds |
| Nothing is animating and no input is waiting | Idle periods of 50 ms or less that can follow one another |
| Every frame uses its whole budget | None at all until the animation stops |
| The main thread is stuck in a long task | None. Idle callbacks wait behind it like everything else |

The 50 ms cap is deliberate. A tap that arrives during an idle period waits until the idle callback returns. With the cap in place that tap is still handled well inside the 100 ms that feels instant. It is the same line you met in the lesson on long tasks.

---

## 3. How requestIdleCallback Works

You pass a function and the browser calls it later with a deadline object.

```js
const pending = [...unsentEvents];

function flushEvents(deadline) {
  while (pending.length && deadline.timeRemaining() > 2) {
    packEvent(pending.shift());
  }
  if (pending.length) requestIdleCallback(flushEvents);
}

const handle = requestIdleCallback(flushEvents);
```

A few rules make this pattern work.

1. **Check the clock between small pieces.** `timeRemaining()` never returns more than 50. Stop when it gets low.
2. **Keep each piece short.** The browser cannot stop your callback halfway. A 30 ms piece started with 3 ms left still blocks the thread for 30 ms.
3. **Ask again for the rest.** A callback that calls requestIdleCallback again runs in a later idle period.
4. **Cancel what you no longer need.** `cancelIdleCallback(handle)` removes a callback that has not run yet.

Support has never been as wide as for requestAnimationFrame. Check that it exists and fall back to a short timer with a small budget.

```js
const whenIdle = "requestIdleCallback" in window
  ? (fn, options) => requestIdleCallback(fn, options)
  : (fn) => setTimeout(() => {
      const start = performance.now();
      fn({ didTimeout: false, timeRemaining: () => Math.max(0, 8 - (performance.now() - start)) });
    }, 1);
```

---

## 4. The Timeout Option

On a busy page idle periods may not come for a long time. A banner that animates for a few seconds can leave almost no gap between frames. The timeout option puts a limit on that wait.

```js
requestIdleCallback(sendAnalytics, { timeout: 2000 });
```

![A callback is queued with a timeout. An idle period before the timeout runs it with some time remaining. Otherwise it runs as a normal task with the didTimeout flag on. Unfinished work asks for another idle callback](../images/requestidlecallback-and-scheduling-work/deadline.png)

*The timeout puts a known upper limit on the wait.*

When the timeout fires the callback runs as an ordinary task. That may be in the middle of an animation. The deadline object then has `didTimeout` set to `true`. Use it to do one small piece of work and queue the rest. Do not treat it as permission to finish the whole job in one go.

---

## 5. What Belongs in Idle Time

Idle callbacks suit work that helps later and that nobody is watching right now.

| Work | Good Fit for Idle Time | Why |
|---|---|---|
| Sending a batch of analytics events | Yes with a timeout | Nobody waits for it but it must go out eventually |
| Building a search index | Yes | It is needed only when the user starts a search |
| Prefetching data or code for the next page | Yes | It makes the next click faster and costs nothing now |
| Changing the DOM | No | The frame is already drawn. A change now forces extra style and layout work. Use requestAnimationFrame instead |
| Showing results the user asked for | No | The user is waiting. It needs a normal or high priority task |
| Work that resolves many promises | With care | Their callbacks run after your idle callback returns and outside its time budget |

> **Golden Rule**
> 
> Idle time is for work that no user is watching. Check timeRemaining between small pieces and give every must run chore a timeout.

---

## 6. Clear Priorities With scheduler.postTask

requestIdleCallback has only one level. The work runs when the browser is idle. Real apps need more levels than that.

![User blocking work such as a tap response runs now or through postTask. User visible work uses postTask with the default priority. Background work such as logs and prefetch uses postTask with background priority. Idle work uses requestIdleCallback with a timeout](../images/requestidlecallback-and-scheduling-work/priorities.png)

*Four levels of urgency and the tool that fits each one.*

`scheduler.postTask` takes a callback and a priority and returns a promise. A `TaskController` lets you change the priority of queued work later or cancel it.

```js
scheduler.postTask(() => renderResults(matches), { priority: "user-visible" });
scheduler.postTask(() => logSearch(query), { priority: "background" });

const warmUp = new TaskController({ priority: "background" });
scheduler.postTask(() => prefetchBookPage(id), { signal: warmUp.signal });

searchBox.addEventListener("focus", () => warmUp.setPriority("user-blocking"));
leaveButton.addEventListener("click", () => warmUp.abort());
```

It is not in every browser yet so check for `scheduler` first. Here is how the two tools compare.

- **requestIdleCallback**: Runs only in idle periods and tells you how much time is left. Best for chores that can wait and must not disturb anything.
- **scheduler.postTask**: Runs as an ordinary task at the priority you choose. You can raise or lower that priority and cancel queued work. Best when several kinds of work compete.

---

## 7. A Real Story: The Textbook Store That Ignored Its First Taps

Bhopal has a large student crowd from its engineering and medical colleges. A startup there runs a marketplace where seniors sell their used textbooks to juniors. The home page shows a banner that slides for the first second and then a grid of category tabs and books.

Founder Aman Shrivastava kept hearing that the category tabs felt dead when the page first opened. Students tapped Engineering and nothing happened. They tapped again and often landed in the wrong category. Search Console showed mobile INP at about 340 ms even though the page loaded fast.

Frontend developer Pallavi Dubey recorded a trace on a budget phone. Right after the load event one timer task ran for about 320 ms. A teammate had moved every chore into a zero delay timer so it would not slow the first paint. Inside it the page built a search index of twelve thousand titles and prefetched forty cover images. It updated the wishlist badge and sent a batch of analytics events. The chores came after load. They still sat right in front of the first taps.

> 💡 **Step by Step**
> 
> - She split the chores into small pieces and ran them through requestIdleCallback. Each piece checked `timeRemaining()` before it started.
> - She gave the analytics send a timeout of two seconds so the sliding banner could never hold it back past that.
> - She moved the wishlist badge out of idle time. The idle callback read the count from storage and a requestAnimationFrame callback wrote it into the DOM.
> - She made the search index idle until urgent. If a student tapped the search box before the index was ready the rest was built at once.
> - She kept a timer fallback with a small time budget for browsers without requestIdleCallback.

![Before the fix the chores ran as one task of about 320 ms and a search waited for all of it. After the fix they run in idle slices and analytics has a 2 second timeout. The badge is written in an animation frame and an early search builds the rest at once. INP on mobile fell from about 340 ms to about 140 ms](../images/requestidlecallback-and-scheduling-work/story.png)

*Same chores. They now run in the gaps.*

The idle until urgent idea deserves a closer look. The work is scheduled lazily. If its result is needed early it simply runs right away.

![The index is built in small idle slices after load. When the student taps the search box a ready index is used at once. An unfinished one has its idle job cancelled and the rest built now](../images/requestidlecallback-and-scheduling-work/urgent.png)

*Lazy at first. Immediate the moment someone needs it.*

```js
function idleUntilUrgent(build) {
  let result;
  let ready = false;
  const handle = requestIdleCallback(() => {
    result = build();
    ready = true;
  });
  return () => {
    if (!ready) {
      cancelIdleCallback(handle);
      result = build();
      ready = true;
    }
    return result;
  };
}

const getIndex = idleUntilUrgent(() => buildIndex(titles));
searchBox.addEventListener("input", () => showMatches(getIndex(), searchBox.value));
```

Within two weeks the store's mobile INP moved into the good range. Nothing was removed from the page. Every chore still ran in the gaps.

---

## 8. Replay the Chores in Code

This demo models the store's main thread on a virtual clock so the output never changes. The banner animates for one second and each frame needs 13 ms of its 16.7 ms. A student taps at 150 ms and at 1040 ms.

The code needs Node.js 18 or newer and uses no packages.

```js
const FRAME_US = 16667;
const BANNER_ENDS_US = 1000000;
const FRAME_WORK_US = 13000;
const MAX_IDLE_US = 50000;
const END_US = 2000000;
const TITLES = 12000;
const TITLE_US = 20;
const BATCH = 100;
const COVERS = 40;
const COVER_US = 1500;
const ANALYTICS_US = 6000;
const TAPS = [150000, 1040000];
const TAP_US = 4000;

const ms = (us) => `${Math.round(us / 1000)} ms`;

function createPage() {
  const page = { now: 0, nextFrame: 0, lastFrame: -1, missed: 0, idleAfter: 0, timers: [], idle: [], tasks: [], waits: [], done: {}, idleRuns: 0 };
  page.work = (us) => { page.now += us; };
  page.setTimeout = (run, delayMs = 0) => page.timers.push({ at: page.now + delayMs * 1000, run });
  page.requestIdleCallback = (fn, options = {}) => {
    const entry = { fn };
    if (options.timeout !== undefined) {
      entry.timer = { at: page.now + options.timeout * 1000, run: () => {
        page.idle.splice(page.idle.indexOf(entry), 1);
        fn({ didTimeout: true, timeRemaining: () => 0 });
      } };
      page.timers.push(entry.timer);
    }
    page.idle.push(entry);
  };
  for (const at of TAPS) page.timers.push({ at, tap: true, run: () => { page.waits.push({ at, wait: page.now - at }); page.work(TAP_US); } });
  return page;
}

function drawFrame(page) {
  const index = Math.floor(page.now / FRAME_US);
  page.missed += Math.max(0, index - page.lastFrame - 1);
  page.lastFrame = index;
  page.work(FRAME_WORK_US);
  page.nextFrame = (Math.floor(page.now / FRAME_US) + 1) * FRAME_US;
}

function runTask(page, run) {
  const start = page.now;
  run();
  page.tasks.push(page.now - start);
}

function runIdlePeriod(page, deadline) {
  const runnable = page.idle;
  page.idle = [];
  while (runnable.length && page.now < deadline) {
    const entry = runnable.shift();
    if (entry.timer) page.timers.splice(page.timers.indexOf(entry.timer), 1);
    page.idleRuns++;
    runTask(page, () => entry.fn({ didTimeout: false, timeRemaining: () => Math.max(0, deadline - page.now) / 1000 }));
  }
  page.idle = [...runnable, ...page.idle];
}

function runPage(page) {
  while (page.now < END_US) {
    const animating = page.now < BANNER_ENDS_US;
    const due = page.timers.filter((t) => t.at <= page.now).sort((a, b) => (b.tap ? 1 : 0) - (a.tap ? 1 : 0) || a.at - b.at);
    if (animating && page.now >= page.nextFrame && !due[0]?.tap) {
      drawFrame(page);
      continue;
    }
    const ready = due[0];
    if (ready) {
      page.timers.splice(page.timers.indexOf(ready), 1);
      runTask(page, ready.run);
      continue;
    }
    const frameAt = animating ? page.nextFrame : Infinity;
    const timerAt = Math.min(...page.timers.filter((t) => !t.tap).map((t) => t.at));
    const deadline = Math.min(page.now + MAX_IDLE_US, frameAt, timerAt);
    if (page.idle.length && page.now >= page.idleAfter) {
      runIdlePeriod(page, deadline);
      page.idleAfter = deadline;
      continue;
    }
    page.now = Math.min(frameAt, ...page.timers.map((t) => t.at), page.idle.length ? page.idleAfter : END_US, END_US);
  }
}

function buildIndex(page) {
  let done = 0;
  const step = (deadline) => {
    while (done < TITLES && deadline.timeRemaining() >= (BATCH * TITLE_US) / 1000) {
      page.work(BATCH * TITLE_US);
      done += BATCH;
    }
    if (done < TITLES) page.requestIdleCallback(step);
    else page.done.index = page.now;
  };
  return step;
}

function prefetchCovers(page) {
  let done = 0;
  const step = (deadline) => {
    while (done < COVERS && deadline.timeRemaining() >= COVER_US / 1000) {
      page.work(COVER_US);
      done++;
    }
    if (done < COVERS) page.requestIdleCallback(step);
    else page.done.covers = page.now;
  };
  return step;
}

function sendAnalytics(page, timeoutMs) {
  const sendBy = page.now + (timeoutMs ?? 0) * 1000;
  const options = () => (timeoutMs === undefined ? {} : { timeout: Math.max(0, sendBy - page.now) / 1000 });
  const step = (deadline) => {
    if (!deadline.didTimeout && deadline.timeRemaining() < ANALYTICS_US / 1000) {
      page.requestIdleCallback(step, options());
      return;
    }
    page.work(ANALYTICS_US);
    page.done.analytics = page.now;
    page.done.timedOut = deadline.didTimeout;
  };
  return { step, options };
}

function oneTimerTask(page) {
  page.setTimeout(() => {
    const always = { didTimeout: false, timeRemaining: () => Infinity };
    buildIndex(page)(always);
    prefetchCovers(page)(always);
    sendAnalytics(page).step(always);
  }, 0);
}

function idleChores(timeoutMs) {
  return (page) => {
    page.requestIdleCallback(buildIndex(page));
    page.requestIdleCallback(prefetchCovers(page));
    const analytics = sendAnalytics(page, timeoutMs);
    page.requestIdleCallback(analytics.step, analytics.options());
  };
}

function scenario(title, schedule) {
  const page = createPage();
  schedule(page);
  runPage(page);
  const longest = Math.max(...page.tasks);
  const long = page.tasks.filter((us) => us > 50000).length;
  console.log(title);
  console.log(`   longest task ${ms(longest)}   long tasks ${long}   banner frames missed ${page.missed}   idle callbacks run ${page.idleRuns}`);
  for (const w of page.waits) console.log(`   tap at ${ms(w.at)} waited ${ms(w.wait)}`);
  console.log(`   search index ready at ${ms(page.done.index)}   covers ready at ${ms(page.done.covers)}`);
  console.log(`   analytics sent at ${ms(page.done.analytics)}   didTimeout ${page.done.timedOut}\n`);
}

console.log(`The banner animates for ${ms(BANNER_ENDS_US)} and each frame needs ${ms(FRAME_WORK_US)} of a ${(FRAME_US / 1000).toFixed(1)} ms frame.`);
console.log(`Chores: index ${TITLES} titles (${ms(TITLES * TITLE_US)}) and prefetch ${COVERS} covers (${ms(COVERS * COVER_US)}) and one analytics send (${ms(ANALYTICS_US)}).\n`);
scenario("A. Every chore in one timer task after load", oneTimerTask);
scenario("B. requestIdleCallback with a 400 ms timeout on analytics", idleChores(400));
scenario("C. requestIdleCallback with no timeout", idleChores(undefined));
```

Save the file as idle_chores.mjs and run `node idle_chores.mjs` in a terminal.

```plaintext
The banner animates for 1000 ms and each frame needs 13 ms of a 16.7 ms frame.
Chores: index 12000 titles (240 ms) and prefetch 40 covers (60 ms) and one analytics send (6 ms).

A. Every chore in one timer task after load
   longest task 306 ms   long tasks 1   banner frames missed 19   idle callbacks run 0
   tap at 150 ms waited 169 ms
   tap at 1040 ms waited 0 ms
   search index ready at 253 ms   covers ready at 313 ms
   analytics sent at 319 ms   didTimeout false

B. requestIdleCallback with a 400 ms timeout on analytics
   longest task 50 ms   long tasks 0   banner frames missed 2   idle callbacks run 125
   tap at 150 ms waited 0 ms
   tap at 1040 ms waited 10 ms
   search index ready at 1102 ms   covers ready at 733 ms
   analytics sent at 406 ms   didTimeout true

C. requestIdleCallback with no timeout
   longest task 50 ms   long tasks 0   banner frames missed 1   idle callbacks run 163
   tap at 150 ms waited 0 ms
   tap at 1040 ms waited 10 ms
   search index ready at 1118 ms   covers ready at 700 ms
   analytics sent at 1060 ms   didTimeout false
```

Here is what each part of the code does.

1. **createPage.** Holds the virtual clock and the timers and a requestIdleCallback model with the timeout option.
2. **runPage.** Handles taps and then due frames and timers. Otherwise it opens an idle period that ends at the next frame or after 50 ms.
3. **buildIndex and prefetchCovers.** Work in small pieces while `timeRemaining()` allows and ask again for the rest.
4. **sendAnalytics.** Needs one 6 ms piece. It waits for a big enough gap unless the timeout has fired.
5. **scenario.** Prints the longest task and missed frames and tap waits and when each chore finished.

Version A runs everything in one 306 ms task. The first tap waits 169 ms and the banner misses 19 frames. In version B no task passes 50 ms and the first tap waits 0 ms. The banner gaps were only 3.7 ms so the analytics send never fit. Its timeout fired at 400 ms and it ran as a normal task that cost the banner one frame. Version C has no timeout so the send waited until the banner stopped. The second tap in B and C waited 10 ms behind an idle callback. That wait can never pass 50 ms.

Try these changes yourself.

1. Set FRAME_WORK_US to 16500 and watch version C push every chore past the end of the banner.
2. Change the analytics timeout in version B from 400 to 50 and see when it is sent.
3. Set MAX_IDLE_US to 200000 and look at how long the second tap waits.

---

## 9. Common Mistakes

These mistakes turn idle work into the problem it was meant to solve.

- Doing one large piece of work inside the idle callback without checking `timeRemaining()`.
- Changing the DOM from an idle callback instead of handing the write to requestAnimationFrame.
- Leaving out the timeout on work that must run and then losing it on a busy page.
- Finishing the whole job in one go when the callback runs because of the timeout.
- Putting work the user is waiting for into idle time.
- Calling requestIdleCallback without checking that the browser supports it.

---

## 10. Interview Questions

These questions check whether you can schedule work by urgency.

| Question | Short Answer |
|---|---|
| When does the browser run idle callbacks? | In the gap after a frame finishes early or in short idle periods on a quiet page. |
| Why is an idle period capped at 50 ms? | So that input arriving during it is still handled within about 100 ms. |
| What does the timeout option do? | If no idle period comes in time the callback runs as a normal task and didTimeout is set. |
| Why not change the DOM in an idle callback? | The frame is already drawn and the change forces extra style and layout work. Use requestAnimationFrame for writes. |
| What is idle until urgent? | Schedule work in idle time but run it at once if its result is needed before then. |
| What does scheduler.postTask add? | Three priorities named user blocking and user visible and background plus a way to change or cancel queued work. |
| Why does React not rely on requestIdleCallback for rendering? | Idle periods may never come on a busy page and support is uneven. React ships its own scheduler instead. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Idle periods are the gaps after frames and slices of at most 50 ms on a quiet page.
- requestIdleCallback runs a callback later and passes a deadline object.
- Check timeRemaining between small pieces and ask again for the rest.
- Give must run work a timeout and do only a little when it fires.
- Write to the DOM in requestAnimationFrame and never in idle time.
- scheduler.postTask adds named priorities for work that is not idle.

The next lesson **Web Workers and OffscreenCanvas** moves heavy work off the main thread entirely so it never competes with taps and frames at all.
