# Flexbox and Grid Layout Systems

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/flexbox-and-grid-layout-systems

**Utility First CSS** gave us small classes like `flex` and `grid`. Those classes are thin wrappers over two layout engines built into every browser. Knowing how each one shares space removes most layout bugs.

![Flexbox on the left works along one axis while Grid on the right works on rows and columns together](../images/flexbox-and-grid-layout-systems/overview.png)

*Pick Flexbox for one line of things and Grid for a real two dimensional layout.*

This lesson covers the core rules of both engines and the free space maths behind `flex`. We look at responsive cards without media queries and the layout primitives a design system should ship. We end with logical properties and accessibility.

---

## 1. Understanding the Terms

Keep these words close while reading.

- **Main axis:** The direction a flex row or column runs in. The cross axis sits at a right angle to it.
- **Flex basis:** The starting size of an item before free space is shared.
- **Track:** One row or one column in a grid.
- **Fraction unit:** The `fr` unit that takes a share of leftover grid space.
- **Explicit and implicit tracks:** Tracks you declare versus tracks the browser adds when items overflow them.
- **Logical property:** A property like `margin-inline` that follows reading direction instead of left and right.

> 💡 **Think of It Like This**
> 
> Think of a Mumbai local train compartment and a cinema hall.
> 
> On a train bench people sit in one line and squeeze or spread out to fill it. That is Flexbox. A cinema hall has fixed rows and fixed seat numbers and your ticket names both. That is Grid.
> 
> **Flexbox lets content push for room along one line. Grid hands out seats on a planned floor.**

---

## 2. Flexbox Essentials

A flex container lines up its children along the main axis.

```css
.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 12px;
}

.toolbar .search {
  flex: 1 1 240px;
  min-width: 0;
}
```

`justify-content` places items along the main axis and `align-items` places them on the cross axis. `flex-wrap` lets items move to a new line when they run out of room. The `flex` shorthand packs `flex-grow` and `flex-shrink` and `flex-basis` into one line.

![The browser adds up every flex basis then shares extra space by grow factors or takes overflow by shrink factors weighted by basis](../images/flexbox-and-grid-layout-systems/freespace.png)

*Grow shares by factor alone. Shrink also weighs each item by its basis.*

The weighting matters. A 400px search box with shrink 1 gives up twice as much as a 200px button group with shrink 1. Big items absorb more of the squeeze so small ones stay usable.

A flex item will not shrink below its content width unless told to. A long product name then pushes the whole row wider than the screen. Setting `min-width: 0` on the item lets it shrink and the text can wrap or truncate.

---

## 3. Grid Essentials

Grid draws the tracks first and then drops items into them.

```css
.page {
  display: grid;
  grid-template-columns: 240px 1fr;
  grid-template-areas:
    "nav header"
    "nav main";
  gap: 16px;
}

.cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 16px;
}

.hero { grid-column: 1 / span 2; }
```

The page rule names its regions so anyone can read the layout as a picture. The cards rule fits as many 200px columns as the width allows and then stretches them equally.

![Four grid tools and the problem each one solves](../images/flexbox-and-grid-layout-systems/gridtools.png)

*Auto fill and subgrid remove most hand written breakpoints and height hacks.*

Items can also be placed by line numbers and spans like the hero above. When there are more items than declared tracks the browser adds implicit rows. Size those with `grid-auto-rows` or they will collapse to fit content.

Subgrid fixes a common card problem. Each card sets `grid-template-rows: subgrid` and spans three parent rows. Titles and prices and buttons then line up across every card even when one title runs to two lines.

The `gap` property works in both engines. It spaces items without margins on the outer edges.

> **Golden Rule**
> 
> Golden Rule: Let the container own the spacing with gap. Children should not carry outer margins that fight their neighbours.

---

## 4. Layout Primitives for a Design System

Product teams should not write raw flex rules on every screen.

![Six layout primitives Stack and Cluster and Sidebar and Switcher and Grid and Center with the job each does](../images/flexbox-and-grid-layout-systems/primitives.png)

*Six small components cover almost every screen layout.*

These ideas come from the book Every Layout. Each primitive takes a spacing token as a prop. Stack is a flex column with gap. Sidebar uses wrapping flex so the side panel drops below the content on narrow screens. Switcher flips a row into a column once the container is too narrow for all items.

```typescript
export function Stack({ space = "md", children }: StackProps) {
  return <div className={styles.stack} data-space={space}>{children}</div>;
}
```

---

## 5. Logical Properties and Accessibility

Layout must work for every reader and every script.

- **Use logical properties.** `margin-inline-start` and `padding-block` follow the writing direction. Set `dir="rtl"` for Urdu or Arabic and the spacing flips without new CSS.
- **Keep DOM order meaningful.** Screen readers and the Tab key follow source order and ignore visual order.
- **Avoid reordering real content.** Using `order` or grid placement to move a button makes focus jump around the screen.

---

## 6. A Real Story: The Orange Market Price Board

Jhalawar in Rajasthan is known for its oranges and its busy mandi. A small company there runs a web app where farmers check daily orange prices from many markets.

Product lead Bhumika Jhala found five media queries on every listing page. Developer Mayank Pareek owned the frontend and tester Charul Nagar checked the Urdu version.

> 💡 **Step by Step**
> 
> - Mayank replaced the breakpoints with one auto fill grid rule for the price cards.
> - Charul saw the Buy buttons sitting at uneven heights when a market name wrapped.
> - Mayank gave each card three subgrid rows so names and prices and buttons lined up.
> - Charul found the Urdu screen still had spacing stuck on the left side.
> - Bhumika asked the team to swap left and right margins for logical properties in the shared Stack and Cluster.

![The Jhalawar orange price app before and after moving to auto fill grid and subgrid and logical properties](../images/flexbox-and-grid-layout-systems/story.png)

*One grid rule and three primitives fixed every listing page.*

---

## 7. Simulating Flex and Auto Fill in Node

This Node.js 18 script computes flex widths for one growing line and one shrinking line. It then counts auto fill columns with a 200px minimum and a 16px gap for four container widths.

```js
const round = (n) => Math.round(n * 100) / 100;

function flexLine(container, items) {
  const used = items.reduce((sum, item) => sum + item.basis, 0);
  const free = container - used;
  if (free >= 0) {
    const totalGrow = items.reduce((sum, item) => sum + item.grow, 0);
    return {
      free,
      widths: items.map((item) => ({
        name: item.name,
        width: totalGrow === 0 ? item.basis : item.basis + (free * item.grow) / totalGrow,
      })),
    };
  }
  const totalScaled = items.reduce((sum, item) => sum + item.shrink * item.basis, 0);
  return {
    free,
    widths: items.map((item) => ({
      name: item.name,
      width: totalScaled === 0 ? item.basis : item.basis + (free * item.shrink * item.basis) / totalScaled,
    })),
  };
}

function printFlex(title, container, items) {
  const result = flexLine(container, items);
  console.log(`${title}: container ${container}px, free space ${result.free}px`);
  for (const item of items) {
    const out = result.widths.find((w) => w.name === item.name);
    console.log(
      `  ${item.name.padEnd(8)} basis ${String(item.basis).padStart(3)} grow ${item.grow} shrink ${item.shrink} -> ${round(out.width)}px`
    );
  }
  const total = result.widths.reduce((sum, w) => sum + w.width, 0);
  console.log(`  total ${round(total)}px`);
}

printFlex("Growing", 900, [
  { name: "sidebar", basis: 200, grow: 0, shrink: 1 },
  { name: "main", basis: 300, grow: 2, shrink: 1 },
  { name: "aside", basis: 100, grow: 1, shrink: 1 },
]);

printFlex("Shrinking", 600, [
  { name: "logo", basis: 120, grow: 0, shrink: 0 },
  { name: "search", basis: 400, grow: 1, shrink: 1 },
  { name: "actions", basis: 200, grow: 0, shrink: 1 },
]);

function autoFill(container, min, gap) {
  const columns = Math.max(1, Math.floor((container + gap) / (min + gap)));
  const width = (container - gap * (columns - 1)) / columns;
  return { columns, width };
}

console.log("Auto fill grid: min 200px, gap 16px");
for (const container of [360, 640, 900, 1280]) {
  const { columns, width } = autoFill(container, 200, 16);
  console.log(`  container ${String(container).padStart(4)}px -> ${columns} ${columns === 1 ? "column" : "columns"} of ${round(width)}px`);
}
```

Save it as layout.mjs and run `node layout.mjs` to see this output.

```plaintext
Growing: container 900px, free space 300px
  sidebar  basis 200 grow 0 shrink 1 -> 200px
  main     basis 300 grow 2 shrink 1 -> 500px
  aside    basis 100 grow 1 shrink 1 -> 200px
  total 900px
Shrinking: container 600px, free space -120px
  logo     basis 120 grow 0 shrink 0 -> 120px
  search   basis 400 grow 1 shrink 1 -> 320px
  actions  basis 200 grow 0 shrink 1 -> 160px
  total 600px
Auto fill grid: min 200px, gap 16px
  container  360px -> 1 column of 360px
  container  640px -> 3 columns of 202.67px
  container  900px -> 4 columns of 213px
  container 1280px -> 6 columns of 200px
```

The search box lost 80px and the actions lost 40px because shrink follows basis. At 640px the grid fits three columns slightly wider than the minimum with no media query at all.

---

## 8. Common Mistakes

These cost teams hours of layout debugging.

- **Forgetting min width zero.** One long word overflows the whole flex row.
- **Grid for a single row of buttons.** Flexbox handles content sized items with less code.
- **Margins on children.** Outer margins double up where gap would stay even.
- **Physical left and right.** Right to left languages break until every margin is rewritten.
- **Visual reordering.** Keyboard focus no longer matches what users see.

---

## 9. Interview Questions

These come up when a round asks you to build a layout live.

| Question | Short Answer |
|---|---|
| When do you choose Flexbox over Grid? | One axis with content sized items like a toolbar. |
| How is negative free space shared? | By shrink factor multiplied by each item's basis. |
| Why does a flex item overflow? | Its minimum width defaults to its content width. |
| How do you get responsive cards without breakpoints? | Auto fill with a minimum track size and 1fr. |
| What does subgrid solve? | Nested parts aligning across sibling cards. |
| Which layout primitives would you ship? | Stack and Cluster and Sidebar and Switcher and Grid and Center. |
| Why avoid the order property? | Focus and reading order follow the DOM and not the screen. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Flexbox handles one axis and Grid handles rows and columns together.
- Grow shares extra space by factor and shrink weighs each factor by basis.
- Set `min-width: 0` on flex items that hold long text.
- Fraction units and auto fill give card walls without media queries.
- Template areas describe a page and subgrid aligns nested content.
- Gap spaces children in both engines.
- Ship Stack and Cluster and Sidebar and Switcher and Grid and Center.
- Use logical properties and keep visual order equal to DOM order.

The next lesson is **Responsive Design and Container Queries**.
