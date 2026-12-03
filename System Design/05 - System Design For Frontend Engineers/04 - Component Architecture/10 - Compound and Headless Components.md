# Compound and Headless Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/compound-and-headless-components

Some components only make sense as a group. A tab strip needs tabs and panels. A dropdown needs a trigger and a list and its options. You can build such a widget as one component with a long list of props. You can also ship the parts separately and let them share state behind the scenes. That second approach is a **compound component**. A **headless component** goes one step further. It ships the behaviour and the accessibility rules with no markup or styles at all. The team that uses it draws everything.

![Compound components keep the state in Tabs and share it so Tab and TabPanel read it from context and the caller arranges the parts freely. Headless components keep state and keys and ARIA in a useTabs hook while you write every tag and class so one behaviour can have many looks](../images/compound-and-headless-components/overview.png)

*Two ways to split a widget. Compound splits the parts. Headless splits the look from the behaviour.*

This lesson explains how compound components share state and why context beats cloning children. It then covers headless components and the prop getter pattern. It ends with how to choose between the levels. You will read how an insurance broker in Belagavi shipped a Claims tab that ignored every tap. A demo then builds the broken version and the fixed one and runs one headless hook under two different looks.

---

## 1. Understanding Compound and Headless Components

These words come up whenever a team builds widgets made of several parts.

- **Compound component:** A set of components that work together as one widget and share state the caller never sees. Tabs with Tab and TabPanel is the best known example.
- **Implicit state:** State the parent holds and the parts read without the caller passing it by hand.
- **Context:** React's way to hand a value to every component below a provider at any depth.
- **Headless component:** A component or hook that provides behaviour and state and accessibility but renders nothing of its own.
- **Prop getter:** A function such as getTabProps that returns the props an element needs. You spread them on your own markup.
- **Unstyled primitive:** A component that renders real elements with full behaviour but ships no CSS.
- **Roving tabindex:** A keyboard pattern where only the active item is reachable with the Tab key and arrow keys move between items.

> 💡 **Think of It Like This**
> 
> Think about the lift in a tall apartment block. There is a panel of buttons inside the cabin and a call button on every floor. None of these buttons decides anything alone. They all report to one controller in the machine room. Press 7 inside the cabin and the controller adds that stop. Press the call button on the ground floor and it adds that stop to the same list.
> 
> The lift company sells that controller to very different buildings. A hospital wants a wide steel cabin that fits a stretcher. A mall wants glass walls and mirrors. The controller does not care. It handles which floor comes next and when the doors open and what the alarm button does. Designing the cabin is the builder's job.
> 
> **The buttons that share one hidden controller are compound components. The controller sold without any cabin is a headless component. The cabin each building designs is your own markup and CSS.**

---

## 2. How Compound Components Share State

HTML already has compound components. A select element holds option elements. Neither is useful alone and the select tracks the chosen option without any help from you. Compound components bring the same idea to your own widgets.

```js
const TabsContext = createContext(null);

function Tabs({ defaultValue, children }) {
  const [value, setValue] = useState(defaultValue);
  const shared = useMemo(() => ({ value, setValue }), [value]);
  return <TabsContext.Provider value={shared}>{children}</TabsContext.Provider>;
}

function Tab({ value, children }) {
  const tabs = useContext(TabsContext);
  if (!tabs) throw new Error("Tab must be used inside Tabs");
  return (
    <button role="tab" aria-selected={tabs.value === value} onClick={() => tabs.setValue(value)}>
      {children}
    </button>
  );
}

function TabPanel({ value, children }) {
  const tabs = useContext(TabsContext);
  return tabs.value === value ? <div role="tabpanel">{children}</div> : null;
}
```

The caller only arranges the parts. Nobody passes the active tab or a click handler to each Tab by hand.

```js
<Tabs defaultValue="cover">
  <TabList>
    <Tab value="cover">Cover</Tab>
    <Tab value="addons">Add ons</Tab>
    <Tooltip text="Cashless repair at partner garages">
      <Tab value="claims">Claims</Tab>
    </Tooltip>
  </TabList>
  <TabPanel value="cover">...</TabPanel>
</Tabs>
```

![Tabs holds the active tab and renders TabList and TabPanel. TabList holds a Tooltip or any other wrapper and the Tab sits inside it. Both Tab and TabPanel read value and onChange from one shared context](../images/compound-and-headless-components/context-tree.png)

*The parts find the state through context at any depth.*

Because the parts find the state through context they can sit at any depth. The caller can wrap a Tab in a tooltip or put a badge between two tabs. The guard inside Tab turns a misplaced part into a clear error instead of a dead button. Radix UI ships its tabs as Tabs.Root and Tabs.List and Tabs.Trigger and Tabs.Content. Headless UI uses the same shape with its own names.

---

## 3. Context Beats Cloning Children

Before hooks many libraries built compound components another way. The parent walked over its direct children and copied each one with extra props.

```js
function OldTabs({ active, onSelect, children }) {
  return (
    <div role="tablist">
      {Children.map(children, (child, i) =>
        cloneElement(child, { selected: i === active, onClick: () => onSelect(i) })
      )}
    </div>
  );
}
```

It works until somebody changes the shape of the children.

![Tabs clones each direct child. A Tooltip receives onClick and selected and ignores props it does not know. The Tab inside gets nothing so a tap does nothing](../images/compound-and-headless-components/clone-break.png)

*Cloning only reaches one level down.*

| Situation | Cloning Children | Shared Context |
|---|---|---|
| A wrapper around one part | Props land on the wrapper and the part gets none | The part finds the state at any depth |
| Parts added only for some users | Index based selection shifts when a part is missing | Each part carries its own value |
| A part split into its own component | The new component must forward every injected prop | Nothing to forward |
| A part used outside the group | Renders but does nothing | Can throw a clear error |

The React docs now list Children and cloneElement among the legacy APIs. They warn that code built on cloneElement is fragile. Reach for context first.

---

## 4. Headless Components

Compound components let callers arrange the parts. They usually still ship a look. A headless component drops the look and keeps only the hard parts.

- **State.** Which tab is active or which option is highlighted.
- **Keyboard.** Arrow keys and Home and End and Escape and typing to jump.
- **Focus.** Where focus goes when the widget opens or closes.
- **ARIA.** The roles and states a screen reader needs to describe the widget.
- **Edge cases.** Disabled items and wrapping at the ends and closing on an outside click.

Headless libraries come in two shapes. Both leave the styling to you.

- **Headless Hooks**: Downshift and TanStack Table and the React Aria hooks give you state plus the props or helpers for your own elements. You render every element yourself. This gives the most freedom and the most markup to write.
- **Unstyled Components**: Radix Primitives and Headless UI render real elements with behaviour already wired in. You add classes. This is less work but the element structure is mostly decided for you.

Here is a small headless tabs hook built on prop getters. It follows the WAI ARIA tabs pattern.

```js
function useTabs({ ids, defaultIndex = 0 }) {
  const [active, setActive] = useState(defaultIndex);
  const refs = useRef([]);

  function move(next) {
    const i = (next + ids.length) % ids.length;
    setActive(i);
    refs.current[i]?.focus();
  }

  function onKeyDown(event) {
    if (event.key === "ArrowRight") move(active + 1);
    if (event.key === "ArrowLeft") move(active - 1);
    if (event.key === "Home") move(0);
    if (event.key === "End") move(ids.length - 1);
  }

  return {
    active,
    getListProps: () => ({ role: "tablist" }),
    getTabProps: (i) => ({
      role: "tab",
      id: `tab-${ids[i]}`,
      "aria-selected": i === active,
      "aria-controls": `panel-${ids[i]}`,
      tabIndex: i === active ? 0 : -1,
      onClick: () => setActive(i),
      onKeyDown,
      ref: (node) => (refs.current[i] = node),
    }),
    getPanelProps: (i) => ({
      role: "tabpanel",
      id: `panel-${ids[i]}`,
      "aria-labelledby": `tab-${ids[i]}`,
      hidden: i !== active,
    }),
  };
}
```

![useTabs gives the behaviour. It holds the active tab state and the arrow and Home and End keys and the role and aria attributes. The agent portal draws dense text tabs and the customer site draws pill tabs with icons from the same hook](../images/compound-and-headless-components/headless-split.png)

*The hook owns the behaviour. Each product owns its look.*

A good prop getter also accepts props from the caller. If you pass your own onKeyDown it runs both handlers instead of letting one replace the other. Downshift made this pattern popular.

---

## 5. Choosing the Right Level

These are not rival ideas. Many design systems stack them in layers.

| Level | What You Get | What You Write | Good For |
|---|---|---|---|
| Styled component | A finished look and behaviour | Props only | Most screens inside one product |
| Styled compound parts | Finished parts you arrange | The arrangement | Layouts that change from screen to screen |
| Unstyled primitives | Behaviour and real elements | All the CSS | A design system with its own look |
| Headless hook | State and keys and ARIA | Every element and class | Unusual widgets such as a data grid |

A common setup puts a headless layer at the bottom and styled compound parts on top. Product teams use the styled parts. The design system team owns the layer below and fixes each keyboard or focus bug there once.

> **Golden Rule**
> 
> Share behaviour once and let each product own its look. Copying a component to restyle it splits the behaviour into two versions that drift apart.

---

## 6. A Real Story: The Claims Tab That Ignored Every Tap

Belagavi sits in north Karnataka close to the borders with Maharashtra and Goa. An insurance broking startup there sells motor insurance for bikes and cars. Agents in small towns use a dense web portal to quote and sell policies. Customers also buy directly on a public website. Both show a policy page with four tabs named Cover and Add ons and Claims and Documents.

Frontend lead Vinayak Hiremath had built one Tabs component that cloned its direct children to inject the selected state and a click handler. The customer site team wanted rounded pill tabs with icons. They copied the Tabs file into their own folder and restyled it. The copy dropped the arrow key handler and the aria selected attribute along the way.

Then the product team asked for a tooltip on the Claims tab saying that repairs were cashless at partner garages. Developer Roopa Angadi wrapped that Tab in the shared Tooltip component. On both sites the Claims tab stopped switching. Customers tapped it and nothing changed. The call centre took a week of calls from people asking how to file a claim. Around the same time an agent in Gokak who uses a screen reader wrote in. On the customer site the tabs were announced as plain buttons and he could not tell which one was open.

Vinayak decided to fix the component and not each call site.

> 💡 **Step by Step**
> 
> - He rebuilt Tabs as compound components that read one shared context instead of cloning children.
> - Tab and TabPanel now threw a clear error when placed outside Tabs.
> - The state and the keyboard handling and the aria attributes moved into a headless useTabs hook.
> - The agent portal and the customer site each wrote their own markup over that one hook.
> - The copied Tabs file was deleted from the customer site.
> - A test pressed arrow keys on both looks and checked that aria selected followed the active tab.

![Before the fix Tabs cloned its direct children so Claims inside a Tooltip ignored every tap. The customer site had copied the file to restyle it and the copy lost arrow keys and aria selected. After the fix the parts read one shared context and Tab works inside any wrapper. Both sites draw over one useTabs hook so keys and ARIA live in one place](../images/compound-and-headless-components/story-fix.png)

*One context for the parts and one hook for the behaviour.*

The tooltip worked on the next release and the claim calls stopped. The agent in Gokak heard which tab was selected on both sites. Later the team added a fifth tab for renewals. It needed one new Tab and one new TabPanel and no change to the hook.

---

## 7. Both Patterns in JavaScript

This demo uses plain objects as elements and a tiny renderer instead of React. It builds the cloning Tabs and the context Tabs from the story and clicks Claims with and without a Tooltip around it. Then it runs one headless hook under two different looks.

The code needs Node.js 18 or newer and uses no packages.

```js
const h = (type, props, ...children) => ({ type, props: { ...props, children } });
const Provider = Symbol("Provider");

function render(node, ctx = {}) {
  if (node === null || node === undefined || node === false) return [];
  if (Array.isArray(node)) return node.flatMap((n) => render(n, ctx));
  if (typeof node === "string") return [node];
  if (node.type === Provider) return render(node.props.children, { ...ctx, ...node.props.value });
  if (typeof node.type === "function") return render(node.type(node.props, ctx), ctx);
  return [{ tag: node.type, props: node.props, children: render(node.props.children, ctx) }];
}

const textOf = (n) => (typeof n === "string" ? n : n.children.map(textOf).join(""));
const buttons = (nodes) => nodes.flatMap((n) => (typeof n === "string" ? [] : n.tag === "button" ? [n] : buttons(n.children)));
const show = (nodes) => buttons(nodes).map((b) => (b.props["aria-selected"] ? `[${textOf(b)}*]` : `[${textOf(b)}]`)).join(" ");
function click(nodes, label) {
  const target = buttons(nodes).find((b) => textOf(b) === label);
  if (!target.props.onClick) return "nothing happened";
  target.props.onClick();
  return "switched";
}

const Tooltip = ({ text, children }) => h("span", { title: text }, ...children);

function OldTabs({ active, onSelect, children }) {
  const cloned = children.map((child, i) => ({ ...child, props: { ...child.props, selected: i === active, onClick: () => onSelect(i) } }));
  return h("div", { role: "tablist" }, ...cloned);
}
const OldTab = ({ selected, onClick, children }) => h("button", { "aria-selected": Boolean(selected), onClick }, ...children);

function Tabs({ value, onChange, children }) {
  return h(Provider, { value: { tabs: { value, onChange } } }, h("div", { role: "tablist" }, ...children));
}
function Tab({ value, children }, ctx) {
  if (!ctx.tabs) throw new Error("Tab must be used inside Tabs");
  return h("button", { "aria-selected": ctx.tabs.value === value, onClick: () => ctx.tabs.onChange(value) }, ...children);
}

function runOld(wrapClaims) {
  const state = { active: 0 };
  const claims = h(OldTab, {}, "Claims");
  const app = () => render(h(OldTabs, { active: state.active, onSelect: (i) => (state.active = i) },
    h(OldTab, {}, "Cover"), h(OldTab, {}, "Add ons"), wrapClaims ? h(Tooltip, { text: "How to file a claim" }, claims) : claims));
  const result = click(app(), "Claims");
  return `${result.padEnd(17)}${show(app())}`;
}

function runContext(wrapClaims) {
  const state = { value: "cover" };
  const claims = h(Tab, { value: "claims" }, "Claims");
  const app = () => render(h(Tabs, { value: state.value, onChange: (v) => (state.value = v) },
    h(Tab, { value: "cover" }, "Cover"), h(Tab, { value: "addons" }, "Add ons"), wrapClaims ? h(Tooltip, { text: "How to file a claim" }, claims) : claims));
  const result = click(app(), "Claims");
  return `${result.padEnd(17)}${show(app())}`;
}

console.log("1. Tabs that clone their children and inject props");
console.log(`   Click Claims                     ${runOld(false)}`);
console.log(`   Click Claims inside a Tooltip    ${runOld(true)}`);

console.log("\n2. Compound Tabs that share state through context");
console.log(`   Click Claims                     ${runContext(false)}`);
console.log(`   Click Claims inside a Tooltip    ${runContext(true)}`);
try {
  render(h(Tab, { value: "cover" }, "Cover"));
} catch (err) {
  console.log(`   Tab placed outside Tabs          error "${err.message}"`);
}

function useTabs(ids, start = 0) {
  let active = start;
  const moves = { ArrowRight: (i) => i + 1, ArrowLeft: (i) => i - 1, Home: () => 0, End: () => ids.length - 1 };
  return {
    active: () => active,
    press: (key) => (active = (moves[key](active) + ids.length) % ids.length),
    tabProps: (i) => ({ role: "tab", id: `tab-${ids[i]}`, "aria-selected": i === active, "aria-controls": `panel-${ids[i]}`, tabindex: i === active ? 0 : -1 }),
  };
}

const attrs = (p) => Object.entries(p).map(([k, v]) => `${k}="${v}"`).join(" ");
const LABELS = ["Cover", "Add ons", "Claims", "Documents"];
const IDS = ["cover", "addons", "claims", "documents"];
const looks = {
  "Agent portal ": (t, i) => `<button class="tab-sm" ${attrs(t.tabProps(i))}>${LABELS[i]}</button>`,
  "Customer site": (t, i) => `<button class="pill" ${attrs(t.tabProps(i))}><img src="${IDS[i]}.svg" alt="">${LABELS[i]}</button>`,
};

console.log("\n3. One headless useTabs hook and two looks");
const KEYS = ["ArrowRight", "ArrowRight", "End", "ArrowRight", "Home", "ArrowLeft"];
for (const [name, draw] of Object.entries(looks)) {
  const t = useTabs(IDS);
  console.log(`   ${name}  ${draw(t, 0)}`);
}
console.log(`   Keys pressed   ${KEYS.join(" ")}`);
for (const name of Object.keys(looks)) {
  const t = useTabs(IDS);
  const trail = KEYS.map((k) => (t.press(k), LABELS[t.active()]));
  console.log(`   ${name}  ${trail.join(" > ")}`);
}
```

Save the file as compound_tabs.mjs and run `node compound_tabs.mjs` in a terminal.

```plaintext
1. Tabs that clone their children and inject props
   Click Claims                     switched         [Cover] [Add ons] [Claims*]
   Click Claims inside a Tooltip    nothing happened [Cover*] [Add ons] [Claims]

2. Compound Tabs that share state through context
   Click Claims                     switched         [Cover] [Add ons] [Claims*]
   Click Claims inside a Tooltip    switched         [Cover] [Add ons] [Claims*]
   Tab placed outside Tabs          error "Tab must be used inside Tabs"

3. One headless useTabs hook and two looks
   Agent portal   <button class="tab-sm" role="tab" id="tab-cover" aria-selected="true" aria-controls="panel-cover" tabindex="0">Cover</button>
   Customer site  <button class="pill" role="tab" id="tab-cover" aria-selected="true" aria-controls="panel-cover" tabindex="0"><img src="cover.svg" alt="">Cover</button>
   Keys pressed   ArrowRight ArrowRight End ArrowRight Home ArrowLeft
   Agent portal   Add ons > Claims > Documents > Cover > Cover > Documents
   Customer site  Add ons > Claims > Documents > Cover > Cover > Documents
```

Here is what each part of the code does.

1. **render.** A tiny renderer. Function components receive a context object as a second argument. A Provider element adds values to it for everything below.
2. **OldTabs.** Copies each direct child with selected and onClick added. This is the cloning approach.
3. **Tabs and Tab.** Share the value and onChange through context. Tab throws when no Tabs sits above it.
4. **useTabs.** A headless hook that handles the four movement keys and returns the aria attributes for each tab.
5. **looks.** Two renderers that draw different markup from the same tab props.

The cloned Tabs switch fine until Claims sits inside a Tooltip. Then the click does nothing because onClick landed on the Tooltip. The context version switches in both cases. A Tab placed outside Tabs fails loudly with a clear message. In the last block both looks print the same aria attributes and land on the same tab after every key.

Try these changes yourself.

1. Make Tooltip pass its extra props to its child and see the cloned Tabs work again. Then wrap Claims in a second wrapper.
2. Add a disabled tab to useTabs and make the arrow keys skip it.
3. Add a third look for a mobile app that draws the tabs as a bottom bar.

---

## 8. Common Mistakes

These mistakes show up in most homegrown widget libraries.

- Cloning children to inject props so any wrapper breaks the widget.
- Letting a part render silently outside its group instead of throwing a clear error.
- Passing a new context object on every render so every part redraws on any change.
- Writing a headless hook that holds state but forgets keyboard support and ARIA.
- Copying a component file to give it a new look.
- Choosing a headless hook for a simple button where a styled component is enough.

---

## 9. Interview Questions

These questions check whether you can explain how widgets made of parts are built.

| Question | Short Answer |
|---|---|
| What is a compound component? | A group of components that form one widget and share hidden state. Tabs with Tab and TabPanel is the usual example. |
| How do the parts share state? | Through context provided by the parent so any part at any depth can read it. |
| Why is cloning children fragile? | It only reaches direct children. A wrapper or a split component receives the props instead of the part. |
| What is a headless component? | Behaviour and state and accessibility with no look of its own. The caller draws everything. |
| What is a prop getter? | A function that returns the props an element needs such as role and aria attributes and handlers. You spread them on your own element. |
| Headless hook or unstyled component? | A hook gives full control over markup. An unstyled component wires the elements for you and you add the CSS. |
| When would you choose headless? | When several products need the same behaviour with different looks or when a widget is too unusual for a styled library. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Compound components are parts of one widget that share hidden state.
- Share that state through context and not by cloning children.
- Guard each part so it fails loudly outside its group.
- Headless components ship behaviour and keys and ARIA with no look.
- Prop getters hand the right props to markup you write yourself.
- Stack the layers with headless at the bottom and styled parts on top.

The next lesson **Slots and Children Patterns** looks at the different ways a component can accept content from its caller.
