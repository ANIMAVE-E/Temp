# Browser DevTools Performance Panel

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/browser-devtools-performance-panel

Every lesson in this module has described work the browser does behind the scenes. When a page feels slow it is tempting to guess which part went wrong. Teams spend a week shrinking images when the real cost was one click handler. The **Performance panel** in Chrome DevTools ends the guessing. It records everything the browser did for a few seconds and draws it on a timeline. Every task and function call and layout and paint shows up with its exact start and length.

![Reproduce the slow action and record a short trace with CPU throttling. Find the long task and read Bottom-Up for the costliest function. Fix it and record again to compare](../images/browser-devtools-performance-panel/overview.png)

*Measure first. Fix the biggest cost. Measure again.*

This lesson shows how to record a trace that looks like a real phone and how to read its tracks and flame chart. You will read how a cricket bat maker in Meerut found the real cause of a laggy page after a week of wrong guesses. A demo then rebuilds the panel's Bottom-Up view from a small trace.

---

## 1. Understanding the Performance Panel

These words appear on screen the moment you open the panel.

- **Trace:** A recording of everything the browser did during a few seconds. You can save it as a file and open it again later.
- **Track:** One horizontal lane in the trace. There are tracks for the network and for interactions and one for each thread.
- **Main track:** The lane for the main thread. Most frontend problems show up here.
- **Flame chart:** The way the panel draws work. Time runs from left to right and each function sits under the function that called it.
- **Self time:** Time spent inside a function itself and not in the functions it called.
- **Total time:** Time spent in a function plus everything it called.
- **Throttling:** Making your machine behave like a slower phone or a slower network while you record.

> 💡 **Think of It Like This**
> 
> A patient tells a cardiologist that he sometimes feels dizzy. The doctor does not guess. She fits a small Holter monitor that records every heartbeat for a day while he goes about his normal life.
> 
> The next day she reads the strip. Most of it looks the same so she skips to the moment the patient noted feeling dizzy. She zooms into those few seconds and finds one long irregular beat. Only then does she decide on treatment. After the treatment she asks for one more recording to confirm the beat is gone.
> 
> **The recording is a trace. The strip is the timeline. The moment the patient noted is the slow tap you reproduce. The long irregular beat is a long task. The second recording is the trace you take after the fix.**

---

## 2. Recording a Useful Trace

A trace is only useful if it shows the problem your users actually have. Your laptop is many times faster than the phones most Indian users carry.

![A page slow to load gets a reload recording with network and CPU throttling. A page slow to respond gets a short recording of only the slow tap with CPU throttling](../images/browser-devtools-performance-panel/record-choice.png)

*Pick the recording that matches the complaint.*

- **Record and Reload**: Reloads the page and records from the first request until the page settles. Use it when the complaint is a slow first screen or a late hero image.
- **Record**: Records whatever you do until you press Stop. Use it when the complaint is a tap or a scroll or a key press that feels stuck.

A few habits make every trace easier to trust.

1. **Use a clean profile.** Open the page in an incognito window or a guest profile. Extensions run their own scripts and add noise to the trace.
2. **Throttle the CPU.** Open the capture settings and pick 4x or 6x slowdown. The slowdown is relative to your own machine so a fast laptop needs the higher setting.
3. **Throttle the network for load problems.** A preset such as Slow 4G shows how requests line up on a weak connection.
4. **Keep it short.** Record only the slow action and a second on either side. A thirty second trace hides the one task that matters.

Recent versions of Chrome open the panel on a live metrics view. It shows LCP and CLS and INP for your own session as you click around. That is a quick way to find which action is slow before you record anything.

---

## 3. Finding Your Way Around a Trace

A finished trace has a lot on screen. It helps to know which part answers which question.

![Five parts of the panel. An overview strip of CPU activity and screenshots. Tracks for the network and for interactions and for the main thread. A bottom pane with Summary and Bottom-Up and Call Tree](../images/browser-devtools-performance-panel/panel-map.png)

*Start at the top for the big picture and work down to the detail.*

Colours in the flame chart tell you the kind of work at a glance. The same colours appear in the Summary tab.

| Colour | Kind of Work | Typical Entries |
|---|---|---|
| Yellow | Scripting | Event handlers and timers and evaluating scripts |
| Purple | Rendering | Recalculate style and Layout |
| Green | Painting | Paint and compositing work |
| Blue | Loading | Parsing HTML |
| Grey | System | Browser work that fits none of the other groups |

A wide yellow block on the Main track means JavaScript is the cost. A wall of purple means style and layout are the cost.

---

## 4. Reading the Flame Chart

Zoom into a long task and the flame chart shows exactly what ran inside it. Width is time. Each row below a bar shows the functions that bar called.

![A task of 392 ms holds a click that calls onSwatchClick and then renderBuilder. Under it BatPreview takes 24 ms and PriceBox 6 ms and ReviewList 352 ms. Below ReviewList sit 400 ReviewCard calls](../images/browser-devtools-performance-panel/flame.png)

*Width is time and depth is the call stack. The widest bar near the bottom is where the time went.*

The panel marks every task longer than 50 ms with a red triangle in its corner. The part beyond 50 ms is shaded with red stripes. Those are the first places to look.

Now compare two numbers for ReviewList. Its total time is 352 ms because it includes every card it rendered. Its self time is only 12 ms because almost all the work happened inside ReviewCard. A large total with a small self time means the cost sits further down. A large self time means you have found the code that does the work.

The tabs in the bottom pane give you the same data in different shapes.

| Tab | Question It Answers | When to Use It |
|---|---|---|
| Summary | How was the selected time split between scripting and rendering and painting? | First look at any selection |
| Bottom-Up | Which functions had the most self time? | Finding the code that actually did the work |
| Call Tree | Which top level activities took the most total time and what did they call? | Following the path from an event down to the cost |
| Event Log | What happened in what order? | Checking the exact sequence around a tap |

> **Golden Rule**
> 
> Sort Bottom-Up by self time to find the cost. Then use the Call Tree to find out who called it.

---

## 5. Interactions and Marks and Insights

A few more parts of the panel save a lot of time once you know they exist.

- **Interactions track.** Each tap or key press appears as a bar. Hovering it shows the input delay and processing time and presentation delay that make up its INP.
- **Page load markers.** The trace marks moments such as First Contentful Paint and Largest Contentful Paint. Line them up with the Network track to see which request held them back.
- **Layout shifts track.** Each shift shows up as a marker. Selecting one tells you which elements moved.
- **Insights sidebar.** Recent versions of Chrome list likely problems next to the trace such as render blocking requests and LCP broken into phases. Clicking an insight highlights the events behind it.
- **Your own marks.** Calls to `performance.mark()` and `performance.measure()` appear in the Timings track. They label your own code on the timeline so you can find it fast.

```js
function onSwatchClick(color) {
  performance.mark("swatch-start");
  setGrip(color);
  performance.measure("swatch handler", "swatch-start");
}
```

Firefox records traces with the Firefox Profiler and Safari has a Timelines tab in Web Inspector. The same ideas carry over to both.

---

## 6. A Real Story: The Bat Builder That Lagged on Every Swatch

Meerut is one of the biggest centres for cricket bats and sports goods in India. A family bat maker there sells willow bats online. Its most popular page is a bat builder where buyers pick the willow grade and handle and grip colour and watch the bat change on screen.

Founder Ankur Tyagi kept hearing the same thing from buyers on phones. Every tap on a swatch felt stuck for half a second. The team was sure the large bat photos were the cause. For a week they converted images to WebP and lazy loaded the gallery. Pages loaded a little faster. The swatch taps felt exactly as slow as before.

Frontend developer Prachi Bansal stopped guessing. In an incognito window with 6x CPU slowdown she recorded a single tap on one grip colour. The Main track showed two long tasks right after the tap. The first was about 390 ms and Bottom-Up put ReviewCard at the top of the list. The grip colour lived in the page component and that same component rendered all 400 customer reviews. Every swatch tap rendered every review again. The second task was about 120 ms and its stack pointed to a heatmap script that copied the whole page after every click.

> 💡 **Step by Step**
> 
> - She moved the selected options into the builder component so a swatch tap rendered only the builder again.
> - She wrapped the review list so it rendered again only when the reviews changed.
> - She asked the marketing team to record heatmaps for 1 in 20 visits and to copy the page in idle time.
> - She added a performance mark around the swatch handler so anyone could find it in a future trace.
> - She recorded the same tap again with the same settings and compared the two traces side by side.

![Before the fix the click task took about 390 ms and rendered 400 review cards again and a heatmap task added 120 ms. After it the click task took about 34 ms and the paint came about 44 ms after the tap](../images/browser-devtools-performance-panel/story.png)

*One trace found two causes that a week of guessing had missed.*

The long tasks were gone. Over the next month the builder's mobile INP moved from about 540 ms into the good range. The image work was not wasted. It simply fixed a different problem.

---

## 7. Read a Trace in Code

A saved trace is a JSON file full of events. Most carry a name and a start time and a duration in microseconds. The panel builds its flame chart and Bottom-Up view from those numbers. This demo does the same with simplified events from the bat builder.

The code needs Node.js 18 or newer and uses no packages.

```js
const LONG_TASK_US = 50000;
const CATEGORY = { Task: "System", "Recalculate style": "Rendering", Layout: "Rendering", Paint: "Painting" };

const ms = (us) => `${Math.round(us / 1000)} ms`;

function reviewCards(startUs, count, eachUs) {
  return Array.from({ length: count }, (_, i) => ({ name: "ReviewCard", ts: startUs + i * eachUs, dur: eachUs }));
}

const BEFORE = [
  { name: "Task", ts: 0, dur: 4000 },
  { name: "Timer fired", ts: 300, dur: 3400 },
  { name: "Task", ts: 100000, dur: 392000 },
  { name: "Event: click", ts: 100500, dur: 391000 },
  { name: "onSwatchClick", ts: 101000, dur: 390000 },
  { name: "renderBuilder", ts: 101500, dur: 389000 },
  { name: "BatPreview", ts: 102000, dur: 24000 },
  { name: "PriceBox", ts: 126000, dur: 6000 },
  { name: "ReviewList", ts: 132000, dur: 352000 },
  ...reviewCards(138000, 400, 850),
  { name: "Task", ts: 492000, dur: 120000 },
  { name: "Timer fired", ts: 492500, dur: 119000 },
  { name: "recordClick heatmap.js", ts: 493000, dur: 118000 },
  { name: "serializePage heatmap.js", ts: 506000, dur: 104000 },
  { name: "Task", ts: 612000, dur: 18000 },
  { name: "Recalculate style", ts: 612000, dur: 7000 },
  { name: "Layout", ts: 619000, dur: 9000 },
  { name: "Paint", ts: 628000, dur: 2000 },
];

const AFTER = [
  { name: "Task", ts: 0, dur: 4000 },
  { name: "Timer fired", ts: 300, dur: 3400 },
  { name: "Task", ts: 100000, dur: 34000 },
  { name: "Event: click", ts: 100500, dur: 33000 },
  { name: "onSwatchClick", ts: 101000, dur: 32000 },
  { name: "renderBuilder", ts: 101500, dur: 31000 },
  { name: "BatPreview", ts: 102000, dur: 24000 },
  { name: "PriceBox", ts: 126000, dur: 6000 },
  { name: "Task", ts: 134000, dur: 10000 },
  { name: "Recalculate style", ts: 134000, dur: 3000 },
  { name: "Layout", ts: 137000, dur: 5000 },
  { name: "Paint", ts: 142000, dur: 2000 },
];

function buildTree(events) {
  const sorted = [...events].sort((a, b) => a.ts - b.ts || b.dur - a.dur);
  const roots = [];
  const stack = [];
  for (const e of sorted) {
    const node = { ...e, children: [] };
    while (stack.length && stack.at(-1).ts + stack.at(-1).dur <= e.ts) stack.pop();
    if (stack.length) stack.at(-1).children.push(node);
    else roots.push(node);
    stack.push(node);
  }
  return roots;
}

function walk(node, fn) {
  fn(node);
  node.children.forEach((child) => walk(child, fn));
}

function analyze(title, events) {
  const tasks = buildTree(events);
  const byName = new Map();
  const byCategory = new Map();
  for (const task of tasks) {
    walk(task, (node) => {
      const self = node.dur - node.children.reduce((sum, c) => sum + c.dur, 0);
      const row = byName.get(node.name) ?? { self: 0, total: 0, calls: 0 };
      row.self += self;
      row.total += node.dur;
      row.calls += 1;
      byName.set(node.name, row);
      const cat = CATEGORY[node.name] ?? "Scripting";
      byCategory.set(cat, (byCategory.get(cat) ?? 0) + self);
    });
  }

  console.log(title);
  console.log("  Main track");
  let blocking = 0;
  for (const task of tasks) {
    const extra = task.dur > LONG_TASK_US ? `   long task with ${ms(task.dur - LONG_TASK_US)} past 50 ms` : "";
    blocking += Math.max(0, task.dur - LONG_TASK_US);
    console.log(`    at ${ms(task.ts).padStart(6)}  task of ${ms(task.dur).padStart(6)}  ${task.children[0].name}${extra}`);
  }
  console.log(`  Time past 50 ms in all tasks: ${ms(blocking)}`);

  console.log("  Summary");
  for (const [cat, us] of [...byCategory].sort((a, b) => b[1] - a[1])) console.log(`    ${cat.padEnd(10)} ${ms(us).padStart(6)}`);

  console.log("  Bottom-Up sorted by self time");
  const top = [...byName].filter(([name]) => name !== "Task").sort((a, b) => b[1].self - a[1].self).slice(0, 5);
  for (const [name, row] of top) {
    console.log(`    ${name.padEnd(26)} self ${ms(row.self).padStart(6)}   total ${ms(row.total).padStart(6)}   calls ${row.calls}`);
  }
  console.log("");
}

analyze("BEFORE: one tap on a grip colour swatch", BEFORE);
analyze("AFTER: the same tap once the fixes shipped", AFTER);
```

Save the file as read_trace.mjs and run `node read_trace.mjs` in a terminal.

```plaintext
BEFORE: one tap on a grip colour swatch
  Main track
    at   0 ms  task of   4 ms  Timer fired
    at 100 ms  task of 392 ms  Event: click   long task with 342 ms past 50 ms
    at 492 ms  task of 120 ms  Timer fired   long task with 70 ms past 50 ms
    at 612 ms  task of  18 ms  Recalculate style
  Time past 50 ms in all tasks: 412 ms
  Summary
    Scripting  513 ms
    Rendering   16 ms
    System       3 ms
    Painting     2 ms
  Bottom-Up sorted by self time
    ReviewCard                 self 340 ms   total 340 ms   calls 400
    serializePage heatmap.js   self 104 ms   total 104 ms   calls 1
    BatPreview                 self  24 ms   total  24 ms   calls 1
    recordClick heatmap.js     self  14 ms   total 118 ms   calls 1
    ReviewList                 self  12 ms   total 352 ms   calls 1

AFTER: the same tap once the fixes shipped
  Main track
    at   0 ms  task of   4 ms  Timer fired
    at 100 ms  task of  34 ms  Event: click
    at 134 ms  task of  10 ms  Recalculate style
  Time past 50 ms in all tasks: 0 ms
  Summary
    Scripting   36 ms
    Rendering    8 ms
    Painting     2 ms
    System       2 ms
  Bottom-Up sorted by self time
    BatPreview                 self  24 ms   total  24 ms   calls 1
    PriceBox                   self   6 ms   total   6 ms   calls 1
    Layout                     self   5 ms   total   5 ms   calls 1
    Timer fired                self   3 ms   total   3 ms   calls 1
    Recalculate style          self   3 ms   total   3 ms   calls 1
```

Here is what each part of the code does.

1. **BEFORE and AFTER.** Flat lists of events with a name and a start and a duration in microseconds. Nothing says which event sits inside which.
2. **buildTree.** Sorts events by start time and uses a stack to place each one under the event that contains it. That is how the flame chart gets its rows.
3. **analyze.** Lists the top level tasks and flags those past 50 ms. It works out self time as total time minus the time of direct children and adds it up by name and by category.

In the first run ReviewCard tops Bottom-Up with 340 ms spread over 400 calls. ReviewList has a total of 352 ms but only 12 ms of its own because it only passes the work down. The heatmap task adds another 70 ms past the 50 ms line. In the second run no task crosses 50 ms and the slowest function is the bat preview at 24 ms.

Try these changes yourself.

1. Change the ReviewCard count from 400 to 40 and check whether the click task is still a long task.
2. Sort the Bottom-Up list by total time instead of self time and see how renderBuilder hides the real cost.

---

## 8. Common Mistakes

These mistakes turn a five minute investigation into a wasted week.

- Guessing the cause and shipping a fix without a trace.
- Recording on a fast laptop with no CPU throttling.
- Recording thirty seconds of activity for one slow tap.
- Leaving browser extensions on while recording.
- Reading only total time and fixing a function that merely calls the slow one.
- Never recording again after the fix to prove it worked.

---

## 9. Interview Questions

These questions check whether you can find a slow spot with evidence.

| Question | Short Answer |
|---|---|
| How would you find out why a tap feels slow? | Reproduce it with CPU throttling and record a short trace. Find the long task on the Main track and read Bottom-Up by self time. |
| What is the difference between self time and total time? | Self time is spent in the function alone. Total time also includes everything it called. |
| What does a red triangle on a task mean? | The task ran longer than 50 ms. The part beyond 50 ms is shaded in red. |
| Why throttle the CPU when recording? | Your laptop is much faster than your users' phones so problems hide without it. |
| When do you use Record and reload? | For page load problems. Use the plain Record button for slow interactions. |
| What do yellow and purple mean in the flame chart? | Yellow is scripting. Purple is rendering which means style and layout. |
| How can you label your own code in a trace? | Use performance.mark and performance.measure. They show up in the Timings track. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- The Performance panel records every task and function and layout and paint on a timeline.
- Throttle the CPU and use a clean profile so the trace matches a real phone.
- Use Record and reload for load and plain Record for a slow tap.
- Red triangles mark tasks that ran past 50 ms.
- Bottom-Up sorted by self time finds the code doing the work.
- Record again after every fix and compare.

The next lesson **How Client Side Rendering Works** opens the module on rendering patterns. It follows a page from an empty HTML shell to a full screen drawn by JavaScript in the browser.
