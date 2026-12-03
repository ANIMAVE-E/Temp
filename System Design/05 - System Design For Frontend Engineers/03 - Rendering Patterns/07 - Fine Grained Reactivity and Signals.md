# Fine Grained Reactivity and Signals

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/fine-grained-reactivity-and-signals

The last lesson ended with a cost. In a virtual DOM framework a state change runs the owning component and everything below it again and then compares the trees. That happens even when only one number on the screen changed. **Fine grained reactivity** works the other way round. Values live in small containers called **signals**. Any code that reads a signal is subscribed to it automatically. When the signal changes only its subscribers run and a subscriber is often a single text node. There is no tree to build and nothing to compare.

![A qty signal and a price signal feed a lineTotal computed value. lineTotal updates its own text node and feeds a grandTotal computed value that updates another text node](../images/fine-grained-reactivity-and-signals/overview.png)

*Change the quantity and only the two text nodes that depend on it are touched.*

This lesson explains signals and computed values and effects and how they update the DOM without a diff. It covers batching and the traps that make a value stop updating. You will read how a brassware exporter in Moradabad fixed an invoice editor that lagged on every keystroke. A small signals library in JavaScript then counts exactly how much work one keystroke causes.

---

## 1. Understanding Fine Grained Reactivity

These words appear in every signals based framework even when the function names differ.

- **Signal:** A container for one value. Reading it records who read it and writing it tells those readers.
- **Computed value:** A value worked out from other signals. It is cached and recalculated only when one of its inputs changes. Some libraries call it a memo or a derived value.
- **Effect:** Code that runs again whenever a signal it read changes. Updating a DOM node is the most common effect.
- **Dependency tracking:** Recording which signals a computation read while it ran so it can be rerun later.
- **Tracking scope:** The places where reads are recorded. That means inside a computed value or an effect or a compiled template.
- **Fine grained:** Updates happen at the level of single values and single DOM nodes instead of whole components.

> 💡 **Think of It Like This**
> 
> Think about the switchboard in an Indian home. Each switch is wired to one fan or one bulb. Flip the bedroom fan switch and only the bedroom fan starts. The staircase light has two switches and either of them changes that one light. The wiring is done once when the house is built. After that every flip goes straight to the thing it controls.
> 
> Now picture a house without that wiring. Every time anyone flips anything an electrician walks through every room. He checks each bulb and fan against a drawing and fixes whatever is different. It works but he does a full round for every flip.
> 
> A plug point that was never wired to any switch stays dead no matter how often you flip.
> 
> **Each switch is a signal and each bulb is an effect that updates one part of the screen. The staircase light is a computed value with two inputs. Wiring the house once is a component that runs once to set up its bindings. The electrician doing rounds is a virtual DOM. The dead plug is a value read outside a tracking scope that nothing is subscribed to.**

---

## 2. How Signals Work

Here is the core idea using the standalone package from Preact Signals. Other libraries use different names for the same three pieces.

```js
import { signal, computed, effect } from "@preact/signals-core";

const qty = signal(10);
const price = signal(450);
const total = computed(() => qty.value * price.value);

effect(() => console.log(`Total ₹${total.value}`));

qty.value = 12;
```

The effect prints Total ₹4500 when it is created and Total ₹5400 after the write. Here is what happened in between.

1. **The effect runs once.** While it runs it reads `total` so it becomes a subscriber of `total`.
2. **The computed value runs.** Reading `qty` and `price` inside it makes it a subscriber of both.
3. **A write arrives.** Setting `qty` marks `total` as out of date and schedules the effect.
4. **The effect runs again.** It reads `total` which recalculates once and returns the new value.

Nobody listed the dependencies by hand. They were recorded while the code ran. If a later run reads different signals because of an if branch the subscriptions change to match.

| Library | Signal | Computed | Effect |
|---|---|---|---|
| SolidJS | createSignal | createMemo | createEffect |
| Preact Signals | signal | computed | effect |
| Angular | signal | computed | effect |
| Svelte 5 | $state | $derived | $effect |
| Vue | ref | computed | watchEffect |

Vue tracks dependencies the same way but uses them to decide which components render again. It still compares a virtual DOM inside each of those components. SolidJS goes all the way down to single DOM nodes.

---

## 3. Updating the DOM Without a Diff

In SolidJS a component function runs once. Its JSX compiles into code that creates the real DOM nodes and wires a tiny effect to each spot that can change.

```js
import { createSignal } from "solid-js";

function Counter() {
  const [count, setCount] = createSignal(0);
  console.log("Counter ran");
  return <button onClick={() => setCount(count() + 1)}>Clicked {count()} times</button>;
}
```

Click the button ten times and the console still shows Counter ran only once. The text inside the button changes because the effect bound to that one text node reads `count`. The same component written with `useState` in React logs on every click because React runs the whole function again and compares the result.

![A virtual DOM update runs the component again and builds a new tree and compares old and new trees and patches changed nodes. A signal update does not run the component and builds no tree. The signal looks up its subscribers and each one sets its own DOM node](../images/fine-grained-reactivity-and-signals/compare.png)

*The work of a signal update depends on how many things read the value and not on the size of the component.*

This changes what makes an app slow. In a virtual DOM app the cost of an update grows with the size of the subtree that runs again. With signals it grows with the number of subscribers of the value that changed. A table of four hundred rows costs the same to update as a table of four when only one cell depends on the change.

> **Golden Rule**
> 
> With signals the work of an update follows the data that changed and not the shape of the component tree.

---

## 4. Derived Values and Batching

Two details keep signals correct and fast when values depend on each other.

![A price signal feeds a gst computed value and a discount computed value. Both feed payable which runs once with both new values](../images/fine-grained-reactivity-and-signals/diamond.png)

*Payable never sees a new GST next to an old discount.*

This shape is called a diamond. A careless system would push the price change down both paths. Payable would run twice and the first run would mix a new GST with an old discount. That brief wrong value is called a glitch. Mature signal libraries avoid it. A common approach marks everything downstream as out of date first and recalculates each value once when it is next read.

Batching solves a related problem. Changing five quantities one by one runs the totals five times. Most libraries offer a `batch` function that delays effects until every write inside it is done.

```js
batch(() => {
  for (const line of selectedLines) line.qty.value += 10;
});
```

The grand total and its text node now update once instead of five times.

---

## 5. Trade Offs and Traps

Signals are not free. They swap one set of costs for another.

- **Virtual DOM**: The model is simple because the screen is a function of state. Any value can be read anywhere. Update cost grows with the size of the subtree that runs again so big trees need memoization.
- **Signals**: Update cost follows the data that changed and components run once. You must read values inside a tracking scope and the flow of updates is a graph that can be harder to follow.

| Trap | What Goes Wrong | What to Do |
|---|---|---|
| Reading a value once into a plain variable | The variable is a snapshot and never updates | Read the signal where the value is used |
| Destructuring props in SolidJS | The destructured values lose their reactivity | Read from the props object inside JSX or effects |
| Writing a signal inside an effect that reads it | The effect triggers itself again and again | Use a computed value for derived data |
| A signal for every tiny value | Thousands of subscriptions cost memory | Group values that always change together |
| Effects that do heavy work | A small write sets off a slow chain | Keep effects small and move work into cached computed values |

---

## 6. A Real Story: The Invoice That Lagged on Every Keystroke

Moradabad in Uttar Pradesh is known for its brassware. Exporters there ship lamps and planters and bowls to buyers in many countries. One exporter built a web app for its staff to prepare invoices for each shipment. A large order runs to about four hundred lines. Each line has a quantity and a price and a carton volume. The totals at the bottom decide the invoice amount and how much container space the order needs.

The editor was written in Preact with hooks. All the lines sat in one array held in state at the top of the invoice. Typing a digit into any quantity replaced that array and rendered all four hundred rows again. On the older office desktops each keystroke took about 120 ms. Staff typed ahead of the screen and then went back to check every number. Founder Naved Ansari asked frontend developer Zoya Rizvi to fix the lag before the busy season.

> 💡 **Step by Step**
> 
> - She added Preact Signals and gave every line its own signal for quantity and price.
> - She made each line total a computed value from those two signals.
> - She made the grand total and the total volume computed values over the line totals.
> - She passed the total signals straight into JSX as text. Preact then updates those text nodes in place without rendering the component again.
> - She wrapped bulk actions such as raising every price by five percent in a batch so the totals updated once.

![Line data moved from one array in the top component to a signal for each quantity and price. Each keystroke went from rendering all 400 rows to changing one row and three text nodes. Totals went from being summed on every render to computed and cached. Time per keystroke fell from about 120 ms to under 5 ms](../images/fine-grained-reactivity-and-signals/story.png)

*Same Preact app. Each keystroke now touches only what depends on it.*

A keystroke now updates the edited row and the line total and the two totals at the bottom. Staff stopped typing ahead of the screen. Zoya left the rest of the app on hooks because no other screen had this many live values.

---

## 7. Count the Work in Code

This demo is a small signals library with dependency tracking and computed values and effects and batching. It builds a four hundred line invoice and counts how much work each change causes. Each effect writes to a fake DOM so the counts are real.

The code needs Node.js 18 or newer and uses no packages.

```js
let current = null;
let batchDepth = 0;
const queue = new Set();
const stats = { effects: 0, computeds: 0, writes: 0 };

function track(node, fn) {
  for (const subs of node.deps) subs.delete(node);
  node.deps.clear();
  const prev = current;
  current = node;
  try {
    return fn();
  } finally {
    current = prev;
  }
}

function subscribe(subs) {
  if (!current) return;
  subs.add(current);
  current.deps.add(subs);
}

function flush() {
  if (batchDepth > 0) return;
  for (const node of [...queue]) {
    queue.delete(node);
    node.run();
  }
}

function signal(value) {
  const subs = new Set();
  return {
    get value() {
      subscribe(subs);
      return value;
    },
    set value(next) {
      if (next === value) return;
      value = next;
      for (const node of [...subs]) node.notify();
      flush();
    },
  };
}

function computed(fn) {
  const subs = new Set();
  const node = {
    deps: new Set(),
    dirty: true,
    cached: undefined,
    notify() {
      if (node.dirty) return;
      node.dirty = true;
      for (const s of [...subs]) s.notify();
    },
  };
  return {
    get value() {
      subscribe(subs);
      if (node.dirty) {
        stats.computeds++;
        node.cached = track(node, fn);
        node.dirty = false;
      }
      return node.cached;
    },
  };
}

function effect(fn) {
  const node = { deps: new Set(), notify: () => queue.add(node), run: () => (stats.effects++, track(node, fn)) };
  node.run();
}

function batch(fn) {
  batchDepth++;
  try {
    fn();
  } finally {
    batchDepth--;
    flush();
  }
}

const dom = new Map();
const write = (id, text) => {
  stats.writes++;
  dom.set(id, text);
};
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const LINES = 400;
const lines = Array.from({ length: LINES }, (_, i) => {
  const qty = signal(20 + ((i * 7) % 60));
  const price = signal(300 + ((i * 37) % 900));
  const total = computed(() => qty.value * price.value);
  return { qty, price, total, cbm: 0.001 + (i % 5) * 0.0005 };
});
const grandTotal = computed(() => lines.reduce((sum, l) => sum + l.total.value, 0));
const volume = computed(() => lines.reduce((sum, l) => sum + l.qty.value * l.cbm, 0));

lines.forEach((l, i) => effect(() => write(`line-${i}`, rupees(l.total.value))));
effect(() => write("grand", rupees(grandTotal.value)));
effect(() => write("volume", `${volume.value.toFixed(2)} CBM`));

const measure = (title, change) => {
  Object.assign(stats, { effects: 0, computeds: 0, writes: 0 });
  change();
  console.log(title);
  console.log(`   effects run ${stats.effects}  computed values recalculated ${stats.computeds}  text nodes written ${stats.writes}`);
  console.log(`   screen shows grand total ${dom.get("grand")} and volume ${dom.get("volume")}\n`);
};

console.log(`Invoice with ${LINES} lines. Grand total ${dom.get("grand")}. Volume ${dom.get("volume")}`);
console.log(`On start every line ran once: ${stats.effects} effects and ${stats.writes} text nodes`);
console.log(`A component that re-renders the whole invoice would run ${LINES + 1} components on every keystroke\n`);

measure(`A. Line 137 quantity changes from ${lines[137].qty.value} to 55`, () => {
  lines[137].qty.value = 55;
});

measure("B. Five quantities change one after another without a batch", () => {
  for (const i of [3, 50, 99, 250, 399]) lines[i].qty.value += 10;
});

measure("C. The same five changes inside one batch", () => {
  batch(() => {
    for (const i of [3, 50, 99, 250, 399]) lines[i].qty.value += 10;
  });
});

const snapshot = grandTotal.value;
effect(() => write("header", `Header total ${rupees(snapshot)}`));
lines[0].qty.value += 100;
console.log("D. A value read once into a plain variable and then used in an effect");
console.log(`   ${dom.get("header")} while the real total is ${rupees(grandTotal.value)}\n`);

const price = signal(1000);
const gst = computed(() => Math.round(price.value * 0.12));
const discount = computed(() => (price.value >= 1500 ? 100 : 0));
const payable = computed(() => price.value + gst.value - discount.value);
const seen = [];
effect(() => seen.push(payable.value));
seen.length = 0;
price.value = 1500;
console.log("E. One price feeds GST and a discount and both feed the payable amount");
console.log(`   price set to ₹1,500 so the payable effect ran ${seen.length} time and saw ${seen.map(rupees).join(" and ")}`);
```

Save the file as tiny_signals.mjs and run `node tiny_signals.mjs` in a terminal.

```plaintext
Invoice with 400 lines. Grand total ₹1,46,09,840. Volume 39.77 CBM
On start every line ran once: 402 effects and 402 text nodes
A component that re-renders the whole invoice would run 401 components on every keystroke

A. Line 137 quantity changes from 79 to 55
   effects run 3  computed values recalculated 3  text nodes written 3
   screen shows grand total ₹1,45,88,984 and volume 39.72 CBM

B. Five quantities change one after another without a batch
   effects run 15  computed values recalculated 15  text nodes written 15
   screen shows grand total ₹1,46,12,354 and volume 39.83 CBM

C. The same five changes inside one batch
   effects run 7  computed values recalculated 7  text nodes written 7
   screen shows grand total ₹1,46,35,724 and volume 39.93 CBM

D. A value read once into a plain variable and then used in an effect
   Header total ₹1,46,35,724 while the real total is ₹1,46,65,724

E. One price feeds GST and a discount and both feed the payable amount
   price set to ₹1,500 so the payable effect ran 1 time and saw ₹1,580
```

Here is what each part of the code does.

1. **track and subscribe.** Remember which node is running and link every signal it reads to that node.
2. **signal.** Holds a value. A write notifies subscribers and then flushes the effect queue.
3. **computed.** Marks itself and its own subscribers out of date on a change and recalculates only when read.
4. **effect and flush.** Effects wait in a queue and each one runs once per flush.
5. **batch.** Holds the flush until every write inside it is done.

Case A shows one keystroke running three effects and writing three text nodes against 401 component renders for a full re render. Case B runs the totals five times. Case C batches the same writes and runs them once. Case D is the snapshot trap. The header stays on the old total because the effect read a plain number and never subscribed. Case E is the diamond and payable runs once with the right amount.

Try these changes yourself.

1. Raise LINES to 4000 and confirm that case A still runs three effects.
2. Change one price instead of a quantity and check that the volume effect does not run.
3. Read grandTotal.value inside the header effect and watch case D come right.

---

## 8. Common Mistakes

These mistakes come from treating signals like ordinary variables.

- Reading a signal once and storing the value in a plain variable.
- Destructuring props in SolidJS and losing reactivity.
- Writing to a signal from inside an effect that reads it.
- Using effects to keep two signals in sync instead of a computed value.
- Forgetting to batch bulk updates.
- Assuming signals remove every performance problem without measuring.

---

## 9. Interview Questions

These questions check whether you can explain signals and compare them with a virtual DOM.

| Question | Short Answer |
|---|---|
| What is a signal? | A container for a value that records who reads it and notifies them when it changes. |
| How are dependencies tracked? | Each read inside a running computed value or effect links that signal to it. |
| Why can a SolidJS component run only once? | Its template is wired to signals through small effects so changes go straight to DOM nodes. |
| What does update cost depend on with signals? | The number of subscribers of the changed value and not the size of the tree. |
| What is a glitch? | A moment where a derived value mixes new and old inputs. Good libraries prevent it. |
| Why batch writes? | So effects run once after all the writes instead of once per write. |
| When is a virtual DOM still a fine choice? | When updates are not too frequent and the simpler mental model matters more. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Signals hold values and remember who read them.
- Computed values are cached and recalculated only when inputs change.
- Effects update the DOM directly with no tree comparison.
- Update cost follows the data and not the component tree.
- Read signals inside a tracking scope or the screen goes stale.
- Batch bulk writes so effects run once.

The next lesson **Hydration, Partial and Progressive Hydration** returns to server rendered pages and looks at how the browser makes that HTML interactive.
