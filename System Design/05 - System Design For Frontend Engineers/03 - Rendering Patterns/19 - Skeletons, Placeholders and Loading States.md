# Skeletons, Placeholders and Loading States

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/skeletons-placeholders-and-loading-states

Every screen spends some time waiting. Data is on its way or an image is still downloading or a click is being saved. What the user sees during that wait shapes how fast the product feels and whether the page jumps around when the data lands. A spinner says something is happening. A **skeleton** shows the shape of what is coming. A **placeholder** holds the exact space a photo will fill. Old content kept on screen says nothing has broken. Picking the right one and showing it at the right moment is a rendering decision like any other.

![A skeleton suits a known layout with data on the way. A fixed size placeholder suits an image or embed that has not arrived. Old content kept and dimmed suits a filter or tab change. A small spinner on the control suits a short action. A progress bar with real numbers suits a long task such as an upload](../images/skeletons-placeholders-and-loading-states/overview.png)

*Each kind of wait has a loading state that fits it.*

This lesson covers the kinds of loading state and when each fits. It explains when to show one and how long to keep it and how to make placeholders hold their shape. It also shows how to keep old content during updates and how to make all of it work with screen readers. You will read how a chappal marketplace in Kolhapur stopped its listing from flickering and jumping. A demo then times two loading policies and measures how far the page moves.

---

## 1. Understanding Loading States

These words come up whenever a team designs the waiting parts of a screen.

- **Loading state:** Whatever the interface shows while it waits for data or code or media.
- **Skeleton screen:** Grey shapes laid out like the real content. Boxes stand in for photos and bars stand in for lines of text.
- **Placeholder:** A box with the final size of something that has not arrived such as an image or an ad slot.
- **Spinner:** A small turning icon that says work is happening without saying how much.
- **Progress bar:** A bar that fills with real progress such as the bytes of an upload.
- **Layout shift:** Content moving on screen because something above it changed size.
- **Flash:** A loading state that appears and vanishes so fast it reads as a flicker.

> 💡 **Think of It Like This**
> 
> Think about a rangoli outside a house on Diwali morning. The artist first draws the full design on the floor in white chalk. The peacock and the border and the lamps are all there in outline. Then she fills each part with colour one by one.
> 
> People walking past already know what the picture will be. Nothing gets moved when the colours go in because each colour lands exactly inside its outline. Compare that with a sign on bare floor that says rangoli in progress. It tells you something is happening and nothing more.
> 
> **The chalk outline is a skeleton screen. Each outlined shape is a placeholder that holds its space. The colour going in is the real content arriving. The sign on bare floor is a spinner.**

---

## 2. Picking the Right Loading State

The kind of wait decides the kind of loading state. Jakob Nielsen's well known limits are a good guide. About 0.1 s feels instant. About 1 s keeps the user's flow of thought. About 10 s is close to the limit of their attention.

- **First load of a known layout.** Show a skeleton that matches the real content. The page looks ready to read and nothing moves when data lands.
- **An update to content already on screen.** Keep the old content and dim it a little. Replacing a full grid with a skeleton for a filter change throws away what the user was reading.
- **A short action on one control.** Put a small spinner inside the button and disable it so the user does not tap twice.
- **A long task with known size.** Show a progress bar with real numbers. A spinner that turns for a minute feels stuck.

- **Skeleton**: Shows where things will be. Keeps the layout steady. Needs the layout to be known ahead of time and must match it closely.
- **Spinner**: Cheap and generic. Fine on a button or a short action. On a full page it hides the layout and the content jumps in later.

---

## 3. When to Show It and How Long to Keep It

A loading state that appears for 80 ms does more harm than good. The eye catches a flash and the page feels jumpy even though it was fast.

![The request starts. If data is back within 200 ms the content shows with no loader. If not the skeleton shows at 200 ms. Once it has been shown for at least 400 ms the content swaps in as soon as it lands. Otherwise the skeleton is held a little longer](../images/skeletons-placeholders-and-loading-states/timing.png)

*Wait before showing a loader. Once it is up keep it long enough to read.*

1. **Delay.** Do not show anything for the first 200 ms or so. Most fast responses finish inside that window and the user sees the content directly.
2. **Hold.** Once the loader is up keep it for a minimum time such as 400 ms. A skeleton that blinks in and out again looks like a glitch.
3. **Swap once.** Replace the loader with the content in one step. Do not reveal it piece by piece unless the pieces are meant to arrive separately.

The numbers are choices and not standards. The hold has a cost too. A response that lands at 350 ms now shows its content at 600 ms. Teams accept that small delay in return for a screen that does not blink.

---

## 4. Placeholders That Hold Their Shape

A loading state should have the same size as the content that replaces it. Otherwise everything below it jumps when the data lands. A user who was about to tap Add to cart taps the wrong card instead.

![An image with no size given makes the text below jump when the photo lands. Width and height given make an empty box that holds the space. A dominant colour fills that box with the main colour of the photo. A tiny blurred preview shows a soft version of the photo](../images/skeletons-placeholders-and-loading-states/images.png)

*Each step gives the user a little more while the photo is still on its way.*

Images are the most common source of jumps. Give every image its width and height or a CSS aspect ratio so the browser can reserve the box before a single byte arrives. A dominant colour or a tiny blurred preview such as a BlurHash string can fill the box while the real photo loads. Measure skeleton cards from the real cards instead of guessing.

```html
<img src="/p/chappal-221.webp" width="400" height="300" loading="lazy"
     style="background:#a8743f" alt="Tan Kolhapuri chappal with a braided strap">

<div class="card-skeleton pulse" aria-hidden="true">
  <div class="photo"></div>
  <div class="line"></div>
  <div class="line short"></div>
</div>

<style>
  .card-skeleton { height: 320px; border-radius: 12px; background: #eeeeee; }
  .card-skeleton .photo { aspect-ratio: 4 / 3; background: #dddddd; }
  .card-skeleton .line { height: 14px; margin: 12px; background: #dddddd; }
  .card-skeleton .short { width: 40%; }
  .pulse { animation: pulse 1.6s ease-in-out infinite; }
  @keyframes pulse { 50% { opacity: 0.6; } }
  @media (prefers-reduced-motion: reduce) { .pulse { animation: none; } }
</style>
```

The pulse animates only opacity which browsers can usually animate without repainting each card. It stops for users who ask the system for reduced motion. Ad slots and embeds need the same care. Reserve their space even if the ad never fills it.

> **Golden Rule**
> 
> Every loading state should take up exactly the space of the content that replaces it. A placeholder of the wrong size only moves the jump to a later moment.

---

## 5. Loading States Across Rendering Patterns

Where the loading state comes from depends on how the page is rendered.

| Pattern | Where the Loading State Lives |
|---|---|
| Client rendering | A skeleton in the HTML shell so something shows before the bundle runs |
| Streaming SSR | A Suspense fallback sent in the shell and replaced when its chunk arrives |
| Next.js App Router | A loading.js file that becomes the fallback for a route segment |
| Client side updates | A transition that keeps the old content while the new content loads |
| Images and embeds | Boxes with fixed sizes and a colour or blurred preview |

The streaming lesson covered where to place boundaries. Updates need one more idea. Once content is on screen a later update should not throw it away for a skeleton. In React a transition does that.

```js
function ListingPage({ filters, onFiltersChange }) {
  const [isPending, startTransition] = useTransition();
  return (
    <>
      <FilterBar onSelect={(next) => startTransition(() => onFiltersChange(next))} />
      <div aria-busy={isPending} style={{ opacity: isPending ? 0.6 : 1 }}>
        <Suspense fallback={<GridSkeleton cards={8} />}>
          <ProductGrid filters={filters} />
        </Suspense>
      </div>
    </>
  );
}
```

On the first load the grid suspends and the skeleton shows. When a filter changes inside a transition React keeps the old grid visible and sets `isPending` so the grid can dim. This works when the grid reads its data through Suspense.

Loading states need to work for people who cannot see them too.

- Set `aria-busy` on a region while it loads. Screen reader support for it varies so also announce the result.
- Hide decorative skeleton shapes from screen readers with `aria-hidden`.
- Announce the finished state in a polite live region such as 24 chappals found.
- Keep focus where it was. A loading state must never steal focus from the control the user just used.

---

## 6. A Real Story: The Chappal Grid That Would Not Sit Still

Kolhapur is famous for its handmade leather chappals. A marketplace there lets artisans from nearby villages sell straight to buyers across India. Most buyers browse the listing on phones and change filters for size and colour and price many times in one visit.

Founder Vishal Kadam kept getting the same complaint. The grid kept jumping and buyers kept opening the wrong chappal. Frontend developer Tejaswini Patil recorded a session on a mid range phone. Every filter change covered the grid with a full screen spinner. On fast responses the spinner blinked for a moment and vanished. Product photos had no sizes so the cards grew as photos landed and the whole grid slid down. The product page had six separate loading areas that popped in one after another.

> 💡 **Step by Step**
> 
> - She replaced the full screen spinner with a transition that kept the old grid on screen and dimmed it slightly.
> - A thin bar at the top of the grid showed that new results were on the way.
> - The first load used a skeleton grid measured from the real cards at 320 pixels high.
> - Every product photo got its width and height and a background in its dominant colour worked out at upload time.
> - Loading states waited 200 ms before showing and then stayed up for 400 ms or more.
> - The product page now revealed photos and title and price and sizes together. Delivery date used a fixed slot and reviews arrived with similar products.
> - The grid got aria-busy and a live region that announced how many chappals matched.

![Before the change a filter change hid the grid behind a full screen spinner that flickered on most changes. The layout shift score was about 0.3 with six pop ins on each product. After the change the old grid stayed dimmed with no flicker seen in testing. The layout shift score fell to about 0.02 with three planned reveals](../images/skeletons-placeholders-and-loading-states/story.png)

*The API was just as fast as before. The screen simply stopped jumping.*

Complaints about opening the wrong chappal mostly stopped. The response times of the API did not change at all. Buyers still said filters felt faster because the grid never vanished.

---

## 7. Time and Measure Loading States in Code

This demo has two parts. The first compares showing a loading state at once with the delay and hold policy for five response times. The second measures how far the page moves when real cards replace three kinds of placeholder.

The code needs Node.js 18 or newer and uses no packages.

```js
const DELAY_MS = 200;
const MIN_SHOW_MS = 400;
const FLASH_MS = 300;
const LOADS = [80, 150, 350, 900, 2500];

function showAtOnce(load) {
  return { indicator: [0, load], contentAt: load };
}

function delayThenHold(load) {
  if (load <= DELAY_MS) return { indicator: null, contentAt: load };
  const end = Math.max(load, DELAY_MS + MIN_SHOW_MS);
  return { indicator: [DELAY_MS, end], contentAt: end };
}

function describe(plan) {
  if (!plan.indicator) return "nothing shown".padEnd(30);
  const [from, to] = plan.indicator;
  const flash = to - from < FLASH_MS ? " flash" : "";
  return `${from} to ${to} ms${flash}`.padEnd(30);
}

console.log(`Part 1. When to show the loading state (delay ${DELAY_MS} ms and hold at least ${MIN_SHOW_MS} ms)`);
console.log("  load      show at once                  delay then hold               content at");
for (const load of LOADS) {
  const a = showAtOnce(load);
  const b = delayThenHold(load);
  console.log(`  ${String(load).padStart(4)} ms   ${describe(a)}${describe(b)}${a.contentAt} ms and ${b.contentAt} ms`);
}
const flashes = (fn) => LOADS.filter((l) => { const p = fn(l); return p.indicator && p.indicator[1] - p.indicator[0] < FLASH_MS; }).length;
console.log(`  flashes   show at once ${flashes(showAtOnce)} of ${LOADS.length}   delay then hold ${flashes(delayThenHold)} of ${LOADS.length}\n`);

const ROWS = 12;
const CARD_PX = 320;
const GAP_PX = 12;
const gridHeight = (cardPx) => ROWS * cardPx + (ROWS - 1) * GAP_PX;

const PLACEHOLDERS = [
  { name: "A 48 px spinner in place of the grid", height: 48, rowTop: null },
  { name: "Skeleton cards guessed at 280 px", height: gridHeight(280), rowTop: 280 + GAP_PX },
  { name: "Skeleton cards measured at 320 px", height: gridHeight(320), rowTop: 320 + GAP_PX },
];

console.log(`Part 2. What moves when ${ROWS * 2} real cards of ${CARD_PX} px replace the placeholder`);
for (const ph of PLACEHOLDERS) {
  const loadMoreShift = gridHeight(CARD_PX) - ph.height;
  const secondRow = ph.rowTop === null ? "did not exist yet" : `moves ${CARD_PX + GAP_PX - ph.rowTop} px`;
  console.log(`  ${ph.name.padEnd(38)} Load more button moves ${String(loadMoreShift).padStart(4)} px   second row ${secondRow}`);
}
```

Save the file as loading_states.mjs and run `node loading_states.mjs` in a terminal.

```plaintext
Part 1. When to show the loading state (delay 200 ms and hold at least 400 ms)
  load      show at once                  delay then hold               content at
    80 ms   0 to 80 ms flash              nothing shown                 80 ms and 80 ms
   150 ms   0 to 150 ms flash             nothing shown                 150 ms and 150 ms
   350 ms   0 to 350 ms                   200 to 600 ms                 350 ms and 600 ms
   900 ms   0 to 900 ms                   200 to 900 ms                 900 ms and 900 ms
  2500 ms   0 to 2500 ms                  200 to 2500 ms                2500 ms and 2500 ms
  flashes   show at once 2 of 5   delay then hold 0 of 5

Part 2. What moves when 24 real cards of 320 px replace the placeholder
  A 48 px spinner in place of the grid   Load more button moves 3924 px   second row did not exist yet
  Skeleton cards guessed at 280 px       Load more button moves  480 px   second row moves 40 px
  Skeleton cards measured at 320 px      Load more button moves    0 px   second row moves 0 px
```

Here is what each part of the code does.

1. **showAtOnce.** Shows the indicator from zero until the data lands.
2. **delayThenHold.** Shows nothing for fast loads. Otherwise it shows the indicator from 200 ms and holds it for the minimum time.
3. **describe.** Marks any indicator visible for under 300 ms as a flash.
4. **PLACEHOLDERS.** A spinner and two skeleton grids of different card heights.
5. **gridHeight.** Works out the height of twelve rows of cards with gaps between them.

Showing at once flashes for the 80 ms and 150 ms loads. The delay and hold policy never flashes but delivers the 350 ms load at 600 ms. In part two the spinner lets the Load more button jump 3924 px. Skeleton cards guessed 40 px too short still move the second row by 40 px. Cards measured from the real ones move nothing.

Try these changes yourself.

1. Set DELAY_MS to 0 and count the flashes.
2. Lower MIN_SHOW_MS to 200 and see when the 350 ms load arrives.
3. Give the guessed skeleton 330 px and see the shift go the other way.

---

## 8. Common Mistakes

These mistakes make a fast page feel slow and jumpy.

- Covering a whole page with a spinner for a small change.
- Showing a loader at once so fast responses flicker.
- Skeletons that do not match the size of the real content.
- Images and ad slots with no reserved space.
- Replacing content already on screen with a skeleton on every filter change.
- Shimmer animations that ignore reduced motion settings.

---

## 9. Interview Questions

These questions check whether you can design the waiting parts of a screen.

| Question | Short Answer |
|---|---|
| When is a skeleton better than a spinner? | When the layout is known. It shows the shape of the content and keeps the page from jumping. |
| Why delay a loading state? | Fast responses then show content directly and the loader never flashes. |
| Why keep a loader for a minimum time? | A loader that blinks in and out reads as a glitch. |
| How do you stop images from shifting the layout? | Give width and height or an aspect ratio and fill the box with a colour or blurred preview. |
| What should a filter change show? | The old results kept and dimmed with a small progress hint. |
| How does React keep old content during an update? | A transition keeps already revealed content instead of showing the fallback again. |
| How do loading states work for screen readers? | Mark the region busy and hide decorative shapes and announce the result in a live region. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Pick the loading state that fits the kind of wait.
- Skeletons for known layouts and spinners for small actions.
- Delay before showing a loader and hold it once shown.
- Every placeholder must match the size of its content.
- Keep old content on screen during updates.
- Respect reduced motion and tell screen readers what happened.

The next lesson **Choosing a Rendering Pattern per Page** brings this whole module together and picks a pattern for each page of a real product.
