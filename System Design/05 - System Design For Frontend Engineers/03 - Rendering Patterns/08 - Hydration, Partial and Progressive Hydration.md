# Hydration, Partial and Progressive Hydration

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/hydration-partial-and-progressive-hydration

Server rendering and static generation both send HTML that looks finished. The text is there and the photos load and the buttons are drawn. None of those buttons work yet. The browser still has to download the JavaScript and run the components over that HTML so it can attach event listeners. That step is called **hydration**. Done for the whole page at once it can keep the main thread busy for seconds on a budget phone. **Progressive hydration** spreads the work out in order of need. **Partial hydration** skips the parts that never respond to the user.

![Server HTML arrives and is painted. The JavaScript bundle downloads. Components run over the existing DOM and event listeners are attached. Then taps and typing start working](../images/hydration-partial-and-progressive-hydration/overview.png)

*The page is visible at the first step. It only becomes usable at the last.*

This lesson explains what hydration does and why it costs so much. It compares full and progressive and partial hydration and the triggers that decide when each part wakes up. You will read how a snack brand in Kozhikode made its Add to cart button work three seconds sooner. A demo then times all three strategies on the same product page.

---

## 1. Understanding Hydration

These terms come up whenever a team talks about making server HTML interactive.

- **Hydration:** Running components in the browser over HTML that the server already rendered. The framework reuses the existing DOM nodes and attaches event listeners to them.
- **Full hydration:** Hydrating the whole page as one app in one pass as soon as the bundle arrives.
- **Progressive hydration:** Hydrating parts of the page one after another in order of need instead of all at once.
- **Partial hydration:** Hydrating only the parts that are interactive. The rest stays plain HTML and ships no JavaScript.
- **Hydration trigger:** The moment a part starts to hydrate. Common triggers are page load and idle time and scrolling into view and the first interaction.
- **The gap:** The time between seeing the content and being able to use it.

> 💡 **Think of It Like This**
> 
> Think about a big book fair. By the time the gates open every stall has its books laid out on tables. Visitors walk in and start browsing at once. Reading the back cover needs nobody's help. To buy a book though someone with a billing machine must be sitting at that stall.
> 
> Now imagine an organiser who keeps every billing desk closed until staff for all two hundred stalls have arrived and logged in. People stand at empty desks holding books. A smarter organiser opens the busy stalls near the gate first and the rest as staff arrive. The poster wall and the map board at the entrance never need staff at all.
> 
> **The books on the tables are the server HTML that people can read at once. Staff at a billing desk are hydration for one part of the page. Waiting for every desk is full hydration. Opening desks in order of need is progressive hydration. Leaving the poster wall without staff for good is partial hydration.**

---

## 2. What Hydration Actually Does

Hydration looks like a small step after the real rendering. It is not small. Here is what the browser does.

1. **Download the code.** Every component that rendered on the server must be in the bundle. That includes components that only print text.
2. **Run the code.** The engine parses and compiles the bundle and the framework starts.
3. **Render again in memory.** Each component runs with the same data the server used. That data usually travels twice. Once as HTML and once as JSON in the page.
4. **Match the DOM.** The framework walks the existing nodes and claims each one instead of creating a new node.
5. **Attach listeners and start effects.** Click handlers and input handlers are wired up and effects run.

Steps two to five usually run on the main thread as one long task. While it runs the page cannot respond to input. The buyer sees a finished page and nothing tells them it is not ready.

![The HTML is painted at 0.6 s and the page looks ready. While the bundle downloads Add to cart does nothing. While hydration runs taps wait. Hydration finishes at 2.5 s and every button finally works](../images/hydration-partial-and-progressive-hydration/gap.png)

*Looking ready and being ready are two different moments.*

Some things work before hydration because the browser handles them itself. A plain link still opens its page and a form with an action still submits. A button that depends on a JavaScript click handler does nothing until its part has hydrated.

---

## 3. Full and Progressive and Partial

The three strategies differ in which parts hydrate and when.

![With full hydration the buy box and reviews and pincode checker and the description all hydrate at load. With progressive hydration the buy box hydrates at load and reviews when scrolled near and the pincode checker on first focus and the description when the page is idle. Partial hydration does the same but never hydrates the description and recipes](../images/hydration-partial-and-progressive-hydration/strategies.png)

*Progressive decides when. Partial decides whether.*

| Strategy | What Hydrates | When | JavaScript Shipped |
|---|---|---|---|
| Full | The whole page as one app | As soon as the bundle arrives | Everything that rendered |
| Progressive | Every part in the end | In order of need such as load then idle then visible | Everything but split into chunks |
| Partial | Only interactive parts | Usually on their own triggers | Only the code for interactive parts |

The two ideas combine well. Most real setups first decide which parts need JavaScript at all. Then they decide when each of those parts should wake up.

- **Progressive Hydration**: Keeps the first task short so the key button works sooner. Total work stays the same because every part still hydrates in the end.
- **Partial Hydration**: Cuts the total work because static parts never download or run any code. It needs the page split into clear interactive pieces.

> **Golden Rule**
> 
> Hydrate what the user can touch in the order they are likely to touch it. Leave everything else as plain HTML.

---

## 4. Hydration Triggers

A trigger decides when one part of the page wakes up. These five cover most needs.

| Trigger | Fires When | Good For |
|---|---|---|
| Load | Right after the page loads | The buy button and the main menu |
| Idle | The main thread has nothing urgent to do | A chat button or a newsletter form |
| Visible | The part scrolls near the viewport | Reviews and carousels lower on the page |
| Interaction | The user first focuses or hovers or taps the part | A pincode checker or a share menu |
| Media query | A CSS media query matches | A menu that exists only on small screens |

You can build this yourself with React by giving each interactive part its own root. Here the reviews hydrate only when they come within 200 pixels of the screen.

```js
import { hydrateRoot } from "react-dom/client";

const box = document.getElementById("reviews");
const props = JSON.parse(document.getElementById("reviews-props").textContent);

const watcher = new IntersectionObserver(async ([entry]) => {
  if (!entry.isIntersecting) return;
  watcher.disconnect();
  const { default: Reviews } = await import("./Reviews.js");
  hydrateRoot(box, <Reviews {...props} />);
}, { rootMargin: "200px" });

watcher.observe(box);
```

Some frameworks build the triggers in. Astro uses directives on each component and a component with no directive is sent as HTML with no JavaScript at all. Vue 3.5 added the same kinds of triggers for async components with helpers such as `hydrateOnVisible` and `hydrateOnIdle`.

```html
<BuyBox client:load product={product} />
<Gallery client:load images={product.images} />
<Reviews client:visible productId={product.id} />
<PincodeCheck client:idle />
<Description text={product.description} />
```

React 18 added selective hydration for apps split into Suspense boundaries. Each boundary can hydrate on its own. If the user interacts with a boundary that is still waiting React hydrates that one ahead of the others. Islands architecture builds a whole site around partial hydration and gets its own lesson later in this module.

---

## 5. A Real Story: The Halwa Page That Ignored Add to Cart

Kozhikode on the Malabar coast is famous for its halwa and banana chips. A family snack brand there sells both online to customers across India. Most buyers arrive on budget phones from Instagram and WhatsApp links.

Each product page was rendered on the server with React and hydrated as one app. It was a big page. It had a photo gallery and the buy box and a pincode delivery checker and a long description and ingredients and three recipes and forty reviews. All of it shipped about 420 KB of JavaScript. On a budget phone the page looked ready in under a second. Add to cart worked only after about four and a half seconds. Buyers tapped and nothing happened. Some tapped again and some left.

Founder Rashid Koya asked frontend developer Fathima Sherin to fix it without giving up server rendering.

> 💡 **Step by Step**
> 
> - She listed what a buyer could actually touch. The cart count in the header and the buy box and the gallery and the reviews and the pincode checker made five widgets.
> - She gave each widget its own root and its own code chunk with its props in a small JSON script next to it.
> - She hydrated the header and the buy box and the gallery on load. Reviews hydrated when scrolled near and the pincode checker on its first focus.
> - She left the description and ingredients and recipes and footer as plain HTML that never hydrates.
> - She put the header count and the buy box on one small shared store so adding a box of halwa updated the count.
> - She wrapped the pincode field in a real form that posts to the server so it worked even before its widget woke up.

![JavaScript at load fell from about 420 KB to about 90 KB. Hydration went from the whole page in one go to five widgets on their own triggers. The description and recipes were never hydrated. Add to cart worked after about 1.5 s on a budget phone instead of about 4.5 s](../images/hydration-partial-and-progressive-hydration/story.png)

*Same server HTML. Far less JavaScript before the first tap.*

Taps on Add to cart now worked almost as soon as the page appeared. The recipe section stayed exactly as it looked before because it was never anything more than HTML.

---

## 6. Time the Three Strategies in Code

This demo models a smaller version of that product page on a budget phone. Each part has a code size and a hydration cost. The buyer taps Add to cart two seconds after opening the page. It runs full hydration and progressive hydration and partial hydration with the same numbers.

The code needs Node.js 18 or newer and uses no packages.

```js
const PHONE = { rttMs: 150, kbPerMs: 0.19, runMsPerKb: 1.5 };
const HTML_PAINTED = 600;
const TAP_AT = 2000;

const PARTS = [
  { name: "runtime", kb: 45, hydrateMs: 0, interactive: true, when: "load" },
  { name: "header", kb: 8, hydrateMs: 20, interactive: true, when: "load" },
  { name: "buy box", kb: 15, hydrateMs: 40, interactive: true, when: "load" },
  { name: "gallery", kb: 30, hydrateMs: 60, interactive: true, when: "load" },
  { name: "description", kb: 10, hydrateMs: 150, interactive: false, when: "idle" },
  { name: "recipes", kb: 12, hydrateMs: 90, interactive: false, when: "idle" },
  { name: "footer", kb: 6, hydrateMs: 30, interactive: false, when: "idle" },
  { name: "reviews", kb: 25, hydrateMs: 200, interactive: true, when: 6000 },
  { name: "pincode check", kb: 12, hydrateMs: 20, interactive: true, when: 9000 },
];

const sum = (list, key) => list.reduce((n, p) => n + p[key], 0);

function chunksFor(strategy) {
  if (strategy === "full") return [{ label: "whole page", parts: PARTS, when: "load" }];
  const groups = [];
  for (const part of PARTS) {
    if (strategy === "partial" && !part.interactive) continue;
    const group = groups.find((g) => g.when === part.when);
    if (group) group.parts.push(part);
    else groups.push({ when: part.when, parts: [part] });
  }
  return groups.map((g) => ({ ...g, label: g.parts.map((p) => p.name).join(" + ") }));
}

function run(title, strategy) {
  let t = HTML_PAINTED;
  let buyBoxReady = null;
  let longest = 0;
  let kb = 0;
  let cpu = 0;
  const tasks = [];
  console.log(title);
  for (const chunk of chunksFor(strategy)) {
    const start = typeof chunk.when === "number" ? Math.max(chunk.when, t) : t;
    const size = sum(chunk.parts, "kb");
    const downloaded = Math.round(start + PHONE.rttMs + size / PHONE.kbPerMs);
    const task = Math.round(size * PHONE.runMsPerKb + sum(chunk.parts, "hydrateMs"));
    t = downloaded + task;
    tasks.push([downloaded, t]);
    kb += size;
    cpu += task;
    longest = Math.max(longest, task);
    if (chunk.parts.some((p) => p.name === "buy box")) buyBoxReady = t;
    const trigger = typeof chunk.when === "number" ? `at ${chunk.when} ms` : chunk.when;
    console.log(`   ${trigger.padEnd(11)} ${chunk.label.padEnd(36)} ${String(size).padStart(4)} KB  ready at ${String(t).padStart(5)} ms  task ${task} ms`);
  }
  const skipped = PARTS.filter((p) => !chunksFor(strategy).some((c) => c.parts.includes(p))).map((p) => p.name);
  if (skipped.length) console.log(`   never       ${skipped.join(" + ")} stay plain HTML`);
  const blocking = tasks.find(([from, to]) => from <= TAP_AT && TAP_AT < to);
  const outcome = buyBoxReady > TAP_AT ? "does nothing" : blocking ? `waits ${blocking[1] - TAP_AT} ms behind a hydration task and then adds the item` : "adds the item at once";
  console.log(`   buy box works at ${buyBoxReady} ms so the tap at ${TAP_AT} ms ${outcome}`);
  console.log(`   JavaScript ${kb} KB  hydration work ${cpu} ms  longest task ${longest} ms\n`);
}

console.log(`Product page on a budget phone. HTML painted at ${HTML_PAINTED} ms. The buyer taps Add to cart at ${TAP_AT} ms\n`);
run("A. Full hydration of the whole page in one go", "full");
run("B. Progressive hydration with every part hydrated in order of need", "progressive");
run("C. Partial and progressive with static parts never hydrated", "partial");
```

Save the file as hydration_timeline.mjs and run `node hydration_timeline.mjs` in a terminal.

```plaintext
Product page on a budget phone. HTML painted at 600 ms. The buyer taps Add to cart at 2000 ms

A. Full hydration of the whole page in one go
   load        whole page                            163 KB  ready at  2463 ms  task 855 ms
   buy box works at 2463 ms so the tap at 2000 ms does nothing
   JavaScript 163 KB  hydration work 855 ms  longest task 855 ms

B. Progressive hydration with every part hydrated in order of need
   load        runtime + header + buy box + gallery   98 KB  ready at  1533 ms  task 267 ms
   idle        description + recipes + footer         28 KB  ready at  2142 ms  task 312 ms
   at 6000 ms  reviews                                25 KB  ready at  6520 ms  task 238 ms
   at 9000 ms  pincode check                          12 KB  ready at  9251 ms  task 38 ms
   buy box works at 1533 ms so the tap at 2000 ms waits 142 ms behind a hydration task and then adds the item
   JavaScript 163 KB  hydration work 855 ms  longest task 312 ms

C. Partial and progressive with static parts never hydrated
   load        runtime + header + buy box + gallery   98 KB  ready at  1533 ms  task 267 ms
   at 6000 ms  reviews                                25 KB  ready at  6520 ms  task 238 ms
   at 9000 ms  pincode check                          12 KB  ready at  9251 ms  task 38 ms
   never       description + recipes + footer stay plain HTML
   buy box works at 1533 ms so the tap at 2000 ms adds the item at once
   JavaScript 135 KB  hydration work 543 ms  longest task 267 ms
```

Here is what each part of the code does.

1. **PHONE.** Round trip time and download speed and the cost of running each KB of JavaScript.
2. **PARTS.** Each part of the page with its size and hydration cost and whether it is interactive and when it should wake up.
3. **chunksFor.** Groups parts into one chunk for full hydration or into one chunk per trigger. Partial hydration drops the parts that are not interactive.
4. **run.** Downloads and runs each chunk in order and records the long tasks. It then checks what happened to the tap.

Full hydration makes the tap do nothing because the buy box is not ready until 2463 ms. Progressive hydration has the buy box ready at 1533 ms. Look closely though. The tap still waits 142 ms because it lands in the middle of the idle chunk that hydrates text nobody can click. Partial hydration skips that chunk and the tap works at once. It also ships 28 KB less and does about a third less main thread work.

Try these changes yourself.

1. Move the tap to 1400 ms and see which strategies can handle it.
2. Mark the description as interactive and watch partial hydration lose its advantage.
3. Halve runMsPerKb for a fast phone and compare the size of the gap in all three runs.

---

## 7. Common Mistakes

These mistakes keep pages looking ready long before they are.

- Hydrating long text sections that have no buttons or inputs.
- Putting the most important button in a part that hydrates late.
- Running idle hydration in a single big task that blocks the next tap.
- Splitting the page into dozens of tiny roots that each fetch their own chunk.
- Forgetting that separately hydrated widgets need a shared store to talk to each other.
- Building forms that only work through JavaScript when a plain form would also work.

---

## 8. Interview Questions

These questions check whether you understand hydration and how to make it cheaper.

| Question | Short Answer |
|---|---|
| What is hydration? | Running components in the browser over server HTML to reuse its nodes and attach event listeners. |
| Why can a server rendered page look ready but not respond? | The bundle is still downloading or hydration is running as a long task on the main thread. |
| What is the difference between progressive and partial hydration? | Progressive changes when parts hydrate. Partial changes whether a part hydrates at all. |
| Which hydration triggers are common? | Load and idle and visible and first interaction and a media query. |
| What still works before hydration? | Plain links and forms because the browser handles them without JavaScript. |
| How would you speed up Add to cart on a long product page? | Hydrate the buy box first and lazily hydrate the rest and never hydrate static text. |
| What problem appears when widgets hydrate separately? | They no longer share one component tree so they need a shared store for state such as the cart count. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Hydration attaches behaviour to server HTML by running the components again.
- Full hydration runs everything at once and can block the main thread for seconds.
- Progressive hydration spreads the work out in order of need.
- Partial hydration never ships code for static parts.
- Triggers include load and idle and visible and interaction.
- Hydrate the button that matters most first and keep each task short.

The next lesson **Hydration Mismatch and How to Avoid It** covers what goes wrong when the HTML from the server does not match what the browser renders.
