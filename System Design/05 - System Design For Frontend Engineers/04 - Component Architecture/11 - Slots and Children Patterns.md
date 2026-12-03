# Slots and Children Patterns

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/slots-and-children-patterns

Almost every reusable component shows content that its caller decides. A dialog shows a message. A card shows a product. The simplest way to accept that content is **children**. That is whatever the caller writes between the opening and closing tags. Some components need content in more than one place. A list row may need an icon on the left and buttons on the right and a short note under the title. **Slots** are named places for that content. Each framework spells them differently but the idea is the same everywhere.

![One ListRow with four slots. The leading slot holds a test icon. The children slot holds the test name. The trailing slot holds two buttons and shows a chevron when it is empty. The meta slot under the title holds a reviewed chip](../images/slots-and-children-patterns/overview.png)

*Each slot is a named place the caller fills.*

This lesson starts with children as the default slot and moves on to named slots and fallback content. It compares how React and Vue and Angular and Svelte write slots. It then shows why reading or counting children breaks layouts. You will read how a diagnostic lab chain in Bareilly ended up with a list row that needed seventeen props. A demo then rebuilds that row with slots and reproduces the divider bugs from the story.

---

## 1. Understanding Slots and Children

These words come up whenever a component accepts content from outside.

- **Children:** The content a caller writes between a component's tags. In React it arrives as a prop named children.
- **Slot:** A place inside a component where content from the caller is shown.
- **Default slot:** The unnamed slot. In React children fills it. In Vue a slot tag with no name marks it.
- **Named slot:** A slot with a name such as header or trailing. Named slots let one component take content in several places.
- **Fallback content:** What a component shows when the caller leaves a slot empty.
- **Scoped slot:** A slot that receives data from the component so the caller decides how each item looks. Vue uses this name.
- **Config prop:** A prop that describes content as data such as rightIcon or rightText instead of accepting the content itself.

> 💡 **Think of It Like This**
> 
> Walk into a wedding card shop in the old market. The owner opens a sample book. Every design has fixed places on it. The names of the couple go in the centre. The date and the venue go below them. The family names go at the bottom. You fill those places and the border and the fonts and the gold foil stay exactly as the designer made them.
> 
> If you leave the opening blessing empty the shop prints its usual line there. For the envelopes you hand over a list of two hundred guests. You do not design two hundred envelopes. You choose one style for a name and the shop prints each guest in that style.
> 
> **The card design is the component. The places for the names and the date are named slots. The main message is children. The usual blessing is fallback content. The envelope style applied to every guest is a scoped slot. The component runs through the list and your one design decides how each item looks.**

---

## 2. Children Is the Default Slot

In React children is not special syntax. It is a prop like any other that holds whatever the caller nests inside the tags.

```js
function Notice({ tone = "info", children }) {
  return (
    <div className={`notice notice-${tone}`} role="status">
      {children}
    </div>
  );
}

<Notice tone="warning">
  Please fast for <strong>10 hours</strong> before your sample is collected.
</Notice>
```

Children can be text or elements or a list or nothing at all. The component does not need to know which. It only decides where the content goes. That is enough for any component with one content area such as a dialog body or a tooltip. Trouble starts when a component needs content in two or three places.

---

## 3. Named Slots as Props

React has no slot keyword. A named slot is simply a prop that takes elements instead of plain data.

![Config props such as rightIcon and rightText and showDownload need a new prop for every new need and the component draws every variation. A slot prop such as trailing takes any element so new needs fit the same slot and the caller decides what goes inside](../images/slots-and-children-patterns/config-vs-slots.png)

*Config props describe content. Slot props accept it.*

Here is a list row with four slots. Normal props such as onPress still carry behaviour.

```js
function ListRow({ leading, children, meta, trailing = <ChevronIcon />, onPress }) {
  return (
    <div className="row" onClick={onPress}>
      {leading && <div className="row-leading">{leading}</div>}
      <div className="row-body">
        <div className="row-title">{children}</div>
        {meta && <div className="row-meta">{meta}</div>}
      </div>
      {trailing && <div className="row-trailing">{trailing}</div>}
    </div>
  );
}

<ListRow
  leading={<TestIcon name="blood" />}
  meta={<Chip>Doctor reviewed</Chip>}
  trailing={<><ShareButton report={r} /><DownloadButton report={r} /></>}
>
  Complete Blood Count
</ListRow>
```

Three small choices make this row pleasant to use.

- **Fallback content.** The trailing slot shows a chevron if nothing is passed.
- **A way to opt out.** A caller who wants no chevron passes null to the prop. A default value only applies when the prop is undefined.
- **Wrappers only when filled.** Each wrapper div renders only when its slot has content. An empty slot leaves no stray padding or gap.

Slots do not replace every prop. Behaviour and state still belong in normal props such as onPress and disabled. Slots are for content.

---

## 4. Slots in Other Frameworks

Most frameworks have the same three ideas with different syntax.

| Framework | Default Slot | Named Slot | Slot With Data |
|---|---|---|---|
| React | The children prop | A prop holding elements | A function prop that returns elements |
| Vue | A slot tag with no name | A slot tag with a name | A scoped slot that binds data on the slot tag |
| Angular | An ng-content tag | ng-content with a select attribute | A template passed in and drawn with ngTemplateOutlet |
| Svelte 5 | The children snippet | Snippets passed as props | Snippets that take parameters |
| Web components | A slot element in the shadow root | A slot element with a name | Nothing built in |

Here is the same row as a Vue template. The `v-if` on `$slots.leading` keeps the wrapper out when the slot is empty. The chevron inside the trailing slot tag is its fallback.

```html
<template>
  <div class="row">
    <div v-if="$slots.leading" class="row-leading"><slot name="leading" /></div>
    <div class="row-title"><slot /></div>
    <div class="row-trailing"><slot name="trailing"><ChevronIcon /></slot></div>
  </div>
</template>

<ListRow>
  <template #leading><TestIcon name="blood" /></template>
  Complete Blood Count
  <template #trailing><DownloadButton /></template>
</ListRow>
```

---

## 5. Slots That Receive Data

Sometimes the component owns the data and the caller owns the look. A report list knows each report. The screen that uses it knows how a report should appear.

```html
<ReportList :reports="reports">
  <template #item="{ report }">
    <ListRow>{{ report.name }}</ListRow>
  </template>
</ReportList>
```

In React the same job is done by a function prop.

```js
<ReportList
  reports={reports}
  renderItem={(report) => <ListRow>{report.name}</ListRow>}
/>
```

Vue calls this a scoped slot. In React it is the render prop pattern from two lessons ago. Use it when the component decides which items appear and the caller decides how each one looks.

---

## 6. Reading Children Breaks Layouts

A component that only places its children is easy to trust. A component that counts or inspects them is not. React offers `Children.map` and `Children.count` for that job. The React docs list both among the legacy APIs because the results surprise people. They work on what the caller wrote and not on what finally renders.

| What the Caller Wrote | What Children.map Sees | Dividers Added by Index |
|---|---|---|
| A row hidden by a false condition | An empty node that still takes an index | A divider with no row after it |
| A component that renders two rows | One element | No divider between its two rows |
| Two rows wrapped in a fragment | One fragment | No divider between them |
| An array of rows | Each row separately | Correct dividers |

The fix is to stop asking the children questions.

- **Draw separators with CSS.** A sibling rule or a flex gap works on the rows that actually render.
- **Take data when you need to count.** If a component must know how many items it has then accept an array and render the rows itself.
- **Share state through context.** Parts that need to talk to their parent can use context the way compound components work.

```css
.section > .row + .row {
  border-top: 1px solid #e5e5e5;
}
```

> **Golden Rule**
> 
> Place children and never inspect them. When a component needs to count or reorder its items ask for an array of data instead.

---

## 7. A Real Story: The Row That Needed Seventeen Props

Bareilly sits in the Rohilkhand region of Uttar Pradesh. A diagnostic lab chain there runs collection centres across the city and in nearby towns such as Pilibhit and Badaun. Patients book tests and download reports from a web app that most of them open on their phones.

The app had one shared ListRow component. It started with an icon and a title and a subtitle. Over two years each new screen added a prop or two. Doctor photos brought leftImage. New packages brought titleBadge and isNew. Prices brought rightText and reports brought showDownload. A red fasting note under the title brought isFasting. By this year ListRow took seventeen props.

Then the reports team asked for two buttons on each report row. One shared the report and one downloaded the PDF. Developer Faizan Ali added an array prop named rightActions and a chipText prop for a Doctor reviewed label. On small phones the two buttons pushed the title into three lines. Testers found six mixes of props that drew the row wrong.

The same release had a second problem on the booking screen. Patients who did not need to fast saw two lines with nothing between them. The two home collection rows had no line between them at all. The Section card read its children and drew a divider ahead of each one except the first.

![Section draws a line before every child after the first. A hidden fasting row still takes an index so two lines appear with nothing between them. HomeCollectionRows counts as one child so its two rows have no line between them](../images/slots-and-children-patterns/story-bug.png)

*Section counted what the code said and not what the patient saw.*

Frontend lead Shalini Gangwar stopped adding props and changed the shape of both components.

> 💡 **Step by Step**
> 
> - She listed every ListRow prop and grouped them by the area of the row they filled.
> - The four areas became four slots named leading and children and meta and trailing.
> - The trailing slot fell back to a chevron when empty. Each wrapper rendered only when its slot had content.
> - Section stopped reading its children. A CSS sibling rule drew a line above any row that followed another row.
> - The report screen put the Share and Download buttons into trailing and the Doctor reviewed chip into meta.
> - The old props kept working for one release with a warning in development and were then removed.

![Seventeen props mapped to four slots. leftIcon and leftImage and leftIconColor became the leading slot on the left. title and titleBadge and isNew became the children slot for the title. subtitle and isFasting and subtitleColor became the meta slot under the title. rightText and rightIcon and showDownload became the trailing slot with a chevron fallback](../images/slots-and-children-patterns/story-fix.png)

*Each group of props became one slot.*

The report row with two buttons and a chip needed no new prop. ListRow went from seventeen props to six and four of them were slots. The stray lines disappeared because the CSS rule saw the rows that actually rendered.

---

## 8. Slots and Children in JavaScript

This demo uses plain objects as elements instead of React. It builds the slot based ListRow and tries its fallback. Then it renders the booking screen twice. The first Section adds lines by reading its children the way `Children.map` does. The second draws a line between rendered rows like the CSS rule.

The code needs Node.js 18 or newer and uses no packages.

```js
const h = (type, props = {}, ...children) => ({ type, props: { ...props, children } });
const icon = (name) => h("icon", { name });
const chip = (label) => h("chip", { label });
const button = (label) => h("button", { label });

function inline(node) {
  if (node === null || node === undefined || typeof node === "boolean") return "";
  if (typeof node === "string") return node;
  if (Array.isArray(node)) return node.map(inline).filter(Boolean).join(" ");
  if (node.type === "icon") return `(${node.props.name})`;
  if (node.type === "chip") return `<${node.props.label}>`;
  if (node.type === "button") return `[${node.props.label}]`;
  if (node.type === "chevron") return ">";
  return "";
}

function ListRow({ leading, children, meta, trailing = h("chevron") }) {
  const main = [inline(leading), inline(children)].filter(Boolean).join(" ");
  const lines = [`${main.padEnd(36)}${inline(trailing)}`.trimEnd()];
  if (meta) lines.push(`   ${inline(meta)}`);
  return { type: "row", lines };
}

function childrenMap(children, fn) {
  const out = [];
  let index = 0;
  const walk = (child) => {
    if (Array.isArray(child)) return child.forEach(walk);
    const node = child === undefined || typeof child === "boolean" ? null : child;
    const mapped = fn(node, index++);
    if (mapped !== null && mapped !== undefined) out.push(mapped);
  };
  walk(children);
  return out;
}

const LINE = { type: "line" };

function render(node) {
  if (node === null || node === undefined || typeof node === "boolean") return [];
  if (Array.isArray(node)) return node.flatMap(render);
  if (typeof node.type === "function") return render(node.type(node.props));
  if (node.type === "cssSection") {
    const rows = render(node.props.children);
    return [{ type: "title", text: node.props.title }, ...rows.flatMap((r, i) => (i > 0 && rows[i - 1].type === "row" ? [LINE, r] : [r]))];
  }
  return [node];
}

const print = (nodes) => nodes.map((n) => (n.type === "line" ? "   ------------------------------------------" : n.type === "title" ? `   ${n.text}` : n.lines.map((l) => `   ${l}`).join("\n"))).join("\n");

function IndexSection({ title, children }) {
  return [{ type: "title", text: title }, ...childrenMap(children, (child, i) => [i > 0 ? LINE : null, child])];
}
const CssSection = "cssSection";

const needsFasting = false;
const HomeCollectionRows = () => [
  h(ListRow, { leading: icon("home") }, "Home collection booked"),
  h(ListRow, { leading: icon("clock") }, "Sample pickup 7 to 8 AM"),
];
const screen = (Section) => h(Section, { title: "Tomorrow" },
  h(ListRow, { leading: icon("blood"), meta: chip("Doctor reviewed"), trailing: [button("Share"), button("PDF")] }, "Complete Blood Count"),
  needsFasting && h(ListRow, { leading: icon("fast") }, "Fasting needed for 10 hours"),
  h(HomeCollectionRows),
  h(ListRow, { leading: icon("rupee"), trailing: "Rs 499" }, "Thyroid profile"),
);

const CONFIG_PROPS = ["leftIcon", "leftIconColor", "leftImage", "title", "titleBadge", "isNew", "subtitle", "subtitleColor", "isFasting", "rightText", "rightTextColor", "rightIcon", "showChevron", "showDownload", "onDownload", "onPress", "disabled"];
const SLOT_PROPS = ["leading", "children", "meta", "trailing", "onPress", "disabled"];

console.log("1. Props on the old and new ListRow");
console.log(`   Config props  ${String(CONFIG_PROPS.length).padStart(2)}  ${CONFIG_PROPS.slice(0, 6).join(" ")} and ${CONFIG_PROPS.length - 6} more`);
console.log(`   Slot props    ${String(SLOT_PROPS.length).padStart(2)}  ${SLOT_PROPS.join(" ")}`);

console.log("\n2. The trailing slot and its fallback");
const cbc = { leading: icon("blood") };
console.log(`   trailing left out       ${print(render(h(ListRow, cbc, "Complete Blood Count"))).trim()}`);
console.log(`   trailing set to null    ${print(render(h(ListRow, { ...cbc, trailing: null }, "Complete Blood Count"))).trim()}`);
console.log(`   trailing with buttons   ${print(render(h(ListRow, { ...cbc, trailing: [button("Share"), button("PDF")] }, "Complete Blood Count"))).trim()}`);

const seen = childrenMap(screen(IndexSection).props.children, (c) => (c === null ? "an empty node" : c.type.name));
console.log(`\n3. Section that reads its children and adds a line before each one after the first`);
console.log(`   Children.map saw ${seen.length} children: ${seen.join(", ")}`);
console.log(print(render(screen(IndexSection))));

console.log("\n4. Section that draws a line between rendered rows like a CSS sibling rule");
console.log(print(render(screen(CssSection))));
```

Save the file as slots_demo.mjs and run `node slots_demo.mjs` in a terminal.

```plaintext
1. Props on the old and new ListRow
   Config props  17  leftIcon leftIconColor leftImage title titleBadge isNew and 11 more
   Slot props     6  leading children meta trailing onPress disabled

2. The trailing slot and its fallback
   trailing left out       (blood) Complete Blood Count        >
   trailing set to null    (blood) Complete Blood Count
   trailing with buttons   (blood) Complete Blood Count        [Share] [PDF]

3. Section that reads its children and adds a line before each one after the first
   Children.map saw 4 children: ListRow, an empty node, HomeCollectionRows, ListRow
   Tomorrow
   (blood) Complete Blood Count        [Share] [PDF]
      <Doctor reviewed>
   ------------------------------------------
   ------------------------------------------
   (home) Home collection booked       >
   (clock) Sample pickup 7 to 8 AM     >
   ------------------------------------------
   (rupee) Thyroid profile             Rs 499

4. Section that draws a line between rendered rows like a CSS sibling rule
   Tomorrow
   (blood) Complete Blood Count        [Share] [PDF]
      <Doctor reviewed>
   ------------------------------------------
   (home) Home collection booked       >
   ------------------------------------------
   (clock) Sample pickup 7 to 8 AM     >
   ------------------------------------------
   (rupee) Thyroid profile             Rs 499
```

Here is what each part of the code does.

1. **ListRow.** Takes leading and children and meta and trailing. Trailing falls back to a chevron when it is undefined.
2. **childrenMap.** Follows the documented rules of `Children.map`. Arrays are flattened and empty nodes still count. Elements are not looked inside.
3. **IndexSection.** Adds a line in front of each child except the first. This is the Section from the story.
4. **render.** Turns elements into rows. Its cssSection case adds a line between two rendered rows like a sibling selector.
5. **screen.** The booking screen with a hidden fasting row and a component that renders two rows.

The second block shows the fallback at work. Leaving trailing out gives a chevron and passing null removes it. In the third block `Children.map` sees four children and one of them is an empty node. The result is two lines in a row and no line between the two home collection rows. The last block draws one line between each pair of rows because it looks at what rendered.

Try these changes yourself.

1. Set needsFasting to true and see the double line in the third block disappear.
2. Wrap two ListRow calls in an array instead of a component and compare the dividers.
3. Give ListRow a fallback for leading that shows a default test icon.

---

## 9. Common Mistakes

These mistakes turn simple content components into a pile of special cases.

- Adding a config prop such as rightText for every new kind of content.
- Rendering a wrapper with padding even when its slot is empty.
- Giving a slot a fallback with no way for the caller to remove it.
- Counting or mapping children to add dividers or numbers.
- Putting behaviour such as click handlers into slots instead of normal props.
- Using a scoped slot or function prop when plain children would do the job.

---

## 10. Interview Questions

These questions check whether you can design how a component accepts content.

| Question | Short Answer |
|---|---|
| What is children in React? | A prop that holds whatever the caller writes between the tags. It acts as the default slot. |
| What is a named slot? | A named place for content. In React it is a prop that takes elements. In Vue it is a slot tag with a name. |
| What is fallback content? | Content the component shows in a slot that nobody filled. |
| Why prefer slot props over config props? | A slot accepts any element so the component does not need a new prop for every new need. |
| What is a scoped slot? | A slot that receives data from the component. React does the same with a function prop. |
| Why avoid counting children? | Fragments and components count as one and empty nodes still count. The numbers do not match what renders. |
| How do you add dividers between rows safely? | Use a CSS sibling rule or a gap. Or accept an array of items and render the rows yourself. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Children is the default slot and holds whatever sits between the tags.
- Named slots let one component accept content in several places.
- In React a named slot is just a prop whose value is JSX.
- Give slots a fallback and render wrappers only when a slot is filled.
- Scoped slots and function props let the component own the data and the caller own the look.
- Place children and never count or inspect them.

The next lesson **Polymorphic Components** shows how one component can render as a button or a link or any other element while keeping the same look.
