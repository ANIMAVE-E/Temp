# Reflow vs Repaint and Layout Thrashing

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/reflow-vs-repaint-and-layout-thrashing

The first paint is only the start. After that the page keeps changing. New cards appear and prices turn red and menus open. Each change sends the browser back through part of its rendering pipeline. Some changes only redraw a few pixels. Others make the browser work out the size and position of boxes all over again. That second kind is called a **reflow**. JavaScript can make it far worse by asking for sizes at the wrong moment. Then the browser redoes layout hundreds of times inside a single task. That is **layout thrashing** and it is one of the most common reasons a page freezes with no error in the console.

![A change to size or position or text or fonts runs layout and paint and composite. A change to colour or shadow or background skips layout and runs paint and composite. A change to transform or opacity on its own layer skips layout and paint and runs only composite](../images/reflow-vs-repaint-and-layout-thrashing/overview.png)

*The kind of change decides how much of the pipeline runs again.*

This lesson explains the difference between reflow and repaint and which changes cause each one. It shows why reading a size right after writing a style forces an instant layout. You will read how a furniture catalogue in Jodhpur froze for close to a second every time a dealer tapped Load more. A JavaScript demo counts the layouts for four ways of doing the same job.

---

## 1. Understanding Reflow and Repaint

These words describe the work the browser redoes after the first paint.

- **Reflow:** Working out the size and position of boxes again after something changed. Chrome and Safari call this step layout. Firefox calls it reflow.
- **Repaint:** Drawing the pixels of an element again without moving any box. A new text colour needs only a repaint.
- **Composite:** Putting the painted layers together in the right order to make the final frame.
- **Dirty layout:** The browser's note that some boxes may have moved. It writes the note at once and does the real work later.
- **Forced synchronous layout:** A layout the browser has to run right now because a script asked for a size before the pending layout was done.
- **Layout thrashing:** Many forced layouts in a row. It happens when a loop writes a style and then reads a size on every pass.

> 💡 **Think of It Like This**
> 
> Think about the group photo on the stage at a wedding. The photographer has lined up forty relatives in three rows. He looks through the lens once and the frame is ready.
> 
> If an aunt swaps her red shawl for a yellow one nobody needs to move. The photographer simply takes the shot with the new colour.
> 
> If a tall uncle joins the middle of the front row everyone to his right shuffles sideways. The back row adjusts so no face is hidden. The photographer has to check the whole frame again.
> 
> Now picture a cousin who sends relatives up one at a time and asks how much space is left after each one. The photographer checks the frame forty times. Sending everyone up first and asking once would have taken one look.
> 
> **A new shawl colour is a repaint. A new person in the row is a reflow. Asking how much space is left after every single person is layout thrashing.**

---

## 2. What Causes a Reflow and What Only Repaints

Every change starts with a style recalculation. The browser then runs only the steps the change actually needs.

| Kind of Change | Examples | Steps That Run Again |
|---|---|---|
| Box size | width and height and padding and border width | Layout and paint and composite |
| Place in the flow | margin and display and top or left on a positioned element | Layout and paint and composite |
| Content | Adding or removing nodes and changing text and a web font arriving | Layout and paint and composite |
| Viewport | Rotating the phone or resizing the window | Layout and paint and composite |
| Look only | color and background color and box shadow and visibility | Paint and composite |
| Transform and opacity | Moving or fading an element that has its own layer | Composite only |

A reflow rarely stays inside one element. Make one card taller and every card below it moves down. Its parent grows and the page gets longer. That is why a reflow usually costs more than a repaint and why its cost grows with the size of the page.

- **Repaint**: Pixels change but no box moves. The cost depends on how large an area has to be drawn again.
- **Reflow**: Boxes change size or place. The cost depends on how many boxes are affected and a repaint usually follows.

---

## 3. Why the Browser Waits and When It Cannot

The browser is lazy on purpose. When a script writes a style it does not run layout at once. It marks the layout as dirty and carries on. Just before it draws the next frame it runs one layout that covers all the changes together.

A script can break that plan by asking for a size or a position. The browser cannot answer with stale numbers. It stops and runs layout right there in the middle of the script. This is the **forced synchronous layout** from the list above.

![The script writes a new height and layout is marked as dirty. The script then reads offsetHeight and the browser runs layout at once. The loop moves to the next card and the cycle repeats](../images/reflow-vs-repaint-and-layout-thrashing/forced.png)

*A write followed by a read turns a lazy layout into an instant one.*

These reads are the usual suspects. Each one must return a fresh value and so each one can force a layout.

- `offsetWidth` and `offsetHeight` for the outer size of a box
- `offsetTop` and `offsetLeft` for its position
- `clientWidth` and `clientHeight` for the inner size
- `scrollTop` and `scrollHeight` for scrolling
- `getBoundingClientRect()` for the box as drawn on screen
- `getComputedStyle()` when you ask it for sizes or positions
- `innerText` because it depends on what is rendered

A read on its own is harmless. If nothing is dirty the browser hands back the numbers it already has. The trouble starts only when a write comes right before it.

---

## 4. Layout Thrashing

Put a write and a read inside the same loop and every pass forces a new layout. Here is the kind of equal height script that many catalogue pages still carry.

```js
function equalHeights(rows) {
  for (const row of rows) {
    let tallest = 0;
    for (const card of row) {
      card.style.height = "auto";
      tallest = Math.max(tallest, card.offsetHeight);
    }
    for (const card of row) card.style.height = `${tallest}px`;
  }
}
```

Each card gets its height reset to auto. That write dirties the layout. The very next line reads offsetHeight and the browser must run layout to give a true answer. With 240 cards that happens 240 times inside one task. Each layout is quick on its own. Two hundred and forty of them back to back are not.

The fix is to separate the two kinds of work. Do every reset first. Read every height in one pass. Then write every new height.

```js
function equalHeights(rows) {
  const cards = rows.flat();
  cards.forEach((card) => { card.style.height = "auto"; });
  const tallest = rows.map((row) => Math.max(...row.map((card) => card.offsetHeight)));
  rows.forEach((row, r) => row.forEach((card) => { card.style.height = `${tallest[r]}px`; }));
}
```

![With reads and writes mixed each card is written and then read and this repeats for all 240 cards. That causes 240 forced layouts inside one task. With all reads then all writes the script sets auto on all 240 cards and reads all heights in one go and then writes all new heights. That costs one forced layout and one more before the frame](../images/reflow-vs-repaint-and-layout-thrashing/batch.png)

*Same rows on screen. Two layouts instead of two hundred and forty one.*

> **Golden Rule**
> 
> Read everything first and write everything after. A read that follows a write inside a loop is the shape of nearly every layout thrashing bug.

Reads and writes often come from components that know nothing about each other. A small queue solves that. Collect the reads and run them together. Then run the writes inside requestAnimationFrame so they land just ahead of the coming frame. The small fastdom library is built around exactly this idea.

---

## 5. A Real Story: The Catalogue That Froze on Load More

Jodhpur is known for handmade furniture in sheesham and mango wood. A marketplace there sells it in bulk to shop owners across India and to importers abroad. Dealers browse a catalogue grid of a few hundred products and many of them do it on tablets.

Founder Harsh Bhandari kept hearing the same complaint from dealers. The catalogue froze for about a second each time they tapped Load more. Scrolling stopped and taps did nothing. On the office laptops the freeze was too short to notice.

Frontend developer Tanvi Purohit recorded a trace in the Chrome DevTools Performance panel on a budget Android tablet. One task took about 850 ms and held hundreds of thin purple Layout blocks. DevTools flagged them with a warning that forced reflow is a likely performance bottleneck. All of them came from one function named equalHeights that ran after every Load more.

> 💡 **Step by Step**
> 
> - She deleted equalHeights and turned the catalogue into a CSS grid. Cards in each row now stretch to the tallest card with no script at all.
> - She found a second loop that decided whether a card needed a Read more link. It read scrollHeight and then added a class for each card in turn.
> - She split that loop into two passes. The first pass read every scrollHeight and clientHeight. The second pass added the classes.
> - She ran the second pass inside requestAnimationFrame so the writes all landed in one frame.
> - She recorded the trace again on the same tablet. The forced reflow warnings were gone and Load more now held the main thread for under 20 ms.

![Equal card heights moved from a script that measured every card to a CSS grid that lines up each row. Read more links moved from a read then write for each card to all reads first and writes in one frame. Forced layouts on each Load more went from about 240 to one. Main thread time went from about 850 ms to under 20 ms](../images/reflow-vs-repaint-and-layout-thrashing/story.png)

*The grid looked the same before and after. Only the order of the questions changed.*

Dealers stopped reporting the freeze within a week. The design did not change at all.

```css
.catalogue {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 16px;
}
```

Each grid row takes the height of its tallest item and the other items stretch to fill it. That one rule replaced the whole equalHeights function.

---

## 6. Count the Layouts in Code

This demo builds a tiny model of the catalogue page. A write marks the layout as dirty. A read of a height on a dirty layout forces a layout. The end of the frame runs any layout and paint still pending.

The code needs Node.js 18 or newer and uses no packages.

```js
const CARDS = 216;
const LOAD_MORE = 24;
const PER_ROW = 4;
const LAYOUT_MS = 3.5;
const PAINT_MS = 2;

const newCard = (i) => ({ lines: 2 + ((i * 7) % 5), height: "auto", badge: "grey" });

function makePage(grid = false) {
  const cards = Array.from({ length: CARDS }, (_, i) => newCard(i));
  const page = { cards, grid, boxes: [], layoutDirty: false, paintDirty: false, forced: 0, frameLayouts: 0, paints: 0 };
  layout(page);
  return page;
}

function layout(page) {
  const natural = page.cards.map((c) => (c.height === "auto" ? 120 + c.lines * 20 : c.height));
  page.boxes = natural.map((h, i) => {
    if (!page.grid) return h;
    const start = i - (i % PER_ROW);
    return Math.max(...natural.slice(start, start + PER_ROW));
  });
  page.layoutDirty = false;
}

function loadMore(page) {
  const start = page.cards.length;
  for (let i = start; i < start + LOAD_MORE; i++) page.cards.push(newCard(i));
  page.layoutDirty = true;
}

function readHeight(page, i) {
  if (page.layoutDirty) {
    layout(page);
    page.forced++;
  }
  return page.boxes[i];
}

function writeHeight(page, i, value) {
  page.cards[i].height = value;
  page.layoutDirty = true;
}

function writeBadge(page, i, colour) {
  page.cards[i].badge = colour;
  page.paintDirty = true;
}

function endFrame(page) {
  if (page.layoutDirty) {
    layout(page);
    page.frameLayouts++;
    page.paintDirty = true;
  }
  if (page.paintDirty) {
    page.paints++;
    page.paintDirty = false;
  }
}

function rows(page) {
  const out = [];
  for (let i = 0; i < page.cards.length; i += PER_ROW) out.push([i, i + 1, i + 2, i + 3]);
  return out;
}

function mixedReadsAndWrites(page) {
  for (const row of rows(page)) {
    let tallest = 0;
    for (const i of row) {
      writeHeight(page, i, "auto");
      tallest = Math.max(tallest, readHeight(page, i));
    }
    for (const i of row) writeHeight(page, i, tallest);
  }
}

function readsThenWrites(page) {
  page.cards.forEach((_, i) => writeHeight(page, i, "auto"));
  const tallest = rows(page).map((row) => Math.max(...row.map((i) => readHeight(page, i))));
  rows(page).forEach((row, r) => row.forEach((i) => writeHeight(page, i, tallest[r])));
}

function badgeColours(page) {
  for (let i = 0; i < page.cards.length; i += 4) writeBadge(page, i, "yellow");
}

function rowsEqual(page) {
  return rows(page).every((row) => row.every((i) => page.boxes[i] === page.boxes[row[0]]));
}

const scenarios = [
  { name: "A. Sale badge colour on 54 cards", grid: false, more: false, run: badgeColours },
  { name: "B. Load more then mixed reads", grid: false, more: true, run: mixedReadsAndWrites },
  { name: "C. Load more then reads first", grid: false, more: true, run: readsThenWrites },
  { name: "D. Load more on a CSS grid", grid: true, more: true, run: () => {} },
];

console.log(`Budget tablet model: ${LAYOUT_MS} ms per layout of the grid and ${PAINT_MS} ms per paint.`);
console.log(`The grid starts with ${CARDS} cards. Load more adds ${LOAD_MORE} cards.\n`);
console.log(`${"scenario".padEnd(38)}${"forced".padStart(7)}${"frame".padStart(7)}${"paints".padStart(8)}${"rows equal".padStart(12)}${"main thread".padStart(14)}`);
for (const s of scenarios) {
  const page = makePage(s.grid);
  if (s.more) loadMore(page);
  s.run(page);
  endFrame(page);
  const ms = (page.forced + page.frameLayouts) * LAYOUT_MS + page.paints * PAINT_MS;
  const equal = s.more ? (rowsEqual(page) ? "yes" : "no") : "n/a";
  console.log(`${s.name.padEnd(38)}${String(page.forced).padStart(7)}${String(page.frameLayouts).padStart(7)}${String(page.paints).padStart(8)}${equal.padStart(12)}${`${ms.toFixed(1)} ms`.padStart(14)}`);
}
```

Save the file as layout_count.mjs and run `node layout_count.mjs` in a terminal.

```plaintext
Budget tablet model: 3.5 ms per layout of the grid and 2 ms per paint.
The grid starts with 216 cards. Load more adds 24 cards.

scenario                               forced  frame  paints  rows equal   main thread
A. Sale badge colour on 54 cards            0      0       1         n/a        2.0 ms
B. Load more then mixed reads             240      1       1         yes      845.5 ms
C. Load more then reads first               1      1       1         yes        9.0 ms
D. Load more on a CSS grid                  0      1       1         yes        5.5 ms
```

Here is what each part of the code does.

1. **layout.** Works out the height of every card. On a grid page each card takes the height of the tallest card in its row.
2. **readHeight.** Returns a height. If the layout is dirty it runs layout first and counts that layout as forced.
3. **writeHeight and writeBadge.** A height change dirties the layout. A badge colour change only needs a paint.
4. **endFrame.** Runs whatever layout or paint is still pending.
5. **mixedReadsAndWrites and readsThenWrites.** The old equalHeights loop and the fixed version.

Recolouring 54 badges costs one paint and no layout. The mixed loop forces 240 layouts and keeps the main thread busy for about 845 ms in this model. Reading first lines up the same rows with two layouts. The grid does it with one layout and no script. The millisecond costs are assumed numbers for a budget tablet. The layout counts are the real lesson.

Try these changes yourself.

1. Change PER_ROW to 3 and check that the rows still line up in B and C and D.
2. In readsThenWrites move the reset inside the read loop and watch the forced count jump.
3. Set LAYOUT_MS to 12 to mimic a much larger page and compare B with C again.

---

## 7. Other Ways to Keep Layout Cheap

Batching fixes thrashing. These habits stop costly layouts from being needed in the first place.

- **Let CSS do the measuring.** Grid and flexbox handle equal heights and wrapping and centring with no script.
- **Keep sizes that do not change.** Read a header height once and store it instead of reading it on every scroll event.
- **Use ResizeObserver.** It tells you when an element changes size and hands you the new size.
- **Move things with transform.** Sliding a panel by changing left reflows on every frame. A transform does not. The next lesson explains why.
- **Isolate widgets.** `contain: layout` tells the browser that the layout inside an element is independent of the rest of the page.

---

## 8. Common Mistakes

These mistakes show up again and again in performance reviews of real pages.

- Reading `offsetHeight` or `getBoundingClientRect()` inside a loop that also sets styles.
- Animating width or height or top or left when a transform would give the same motion.
- Measuring elements on every scroll or resize event instead of storing or observing sizes.
- Writing a script for layouts that CSS grid or flexbox can already handle.
- Appending list items one at a time and reading the list height after each one.
- Testing only on a fast laptop where hundreds of layouts still finish in a blink.

---

## 9. Interview Questions

These questions check whether you can explain reflow and spot thrashing.

| Question | Short Answer |
|---|---|
| What is the difference between reflow and repaint? | Reflow works out box sizes and positions again. Repaint only redraws pixels. Reflow costs more and usually leads to a repaint. |
| Which changes cause a reflow? | Width and height and margins and padding and fonts and text and adding or removing nodes and resizing the viewport. |
| Which changes only repaint? | Colour and background colour and box shadow and visibility. |
| What is a forced synchronous layout? | A script asks for a size after a style change and the browser must run layout at once to answer. |
| What is layout thrashing? | Many forced layouts in a row caused by mixing writes and reads inside a loop. |
| How do you fix it? | Do all reads first and all writes after. Put writes in requestAnimationFrame and let CSS handle layouts where it can. |
| How do you spot it in DevTools? | Many small purple Layout blocks inside one long task with forced reflow warnings in the Performance panel. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Reflow redoes sizes and positions. Repaint redraws pixels only.
- Size and position and content changes reflow. Colour and shadow changes repaint.
- Writes mark the layout dirty and the browser runs one layout per frame.
- Reading a size while the layout is dirty forces a layout at once.
- A write then a read inside a loop is layout thrashing.
- Read everything first and write everything after.

The next lesson **GPU Compositing Layers** shows how transform and opacity changes can skip layout and paint altogether.
