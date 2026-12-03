# Derived State and Selectors

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/derived-state-and-selectors

A trip expense app stores what each person paid. From that list it can work out every balance and who should pay whom. Many apps store those answers too. The total on the badge and the balance on each card and the filtered list all get their own fields. Each one is a copy that must be kept in step by hand and sooner or later one copy is wrong. **Derived state** is any value you can compute from other state. A **selector** is the function that computes it.

![Three columns. Stored once are the expenses of the trip and the trip members and the category filter. Selectors compute the balance of each member and who pays whom and the expenses that match the filter. Screens show balance cards and the settle up sheet and the expense list](../images/derived-state-and-selectors/overview.png)

*Store a few facts. Compute everything the screens show from them.*

This lesson shows how to tell source state from derived state and why derived values should not be stored. It covers selectors and memoization with `createSelector` and how a careless selector redraws a component on every action. A trip expense app in Vellore shows both failures. The demo counts the work and the redraws for each kind of selector.

---

## 1. Understanding Derived State

These words come up whenever a store feeds a busy screen.

- **Source state:** The facts you cannot compute from anything else such as the list of expenses.
- **Derived value:** A value computed from source state such as a balance or a total or a filtered list.
- **Selector:** A function that takes the state and returns one value from it. It may compute that value.
- **Input selector:** A small selector that only picks a piece of state for a bigger selector.
- **Result function:** The function inside a memoized selector that does the real work.
- **Memoization:** Saving the last result and returning it again when the inputs have not changed.
- **Reference equality:** Two values are equal only if they are the same object in memory. React Redux uses it to decide on redraws.
- **Selector factory:** A function that creates a new memoized selector so each component gets its own cache.

> 💡 **Think of It Like This**
> 
> Watch the display at a petrol pump. As fuel flows the machine measures only one thing and that is litres. The rupee amount next to it is computed from the litres and the rate for the day. Nobody types the rupee amount in by hand. If someone did it could disagree with the litres and either you or the pump owner would lose money.
> 
> The display also does not keep working while the nozzle hangs on its hook. It changes only when the litres or the rate change.
> 
> **Litres and the rate are source state. The rupee amount is a derived value and the small calculator inside the pump is the selector. Working only when litres or the rate change is memoization. Typing the amount in by hand is storing derived state.**

---

## 2. Keep the Source and Derive the Rest

For every value ask one question. Can I compute this from state I already have? If yes then compute it and do not store it.

| Value in a Trip App | Kind | Why |
|---|---|---|
| Expenses with payer and amount | Source | Only the user can tell you these |
| Members of the trip | Source | Chosen when the trip is created |
| Category filter | Source | Chosen by the user on the list |
| Balance of each member | Derived | Payments minus each person's share |
| Who pays whom | Derived | Computed from the balances |
| Trip total and expense count | Derived | A sum and a length |
| Expenses that match the filter | Derived | The expense list after the filter |

A stored copy has to change every time its source changes. That means adds and edits and deletes and imports and undo. Miss one path and the copy drifts. A computed value cannot drift because it is rebuilt from the source each time. The Redux style guide says the same thing in one line. Keep state minimal and derive additional values.

Plain React has the same trap. Copying a derived value into `useState` and syncing it in an effect costs an extra render and renders once with a stale value. The React docs recommend computing it while rendering.

```js
function TripTotalWithCopy({ expenses }) {
  const [total, setTotal] = useState(0);
  useEffect(() => {
    setTotal(expenses.reduce((sum, e) => sum + e.amount, 0));
  }, [expenses]);
  return <p>Total {total}</p>;
}

function TripTotal({ expenses }) {
  const total = expenses.reduce((sum, e) => sum + e.amount, 0);
  return <p>Total {total}</p>;
}
```

If the calculation is slow wrap it in `useMemo` with the source as its dependency. That is memoization at the component level.

---

## 3. Selectors and Memoization

In a store the computing happens inside selectors. Components ask for `selectBalances(state)` and never reach into the state shape themselves. If the shape changes only the selectors change.

A plain selector recomputes every time it is called. That is fine for a sum over ten items. It is not fine for a settle up plan over 400 expenses that runs after every action in the app. `createSelector` from Reselect fixes that problem. Redux Toolkit exports the same function.

```js
import { createSelector } from "@reduxjs/toolkit";

const selectExpenses = (state) => state.trip.expenses;
const selectMembers = (state) => state.trip.members;

export const selectBalances = createSelector([selectExpenses, selectMembers], (expenses, members) => {
  const balances = Object.fromEntries(members.map((m) => [m, 0]));
  for (const e of expenses) {
    balances[e.paidBy] += e.amount;
    for (const m of members) balances[m] -= e.amount / members.length;
  }
  return balances;
});

export const selectSettleUp = createSelector([selectBalances], (balances) => settleUp(balances));
```

![The selector is called with the state. Input selectors pick the expenses and members. If they are the same references as last time the saved result is returned. If not the result function runs again and the new result is saved and returned](../images/derived-state-and-selectors/memo.png)

*Cheap checks first. The heavy work runs only when an input really changed.*

The check compares references and not contents. That is why it is cheap. It is also why it depends on immutable updates. A reducer that returns a new expenses array on every change makes the check correct. A reducer that pushes into the old array would hide the change. Two more rules keep memoization working.

- **Input selectors must only pick.** If an input selector filters or maps it hands back a fresh array on each call and the cache never hits.
- **Selectors can build on selectors.** `selectSettleUp` takes `selectBalances` as its input so the balances are computed once for both.

---

## 4. Selectors and Redraws

Memoization is not only about saving work. It also decides how often components draw.

`useSelector` runs its selector after every dispatched action. It compares the new result with the last one using strict equality and redraws the component only when they differ. A selector that returns a fresh array or object each time therefore redraws its component on every action. That includes actions that have nothing to do with it. Recent versions of React Redux warn in development when a selector returns a different result for the same input.

| Selector Returns | Example | Redraws |
|---|---|---|
| A number or string | selectBalances(state)[name] | Only when the value changes |
| A new array every call | state.trip.expenses.filter(isFood) | After every action |
| A memoized array | selectFoodExpenses(state) | Only when expenses change |
| A new object of picked fields | ({ name: s.name, city: s.city }) | After every action unless you pass shallowEqual |

Selectors that take an argument need one more step. Suppose four member cards each call one shared selector with their own name. If that selector remembers only its last call then each card overwrites the cache of the card before it.

![With one shared selector the Karthik card and the Divya card each ask and miss the cache. The selector gives back a fresh array each time and every card redraws on every action. With one selector per card each card asks its own cache and gets the same array until expenses change. No card redraws for chat messages](../images/derived-state-and-selectors/cards.png)

*Give each card its own selector so its cache is never overwritten.*

A selector factory gives each component its own memoized selector.

```js
const makeSelectPaidBy = () =>
  createSelector([selectExpenses, (state, name) => name], (expenses, name) =>
    expenses.filter((e) => e.paidBy === name),
  );

function MemberCard({ name }) {
  const selectPaidBy = useMemo(makeSelectPaidBy, []);
  const paid = useSelector((state) => selectPaidBy(state, name));
  return <ExpenseList title={name} items={paid} />;
}
```

> **Golden Rule**
> 
> Store only the facts. Compute everything else in selectors and make sure a selector returns the same reference when its inputs have not changed.

---

## 5. A Real Story: The Cab That Still Counted

Vellore has a large student crowd thanks to its engineering university and its well known medical college. A small startup there built an app that students use to split costs on group trips.

The first version stored balances in the store right next to the expenses. Adding an expense updated both. Editing and deleting updated only the expenses. On a trip to Yelagiri Meena added ₹1,800 for a cab and then deleted it when the booking was cancelled. Her balance still counted the cab. Karthik paid her back for a ride that never happened.

![Meena adds a ₹1,800 cab. The expense is saved and the stored balances are updated. The cab is cancelled and the expense is deleted. The expense is removed from the list but the stored balances still count the cab](../images/derived-state-and-selectors/story-bug.png)

*Adding updated the copy. Deleting forgot it.*

Frontend developer Harini Balaji deleted the stored balances and computed them in a plain selector. The wrong balances disappeared and a new problem arrived. The trip screen also had a group chat. On long trips with hundreds of expenses every chat message worked out who pays whom again and redrew the sheet and all the member cards. Typing a reply felt sticky on the budget phones most students carried. Product lead Vignesh Rajan opened the React profiler with her and the cause was clear.

> 💡 **Step by Step**
> 
> - Harini listed every value on the trip screen and marked it source or derived. Only expenses and members and the filter stayed in the store.
> - Balances and the settle up plan and the trip total became selectors. No reducer wrote them anymore.
> - She wrapped the balance and settle up selectors in `createSelector` with plain input selectors.
> - `selectSettleUp` took `selectBalances` as its input so the balances were computed once.
> - Each member card got its own selector from a factory. The shared selector had been missing its cache on every call.
> - She checked the profiler again while sending fifty chat messages. The sheet and the cards did not draw once.

Balance complaints stopped because there was no copy left to drift. Typing in the trip chat felt instant again on the same phones.

---

## 6. Count the Work and the Redraws

This demo builds a small store with 400 trip expenses. It first keeps balances as a stored copy and shows how they drift. Then it sends fifty chat messages through a plain selector and a memoized one. Last it compares one shared selector with one selector per member card.

The code needs Node.js 18 or newer and uses no packages.

```js
const MEMBERS = ["Karthik", "Divya", "Arun", "Meena"];
const rupees = (n) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 }).format(n);
const signed = (n) => `${n >= 0 ? "+" : "-"}${rupees(Math.abs(n))}`;
const tripExpenses = () => Array.from({ length: 400 }, (_, i) => ({ id: `e${i + 1}`, paidBy: MEMBERS[i % 4], amount: 40 * (3 + ((i * 7) % 20)) }));

let expenseReads = 0;
function computeBalances(expenses) {
  const balances = Object.fromEntries(MEMBERS.map((m) => [m, 0]));
  for (const e of expenses) {
    expenseReads++;
    balances[e.paidBy] += e.amount;
    for (const m of MEMBERS) balances[m] -= e.amount / MEMBERS.length;
  }
  return balances;
}
function settleUp(balances) {
  const debtors = Object.entries(balances).filter(([, v]) => v < 0).map(([n, v]) => [n, -v]).sort((a, b) => b[1] - a[1]);
  const creditors = Object.entries(balances).filter(([, v]) => v > 0).sort((a, b) => b[1] - a[1]);
  const moves = [];
  while (debtors.length && creditors.length) {
    const pay = Math.min(debtors[0][1], creditors[0][1]);
    moves.push(`${debtors[0][0]} pays ${creditors[0][0]} ${rupees(pay)}`);
    debtors[0][1] -= pay;
    creditors[0][1] -= pay;
    if (debtors[0][1] === 0) debtors.shift();
    if (creditors[0][1] === 0) creditors.shift();
  }
  return moves;
}

function reducer(state, action) {
  switch (action.type) {
    case "expenses/added":
      return { ...state, expenses: [...state.expenses, action.payload] };
    case "expenses/deleted":
      return { ...state, expenses: state.expenses.filter((e) => e.id !== action.payload) };
    case "chat/messageReceived":
      return { ...state, messages: state.messages + 1 };
    default:
      return state;
  }
}
function createStore(reduce, state) {
  const listeners = new Set();
  return {
    getState: () => state,
    dispatch(action) {
      state = reduce(state, action);
      listeners.forEach((l) => l());
    },
    subscribe: (l) => listeners.add(l),
  };
}
function mount(store, selector, ...args) {
  let last = selector(store.getState(), ...args);
  const view = { redraws: 0 };
  store.subscribe(() => {
    const next = selector(store.getState(), ...args);
    if (next !== last) view.redraws++;
    last = next;
  });
  return view;
}
function createSelector(inputs, compute) {
  let lastArgs = null;
  let lastResult;
  return (state, ...rest) => {
    const args = inputs.map((input) => input(state, ...rest));
    if (lastArgs && args.every((a, i) => a === lastArgs[i])) return lastResult;
    lastArgs = args;
    lastResult = compute(...args);
    return lastResult;
  };
}
const fresh = () => ({ expenses: tripExpenses(), messages: 0 });
const cab = { id: "e401", paidBy: "Meena", amount: 1800 };
const line = (balances) => MEMBERS.map((m) => `${m} ${signed(balances[m])}`).join("   ");

console.log("1. Balances kept in the store next to the expenses");
const storedReducer = (state, action) => {
  const next = reducer(state, action);
  if (action.type !== "expenses/added") return next;
  const balances = { ...state.balances, [action.payload.paidBy]: state.balances[action.payload.paidBy] + action.payload.amount };
  for (const m of MEMBERS) balances[m] -= action.payload.amount / MEMBERS.length;
  return { ...next, balances };
};
const kept = createStore(storedReducer, { ...fresh(), balances: computeBalances(tripExpenses()) });
kept.dispatch({ type: "expenses/added", payload: cab });
kept.dispatch({ type: "expenses/deleted", payload: "e401" });
console.log(`   stored    ${line(kept.getState().balances)}`);
console.log(`   derived   ${line(computeBalances(kept.getState().expenses))}`);

console.log("\n2. The settle up list while 50 chat messages arrive and then one expense");
const selectExpenses = (state) => state.expenses;
const plainSettleUp = (state) => settleUp(computeBalances(state.expenses));
const memoSettleUp = createSelector([selectExpenses], (expenses) => settleUp(computeBalances(expenses)));
for (const [label, selector] of [["plain selector", plainSettleUp], ["createSelector", memoSettleUp]]) {
  const store = createStore(reducer, fresh());
  expenseReads = 0;
  const list = mount(store, selector);
  for (let i = 0; i < 50; i++) store.dispatch({ type: "chat/messageReceived" });
  const afterChat = { reads: expenseReads, redraws: list.redraws };
  store.dispatch({ type: "expenses/added", payload: cab });
  console.log(`   ${label.padEnd(15)} ${String(afterChat.reads).padStart(6)} expense reads   ${String(afterChat.redraws).padStart(2)} redraws during chat   ${list.redraws - afterChat.redraws} after the expense`);
}
const settled = createStore(reducer, fresh());
settled.dispatch({ type: "expenses/added", payload: cab });
console.log(`   settle up now: ${memoSettleUp(settled.getState()).join(" and ")}`);

console.log("\n3. Four member cards that list what each person paid while 50 chat messages arrive");
const makeSelectPaidBy = () =>
  createSelector([selectExpenses, (state, name) => name], (expenses, name) =>
    expenses.filter((e) => {
      expenseReads++;
      return e.paidBy === name;
    }),
  );
const shared = makeSelectPaidBy();
for (const [label, pick] of [["one shared", () => shared], ["one per card", makeSelectPaidBy]]) {
  const store = createStore(reducer, fresh());
  const rows = MEMBERS.map((m) => mount(store, pick(), m));
  expenseReads = 0;
  for (let i = 0; i < 50; i++) store.dispatch({ type: "chat/messageReceived" });
  const redraws = rows.reduce((sum, r) => sum + r.redraws, 0);
  console.log(`   ${label.padEnd(13)} ${String(expenseReads).padStart(6)} expense reads   ${String(redraws).padStart(3)} card redraws`);
}
```

Save the file as selectors.mjs and run `node selectors.mjs` in a terminal.

```plaintext
1. Balances kept in the store next to the expenses
   stored    Karthik -₹6,450   Divya +₹5,550   Arun +₹1,550   Meena -₹650
   derived   Karthik -₹6,000   Divya +₹6,000   Arun +₹2,000   Meena -₹2,000

2. The settle up list while 50 chat messages arrive and then one expense
   plain selector   20400 expense reads   50 redraws during chat   1 after the expense
   createSelector     400 expense reads    0 redraws during chat   1 after the expense
   settle up now: Karthik pays Divya ₹5,550 and Karthik pays Arun ₹900 and Meena pays Arun ₹650

3. Four member cards that list what each person paid while 50 chat messages arrive
   one shared     80000 expense reads   200 card redraws
   one per card       0 expense reads     0 card redraws
```

Here is what each part of the code does.

1. **computeBalances and settleUp.** The real work. One pass over the expenses and a plan of who pays whom.
2. **storedReducer.** Updates a stored balance copy when an expense is added and forgets it when one is deleted.
3. **mount.** Acts like useSelector. It runs a selector after each action and counts a redraw when the result is a new reference.
4. **createSelector.** A small memoized selector that remembers its last inputs and result.
5. **makeSelectPaidBy.** A selector factory that lists what one member paid.

The stored copy still credits Meena with ₹1,350 for the cancelled cab and charges each of the others ₹450 for it. The plain selector reads expenses over twenty thousand times and redraws fifty times for chat messages it does not care about. The memoized one computes once and redraws only after the new expense. One shared selector across four cards reads expenses eighty thousand times. One selector per card reads nothing at all.

Try these changes yourself.

1. Make an input selector filter the expenses and watch the memoized numbers jump.
2. Change the reducer to push into the old expenses array and see the new expense go missing.
3. Add a selector for the trip total and reuse it inside the settle up selector.

---

## 7. Common Mistakes

These mistakes show up in almost every growing store.

- Storing totals and counts and filtered lists next to their source.
- Syncing a derived value into component state with an effect.
- Doing heavy work in a selector that is not memoized.
- Writing input selectors that filter or map.
- Returning a new object from `useSelector` on every call.
- Sharing one memoized selector across many components that pass different arguments.
- Memoizing tiny calculations that cost less than the cache check.

- **Store It**: Facts that only the user or the server can supply. Expenses and members and the chosen filter.
- **Derive It**: Anything you can compute from those facts. Balances and totals and counts and filtered or sorted lists.

---

## 8. Interview Questions

These questions check whether derived state and selectors are clear.

| Question | Short Answer |
|---|---|
| What is derived state? | A value you can compute from other state such as a total or a filtered list. |
| Why not store derived values? | Every write path must update the copy. Miss one and it drifts. |
| What does createSelector add? | It recomputes only when its input selectors return new references. |
| Why must input selectors only pick values? | A filter or map returns a new array each time so the cache never hits. |
| When does useSelector redraw a component? | When the selector result is not strictly equal to the previous result. |
| Why use a selector factory? | So each component with its own argument gets its own cache. |
| How does this relate to immutability? | Memoized selectors compare references. They only see a change when reducers return new objects. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Store source facts and compute every other value.
- Selectors hide the state shape and compute values for screens.
- createSelector skips the heavy work when inputs are unchanged.
- Input selectors only pick and selectors can build on other selectors.
- useSelector redraws when the result is a new reference.
- Use a selector factory when each component passes its own argument.

The next lesson **Immutable Updates** shows how reducers return new objects so these reference checks stay correct.
