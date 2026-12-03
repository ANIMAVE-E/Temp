# Memoization and Avoiding Re-renders

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/memoization-and-avoiding-re-renders

A list may hold only thirty rows after virtualization. If every row runs its render function on each key press the screen still lags. Most of that work is wasted because the rows draw exactly what they drew before. **Memoization** lets React skip a component when its inputs did not change. Better structure often removes the extra renders before you need memo at all.

![Without memo every child renders and with new props memo still fails and with stable props only two components render](../images/memoization-and-avoiding-re-renders/overview.png)

*Memo only pays off when props stay the same.*

This lesson covers why React renders again and how memo compares props and when useMemo and useCallback help. It also covers state placement and context splitting and the React Compiler. A school software team from Nanded shows the fix on a real screen.

---

## 1. Understanding Re-renders

Five terms come up again and again.

- **Render:** React calls your component function to get new JSX.
- **Commit:** React applies the differences to the real DOM.
- **Memoization:** Reusing a saved result while its inputs stay the same.
- **Shallow compare:** Each prop is checked with `Object.is` and nested fields are never read.
- **Referential stability:** An object or function keeps the same identity across renders.

> 💡 **Think of It Like This**
> 
> Your mother sends a grocery slip to the kirana shop every week. The shopkeeper keeps last week's bag ready. He only glances at the slip to see if it is the same paper he saw before. If she copies the same items onto a fresh sheet he thinks it is a new order and packs everything again.
> 
> **The glance is the shallow compare. The fresh sheet is an inline object or arrow function created on every render.**

---

## 2. Why React Renders Again

A component renders for three reasons and props alone are not one of them.

![State change or parent render or context change runs the component and only real differences reach the DOM](../images/memoization-and-avoiding-re-renders/triggers.png)

*Three causes and one cheap or costly result.*

By default a parent render takes every child with it even when the props are equal. A re-render does not mean the DOM changes. React diffs the new output and often commits nothing. The cost is the JavaScript time spent running functions and diffing. On a big tree with a slow phone that time shows up as input lag.

---

## 3. React.memo and Shallow Comparison

Wrapping a component in `React.memo` adds a check before it runs.

![Memo compares each prop and skips the child when all match](../images/memoization-and-avoiding-re-renders/memo.png)

*One compare decides the whole subtree.*

A string or number prop compares by value. An object or function compares by identity. So `style={{ gap: 8 }}` and `onClick={() => pick(id)}` are new on every render and memo fails each time. You then pay for the compare and the render.

```js
const Row = memo(function Row({ student, onToggle }) {
  return <li onClick={() => onToggle(student.id)}>{student.name}</li>;
});

function Register({ students }) {
  const [marked, setMarked] = useState(new Set());
  const onToggle = useCallback((id) => {
    setMarked((prev) => new Set(prev).add(id));
  }, []);
  const sorted = useMemo(() => [...students].sort(byRoll), [students]);
  return sorted.map((s) => <Row key={s.id} student={s} onToggle={onToggle} />);
}
```

- **useMemo**: Caches a computed value such as a sorted list or a filter result. Use it when the work is slow or the value is a prop to a memo child.
- **useCallback**: Caches a function identity. It only helps when that function goes to a memo child or into an effect dependency list.

Both hooks have a cost too. They store values and compare dependencies on every render. Wrapping a cheap sum or a handler for a plain button is wasted effort.

---

## 4. Fix the Structure First

Many slow trees need a better shape and no memo at all.

![Moving state into a small component and passing slow content as children both keep the big tree from rendering](../images/memoization-and-avoiding-re-renders/restructure.png)

*Two shapes that avoid the problem.*

- **Move state down.** Keep fast changing state like input text in the smallest component that needs it.
- **Lift content up.** Pass the heavy tree as `children`. The wrapper renders but the children element is the same object so React skips it.
- **Split context.** One big context renders every reader on any change. Keep the user and theme and cart in separate providers.
- **Use selectors.** Stores like Zustand or Redux let a component subscribe to one slice so unrelated changes do not reach it.
- **Use stable keys.** Key by id. An index key makes React mix up rows after a sort or insert and remount them.

> **Golden Rule**
> 
> Measure first and memoize second. Open the React DevTools Profiler and find the component that is both slow and frequent before adding any memo.

The **React Compiler** now adds this memoization at build time. It caches JSX and values per component and handles most stable prop cases for you. Code that breaks the rules of React gets skipped by the compiler so pure components still matter.

---

## 5. A Real Story: The Attendance Screen That Lagged

Nanded in Maharashtra is known for the Hazur Sahib gurudwara on the banks of the Godavari. A local startup sells a school app that teachers use to mark attendance on their phones. Founder Prajakta Bhosale heard that each tap on a student name lagged on cheap school phones. Developer Sukhwinder Saluja recorded a profile and saw all 62 rows render on every tap.

> 💡 **Step by Step**
> 
> - Sukhwinder found the page passed `onToggle={() => toggle(s.id)}` to each row.
> - He wrapped `Row` in memo and passed a stable handler from useCallback.
> - Rows still rendered because one large school context held the marked set and the theme.
> - Lead Manjeet Chahal split it into a theme context and a small attendance store with selectors.
> - Each row now reads only its own marked flag and the keys use the roll number id.

![One tap went from rendering 62 rows to one row and the badge and the lag fell below 20 ms](../images/memoization-and-avoiding-re-renders/story.png)

*One tap now touches one row.*

---

## 6. Count Renders in JavaScript

This demo builds a tiny tree with a shallow compare and counts renders in three modes. It needs Node.js 18 or newer and no packages.

```js
const ROWS = 20;
const CLICKS = 5;
const orders = Array.from({ length: ROWS }, (_, i) => ({ id: 1001 + i, total: 250 + i * 40 }));

function shallowEqual(a, b) {
  const ka = Object.keys(a);
  if (ka.length !== Object.keys(b).length) return false;
  return ka.every((k) => Object.is(a[k], b[k]));
}

function runMode(label, useMemo, stable) {
  const counts = {};
  const last = new Map();
  const bump = (name) => (counts[name] = (counts[name] ?? 0) + 1);

  function renderChild(key, name, props, body) {
    if (useMemo && last.has(key) && shallowEqual(last.get(key), props)) return;
    last.set(key, props);
    bump(name);
    body(props);
  }

  const savedSelect = () => {};
  const savedFilters = { status: "open", sort: "newest" };

  function App(count) {
    bump("App");
    const onSelect = stable ? savedSelect : () => {};
    const filters = stable ? savedFilters : { status: "open", sort: "newest" };
    renderChild("header", "Header", { title: "Orders" }, () => {});
    renderChild("filters", "FilterBar", { filters }, () => {});
    renderChild("list", "OrderList", { orders, onSelect }, (p) => {
      for (const order of p.orders) renderChild(`row${order.id}`, "Row", { order, onSelect: p.onSelect }, () => {});
    });
    renderChild("badge", "CartBadge", { count }, () => {});
  }

  App(0);
  const firstMount = Object.values(counts).reduce((s, n) => s + n, 0);
  for (const k of Object.keys(counts)) counts[k] = 0;
  for (let c = 1; c <= CLICKS; c++) App(c);

  const total = Object.values(counts).reduce((s, n) => s + n, 0);
  console.log(`${label}`);
  console.log(`  first mount renders: ${firstMount}`);
  for (const name of ["App", "Header", "FilterBar", "OrderList", "Row", "CartBadge"]) {
    console.log(`  ${name.padEnd(10)}${String(counts[name] ?? 0).padStart(4)}`);
  }
  console.log(`  renders after ${CLICKS} clicks: ${total}\n`);
  return total;
}

console.log(`tree: App > Header + FilterBar + OrderList (${ROWS} rows) + CartBadge`);
console.log(`action: click add to cart ${CLICKS} times so only App state changes\n`);
const a = runMode("1. no memo", false, false);
const b = runMode("2. memo with inline object and arrow props", true, false);
const c = runMode("3. memo with stable props", true, true);
console.log(`summary: ${a} vs ${b} vs ${c} renders`);
console.log(`work saved by stable props: ${Math.round((1 - c / a) * 100)}%`);
```

Save it as count_renders.mjs and run `node count_renders.mjs` in a terminal.

```plaintext
tree: App > Header + FilterBar + OrderList (20 rows) + CartBadge
action: click add to cart 5 times so only App state changes

1. no memo
  first mount renders: 25
  App          5
  Header       5
  FilterBar    5
  OrderList    5
  Row        100
  CartBadge    5
  renders after 5 clicks: 125

2. memo with inline object and arrow props
  first mount renders: 25
  App          5
  Header       0
  FilterBar    5
  OrderList    5
  Row        100
  CartBadge    5
  renders after 5 clicks: 120

3. memo with stable props
  first mount renders: 25
  App          5
  Header       0
  FilterBar    0
  OrderList    0
  Row          0
  CartBadge    5
  renders after 5 clicks: 10

summary: 125 vs 120 vs 10 renders
work saved by stable props: 92%
```

Memo with inline props saves only the Header because its title is a plain string. Stable props cut 125 renders to 10. The cart badge still renders because its count really changed.

---

## 7. Common Mistakes

These are the patterns reviewers flag most.

1. **Memo everywhere.** Cheap components gain nothing and the code gets harder to read.
2. **Memo with inline props.** A fresh object or arrow breaks the compare on every render.
3. **Missing dependencies.** A stale useCallback reads old state and causes quiet bugs.
4. **One giant context.** Every reader renders when any field changes.
5. **Guessing instead of profiling.** The slow part is often not where you expect.

---

## 8. Interview Questions

Expect these when a design has big lists or busy forms.

| Question | Short Answer |
|---|---|
| What makes a component render again? | Its own state or a parent render or a context value it reads. |
| Does a re-render touch the DOM? | Only when the diff finds a real change. |
| How does React.memo compare props? | Shallowly with Object.is on each prop. |
| When does useCallback help? | When the function goes to a memo child or an effect dependency. |
| What can you try before memo? | Move state down and pass heavy content as children and split context. |
| What does the React Compiler change? | It adds memoization automatically at build time for pure components. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

- State and parent renders and context changes cause renders.
- A render runs JavaScript and the DOM changes only on real differences.
- Memo skips a child only when every prop is the same reference.
- useMemo and useCallback keep props stable and cost a little on each render.
- Fix structure and context first and let the compiler help.
- Profile before and after every change.

To find which component is slow you need numbers. The next lesson **React Profiler and Render Performance** shows how to get them.
