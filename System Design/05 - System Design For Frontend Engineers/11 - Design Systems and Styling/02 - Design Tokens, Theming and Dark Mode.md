# Design Tokens, Theming and Dark Mode

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/design-tokens-theming-and-dark-mode

A product manager asks for dark mode by Friday. In one codebase it is a two day job. In another it means touching four hundred files. The difference is whether colours were stored as names or as raw hex codes.

![Primitive tokens feed semantic tokens which feed component tokens and a theme swaps only the semantic layer](../images/design-tokens-theming-and-dark-mode/overview.png)

*Tokens come in three tiers and themes live in the middle one.*

This lesson covers what a token is and the three tiers. Then one source file built for every platform and themes with CSS custom properties. Then dark mode done well and the flash problem and multi brand themes and contrast checks.

---

## 1. Understanding the Terms

Keep these words straight first.

- **Design token:** A named design decision such as `color.brand.500` or `space.4` stored as data.
- **Primitive token:** A raw value from the palette with no meaning attached.
- **Semantic token:** A name that says what a value is for and points to a primitive.
- **Theme:** One full set of semantic values such as light or dark or a partner brand.

> 💡 **Think of It Like This**
> 
> Think about a paint shop with a tinting machine.
> 
> The shade card lists hundreds of numbered shades. Those numbers never change. A family then decides which shade goes on the main wall and which goes on the door frames. Before Diwali they pick a new look and the painter only changes which shade fills each role.
> 
> **Shade numbers are primitives. Main wall and door frame are semantic tokens. The Diwali look is a theme.**

---

## 2. The Three Tiers of Tokens

Each tier points to the one below it.

![Primitive tokens hold hex codes while semantic tokens and component tokens point to the tier below](../images/design-tokens-theming-and-dark-mode/tiers.png)

*Only primitives hold real values and the rest are aliases.*

Components should read semantic or component tokens and never primitives. A Button that uses `color.indigo.600` directly cannot follow a theme. A Button that uses `button.background` can.

> **Golden Rule**
> 
> Golden Rule: Themes change the semantic layer. Primitives stay put and components never notice.

---

## 3. One Source File for Every Platform

Tokens live in one file and a build step writes the rest.

![One JSON file in the W3C format goes through Style Dictionary and comes out as CSS variables and JS constants and native colour files](../images/design-tokens-theming-and-dark-mode/pipeline.png)

*Write tokens once and generate each platform format.*

The W3C Design Tokens format is plain JSON with a value and a type for each token. Aliases use curly braces like `{color.indigo.600}`. A tool such as Style Dictionary reads the file and writes CSS custom properties and JS constants and iOS or Android colour files.

---

## 4. Themes With CSS Custom Properties

The browser already gives us a cheap way to switch themes.

Light values sit on `:root` as `--color-text-primary` and friends. A `[data-theme="dark"]` selector or a dark class redefines the same names. Components use `var(--color-text-primary)` and never change. Switching themes is one attribute on the html element and no React render. Add the `color-scheme` property to each theme so form controls and scrollbars match the page.

---

## 5. Dark Mode Done Right

Dark mode is a second design and not an inverted first one.

| Light theme habit | What dark mode needs instead |
|---|---|
| Pure white surface | Near black like #121212 so text does not glare |
| Shadows show elevation | Raised surfaces get a lighter grey |
| Deep brand blue for links | A lighter tint of the brand that keeps contrast |
| Pure black body text | Off white text at slightly lower contrast |
| Contrast checked once | Every text and surface pair checked again |

A CSS filter that inverts the page ruins photos and brand colours. Each theme needs its own checked values.

---

## 6. System Preference, User Choice and No Flash

Respect the operating system first and let the user override it.

The `prefers-color-scheme` media query reports the system setting. A toggle saves light or dark or system in `localStorage`. If React sets the theme after hydration the page paints light first and then flips. That white flash hurts at night.

![An inline script in the head checks localStorage then the system preference and sets the theme attribute before first paint](../images/design-tokens-theming-and-dark-mode/noflash.png)

*A few lines in the head pick the theme before anything is drawn.*

Put the script inline in the head and not in a bundle. It must run before the body is painted.

---

## 7. Multi Brand Theming

The same idea scales past light and dark.

A white label app for many partner banks keeps one component library. Each brand ships its own semantic layer and sometimes its own primitives. Brand and mode combine into a grid such as partner A dark. Load only the active brand file so other brands do not bloat the bundle.

---

## 8. Contrast Checks in CI

Humans forget to recheck contrast after every palette change.

WCAG asks for a ratio of at least 4.5 to 1 for body text and 3 to 1 for large text. A CI step resolves every text and surface pair in every theme and fails the build when a pair drops below the bar.

---

## 9. A Real Story: The Kalamkari Store at Night

Srikalahasti in Andhra Pradesh is known for Kalamkari cloth painted with pen and natural dyes. A small store there sells these prints online across India.

Founder Haritha Penumatsa saw that most orders came after ten at night. Developer Chaitanya Doddapaneni shipped dark mode in an afternoon with a CSS filter that inverted the page.

> 💡 **Step by Step**
> 
> - Customers wrote in because product photos looked like film negatives.
> - Lead Swetha Kakarla pulled every hex code into primitive tokens in one JSON file.
> - Chaitanya added semantic tokens and pointed components only at them.
> - Swetha designed a dark semantic layer with near black surfaces and a lighter brand tint.
> - Chaitanya added the inline head script so the saved theme applied before paint.
> - A CI contrast check caught a grey caption that failed in light mode.

![The Srikalahasti store moved from an inverted page with a white flash to a real dark theme set before paint](../images/design-tokens-theming-and-dark-mode/story.png)

*A second semantic layer replaced the filter hack.*

Night time orders rose and nobody wrote about strange photos again.

---

## 10. A Token Build With Contrast Checks

This Node.js 18 script holds primitives and two semantic themes. It resolves aliases and prints CSS custom properties for each theme. Then it checks text and surface pairs with the WCAG relative luminance formula.

```js
const primitives = {
  "color.neutral.0": "#ffffff",
  "color.neutral.100": "#f3f4f6",
  "color.neutral.500": "#9ca3af",
  "color.neutral.700": "#374151",
  "color.neutral.800": "#1f2937",
  "color.neutral.900": "#121212",
  "color.indigo.300": "#a5b4fc",
  "color.indigo.600": "#4f46e5",
  "color.red.300": "#fca5a5",
  "color.red.700": "#b91c1c",
};

const themes = {
  light: {
    "color.text.primary": "{color.neutral.900}",
    "color.text.muted": "{color.neutral.500}",
    "color.text.brand": "{color.indigo.600}",
    "color.text.danger": "{color.red.700}",
    "color.surface.base": "{color.neutral.0}",
    "color.surface.raised": "{color.neutral.100}",
  },
  dark: {
    "color.text.primary": "{color.neutral.100}",
    "color.text.muted": "{color.neutral.500}",
    "color.text.brand": "{color.indigo.300}",
    "color.text.danger": "{color.red.300}",
    "color.surface.base": "{color.neutral.900}",
    "color.surface.raised": "{color.neutral.800}",
  },
};

const pairs = [
  ["color.text.primary", "color.surface.base"],
  ["color.text.muted", "color.surface.raised"],
  ["color.text.brand", "color.surface.base"],
  ["color.text.danger", "color.surface.raised"],
];

function resolve(value, theme, seen = []) {
  const match = /^\{(.+)\}$/.exec(value);
  if (!match) return value;
  const name = match[1];
  if (seen.includes(name)) throw new Error(`Alias loop at ${name}`);
  const next = theme[name] ?? primitives[name];
  if (next === undefined) throw new Error(`Unknown token ${name}`);
  return resolve(next, theme, [...seen, name]);
}

function channel(c) {
  const s = c / 255;
  return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
}

function luminance(hex) {
  const n = parseInt(hex.slice(1), 16);
  const r = channel((n >> 16) & 255);
  const g = channel((n >> 8) & 255);
  const b = channel(n & 255);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

function contrast(a, b) {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}

const cssName = (token) => `--${token.replace(/\./g, "-")}`;

let failures = 0;
for (const [name, theme] of Object.entries(themes)) {
  const selector = name === "light" ? ":root" : `[data-theme="${name}"]`;
  console.log(`${selector} {`);
  console.log(`  color-scheme: ${name};`);
  for (const token of Object.keys(theme)) {
    console.log(`  ${cssName(token)}: ${resolve(theme[token], theme)};`);
  }
  console.log("}");
  console.log("");
  console.log(`Contrast checks for ${name}`);
  for (const [text, surface] of pairs) {
    const ratio = contrast(resolve(theme[text], theme), resolve(theme[surface], theme));
    const ok = ratio >= 4.5;
    if (!ok) failures += 1;
    const label = `${text.replace("color.", "")} on ${surface.replace("color.", "")}`;
    console.log(`  ${label.padEnd(36)} ${ratio.toFixed(2).padStart(5)}:1  ${ok ? "pass" : "FAIL under 4.5"}`);
  }
  console.log("");
}
console.log(`Pairs under 4.5: ${failures}`);
process.exitCode = failures > 0 ? 1 : 0;
```

Save it as tokens.mjs and run `node tokens.mjs` to see this output.

```plaintext
:root {
  color-scheme: light;
  --color-text-primary: #121212;
  --color-text-muted: #9ca3af;
  --color-text-brand: #4f46e5;
  --color-text-danger: #b91c1c;
  --color-surface-base: #ffffff;
  --color-surface-raised: #f3f4f6;
}

Contrast checks for light
  text.primary on surface.base         18.73:1  pass
  text.muted on surface.raised          2.31:1  FAIL under 4.5
  text.brand on surface.base            6.29:1  pass
  text.danger on surface.raised         5.88:1  pass

[data-theme="dark"] {
  color-scheme: dark;
  --color-text-primary: #f3f4f6;
  --color-text-muted: #9ca3af;
  --color-text-brand: #a5b4fc;
  --color-text-danger: #fca5a5;
  --color-surface-base: #121212;
  --color-surface-raised: #1f2937;
}

Contrast checks for dark
  text.primary on surface.base         17.02:1  pass
  text.muted on surface.raised          5.78:1  pass
  text.brand on surface.base            9.40:1  pass
  text.danger on surface.raised         7.73:1  pass

Pairs under 4.5: 1
```

The same muted grey passes in dark mode and fails in light. The script exits with code 1 so CI blocks the merge.

---

## 11. Common Mistakes

These show up in most first theme attempts.

- **Hex codes inside components.** No theme can reach them.
- **Naming tokens by colour.** A token called blue text breaks when the brand turns green.
- **Inverting for dark mode.** Photos and brand colours come out wrong.
- **Setting the theme in a bundle.** Users see a white flash on every load.

---

## 12. Interview Questions

These come up whenever theming enters a design round.

| Question | Short Answer |
|---|---|
| What is a design token? | A design choice with a name that is stored as data. |
| Why three tiers? | Primitives hold values and semantics give meaning so themes swap one layer. |
| How do you switch themes on the web? | Redefine CSS custom properties under a data attribute on the html element. |
| How do you avoid the theme flash? | An inline head script reads the saved choice before first paint. |
| How do you keep contrast safe? | Resolve every pair per theme in CI and fail under 4.5 to 1. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- A token is a design choice with a name.
- Primitives hold values and semantic tokens point to them.
- Themes swap only the semantic layer.
- One JSON source builds CSS and JS and native files.
- Dark mode needs its own surfaces and brand tints.
- Set the theme in an inline script before paint.
- Check contrast for every theme in CI.

The next lesson is **Spacing, Typography and Layout Scales**.
