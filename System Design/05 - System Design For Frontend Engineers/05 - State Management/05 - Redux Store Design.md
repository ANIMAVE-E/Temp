# Redux Store Design

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/redux-store-design

Redux gives you one store and strict rules for changing it. It does not tell you what to keep in that store or how to shape it. Those choices decide whether the store still reads clearly two years later or turns into a cupboard of copies and setters that nobody dares to clean. **Redux store design** is the work of deciding what goes into the store and how the state tree splits into slices and how each action is named.

![Three homes for data in a tile ordering app. The Redux store holds the cart with boxes per tile and the checkout step and status and the session with the dealer and city. A query cache holds the tile catalogue and stock and past orders and the credit limit. Components keep whether the drawer is open and the search text and the hovered card](../images/redux-store-design/overview.png)

*The store keeps shared client data. Server data and screen details live elsewhere.*

This lesson covers what belongs in a Redux store and how to shape slices around data instead of screens. It also shows why actions should describe events and not act as setters. You will read how a tile maker in Morbi shipped short orders because one quantity lived in three slices. A demo then runs the same dealer session through two store designs and compares the screens and the action logs.

---

## 1. Understanding Redux Store Design

These words come up in every conversation about Redux.

- **Store:** The single object that holds the state tree. Components read from it and send actions to it.
- **State tree:** The plain JavaScript object inside the store. Its top level keys are slices.
- **Slice:** One top level part of the tree such as `cart` or `checkout`. One reducer owns it.
- **Reducer:** A pure function that takes the current state and an action and returns the next state.
- **Root reducer:** The reducer built with `combineReducers`. It hands each action to every slice reducer.
- **Action:** A plain object with a `type` and an optional `payload` that describes something that happened.
- **Setter action:** An action that only says which field to overwrite such as SET_TOTAL.
- **Event action:** An action named after what the user or the system did such as `cart/boxesChanged`.
- **Serializable:** Data that can be turned into JSON and back without losing anything.

> 💡 **Think of It Like This**
> 
> Think about the sorting room of a head post office. Every letter that comes in passes one counter. A register at that counter records each letter in the order it arrived. The sorter reads the pin code and drops the letter into the pigeonhole for that area. Each row of pigeonholes belongs to one area and one sorter.
> 
> A well run room labels its pigeonholes by area and never by the name of the postman who carries them. A letter sits in one hole and is never copied into two. The postman's lunch box does not go into a pigeonhole at all.
> 
> **The sorting room is the store and each row of pigeonholes is a slice. A letter is an action and the sorter for a row is its slice reducer. The register is the action log in Redux DevTools. Labelling holes by area is shaping state by data. The lunch box is local UI state that never belonged in the store.**

---

## 2. What Belongs in the Store

The first design question is not how to shape the store. It is what to leave out of it. The official Redux style guide asks you to decide where each piece of state should live before you add it.

| Value | Example in a Tile App | Best Home | Why |
|---|---|---|---|
| Shared client data | Cart lines and the checkout step | Redux store | Many screens read it and many events change it |
| Server data | Tile catalogue and stock levels | A query cache such as RTK Query | It needs refetching and expiry rules |
| Local UI state | Whether the cart drawer is open | The component | Nobody else reads it |
| Form drafts | A delivery address being typed | Form state | It changes on every key press |
| URL state | The selected tile size filter | The address bar | A shared link must open the same view |
| Derived values | Cart total and total boxes | A selector | A stored copy can drift |
| Non serializable values | A Date object or a promise or a socket | Outside the store | DevTools and persistence need plain data |

After this sorting most apps have a small store. That is a good sign.

Keep values plain. Store a time as an ISO string or a number of milliseconds and not as a Date object. In development `configureStore` from Redux Toolkit adds checks that catch state mutations and values that are not serializable. Those checks exist because DevTools replay and saving state to storage both break on such values.

---

## 3. Shaping the State Tree

Once you know what goes in you decide the shape. The style guide gives one clear rule here. Organise state by data type and not by component.

![Shaped by screens the store has orderScreen and cartDrawer and checkoutPage and each one holds its own lines and total. Shaped by data the store has cart with boxes per tile and checkout with the step and status and session with the dealer and city](../images/redux-store-design/shapes.png)

*Screens come and go. The data they show stays the same.*

A store shaped by screens copies the same cart into every screen that shows it. Add a fourth screen and you add a fourth copy. A store shaped by data keeps the cart once and lets any screen read it.

- **Name slices after the data they hold.** Use cart and checkout and session. Never use orderScreen.
- **Let one reducer own each slice.** No component or other slice should build the next value of that slice.
- **Keep the tree minimal.** Totals and counts come from selectors. A later lesson covers them in depth.
- **Store shared records by id.** When many lists show the same record keep one copy. The next lesson covers that shape.
- **Prefer one status field.** A value such as idle or placing or placed or failed beats three booleans that can disagree.

Here is the tree for the tile app written as a TypeScript type.

```typescript
type CartLine = { tileId: string; boxes: number };

type RootState = {
  session: { dealerId: string; city: string };
  cart: { lines: CartLine[] };
  checkout: {
    step: "cart" | "address" | "review";
    status: "idle" | "placing" | "placed" | "failed";
    error: string | null;
    placedAt: string | null;
  };
};
```

There is no total and no catalogue here. There is no drawer flag either. Every field is plain data and every field has exactly one owner.

---

## 4. Actions That Describe Events

The second big choice is how to name actions. Redux works best when an action says what happened and the reducers decide what that means for their own slice.

| Setter Style | Event Style |
|---|---|
| SET_DRAWER_LINES and SET_CHECKOUT_LINES | cart/boxesChanged |
| SET_ORDER_TOTAL and SET_DRAWER_TOTAL | No action. A selector computes the total |
| SET_STATUS placed and CLEAR_CART | checkout/orderPlaced |
| SET_LOADING true and SET_ERROR null | checkout/placeOrderStarted |

Setters push the thinking into components. The component must know every field that should change and must remember to send all of them. Events keep that knowledge inside the reducers. The style guide also warns against dispatching many actions in a row for one user event.

![The action checkout/orderPlaced goes to the root reducer which passes it to every slice. The cart reducer empties the lines. The checkout reducer sets the status to placed. The session reducer keeps its state. Components then compare old and new values through useSelector](../images/redux-store-design/one-event.png)

*One event and many slices that each decide their own change.*

In Redux Toolkit a slice reacts to another slice's action through `extraReducers`. The action type is the slice name and the reducer key joined by a slash.

```js
import { createSlice } from "@reduxjs/toolkit";

const checkoutSlice = createSlice({
  name: "checkout",
  initialState: { step: "cart", status: "idle", error: null, placedAt: null },
  reducers: {
    orderPlaced(state, action) {
      state.status = "placed";
      state.placedAt = action.payload.placedAt;
    },
  },
});

export const { orderPlaced } = checkoutSlice.actions;

const cartSlice = createSlice({
  name: "cart",
  initialState: { lines: [] },
  reducers: {
    boxesChanged(state, action) {
      const line = state.lines.find((l) => l.tileId === action.payload.tileId);
      line.boxes = action.payload.boxes;
    },
  },
  extraReducers: (builder) => {
    builder.addCase(orderPlaced, (state) => {
      state.lines = [];
    });
  },
});
```

The reducers look like they change state in place. They do not. `createSlice` runs them through Immer which produces a new object. A later lesson in this module explains immutable updates properly.

Components read through `useSelector`. It runs the selector again after every dispatched action and compares the result with the last one using strict equality. A new result causes a redraw. So a small store with stable references keeps redraws low as well.

> **Golden Rule**
> 
> Shape the store around your data and name actions after what happened. Screens and buttons change every quarter. The data and the events stay.

---

## 5. A Real Story: The Invoice That Said 100 Boxes

Morbi in Gujarat has hundreds of ceramic tile factories that sell to dealers across India. One tile maker there runs a web app where dealers order tiles by the box.

The Redux store had grown one screen at a time. Each new screen got a slice named after itself. There was orderScreen and cartDrawer and checkoutPage. Each one held its own copy of the cart lines and a stored total. A click on the order screen dispatched six setter actions so that all three copies stayed in step.

Months later a new developer built a quantity stepper inside the drawer. It dispatched only the two drawer setters because he did not know the other copies existed. A dealer in Indore raised Statuario tiles from 100 to 120 boxes in the drawer and placed the order. Checkout still held 100 and the invoice went out for 100. The truck left Morbi twenty boxes short.

![The dealer changes Statuario to 120 in the drawer. The cartDrawer copy says 120 boxes. The checkoutPage and orderScreen copies are never told and still say 100 boxes. The invoice goes out for 100 boxes](../images/redux-store-design/story-bug.png)

*One change reached one copy. The invoice was built from another.*

Founder Bhavesh Kalariya opened Redux DevTools on a support call. The log was a long run of SET_DRAWER_LINES and SET_CHECKOUT_TOTAL that said nothing about what the dealer did. Frontend developer Dhaval Sanghani was asked to redesign the store and not just patch the stepper.

> 💡 **Step by Step**
> 
> - Dhaval listed every value in the store and wrote its home next to it. The catalogue and stock moved to RTK Query. The drawer flag went back into the drawer component.
> - The three screen slices became one cart slice with a line per tile and a checkout slice with a single status field.
> - Every setter became an event named after what the dealer did. One `cart/boxesChanged` action replaced four setters.
> - Stored totals were deleted. Every screen now read the total through one selector.
> - The cart and checkout slices both handled `checkout/orderPlaced`. One click now sent one action.
> - The order time became an ISO string. The development checks in `configureStore` then passed with no warnings.

![The event cart/boxesChanged for Statuario 120 updates the cart slice which keeps one line per tile. The selector selectCartTotal computes the total and the order screen and cart drawer and checkout page all read from it](../images/redux-store-design/story-fix.png)

*One line for Statuario and one selector for the total.*

Short shipments caused by wrong counts stopped. The action log now read like the dealer's own session. Boxes added and boxes changed and order placed. Bhavesh's support team could follow it without asking a developer.

---

## 6. Two Store Designs in JavaScript

This demo builds a tiny `createStore` and `combineReducers` by hand. It runs the same dealer session through a store shaped by screens with setters and then through a store shaped by data with events. It ends by checking both trees for values that are not plain data.

The code needs Node.js 18 or newer and uses no packages.

```js
const TILES = {
  t1: { name: "Statuario 600x1200", pricePerBox: 1450 },
  t2: { name: "Wood plank 200x1200", pricePerBox: 780 },
};
const rupees = (n) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 }).format(n);
const sumLines = (lines) => lines.reduce((sum, l) => sum + l.boxes * TILES[l.tileId].pricePerBox, 0);
const boxesOf = (lines, tileId) => lines.find((l) => l.tileId === tileId)?.boxes ?? 0;

function createStore(reducer) {
  let state = reducer(undefined, { type: "@@init" });
  const log = [];
  return {
    getState: () => state,
    dispatch(action) {
      state = reducer(state, action);
      log.push(action.type);
    },
    log,
  };
}

function combineReducers(slices) {
  return (state = {}, action) => {
    const next = {};
    for (const [key, slice] of Object.entries(slices)) next[key] = slice(state[key], action);
    return next;
  };
}

const isPlain = (v) => v === null || ["string", "number", "boolean"].includes(typeof v) || Array.isArray(v) || Object.getPrototypeOf(v) === Object.prototype;
function findNonSerializable(value, path = "state") {
  if (!isPlain(value)) return [`${path} is a ${value.constructor?.name ?? typeof value}`];
  if (value && typeof value === "object") return Object.entries(value).flatMap(([k, v]) => findNonSerializable(v, Array.isArray(value) ? `${path}[${k}]` : `${path}.${k}`));
  return [];
}

const show = (screen, lines, total) => console.log(`   ${screen.padEnd(14)}Statuario ${String(boxesOf(lines, "t1")).padStart(3)} boxes   total ${rupees(total)}`);

console.log("1. A store shaped like the screens with setter actions");
const setterSlice = (prefix) => (state = { lines: [], total: 0 }, action) => {
  if (action.type === `SET_${prefix}_LINES`) return { ...state, lines: action.payload };
  if (action.type === `SET_${prefix}_TOTAL`) return { ...state, total: action.payload };
  if (action.type === `SET_${prefix}_PLACED_AT`) return { ...state, placedAt: action.payload };
  return state;
};
const screens = createStore(combineReducers({ orderScreen: setterSlice("ORDER"), cartDrawer: setterSlice("DRAWER"), checkoutPage: setterSlice("CHECKOUT") }));
const firstLines = [{ tileId: "t1", boxes: 100 }, { tileId: "t2", boxes: 60 }];
for (const prefix of ["ORDER", "DRAWER", "CHECKOUT"]) {
  screens.dispatch({ type: `SET_${prefix}_LINES`, payload: firstLines });
  screens.dispatch({ type: `SET_${prefix}_TOTAL`, payload: sumLines(firstLines) });
}
const changedLines = firstLines.map((l) => (l.tileId === "t1" ? { ...l, boxes: 120 } : l));
screens.dispatch({ type: "SET_DRAWER_LINES", payload: changedLines });
screens.dispatch({ type: "SET_DRAWER_TOTAL", payload: sumLines(changedLines) });
screens.dispatch({ type: "SET_CHECKOUT_PLACED_AT", payload: new Date(Date.UTC(2026, 10, 3, 6, 30)) });
const s1 = screens.getState();
show("order screen", s1.orderScreen.lines, s1.orderScreen.total);
show("cart drawer", s1.cartDrawer.lines, s1.cartDrawer.total);
show("checkout", s1.checkoutPage.lines, s1.checkoutPage.total);
const copies1 = Object.values(s1).filter((slice) => slice.lines.some((l) => l.tileId === "t1")).length;
console.log(`   places that hold the Statuario count: ${copies1}`);

console.log("\n2. A store shaped by data with event actions");
const cart = (state = { lines: [] }, action) => {
  switch (action.type) {
    case "cart/boxesAdded":
      return { lines: [...state.lines, { ...action.payload }] };
    case "cart/boxesChanged":
      return { lines: state.lines.map((l) => (l.tileId === action.payload.tileId ? { ...l, boxes: action.payload.boxes } : l)) };
    case "checkout/orderPlaced":
      return { lines: [] };
    default:
      return state;
  }
};
const checkout = (state = { status: "idle", lastOrder: null }, action) => {
  if (action.type === "checkout/started") return { ...state, status: "reviewing" };
  if (action.type === "checkout/orderPlaced") return { status: "placed", lastOrder: action.payload };
  return state;
};
const session = (state = { dealerId: "D-311", city: "Indore" }) => state;
const data = createStore(combineReducers({ session, cart, checkout }));
const selectLines = (state) => state.cart.lines;
const selectCartTotal = (state) => sumLines(state.cart.lines);
data.dispatch({ type: "cart/boxesAdded", payload: { tileId: "t1", boxes: 100 } });
data.dispatch({ type: "cart/boxesAdded", payload: { tileId: "t2", boxes: 60 } });
data.dispatch({ type: "cart/boxesChanged", payload: { tileId: "t1", boxes: 120 } });
data.dispatch({ type: "checkout/started" });
const s2 = data.getState();
for (const screen of ["order screen", "cart drawer", "checkout"]) show(screen, selectLines(s2), selectCartTotal(s2));
console.log(`   places that hold the Statuario count: ${selectLines(s2).filter((l) => l.tileId === "t1").length}`);
data.dispatch({ type: "checkout/orderPlaced", payload: { id: "MRB-1042", lines: selectLines(s2), placedAt: "2026-11-03T06:30:00.000Z" } });
const s3 = data.getState();
console.log(`   after checkout/orderPlaced   cart lines ${s3.cart.lines.length}   checkout ${s3.checkout.status}   order ${s3.checkout.lastOrder.id} with ${boxesOf(s3.checkout.lastOrder.lines, "t1")} Statuario boxes`);

console.log("\n3. The action logs");
console.log(`   screens  ${screens.log.length} actions of ${new Set(screens.log).size} types: ${[...new Set(screens.log)].join(" ")}`);
console.log(`   data     ${data.log.length} actions: ${data.log.join(" > ")}`);

console.log("\n4. Values that are not plain data");
const bad1 = findNonSerializable(screens.getState());
const bad2 = findNonSerializable(data.getState());
console.log(`   screens  ${bad1.length ? bad1.join(" and ") : "none"}`);
console.log(`   data     ${bad2.length ? bad2.join(" and ") : "none"}`);
```

Save the file as store_design.mjs and run `node store_design.mjs` in a terminal.

```plaintext
1. A store shaped like the screens with setter actions
   order screen  Statuario 100 boxes   total ₹1,91,800
   cart drawer   Statuario 120 boxes   total ₹2,20,800
   checkout      Statuario 100 boxes   total ₹1,91,800
   places that hold the Statuario count: 3

2. A store shaped by data with event actions
   order screen  Statuario 120 boxes   total ₹2,20,800
   cart drawer   Statuario 120 boxes   total ₹2,20,800
   checkout      Statuario 120 boxes   total ₹2,20,800
   places that hold the Statuario count: 1
   after checkout/orderPlaced   cart lines 0   checkout placed   order MRB-1042 with 120 Statuario boxes

3. The action logs
   screens  9 actions of 7 types: SET_ORDER_LINES SET_ORDER_TOTAL SET_DRAWER_LINES SET_DRAWER_TOTAL SET_CHECKOUT_LINES SET_CHECKOUT_TOTAL SET_CHECKOUT_PLACED_AT
   data     5 actions: cart/boxesAdded > cart/boxesAdded > cart/boxesChanged > checkout/started > checkout/orderPlaced

4. Values that are not plain data
   screens  state.checkoutPage.placedAt is a Date
   data     none
```

Here is what each part of the code does.

1. **createStore and combineReducers.** Small versions of the Redux functions. The store keeps a log of action types.
2. **setterSlice.** The old design. Each screen slice accepts setters for its lines and total and order time.
3. **cart and checkout and session.** The new design. Each slice holds one kind of data and reacts to events.
4. **selectLines and selectCartTotal.** Every screen reads the same lines and computes the total from them.
5. **findNonSerializable.** Walks the tree and reports any value that is not a plain object or array or primitive.

In the first design the drawer shows 120 boxes while the other two screens still show 100. Its log holds nine actions that only name fields. In the second design all three screens agree and the log reads as five events. The check finds the Date object in the old tree and nothing in the new one.

Try these changes yourself.

1. Add a fourth screen slice to the first design and count the setters one click now needs.
2. Add a `cart/tileRemoved` event and handle it only in the cart slice.
3. Put a Set of favourite tile ids into session and watch the check report it.

---

## 7. Common Mistakes

These mistakes make a Redux store harder to trust with every sprint.

- Naming slices after screens or components instead of data.
- Storing totals and counts that a selector can compute.
- Writing setter actions and dispatching several of them for one click.
- Keeping server data in a slice with hand written loading flags.
- Putting Date objects or promises or class instances into state.
- Moving every open menu and hover flag into the global store.
- Building the next state in a component and dispatching it whole.
- Creating a second store for one app.

---

## 8. Interview Questions

These questions check whether the store design ideas are clear.

| Question | Short Answer |
|---|---|
| What are the three principles of Redux? | A single store holds the state. State is read only and changes only through actions. Pure reducers compute each change. |
| How should you split a Redux store? | Into slices named after data types such as cart and checkout. Not after screens. |
| What should stay out of the store? | Server cache data and local UI flags and form drafts and anything that is not serializable. |
| Why prefer event actions over setters? | Events keep the logic in reducers and let many slices react to one action. The log also explains what the user did. |
| How does one slice respond to another slice's action? | Through extraReducers in Redux Toolkit or a matching case in a plain reducer. |
| Why keep state serializable? | DevTools replay and persistence need plain data. Redux Toolkit warns about other values in development. |
| When does useSelector cause a redraw? | When its result is not strictly equal to the previous result after a dispatch. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Decide where each value lives before you add it to the store.
- Shape slices around data types and not around screens.
- Let one reducer own each slice and keep the tree minimal.
- Name actions after events and let many reducers handle one event.
- Keep state plain and serializable.
- Keep server data in a query cache and local flags in components.

The next lesson **Normalized Client Store** shows how to store related records by id so every list reads the same copy.
