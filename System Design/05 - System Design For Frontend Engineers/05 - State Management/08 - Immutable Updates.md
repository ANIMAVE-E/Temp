# Immutable Updates

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/immutable-updates

React and Redux and memoized selectors all ask the same question many times a second. Did this piece of state change? They answer it the cheap way by checking whether the value is still the same object in memory. That check is only honest if nobody edits an object after it has been handed to the UI. An **immutable update** never edits existing state. It builds a new object for the part that changed and reuses every part that did not.

![The old order and the new order each have their own lines array. Both point to the same retailer object and the same ruby red line. Only the parrot green line differs. The old one says 10 dozens and the new one says 12 dozens](../images/immutable-updates/overview.png)

*A new object for each step on the changed path. Everything else is shared.*

This lesson explains why the UI depends on new references and how to write updates for objects and arrays and nested data without mutation. It covers Immer and freezing and the cost of copying too much. You will read how a glass bangle wholesaler in Firozabad lost a correct total and a working Undo button to one line of mutation. The demo runs the same change three ways and counts what each one redraws.

---

## 1. Understanding Immutable Updates

These words come up whenever state changes in a modern UI.

- **Mutation:** Changing an object or array in place. `line.dozens = 12` and `lines.push(x)` are mutations.
- **Reference:** The address of an object in memory. Two variables can hold the same reference and see the same object.
- **Reference equality:** Two values count as equal only if they are the same object. React uses `Object.is` for this check.
- **Immutable update:** Producing a new object with the change and leaving the old object exactly as it was.
- **Shallow copy:** A new outer object whose properties still point to the same inner objects. Spread syntax makes shallow copies.
- **Structural sharing:** The new state reuses every unchanged branch of the old state instead of copying it.
- **Deep copy:** A full copy of every level. It is safe but it gives every branch a new reference.
- **Frozen object:** An object passed through `Object.freeze`. Writes to its own properties fail.

> 💡 **Think of It Like This**
> 
> Think about the file a family doctor keeps for a patient. When the dose of one medicine changes she does not scratch out last week's prescription. She writes a fresh slip with today's date. For the medicines that stay the same she writes continue as before and points to the old slip.
> 
> The chemist looks at the date at the top. A new date means he reads the slip again. The same date means nothing changed and he does not read it line by line. Old slips stay in the file so anyone can see what the patient took last month.
> 
> Now picture someone changing the dose on last week's slip with a pen. The chemist sees the old date and hands over the old medicines. The file no longer shows what the patient really took last week.
> 
> **Each slip is a state object and its date is the reference. An immutable update is the fresh slip. Continue as before is structural sharing. The chemist who checks only the date is React or a selector checking references. The pen on an old slip is mutation. It fools the chemist and spoils the history.**

---

## 2. Why the UI Needs New References

Comparing two large objects field by field is slow. Comparing two references takes one step. So most UI tools compare references and trust that a changed value is a new object.

| Who Checks | What It Compares | What Happens After a Mutation |
|---|---|---|
| useState and useReducer | The old state and the new state with Object.is | Same object so React skips the render |
| React.memo | Each old prop with each new prop | Same props so the component is skipped |
| useMemo and useEffect | Each item in the dependency array | The memo keeps an old value and the effect does not run |
| useSelector | The old selector result and the new one | Same reference so no redraw |
| createSelector | The results of its input selectors | Cache hit with an outdated answer |
| Undo history | Nothing. It stores old states | Old entries change along with the current one |

Here is the smallest version of the bug. The array gets a new line but it is still the same array.

```js
function OrderLines() {
  const [lines, setLines] = useState([]);

  function addLineWrong(line) {
    lines.push(line);
    setLines(lines);
  }

  function addLine(line) {
    setLines([...lines, line]);
  }
}
```

![Pushing into the same array gives React the same reference and React skips the render. Building a new array gives a different reference and the component renders the new line](../images/immutable-updates/bailout.png)

*React reads a same reference as no change at all.*

The React docs say this directly. If the new state is identical to the current one by `Object.is` then React skips rendering the component and its children. The pushed line sits in memory but never reaches the screen.

---

## 3. Updating Without Mutating

Every common change has a version that returns new data. Learn these few shapes and most reducers write themselves.

| Change | Mutating Way | Immutable Way |
|---|---|---|
| Change a field | order.status = 'placed' | { ...order, status: 'placed' } |
| Add to a list | lines.push(line) | [...lines, line] |
| Remove from a list | lines.splice(i, 1) | lines.filter((l) => l.id !== id) |
| Change one item | lines[i].dozens = 12 | lines.map((l) => (l.id === id ? { ...l, dozens: 12 } : l)) |
| Sort a copy | lines.sort(byColour) | [...lines].sort(byColour) |
| Update a Map | map.set(id, line) | new Map(map).set(id, line) |

Watch out for array methods that change the array they are called on. That group is `push` and `pop` and `shift` and `unshift` and `splice` and `sort` and `reverse` and `fill`. Newer browsers also ship `toSorted` and `toReversed` and `toSpliced` and `with`. Each one returns a changed copy and leaves the original alone.

Nested data needs one more idea. Spread copies only one level. To change a value three levels down you copy each object on the path to it and reuse everything beside that path.

![Copy the order with spread and keep the retailer object as it is. Copy the lines array with map and keep lines L1 and L3 as they are. Copy only line L2 with its new count of 12 dozens](../images/immutable-updates/path.png)

*Copy the path to the change. Reuse every branch beside it.*

```js
function reducer(state, action) {
  switch (action.type) {
    case "line/dozensChanged":
      return {
        ...state,
        lines: state.lines.map((l) =>
          l.id === action.id ? { ...l, dozens: action.dozens } : l,
        ),
      };
    default:
      return state;
  }
}
```

This is structural sharing done by hand. The retailer and the untouched lines keep their old references so a memoized row for ruby red skips its render. Only the parrot green row and the parents above it change.

> **Golden Rule**
> 
> Never edit state that the UI has already seen. Return a new object for every step on the path to the change and reuse the rest.

---

## 4. Immer and Frozen State

Hand written spreads get long when data is nested four levels deep. Immer lets you write a change as if you were mutating and still get an immutable result.

```js
import { produce } from "immer";

const next = produce(order, (draft) => {
  const line = draft.lines.find((l) => l.id === "L2");
  line.dozens = 12;
  line.discount.percent = 5;
});
```

The draft is a proxy that records every write. When the function ends Immer builds a new object for each changed path and reuses all the rest. If the function changed nothing it hands back the original object. Redux Toolkit runs every `createSlice` reducer through Immer. That is why those reducers can look like mutation and still be safe.

- **Spread by Hand**: No library and nothing hidden. Every copy is visible in the code. It grows long and easy to get wrong when data is deeply nested.
- **Immer**: Short code that reads like plain assignments. Structural sharing comes for free. You must remember that the draft only exists inside produce and that a small runtime cost is added.

Freezing catches mistakes early. `Object.freeze` stops writes to the properties of one object. It is shallow so a helper must walk the tree to freeze every level. ES modules run in strict mode and there a write to a frozen property throws a TypeError. In development Immer freezes the objects it produces. The Redux Toolkit store also adds a check in development that reports mutations between dispatches.

The opposite mistake is copying too much. `structuredClone` or a JSON round trip gives every object in the tree a new reference. Nothing is shared anymore. Every memoized row and every selector now sees a change and the whole screen redraws for one edited field.

---

## 5. A Real Story: The Undo That Kept the Mistake

Firozabad in Uttar Pradesh is known as the glass city of India and makes most of the glass bangles sold in the country. A wholesaler there runs a web app where small shop owners build mixed orders by size and colour and count them in dozens.

The order screen kept the whole order in `useReducer`. A summary card at the top showed the total dozens and was wrapped in `React.memo` to keep the long screen fast. The reducer found the edited line and changed its dozens in place. It then returned a spread copy of the top level state so that React would render.

Two complaints arrived in the same week. A retailer from Mainpuri raised parrot green from 24 to 36 dozens. The row showed 36 because rows redrew with their parent. The summary card kept the old total because its `lines` prop was still the same array. Her invoice came out 12 dozens higher than the summary she had checked. Another retailer typed 36 by mistake and pressed Undo. Undo left the 36 on the screen.

![The undo history entry saved before the edit and the current state after the edit both point to one shared object for parrot green. The reducer writes 36 dozens into that object. Undo brings back 36 and not 24](../images/immutable-updates/story-bug.png)

*History saved a reference and not a copy. One edit changed both.*

Founder Nadeem Saifi asked frontend developer Mohini Yadav to find out why two unrelated features broke at once. She found one cause. The reducer edited objects that the summary card and the Undo history were both still holding.

> 💡 **Step by Step**
> 
> - Mohini rewrote each case to return new objects along the changed path. Spread for the order and map for the lines and spread again for the one edited line.
> - Removing a line became `filter` and adding a line became a new array with the line at the end.
> - Discounts nested inside each line moved to Immer through `produce` so that the code stayed short.
> - In development the reducer deep froze every state it returned. A leftover mutation in an old helper threw a TypeError on the first test and was fixed that day.
> - The Undo history now held real snapshots. Unchanged lines were shared between them so fifty steps of history cost very little memory.
> - She added a test that runs every action on a frozen state and fails on any write.

The summary card and the invoice agreed again. Undo brought back the old count every time. The memoized rows also redrew less than before because untouched lines now kept their references.

---

## 6. Three Ways to Make One Change

This demo builds a small order screen with memoized rows and a memoized summary. It runs one change through a mutating reducer and a deep copy reducer and an immutable reducer. Then it lists what the immutable update reused and runs the reducers on frozen state.

The code needs Node.js 18 or newer and uses no packages.

```js
const initialOrder = () => ({
  retailer: { name: "Laxmi Bangle Store", town: "Etawah" },
  lines: [
    { id: "L1", size: "2.4", colour: "ruby red", dozens: 10 },
    { id: "L2", size: "2.6", colour: "parrot green", dozens: 10 },
    { id: "L3", size: "2.8", colour: "gold dust", dozens: 6 },
  ],
});

const change = { type: "line/dozensChanged", id: "L2", dozens: 12 };

function mutateInPlace(state, action) {
  const line = state.lines.find((l) => l.id === action.id);
  line.dozens = action.dozens;
  return { ...state };
}

function deepCopy(state, action) {
  const next = structuredClone(state);
  next.lines.find((l) => l.id === action.id).dozens = action.dozens;
  return next;
}

function immutableUpdate(state, action) {
  return {
    ...state,
    lines: state.lines.map((l) => (l.id === action.id ? { ...l, dozens: action.dozens } : l)),
  };
}

function memo(render) {
  let lastProps = null;
  let lastOutput = null;
  const view = (props) => {
    const same = lastProps && Object.keys(props).every((k) => Object.is(props[k], lastProps[k]));
    if (same) return lastOutput;
    view.renders++;
    lastProps = props;
    lastOutput = render(props);
    return lastOutput;
  };
  view.renders = 0;
  return view;
}

function mountScreen(state) {
  const rows = new Map(state.lines.map((l) => [l.id, memo(({ line }) => `${line.colour} ${line.dozens}`)]));
  const summary = memo(({ lines }) => lines.reduce((sum, l) => sum + l.dozens, 0));
  const draw = (s) => {
    s.lines.forEach((line) => rows.get(line.id)({ line }));
    return summary({ lines: s.lines });
  };
  draw(state);
  rows.forEach((r) => (r.renders = 0));
  summary.renders = 0;
  return { draw, rowRenders: () => [...rows.values()].reduce((n, r) => n + r.renders, 0) };
}

console.log("1. The retailer changes parrot green from 10 to 12 dozens");
console.log("   approach          rows redrawn   summary shows   real total   undo gives");
for (const [label, reducer] of [["mutate in place", mutateInPlace], ["deep copy", deepCopy], ["immutable update", immutableUpdate]]) {
  let state = initialOrder();
  const history = [];
  const screen = mountScreen(state);
  history.push(state);
  state = reducer(state, change);
  const shown = screen.draw(state);
  const real = state.lines.reduce((sum, l) => sum + l.dozens, 0);
  const undone = history.pop().lines.find((l) => l.id === "L2").dozens;
  console.log(`   ${label.padEnd(17)} ${String(screen.rowRenders()).padStart(6)}         ${String(shown).padStart(3)} dozens     ${String(real).padStart(3)} dozens    ${undone} dozens`);
}

console.log("\n2. What the immutable update reused from the old state");
const before = initialOrder();
const after = immutableUpdate(before, change);
const reuse = (a, b) => `${a === b ? "same" : "new"} ${Array.isArray(b) ? "array" : "object"}`;
console.log(`   state            ${reuse(before, after)}`);
console.log(`   retailer         ${reuse(before.retailer, after.retailer)}`);
console.log(`   lines            ${reuse(before.lines, after.lines)}`);
before.lines.forEach((l, i) => console.log(`   ${(l.id + " " + l.colour).padEnd(17)}${reuse(l, after.lines[i])}`));

console.log("\n3. The same reducers on a frozen state in development");
const deepFreeze = (o) => {
  Object.values(o).forEach((v) => typeof v === "object" && v !== null && deepFreeze(v));
  return Object.freeze(o);
};
for (const [label, reducer] of [["mutate in place", mutateInPlace], ["immutable update", immutableUpdate]]) {
  try {
    const next = reducer(deepFreeze(initialOrder()), change);
    console.log(`   ${label.padEnd(17)} ok and L2 is now ${next.lines[1].dozens} dozens`);
  } catch (e) {
    console.log(`   ${label.padEnd(17)} ${e.constructor.name}: ${e.message}`);
  }
}
```

Save the file as immutable_updates.mjs and run `node immutable_updates.mjs` in a terminal.

```plaintext
1. The retailer changes parrot green from 10 to 12 dozens
   approach          rows redrawn   summary shows   real total   undo gives
   mutate in place        0          26 dozens      28 dozens    12 dozens
   deep copy              3          28 dozens      28 dozens    10 dozens
   immutable update       1          28 dozens      28 dozens    10 dozens

2. What the immutable update reused from the old state
   state            new object
   retailer         same object
   lines            new array
   L1 ruby red      same object
   L2 parrot green  new object
   L3 gold dust     same object

3. The same reducers on a frozen state in development
   mutate in place   TypeError: Cannot assign to read only property 'dozens' of object '#<Object>'
   immutable update  ok and L2 is now 12 dozens
```

Here is what each part of the code does.

1. **mutateInPlace.** The old reducer. It writes into the line and returns a shallow copy of the top level.
2. **deepCopy.** Clones the whole order with `structuredClone` and then edits the clone.
3. **immutableUpdate.** Copies only the order and the lines array and the edited line.
4. **memo.** Acts like `React.memo`. It renders again only when a prop is a different reference.
5. **mountScreen.** One memoized row per line and a memoized summary that adds up the dozens.
6. **deepFreeze.** Freezes every level of the state the way a development check would.

Mutation redraws nothing. Its summary says 26 while the real total is 28 and Undo hands back 12. A deep copy is correct but redraws all three rows for one change. With the immutable update one row redraws and the summary is right and Undo returns 10. On frozen state the mutating reducer throws at once while the immutable one runs fine.

Try these changes yourself.

1. Add a fourth action that removes a line with `splice` and watch the summary go wrong.
2. Rewrite that action with `filter` and check which rows keep their reference.
3. Give each line a nested discount object and update it without touching the other lines.

---

## 7. Common Mistakes

These mistakes cause most stale screens and broken Undo buttons.

- Calling `push` or `splice` or `sort` on an array that lives in state.
- Spreading the top level and then editing a nested object in place.
- Assuming `Object.freeze` protects nested objects.
- Deep copying the whole state for every change and losing all sharing.
- Keeping a reference to an Immer draft after `produce` has finished.
- Storing Undo history as references to objects that are still being edited.

---

## 8. Interview Questions

These questions check whether the reason behind immutable updates is clear.

| Question | Short Answer |
|---|---|
| Why does React need immutable updates? | It decides what changed by comparing references with Object.is. A mutated object keeps its reference so the change is missed. |
| What happens if you push into a state array and set it again? | React sees the same array and skips the render. |
| What is structural sharing? | The new state reuses every unchanged branch of the old state. Only the path to the change is copied. |
| Why not deep copy on every change? | Every object gets a new reference so every memoized part of the screen redraws. |
| How does Immer stay immutable while you write mutations? | You edit a draft proxy and Immer builds new objects for the changed paths when the function ends. |
| Is Object.freeze deep? | No. It freezes one level so a helper must walk the tree. |
| How do immutable updates make Undo easy? | Old states are never edited. Keeping them in a list is enough for history. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- UI tools detect change by comparing references and not contents.
- Mutation keeps the reference so renders and selectors miss the change.
- Copy every object on the path to the change and reuse the rest.
- Use spread and map and filter or the newer copying array methods.
- Immer turns draft edits into immutable results with sharing built in.
- Freeze state in development to catch mutations early.

The next lesson **Atomic State Management** builds state from many small independent pieces instead of one large tree.
