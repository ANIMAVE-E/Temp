# Props vs State vs Context

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/props-vs-state-vs-context

Every component gets its data from somewhere. In React and most other frameworks there are three main sources. **Props** are handed down by the parent. **State** is memory the component keeps for itself. **Context** is a value offered by a provider higher up that any component below it can read. Picking the wrong one rarely crashes anything. It shows up later as a screen that ignores an update or a tablet that lags on every key press.

![Props are handed down by the parent and are read only for the child. State is owned by the component itself and changed through its setter. Context is offered by a provider above and read by any component below](../images/props-vs-state-vs-context/overview.png)

*Three sources of data for every component.*

This lesson compares the three and gives you a short set of questions for choosing between them. It looks at what context really costs and at the most common mistake people make with props. You will read how a restaurant group in Udupi billed airport customers at town prices. A demo then reproduces both of its bugs in plain JavaScript.

---

## 1. Understanding Props, State and Context

These words come up in every discussion about where data should live inside a component.

- **Props:** Inputs a parent passes to a child. The child reads them and never changes them.
- **State:** Values a component keeps between renders and changes through a setter. Changing state redraws that component and its children.
- **Context:** A value placed by a provider that any component below can read without it being passed through every level.
- **Provider:** The component that supplies a context value to everything inside it.
- **Rerender:** Running a component function again so the framework can work out what changed on screen.
- **Derived value:** Something you can compute from props or state. It needs no storage of its own.

> 💡 **Think of It Like This**
> 
> Think about a joint family on a Sunday morning. Before you leave for the market your aunt hands you a shopping list. You follow it. You do not rewrite her list. That list is props.
> 
> In your pocket is a small notebook where you tick off items and note what you spent. Only you write in it and it changes as you shop. That notebook is state.
> 
> At home the WiFi works in every room. Nobody runs a cable to each person. Your cousin on the terrace and your grandfather in the hall both use it. When someone changes the password though every phone in the house drops off and has to reconnect. That WiFi is context.
> 
> **Now imagine the family changed the WiFi password every time the dinner menu changed. Every phone would reconnect ten times an evening. That is what happens when fast changing data goes into context.**

---

## 2. The Three Side by Side

The quickest way to see the difference is to compare the three on the same questions.

| Aspect | Props | State | Context |
|---|---|---|---|
| Who sets it | The parent | The component itself | A provider above |
| Who may change it | Only the parent by passing a new value | The component through its setter | The provider by passing a new value |
| Who can see it | The child that receives it | The component and whatever it passes down | Every reader below the provider |
| What redraws on a change | That child | The component and its children | Every component that reads it |
| Good examples | A dish to show and an onSelect callback | Text in a box and whether a menu is open | The logged in user and the language and the theme |

Notice that context does not store anything by itself. The value still lives in some component's state and that component is usually the provider. Context is only a delivery route that skips the levels in between.

---

## 3. Choosing Between Them

Four questions in a fixed order settle almost every value on a screen.

![If a value can be computed from other values compute it while rendering. If this component owns and changes it use state. If many components far apart need it use context. Otherwise pass it as a prop from its owner](../images/props-vs-state-vs-context/decision.png)

*Ask in this order and stop at the first yes.*

Here is how the questions play out on a restaurant billing screen.

- The bill total can be computed from the items and their prices. It is derived and needs no storage.
- The text in the order notes box is owned and changed by the notes panel. It is state.
- The current outlet is read by the header and the menu and the bill. It changes rarely. It fits context.
- A dish card's name and price come from the menu that renders it. They are props.

---

## 4. What Context Really Costs

Context feels free because it removes props from the code. The cost shows up at run time.

![A provider receives a value. If Object.is says it is the same as the last one nothing rerenders. If it is different every reader below rerenders and that includes readers wrapped in memo](../images/props-vs-state-vs-context/context-cost.png)

*A changed context value reaches every reader.*

React compares the old and the new value with `Object.is`. A new object with the same fields still counts as a change. Wrapping a reader in `memo` does not stop it either. So keep context cheap with these habits.

- **Split contexts by how often they change.** The outlet and the language change rarely. Order notes change on every key.
- **Keep fast values close.** Typed text and open menus belong in state near the components that use them.
- **Memoize the value.** Wrap the value object in `useMemo` so a provider rerender does not create a fresh object every time.
- **Read context low in the tree.** A small leaf that reads it redraws less than a big parent that reads it.

> **Golden Rule**
> 
> Put a value in context because many distant components need it and it changes rarely. Never because passing a prop felt like extra typing.

---

## 5. The Prop Copied Into State

The most common mistake with props looks harmless. A component copies a prop into its own state.

```js
function MenuPanel({ outlet }) {
  const [current] = useState(outlet);
  return <PriceList outlet={current} />;
}
```

`useState` reads its argument only on the first render. When the parent later passes a different outlet the copy stays as it was. The panel now shows the old outlet for as long as it stays on screen.

```js
function MenuPanel({ outlet }) {
  return <PriceList outlet={outlet} />;
}

<OrderNotes key={orderId} initialText={savedNote} />
```

The fix is to read the prop directly. Sometimes you do want local state that starts from a prop such as a draft note. Then give the component a key. When the key changes the framework throws away the old instance and its state starts again from the new prop.

- **Copy the Prop**: The child keeps a private copy from the first render. Later changes from the parent are ignored. Two parts of the screen can disagree without any error.
- **Read the Prop**: The child reads the prop on every render. A change in the parent shows up at once. A key resets local state when a truly fresh start is needed.

---

## 6. A Real Story: Town Prices at the Airport

Udupi on the Karnataka coast gave its name to a whole style of vegetarian restaurant. A family run group there has outlets near Car Street and in Manipal and one at Mangaluru airport. Captains take orders on budget Android tablets and the kitchen gets each order at once.

Area manager Raghav Bhat carries one tablet between outlets and switches the outlet from the header. One evening at the airport the tablet billed every masala dosa at ₹70 instead of ₹140. Raghav had switched from Car Street an hour earlier. The header said Airport. The menu panel still used Car Street prices because it had copied the outlet into its own state when it first appeared.

![The header switched to Airport and MenuPanel got Airport as a prop. Its own state still held Car Street so a masala dosa was billed at ₹70 and not ₹140](../images/props-vs-state-vs-context/story-bug.png)

*The prop changed but the private copy did not.*

Captains had a second complaint. The tablet froze while they typed notes such as no onion please. The whole app read one AppContext that held the outlet and the open order and its notes. Every key press created a new value and all two hundred menu cards redrew on every letter. Operations head Ganesh Upadhya gave frontend developer Shreya Kamath two days to fix both problems.

> 💡 **Step by Step**
> 
> - She listed every value the billing screen used with who changed it and who read it.
> - The menu panel stopped copying the outlet. It read the prop on every render so prices followed the header at once.
> - The single AppContext was split. The outlet and the captain's session went into small contexts that seldom change.
> - The open order and its notes moved into state inside the order panel where they were used.
> - Each context value was wrapped in useMemo so a provider rerender no longer made new objects.
> - The bill total was computed from the items and the current outlet's prices instead of being stored.

![The selected outlet lives in a small OutletContext that rarely changes. The captain lives in a session context set at login. The open order and its notes are state inside the order panel. Dish prices are read from the outlet on every render. The bill total is computed from items and prices](../images/props-vs-state-vs-context/story-fix.png)

*Every value got the home that matches how it changes.*

Typing a note went from about three thousand component renders to forty five. Airport bills showed airport prices from the very first tap after Raghav switched outlets. Most of the fix was deleting code rather than adding it.

---

## 7. Both Bugs in Plain JavaScript

This demo copies the rules React follows into a few small functions. It shows the copied prop first. Then it counts renders while a captain types a note under one big context and under the split design. The counts include only the renders that context and state cause. It assumes the provider passes its children through unchanged which is a common pattern.

The code needs Node.js 18 or newer and uses no packages.

```js
const PRICE = { "Car Street": 70, Airport: 140 };

function instance(component) {
  const slots = [];
  let first = true;
  const useState = (initial) => {
    if (first) slots.push(initial);
    return [slots[0], (next) => (slots[0] = next)];
  };
  return (props) => {
    const out = component(props, useState);
    first = false;
    return out;
  };
}

function DosaCopied({ outlet }, useState) {
  const [copy] = useState(outlet);
  return `₹${PRICE[copy]}`;
}

function DosaFromProps({ outlet }) {
  return `₹${PRICE[outlet]}`;
}

const copied = instance(DosaCopied);
const fromProps = instance(DosaFromProps);
console.log("Masala dosa price after the manager switches outlet");
for (const outlet of ["Car Street", "Airport"]) {
  console.log(`  outlet ${outlet.padEnd(11)} prop copied into state ${copied({ outlet }).padEnd(5)} prop read directly ${fromProps({ outlet })}`);
}

let renders = {};
const bump = (name, n = 1) => (renders[name] = (renders[name] ?? 0) + n);

function createContext(value) {
  return { value, readers: [] };
}

function provide(ctx, next) {
  if (Object.is(ctx.value, next)) return;
  ctx.value = next;
  for (const reader of ctx.readers) reader();
}

const MENU_ITEMS = 200;
const Header = () => bump("Header");
const MenuItem = () => bump("MenuItem");
const MenuGrid = () => {
  bump("MenuGrid");
  for (let i = 0; i < MENU_ITEMS; i++) MenuItem();
};
const NotesBox = () => bump("NotesBox");
const BillTotal = () => bump("BillTotal");

const NOTE = "no onion please";
const total = () => Object.values(renders).reduce((a, b) => a + b, 0);
const show = (label) => console.log(`  ${label.padEnd(34)}${String(total()).padStart(5)} renders   ${Object.entries(renders).map(([k, v]) => `${k} ${v}`).join(", ")}`);

console.log(`\nTyping "${NOTE}" (${NOTE.length} keys) into the order notes`);

const App = createContext({ outlet: "Car Street", notes: "" });
App.readers = [Header, MenuGrid, NotesBox, BillTotal];
renders = {};
for (const key of NOTE) provide(App, { ...App.value, notes: App.value.notes + key });
show("One AppContext with everything");

const Outlet = createContext("Car Street");
Outlet.readers = [Header, MenuGrid];
let notes = "";
const CartPanel = () => {
  bump("CartPanel");
  NotesBox();
  BillTotal();
};
const setNotes = (next) => {
  if (Object.is(notes, next)) return;
  notes = next;
  CartPanel();
};
renders = {};
for (const key of NOTE) setNotes(notes + key);
show("OutletContext plus cart state");

console.log("\nSwitching the outlet once");
renders = {};
provide(App, { ...App.value, outlet: "Airport" });
show("One AppContext with everything");
renders = {};
provide(Outlet, "Airport");
show("OutletContext plus cart state");

console.log("\nProviding the same outlet again");
renders = {};
provide(Outlet, "Airport");
show("Same string so Object.is is true");
renders = {};
provide(App, { ...App.value });
show("New object with the same fields");
```

Save the file as props_state_context.mjs and run `node props_state_context.mjs` in a terminal.

```plaintext
Masala dosa price after the manager switches outlet
  outlet Car Street  prop copied into state ₹70   prop read directly ₹70
  outlet Airport     prop copied into state ₹70   prop read directly ₹140

Typing "no onion please" (15 keys) into the order notes
  One AppContext with everything     3060 renders   Header 15, MenuGrid 15, MenuItem 3000, NotesBox 15, BillTotal 15
  OutletContext plus cart state        45 renders   CartPanel 15, NotesBox 15, BillTotal 15

Switching the outlet once
  One AppContext with everything      204 renders   Header 1, MenuGrid 1, MenuItem 200, NotesBox 1, BillTotal 1
  OutletContext plus cart state       202 renders   Header 1, MenuGrid 1, MenuItem 200

Providing the same outlet again
  Same string so Object.is is true      0 renders   
  New object with the same fields     204 renders   Header 1, MenuGrid 1, MenuItem 200, NotesBox 1, BillTotal 1
```

Here is what each part of the code does.

1. **instance.** A tiny stand in for a framework. It keeps state slots for one component and uses the initial value only on the first render just like useState.
2. **DosaCopied and DosaFromProps.** The buggy menu price and the fixed one.
3. **createContext and provide.** A context with a list of readers. provide compares the values with Object.is and redraws every reader when they differ.
4. **MenuGrid.** A reader that also redraws its 200 menu items.
5. **setNotes.** State inside CartPanel. Only CartPanel and its two children redraw.

The copied prop stays stuck at ₹70. Fifteen key presses under one AppContext cause 3,060 renders. Split contexts and local state bring that down to 45. Switching outlets costs about the same in both designs and that is fine because it happens a few times a day. The last block shows why memoizing matters. The same string causes no renders at all. A new object with identical fields still redraws everything.

Try these changes yourself.

1. Set MENU_ITEMS to 500 and compare the two designs again.
2. Add BillTotal to the readers of Outlet and see what an outlet switch costs now.
3. Make provide skip objects whose fields are all equal and watch the last line drop to zero.

---

## 8. Common Mistakes

These mistakes cause most of the confusion between the three.

- Copying a prop into state and expecting it to follow the parent.
- Keeping a value in state when it can be computed from props.
- Putting fast changing values such as typed text into a shared context.
- Using one giant context for everything the app knows.
- Creating a fresh context value object on every render of the provider.
- Using context just to skip one or two levels of props.

---

## 9. Interview Questions

These questions check whether the difference is clear in your head.

| Question | Short Answer |
|---|---|
| What is the difference between props and state? | Props come from the parent and are read only. State belongs to the component and changes through its setter. |
| Can a child change its own props? | No. It asks the parent to change them through a callback. |
| What happens when a context value changes? | Every component that reads it rerenders even when wrapped in memo. |
| How does React decide that a context value changed? | It compares the old and new values with Object.is. |
| Why is copying a prop into state a bug? | The initial value is used once so later changes from the parent are ignored. |
| When is context the right choice? | When many distant components need a value that changes rarely. |
| How do you stop a big context from slowing the app? | Split it by how often values change and memoize each value. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Props come from the parent and the child only reads them.
- State is memory a component owns and changes through a setter.
- Context delivers a value from a provider to any reader below it.
- Compute derived values instead of storing them anywhere.
- A changed context value redraws every reader so keep it small and slow.
- Read props directly and use a key when local state must start fresh.

The next lesson **Component API Design** looks at how to choose the props a component accepts so it stays easy to use and hard to misuse.
