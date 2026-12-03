# Rendering Above the Fold First

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/rendering-above-the-fold-first

When a page opens the user sees one screen of it. Everything below waits for a scroll that may come in five seconds or never. Yet many pages treat every section the same way. They fetch every image and run every widget and render every row at once. The first screen then competes with fifty things the user cannot see yet. **Rendering above the fold first** means giving that first screen its HTML and styles and images and code ahead of everything below it. The rest of the page waits its turn.

![A shop home page with the header and the hero banner and the first two bestseller cards above the fold. These render and load first. Below the fold the reviews carousel and the recipe video and Instagram feed and the store map and footer wait for a scroll](../images/rendering-above-the-fold-first/overview.png)

*Above the fold gets everything first. Below the fold waits for the user to come closer.*

This lesson explains what the fold is and how to find it on real devices. It shows why every download and every script competes with the first screen and which tools move the first screen to the front. You will read how a namkeen brand in Bikaner got its Diwali banner on screen three seconds sooner. A demo then models the same page loading in two ways.

---

## 1. Understanding Above the Fold

These words come up whenever a team talks about the first screen.

- **The fold:** The bottom edge of the screen when the page first opens. The word comes from newspapers where only the top half of a folded paper shows on the stand.
- **Above the fold:** Everything visible on the first screen without scrolling.
- **Below the fold:** Everything the user reaches only by scrolling.
- **Viewport:** The visible area of the page in CSS pixels. It changes with the device and its orientation.
- **Fetch priority:** A hint that tells the browser one resource matters more than others of its kind.
- **Lazy loading:** Waiting to fetch an image or code until the user gets close to it.
- **Content visibility:** A CSS property that lets the browser skip rendering work for sections that are far off screen.

> 💡 **Think of It Like This**
> 
> Think about a saree shop in the main market on a festival morning. The owner lifts the shutter at nine. The first thing he does is dress the mannequins in the front window and stack the best pieces on the front counter. That is what people walking past see. The godown at the back is still full of unopened bundles and nobody minds.
> 
> If he started by sorting the godown the window would stay bare for an hour. Passers by would think the shop was closed. He sorts the back shelves later between customers.
> 
> **The front window is the first screen. Dressing it first is rendering above the fold first. The godown is everything below the fold. Sorting it between customers is lazy loading and deferred rendering.**

---

## 2. Finding the Fold

There is no single fold. It moves with the device and the browser chrome and the orientation.

Start from your analytics. Many Android phones report a viewport between 360 and 412 CSS pixels wide. Pick the smallest common size among your own visitors and list what fits on that first screen. That list is your above the fold content. It is usually short. A header and a hero and the first row of a list is typical.

![If an element is on the first screen of a common phone put it early in the server HTML and load its image at high priority and ship its code with the page. If not lazy load its images and skip its rendering until it comes near and load its code when the user gets close](../images/rendering-above-the-fold-first/decide.png)

*One question decides how each part of the page is treated.*

Check the list again for each layout. A section that sits below the fold on a phone may sit above it on a laptop. Plan for the device most of your visitors use and make sure the others are not hurt.

---

## 3. Everything Competes for the Same Pipe

A phone has one network connection and one main thread. Whatever the page starts early shares both with the first screen.

- **Bandwidth.** Thirty images that start together each get a thin slice of a slow connection. The hero finishes late even though it was requested early.
- **Main thread.** Hydrating fourteen sections at once keeps the main thread busy. The Order button on the first screen waits behind a carousel nobody has seen.
- **Server time.** A server that waits for review data before it sends any HTML delays the hero too.

![When everything starts at once about 30 downloads share the network and the hero gets a thin slice so the first screen is done at about 6.2 s. When the fold goes first six downloads share it and the hero gets a large slice so the first screen is done at about 1.5 s](../images/rendering-above-the-fold-first/share.png)

*Starting less at once makes the important things finish sooner.*

---

## 4. Tools That Put the First Screen in Front

Each of these tools either moves first screen work earlier or pushes other work later.

| Tool | What It Does | Use It For |
|---|---|---|
| HTML order | Content early in the HTML is parsed and painted early | Header and hero and first row |
| Streaming the shell | Sends the top of the page while slow data is still loading | Pages with slow sections lower down |
| fetchpriority high | Raises one image above its peers | The hero image only |
| loading lazy | Waits to fetch images until they come near | Every image below the fold |
| content visibility auto | Skips layout and paint for far sections | Long sections well below the fold |
| Loading code on approach | Imports a widget's code when it nears the screen | Carousels and maps and embeds |
| Facades | Shows a light preview until the user taps | Video players and social embeds |

Here is what the page looks like with the first three tools in place. Images below the fold also get their width and height so the layout does not jump.

```html
<section class="hero">
  <img src="/img/gift-box-412.webp" width="412" height="300"
       fetchpriority="high" alt="Diwali gift box with bhujia and sweets">
  <a class="order" href="/gift-box">Order now</a>
</section>

<section class="bestsellers">...</section>

<section class="below-fold reviews">
  <img src="/img/review-1.webp" loading="lazy" width="80" height="80" alt="">
</section>

<style>
  .below-fold { content-visibility: auto; contain-intrinsic-size: auto 600px; }
</style>
```

The `contain-intrinsic-size` value gives a skipped section a stand in height so the scrollbar stays steady. Browsers that do not support `content-visibility` simply render the section as usual. Widget code can wait for the user in the same spirit.

```js
const mapSlot = document.querySelector("#store-map");
const watcher = new IntersectionObserver(async ([entry]) => {
  if (!entry.isIntersecting) return;
  watcher.disconnect();
  const { mountStoreMap } = await import("./store-map.js");
  mountStoreMap(mapSlot);
}, { rootMargin: "400px" });
watcher.observe(mapSlot);
```

> **Golden Rule**
> 
> Never lazy load anything on the first screen. A lazy image has to wait for layout before the browser even asks for it.

- **Above the Fold**: In the server HTML early. Images eager with the hero at high priority. Code shipped with the page so buttons work fast.
- **Below the Fold**: Images lazy. Rendering skipped until near. Widget code and heavy embeds loaded when the user comes close or taps.

Two later lessons go deeper into this area. Critical CSS covers inlining the styles for the first screen and Largest Contentful Paint covers the main metric for it.

---

## 5. A Real Story: The Diwali Banner That Arrived Last

Bikaner is famous for its bhujia and namkeen. A family brand there sells snacks and festive gift boxes online. Diwali brings a large share of its yearly orders and most of them come from phones.

The home page had a header and a hero banner for the gift box offer and a row of bestsellers. Below them sat twelve more sections. There were reviews and a recipe video and an Instagram feed and a store map and a long product grid. Founder Gopal Rathi kept hearing that the banner showed up last. Frontend developer Megha Daga opened the page on a mid range phone with a throttled network. The hero appeared at about 4.5 s and the Order button responded only at about 5 s.

The filmstrip told the story. An image plugin had added lazy loading to every image including the hero. Forty product photos and the Instagram script and the map script all started together and split the network. The server also waited for the reviews service before it sent any HTML at all.

> 💡 **Step by Step**
> 
> - Megha checked analytics and wrote down what fit on a 360 pixel wide screen. It was the header and the hero and two bestseller cards.
> - She removed lazy loading from the hero and gave it high fetch priority and a size made for phones.
> - The server stopped waiting for reviews. It sent the first screen at once and the reviews arrived later from the browser.
> - Every image below the fold became lazy with its width and height given.
> - Long sections got content visibility auto with a stand in height.
> - The Instagram feed and the store map became static previews that load the real widget on tap.
> - Carousel code loaded only when its section came within 400 pixels of the screen.

![Before the change the hero banner showed at about 4.5 s and the Order button responded at about 5 s with about 3 MB used before the first scroll because a plugin lazy loaded the hero. After the change the hero showed at about 1.6 s and the button at about 2 s with about 600 KB used and an eager hero at high priority](../images/rendering-above-the-fold-first/story.png)

*Same page and same sections. Only the order of work changed.*

Orders from phones during Diwali week went up compared with the year before. Gopal knew prices and stock had changed too so he never put a number on how much came from speed. The team did keep the fold list in its review checklist for every new section.

---

## 6. Model Both Loads in Code

This demo models the Bikaner home page on a slow connection. Every open download gets an equal share of the network. It loads the page once with everything at once and once with the fold first.

The code needs Node.js 18 or newer and uses no packages.

```js
const KB_PER_MS = 0.2;
const FIRST_SCROLL_MS = 6000;

const ABOVE = [
  { name: "styles", kb: 40 },
  { name: "font", kb: 30 },
  { name: "hero image", kb: 120 },
  { name: "bestseller 1", kb: 25 },
  { name: "bestseller 2", kb: 25 },
  { name: "header and button code", kb: 60 },
];

const BELOW = [
  ...Array.from({ length: 18 }, (_, i) => ({ name: `product ${i + 3}`, kb: 25 })),
  { name: "reviews carousel code", kb: 90 },
  { name: "recipe video poster", kb: 80 },
  { name: "instagram embed", kb: 400 },
  { name: "store map", kb: 300 },
];

function simulate(items) {
  const left = new Map(items.map((it) => [it.name, it.kb]));
  const done = new Map();
  let loadedBeforeScroll = 0;
  for (let t = 0; t < 30000 && done.size < items.filter((it) => it.start !== null).length; t++) {
    const startedAt = (it) => (typeof it.start === "number" ? it.start : done.has(it.start) ? done.get(it.start) : Infinity);
    const active = items.filter((it) => it.start !== null && !done.has(it.name) && startedAt(it) <= t);
    if (!active.length) continue;
    const share = KB_PER_MS / active.length;
    for (const it of active) {
      const rest = left.get(it.name) - share;
      left.set(it.name, rest);
      if (t < FIRST_SCROLL_MS) loadedBeforeScroll += share;
      if (rest <= 0) done.set(it.name, t + 1);
    }
  }
  return { done, loadedBeforeScroll: Math.round(loadedBeforeScroll) };
}

function report(label, items) {
  const { done, loadedBeforeScroll } = simulate(items);
  const firstScreen = Math.max(...ABOVE.map((it) => done.get(it.name)));
  console.log(label);
  console.log(`  styles ready             ${String(done.get("styles")).padStart(5)} ms`);
  console.log(`  hero image shown         ${String(done.get("hero image")).padStart(5)} ms`);
  console.log(`  whole first screen done  ${String(firstScreen).padStart(5)} ms`);
  console.log(`  Order button works       ${String(done.get("header and button code")).padStart(5)} ms`);
  console.log(`  data before first scroll ${String(loadedBeforeScroll).padStart(5)} KB\n`);
}

const everythingAtOnce = [
  ...ABOVE.map((it) => ({ ...it, start: it.name === "hero image" ? "styles" : 0 })),
  ...BELOW.map((it) => ({ ...it, start: 0 })),
];

const foldFirst = [
  ...ABOVE.map((it) => ({ ...it, start: 0 })),
  ...BELOW.map((it) => {
    if (it.name === "instagram embed" || it.name === "store map") return { ...it, start: null };
    if (it.name.startsWith("product")) return { ...it, start: FIRST_SCROLL_MS };
    return { ...it, start: "hero image" };
  }),
];

const total = (list) => list.reduce((n, it) => n + it.kb, 0);
console.log(`First screen needs ${total(ABOVE)} KB. The rest of the page adds ${total(BELOW)} KB.`);
console.log(`Network gives ${KB_PER_MS * 1000} KB a second shared equally by every open download.\n`);
report("A. Everything starts at once and the hero is lazy loaded", everythingAtOnce);
report("B. Above the fold first and the rest waits", foldFirst);
```

Save the file as fold_first.mjs and run `node fold_first.mjs` in a terminal.

```plaintext
First screen needs 300 KB. The rest of the page adds 1320 KB.
Network gives 200 KB a second shared equally by every open download.

A. Everything starts at once and the hero is lazy loaded
  styles ready              3851 ms
  hero image shown          6201 ms
  whole first screen done   6201 ms
  Order button works        4451 ms
  data before first scroll  1200 KB

B. Above the fold first and the rest waits
  styles ready              1000 ms
  hero image shown          1501 ms
  whole first screen done   1501 ms
  Order button works        1201 ms
  data before first scroll   470 KB
```

Here is what each part of the code does.

1. **ABOVE and BELOW.** The resources of the first screen and of the rest of the page with their sizes in KB.
2. **simulate.** Steps through time one millisecond at a time and shares the network equally among open downloads.
3. **everythingAtOnce.** Starts every resource at zero except the hero which waits for styles because it is lazy.
4. **foldFirst.** Starts only the first screen. Code below the fold waits for the hero. Product photos wait for the first scroll and the embeds wait for a tap.

Everything at once shows the hero at 6201 ms and spends 1200 KB before the first scroll. Fold first shows it at 1501 ms which is simply the 300 KB of the first screen at full speed. It spends only 470 KB until that first scroll. Real browsers give different priorities to scripts and styles and images so the gap is smaller in practice. The shape stays the same.

Try these changes yourself.

1. Remove the lazy start from the hero in everythingAtOnce and see how much that alone helps.
2. Double KB_PER_MS to model a good 4G signal.
3. Move the store map into ABOVE and watch the first screen slow down.

---

## 7. Common Mistakes

These mistakes push the first screen to the back of the queue.

- Lazy loading the hero image or any image on the first screen.
- Setting high fetch priority on many images so none of them stands out.
- Making the server wait for data that only a lower section needs.
- Hydrating every section at once on page load.
- Loading social embeds and maps before the user asks for them.
- Deciding the fold from a laptop screen when most visitors use phones.

---

## 8. Interview Questions

These questions check whether you can plan the first screen of a page.

| Question | Short Answer |
|---|---|
| What does above the fold mean? | Everything visible on the first screen before the user scrolls. |
| How do you decide where the fold is? | Use analytics to find the smallest common viewport and list what fits on it. |
| Why is a lazy hero image slow? | The browser must finish layout before it knows the image is visible so the request starts late. |
| What does fetchpriority high do? | It tells the browser that one image matters more than its peers. |
| What does content visibility auto save? | Layout and paint work for sections far from the screen. |
| How do you defer a heavy widget? | Show a light preview and load its code when it comes near or when the user taps. |
| Why can the server delay the first screen? | It may wait for data that only lower sections need before sending any HTML. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- The fold is the bottom of the first screen and it moves with the device.
- Everything started early competes with the first screen.
- Put first screen content early in the HTML and never lazy load it.
- Give the hero high fetch priority and a size made for phones.
- Lazy load images and code below the fold and skip their rendering.
- Do not let the server wait on data for lower sections.

The next lesson **Skeletons, Placeholders and Loading States** covers what the user should see in the spaces that are still loading.
