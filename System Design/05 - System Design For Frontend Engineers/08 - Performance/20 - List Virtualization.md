# List Virtualization

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/list-virtualization

Render ten thousand rows and the browser builds ten thousand sets of DOM nodes. The first render is slow. Memory climbs. Every later change makes the browser recalculate style and layout across all of them. **List virtualization** (also called windowing) renders only the rows in or near the viewport plus a small overscan. A tall spacer fakes the full scroll height so the scrollbar still feels like the whole list is there.

![Full render keeps 120000 nodes while a virtualized list keeps about 300](../images/list-virtualization/overview.png)

*Same data and a tiny slice of the DOM.*

This lesson covers the index maths and row heights and the libraries and a CSS shortcut and the trade offs. A billing software team from Silchar runs through it. **Offset vs Cursor Pagination and Infinite Scroll** covered how rows arrive. This lesson is about how many of them you draw.

---

## 1. Understanding Virtualization

Five words carry the whole idea.

- **Scroll container:** A fixed height box with `overflow: auto`.
- **Spacer:** An inner element as tall as all rows together.
- **Window:** The rows from a start index to an end index that are rendered.
- **Overscan:** A few extra rows on each side so a quick scroll shows no gaps.
- **Estimated height:** A guess for rows that have not been measured yet.

> 💡 **Think of It Like This**
> 
> Ride the escalator in a mall. It feels like a full staircase. Only a short run of steps is ever on top and each one slides under the floor and comes back up at the start. The frame still spans the full height of the floor.
> 
> **The frame is the spacer. The steps on top are the rendered rows. The few steps just coming up are the overscan.**

---

## 2. How the Window Works

Picture a list of 10000 rows at 48 px each inside a 720 px container. The spacer is 480000 px tall. At a scrollTop of 240000 only about 25 rows exist in the DOM.

![Fifteen visible rows with five overscan rows on each side and spacer height elsewhere](../images/list-virtualization/window.png)

*Fifteen visible rows and five spare on each side.*

Every scroll event runs the same short loop.

![Scroll then compute the indexes then render and translate the slice](../images/list-virtualization/flow.png)

*The whole trick in five steps.*

```js
const ROW = 48;
const OVERSCAN = 5;

function render() {
  const top = box.scrollTop;
  const start = Math.max(0, Math.floor(top / ROW) - OVERSCAN);
  const end = Math.min(rows.length - 1, Math.ceil((top + box.clientHeight) / ROW) - 1 + OVERSCAN);
  slice.style.transform = `translateY(${start * ROW}px)`;
  slice.replaceChildren(...rows.slice(start, end + 1).map(makeRow));
}

spacer.style.height = `${rows.length * ROW}px`;
box.addEventListener("scroll", () => requestAnimationFrame(render), { passive: true });
```

Some libraries absolutely position each row at its own top instead of moving one slice. Both work and a transform skips layout.

---

## 3. Fixed and Variable Row Heights

Fixed heights make the maths one division. Real rows wrap text and hold images.

![Estimate then render then measure and correct scrollTop for rows above](../images/list-virtualization/variable.png)

*Guess first and correct after measuring.*

- **Measure after render** with a `ResizeObserver` and cache each size.
- **Keep running offsets.** Store the top of every row and binary search it for the start index.
- **Pick a close estimate.** A bad guess makes rows jump and the scrollbar thumb resize as real sizes arrive.
- **Correct above the view.** When a row above the screen grows add the difference to scrollTop so the user stays put.

Grids use the same maths on two axes. Horizontal lists swap scrollTop and height for scrollLeft and width.

---

## 4. Libraries and a CSS Shortcut

You rarely hand roll this in production.

- **react-window**: Small React components for fixed and variable size lists and grids. You pass a count and a row height.
- **TanStack Virtual**: A headless helper for several frameworks. You give it a count and an estimateSize and it returns the virtual items and total size. You write the markup.

A lighter option needs no JavaScript. With `content-visibility: auto` the browser skips style and layout and paint for sections far from the viewport. `contain-intrinsic-size` gives a skipped section a stand in height so the scrollbar stays steady.

```css
.order-group {
  content-visibility: auto;
  contain-intrinsic-size: auto 600px;
}
```

It fits long pages of medium blocks such as feed cards. Every node is still created and kept in memory though. Ten thousand tiny rows still need true virtualization. On the plus side browser find and screen readers still see everything.

> **Golden Rule**
> 
> Virtualize when the DOM size is the problem. If a list holds under a few hundred simple rows render them all and keep the browser features for free.

---

## 5. Trade Offs and Failures

A virtual list removes rows that the browser and the user expect to exist.

| Problem | What Goes Wrong | Fix |
|---|---|---|
| Find in page | Ctrl F cannot see rows that are not rendered | An app search that filters data and scrolls to the index |
| Screen readers | The list sounds like 25 rows | `aria-rowcount` on the grid and `aria-rowindex` on each row |
| Lost focus | A focused row unmounts and focus drops to the body | Keep the focused row rendered or track the active index and refocus |
| Scroll restoration | Back from a detail page lands at the top | Save the first visible index and scroll to it after data loads |
| Blank flashes | A fast fling outruns rendering | Larger overscan and light rows and placeholder rows |
| Sticky headers | Group headers vanish with their rows | Render the current header outside the slice or always keep it in the window |

Plain lists use `aria-setsize` and `aria-posinset` instead. **Breaking Up Long Tasks** covered work that stays slow even in a small window.

---

## 6. A Real Story: The Day Book That Froze the Shop PC

Silchar in the Barak Valley of Assam is a trading town. A local company sells billing software to wholesale traders there. Founder Arpita Purkayastha heard that the day book of a large rice trader took seven seconds to open on his old shop PC. Developer Sujit Paul counted about 170000 nodes.

> 💡 **Step by Step**
> 
> - Sujit fixed rows at 44 px and moved the day book to TanStack Virtual.
> - The list got `aria-rowcount` and each row its `aria-rowindex`.
> - Tester Tanmoy Nath found that Ctrl F missed most vouchers. A voucher search now scrolls to the matching index.
> - Opening a voucher and pressing back now restores the first visible entry.
> - The month header became a sticky element outside the moving slice.

![The day book went from 14200 entries in the DOM to about 30](../images/list-virtualization/story.png)

*One screen and a much smaller DOM.*

---

## 7. Model the Window in JavaScript

This demo computes the window at a few scroll positions and compares costs. It needs Node.js 18 or newer and no packages.

```js
const ROWS = 10000;
const ROW_HEIGHT = 48;
const VIEWPORT = 720;
const OVERSCAN = 5;

function getWindow(scrollTop) {
  const first = Math.floor(scrollTop / ROW_HEIGHT);
  const last = Math.ceil((scrollTop + VIEWPORT) / ROW_HEIGHT) - 1;
  const start = Math.max(0, first - OVERSCAN);
  const end = Math.min(ROWS - 1, last + OVERSCAN);
  return { start, end, count: end - start + 1, offset: start * ROW_HEIGHT };
}

const totalHeight = ROWS * ROW_HEIGHT;
const maxScroll = totalHeight - VIEWPORT;

console.log(`list: ${ROWS} rows of ${ROW_HEIGHT} px in a ${VIEWPORT} px viewport with overscan ${OVERSCAN}`);
console.log(`spacer height: ${totalHeight} px and max scrollTop: ${maxScroll} px\n`);
console.log(`${"scrollTop".padEnd(11)}${"start".padEnd(7)}${"end".padEnd(7)}${"rows".padEnd(6)}translateY`);
let peak = 0;
for (const top of [0, 1000, 240000, 240020, maxScroll]) {
  const w = getWindow(top);
  peak = Math.max(peak, w.count);
  console.log(`${String(top).padEnd(11)}${String(w.start).padEnd(7)}${String(w.end).padEnd(7)}${String(w.count).padEnd(6)}${w.offset} px`);
}

const NODES_PER_ROW = 12;
const KB_PER_NODE = 0.6;
const MS_PER_NODE = 0.02;

const cost = (rows) => {
  const nodes = rows * NODES_PER_ROW;
  return { nodes, mb: ((nodes * KB_PER_NODE) / 1024).toFixed(1), ms: Math.round(nodes * MS_PER_NODE) };
};

console.log(`\nmade up costs: ${NODES_PER_ROW} nodes per row and ${KB_PER_NODE} KB per node and ${MS_PER_NODE} ms per node`);
console.log(`${"approach".padEnd(14)}${"rows".padEnd(8)}${"nodes".padEnd(9)}${"memory".padEnd(10)}first render`);
const full = cost(ROWS);
const windowed = cost(peak);
console.log(`${"full render".padEnd(14)}${String(ROWS).padEnd(8)}${String(full.nodes).padEnd(9)}${(full.mb + " MB").padEnd(10)}${full.ms} ms`);
console.log(`${"virtualized".padEnd(14)}${String(peak).padEnd(8)}${String(windowed.nodes).padEnd(9)}${(windowed.mb + " MB").padEnd(10)}${windowed.ms} ms`);
console.log(`\neven at its peak of ${peak} rows the window keeps about ${Math.round(full.nodes / windowed.nodes)} times fewer nodes`);
```

Save it as list_window.mjs and run `node list_window.mjs` in a terminal.

```plaintext
list: 10000 rows of 48 px in a 720 px viewport with overscan 5
spacer height: 480000 px and max scrollTop: 479280 px

scrollTop  start  end    rows  translateY
0          0      19     20    0 px
1000       15     40     26    720 px
240000     4995   5019   25    239760 px
240020     4995   5020   26    239760 px
479280     9980   9999   20    479040 px

made up costs: 12 nodes per row and 0.6 KB per node and 0.02 ms per node
approach      rows    nodes    memory    first render
full render   10000   120000   70.3 MB   2400 ms
virtualized   26      312      0.2 MB    6 ms

even at its peak of 26 rows the window keeps about 385 times fewer nodes
```

The window never holds more than 26 rows anywhere in the list. The per row costs are made up and only the ratio matters.

---

## 8. Common Mistakes

These break virtual lists in quiet ways.

1. **Slice position as key.** React then reuses a row for different data. Key by item id.
2. **No container height.** The box grows and every row renders.
3. **Zero overscan.** Each scroll shows a blank strip before rows appear.
4. **Heavy rows.** Charts inside each row still slow every scroll.
5. **Virtualizing short lists.** Fifty rows gain nothing and lose find in page.

---

## 9. Interview Questions

These come up whenever a design has a long list or a big table.

| Question | Short Answer |
|---|---|
| Why virtualize a long list? | Fewer DOM nodes mean a faster first render and less memory and cheaper layout. |
| How do you find the start index? | Divide scrollTop by row height and subtract the overscan. |
| How do variable heights work? | Estimate then measure and cache offsets and correct scrollTop for rows above. |
| What does a virtual list break? | Find in page and focus and screen reader counts and scroll restoration. |
| When is content visibility enough? | Long pages of medium blocks where node count is not the bottleneck. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Render only the visible rows plus overscan.
- A spacer gives the scrollbar its full height.
- Variable heights need estimates and measurement and scroll correction.
- Add ARIA row counts and keep focus and an in app search.
- Use `content-visibility` for lighter cases and skip all of it for short lists.

A small DOM still lags if each row renders again on every change. The next lesson **Memoization and Avoiding Re-renders** fixes that.
