# Utility First CSS

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/utility-first-css

**CSS in JS and Its Runtime Cost** showed what happens when styles are built in the browser. Utility first CSS takes the opposite road. You stop writing fresh CSS for each component and compose small ready made classes in the markup instead.

![A theme of design tokens produces small utility classes that are composed in markup and a compiler scans the source and emits CSS only for used classes](../images/utility-first-css/overview.png)

*Write classes in markup and let the compiler decide what CSS ships.*

This lesson covers the idea and how Tailwind CSS generates only what you use. We look at variants and arbitrary values and the v4 config. Then we weigh the trade offs and see how teams keep long class lists under control.

---

## 1. Understanding the Terms

These words come up again and again.

- **Utility class:** A class that does one job such as `p-4` for padding or `flex` for display.
- **Design token:** A named value like a spacing step or a brand colour.
- **Just in time compiler:** A build step that reads your files and writes CSS only for classes it finds.
- **Variant:** A prefix like `hover:` or `md:` that applies a utility in one state or screen size.
- **Arbitrary value:** A one off value in square brackets such as `w-[137px]`.

> 💡 **Think of It Like This**
> 
> Think of a thali at a South Indian meals hotel.
> 
> The kitchen does not cook a new dish for every guest. It keeps a fixed set of small bowls like rice and sambar and rasam and poriyal. Each plate is just a different mix of the same bowls.
> 
> **Utilities are the bowls and your component is the plate. The kitchen cooks only the bowls that guests actually ordered today.**

---

## 2. The Core Idea

Here is a card written the utility first way.

```html
<div class="flex flex-col gap-2 rounded-lg bg-white p-4 shadow-sm">
  <h3 class="text-lg font-semibold text-gray-900">Sea view room</h3>
  <p class="text-sm text-gray-600">Two guests and breakfast</p>
  <button class="rounded bg-sky-700 px-4 py-2 text-white hover:bg-sky-800 md:px-6">
    Book now
  </button>
</div>
```

There is no `.card` rule and no `.card__title` rule. Every class maps to one or two declarations. Styles live right next to the markup they affect.

---

## 3. How Tailwind Generates Only What You Use

Tailwind never ships every possible utility up front.

![Component files are scanned for class shaped tokens and tokens that match a theme value emit one rule while others are ignored and the result is one small cached stylesheet](../images/utility-first-css/jit.png)

*The scanner reads text and never runs your code.*

The compiler reads your source files as plain text. Every token that matches a known utility becomes a rule built from the theme. A site with fifty pages still reuses the same `p-4` and `text-sm`. So the CSS size stops growing after the first few screens.

Variants wrap the same rule in a selector or media query.

![Four variant prefixes hover and focus and md and dark with the CSS each one produces](../images/utility-first-css/variants.png)

*A variant changes when a rule applies and not what it does.*

Square brackets give you escape hatches like `top-[117px]` or `bg-[#1da1f2]`. Use them rarely. Each one is a value outside the scale and a dozen of them quietly bring back the inconsistency the system removed.

---

## 4. Tailwind v4 and CSS First Config

Version 4 moved the theme out of a JavaScript file and into CSS.

```css
@import "tailwindcss";

@theme {
  --color-sea: #0e7490;
  --color-sand: #facc15;
  --spacing: 4px;
  --font-display: "Inter", sans-serif;
  --breakpoint-md: 768px;
}
```

Each token becomes a CSS variable on the root and also a utility. So `--color-sea` gives you `bg-sea` and `text-sea`. Plain CSS can still read `var(--color-sea)` too. This is why the theme and the design system tokens can be one and the same file.

> **Golden Rule**
> 
> Golden Rule: The theme is your design token list. If a value is not in the theme it should be rare and reviewed.

---

## 5. Trade Offs

The gains are real and so are the costs.

![Gains of utility first CSS on the left and costs on the right in a two column grid](../images/utility-first-css/tradeoffs.png)

*Most costs are about reading markup and not about speed.*

The scanner trap deserves a closer look. It only sees complete class names written in your files.

```js
const bad = "bg-" + status;

const colours = { full: "bg-amber-400", open: "bg-sky-700" };
const good = colours[status];
```

The first line builds the name at runtime so that class never reaches the CSS. The lookup map spells every name in full so the scanner finds each one.

---

## 6. Keeping Class Lists Under Control

Long lists are a design smell only when they repeat.

- **Extract components.** A React `Button` holds the classes once and every screen reuses it.
- **Merge classes safely.** `clsx` joins conditional classes and `tailwind-merge` drops conflicts so a passed `px-6` wins over the default `px-4`.
- **Name the variants.** `cva` maps props like intent and size to class lists.

```typescript
import { cva } from "class-variance-authority";

export const button = cva("rounded font-medium", {
  variants: {
    intent: { primary: "bg-sky-700 text-white", ghost: "bg-transparent text-sky-700" },
    size: { sm: "px-3 py-1 text-sm", lg: "px-6 py-3 text-lg" },
  },
  defaultVariants: { intent: "primary", size: "sm" },
});
```

The `@apply` directive copies utilities into a normal CSS rule. Keep it for spots you cannot touch like third party markup or rich text. Using it everywhere just rebuilds hand written CSS with extra steps.

Utilities style elements but they do not fix meaning. A clickable `div` with nice classes is still not a button. Keep semantic tags and visible focus styles through `focus-visible:` and real labels.

---

## 7. A Real Story: The Badge That Lost Its Colour

Malvan sits on the Sindhudurg coast in Maharashtra and is famous for its fish thali. A small company there runs a booking site for beach homestays.

Founder Gauravi Gawas saw the stylesheet pass 300 KB after two years of new pages. Developer Hrishikesh Dalvi moved the site to Tailwind over one sprint.

> 💡 **Step by Step**
> 
> - Hrishikesh put the brand colours and spacing into one `@theme` block.
> - He rebuilt pages one at a time and the old stylesheet shrank with each release.
> - On launch day the Full badge showed no colour because the code joined a prefix and a status.
> - Lead Shubhada Kudalkar replaced it with a lookup map of full class names.
> - Shubhada folded six button copies into one component built with `cva`.

![The Malvan homestay site before and after moving to utility first CSS](../images/utility-first-css/story.png)

*The scale fixed the size and full class names fixed the badge.*

---

## 8. A Tiny Utility Compiler in Node

This Node.js 18 script scans four in memory components for class tokens. It writes CSS only for utilities in a small theme and handles `hover:` and `md:` variants. The badge builds its class by joining strings.

```js
const theme = {
  spacing: { 1: "4px", 2: "8px", 4: "16px", 6: "24px" },
  colors: { white: "#ffffff", ink: "#111111", sea: "#0e7490", sand: "#facc15" },
  text: { sm: "14px", lg: "18px", xl: "20px" },
  screens: { md: "768px" },
};

const files = {
  "Card.jsx": `<div className="flex flex-col p-4 gap-2 bg-white rounded">
  <h3 className="text-lg font-bold text-ink">Sea view room</h3>
  <p className="text-sm text-ink">Two guests</p>
</div>`,
  "Button.jsx": `<button className="px-4 py-2 bg-sea text-white hover:bg-ink md:px-6">Book</button>`,
  "Badge.jsx": `const color = status === "full" ? "sand" : "sea";
<span className={"p-1 text-sm bg-" + color}>{status}</span>`,
  "Header.jsx": `<header className="flex items-center justify-between p-4 md:p-6 bg-ink text-white">
  <span className="text-xl font-bold">Stays</span>
</header>`,
};

const rules = {
  flex: () => "display:flex",
  "flex-col": () => "flex-direction:column",
  "items-center": () => "align-items:center",
  "justify-between": () => "justify-content:space-between",
  "font-bold": () => "font-weight:700",
  rounded: () => "border-radius:8px",
};

const scales = [
  [/^p-(\w+)$/, "spacing", (v) => `padding:${v}`],
  [/^px-(\w+)$/, "spacing", (v) => `padding-left:${v};padding-right:${v}`],
  [/^py-(\w+)$/, "spacing", (v) => `padding-top:${v};padding-bottom:${v}`],
  [/^gap-(\w+)$/, "spacing", (v) => `gap:${v}`],
  [/^bg-(\w+)$/, "colors", (v) => `background-color:${v}`],
  [/^text-(\w+)$/, "colors", (v) => `color:${v}`],
  [/^text-(\w+)$/, "text", (v) => `font-size:${v}`],
];

const declare = (name) => {
  if (rules[name]) return rules[name]();
  for (const [re, key, make] of scales) {
    const m = name.match(re);
    if (m && theme[key][m[1]] !== undefined) return make(theme[key][m[1]]);
  }
  return null;
};

const escape = (cls) => cls.replace(/:/g, "\\:");

const scan = (source) => {
  const found = new Set();
  for (const m of source.matchAll(/["'`]([^"'`]*)["'`]/g)) {
    for (const token of m[1].split(/\s+/)) if (/^[a-z][a-z0-9:-]*$/.test(token)) found.add(token);
  }
  return found;
};

const generate = (sources, log) => {
  const used = new Set();
  for (const [name, source] of Object.entries(sources)) {
    const tokens = scan(source);
    tokens.forEach((t) => used.add(t));
    if (log) console.log(`${name.padEnd(11)} ${tokens.size} tokens`);
  }
  const base = [];
  const hover = [];
  const md = [];
  const skipped = [];
  for (const token of [...used].sort()) {
    const parts = token.split(":");
    const name = parts.pop();
    const variant = parts[0];
    const body = declare(name);
    if (!body) skipped.push(token);
    else if (!variant) base.push(`.${token}{${body}}`);
    else if (variant === "hover") hover.push(`.${escape(token)}:hover{${body}}`);
    else if (variant === "md") md.push(`  .${escape(token)}{${body}}`);
  }
  const css = [...base, ...hover, `@media (min-width:${theme.screens.md}){`, ...md, "}"].join("\n");
  return { css, used, skipped, count: base.length + hover.length + md.length };
};

const { css, used, skipped, count } = generate(files, true);

console.log("");
console.log("Generated CSS");
console.log(css);
console.log("");
console.log(`Not utilities: ${skipped.join(" ")}`);
console.log(`bg-sand generated: ${used.has("bg-sand")}`);
console.log(`bg-sea generated: ${used.has("bg-sea")}`);
console.log("The badge built bg- plus color at runtime so the scanner never saw bg-sand");

const handWritten = `.card{display:flex;flex-direction:column;padding:16px;gap:8px;background-color:#ffffff;border-radius:8px}
.card__title{font-size:18px;font-weight:700;color:#111111}
.card__meta{font-size:14px;color:#111111}
.button{padding-left:16px;padding-right:16px;padding-top:8px;padding-bottom:8px;background-color:#0e7490;color:#ffffff}
.button:hover{background-color:#111111}
.badge{padding:4px;font-size:14px}
.badge--full{background-color:#facc15}
.badge--open{background-color:#0e7490}
.header{display:flex;align-items:center;justify-content:space-between;padding:16px;background-color:#111111;color:#ffffff}
.header__brand{font-size:20px;font-weight:700}
@media (min-width:768px){
  .button{padding-left:24px;padding-right:24px}
  .header{padding:24px}
}`;
const bytes = Buffer.byteLength(css);
const handBytes = Buffer.byteLength(handWritten);
console.log("");
console.log(`Rules generated: ${count}`);
console.log(`Utility CSS for 4 components: ${bytes} bytes`);
console.log(`Hand written CSS for 4 components: ${handBytes} bytes`);
const withFifth = generate({ ...files, "Tile.jsx": `<div className="flex p-4 gap-2 bg-white text-sm text-ink rounded">Breakfast</div>` }, false);
console.log(`Utility CSS after a fifth component: ${Buffer.byteLength(withFifth.css)} bytes`);
console.log(`A fifth hand written component adds about ${Math.round(handBytes / 4)} bytes`);
```

Save it as utility.mjs and run `node utility.mjs` to see this output.

```plaintext
Card.jsx    10 tokens
Button.jsx  6 tokens
Badge.jsx   6 tokens
Header.jsx  9 tokens

Generated CSS
.bg-ink{background-color:#111111}
.bg-sea{background-color:#0e7490}
.bg-white{background-color:#ffffff}
.flex{display:flex}
.flex-col{flex-direction:column}
.font-bold{font-weight:700}
.gap-2{gap:8px}
.items-center{align-items:center}
.justify-between{justify-content:space-between}
.p-1{padding:4px}
.p-4{padding:16px}
.px-4{padding-left:16px;padding-right:16px}
.py-2{padding-top:8px;padding-bottom:8px}
.rounded{border-radius:8px}
.text-ink{color:#111111}
.text-lg{font-size:18px}
.text-sm{font-size:14px}
.text-white{color:#ffffff}
.text-xl{font-size:20px}
.hover\:bg-ink:hover{background-color:#111111}
@media (min-width:768px){
  .md\:p-6{padding:24px}
  .md\:px-6{padding-left:24px;padding-right:24px}
}

Not utilities: bg- full sand sea
bg-sand generated: false
bg-sea generated: true
The badge built bg- plus color at runtime so the scanner never saw bg-sand

Rules generated: 22
Utility CSS for 4 components: 710 bytes
Hand written CSS for 4 components: 749 bytes
Utility CSS after a fifth component: 710 bytes
A fifth hand written component adds about 187 bytes
```

The scanner never saw `bg-sand` so the full badge got no colour. Adding a fifth component that reused the same classes left the CSS at 710 bytes.

---

## 9. Common Mistakes

These show up in almost every first migration.

- **Building class names with string joins.** The scanner misses them and the style vanishes in production.
- **Arbitrary values everywhere.** The scale stops meaning anything.
- **Reaching for apply by habit.** You get hand written CSS back with a longer build.
- **Forgetting semantics.** Styled divs still need roles and keyboard support.

---

## 10. Interview Questions

These come up when a round turns to styling at scale.

| Question | Short Answer |
|---|---|
| Why does utility CSS stop growing? | New pages reuse the same classes so few new rules appear. |
| How does Tailwind decide what to emit? | It scans source files as text and emits rules for matching tokens. |
| Why does a joined class name fail? | The full name never appears in the source so no rule is made. |
| How do you tame long class lists? | Components with clsx and tailwind merge and cva variants. |
| When is apply acceptable? | Third party or rich text markup you cannot edit. |
| How does it fit a design system? | The theme holds the tokens and utilities expose them. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Utility first means small single purpose classes composed in markup.
- Tailwind scans files and emits CSS only for used classes.
- Variants handle hover and focus and screens and dark mode.
- Arbitrary values are escape hatches and should stay rare.
- Version 4 defines tokens in an `@theme` block as CSS variables.
- Write full class names and use lookup maps for dynamic styles.
- Components and class merge helpers keep markup readable.

The next lesson is **Flexbox and Grid Layout Systems**.
