# Spacing, Typography and Layout Scales

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/spacing-typography-and-layout-scales

Search any old codebase for padding and you will find 7px and 13px and 18px side by side. Each one was a guess that looked fine on one screen. Scales replace those guesses with a short list of approved steps.

![One base unit feeds a spacing scale and a type scale which together shape a layout scale for every screen](../images/spacing-typography-and-layout-scales/overview.png)

*Spacing and type and layout all grow from one base unit.*

This lesson covers spacing scales and modular type scales. Then rem units and fluid type with clamp. Then line length and layout tokens and density modes and a lint rule that keeps everyone on the scale.

---

## 1. Understanding the Terms

These words come up in every design system review.

- **Spacing scale:** A fixed set of space values such as 4 and 8 and 16 stored as tokens.
- **Modular type scale:** Font sizes made by multiplying a base size by one ratio again and again.
- **Fluid type:** A font size that grows smoothly with the viewport between a floor and a ceiling.
- **Density mode:** A setting that swaps spacing tokens to make a screen tighter or roomier.

> 💡 **Think of It Like This**
> 
> Think about the steel tiffin boxes sold at any kitchen shop.
> 
> They come in a few fixed sizes. Each box stacks neatly on the next and the lids always fit. The shopkeeper picks fast because the choice is small.
> 
> **The fixed box sizes are your spacing scale. Stacking neatly is visual rhythm. The quick pick is the faster decision.**

---

## 2. Why Scales Beat Random Values

A scale is a small limit that pays back many times.

- **Fewer choices.** A developer picks from eight values instead of inventing a ninth.
- **Visual rhythm.** Repeated steps make screens built by different teams feel related.
- **Faster decisions.** People speak in names like `space.4` and stop arguing over pixels.
- **Safe global change.** Editing one token moves every screen together.

---

## 3. A Spacing Scale on a 4 Point Base

Most teams start from a base of 4px or 8px.

A common set is 4 and 8 and 12 and 16 and 24 and 32 and 48 and 64. Small steps suit icons and labels while big jumps suit sections because a 2px change there is invisible. Store each one as a token such as `--space-4: 1rem` and let components read only those names.

> **Golden Rule**
> 
> Golden Rule: If a value is not on the scale it does not ship. Add a new step through review or round to the nearest one.

---

## 4. A Modular Type Scale

Font sizes follow the same idea with a ratio instead of a list.

Pick a base of 16px and a ratio such as 1.25. Each step up multiplies by 1.25 and each step down divides by it. Every step also gets its own `line-height` and `letter-spacing` token. Body text wants loose lines near 1.5 while big headings want tight lines. Weights become tokens too such as `font.weight.regular` at 400 and `font.weight.bold` at 700.

![Four type tokens from body copy to page heroes with their size in px and rem and their line height](../images/spacing-typography-and-layout-scales/typescale.png)

*Each step carries its size and line height together.*

---

## 5. Use rem So User Settings Count

Pixel font sizes ignore the reader.

Many people raise the default font size in their browser. A size in `rem` follows that setting because it is relative to the root font size. A size in `px` stays fixed and the setting does nothing. Write type and spacing tokens in rem so the layout grows in step.

---

## 6. Fluid Type With clamp

Headings can scale smoothly instead of jumping at breakpoints.

The `clamp()` function takes a minimum and a preferred value and a maximum. The preferred value is a straight line made of a rem part and a vw part. Find the slope from the two sizes and the two viewport widths. Then find where that line crosses zero viewport width.

![A minimum size and a maximum size give a slope and an intercept which form the middle of a clamp expression](../images/spacing-typography-and-layout-scales/fluid.png)

*Two points on a line give the whole fluid formula.*

Keep a rem part in the middle term. A pure vw size ignores browser zoom.

---

## 7. Readable Line Length

Wide screens make long lines that tire the eye.

Comfortable reading sits around 45 to 75 characters per line. The `ch` unit is the width of the zero character in the current font. So `max-width: 65ch` on an article keeps the measure readable at any font size.

---

## 8. A Layout Scale

Containers and grids need tokens too.

![Breakpoint tokens and container widths and a twelve column grid with gutters and a text measure each shown with a typical value](../images/spacing-typography-and-layout-scales/layout.png)

*Layout values become named tokens so pages line up.*

Gutters should come from the spacing scale. Use the `gap` property for space between grid and flex children instead of margins on each child. Vertical rhythm comes from stacking sections with the same few gap tokens. Flexbox and Grid and container queries get their own lessons later.

---

## 9. Density Modes

Some users want more data on screen and others want more air.

| Token | Comfortable | Compact |
|---|---|---|
| `--space-row` | 16px | 8px |
| `--space-cell` | 12px | 8px |
| `--control-height` | 40px | 32px |

Set a `data-density` attribute on a wrapper and redefine those tokens under it. Tables and lists change without any component code.

---

## 10. A Real Story: The Block Printing Shop

Pethapur near Gandhinagar in Gujarat is known for hand carved wooden printing blocks. A small shop there sells them online to textile printers.

Founder Khushali Vaghasiya saw that product pages looked messy on phones. Developer Jaimin Kansagara found thirty one different spacing values and nineteen font sizes in the CSS.

> 💡 **Step by Step**
> 
> - Lead Bhoomika Gajera set a 4px base and eight spacing tokens.
> - Jaimin built a type scale with ratio 1.25 from a 16px base in rem.
> - Bhoomika made the product heading fluid with clamp between 360px and 1280px.
> - Jaimin capped descriptions at 65ch so lines stopped crossing the laptop screen.
> - The team added a lint rule that failed any pull request with an off scale value.

![The Pethapur shop went from thirty one spacing values and nineteen font sizes to eight tokens and eight type steps](../images/spacing-typography-and-layout-scales/story.png)

*Scales cut the guesswork and made pages calm on every screen.*

New pages now look like they belong together.

---

## 11. Generating Scales and Linting Values

This Node.js 18 script builds a spacing scale and a type scale with ratio 1.25 in px and rem. Then it writes clamp strings for three headings and flags declarations that sit off the spacing scale.

```js
const BASE = 16;
const UNIT = 4;
const RATIO = 1.25;
const VW_MIN = 360;
const VW_MAX = 1280;

const round = (n, d) => Number(n.toFixed(d));
const rem = (px) => `${round(px / BASE, 4)}rem`;

const spacing = [1, 2, 3, 4, 6, 8, 12, 16].map((m, i) => ({ name: `space.${i + 1}`, px: m * UNIT }));

console.log("Spacing scale on a 4px base");
for (const s of spacing) {
  console.log(`  ${s.name.padEnd(9)} ${String(s.px + "px").padStart(5)}  ${rem(s.px)}`);
}

const lineHeightFor = (step) => (step <= 0 ? 1.5 : step <= 2 ? 1.3 : 1.15);
const trackingFor = (step) => (step <= 0 ? "0em" : step <= 2 ? "-0.01em" : "-0.02em");
const typeSize = (step) => BASE * RATIO ** step;

console.log("");
console.log(`Type scale with ratio ${RATIO} from ${BASE}px`);
for (let step = -2; step <= 5; step++) {
  const px = typeSize(step);
  const label = `text.${step < 0 ? "m" + -step : step}`;
  console.log(`  ${label.padEnd(8)} ${(round(px, 2) + "px").padStart(8)}  ${rem(px).padEnd(10)} line ${lineHeightFor(step)}  track ${trackingFor(step)}`);
}

const fluid = (minPx, maxPx) => {
  const slope = (maxPx - minPx) / (VW_MAX - VW_MIN);
  const intercept = minPx - slope * VW_MIN;
  const css = `clamp(${rem(minPx)}, ${rem(intercept)} + ${round(slope * 100, 4)}vw, ${rem(maxPx)})`;
  const at = (vw) => round(Math.min(maxPx, Math.max(minPx, intercept + slope * vw)), 2);
  return { css, at };
};

console.log("");
console.log(`Fluid headings from ${VW_MIN}px to ${VW_MAX}px viewport`);
const headings = [["h1", 3, 5], ["h2", 2, 4], ["h3", 1, 3]];
for (const [tag, lo, hi] of headings) {
  const f = fluid(typeSize(lo), typeSize(hi));
  console.log(`  ${tag}  ${f.css}`);
  console.log(`      at 360px ${f.at(360)}px  at 820px ${f.at(820)}px  at 1280px ${f.at(1280)}px`);
}

const declarations = [
  ".card { padding: 16px }",
  ".card { margin: 0 24px }",
  ".toolbar { gap: 10px }",
  ".hero { padding: 1.25rem 32px }",
  ".list { gap: 0.75rem }",
  ".modal { margin: 30px auto }",
  ".chip { padding: 5px 12px }",
];

const allowed = new Set([0, ...spacing.map((s) => s.px)]);
const nearest = (px) => spacing.reduce((best, s) => (Math.abs(s.px - px) < Math.abs(best.px - px) ? s : best));
const toPx = (v) => (v.endsWith("rem") ? parseFloat(v) * BASE : v.endsWith("px") ? parseFloat(v) : v === "0" ? 0 : null);

console.log("");
console.log("Lint for off scale spacing");
let problems = 0;
for (const decl of declarations) {
  const match = decl.match(/^(\S+) \{ (padding|margin|gap): (.+) \}$/);
  const values = match[3].split(" ");
  const bad = [];
  for (const v of values) {
    const px = toPx(v);
    if (px === null || allowed.has(px)) continue;
    const n = nearest(px);
    bad.push(`${v.endsWith("rem") ? `${v} (${px}px)` : v} is off scale so use ${n.name} (${n.px}px)`);
  }
  if (bad.length === 0) {
    console.log(`  ok    ${decl}`);
  } else {
    problems += bad.length;
    console.log(`  flag  ${decl}`);
    for (const b of bad) console.log(`        ${b}`);
  }
}
console.log("");
console.log(`${problems} off scale values in ${declarations.length} declarations`);
```

Save it as scales.mjs and run `node scales.mjs` to see this output.

```plaintext
Spacing scale on a 4px base
  space.1     4px  0.25rem
  space.2     8px  0.5rem
  space.3    12px  0.75rem
  space.4    16px  1rem
  space.5    24px  1.5rem
  space.6    32px  2rem
  space.7    48px  3rem
  space.8    64px  4rem

Type scale with ratio 1.25 from 16px
  text.m2   10.24px  0.64rem    line 1.5  track 0em
  text.m1    12.8px  0.8rem     line 1.5  track 0em
  text.0       16px  1rem       line 1.5  track 0em
  text.1       20px  1.25rem    line 1.3  track -0.01em
  text.2       25px  1.5625rem  line 1.3  track -0.01em
  text.3    31.25px  1.9531rem  line 1.15  track -0.02em
  text.4    39.06px  2.4414rem  line 1.15  track -0.02em
  text.5    48.83px  3.0518rem  line 1.15  track -0.02em

Fluid headings from 360px to 1280px viewport
  h1  clamp(1.9531rem, 1.5232rem + 1.9107vw, 3.0518rem)
      at 360px 31.25px  at 820px 40.04px  at 1280px 48.83px
  h2  clamp(1.5625rem, 1.2186rem + 1.5285vw, 2.4414rem)
      at 360px 25px  at 820px 32.03px  at 1280px 39.06px
  h3  clamp(1.25rem, 0.9749rem + 1.2228vw, 1.9531rem)
      at 360px 20px  at 820px 25.63px  at 1280px 31.25px

Lint for off scale spacing
  ok    .card { padding: 16px }
  ok    .card { margin: 0 24px }
  flag  .toolbar { gap: 10px }
        10px is off scale so use space.2 (8px)
  flag  .hero { padding: 1.25rem 32px }
        1.25rem (20px) is off scale so use space.4 (16px)
  ok    .list { gap: 0.75rem }
  flag  .modal { margin: 30px auto }
        30px is off scale so use space.6 (32px)
  flag  .chip { padding: 5px 12px }
        5px is off scale so use space.1 (4px)

4 off scale values in 7 declarations
```

Each heading hits its exact minimum at 360px and maximum at 1280px. The lint pass names the nearest token for each stray value.

---

## 12. Common Mistakes

These slip into most first attempts.

- **Too many steps.** A scale with twenty values is no scale at all.
- **Font sizes in px.** User font settings stop working.
- **Pure vw headings.** Zoom breaks and text gets huge on wide monitors.
- **Margins on every child.** Use `gap` so spacing lives in one place.
- **No enforcement.** Random values creep back within weeks.

---

## 13. Interview Questions

These come up when a design round touches styling.

| Question | Short Answer |
|---|---|
| Why use a spacing scale? | Fewer choices and a shared rhythm and one place to change values. |
| How is a modular type scale built? | Multiply a base size by one ratio for each step up or down. |
| Why rem over px for type? | rem follows the user font setting while px ignores it. |
| How do you build a fluid heading? | Use clamp with a min and a max and a rem plus vw middle from the slope. |
| How do you keep teams on the scale? | A lint rule that flags off scale values and suggests the nearest token. |

---

## 14. Quick Revision

Here is the lesson in a few lines.

- Scales replace guesses with a short approved list.
- Spacing grows from a 4px or 8px base.
- Type sizes come from a base and a ratio.
- Use rem so user font settings count.
- Fluid headings use clamp with a rem plus vw middle.
- Keep reading lines near 65ch.
- Lint rules keep the scale honest.

The next lesson is **Building a Component Library**.
