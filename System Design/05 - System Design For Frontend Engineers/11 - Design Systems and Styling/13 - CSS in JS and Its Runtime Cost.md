# CSS in JS and Its Runtime Cost

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/css-in-js-and-its-runtime-cost

**CSS Modules** made styles local with zero runtime. The libraries in this lesson went the other way. It moved styles into JavaScript and builds the CSS while the page runs.

![Styles written inside components are turned by props into values and the library serialises and hashes them and injects a rule and the browser recalculates styles](../images/css-in-js-and-its-runtime-cost/overview.png)

*Every step after the first one happens in the browser.*

This lesson covers how libraries like `styled-components` and Emotion work and why teams loved them. Then we measure what they cost and look at the zero runtime libraries that replaced them.

---

## 1. Understanding the Terms

Keep these words in mind for the rest of the lesson.

- **Runtime CSS in JS:** Styles written in JavaScript that a library turns into CSS in the browser.
- **Serialisation:** Turning a style object or template into a CSS string.
- **Style injection:** Adding a new rule to a style tag in the page.
- **CSSOM:** The browser's object model of every stylesheet on the page.
- **Zero runtime CSS in JS:** Styles written in JavaScript that a build step extracts into a static CSS file.

> 💡 **Think of It Like This**
> 
> Think of a wedding caterer in a small town.
> 
> One caterer cooks every dish fresh when a guest asks for it. Guests get exactly what they want but the queue slows down at peak time. Another caterer cooks everything in the morning and only warms the gravy to order.
> 
> **Runtime styling is the first caterer. Build time extraction is the second one with the gravy as a CSS variable.**

---

## 2. How Runtime Styling Libraries Work

You write a styled component and props decide the final values.

```js
import styled from "styled-components";

const Button = styled.button`
  padding: ${(p) => (p.size === "lg" ? "12px 24px" : "8px 16px")};
  background: ${(p) => (p.variant === "primary" ? p.theme.brand : "transparent")};
  color: ${(p) => (p.variant === "primary" ? "white" : p.theme.brand)};
`;
```

On each render the library fills the template with props. It hashes the CSS string into a class name and checks a cache. On a miss it inserts a brand new rule into a style tag.

![A render builds a CSS string and hashes it and checks the cache and either reuses the class or inserts a rule into the CSSOM followed by style recalculation](../images/css-in-js-and-its-runtime-cost/pipeline.png)

*A cache hit is cheap and a cache miss touches the CSSOM.*

---

## 3. Why Teams Loved It

The developer experience was very good and that is why it spread so fast.

| Benefit | What it meant day to day |
|---|---|
| Colocation | Styles live in the same file as the component |
| Dynamic styles from props | No class juggling for every variant |
| Automatic scoping | Hashed names so nothing collides |
| Theming through context | A ThemeProvider passes tokens to every component |
| Dead code removal | Delete the component and its styles go with it |

---

## 4. The Runtime Cost

All of that work moved from the build into the user's browser.

![Four costs of runtime styling covering serialisation and CSSOM insertion and bundle size and slower hydration](../images/css-in-js-and-its-runtime-cost/costs.png)

*Each cost is small alone and they add up on busy screens.*

- **Work on every render.** Any prop change means serialising and hashing the styles again.
- **CSSOM insertion.** A new rule makes the browser recalculate styles for many elements. Injecting during render made it worse. React added the `useInsertionEffect` hook just for these libraries so rules land before layout effects read the DOM.
- **Bundle size.** The library itself ships to every user. That is often 10 to 15 KB gzipped.
- **Slower SSR hydration.** The server collects styles for each request. The client then rehydrates them before the page feels ready.
- **React Server Components.** Server Components cannot read context. Theming through a provider breaks there and these libraries work only in client components.

> **Golden Rule**
> 
> Golden Rule: Styles that depend on props should switch a class or change a CSS variable. They should not create a new rule.

---

## 5. Measuring It

Do not guess. Record the slow interaction first.

1. Open the React Profiler and record the slow tap or keystroke.
2. Look for components that render often with changing style props.
3. Record the same action in the Chrome Performance panel.
4. Check the time spent in style insertion and in Recalculate Style.

Then build the same screen with static classes and compare interaction time. If the gap is a few milliseconds the library is fine. If style work fills most of a long task it is time to move.

---

## 6. Zero Runtime Libraries

These libraries keep the authoring style and move the work back to build time.

![Four zero runtime libraries named vanilla extract and Linaria and Panda CSS and StyleX with what each one gives](../images/css-in-js-and-its-runtime-cost/zero.png)

*All four extract static CSS during the build.*

Dynamic values go through CSS custom properties. The class stays fixed and only a variable changes.

```typescript
import { style, createVar } from "@vanilla-extract/css";

export const accent = createVar();

export const button = style({
  padding: "8px 16px",
  background: accent,
  color: "white",
});
```

The component sets the variable through `assignInlineVars` from the dynamic package. No rule is ever created in the browser.

---

## 7. Migration Paths and When Runtime Is Fine

You do not need a big rewrite.

- **Step one.** Move props that vary a lot into CSS variables while staying on the current library.
- **Step two.** Port hot components to an extracting library or to **CSS Modules**.
- **Step three.** Replace the ThemeProvider with variables set on the root.

Runtime styling is still fine for small apps and internal tools. A dashboard used by twenty people on laptops will never feel this cost.

---

## 8. A Real Story: The Silk Filters That Froze

Dharmapuri in Tamil Nadu sits close to the Hogenakkal falls. A startup there runs a shopping app for handloom silk sarees.

Founder Mohanapriya Ilangovan heard that filter chips froze on budget phones. Developer Sathiyaraj Valliappan recorded a trace and saw style insertion in every tap.

> 💡 **Step by Step**
> 
> - Sathiyaraj found each chip passed a colour prop that created a new rule per saree shade.
> - He moved the colour into a `--chip-colour` variable and insertions dropped to near zero.
> - Lead Arulmozhi Gunasekaran ported the chip and card components to `vanilla-extract`.
> - The server stopped collecting styles per request and pages sent one cached stylesheet.
> - Arulmozhi removed the runtime library once the last styled component was gone.

![The Dharmapuri silk app before and after moving filter chips from runtime styles to static classes and one CSS variable](../images/css-in-js-and-its-runtime-cost/story.png)

*One variable fixed the taps and extraction fixed the server pages.*

---

## 9. Runtime Styles Versus Extracted Classes in Node

This Node.js 18 script renders a styled Button 500 times while variant and size and accent change. It compares runtime injection with build time classes plus one CSS variable using a fixed cost model.

```js
const RENDERS = 500;
const variants = ["primary", "secondary", "ghost"];
const sizes = ["sm", "md", "lg"];
const accents = Array.from({ length: 40 }, (_, i) => `hsl(${(i * 9) % 360} 80% 45%)`);

const COST = {
  serialise: 0.012,
  hash: 0.004,
  lookup: 0.001,
  insertRule: 0.06,
  recalc: 0.45,
  pickClass: 0.0005,
  setVar: 0.002,
};

const propsFor = (i) => ({
  variant: variants[i % 3],
  size: sizes[Math.floor(i / 3) % 3],
  accent: accents[Math.floor(i / 7) % accents.length],
});

const styleObject = ({ variant, size, accent }) => ({
  padding: { sm: "4px 8px", md: "8px 16px", lg: "12px 24px" }[size],
  fontSize: { sm: "12px", md: "14px", lg: "16px" }[size],
  background: variant === "primary" ? accent : "transparent",
  border: variant === "ghost" ? "none" : `1px solid ${accent}`,
  color: variant === "primary" ? "white" : accent,
});

const serialise = (obj) =>
  Object.entries(obj)
    .map(([k, v]) => `${k.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}:${v};`)
    .join("");

const hash = (text) => {
  let h = 5381;
  for (let i = 0; i < text.length; i++) h = ((h << 5) + h + text.charCodeAt(i)) >>> 0;
  return h.toString(36);
};

const runtime = () => {
  const cache = new Map();
  const sheet = [];
  let serialisations = 0;
  let misses = 0;
  let ms = 0;
  for (let i = 0; i < RENDERS; i++) {
    const css = serialise(styleObject(propsFor(i)));
    serialisations++;
    const name = `css-${hash(css)}`;
    ms += COST.serialise + COST.hash + COST.lookup;
    if (!cache.has(name)) {
      cache.set(name, css);
      sheet.push(`.${name}{${css}}`);
      misses++;
      ms += COST.insertRule + COST.recalc;
    }
  }
  return { serialisations, misses, insertions: sheet.length, ms, sample: sheet[0] };
};

const extracted = () => {
  const staticSheet = [
    ...variants.map((v) => `.btn-${v}`),
    ...sizes.map((s) => `.btn-${s}`),
  ];
  let varWrites = 0;
  let ms = 0;
  let last = "";
  for (let i = 0; i < RENDERS; i++) {
    const p = propsFor(i);
    last = `class="btn-${p.variant} btn-${p.size}" style="--accent:${p.accent}"`;
    varWrites++;
    ms += COST.pickClass * 2 + COST.setVar;
  }
  return { rules: staticSheet.length, varWrites, ms, sample: last };
};

const r = runtime();
const b = extracted();

console.log(`Button rendered ${RENDERS} times with changing variant, size and accent`);
console.log("");
console.log("Runtime CSS in JS");
console.log(`  style serialisations : ${r.serialisations}`);
console.log(`  hash calls           : ${r.serialisations}`);
console.log(`  cache misses         : ${r.misses}`);
console.log(`  CSSOM insertions     : ${r.insertions}`);
console.log(`  modelled time        : ${r.ms.toFixed(2)} ms`);
console.log(`  first injected rule  : ${r.sample}`);
console.log("");
console.log("Build time classes plus one CSS variable");
console.log(`  static rules shipped : ${b.rules}`);
console.log(`  serialisations       : 0`);
console.log(`  CSSOM insertions     : 0`);
console.log(`  variable writes      : ${b.varWrites}`);
console.log(`  modelled time        : ${b.ms.toFixed(2)} ms`);
console.log(`  last render output   : ${b.sample}`);
console.log("");
console.log(`Runtime strategy is ${(r.ms / b.ms).toFixed(1)}x slower in this model`);
```

Save it as cssinjs.mjs and run `node cssinjs.mjs` to see this output.

```plaintext
Button rendered 500 times with changing variant, size and accent

Runtime CSS in JS
  style serialisations : 500
  hash calls           : 500
  cache misses         : 311
  CSSOM insertions     : 311
  modelled time        : 167.11 ms
  first injected rule  : .css-1migomb{padding:4px 8px;font-size:12px;background:hsl(0 80% 45%);border:1px solid hsl(0 80% 45%);color:white;}

Build time classes plus one CSS variable
  static rules shipped : 6
  serialisations       : 0
  CSSOM insertions     : 0
  variable writes      : 500
  modelled time        : 1.50 ms
  last render output   : class="btn-secondary btn-md" style="--accent:hsl(279 80% 45%)"

Runtime strategy is 111.4x slower in this model
```

The runtime path inserted 311 rules because each accent made a new string. The extracted path shipped six rules and only wrote a variable.

---

## 10. Common Mistakes

These turn a small cost into a big one.

- **Passing fast changing values as props.** Scroll positions or drag offsets create a rule per frame.
- **Defining styled components inside a render function.** A new component each render remounts the subtree.
- **Blaming the library without a trace.** Measure first and then fix the hot components.

---

## 11. Interview Questions

These come up when a round turns to styling performance.

| Question | Short Answer |
|---|---|
| Where does a runtime styling library spend time? | Serialising and hashing styles and inserting rules into the CSSOM. |
| Why was useInsertionEffect added? | So libraries insert rules before layout effects read the DOM. |
| Why does it struggle with Server Components? | They cannot use context so theming breaks. |
| How do zero runtime libraries handle dynamic values? | Fixed classes plus CSS custom properties. |
| How would you measure the cost? | React Profiler and the Performance panel during a real interaction. |
| When is runtime styling still fine? | Small apps and internal tools with light screens. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Runtime libraries build and inject CSS in the browser.
- Teams loved colocation and props driven styles and theming.
- The cost is serialising and CSSOM insertion and bundle size and slower hydration.
- Server Components cannot use context so provider themes stop working.
- Zero runtime libraries extract static CSS and use variables for dynamic values.
- Migrate by moving dynamic values to variables first.

The next lesson is **Utility First CSS**.
