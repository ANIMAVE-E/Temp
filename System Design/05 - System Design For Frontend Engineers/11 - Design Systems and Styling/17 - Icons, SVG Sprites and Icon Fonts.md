# Icons, SVG Sprites and Icon Fonts

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/icons-svg-sprites-and-icon-fonts

**Responsive Design and Container Queries** taught components to fit any slot. Icons sit inside nearly every one of those components. How you ship them affects sharpness and colour. Page weight and screen reader output depend on it too.

![Five ways to ship icons on the left with the main trade off of each on the right](../images/icons-svg-sprites-and-icon-fonts/overview.png)

*Every icon approach trades caching against control.*

We compare icon fonts and inline SVG first. Then come sprites and image files and React icon components. After that we set sizing and colour rules and look at accessibility and governance.

---

## 1. Understanding the Terms

These words come up again and again below.

- **Icon font:** A font file where each glyph is a picture instead of a letter.
- **Private use area:** Unicode slots with no standard meaning where icon fonts put their glyphs.
- **Inline SVG:** The full `<svg>` markup written straight into the HTML or JSX.
- **Sprite:** One SVG file holding many icons as `<symbol>` elements.
- **viewBox:** The internal coordinate grid of an SVG such as a 24 by 24 square.
- **currentColor:** A CSS keyword that means the text colour of the element.

> 💡 **Think of It Like This**
> 
> Think about a wedding caterer in Indore serving five hundred guests.
> 
> He does not cook a separate pot of dal for every plate. He cooks one big pot and serves a ladle to each guest. Cooking per plate is like inline SVG.
> 
> **A sprite is the one big pot. Each use tag is just a ladle.**

---

## 2. Why Icon Fonts Fell Out of Favour

One icon font file gave you hundreds of icons.

They cause real trouble though. Browsers render glyphs with text antialiasing so edges look soft at odd sizes. Each glyph takes only one colour. The whole font downloads even if you use six icons. Screen readers may announce the private use character as gibberish.

![When the icon font loads the glyph looks soft and when it fails an empty box shows and screen readers may read odd characters either way](../images/icons-svg-sprites-and-icon-fonts/fontfail.png)

*An icon font fails quietly in more than one way.*

**Font Loading** covered how font files arrive. For icons that delay is worse. A text font can fall back to a system font. An icon font has no fallback that makes sense.

---

## 3. Inline SVG and Its Cost

Inline SVG fixes almost every icon font problem.

```html
<button class="btn">
  <svg class="icon" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
    <path d="M6 6l12 12M18 6L6 18" stroke="currentColor" stroke-width="2"/>
  </svg>
  Close
</button>
```

Paths stay crisp at any size and CSS can recolour them. The cost is repetition. A product list with thirty rows repeats the full path data thirty times. In a React app that markup also lands inside your JavaScript bundle.

---

## 4. SVG Sprites With Symbol and Use

A sprite stores each icon once and lets the page point at it.

```html
<svg style="display:none">
  <symbol id="i-cart" viewBox="0 0 24 24">
    <path d="M3 4h2l2.4 10.2h9.7L21 8H6" fill="none" stroke="currentColor"/>
  </symbol>
</svg>

<svg class="icon" aria-hidden="true"><use href="#i-cart"/></svg>
<svg class="icon" aria-hidden="true"><use href="/icons.svg#i-cart"/></svg>
```

![A build step optimises each icon and wraps it in a symbol and joins them into one cached sprite that pages reference with short use tags](../images/icons-svg-sprites-and-icon-fonts/sprite.png)

*Build the sprite once and reference it everywhere.*

| Sprite style | Strength | Limit |
|---|---|---|
| Inlined in the HTML | Works offline and needs no extra request | Sent again with every page |
| External file | Cached once across all pages | Must be served from the same origin |

External `use` references do not work across origins. A sprite on a separate CDN domain will not render. Serve it from your own domain or inline it.

---

## 5. Image Files and Icon Components

Two more options round out the list.

An SVG in an `<img>` tag or a CSS background is cacheable and simple. CSS cannot reach inside it though. You cannot change its colour on hover or in dark mode. **Asset Pipelines for CSS and Images** covered files versus inline components so we keep this short.

Most React teams use an icon component library. Each icon is its own module so tree shaking ships only the icons you import.

```js
import { Search, ShoppingCart } from "./icons";

export function Header() {
  return <Search size="1em" aria-hidden="true" />;
}
```

---

## 6. Sizing and Colour Rules

Consistent icons come from a shared grid and two simple CSS rules.

```css
.icon {
  width: 1em;
  height: 1em;
  fill: currentColor;
  vertical-align: -0.125em;
}
```

Draw every icon on the same 24 by 24 viewBox. Then a stroke width of 2 looks the same everywhere. Sizing with `1em` makes the icon match the text beside it. `currentColor` lets one icon follow the button colour in every theme.

> **Golden Rule**
> 
> Golden Rule: One grid and one size unit and one colour keyword. An icon that needs a hard coded colour is really an illustration.

---

## 7. Accessibility for Icons

Every icon is either decoration or a label.

![An icon with visible text beside it is hidden from assistive tools while an icon that carries meaning alone needs an accessible name on its button](../images/icons-svg-sprites-and-icon-fonts/a11y.png)

*Decide whether the icon is decoration or a label.*

```html
<button aria-label="Remove item">
  <svg class="icon" aria-hidden="true" focusable="false"><use href="#i-close"/></svg>
</button>
```

Decorative icons get `aria-hidden="true"`. An icon alone in a button needs a name through `aria-label` or visually hidden text. A `<title>` inside the SVG gives a tooltip but support varies. Never use it as the only name of a control.

---

## 8. Optimisation and Governance

Icons need a process as much as they need code.

- **Run SVGO in the build.** It strips editor metadata and IDs and shortens paths.
- **Keep one icon library.** Two libraries give two stroke styles on one screen.
- **Name by meaning.** Use names like close and search and not names like x.
- **Use a request process.** A designer proposes a new icon and the system team draws it on the grid.

---

## 9. A Real Story: The Tractor Icons That Turned Into Boxes

A small company in Chitradurga in Karnataka runs a web app where farmers rent tractors and sprayers by the hour.

Designer Dilnaz Pithawala owned the icons. Developer Ruturaj Ketkar built the listing page and tester Swaroop Mudaliar checked it on slow village networks.

> 💡 **Step by Step**
> 
> - Swaroop saw empty boxes where the fuel and calendar icons should be on a slow connection.
> - Ruturaj traced it to an icon font that had not loaded yet.
> - He switched to inline SVG components and the listing bundle grew with every row.
> - Dilnaz redrew all icons on one 24 by 24 grid and the team built a sprite with SVGO.
> - Swaroop then confirmed the screen reader named each button and skipped the decorative icons.

![The Chitradurga tractor rental app before and after moving from an icon font to a cached SVG sprite with proper accessibility attributes](../images/icons-svg-sprites-and-icon-fonts/story.png)

*One sprite fixed boxes and noise and page weight together.*

---

## 10. Building a Sprite in Node

This Node.js 18 script minifies four icons and builds a sprite. It then compares a page with 30 inline icons against one sprite plus 30 use tags.

```js
const icons = {
  cart: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" data-name="cart" id="Layer_1">
  <path d="M3 4h2l2.4 10.2a2 2 0 0 0 2 1.6h7.7a2 2 0 0 0 2-1.5L21 8H6" fill="none" stroke="currentColor" stroke-width="2"/>
  <circle cx="10" cy="20" r="1.5" fill="currentColor"/>
  <circle cx="17" cy="20" r="1.5" fill="currentColor"/>
</svg>`,
  search: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" data-name="search" id="Layer_2">
  <circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/>
  <path d="M16.5 16.5L21 21" stroke="currentColor" stroke-width="2"/>
</svg>`,
  heart: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" data-name="heart" id="Layer_3">
  <path d="M12 21s-7.5-4.6-9.3-9.2C1.5 8.6 3.6 5 7 5c2 0 3.4 1.1 5 3 1.6-1.9 3-3 5-3 3.4 0 5.5 3.6 4.3 6.8C19.5 16.4 12 21 12 21z" fill="none" stroke="currentColor" stroke-width="2"/>
</svg>`,
  close: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" data-name="close" id="Layer_4">
  <path d="M6 6l12 12M18 6L6 18" stroke="currentColor" stroke-width="2"/>
</svg>`,
};

const bytes = (s) => Buffer.byteLength(s, "utf8");

function minify(svg) {
  return svg
    .replace(/\s(data-name|id|width|height)="[^"]*"/g, "")
    .replace(/>\s+</g, "><")
    .replace(/\s{2,}/g, " ")
    .trim();
}

const minified = {};
let rawTotal = 0;
let minTotal = 0;
console.log("Step 1: minify");
for (const [name, svg] of Object.entries(icons)) {
  minified[name] = minify(svg);
  rawTotal += bytes(svg);
  minTotal += bytes(minified[name]);
  console.log(`  ${name.padEnd(7)} ${String(bytes(svg)).padStart(4)} B -> ${String(bytes(minified[name])).padStart(4)} B`);
}
console.log(`  total   ${String(rawTotal).padStart(4)} B -> ${String(minTotal).padStart(4)} B`);

function toSymbol(name, svg) {
  const viewBox = svg.match(/viewBox="([^"]*)"/)[1];
  const inner = svg.replace(/^<svg[^>]*>/, "").replace(/<\/svg>$/, "");
  return `<symbol id="i-${name}" viewBox="${viewBox}">${inner}</symbol>`;
}

const sprite = `<svg xmlns="http://www.w3.org/2000/svg" style="display:none">${Object.entries(minified)
  .map(([n, s]) => toSymbol(n, s))
  .join("")}</svg>`;

console.log("");
console.log("Step 2: sprite");
console.log(`  symbols ${Object.keys(minified).length}  sprite size ${bytes(sprite)} B`);

const DECORATIVE = 'aria-hidden="true" focusable="false"';
const meaningful = (label) => `role="img" aria-label="${label}"`;

const names = Object.keys(minified);
const uses = [];
for (let i = 0; i < 30; i++) {
  const name = names[i % names.length];
  const decorative = i % 3 !== 0;
  uses.push({ name, a11y: decorative ? DECORATIVE : meaningful(name) });
}

function inlineMarkup({ name, a11y }) {
  return minified[name].replace("<svg ", `<svg class="icon" ${a11y} `);
}

function useMarkup({ name, a11y }) {
  return `<svg class="icon" ${a11y}><use href="#i-${name}"/></svg>`;
}

const inlinePage = uses.map(inlineMarkup).join("");
const spritePage = sprite + uses.map(useMarkup).join("");

console.log("");
console.log("Step 3: page with 30 icon instances");
console.log(`  inline SVG each time   ${String(bytes(inlinePage)).padStart(5)} B`);
console.log(`  sprite plus 30 uses    ${String(bytes(spritePage)).padStart(5)} B`);
const saved = bytes(inlinePage) - bytes(spritePage);
console.log(`  saved                  ${String(saved).padStart(5)} B (${Math.round((saved / bytes(inlinePage)) * 100)}%)`);

console.log("");
console.log("Step 4: a11y attributes added");
console.log(`  decorative ${uses.filter((u) => u.a11y === DECORATIVE).length}  ${useMarkup(uses[1])}`);
console.log(`  meaningful ${uses.filter((u) => u.a11y !== DECORATIVE).length}  ${useMarkup(uses[0])}`);
```

Save it as sprite.mjs and run `node sprite.mjs` to see this output.

```plaintext
Step 1: minify
  cart     356 B ->  293 B
  search   277 B ->  215 B
  heart    305 B ->  247 B
  close    195 B ->  137 B
  total   1133 B ->  892 B

Step 2: sprite
  symbols 4  sprite size 895 B

Step 3: page with 30 icon instances
  inline SVG each time    8181 B
  sprite plus 30 uses     3314 B
  saved                   4867 B (59%)

Step 4: a11y attributes added
  decorative 20  <svg class="icon" aria-hidden="true" focusable="false"><use href="#i-search"/></svg>
  meaningful 10  <svg class="icon" role="img" aria-label="cart"><use href="#i-cart"/></svg>
```

Minifying saved about a fifth. The sprite cut the page by more than half because path data appears once.

---

## 11. Common Mistakes

These show up often in design system reviews.

- **Keeping an old icon font.** Users on slow networks see boxes.
- **Hard coded fill colours.** Icons break in dark mode.
- **Icon buttons with no name.** Screen readers only say button.
- **Sprites on another domain.** The use reference renders nothing.
- **Importing the whole icon library.** Hundreds of unused icons ship.

---

## 12. Interview Questions

Expect these when a round touches a design system.

| Question | Short Answer |
|---|---|
| Why avoid icon fonts? | Soft edges and one colour and broken boxes on failure. |
| When is inline SVG costly? | When the same icon repeats many times on a page. |
| How does a sprite help? | Path data lives once and use tags point to it. |
| Why can an external sprite fail? | Use references do not work across origins. |
| How do icons follow theme colour? | Set fill or stroke to currentColor. |
| How do you size icons with text? | Use 1em on a shared viewBox grid. |
| What does an icon only button need? | An accessible name and a hidden icon. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Icon fonts blur and fail with boxes and confuse screen readers.
- Inline SVG is crisp but repeats markup.
- Sprites store icons once and serve them from your own origin.
- Image files cache well but cannot be recoloured.
- Icon components with per icon imports keep bundles small.
- Use 1em with a 24 by 24 grid and currentColor.
- Hide decorative icons and name icon only buttons.
- Run SVGO and govern one named icon library.

The next lesson is **Motion and Animation Guidelines**.
