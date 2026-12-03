# Perceived Performance

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/perceived-performance

Two checkouts can make the same server calls in the same time and still feel nothing alike. On one the tap does nothing and the screen goes white for a second. On the other the button reacts at once and the address shows before the payment options arrive. **Perceived performance** is how fast an app feels to the person holding the phone. It depends on what they see during each wait and not only on its length.

![Five questions a user asks during a wait. Each gets an answer on screen from a pressed state to a clear ending](../images/perceived-performance/overview.png)

*Every wait raises the same five questions. Answer each one on screen.*

This lesson separates measured speed from felt speed. It gives you a toolkit with when each tool helps and when it backfires. It covers honest progress bars and how to measure the moments that matter. A pickle store in Rajahmundry and a demo of three checkouts tie it together.

---

## 1. Understanding Perceived Performance

These words come up whenever a team talks about how fast a product feels.

- **Measured speed:** What a timer reports such as API time or LCP.
- **Perceived performance:** How fast the app feels to the person using it.
- **Feedback:** A visible sign that the app got an input such as a pressed button.
- **Useful content:** The first thing the user can read or act on. A skeleton does not count.
- **Determinate progress:** Progress against a known total such as 3 of 5 photos. A spinner is indeterminate.
- **User timing:** The browser API behind `performance.mark` and `performance.measure` for marking your own moments.

> 💡 **Think of It Like This**
> 
> Think about a barber shop on a Saturday evening. The barber looks up as you walk in and says you are third and it will take about twenty minutes. You flip through a magazine and watch him finish the man ahead. At the end he adds a quick head massage.
> 
> In another shop nobody looks up or says how many are ahead. You stare at the clock for the same twenty minutes and it feels like an hour.
> 
> **Looking up is instant feedback and twenty minutes is an honest estimate. The magazine and the man ahead are content and visible progress. The head massage is the good ending people remember.**

---

## 2. Measured Speed and Felt Speed

A stopwatch and a person measure different things. Usability research gives three rough limits for how a delay feels.

- **About 100 ms** feels instant and the user feels they caused the change.
- **About 1 s** is noticed but the flow of thought stays.
- **About 10 s** is the limit of attention. Past it people switch tabs unless they see progress.

Inside those limits people judge a wait by what they see. David Maister described these effects for queues in 1985.

- **Empty waits drag.** A white screen gives the eye no work. Content arriving in pieces keeps it busy.
- **Uncertain waits drag.** A spinner with no end makes people watch the clock. Step 2 of 3 lets them relax.
- **Unexplained waits drag.** Checking delivery to your pincode is easier to bear than a bare spinner.
- **The end shapes the memory.** People recall the worst and the last moments more than the average. A wait that ends in a jump or an error is remembered as slow.

![Four things that make a wait feel longer such as a blank screen next to four that make it feel shorter such as content arriving piece by piece](../images/perceived-performance/feel.png)

*Same clock time in both columns. Only the screen differs.*

---

## 3. What to Show for Each Wait

The expected wait decides what to show. Time it on a mid range phone and pick the row that fits.

| Expected Wait | What to Show | Example |
|---|---|---|
| Under 100 ms | Just the result | Opening a filter menu |
| 100 ms to 1 s | A pressed state and the old screen kept | Applying a coupon code |
| 1 to 3 s | A skeleton filled in part by part | Opening checkout on slow 4G |
| 3 to 10 s | Named steps or a real progress bar | The bank confirming a UPI payment |
| Over 10 s | Determinate progress and an estimate. Let the user leave | Uploading a 40 MB product video |

**Skeletons, Placeholders and Loading States** showed how long to delay a loader and how long to hold it.

A progress indicator makes a promise about time. Keep it.

- **Determinate when the total is known.** Bytes sent and files done and steps finished are real totals.
- **No stalls and no steps back.** A bar parked at 99% or one that drops from 80% to 40% feels broken. When the total can grow show named steps.
- **Honest estimates.** Work them out from the measured rate and round them to about 2 minutes.
- **No fake progress.** A bar on a timer with no link to the work is a lie. A creeping top bar is fine if it ends only when the work does.

![Four progress bar habits that break trust such as parking at 99% next to four that keep it such as moving with real bytes](../images/perceived-performance/progress.png)

*Keep the promise a progress bar makes.*

Studies found that a bar which speeds up near the end feels shorter. Use that to pace real progress and never to invent it.

---

## 4. The Toolkit

Each tool moves a moment the user cares about to an earlier point. Each one can also go wrong.

| Tool | Use It When | It Backfires When |
|---|---|---|
| Instant feedback | Every tap within one frame | Nothing follows the press for seconds |
| Optimistic UI | Success is near certain and easy to undo | It hides a failure |
| Matching loader | Picked from the expected wait | A skeleton unlike the content |
| Progressive content | Parts arrive at different times | Pieces pop in at random and push each other |
| Prefetch on intent | The next step is likely and cheap | It spends data on links nobody taps |
| Old screen kept | Moving between screens or changing a filter | Users tap stale buttons on it |
| View transitions | Screen changes inside one product | They run long or on every small change |
| Background work | The user can carry on during a save or upload | A failure stays hidden |

Three of these have lessons of their own.

- **Interaction to Next Paint Optimization** showed how to paint the pressed state within a frame.
- **Optimistic Updates and Rollback** covered changing the screen before the server answers and undoing it safely.
- **Route and Data Prefetching** chose triggers for hover and touch devices.

---

## 5. Progressive Content and Smooth Screen Changes

A screen that waits for its slowest part is as slow as that part. Show each part as its data lands and in the order the user needs it.

- **Reserve the space.** Give each part a slot of its final size as **Cumulative Layout Shift Fixes** showed.
- **Hold the old screen.** Leave the cart up with the pressed button until the checkout frame is ready. A blank page between screens reads as a crash.
- **Plan the reveals.** Group parts that land close together so the page fills in two or three steps.

The **View Transitions API** smooths the swap. The browser snapshots the old screen and runs your callback and then cross fades to the new one.

```js
function showScreen(change) {
  if (!document.startViewTransition) {
    change();
    return;
  }
  document.startViewTransition(() => change());
}

showScreen(() => renderCheckout(order));
```

```css
::view-transition-old(root),
::view-transition-new(root) {
  animation-duration: 180ms;
}

.order-summary {
  view-transition-name: order-summary;
}

@media (prefers-reduced-motion: reduce) {
  ::view-transition-group(*),
  ::view-transition-old(*),
  ::view-transition-new(*) {
    animation: none !important;
  }
}
```

The order summary sits on both screens. Its `view-transition-name` makes it slide into place while the rest fades. The feature check falls back to a plain swap. Multi page sites can opt in with `@view-transition { navigation: auto; }` in their CSS.

---

## 6. Doing Work in the Background

Many waits do not need the user. Start the work early and let them carry on.

- **Save in the background.** A changed address saves while the user moves on and a Saving label turns into Saved.
- **Upload while the form is filled.** A photo upload that starts when it is picked is often done before the review is typed.
- **Wait at the last step.** Submit waits for pending work and stops clearly if any of it failed.

```js
let photo = Promise.resolve(null);

photoInput.addEventListener("change", () => {
  photoStatus.textContent = "Uploading photo";
  photo = uploadPhoto(photoInput.files[0])
    .then((id) => {
      photoStatus.textContent = "Photo uploaded";
      return id;
    })
    .catch(() => {
      photoStatus.textContent = "Photo did not upload. Pick it again to retry";
      return null;
    });
});

reviewForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  postButton.disabled = true;
  postButton.textContent = "Posting review";
  const photoId = await photo;
  if (photoInput.files.length && !photoId) {
    postButton.disabled = false;
    postButton.textContent = "Post review";
    return;
  }
  await postReview({ text: reviewForm.review.value, photoId });
  postButton.textContent = "Posted";
});
```

Submit never posts a review that silently lost its photo.

---

## 7. Measuring How Fast It Feels

Load metrics catch part of the feeling. They cannot know when your own screen is ready to use.

- **Vitals.** LCP covers the main content and INP the answer to a tap and CLS the jumps. **Core Web Vitals** showed how to collect them.
- **User timing.** Mark when the user asked and when the screen became usable. Send the gap with your field data.
- **Rage taps and dead taps.** Three taps on one spot within a second or a tap that changes nothing. Both mean no visible answer.
- **People.** A one question survey or a few session recordings show how waits felt.

Here is a mark for the moment search results become usable.

```js
searchInput.addEventListener("keydown", (event) => {
  if (event.key !== "Enter") return;
  performance.mark("search:submit");
  runSearch(searchInput.value);
});

function onResultsRendered(count) {
  requestAnimationFrame(() => {
    performance.mark("search:usable");
    const m = performance.measure("search usable", "search:submit", "search:usable");
    navigator.sendBeacon("/rum/timing", JSON.stringify({
      name: m.name,
      ms: Math.round(m.duration),
      results: count,
    }));
    performance.clearMarks("search:submit");
  });
}
```

Call `onResultsRendered` once the results have working links. The frame callback puts the mark at the start of the frame that paints them. Measures also show in the DevTools Timings track.

![Five signals and what each one tells you from LCP and INP to your own marks and rage taps and surveys](../images/perceived-performance/signals.png)

*Vitals cover the page. Your marks cover your product.*

---

## 8. The Honesty Line

Perceived performance makes a fast app feel fast. It cannot make a slow app fast.

- **It does not replace real speed.** A skeleton over a 6 second API only dresses up the wait. Fix the call too.
- **Never hide errors behind an optimistic state.** A failed save shows next to what failed and keeps what the user typed.
- **Long animations feel slow.** Most screen changes need 150 to 250 ms. A half second slide on every tap makes the app drag.
- **Respect reduced motion.** Turn off slides and shimmer under `prefers-reduced-motion` as the CSS above does.

- **Honest Speed**: The press shows at once and parts appear as they land. A failure says what went wrong.
- **Fake Speed**: A green tick stays after the server said no. A bar fills on a timer and parks at 99%.

> **Golden Rule**
> 
> Make every wait visible and honest. Then make the wait itself shorter.

---

## 9. A Real Story: The Pickle Checkout That Went White

Rajahmundry sits on the Godavari in Andhra Pradesh. A small company there ships homemade mango and gongura leaf pickles to buyers across India who mostly shop on budget phones.

Founder Pavani Kanumuri saw many checkouts stop halfway and buyers tapping Pay twice. Frontend developer Yaswanth Pothula checked the server first. All four checkout calls finished within about 1.2 seconds.

The screen was the problem. Proceed to checkout showed white until every call returned. A new address brought a full page spinner and Pay went white again.

> 💡 **Step by Step**
> 
> - He added a checkout usable mark and counted repeated taps on Pay.
> - The Proceed button now looks pressed in the same frame and the cart stays until the checkout frame is ready.
> - Each part fills a slot of its final size as it lands with the address first.
> - A new address is selected at once and saves in the background. Pay waits for the save and a failure shows on the card with Retry.
> - Pay shows Placing your order and then named steps until the bank confirms.
> - A 180 ms view transition replaced the white flash.
> - The payment options call stayed the slowest so the backend team took it on.

![Before and after. The address moved from 2.9 s to 0.8 s and second taps on Pay fell from 1 in 9 orders to 1 in 60. Server time stayed the same](../images/perceived-performance/story.png)

*Same server work. The buyer saw it sooner.*

No server got faster that month. Buyers still called the new checkout quick.

---

## 10. Model Three Checkouts in JavaScript

This demo runs one checkout three ways on a fake clock with the same seven requests and server times. It needs Node.js 18 or newer and no packages.

```js
const FRAME = 16;

const SERVER = {
  code: 250,
  address: 400,
  summary: 500,
  delivery: 700,
  payments: 1200,
  saveAddress: 800,
  placeOrder: 900,
};

const USER = { readAddress: 600, pickPayment: 700 };

const PARTS = [
  ["address", "Home address card"],
  ["summary", "order summary with the total"],
  ["delivery", "delivery by Friday"],
  ["payments", "UPI and card options"],
];

const VERSIONS = [
  { name: "A. Blank screen then everything", wait: "blank", reveal: "all", save: "block" },
  { name: "B. Full screen spinner", wait: "spinner", reveal: "all", save: "spinner" },
  { name: "C. Progressive with instant feedback", wait: "pressed", reveal: "each", save: "background" },
];

function run(v) {
  const events = [];
  const requests = [];
  const see = (at, text, kind) => events.push({ at, text, kind });
  const call = (name, start) => {
    requests.push(SERVER[name]);
    return start + SERVER[name];
  };

  see(0, "tap Proceed to checkout", "tap");
  const codeAt = call("code", 0);
  const arrive = Object.fromEntries(PARTS.map(([key]) => [key, call(key, 0)]));

  if (v.wait === "blank") see(FRAME, "cart vanishes and the screen is blank", "blank");
  if (v.wait === "spinner") see(FRAME, "full screen spinner", "feedback");
  if (v.wait === "pressed") {
    see(FRAME, "button looks pressed and the cart stays", "feedback");
    see(codeAt + FRAME, "checkout frame with grey skeletons", "feedback");
  }

  const shown = {};
  if (v.reveal === "all") {
    const at = Math.max(codeAt, ...Object.values(arrive)) + FRAME;
    see(at, "all four parts appear together", "useful");
    for (const [key] of PARTS) shown[key] = at;
  } else {
    for (const [key, label] of PARTS) {
      shown[key] = Math.max(codeAt, arrive[key]) + FRAME;
      see(shown[key], label, "useful");
    }
  }

  const tapOffice = shown.address + USER.readAddress;
  see(tapOffice, "tap Deliver to Office", "tap");
  const savedAt = call("saveAddress", tapOffice);
  let freeAt;
  if (v.save === "block") {
    freeAt = savedAt + FRAME;
    see(freeAt, "Office address shows", "useful");
  } else if (v.save === "spinner") {
    see(tapOffice + FRAME, "spinner covers the page", "feedback");
    freeAt = savedAt + FRAME;
    see(freeAt, "Office address shows", "useful");
  } else {
    freeAt = tapOffice + FRAME;
    see(freeAt, "Office selected with a small Saving label", "useful");
    see(savedAt + FRAME, "Saving label turns to Saved", "useful");
  }

  const tapPay = Math.max(freeAt, shown.payments) + USER.pickPayment;
  see(tapPay, "tap Pay with UPI", "tap");
  if (v.wait === "blank") see(tapPay + FRAME, "screen goes blank again", "blank");
  if (v.wait === "spinner") see(tapPay + FRAME, "full screen spinner", "feedback");
  if (v.wait === "pressed") see(tapPay + FRAME, "Pay button shows Placing your order", "feedback");
  const orderStart = Math.max(tapPay, savedAt);
  const confirmedAt = call("placeOrder", orderStart) + FRAME;
  see(confirmedAt, "order confirmed screen", "useful");

  events.sort((a, b) => a.at - b.at);
  const after0 = events.filter((e) => e.at > 0);
  return {
    events,
    firstFeedback: after0.find((e) => e.kind === "feedback" || e.kind === "useful").at,
    firstUseful: after0.find((e) => e.kind === "useful").at,
    canAct: shown.address,
    saveWait: freeAt - tapOffice,
    confirmedAt,
    serverMs: requests.reduce((a, b) => a + b, 0),
  };
}

const ms = (n) => `${n} ms`.padStart(8);

console.log("Same requests and the same server times in every version");
console.log(Object.entries(SERVER).map(([k, t]) => `${k} ${t}`).join("  "));

const results = [];
for (const v of VERSIONS) {
  const r = run(v);
  results.push([v.name, r]);
  console.log(`\n${v.name}`);
  for (const e of r.events) console.log(`  ${ms(e.at)}  ${e.kind.padEnd(9)}${e.text}`);
  console.log(`  first feedback ${r.firstFeedback} ms, first useful content ${r.firstUseful} ms, can act ${r.canAct} ms`);
  console.log(`  server work ${r.serverMs} ms`);
}

const col = (s) => String(s).padStart(12);
console.log(`\n${"Version".padEnd(37)}${["feedback", "useful", "can act", "save wait", "confirmed"].map(col).join("")}`);
for (const [name, r] of results) {
  const cells = [r.firstFeedback, r.firstUseful, r.canAct, r.saveWait, r.confirmedAt].map((n) => col(`${n} ms`));
  console.log(`${name.padEnd(37)}${cells.join("")}`);
}
```

Save it as checkout_feel.mjs and run `node checkout_feel.mjs` in a terminal.

```plaintext
Same requests and the same server times in every version
code 250  address 400  summary 500  delivery 700  payments 1200  saveAddress 800  placeOrder 900

A. Blank screen then everything
      0 ms  tap      tap Proceed to checkout
     16 ms  blank    cart vanishes and the screen is blank
   1216 ms  useful   all four parts appear together
   1816 ms  tap      tap Deliver to Office
   2632 ms  useful   Office address shows
   3332 ms  tap      tap Pay with UPI
   3348 ms  blank    screen goes blank again
   4248 ms  useful   order confirmed screen
  first feedback 1216 ms, first useful content 1216 ms, can act 1216 ms
  server work 4750 ms

B. Full screen spinner
      0 ms  tap      tap Proceed to checkout
     16 ms  feedback full screen spinner
   1216 ms  useful   all four parts appear together
   1816 ms  tap      tap Deliver to Office
   1832 ms  feedback spinner covers the page
   2632 ms  useful   Office address shows
   3332 ms  tap      tap Pay with UPI
   3348 ms  feedback full screen spinner
   4248 ms  useful   order confirmed screen
  first feedback 16 ms, first useful content 1216 ms, can act 1216 ms
  server work 4750 ms

C. Progressive with instant feedback
      0 ms  tap      tap Proceed to checkout
     16 ms  feedback button looks pressed and the cart stays
    266 ms  feedback checkout frame with grey skeletons
    416 ms  useful   Home address card
    516 ms  useful   order summary with the total
    716 ms  useful   delivery by Friday
   1016 ms  tap      tap Deliver to Office
   1032 ms  useful   Office selected with a small Saving label
   1216 ms  useful   UPI and card options
   1832 ms  useful   Saving label turns to Saved
   1916 ms  tap      tap Pay with UPI
   1932 ms  feedback Pay button shows Placing your order
   2832 ms  useful   order confirmed screen
  first feedback 16 ms, first useful content 416 ms, can act 416 ms
  server work 4750 ms

Version                                  feedback      useful     can act   save wait   confirmed
A. Blank screen then everything           1216 ms     1216 ms     1216 ms      816 ms     4248 ms
B. Full screen spinner                      16 ms     1216 ms     1216 ms      816 ms     4248 ms
C. Progressive with instant feedback        16 ms      416 ms      416 ms       16 ms     2832 ms
```

Here is what each part does.

1. **SERVER.** Times for the code and four data calls and the save and the order.
2. **USER.** How long the buyer reads before changing the address and takes to pick UPI.
3. **VERSIONS.** What each version shows while waiting and how it saves.
4. **run.** Builds the visible timeline and sums the server time.

Server work is 4750 ms in all three. The spinner moves first feedback from 1216 ms to 16 ms and nothing more. Version C also shows the address at 416 ms and blocks the buyer for one frame after the Office tap. Its order lands at 2832 ms because the buyer's reading now overlaps the server work.

Try these changes yourself.

1. Set payments to 3000 and see that only version C still shows the address early.
2. Change save to block in version C and watch the confirmation slip.
3. Lower pickPayment to 300 and see the order wait for the background save.

---

## 11. Common Mistakes

These make a fast app feel slow or a slow app look dishonest.

- A full screen spinner for a change to one card.
- A blank page between two screens.
- Waiting for the slowest call before showing anything.
- A success tick that stays after the server said no.
- A progress bar on a timer that parks at 99%.
- Measuring load metrics but never your own usable moment.

---

## 12. Interview Questions

These check that you can make a screen feel fast without lying.

| Question | Short Answer |
|---|---|
| What is perceived performance? | How fast an app feels. It depends on what the user sees during each wait. |
| What are the human time limits? | About 100 ms feels instant and 1 s keeps the flow of thought. About 10 s is the limit of attention. |
| How do you pick a loading indicator? | By expected wait. A pressed state under a second and a skeleton for a few seconds and real progress beyond that. |
| How do you make a checkout feel faster without server work? | Instant press and the old screen held. Parts shown as they land and background saves. |
| How do you measure when a screen is usable? | User timing marks at the tap and the usable moment sent with field data. |
| What do rage taps tell you? | The user saw no answer. Feedback is missing or late. |
| When does it turn dishonest? | When it hides errors or fakes progress or replaces real speed work. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Felt speed depends on what users see during a wait.
- Roughly 100 ms is instant and 1 s keeps the flow and 10 s ends attention.
- Empty and uncertain and unexplained waits drag and the end shapes the memory.
- Answer every tap within a frame and show parts as they land.
- Hold the old screen and keep transitions short with reduced motion respected.
- Save and upload in the background and wait only at the last step.
- Measure usable moments with user timing and never fake progress.

The next lesson **Performance Budgets** sets hard limits so the real numbers stay fast as the app grows.
