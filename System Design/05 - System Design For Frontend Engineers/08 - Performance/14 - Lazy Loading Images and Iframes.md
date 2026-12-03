# Lazy Loading Images and Iframes

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/lazy-loading-images-and-iframes

A long page with thirty photos and two embeds downloads all of them as soon as it opens. Most visitors never scroll that far. **Lazy loading** tells the browser to fetch an image or iframe only when the user is about to see it.

![Three zones of a page. Visible images load at once. Images near the viewport start loading early. Far images and embeds wait until the user scrolls near them](../images/lazy-loading-images-and-iframes/overview.png)

*Load what is seen now and defer the rest.*

This lesson covers native lazy loading and iframes and facades for heavy embeds. It also covers the one image you must never lazy load. A Bundi homestay site shows the fix and a Node demo counts the bytes. **Image Optimization** already made each image smaller.

---

## 1. Understanding Lazy Loading

A few words to settle first.

- **Eager:** What browsers do unless told otherwise. They fetch the resource as soon as they find it.
- **Lazy:** The fetch waits until the element is close to the viewport.
- **Load distance:** How far below the screen the browser starts a lazy fetch.
- **Embed:** An iframe that pulls in another site such as a video player or a map.
- **Facade:** A light placeholder that looks like the embed and loads the real one on a tap.

> 💡 **Think of It Like This**
> 
> At a wedding the caterer does not cook every dish for the night at six in the evening. The starters come out as guests arrive. The main course is cooked as the first plates clear.
> 
> Nobody waits because each dish starts a little before it is needed. And food for guests who leave early is never cooked.
> 
> **Each dish is an image. Cooking a little ahead is the load distance. Guests who leave early are visitors who never scroll down.**

---

## 2. Native Lazy Loading

Modern browsers do it with one attribute. No script is needed.

```html
<img src="/rooms/jharokha-suite-800.avif" width="800" height="600" loading="lazy" decoding="async" alt="Jharokha suite with a lake view">
<iframe src="https://maps.example.com/embed?q=bundi" width="600" height="400" loading="lazy" title="Map of the haveli"></iframe>
```

![An image with loading lazy is fetched when it comes within the load distance. Otherwise the browser waits and checks again as the user scrolls](../images/lazy-loading-images-and-iframes/distance.png)

*The browser decides the distance and it varies by browser and network.*

- The browser starts lazy fetches well before the image scrolls into view. Slower networks get a larger distance.
- Width and height still matter. Without them the page jumps when the image arrives.
- Lazy images get a low fetch priority so visible ones go first.

Older approaches used an `IntersectionObserver` with a `data-src` attribute swapped in by script. It still helps for custom cases such as a carousel. For plain images the native attribute is simpler and works with scripts off.

---

## 3. Never Lazy Load the Hero

The biggest mistake is putting `loading="lazy"` on the image at the top. The browser must wait for layout to know it is visible. The LCP image starts late.

| Image | loading | Why |
|---|---|---|
| Hero or LCP image | eager with high fetchpriority | It is the largest paint |
| First row of cards | eager | Visible on most phones |
| Everything below | lazy | Most visitors never get there |
| Images in a hidden tab | lazy | Not shown until opened |

> **Golden Rule**
> 
> Lazy load everything below the first screen and nothing on it. When a framework sets lazy by default turn it off for the hero.

---

## 4. Facades for Heavy Embeds

A video or map iframe pulls in hundreds of KB of script even when lazy. A facade shows a thumbnail with a play button and swaps in the real iframe only on a tap.

![The page shows a thumbnail with a play button. When the visitor taps it the real iframe is swapped in and the player loads. Visitors who never tap never load the player](../images/lazy-loading-images-and-iframes/facade.png)

*The player costs nothing until someone wants it.*

```js
function mountFacade(box) {
  box.querySelector("button").addEventListener("click", () => {
    const frame = document.createElement("iframe");
    frame.src = box.dataset.embed + "?autoplay=1";
    frame.allow = "autoplay; fullscreen";
    frame.title = box.dataset.title;
    box.replaceChildren(frame);
  }, { once: true });
}
```

- **Lazy Iframe**: Loads the full player when the visitor scrolls near it. Simple and needs no script.
- **Facade**: Loads only a thumbnail until a tap. The extra tap is the cost and it can need a second tap on some phones to start playback.

**Third Party Script Impact** covers what those embeds do once they load.

---

## 5. A Real Story: The Haveli Page That Loaded Everything

Bundi in Rajasthan is known for its stepwells and painted havelis. A small company there lists heritage homestays and sells rooms online. Each haveli page has a hero photo and two dozen room photos and a video tour and a map.

Founder Gajendra Singh saw phone visitors leave before the hero photo appeared. Developer Pooja Kanwar found every image and both iframes loading at once on a slow link.

> 💡 **Step by Step**
> 
> - Room photos past the top of the page got `loading="lazy"` with width and height kept.
> - The hero stayed eager with `fetchpriority="high"`.
> - The video tour became a facade with a thumbnail and a play button.
> - The map iframe got `loading="lazy"` and a title.
> - Tech lead Nitin Bairwa caught a template that set lazy on every image including the hero. It was fixed before release.

![Before the fix a visitor who left after one screen still downloaded about 2.6 MB and the hero waited behind every photo. After it that visitor downloaded about 0.7 MB and the hero was first in line](../images/lazy-loading-images-and-iframes/story.png)

*Visitors now pay only for what they see.*

---

## 6. Count the Bytes in JavaScript

This demo places 27 items down a page and counts what loads for three visitors. Sizes are made up. It needs Node.js 18 or newer and no packages.

```js
const VIEWPORT = 740;
const MARGIN = 1250;
const KB_PER_MS = 0.2;

const items = [];
items.push({ name: "hero photo", y: 80, kb: 120, kind: "img", lazy: false });
for (let i = 0; i < 24; i++) {
  items.push({ name: `room photo ${i + 1}`, y: 620 + Math.floor(i / 2) * 420, kb: 70, kind: "img", lazy: true });
}
items.push({ name: "video tour embed", y: 3200, kb: 540, kind: "iframe", lazy: true, facadeKb: 18 });
items.push({ name: "map embed", y: 5600, kb: 310, kind: "iframe", lazy: true, facadeKb: 22 });

const total = (list, key = "kb") => list.reduce((s, it) => s + it[key], 0);
const near = (it, scrollTop) => it.y < scrollTop + VIEWPORT + MARGIN;

function load(strategy, scrollTop) {
  return items.map((it) => {
    if (strategy === "eager") return { it, kb: it.kb };
    if (!it.lazy) return { it, kb: it.kb };
    if (!near(it, scrollTop)) return { it, kb: 0 };
    if (strategy === "facade" && it.kind === "iframe") return { it, kb: it.facadeKb };
    return { it, kb: it.kb };
  });
}

const pad = (v, n) => String(v).padEnd(n);
const SCROLLS = [
  { label: "leaves after first screen", top: 0 },
  { label: "scrolls to the video", top: 2800 },
  { label: "reads the whole page", top: 6000 },
];

console.log(`page: ${items.length} items, ${total(items)} KB if everything loads`);
console.log(`model: lazy items start when within ${MARGIN} px of the viewport`);
console.log("");
console.log(`${pad("visitor", 28)}${pad("eager", 10)}${pad("lazy", 10)}lazy plus facades`);
for (const s of SCROLLS) {
  const kb = (strategy) => total(load(strategy, s.top));
  console.log(`${pad(s.label, 28)}${pad(`${kb("eager")} KB`, 10)}${pad(`${kb("lazy")} KB`, 10)}${kb("facade")} KB`);
}

const first = load("facade", 0).filter((r) => r.kb > 0);
console.log("");
console.log(`first screen requests with lazy plus facades: ${first.length}`);
console.log(`first screen bytes download in about ${Math.round(total(first, "kb") / KB_PER_MS)} ms vs ${Math.round(total(items) / KB_PER_MS)} ms when everything loads eagerly`);
console.log("facades fetch the real player only after a tap");
console.log("rough model: 1.6 Mbps link and made up sizes");
```

Save it as lazy_bytes.mjs and run `node lazy_bytes.mjs` in a terminal.

```plaintext
page: 27 items, 2650 KB if everything loads
model: lazy items start when within 1250 px of the viewport

visitor                     eager     lazy      lazy plus facades
leaves after first screen   2650 KB   680 KB    680 KB
scrolls to the video        2650 KB   2060 KB   1538 KB
reads the whole page        2650 KB   2650 KB   1840 KB

first screen requests with lazy plus facades: 9
first screen bytes download in about 3400 ms vs 13250 ms when everything loads eagerly
facades fetch the real player only after a tap
rough model: 1.6 Mbps link and made up sizes
```

A visitor who leaves after one screen drops from 2650 KB to 680 KB. One who reads the whole page saves 810 KB only with facades because the player never loads without a tap. It is a rough model and not a browser.

---

## 7. Common Mistakes

These undo the gains.

- **Lazy loading the hero.** It delays the LCP image.
- **No width and height.** Lazy images arrive late and shift the layout.
- **Lazy loading a carousel by script that never fires.** Slides stay blank when the observer misses them.
- **Lazy images inside a scroll box with a tiny height.** They may load all at once or never.
- **Iframes with no title.** Screen readers cannot tell the user what the frame holds.

---

## 8. Interview Questions

These check judgement more than syntax.

| Question | Short Answer |
|---|---|
| Which images do you lazy load? | Everything below the first screen and never the LCP image. |
| Native attribute or IntersectionObserver? | Native for plain images and the observer for custom widgets. |
| Why keep width and height? | So the space is reserved and nothing jumps when it arrives. |
| What is a facade? | A light placeholder that loads the real embed on a tap. |
| How do you check it worked? | Load the page without scrolling and count requests in the Network panel. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Add loading lazy to images and iframes further down the page.
- Keep the hero eager with high fetch priority.
- Keep width and height so lazy images do not shift the page.
- Use a facade for heavy video and map embeds.
- Check the request count on a load with no scroll.

Video files are even heavier than photos. The next lesson **Video and Media Optimization** handles them.
