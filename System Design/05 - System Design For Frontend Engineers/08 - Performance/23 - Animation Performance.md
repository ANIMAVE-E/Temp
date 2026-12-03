# Animation Performance

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/animation-performance

Your React renders are fast now. But a drawer still stutters when it slides open on a budget phone. Users feel slowness in animation first. A smooth animation finishes each frame inside a tiny budget by moving properties the browser handles cheaply.

![A frame has a tiny time budget and the safe properties are transform and opacity which you check with the Performance panel](../images/animation-performance/overview.png)

*Know the budget and pick cheap properties and then check.*

This lesson covers the pixel pipeline and cheap properties and layers. It compares CSS and the Web Animations API with JavaScript loops and shows FLIP and reduced motion. A team from Puri shows a real fix and a Node demo counts dropped frames.

---

## 1. Understanding Animation Terms

These words come up in every talk about smooth motion.

- **Frame budget:** The time the browser has to draw one frame.
- **Dropped frame:** A frame that missed its budget so the screen shows the old picture again.
- **Main thread:** The thread that runs your JavaScript and style and layout and paint.
- **Compositor:** A separate thread that stacks painted layers using the GPU.
- **Layout thrashing:** Reading a size right after writing a style so the browser must lay out again and again.

> 💡 **Think of It Like This**
> 
> Picture a flip book that a child makes from an old notebook. If every page is drawn fresh with all the trees and houses then the child falls behind. A smart child draws the background once and moves a small paper cut out of a kite across it. Each page takes seconds instead of minutes.
> 
> **Drawing the whole page is layout and paint. Sliding the paper kite is a composite only change with transform.**

---

## 2. The Pixel Pipeline

Each frame can run up to four stages and every stage you skip saves time.

![A style change goes through style then layout then paint and finally composite which stacks layers on the GPU](../images/animation-performance/pipeline.png)

*Every visual change starts somewhere in this chain.*

A change that only touches a later stage skips the earlier ones. On a mid phone one layout of a long page can take several milliseconds on its own.

---

## 3. Which Properties Are Cheap

The property you animate decides how much of the pipeline runs on each frame.

![Animating top or left or width runs layout and paint while color and box shadow run paint and transform and opacity run only the composite stage](../images/animation-performance/properties.png)

*Transform and opacity skip layout and paint.*

Moving a card with `left` forces layout of its neighbours on every frame. Moving it with `transform: translateX()` only shifts a layer and the compositor can run it even while JavaScript is busy. For a size change use `transform: scale()` instead of width.

---

## 4. Layers and Will Change

A compositor layer is a painted bitmap the GPU can move without painting again.

The browser promotes an element to its own layer when you animate transform or opacity. You can ask for it early with `will-change: transform` so the first frame does not stutter. Each layer costs GPU memory though. A 400 by 800 pixel card at a device pixel ratio of 3 needs about 11 MB. Putting will change on every list item can crash a low memory phone. Add it just before the animation and remove it after.

> **Golden Rule**
> 
> Promote only what moves and only while it moves. Layers are memory and not free speed.

---

## 5. CSS and Web Animations and requestAnimationFrame

How you drive the animation matters as much as what you animate.

| Approach | Where it runs | Use it for |
|---|---|---|
| CSS transition or keyframes | Compositor for transform and opacity | Hover states and drawers and simple entry effects |
| Web Animations API | Same as CSS with JavaScript control | Pause and reverse and finished promises |
| requestAnimationFrame loop | Main thread once per frame | Physics and drag and canvas work |

When you must compute values in JavaScript use `requestAnimationFrame`. It runs your callback right before the browser draws and pauses in hidden tabs. Never use setInterval for motion since it drifts from frames.

To avoid layout thrashing read all sizes first and then write all styles. A loop that reads `offsetHeight` and then sets a style forces one layout per item.

---

## 6. FLIP and Reduced Motion

FLIP lets you animate a layout change using only transform.

![FLIP reads the first box and applies the last layout and inverts with a transform and then plays the transform back to zero so only the compositor works](../images/animation-performance/flip.png)

*First and Last and Invert and Play.*

Some users get dizzy from motion. Respect the `prefers-reduced-motion` media query and swap slides for a quick fade or no animation at all. This is an accessibility need and not a nice extra.

```css
.drawer {
  transition: transform 200ms ease-out;
}

@media (prefers-reduced-motion: reduce) {
  .drawer {
    transition: opacity 120ms linear;
  }
}
```

---

## 7. A Real Story: The Darshan Slots That Jerked

Puri in Odisha draws huge crowds of pilgrims to the Jagannath temple. A small company there runs a booking app for darshan slots. Founder Lipsa Satapathy saw reviews calling the slot screen jerky. Developer Smruti Barik recorded a tap on a budget phone with the CPU throttled.

> 💡 **Step by Step**
> 
> - The Performance panel showed purple layout bars in every frame of the slide.
> - Paint flashing lit up the whole list each time a card expanded.
> - The code animated top and height and read offsetTop inside the same loop.
> - Smruti moved to FLIP with transform and split the loop into reads then writes.
> - Lead Truptimayee Jena added a reduced motion fade and a frame time check in review.

![Before the fix the cards animated top and height at about 24 ms per frame with a forced layout per card and after it they used transform and opacity under 3 ms with one read pass and one write pass](../images/animation-performance/story.png)

*The same slide now skips layout.*

---

## 8. Count Dropped Frames in JavaScript

This demo models frame cost on a mid phone and counts dropped frames. It needs Node.js 18 or newer and no packages.

```js
const HZ = 60;
const BUDGET = +(1000 / HZ).toFixed(1);
const FRAMES = 60;

const stages = {
  "top and left": { style: 0.9, layout: 7.2, paint: 6.1, composite: 0.7 },
  transform: { style: 0.4, layout: 0, paint: 0, composite: 0.9 },
};

function frameCost(cost, i) {
  const wobble = ((i * 7) % 5) * 0.35;
  const layout = cost.layout ? cost.layout + wobble : 0;
  const paint = cost.paint ? cost.paint + wobble / 2 : 0;
  return cost.style + layout + paint + cost.composite;
}

console.log(`Mid phone at ${HZ} Hz with a budget of ${BUDGET} ms per frame`);
console.log("Animating one card across the screen for 60 frames");
for (const [name, cost] of Object.entries(stages)) {
  let dropped = 0;
  let total = 0;
  let worst = 0;
  for (let i = 0; i < FRAMES; i++) {
    const ms = frameCost(cost, i);
    total += ms;
    worst = Math.max(worst, ms);
    if (ms > BUDGET) dropped++;
  }
  const avg = total / FRAMES;
  console.log(`  ${name.padEnd(13)} avg ${avg.toFixed(1).padStart(5)} ms  worst ${worst.toFixed(1).padStart(5)} ms  dropped ${String(dropped).padStart(2)} of ${FRAMES}  shown ${FRAMES - dropped} fps`);
}

const CARDS = 200;
const LAYOUT_MS = 1.4;

function run(order) {
  let dirty = false;
  let layouts = 0;
  const read = () => {
    if (dirty) {
      layouts++;
      dirty = false;
    }
  };
  const write = () => {
    dirty = true;
  };
  if (order === "thrash") {
    for (let i = 0; i < CARDS; i++) {
      read();
      write();
    }
  } else {
    for (let i = 0; i < CARDS; i++) read();
    for (let i = 0; i < CARDS; i++) write();
  }
  if (dirty) layouts++;
  return layouts;
}

console.log("");
console.log(`Resizing ${CARDS} cards with ${LAYOUT_MS} ms per layout`);
for (const order of ["thrash", "batched"]) {
  const layouts = run(order);
  const ms = layouts * LAYOUT_MS;
  const label = order === "thrash" ? "read write loop" : "reads then writes";
  console.log(`  ${label.padEnd(17)} layouts ${String(layouts).padStart(3)}  time ${ms.toFixed(1).padStart(6)} ms  ${ms > BUDGET ? "OVER BUDGET" : "ok"}`);
}
```

Save it as frames.mjs and run `node frames.mjs` in a terminal.

```plaintext
Mid phone at 60 Hz with a budget of 16.7 ms per frame
Animating one card across the screen for 60 frames
  top and left  avg  15.9 ms  worst  17.0 ms  dropped 12 of 60  shown 48 fps
  transform     avg   1.3 ms  worst   1.3 ms  dropped  0 of 60  shown 60 fps

Resizing 200 cards with 1.4 ms per layout
  read write loop   layouts 200  time  280.0 ms  OVER BUDGET
  reads then writes layouts   1  time    1.4 ms  ok
```

Top and left drops 12 frames as layout cost wobbles while transform stays near 1.3 ms. The read write loop forces 200 layouts and batching needs one.

---

## 9. Checking with DevTools

Never trust an animation until you have watched it under a slow CPU.

1. Open the Performance panel and set CPU throttling to four or six times slower.
2. Record the animation and look for red frames and long purple layout bars.
3. In the Rendering tab turn on **Paint flashing** to see green over repainted areas.
4. Turn on **Layer borders** to count layers and the **Frame rendering stats** meter for live FPS.

---

## 10. Common Mistakes

These show up again and again in code review.

- **Animating layout properties.** Width and top look fine on a laptop and jerk on phones.
- **Will change everywhere.** Hundreds of layers eat GPU memory.
- **Reads inside write loops.** Each read after a write forces a fresh layout.
- **Ignoring reduced motion.** Big slides can make some users feel sick.

---

## 11. Interview Questions

Expect these when a design has drawers or carousels or drag.

| Question | Short Answer |
|---|---|
| What is the frame budget? | 16.7 ms on a 60 Hz screen and half that on 120 Hz. |
| Why prefer transform over left? | Transform skips layout and paint and runs on the compositor. |
| When is will change harmful? | On many elements since each layer costs GPU memory. |
| CSS or requestAnimationFrame? | CSS or WAAPI for simple motion and rAF for computed motion. |
| What is layout thrashing? | Mixing reads and writes so layout runs many times in one frame. |
| How does FLIP help? | It turns a layout change into a transform animation. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- A frame gets 16.7 ms on 60 Hz screens and less on faster ones.
- The pipeline is style then layout then paint then composite.
- Animate transform and opacity and avoid layout properties.
- Use will change briefly since layers cost memory.
- Read all sizes first and then write all styles.
- Respect reduced motion and check with paint flashing.

Budget phones make every cost bigger. The next lesson **Performance on Low End Devices** covers how to design for them.
