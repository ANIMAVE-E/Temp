# Responsive Design and Container Queries

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/responsive-design-and-container-queries

**Flexbox and Grid Layout Systems** showed how layouts share space inside a box. This lesson asks a different question. How does a layout know when to change shape? For years the only answer was the width of the whole screen. Now a component can ask about its own parent.

![Media queries on the left ask about the screen while container queries on the right ask about the parent box](../images/responsive-design-and-container-queries/overview.png)

*Media queries shape the page and container queries shape the component.*

We cover the viewport meta tag and mobile first queries. We also cover media features beyond width and the gap that container queries fill. Viewport units and testing come next. Performance closes it out.

---

## 1. Understanding the Terms

Keep these words close while reading.

- **Viewport:** The visible area of the page inside the browser window.
- **Breakpoint:** A width where the layout changes shape.
- **Mobile first:** Base styles target small screens and queries add layout as space grows.
- **Media feature:** A fact about the device or user such as width or hover support.
- **Query container:** A parent element that its children can measure with `@container` rules.
- **Container units:** Units like `cqi` that are a percentage of the container size.

> 💡 **Think of It Like This**
> 
> Think about an AC technician visiting a flat in Pune.
> 
> He does not ask how big the whole flat is. He measures each room. The small bedroom gets a one ton unit and the big hall gets two tons. Same flat with two different answers.
> 
> **A media query sizes by the flat. A container query sizes by the room the component sits in.**

---

## 2. Viewport Tag and Mobile First

Every responsive page starts with one line in the head.

```html
<meta name="viewport" content="width=device-width, initial-scale=1">
```

Without it a phone pretends to be a 980px desktop and shrinks the page. Your queries never fire. With it the layout width equals the real screen width.

Mobile first means the base CSS is the phone layout. Each `min-width` query then adds columns as the screen grows. Phones download and parse the least override work this way.

```css
.products { display: grid; gap: 16px; }

@media (min-width: 640px) {
  .products { grid-template-columns: repeat(2, 1fr); }
}

@media (min-width: 1024px) {
  .products { grid-template-columns: repeat(4, 1fr); }
}
```

Pick breakpoints from content and not from device lists. New phones ship every month. Stretch the page until something looks wrong and put a breakpoint there. **Spacing, Typography and Layout Scales** showed how to store those widths as tokens.

![Write phone styles first then widen the browser until the layout breaks and add a min width query at that point](../images/responsive-design-and-container-queries/breakpoints.png)

*The content tells you where a breakpoint belongs.*

---

## 3. Media Features Beyond Width

Width is only one fact a media query can read.

![Four media features and what each one changes in the interface](../images/responsive-design-and-container-queries/features.png)

*Respond to how people use the device and not only its size.*

```css
@media (hover: none) and (pointer: coarse) {
  .menu-item { min-height: 48px; }
}

@media (prefers-reduced-motion: reduce) {
  * { animation-duration: 0.01ms; transition-duration: 0.01ms; }
}

@media (prefers-color-scheme: dark) {
  :root { --surface: #111111; --text: #f5f5f5; }
}
```

A wide tablet with touch still has no hover. So a hover menu fails there even at desktop width. Reduced motion matters for users who get dizzy from big slides.

---

## 4. The Problem Media Queries Cannot Solve

A design system card does not know where it will be placed.

Put one product card in a 280px sidebar and in a 720px main list on the same laptop. The viewport is 1280px in both places. A media query picks the wide layout twice. The sidebar card gets squeezed and the main card looks stretched. The card needs to read its own box.

---

## 5. Container Queries

A parent opts in and its children query it.

```css
.card-slot {
  container-type: inline-size;
  container-name: slot;
}

.card { display: grid; gap: 12px; }

@container slot (min-width: 400px) {
  .card { grid-template-columns: 160px 1fr; }
}

@container slot (min-width: 800px) {
  .card { grid-template-columns: 240px 1fr 200px; }
  .card h3 { font-size: clamp(1rem, 4cqi, 1.5rem); }
}
```

![The parent declares an inline size container and the card picks stacked or side by side or wide from the parent width](../images/responsive-design-and-container-queries/container.png)

*One card with three shapes chosen by its slot.*

`container-type: inline-size` makes the parent measurable along the inline axis. The name is optional and lets a child target a specific ancestor. `cqi` is one percent of the container inline size and `cqw` is one percent of its width.

Style queries are newer. `@container style(--tone: dark)` applies rules when a parent custom property has a value. Support is still partial so treat them as a bonus.

> **Golden Rule**
> 
> Golden Rule: Use media queries for the page shell and container queries for components. A component that reads its own box can ship once and live anywhere.

---

## 6. Viewport Units on Mobile

Old `100vh` breaks on phones because the address bar slides in and out.

| Unit | Height it uses | Good for |
|---|---|---|
| `svh` | Smallest view with bars shown | Hero sections that must fit fully |
| `lvh` | Largest view with bars hidden | Backgrounds that may sit under bars |
| `dvh` | Current height that changes live | Full screen sheets and chat layouts |

Images follow their own rules. **Image Optimization** covered `srcset` and `sizes` so we do not repeat them here.

---

## 7. Testing and Performance

Responsive work is only done when it runs on real hardware.

- **DevTools device mode** is quick for widths and touch emulation.
- **Real phones** show the browser bar and true tap sizes and slow CPUs.
- **Do not hide heavy desktop parts with CSS.** A hidden carousel still downloads. Load it with a check in JavaScript or a lazy import.

---

## 8. A Real Story: The Rice Mill Card

Dhamtari in Chhattisgarh has many rice mills near the Mahanadi. A small company there runs a web app where traders compare paddy rates from each mill.

Product lead Tanvika Paikra noticed broken mill cards on laptops. Developer Sudhanshu Lalwani owned the card component and tester Nakul Thangavel checked it on cheap Android phones.

> 💡 **Step by Step**
> 
> - Nakul reported that the card in the sidebar clipped its rate column on a laptop.
> - Sudhanshu saw the card chose its wide layout from a viewport media query.
> - He made the sidebar and main list into inline size containers and moved the card rules into container queries.
> - Nakul then found the phone hero hidden behind the browser bar.
> - Tanvika asked for dynamic viewport height and the hero fit on every phone they tried.

![The Dhamtari rice mill app before and after moving the card to container queries and the hero to dynamic viewport height](../images/responsive-design-and-container-queries/story.png)

*One component change fixed every slot.*

---

## 9. Media Query Versus Container Query in Node

This Node.js 18 script places one card in three containers inside two viewports. It picks a layout once by viewport and once by container width.

```js
const viewports = [
  { name: "phone", width: 390 },
  { name: "laptop", width: 1280 },
];

const containers = [
  { name: "sidebar", width: 280 },
  { name: "main", width: 720 },
  { name: "full", width: 1100 },
];

const PAGE_PADDING = 32;

function pickLayout(width) {
  if (width < 400) return "stacked";
  if (width < 800) return "side by side";
  return "wide";
}

function containerWidth(container, viewport) {
  return Math.min(container.width, viewport.width - PAGE_PADDING);
}

const header = ["viewport", "container", "box px", "media query", "container query", "verdict"];
const widths = [12, 10, 7, 14, 16, 7];
const row = (cells) => cells.map((cell, i) => String(cell).padEnd(widths[i])).join(" ").trimEnd();

console.log(row(header));
console.log(row(widths.map((w) => "-".repeat(w))));

let wrong = 0;
let total = 0;
for (const viewport of viewports) {
  for (const container of containers) {
    const box = containerWidth(container, viewport);
    const byMedia = pickLayout(viewport.width);
    const byContainer = pickLayout(box);
    const ok = byMedia === byContainer;
    total += 1;
    if (!ok) wrong += 1;
    console.log(row([`${viewport.name} ${viewport.width}`, container.name, box, byMedia, byContainer, ok ? "same" : "WRONG"]));
  }
}

console.log("");
console.log(`media query wrong in ${wrong} of ${total} placements`);
console.log(`container query fits the box in ${total} of ${total} placements`);
```

Save it as queries.mjs and run `node queries.mjs` to see this output.

```plaintext
viewport     container  box px  media query    container query  verdict
------------ ---------- ------- -------------- ---------------- -------
phone 390    sidebar    280     stacked        stacked          same
phone 390    main       358     stacked        stacked          same
phone 390    full       358     stacked        stacked          same
laptop 1280  sidebar    280     wide           stacked          WRONG
laptop 1280  main       720     wide           side by side     WRONG
laptop 1280  full       1100    wide           wide             same

media query wrong in 2 of 6 placements
container query fits the box in 6 of 6 placements
```

On the phone both agree because every box is narrow. On the laptop the media query picks wide for the sidebar and the main list. Only the container query reads the real box.

---

## 10. Common Mistakes

These show up in almost every responsive code review.

- **Missing viewport tag.** Phones render a shrunken desktop page.
- **Breakpoints named after devices.** They age as soon as new phones launch.
- **Hover only menus.** Touch users cannot open them.
- **Component rules in media queries.** The card breaks when moved to a new slot.
- **Full height with plain vh.** Content hides behind the mobile browser bar.

---

## 11. Interview Questions

These come up when a round asks you to make a screen responsive.

| Question | Short Answer |
|---|---|
| Why add the viewport meta tag? | So layout width matches the real device width. |
| Why mobile first? | Base styles stay small and queries only add layout. |
| How do you choose breakpoints? | Where the content breaks and not by device names. |
| When do media queries fail? | When one component sits in slots of different widths. |
| How do you enable container queries? | Give the parent an inline size container type. |
| What does cqi measure? | One percent of the container inline size. |
| Which height unit fits a phone hero? | svh or dvh instead of plain vh. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Never ship a page without the viewport tag.
- Write phone styles first and add `min-width` queries.
- Let content decide breakpoints.
- Use hover and pointer and motion and colour scheme features.
- Media queries shape the page and container queries shape components.
- Use `svh` and `dvh` for mobile full height.
- Test on real phones and skip loading hidden desktop content.

The next lesson is **Icons, SVG Sprites and Icon Fonts**.
