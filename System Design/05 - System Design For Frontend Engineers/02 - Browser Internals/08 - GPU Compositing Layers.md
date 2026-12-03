# GPU Compositing Layers

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/gpu-compositing-layers

The last lesson ended with a promise. Changes to transform and opacity can skip layout and paint. The reason is that a browser does not draw a page as one flat picture. It splits the page into **layers** and paints each one on its own. A separate compositor then stacks the layers into the final frame with help from the GPU. When an element sits on its own layer the browser can move it or fade it by shifting a finished picture. Nothing is laid out or painted again. That is why smooth animations are built on layers. It is also why too many layers can make a page slower.

![The main thread runs style and layout and paint and produces three layers. One for the page and one for the booking sheet and one for a video. The compositor stacks the layers into one frame and the GPU draws it](../images/gpu-compositing-layers/overview.png)

*Each layer is painted on its own. The compositor puts them together.*

This lesson explains what a layer is and how the compositor builds each frame. It covers what gives an element its own layer and what each layer costs in memory. You will read how a houseboat booking app in Alappuzha fixed a stuttering booking sheet and then hurt scrolling with too many layers. A JavaScript demo replays that sheet during a slow script and estimates the memory of each layer.

---

## 1. Understanding Layers and Compositing

These terms explain how a frame reaches the screen.

- **Layer:** A part of the page painted into its own picture. The browser can move or fade it without painting it again.
- **Raster:** Turning drawing instructions into real pixels. Browsers raster large layers in small tiles and often do it on the GPU.
- **Compositor thread:** A thread in the renderer process that arranges layers into frames. It runs apart from the main thread.
- **Compositing:** Stacking the layers in the right order with their current position and opacity to make one frame.
- **Promotion:** Giving an element a layer of its own.
- **`will-change`:** A CSS hint that an element is about to change. It lets the browser promote the element ahead of time.

> 💡 **Think of It Like This**
> 
> Think about a string puppet show at a village fair in Rajasthan. A painted backdrop of a palace hangs at the back. In front of it the puppets dance on strings held by puppeteers hidden above the stage.
> 
> When the horse gallops across the stage nobody repaints the palace. The puppeteer moves the strings and the same horse appears in a new spot. If the queen needs a new dress someone has to stitch it. That takes real work.
> 
> Every puppet needs its own strings and its own pair of hands. A show with five puppets runs smoothly. A show with fifty needs a crowd behind the curtain and the strings start to tangle.
> 
> **The backdrop and each puppet are layers. Moving a puppet on its strings is compositing. Stitching a new dress is a repaint. Fifty puppets with fifty puppeteers is the cost of too many layers.**

---

## 2. How a Frame Is Built From Layers

Every frame goes through the same chain of work. The first steps run on the main thread and the last ones do not.

1. **Style and layout.** The main thread works out styles and boxes as the last lesson described.
2. **Paint.** The main thread records drawing instructions for each layer. It does not fill in pixels yet.
3. **Hand over.** The layers and their instructions pass to the compositor thread. Chrome calls this step a commit.
4. **Raster.** The instructions become pixels in tiles. This happens on the GPU or on helper threads.
5. **Composite.** The compositor places each layer with its current transform and opacity and the GPU draws the frame.

Now see what an animation changes. Animate top and the element moves in the flow of the page. The main thread must run style and layout and paint on every frame. Animate transform on an element with its own layer and the compositor only shifts a picture it already has. A CSS animation or transition on transform or opacity can run entirely on the compositor thread.

![Animating top needs style and layout and paint on the main thread every frame and then composite on the compositor thread. Animating transform needs only the composite step on the compositor thread. When the main thread is busy for 120 ms the sheet animated with top freezes mid slide and the sheet animated with transform keeps moving](../images/gpu-compositing-layers/frame.png)

*Only the transform version keeps moving through the busy stretch.*

Scrolling gets the same help in Chrome. The compositor can scroll the page even when JavaScript is running. A touch or wheel listener that is not passive breaks the shortcut. The compositor must then wait to see whether the listener cancels the scroll.

---

## 3. What Gets Its Own Layer

The browser decides which elements get a layer. These are the common reasons in Chrome and other browsers follow similar rules.

| Reason | Example | What to Know |
|---|---|---|
| A layer hint in CSS | The will change property set to transform or opacity | The standard way to ask for a layer ahead of time |
| A 3D transform | translateZ(0) or translate3d | The old trick from before the hint existed |
| A running animation | A CSS animation or transition on transform or opacity | Promoted while the animation runs |
| Media drawn on its own schedule | A video element or a WebGL canvas | They update without waiting for the page |
| Overlap | An element painted on top of a promoted layer | May need a layer too so the stacking order stays right |

The last row causes most surprise layers. Promote a carousel and every badge drawn above it may need a layer as well. Chrome merges such layers where it can but the count can still grow quickly.

For a sheet that slides up from the bottom the CSS stays small. The sheet waits below the screen and moves with a transform.

```css
.sheet {
  transform: translateY(100%);
  transition: transform 300ms ease-out;
}
.sheet.open {
  transform: translateY(0);
}
```

The hint is best added just before the motion and removed right after it. A finger touching the button gives the browser a head start of a few frames before the click arrives.

```js
bookButton.addEventListener("pointerdown", () => {
  sheet.style.willChange = "transform";
});
bookButton.addEventListener("click", () => {
  sheet.classList.add("open");
});
sheet.addEventListener("transitionend", () => {
  sheet.style.willChange = "auto";
});
```

---

## 4. Why Layers Are Not Free

A layer is a stored picture and pictures take memory. A rough rule is four bytes for every real pixel on the screen.

![A booking sheet of 360 by 560 CSS pixels becomes 1080 by 1680 real pixels at a device pixel ratio of 3. At four bytes per pixel that is about 7.3 MB](../images/gpu-compositing-layers/memory.png)

*Layer memory grows with the square of the device pixel ratio.*

Sharp phone screens make this worse because the device pixel ratio counts twice. One full screen layer on a common phone can take about ten megabytes. Browsers paint large layers in tiles and skip tiles far off screen. Even so every layer costs memory and gives the compositor one more thing to place on every frame.

- **Too Few Layers**: A sliding panel shares a layer with the page. Every frame repaints a large area and the motion stutters on budget phones.
- **Too Many Layers**: Every card carries a layer hint. Memory climbs and the compositor juggles hundreds of layers. Scrolling can get worse instead of better.

> **Golden Rule**
> 
> Animate only transform and opacity. Promote only what is about to move and let it go when the motion ends.

---

## 5. A Real Story: The Booking Sheet That Stuttered

Alappuzha is famous for its backwaters and houseboats. A startup there lets tourists compare houseboats and book day cruises and overnight stays. Most bookings come from phones and many of them on patchy mobile data near the water.

Product manager Anjali Menon watched session replays and saw the same thing again and again. A tourist tapped Book now and the booking sheet slid up in jumps. On budget phones it often froze halfway and then snapped into place.

Frontend developer Nikhil Kurian found two causes. The sheet slid up with a CSS transition on top so every frame needed layout and paint on the main thread. The same tap also fetched prices for the chosen dates. That response arrived in the middle of the slide and parsing it held the main thread for over 100 ms. The sheet could not move until that work was done.

> 💡 **Step by Step**
> 
> - He changed the transition from top to a transform with translateY. The sheet now moved on the compositor thread.
> - He faded the dark backdrop behind the sheet with opacity instead of animating its background colour.
> - A week later a teammate put `will-change` on every houseboat card to make scrolling smoother. The Layers panel in DevTools showed more than three hundred layers and scrolling got worse on budget phones.
> - Nikhil removed the hint from the cards. He set it on the sheet when a finger touched Book now and cleared it when the transition ended.
> - He turned on Layer borders in the Rendering tab and saw that only the page and the sheet had layers. A new trace with the price parsing still running showed the sheet sliding smoothly from start to end.

![The sheet moved from a transition on top to a transition on transform. The dark backdrop moved from an animated background colour to animated opacity. Layer hints moved from all 300 cards to the sheet only while it moves. The slide during heavy script work went from freezing for about 130 ms to smooth from start to end](../images/gpu-compositing-layers/story.png)

*Two properties changed and one hint moved. The design stayed the same.*

Bookings started from the sheet went up over the next month. The team also added a rule to code review. Any animation of a property other than transform or opacity needs a short reason next to it.

---

## 6. Replay the Sheet in Code

This demo replays the sheet from the story. The slide lasts 300 ms at 60 frames a second and the main thread is busy from 100 ms to 220 ms. Then it estimates the memory of each layer.

The code needs Node.js 18 or newer and uses no packages.

```js
const FRAME_MS = 1000 / 60;
const SLIDE_MS = 300;
const BUSY = { start: 100, end: 220 };
const MAIN_WORK_MS = { style: 1, layout: 6, paint: 5 };
const DPR = 3;

const PLANS = {
  top: { thread: "main", main: ["style", "layout", "paint"], compositor: ["composite"] },
  transform: { thread: "compositor", main: [], compositor: ["composite"] },
};

function slide(property) {
  const plan = PLANS[property];
  const frames = Math.round(SLIDE_MS / FRAME_MS);
  let strip = "";
  let shown = 0;
  let gap = 0;
  let longestGap = 0;
  for (let i = 0; i < frames; i++) {
    const t = i * FRAME_MS;
    const blocked = plan.thread === "main" && t >= BUSY.start && t < BUSY.end;
    if (blocked) {
      strip += ".";
      gap++;
      longestGap = Math.max(longestGap, gap);
    } else {
      strip += "#";
      shown++;
      gap = 0;
    }
  }
  const perFrame = plan.main.reduce((sum, s) => sum + MAIN_WORK_MS[s], 0);
  const mainMs = shown * perFrame;
  return { plan, frames, strip, shown, freezeMs: Math.round(longestGap * FRAME_MS), mainMs };
}

console.log(`Sheet slides up over ${SLIDE_MS} ms at 60 frames a second.`);
console.log(`The main thread is busy from ${BUSY.start} ms to ${BUSY.end} ms parsing the price calendar.\n`);
for (const property of ["top", "transform"]) {
  const r = slide(property);
  console.log(`animate ${property}`);
  console.log(`   main thread        ${r.plan.main.join(" then ") || "nothing"}`);
  console.log(`   compositor thread  ${r.plan.compositor.join(" then ")}`);
  console.log(`   frames             ${r.strip}   ${r.shown} of ${r.frames} frames moved the sheet`);
  console.log(`   longest freeze     ${r.freezeMs} ms`);
  console.log(`   main thread work   ${r.mainMs} ms for the whole slide\n`);
}

const LAYERS = {
  page: { w: 360, h: 800 },
  sheet: { w: 360, h: 560 },
  card: { w: 340, h: 220 },
};
const megabytes = ({ w, h }) => (w * DPR * h * DPR * 4) / 1e6;

console.log(`Layer memory at device pixel ratio ${DPR} and 4 bytes per pixel`);
for (const [name, l] of Object.entries(LAYERS)) {
  console.log(`   ${name.padEnd(7)}${`${l.w} x ${l.h} CSS px`.padEnd(20)}${`${l.w * DPR} x ${l.h * DPR} device px`.padEnd(26)}${megabytes(l).toFixed(1).padStart(5)} MB`);
}

const scenarios = [
  { name: "Sheet promoted only while it moves", layers: ["page", "sheet"], count: 2 },
  { name: "will-change on all 300 cards too", layers: ["page", "sheet", "card", "card", "card", "card"], count: 302 },
];
console.log("");
for (const s of scenarios) {
  const total = s.layers.reduce((sum, n) => sum + megabytes(LAYERS[n]), 0);
  console.log(`${s.name.padEnd(38)}layers ${String(s.count).padStart(4)}   memory for layers on screen ${total.toFixed(1).padStart(5)} MB`);
}
```

Save the file as layers.mjs and run `node layers.mjs` in a terminal.

```plaintext
Sheet slides up over 300 ms at 60 frames a second.
The main thread is busy from 100 ms to 220 ms parsing the price calendar.

animate top
   main thread        style then layout then paint
   compositor thread  composite
   frames             ######........####   10 of 18 frames moved the sheet
   longest freeze     133 ms
   main thread work   120 ms for the whole slide

animate transform
   main thread        nothing
   compositor thread  composite
   frames             ##################   18 of 18 frames moved the sheet
   longest freeze     0 ms
   main thread work   0 ms for the whole slide

Layer memory at device pixel ratio 3 and 4 bytes per pixel
   page   360 x 800 CSS px    1080 x 2400 device px      10.4 MB
   sheet  360 x 560 CSS px    1080 x 1680 device px       7.3 MB
   card   340 x 220 CSS px    1020 x 660 device px        2.7 MB

Sheet promoted only while it moves    layers    2   memory for layers on screen  17.6 MB
will-change on all 300 cards too      layers  302   memory for layers on screen  28.4 MB
```

Here is what each part of the code does.

1. **PLANS.** Which steps each property needs on each thread.
2. **slide.** Walks through the frames. A frame that needs the main thread while it is busy cannot move the sheet.
3. **megabytes.** Width times height in real pixels times four bytes.
4. **scenarios.** Compares promoting only the sheet with promoting all three hundred cards.

With top the sheet moved in only 10 of 18 frames and stood still for 133 ms. With transform it moved in all 18 and used no main thread time at all. The memory part counts only the four cards visible on screen. Even so the extra hints add about 11 MB and three hundred more layers for the compositor to track. The busy window and the costs are assumptions. The pattern of frozen frames is the point.

Try these changes yourself.

1. Set the busy window to run from 0 to 300 ms and watch the top version freeze for the whole slide.
2. Set DPR to 2 and see every layer shrink to less than half its size.
3. Add a full screen video to LAYERS and include it in the first scenario.

---

## 7. Common Mistakes

These mistakes turn layers from a help into a cost.

- Animating top or left or width or height for motion that a transform can handle.
- Putting `will-change` on many elements in the hope that everything gets faster.
- Leaving a layer hint in place long after the animation has ended.
- Adding `translateZ(0)` everywhere out of old habit.
- Forgetting that a transform hint makes the element the reference box for any fixed position child inside it.
- Adding touch or wheel listeners that are not passive and making the compositor wait before it scrolls.

---

## 8. Interview Questions

These questions check whether you understand what layers buy and what they cost.

| Question | Short Answer |
|---|---|
| What is a compositing layer? | A part of the page painted into its own picture. The compositor can move or fade it without painting it again. |
| Why are transform and opacity cheap to animate? | On a promoted element they skip layout and paint and can run on the compositor thread. |
| Why does a top animation stutter when JavaScript is busy? | Each frame needs style and layout and paint on the main thread. A busy main thread cannot produce those frames. |
| How do you promote an element? | Set will change to transform or opacity. A 3D transform also works but is an older trick. |
| What does a layer cost? | About four bytes per real pixel of memory plus compositor work on every frame. |
| How do you see layers in Chrome? | The Layers panel and the Layer borders option in the Rendering tab. |
| When should the hint be removed? | When the motion ends so the browser can release the layer and its memory. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Browsers paint the page in layers and the compositor stacks them into frames.
- A promoted element can move or fade with no new layout or paint.
- CSS animations of transform and opacity can run on the compositor thread.
- Such animations stay smooth even during long JavaScript tasks.
- Each layer costs about four bytes per real pixel.
- Promote only what is about to move and release it afterwards.

The next lesson **The JavaScript Engine, JIT and Hidden Classes** looks inside the engine that runs your code on the main thread.
