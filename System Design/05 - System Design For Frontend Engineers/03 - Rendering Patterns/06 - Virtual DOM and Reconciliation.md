# Virtual DOM and Reconciliation

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/virtual-dom-and-reconciliation

After the first render a page keeps changing. A filter gets applied and a counter goes up and a new row arrives. Writing DOM updates by hand for every one of those changes gets messy fast. Frameworks such as React and Vue and Preact let you describe what the screen should look like for the current state and they work out what to change. That description is a tree of plain JavaScript objects called the **virtual DOM**. Comparing the new tree with the previous one and touching only the parts that differ is called **reconciliation**.

![State changes and components return a new tree. Comparing it with the previous tree gives a short list of DOM changes that are applied to the real DOM](../images/virtual-dom-and-reconciliation/overview.png)

*Describe the whole screen. Let the framework change only what differs.*

This lesson explains what a virtual node is and the two rules React uses to compare trees quickly. It shows why list keys decide whether state stays with the right item and what reconciliation costs. You will read how a knitwear wholesaler in Tirupur shipped the wrong T shirts because of one key. A tiny reconciler in JavaScript then shows the bug and the fix.

---

## 1. Understanding the Virtual DOM

These words come up whenever people talk about how React and Vue update the screen.

- **Virtual node:** A plain object that describes one element. It holds the type and the props and the children.
- **Virtual DOM:** The whole tree of virtual nodes that your components return for the current state.
- **Render:** Calling your components to produce a new tree. In React this step does not touch the real DOM.
- **Reconciliation:** Working out what changed between the previous tree and the new one.
- **Commit:** Applying those changes to the real DOM so the browser can paint them.
- **Key:** A stable id on each item in a list that tells the framework which item is which between renders.

> 💡 **Think of It Like This**
> 
> Think about a class teacher when a new student joins in the middle of term. She has last month's seating chart and draws a new one on paper. She does not ask all forty students to pack up and sit again. She puts the two charts side by side and moves only the students whose seats changed.
> 
> How she compares matters. If she compares bench by bench the new girl's name sits on bench one and every bench after it now shows a different name. She ends up rewriting the name card on every bench while the school bags stay where they were. Now each bag sits under someone else's name. If she compares by roll number she sees that only one student is new and gives just that student a seat.
> 
> **The paper chart is the virtual DOM and the classroom is the real DOM. Comparing the two charts is reconciliation and moving a few students is the commit. The roll number is the key. A bag left under the wrong name is state that stayed with a position instead of with the item.**

---

## 2. From State to Screen

A component is a function that returns a description of the screen. Here is a row from a wholesale order sheet.

```js
function StyleRow({ style }) {
  return (
    <li className="row">
      <span>{style.name}</span>
      <input name="qty" />
    </li>
  );
}
```

The JSX compiles into calls that return plain objects. React elements carry a few more internal fields but this is the part that matters.

```js
{
  type: "li",
  key: null,
  props: {
    className: "row",
    children: [
      { type: "span", props: { children: "Polo tee" } },
      { type: "input", props: { name: "qty" } },
    ],
  },
}
```

Creating these objects is cheap because nothing is drawn yet. Every update then follows the same steps.

1. **State changes.** A click or a keystroke or a server response changes state.
2. **Components run again.** The owner of that state and its children return a fresh tree.
3. **React compares the trees.** It notes each difference from the previous tree.
4. **React commits.** It applies only those differences to the real DOM in one go.
5. **The browser paints.** Only the changed parts need new layout and paint.

So you write what the screen should be instead of how to change it. The price is extra work in JavaScript. The virtual DOM is not faster than careful hand written DOM code. It is usually fast enough and keeps the code simple.

---

## 3. How React Compares Two Trees

Finding the smallest set of changes between any two trees is a slow problem. The best general algorithms take time that grows with the cube of the number of nodes. React instead walks both trees once and assumes two things. Elements of different types produce different trees. Keys tell it which children are the same item across renders.

![A different type at the same position destroys the old subtree and its state. The same type keeps the node and its state and updates changed props before comparing the children](../images/virtual-dom-and-reconciliation/rules.png)

*Two rules let React compare large trees in a single pass.*

| What React Sees | What It Does | What Happens to State |
|---|---|---|
| A different element type at the same spot such as a div turning into a section | Throws away the old subtree and creates fresh nodes | All state inside is lost |
| A different component at the same spot | Unmounts the old one and mounts the new one | Lost |
| The same DOM element type | Keeps the node and updates only the changed attributes | Kept |
| The same component type | Runs it again with new props | Kept |
| A list of children | Matches children by key or else by position | Follows the match |

The second row hides a common trap. A component defined inside another component's body is a brand new function on every render. React sees a different type each time and resets the child and its state on every keystroke. Define components at the top level of the file.

---

## 4. Why Keys Matter in Lists

Lists are where reconciliation goes wrong most often. Without a key React matches children by position. With a key it matches them by identity.

```js
{styles.map((style, index) => (
  <StyleRow key={index} style={style} />
))}

{styles.map((style) => (
  <StyleRow key={style.id} style={style} />
))}
```

Both look fine until the list changes in the middle or at the top. Suppose a buyer has typed 120 against Polo tee and 60 against Crew neck tee and a new style is added at the top.

![With index keys the typed 120 and 60 now sit against V neck tee and Polo tee. With style id keys the new V neck row is empty and both old rows keep their numbers](../images/virtual-dom-and-reconciliation/keys.png)

*Index keys keep the typed numbers at their positions. Id keys keep them with their styles.*

With index keys React sees row 0 still at position 0. It reuses that row and only changes its text from Polo to V neck. The input and the number typed into it stay put. Row 1 gets the same treatment and the last row is built fresh. Typed text and focus and checkbox state and any state inside the row all stay with the position.

- **Index as Key**: Safe only for lists that never reorder or filter or insert and hold no row state. Prepending one item rewrites every row and moves state to the wrong item.
- **Stable Id as Key**: Each row keeps its DOM node and state wherever it moves. Prepending one item inserts one row and leaves the rest alone.

A random key such as `Math.random()` is worse than both. It never matches the previous render so every row is rebuilt each time.

> **Golden Rule**
> 
> A key should say which item this is and never where it sits. Take it from the data such as a product id or an order number.

---

## 5. What Reconciliation Costs

React does its work in two phases. Only the second one touches the page.

![The render phase runs components and finds differences and can pause in a transition. The commit phase changes the real DOM in one go and effects run after it](../images/virtual-dom-and-reconciliation/phases.png)

*Render works out the changes. Commit applies them.*

Since React 16 the render phase is split into small units of work in an engine called Fiber. During a transition React can pause that work to handle a tap and then carry on. The commit never stops halfway so the user never sees a half finished screen.

The cost of a render grows with how much of the tree runs again and not with how much actually changed. A keystroke that updates state at the top of a page makes every component below it run and be compared.

| Cost Driver | Why It Hurts | Usual Fix |
|---|---|---|
| State kept high in the tree | Every child below runs again on each change | Move the state down to the part that uses it |
| New objects or functions as props on every render | A memoized child still sees changed props | Keep them stable with useMemo and useCallback |
| Keys that change between renders | Every row is destroyed and rebuilt | Use ids from the data |
| Thousands of rows on screen | Both the comparison and the DOM grow large | Render only the rows in view |

`React.memo` wraps a component so React skips it when its props are the same as last time. It helps most in big lists whose parent changes often.

---

## 6. A Real Story: The Order Sheet That Moved Quantities

Tirupur in Tamil Nadu is known as the knitwear capital of India. A wholesaler there sells T shirts by the box to retailers across South India through a web app. Retailers fill an order sheet of about three hundred styles by typing a box count against each one.

The sheet pushed new arrivals into the top of the list every few minutes so retailers would notice them. A retailer from Hubballi typed his quantities and placed the order. He got 120 boxes of a V neck style he never asked for and only 60 boxes of the polos he wanted. Two more retailers reported the same thing that month. Founder Prabhu Natarajan paid for the returns and asked developer Nandhini Velusamy to find the cause.

She found two things. Each row used its index as its key. Each row also kept its quantity in its own state. When a new arrival appeared at the top every quantity stayed at its position while the style names shifted down by one.

> 💡 **Step by Step**
> 
> - She changed every row key from the index to the style id from the catalogue.
> - She moved all quantities into one map in the sheet component keyed by style id so the rows only displayed them.
> - She stopped inserting new arrivals under the retailer's fingers. A banner said three new styles had arrived and tapping it added them.
> - She wrapped each row in React.memo and passed a stable change handler so a keystroke rendered one row instead of all three hundred.
> - She added a review step that listed every style name next to its box count before the order went through.

![Keys moved from list position to style id and quantities moved into one map in the sheet. New arrivals waited in a banner. Rows rendered per keystroke fell from 300 to one](../images/virtual-dom-and-reconciliation/story.png)

*The bug lived in one key. The fix also made typing faster.*

No wrong style has shipped since. Typing also got smoother on the old office computers many retailers use.

---

## 7. Build a Tiny Reconciler

This demo builds a very small virtual DOM. It mounts an order sheet into a fake DOM and types two quantities into it. Then it patches the sheet five ways and prints every DOM operation and the screen afterwards. It skips attributes and events to stay short.

The code needs Node.js 18 or newer and uses no packages.

```js
let ops = [];
let work = 0;
const op = (text, weight = 1) => {
  ops.push(text);
  work += weight;
};

const h = (type, props, ...children) => ({ type, key: props?.key ?? null, props: props ?? {}, children });
const nameOf = (v) => v.children[0].children[0];

function mount(v) {
  if (typeof v === "string") return { text: v };
  return { type: v.type, value: "", children: v.children.map(mount) };
}

const size = (v) => (typeof v === "string" ? 1 : 1 + v.children.reduce((n, c) => n + size(c), 0));

function patch(node, oldV, newV) {
  if (typeof newV === "string") {
    if (oldV !== newV) {
      op(`set text "${oldV}" to "${newV}"`);
      node.text = newV;
    }
    return node;
  }
  if (oldV.type !== newV.type) {
    op(`remove <${oldV.type}> with everything inside and build <${newV.type}> from ${size(newV)} new nodes`, 1 + size(newV));
    return mount(newV);
  }
  node.children = patchChildren(node.children, oldV.children, newV.children);
  return node;
}

function patchChildren(nodes, oldKids, newKids) {
  const keyed = newKids.every((k) => k.key !== null);
  const idOf = (k, i) => (keyed ? k.key : i);
  const oldIndex = new Map(oldKids.map((k, i) => [idOf(k, i), i]));
  let lastPlaced = 0;
  const result = newKids.map((kid, i) => {
    const j = oldIndex.get(idOf(kid, i));
    if (j === undefined) {
      op(`create a row for ${nameOf(kid)} and insert it`);
      return mount(kid);
    }
    oldIndex.delete(idOf(kid, i));
    if (j < lastPlaced) op(`move the row for ${nameOf(kid)}`);
    lastPlaced = Math.max(lastPlaced, j);
    return patch(nodes[j], oldKids[j], kid);
  });
  for (const j of oldIndex.values()) op(`remove the row for ${nameOf(oldKids[j])}`);
  return result;
}

const row = (s, useKey) => h("li", useKey ? { key: s.id } : null, h("span", null, s.name), h("span", null, `₹${s.price.toLocaleString("en-IN")} a box`), h("input", null));
const sheet = (styles, useKey, tag = "ul") => h(tag, null, ...styles.map((s) => row(s, useKey)));
const screen = (dom) => dom.children.map((li) => `${li.children[0].children[0].text} qty ${li.children[2].value || "empty"}`).join(" | ");

const STYLES = [
  { id: "TS-101", name: "Polo tee", price: 2400 },
  { id: "TS-102", name: "Crew neck tee", price: 1800 },
];
const NEW_ARRIVAL = { id: "TS-140", name: "V neck tee", price: 2100 };

function run(title, before, after) {
  const dom = mount(before);
  dom.children[0].children[2].value = "120";
  dom.children[1].children[2].value = "60";
  ops = [];
  work = 0;
  const next = patch(dom, before, after);
  console.log(title);
  for (const line of ops) console.log(`   ${line}`);
  console.log(`   ${work} DOM operation${work === 1 ? "" : "s"}`);
  console.log(`   screen: ${screen(next)}\n`);
}

console.log("The buyer typed 120 for Polo tee and 60 for Crew neck tee\n");
run("A. The price of Polo tee drops", sheet(STYLES, true), sheet([{ ...STYLES[0], price: 2250 }, STYLES[1]], true));
run("B. A new arrival is added at the top and rows use the index as key", sheet(STYLES, false), sheet([NEW_ARRIVAL, ...STYLES], false));
run("C. The same new arrival with the style id as key", sheet(STYLES, true), sheet([NEW_ARRIVAL, ...STYLES], true));
run("D. The list is sorted by price with the style id as key", sheet(STYLES, true), sheet([STYLES[1], STYLES[0]], true));
run("E. The list element changes from ul to ol", sheet(STYLES, true), sheet(STYLES, true, "ol"));
```

Save the file as tiny_reconciler.mjs and run `node tiny_reconciler.mjs` in a terminal.

```plaintext
The buyer typed 120 for Polo tee and 60 for Crew neck tee

A. The price of Polo tee drops
   set text "₹2,400 a box" to "₹2,250 a box"
   1 DOM operation
   screen: Polo tee qty 120 | Crew neck tee qty 60

B. A new arrival is added at the top and rows use the index as key
   set text "Polo tee" to "V neck tee"
   set text "₹2,400 a box" to "₹2,100 a box"
   set text "Crew neck tee" to "Polo tee"
   set text "₹1,800 a box" to "₹2,400 a box"
   create a row for Crew neck tee and insert it
   5 DOM operations
   screen: V neck tee qty 120 | Polo tee qty 60 | Crew neck tee qty empty

C. The same new arrival with the style id as key
   create a row for V neck tee and insert it
   1 DOM operation
   screen: V neck tee qty empty | Polo tee qty 120 | Crew neck tee qty 60

D. The list is sorted by price with the style id as key
   move the row for Polo tee
   1 DOM operation
   screen: Crew neck tee qty 60 | Polo tee qty 120

E. The list element changes from ul to ol
   remove <ul> with everything inside and build <ol> from 13 new nodes
   14 DOM operations
   screen: Polo tee qty empty | Crew neck tee qty empty
```

Here is what each part of the code does.

1. **h.** Creates a virtual node with a type and a key and children.
2. **mount.** Builds fake DOM nodes. Each one has a value field that stands in for what the user typed.
3. **patch.** Changes text that differs. A different type throws away the whole subtree.
4. **patchChildren.** Matches children by key or by index and creates or removes rows. It moves a row only when it must now sit before a row placed earlier.
5. **run.** Types 120 and 60 into the first two rows and prints the result of one patch.

Case A changes one text node and nothing more. Case B is the Tirupur bug. Index keys turn one insert into five operations and the quantities land against the wrong styles. Case C makes the same change with ids in one operation. Case D sorts the list with a single move. Case E changes only the list tag and loses both quantities because the whole subtree is rebuilt.

Try these changes yourself.

1. Remove the first style in case C and confirm that only one remove happens.
2. Use a random key for every row and count the operations on each patch.

---

## 8. Common Mistakes

These mistakes cause most reconciliation bugs and slowdowns.

- Using the index as the key in a list that can reorder or filter or grow at the top.
- Generating keys with a random number or the current time.
- Defining a component inside another component's body.
- Changing a wrapper element type just to restyle it and losing all state inside.
- Keeping fast changing state at the very top of a large tree.
- Believing the virtual DOM makes every update free.

---

## 9. Interview Questions

These questions check whether you understand how a framework turns state into DOM changes.

| Question | Short Answer |
|---|---|
| What is the virtual DOM? | A tree of plain objects that describes the screen for the current state. |
| What is reconciliation? | Finding the DOM changes needed to turn the old tree into the new one. |
| Is the virtual DOM faster than the real DOM? | Not by itself. It adds work but lets you write declarative code that still changes only what differs. |
| What happens when an element changes type? | React destroys the old subtree with its state and mounts fresh nodes. |
| Why is the index a bad key for a reorderable list? | State and DOM stay with the position so they end up on the wrong item. |
| What are the render and commit phases? | Render runs components and finds differences. Commit applies them to the page all at once. |
| How do you stop a big list re-rendering on each keystroke? | Move state down and memoize rows with stable props and render only the visible rows. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Components return a tree of plain objects called the virtual DOM.
- Reconciliation compares the new tree with the old one.
- A different type means rebuild. The same type means keep the node and patch it.
- Keys match list items by identity instead of position.
- The render phase finds changes and the commit phase applies them.
- Render cost grows with how much of the tree runs again.

The next lesson **Fine Grained Reactivity and Signals** looks at frameworks that skip the tree comparison and update exactly the DOM nodes that depend on a changed value.
