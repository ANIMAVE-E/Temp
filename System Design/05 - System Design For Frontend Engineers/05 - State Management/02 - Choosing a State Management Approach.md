# Choosing a State Management Approach

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/choosing-a-state-management-approach

Many teams start state management with a question like Redux or Zustand. That question comes too early. Before choosing a library you need to know what state the app actually has. Server data and URL values and form drafts each have tools built for them. What is left after those is usually a handful of shared client values. The library choice only has to fit that handful. It should also fit the team that will maintain it.

![List every value the screens use and sort each one into five kinds. Server data and shareable filters and forms get their own tools. What remains is shared client state. Pick the smallest tool that fits it and write the decision down](../images/choosing-a-state-management-approach/overview.png)

*Sort first. Choose a library last.*

This lesson walks through the families of state tools and what each one is good at. It gives you a short set of questions for choosing among them and shows one feature written two ways. It also covers a server rendering trap that every store has. You will read how a travel startup in Jammu chose two different approaches for two products. A demo then turns a list of values into a recommendation.

---

## 1. Understanding State Management Approaches

These words come up when teams compare state tools.

- **State management approach:** The set of tools and rules a team uses to hold and change state across an app.
- **Store:** An object outside the component tree that holds shared state and tells components when it changes.
- **Selector:** A function that picks one slice of a store. A component redraws only when its slice changes.
- **Action:** A plain object that describes something that happened such as a booking being assigned.
- **Atom:** A small independent piece of state that components and other atoms can read.
- **State machine:** A model where a flow can be in one of a few named states and moves only along allowed transitions.
- **Query cache:** A cache for server responses keyed by request with rules for refetching.
- **Decision record:** A short note that says what was chosen and why and what would make the team revisit it.

> 💡 **Think of It Like This**
> 
> Think about how different shops keep track of money. A tea stall owner keeps cash in a drawer and a QR code on the counter. He made every sale himself so he needs nothing more.
> 
> A medical store prints a bill for every sale because an inspector may ask for one. A supermarket with ten counters runs one billing system that every counter shares. It logs who sold what and when so any mistake can be traced later.
> 
> Nobody buys supermarket software for a tea stall. No supermarket runs on a drawer. And none of them keeps the bank balance in the drawer. The bank owns that and the shop only checks it.
> 
> **The drawer is built in component state. The bill book is a small store. Supermarket billing with its log is a Redux style store with actions. The bank balance is server state that belongs in a query cache. Choose by how many hands touch the money and how often you must trace a sale.**

---

## 2. The Families of State Tools

There are dozens of libraries but most fall into a few families. Each family is built around one idea.

| Family | Examples | Core Idea | Fits Well | Watch Out For |
|---|---|---|---|---|
| Built in | useState and useReducer and context | State lives in components and context passes it down | Small apps and values that change rarely | Every context reader redraws on each change |
| Action based store | Redux Toolkit | One store and every change is an action handled by a reducer | Large shared state and big teams that want every change logged | More files and more ceremony |
| Small hook store | Zustand | A store you read through a hook with a selector | Moderate shared state with little setup | Few rules so the team must add its own |
| Atoms | Jotai | Many small pieces that combine into derived values | Editors and dashboards with many independent values | Many atoms can be hard to follow |
| Observables | MobX | Mutable objects that track who reads them | Rich domain models and teams used to classes | Changes can happen from anywhere |
| State machines | XState | Named states and allowed transitions | Checkout or upload flows with fixed steps | Too heavy for a simple toggle |
| Query caches | TanStack Query and SWR and RTK Query and Apollo Client | Server responses cached by key with refetch rules | All server state | Not meant for state the client owns |

Redux Toolkit is the officially recommended way to write Redux today and it includes RTK Query for server data. Redux DevTools can replay the action log and step back through it. That is the main reason big teams pick it. Zustand and Jotai give up that strict structure in exchange for very little setup.

---

## 3. Questions That Decide

Once those three kinds have their own homes ask these questions about what is left.

![If no shared client state is left built in state is enough. If a flow has strict steps use a state machine for it. If a few values change rarely use context. If you need an action log or there are many values use a store built on actions. Otherwise use a small hook store or atoms](../images/choosing-a-state-management-approach/decision.png)

*Ask about the leftover client state only.*

- **How much is left?** Three values and thirty values need very different tools.
- **How often does it change and who reads it?** A value that changes many times a second and is read by many components needs selectors. Context would redraw every reader.
- **Must every change be traceable?** When support asks who moved what and when an action log answers it.
- **Is there a flow that must never skip a step?** It is safer as a state machine.
- **Who will maintain it?** Ten developers who join and leave need firm conventions. Two developers can live with fewer rules.
- **Does the page render on the server?** Then every store must be created per request.

The last question catches many teams. A store created at the top of a module lives once per server process. Every request shares it.

![With one store in a module requests from Anjali and Imran share a store on the server and Imran may see Anjali's cart. With a store per request each of them gets their own store](../images/choosing-a-state-management-approach/ssr.png)

*On the server a module level store is shared by every user.*

The Redux and Zustand docs both tell you to create the store inside a request when you render on the server. Pass it down through a provider instead of importing a single copy.

> **Golden Rule**
> 
> Choose the approach for the state you have and the team you have. Never for the library you used last year.

---

## 4. One Feature in Two Tools

Here is the same shared value written with Zustand and then with Redux Toolkit. A pilgrim count in a trip cart is read by the header and the summary and the checkout.

```js
import { create } from "zustand";

const useTripStore = create((set) => ({
  pilgrims: 2,
  addPilgrim: () => set((s) => ({ pilgrims: s.pilgrims + 1 })),
}));

const pilgrims = useTripStore((s) => s.pilgrims);
```

```js
import { configureStore, createSlice } from "@reduxjs/toolkit";

const trip = createSlice({
  name: "trip",
  initialState: { pilgrims: 2 },
  reducers: {
    pilgrimAdded: (state) => {
      state.pilgrims += 1;
    },
  },
});

export const store = configureStore({ reducer: { trip: trip.reducer } });

const pilgrims = useSelector((s) => s.trip.pilgrims);
dispatch(trip.actions.pilgrimAdded());
```

Both components redraw only when the pilgrim count changes. The Zustand version is shorter and needs no provider in a client only app. The Redux version names the event as an action. That action shows up in the devtools log with the state before and after it. For one value the extra lines buy little. For a busy screen with many people working on it the log can save hours.

- **Less Ceremony**: Built in state and small hook stores and atoms. Quick to write and easy to read. Best when the shared state is small and the team is small.
- **More Structure**: Action based stores and state machines. More code per feature but every change is named and traceable. Best when many people change the same busy state.

---

## 5. A Real Story: Two Products and Two Choices

Many pilgrims to the Vaishno Devi shrine pass through Jammu on the way to Katra. A travel startup in Jammu runs two products. Pilgrims use a booking app for hotel rooms and taxis. Taxi operators use a dispatch board where staff drag bookings onto drivers and watch the cars move on a map.

Both were being rebuilt at the same time and the frontend team could not agree. Frontend lead Vikrant Jamwal had used Redux at his last job and wanted it everywhere. Developer Ritu Manhas wanted Zustand everywhere because it was smaller. After two weeks of debate Vikrant suggested they stop arguing about libraries and count their state instead.

> 💡 **Step by Step**
> 
> - Ritu listed every value on the main screens of both products and sorted each one into server and URL and form and local and global.
> - In both products server data went to a query cache and filters went to the URL. Forms got a form library.
> - The booking app had only three shared client values left. The session and language went into context. The trip cart changed often so it went into a small Zustand store.
> - The dispatch board had eight left. Selections and drags and unsaved assignments and an undo stack changed many times a minute. Support often asked who moved which booking.
> - So the board got Redux Toolkit with RTK Query. Its assign flow became a small state machine with picking and confirming and saving and failed states.
> - Vikrant wrote a one page decision record for each product with the reasons and the signs that would make them revisit it.

![The booking app uses TanStack Query for server data and the URL for filters. It has 3 shared client values with context for rare ones and Zustand for busy ones and no step flows. The dispatch board uses RTK Query and the URL. It has 8 shared client values with context for rare ones and Redux Toolkit for busy ones and a state machine for step flows](../images/choosing-a-state-management-approach/story.png)

*Same team and same week. Two different answers.*

A month later a dispatcher said a booking had jumped to the wrong driver. The action log showed two assign actions from a single drag that was dropped twice. Ritu fixed the drop handler in an hour. The booking app stayed small and fast on pilgrims' budget phones. Nobody argued about libraries again because the decision records already explained the choice.

---

## 6. From Inventory to Recommendation in JavaScript

This demo encodes the Jammu exercise. It takes the values of both products and sorts them by kind. It then places each shared client value and picks a store family for the busy ones.

The code needs Node.js 18 or newer and uses no packages.

```js
const KINDS = ["server", "url", "form", "local", "global"];
const HOMES = { server: "query cache", url: "router search params", form: "form library or form element", local: "useState inside the component" };

const bookingApp = [
  ...["hotels", "rooms", "taxiFares", "pastBookings", "profile", "offers"].map((name) => ({ name, kind: "server" })),
  ...["city", "checkIn", "guests", "sort"].map((name) => ({ name, kind: "url" })),
  ...["travellerForm", "paymentForm", "reviewForm"].map((name) => ({ name, kind: "form" })),
  ...["photoIndex", "mapZoom", "faqOpen"].map((name) => ({ name, kind: "local" })),
  { name: "session", kind: "global", perMinute: 0, readers: 9 },
  { name: "language", kind: "global", perMinute: 0, readers: 14 },
  { name: "tripCart", kind: "global", perMinute: 3, readers: 4 },
];

const dispatchBoard = [
  ...["bookings", "drivers", "driverPositions", "fares"].map((name) => ({ name, kind: "server" })),
  ...["date", "zone"].map((name) => ({ name, kind: "url" })),
  { name: "noteForm", kind: "form" },
  ...["tooltip", "columnWidths"].map((name) => ({ name, kind: "local" })),
  { name: "session", kind: "global", perMinute: 0, readers: 6 },
  { name: "selectedBookings", kind: "global", perMinute: 20, readers: 5, trace: true },
  { name: "dragInProgress", kind: "global", perMinute: 60, readers: 4 },
  { name: "pendingAssignments", kind: "global", perMinute: 10, readers: 6, trace: true },
  { name: "undoStack", kind: "global", perMinute: 10, readers: 3, trace: true },
  { name: "panelFilters", kind: "global", perMinute: 2, readers: 4 },
  { name: "followedDriver", kind: "global", perMinute: 1, readers: 3 },
  { name: "assignFlow", kind: "global", perMinute: 10, readers: 4, steps: ["picking", "confirming", "saving", "failed"] },
];

function homeFor(value) {
  if (value.steps) return { home: "state machine", why: `steps ${value.steps.join(" > ")}` };
  if (value.perMinute < 1) return { home: "context", why: "changes rarely" };
  return { home: "store", why: `changes ${value.perMinute} time${value.perMinute === 1 ? "" : "s"} a minute` };
}

function storeChoice(storeValues) {
  if (!storeValues.length) return "no store needed";
  const traced = storeValues.filter((v) => v.trace).length;
  if (traced || storeValues.length > 6) return `single store with actions such as Redux Toolkit (${storeValues.length} values and ${traced} need an action log)`;
  return `small hook store such as Zustand (${storeValues.length} value${storeValues.length > 1 ? "s" : ""} and no action log needed)`;
}

function report(title, values) {
  console.log(`${title}: ${values.length} values`);
  console.log(`   ${KINDS.map((k) => `${k} ${values.filter((v) => v.kind === k).length}`).join("   ")}`);
  for (const kind of ["server", "url", "form", "local"]) console.log(`   ${kind.padEnd(7)} state  ${HOMES[kind]}`);
  console.log("   global values");
  const placed = values.filter((v) => v.kind === "global").map((v) => ({ ...v, ...homeFor(v) }));
  for (const v of placed) console.log(`      ${v.name.padEnd(19)}${v.home.padEnd(15)}${`read in ${v.readers} places`.padEnd(19)}${v.why}`);
  console.log(`   store choice  ${storeChoice(placed.filter((v) => v.home === "store"))}\n`);
}

report("Pilgrim booking app", bookingApp);
report("Taxi dispatch board", dispatchBoard);

const share = (values) => Math.round((100 * values.filter((v) => v.kind === "global").length) / values.length);
console.log(`Share of values that needed a global home: booking app ${share(bookingApp)}%  dispatch board ${share(dispatchBoard)}%`);
```

Save the file as choose_state.mjs and run `node choose_state.mjs` in a terminal.

```plaintext
Pilgrim booking app: 19 values
   server 6   url 4   form 3   local 3   global 3
   server  state  query cache
   url     state  router search params
   form    state  form library or form element
   local   state  useState inside the component
   global values
      session            context        read in 9 places   changes rarely
      language           context        read in 14 places  changes rarely
      tripCart           store          read in 4 places   changes 3 times a minute
   store choice  small hook store such as Zustand (1 value and no action log needed)

Taxi dispatch board: 17 values
   server 4   url 2   form 1   local 2   global 8
   server  state  query cache
   url     state  router search params
   form    state  form library or form element
   local   state  useState inside the component
   global values
      session            context        read in 6 places   changes rarely
      selectedBookings   store          read in 5 places   changes 20 times a minute
      dragInProgress     store          read in 4 places   changes 60 times a minute
      pendingAssignments store          read in 6 places   changes 10 times a minute
      undoStack          store          read in 3 places   changes 10 times a minute
      panelFilters       store          read in 4 places   changes 2 times a minute
      followedDriver     store          read in 3 places   changes 1 time a minute
      assignFlow         state machine  read in 4 places   steps picking > confirming > saving > failed
   store choice  single store with actions such as Redux Toolkit (6 values and 3 need an action log)

Share of values that needed a global home: booking app 16%  dispatch board 47%
```

Here is what each part of the code does.

1. **bookingApp and dispatchBoard.** Every value with its kind. Global values also say how often they change and where they are read and whether they must be traced.
2. **homeFor.** Sends step flows to a state machine and rare values to context. Busy values go to a store.
3. **storeChoice.** Picks an action based store when any value needs a log or there are many values. Otherwise it picks a small hook store.
4. **report.** Prints the counts by kind and the home of every global value.

Only 16% of the booking app's values needed a global home and a tiny store covers them. The dispatch board needed 47% and three of its busy values needed tracing so the stricter store wins. The rules are deliberately simple. Real teams weigh the same questions with more care. The point is that the inventory makes the answer obvious.

Try these changes yourself.

1. Remove the trace flags from the dispatch board and see the choice change.
2. Give the booking app five busy global values and watch it stay on a small store.
3. Add a checkout flow with steps to the booking app.

---

## 7. Common Mistakes

These mistakes lead to the wrong approach or to the right one used badly.

- Choosing a library before listing the state the app has.
- Keeping server data in a general store instead of a query cache.
- Using one approach for every product in the company.
- Putting fast changing values in context and wondering why typing lags.
- Creating a store at module level in a server rendered app.
- Picking the tool with the most stars rather than the one the team can maintain.
- Never writing down why the choice was made.

---

## 8. Interview Questions

These questions check whether you can defend a state management choice.

| Question | Short Answer |
|---|---|
| How do you choose a state management approach? | List the state and sort it by kind. Give server data and links and forms their own tools. Pick the smallest tool that fits what is left. |
| When is context enough? | When a few shared values change rarely such as the theme and the session. |
| When would you pick Redux Toolkit? | When the leftover client state is large and busy and the team wants logged changes and firm conventions. |
| When would you pick Zustand or Jotai? | When shared state is moderate and the team wants selectors with little setup. |
| Where does server data go? | In a query cache such as TanStack Query or SWR or RTK Query. |
| When is a state machine worth it? | For flows with fixed steps such as checkout or an upload with retry. |
| What is the server rendering trap? | A module level store is shared by every request. Create one store per request. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Sort the state before choosing any library.
- Server data and links and forms have their own tools.
- Only the leftover shared client state needs a store decision.
- Context for a few rare values and a small store for busy ones.
- A store built on actions when you need a log and firm rules.
- Create stores per request on the server and write the decision down.

The next lesson **Avoiding Unnecessary Global State** shows how to keep that leftover set as small as it should be.
