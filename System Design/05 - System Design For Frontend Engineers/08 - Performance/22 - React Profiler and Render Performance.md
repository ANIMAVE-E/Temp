# React Profiler and Render Performance

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/react-profiler-and-render-performance

The last lesson showed how memo and better structure stop wasted renders. But which component should you fix first? Guessing wastes days. The **React Profiler** records every commit and tells you which component took the time and why it rendered. Then you fix one thing and measure again.

![Record a slow action in the Profiler and read the tallest commit to find the costly component and then fix one thing and record again](../images/react-profiler-and-render-performance/overview.png)

*Record and read and fix in a loop.*

This lesson covers the DevTools Profiler and the render and commit phases. It explains actualDuration and baseDuration and the Profiler component for field data. A dairy team from Hassan shows a real fix and a Node demo ranks components from fake onRender records.

---

## 1. Understanding Profiler Terms

These words appear on every Profiler screen.

- **Commit:** One batch of changes React writes to the DOM. Each bar in the Profiler is one commit.
- **Flamegraph:** The component tree for one commit. Wider bars took longer.
- **Ranked chart:** The same commit sorted with the slowest component on top.
- **actualDuration:** Time spent rendering the subtree in this commit.
- **baseDuration:** Estimated time to render the whole subtree with no memo skips.

> 💡 **Think of It Like This**
> 
> A railway station master in a busy junction keeps a register of every train. Each entry shows the arrival time and the platform and how long the train held the line. When trains run late he does not blame the whole railway. He opens the register and finds the one goods train that blocked platform two for twenty minutes.
> 
> **The register is the Profiler. Each train is a commit. The goods train is the costly component.**

---

## 2. Render Phase and Commit Phase

React does its work in two steps and the Profiler measures them apart.

![A change starts the render phase which runs component functions and diffs output and then the commit phase writes to the DOM before the browser paints](../images/react-profiler-and-render-performance/phases.png)

*Render is JavaScript work and commit touches the DOM.*

The render phase calls your components and builds new output. It can be paused and thrown away in concurrent React. The commit phase is short and cannot be paused. Most slow screens are slow in the render phase because too many components run or one runs heavy code. A frame at 60 frames per second has about 16 ms. A commit longer than that drops a frame and input feels sticky.

---

## 3. Recording with React DevTools

Install React DevTools in Chrome or Firefox and open the Profiler tab.

1. Turn on **Record why each component rendered** in the settings gear.
2. Turn on **Highlight updates when components render** to see flashing boxes on screen.
3. Press record and do only the slow action such as typing three letters.
4. Stop and look at the commit bars at the top right. Tall yellow bars are slow commits.
5. Click a commit and read the flamegraph or the ranked chart.

![Open the slowest commit and switch to the ranked chart and click the widest bar and read why it rendered and then pick a fix](../images/react-profiler-and-render-performance/reading.png)

*Read one commit from top to bottom.*

Grey bars in the flamegraph did not render in that commit. A wide yellow bar that rendered because the parent rendered with equal props is the easy win. If actualDuration is close to baseDuration then memo is skipping almost nothing.

---

## 4. The Profiler Component in Code

DevTools runs on your machine. To measure real users or a test you wrap a subtree in `<Profiler>`.

```js
import { Profiler } from "react";

function onRender(id, phase, actualDuration, baseDuration) {
  if (actualDuration > 16) {
    sendMetric({ id, phase, actualDuration, baseDuration });
  }
}

export function Dashboard() {
  return (
    <Profiler id="SocietyList" onRender={onRender}>
      <SocietyList />
    </Profiler>
  );
}
```

React calls `onRender` after each commit inside that tree. The phase argument says if it was a mount or an update or a nested update caused by an effect. Production builds strip profiling unless you opt in. Use the `react-dom/profiling` build behind a flag to collect field numbers and sample a small share of sessions because profiling adds its own cost.

- **DevTools Profiler**: Best on your laptop. Shows the full tree and why each part rendered.
- **Profiler Component**: Best in tests and the field. Gives raw numbers you can log and chart.

---

## 5. Common Fixes the Profiler Points To

The cause you read in the Profiler decides the fix.

![Equal props point to memo and page wide renders point to state colocation and huge lists point to virtualization and context renders point to splitting context and blocked urgent updates point to transitions](../images/react-profiler-and-render-performance/fixes.png)

*Each symptom maps to one fix.*

Transitions need a word. `useTransition` marks a state change as low priority so typing stays urgent. `useDeferredValue` gives a slow child an older value while the input moves ahead. Neither makes the work smaller. They only keep input responsive.

Pair the React Profiler with the browser **Performance panel**. React shows which components ran. The Performance panel shows long tasks and layout and paint and code outside React. Many slow commits turn out to be a heavy layout after a fast render.

> **Golden Rule**
> 
> Change one thing per recording. If the numbers do not move then undo it.

---

## 6. A Real Story: The Milk Dashboard That Stuttered

Hassan in Karnataka is surrounded by dairy villages and coffee estates. A company there builds a dashboard for a milk union that tracks morning collection from 240 village societies. Founder Shreyas Kodandaram heard that supervisors could not type in the search box on their old field laptops. Developer Ananya Holla opened the Profiler and recorded five key presses.

> 💡 **Step by Step**
> 
> - Every key press made one commit of about 31 ms which was well over the 16 ms frame.
> - The ranked chart put SocietyList on top and SummaryChart second.
> - Why did this render said the chart rendered because its parent rendered.
> - Ananya wrapped the chart in memo and virtualized the list to about 20 visible rows.
> - Lead Chaitra Basavaraju added a Profiler component in staging to watch commit times weekly.

![Before the fix each key press rendered the whole page and 240 rows in about 31 ms and after it only the search box and 20 rows rendered in under 4 ms while the chart was skipped](../images/react-profiler-and-render-performance/story.png)

*One recording found both slow parts.*

---

## 7. Rank Commits in JavaScript

This demo fakes onRender records for five key presses and reads them like the ranked chart. It needs Node.js 18 or newer and no packages.

```js
const FRAME_BUDGET = 16;

const tree = [
  { id: "App", self: 0.4 },
  { id: "Header", self: 0.6 },
  { id: "SearchBox", self: 0.8 },
  { id: "SummaryChart", self: 6.5 },
  { id: "SocietyList", self: 0.09, rows: 240 },
  { id: "Footer", self: 0.3 },
];

const keys = ["m", "ma", "mad", "madh", "madhu"];

function simulate(plan) {
  const records = [];
  const listRows = plan.SocietyList?.rows ?? 240;
  keys.forEach((text, i) => {
    const commit = i + 1;
    for (const node of tree) {
      const rule = plan[node.id];
      if (!rule) continue;
      const rows = rule.rows ?? node.rows ?? 1;
      const base = +(node.self * (node.rows ? listRows : 1)).toFixed(1);
      const jitter = ((commit * 7 + node.id.length) % 5) / 10;
      const actual = +(node.self * rows + jitter).toFixed(1);
      records.push({ commit, id: node.id, phase: "update", actualDuration: actual, baseDuration: base });
    }
  });
  const rootBase = tree.reduce((s, n) => s + n.self * (n.rows ? listRows : 1), 0);
  return { records, rootBase };
}

function report(label, { records, rootBase }) {
  console.log(`== ${label} ==`);
  const totals = new Map();
  for (const r of records) totals.set(r.id, +((totals.get(r.id) ?? 0) + r.actualDuration).toFixed(1));
  const ranked = [...totals].sort((a, b) => b[1] - a[1]);
  console.log("Ranked by total actualDuration");
  ranked.forEach(([id, ms], i) => console.log(`  ${i + 1}. ${id.padEnd(13)} ${ms.toFixed(1).padStart(6)} ms`));
  console.log("Commits");
  let slow = 0;
  for (let c = 1; c <= keys.length; c++) {
    const rows = records.filter((r) => r.commit === c);
    const ms = rows.reduce((s, r) => s + r.actualDuration, 0);
    const over = ms > FRAME_BUDGET;
    if (over) slow++;
    console.log(`  #${c} "${keys[c - 1].padEnd(5)}" ${String(rows.length).padStart(2)} renders ${ms.toFixed(1).padStart(5)} ms  ${over ? "OVER BUDGET" : "ok"}`);
  }
  const last = records.filter((r) => r.commit === keys.length).reduce((s, r) => s + r.actualDuration, 0);
  console.log(`Root of last commit: actual ${last.toFixed(1)} ms and base ${rootBase.toFixed(1)} ms`);
  console.log(`Slow commits: ${slow} of ${keys.length}`);
  console.log("");
}

const all = Object.fromEntries(tree.map((n) => [n.id, {}]));
report("Before: every part renders on each key", simulate(all));

const fixed = { App: {}, SearchBox: {}, SocietyList: { rows: 20 } };
report("After: memo chart and virtual list", simulate(fixed));
```

Save it as rank_commits.mjs and run `node rank_commits.mjs` in a terminal.

```plaintext
== Before: every part renders on each key ==
Ranked by total actualDuration
  1. SocietyList    109.0 ms
  2. SummaryChart    33.5 ms
  3. SearchBox        5.0 ms
  4. Header           4.0 ms
  5. App              3.0 ms
  6. Footer           2.5 ms
Commits
  #1 "m    "  6 renders  31.6 ms  OVER BUDGET
  #2 "ma   "  6 renders  30.8 ms  OVER BUDGET
  #3 "mad  "  6 renders  31.5 ms  OVER BUDGET
  #4 "madh "  6 renders  31.7 ms  OVER BUDGET
  #5 "madhu"  6 renders  31.4 ms  OVER BUDGET
Root of last commit: actual 31.4 ms and base 30.2 ms
Slow commits: 5 of 5

== After: memo chart and virtual list ==
Ranked by total actualDuration
  1. SocietyList     10.0 ms
  2. SearchBox        5.0 ms
  3. App              3.0 ms
Commits
  #1 "m    "  3 renders   3.4 ms  ok
  #2 "ma   "  3 renders   3.5 ms  ok
  #3 "mad  "  3 renders   3.6 ms  ok
  #4 "madh "  3 renders   3.7 ms  ok
  #5 "madhu"  3 renders   3.8 ms  ok
Root of last commit: actual 3.8 ms and base 10.4 ms
Slow commits: 0 of 5
```

Before the fix all five commits break the 16 ms budget and SocietyList owns most of the time. After the fix the root actualDuration of 3.8 ms sits far below its baseDuration of 10.4 ms. That gap is the work memo skipped.

---

## 8. Common Mistakes

These make Profiler numbers lie or go unused.

- **Profiling a dev build only.** Development React is much slower. Confirm with a profiling build.
- **Recording too much.** A long session hides the one slow commit among hundreds.
- **Fixing the first wide bar.** Check how often it renders. A slow part that renders once may not matter.
- **Skipping the CPU throttle.** Your laptop is faster than your users' phones. Throttle four times in the Performance panel.
- **Never measuring again.** A fix without a second recording is still a guess.

---

## 9. Interview Questions

Expect these whenever a design mentions a slow screen.

| Question | Short Answer |
|---|---|
| How do you find a slow component? | Record in the Profiler and read the ranked chart of the slowest commit. |
| Render phase or commit phase? | Render runs components and diffs. Commit writes to the DOM. |
| actualDuration or baseDuration? | Actual is this commit. Base is the cost with no memo skips. |
| How do you measure real users? | Use the Profiler component with a profiling build and sample sessions. |
| What do transitions fix? | They keep input urgent while slow renders wait. |
| Why use the Performance panel too? | It shows layout and paint and long tasks outside React. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Record only the slow action and open the tallest commit.
- The ranked chart shows the costly component on top.
- Why did this render names the cause.
- A gap between actual and base duration shows memo working.
- Each cause has its own fix and one fix at a time.
- Check layout and paint in the Performance panel too.

Renders are only half the story on screen. The next lesson **Animation Performance** covers smooth motion.
