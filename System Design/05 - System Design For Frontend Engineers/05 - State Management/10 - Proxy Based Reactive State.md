# Proxy Based Reactive State

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/proxy-based-reactive-state

Reducers and atoms ask you to replace state with new values. Some libraries let you do the opposite. You write `trip.travellers = 6` or `trip.days.push(day)` on a plain looking object and the screen updates by itself. The trick is a JavaScript **Proxy**. It wraps the object and sees every read and every write. Reads record which part of the UI used which property. Writes tell exactly those parts to draw again. Vue 3 and MobX and Valtio are all built on this idea of **proxy based reactive state**.

![The header reads trip.travellers and the get trap notes that the header read it. A click handler sets trip.travellers to 6 and the set trap asks who read travellers. Both use a dependency map from travellers to the header. Only the header renders again](../images/proxy-based-reactive-state/overview.png)

*Reads build the map. Writes use it.*

This lesson shows how a Proxy tracks reads and writes and how deep objects and arrays are handled. It compares Vue and MobX and Valtio and explains why React needs snapshots. It lists the places where reactivity quietly breaks. A tour operator in Gangtok hit three of them in one month. The demo builds a small reactive proxy and shows each behaviour with real output.

---

## 1. Understanding Proxy Based State

These words come up in every proxy based library.

- **Proxy:** A built in JavaScript object that wraps another object and lets you run code on operations such as reading and writing a property.
- **Target:** The plain object inside the proxy. It is also called the raw object.
- **Trap:** A handler function for one operation. The `get` trap runs on reads and the `set` trap runs on writes.
- **Reflect:** A built in object with methods that perform the default behaviour of each trap.
- **Dependency map:** A record of which object and property each part of the UI read.
- **Deep reactivity:** Nested objects and arrays are wrapped too so writes at any depth are seen.
- **Snapshot:** A frozen copy of proxy state at one moment. React reads snapshots because it compares references.

> 💡 **Think of It Like This**
> 
> Think about the enquiry counter at a big state transport bus stand. You never walk into the depot office to read the schedule yourself. You ask the clerk at the window and he answers at once. It feels just like reading the board.
> 
> But he also writes your phone number next to the route you asked about. When the night bus to Shirdi moves from nine to half past nine he calls only the people who asked about that bus. People waiting for the Kolhapur bus hear nothing.
> 
> If you copy the time onto your palm and walk away nobody can update your palm. If the depot puts up a brand new board at another window the clerk's list of numbers still belongs to the old board.
> 
> **The clerk is the proxy and the depot schedule is the raw object. Asking him is a get trap and the number he writes down is a tracked read. A schedule change is a set trap and his calls go only to readers of that route. The time on your palm is a destructured value. The new board at another window is a replaced root object.**

---

## 2. How a Proxy Sees Reads and Writes

Here is the core of every proxy based store with the bookkeeping left out.

```js
const state = new Proxy(
  { travellers: 4 },
  {
    get(target, key, receiver) {
      track(target, key);
      return Reflect.get(target, key, receiver);
    },
    set(target, key, value, receiver) {
      const ok = Reflect.set(target, key, value, receiver);
      trigger(target, key);
      return ok;
    },
  },
);
```

`track` adds whatever is rendering right now to the readers of that property. `trigger` finds the readers of that property and asks them to run again. The set trap must return true when the write succeeds. In strict mode a false return throws a TypeError.

![The dependency map. The trip header read travellers on trip and the route strip and day cards read days on trip. The card for day 1 read stay on day 1. The card for day 2 read jeep on day 2](../images/proxy-based-reactive-state/depmap.png)

*Tracking is per object and per property. A write reaches only the readers of that one property.*

Three details make it work for real data.

- **Nested objects are wrapped on demand.** When the get trap returns an object it returns a proxy for it. Vue does this lazily on access so unread branches cost nothing.
- **One raw object gets one proxy.** A WeakMap from raw object to proxy makes `reactive(day)` return the same proxy every time.
- **New properties are seen.** The set trap runs for keys that did not exist before. Pushing to an array sets a new index and the length.

That last point is why Vue 3 moved to Proxy. Vue 2 used `Object.defineProperty` to turn existing properties into getters and setters. It could not see a property added later or an array item set by index so it needed `Vue.set` for those cases. A proxy sees every key including ones that do not exist yet.

---

## 3. Vue and MobX and Valtio

The three best known libraries share the proxy core. They differ in how the UI hears about changes.

| Library | Create State | How the UI Subscribes | Notes |
|---|---|---|---|
| Vue 3 | reactive() for objects and ref() for single values | The template render is tracked and the component renders again | Built into the framework |
| MobX | makeAutoObservable() on a class or observable() | Components wrapped in observer() track what they read | Getters become computed values and methods become actions |
| Valtio | proxy() | useSnapshot() in a React component | Render reads a snapshot and handlers write the proxy |

React is the odd one out. It decides what changed by comparing references so a mutable object that never changes identity tells it nothing. Valtio solves this with snapshots.

```js
import { proxy, useSnapshot } from "valtio";

const trip = proxy({ travellers: 4, days: [{ place: "Tsomgo Lake", stay: "Gangtok homestay" }] });

function addTraveller() {
  trip.travellers += 1;
}

function TripHeader() {
  const snap = useSnapshot(trip);
  return <button onClick={addTraveller}>{snap.travellers} travellers</button>;
}
```

`useSnapshot` returns a read only copy of the state. It also tracks which properties the render touched. `TripHeader` renders again when travellers changes and not when a day's stay changes. Handlers write to the proxy and never to the snapshot.

![Proxy state that handlers change goes into snapshot which builds a frozen copy. The changed day gets a new object and the other days keep their old objects. So React.memo and selectors still work](../images/proxy-based-reactive-state/snapshot.png)

*Mutable on the way in. Immutable with sharing on the way out.*

Unchanged parts of a new snapshot keep their old references. That is the structural sharing from the lesson on immutable updates. It is built for you here.

- **Proxy State**: Short code that reads like plain JavaScript. Updates are tracked per property with no selectors. Who changed what is harder to trace and proxies add a small cost to every read.
- **Reducers and Immutable Updates**: Every change is an explicit new value and often a named action. History and debugging are easy. You write more code and must remember to copy each step of the path.

MobX narrows the tracing gap with actions. It can be configured to warn when observed state changes outside an action.

---

## 4. Where Reactivity Quietly Breaks

A proxy can only report what passes through it. Every trap in this table comes from a value that slipped past the proxy.

| Trap | What Goes Wrong | What to Do |
|---|---|---|
| Destructuring a primitive | const { travellers } = trip copies the number once | Read through the object or use toRefs in Vue |
| Replacing the whole object | Old readers keep the old proxy | Copy into it with Object.assign or keep it under a ref |
| Comparing proxy and raw | reactive(day) === day is false | Compare ids or use toRaw in Vue |
| Library instances in state | Maps and charts and DOM nodes get deeply proxied | Use markRaw in Vue or ref in Valtio |
| Reading the Valtio proxy in render | No subscription so no render | Read the snapshot in render |
| Huge read only lists | Every item gets tracked | Use shallowRef or shallowReactive in Vue |

![A reactive trip has 4 travellers. A template that reads trip.travellers shows 6 after the change. Code that copied out const travellers still shows 4 after the change](../images/proxy-based-reactive-state/destructure.png)

*A copied number is just a number. It has no proxy around it.*

Objects survive destructuring because the nested value is itself a proxy. Primitives do not because a number cannot be wrapped. That is why `const { days } = trip` keeps working while `const { travellers } = trip` stops.

> **Golden Rule**
> 
> Read through the reactive object at the moment you need a value and write through it in handlers. Any plain copy you take is cut off from the proxy.

---

## 5. A Real Story: The Trip Total That Stopped Moving

Gangtok is the starting point for most trips into Sikkim. A tour operator there builds custom itineraries for families and school groups. Its staff use a trip builder written in Vue 3. Each trip has a group size and a price per head and a list of days with places and stays and jeeps and a map of the route.

Founder Sonam Bhutia had asked for a cleaner codebase before the busy autumn season. A refactor moved the trip logic into a composable. Within a month three bugs reached the sales desk. The total at the top stayed on the old amount when staff changed the group size. Loading a saved trip showed the previous trip. Panning the route map stuttered on the office laptops.

![The trip total was stuck at an old amount because the composable returned destructured numbers and the fix was to return refs and a computed total. The saved trip never showed because a variable pointed at a new reactive object and the fix was to copy into the same object. Map panning felt slow because the map instance became a deep proxy and the fix was markRaw](../images/proxy-based-reactive-state/story.png)

*Three bugs and one cause. Each value had slipped past the proxy.*

Frontend developer Karma Tamang traced all three to the same root. Each time a value had gone around the proxy instead of through it.

> 💡 **Step by Step**
> 
> - The composable had returned `travellers` and `perHead` by destructuring them from the reactive trip. Karma returned them through `toRefs` and made the total a `computed` value.
> - Loading a saved trip had assigned a new `reactive()` object to a local variable. Components still held the old proxy. Karma copied the saved data into the existing object with `Object.assign`.
> - The map library's instance had been stored inside the trip. Vue wrapped it in proxies like any other object. Karma wrapped it in `markRaw` so Vue left it alone.
> - He added a test that changes the group size and checks the total and wrote a short team note on reading through the reactive object.

```js
import { reactive, computed, toRefs, markRaw } from "vue";

export function useTrip() {
  const trip = reactive({ travellers: 4, perHead: 9500, days: [], map: null });
  const total = computed(() => trip.travellers * trip.perHead);
  const loadSaved = (saved) => Object.assign(trip, saved);
  const attachMap = (instance) => (trip.map = markRaw(instance));
  return { ...toRefs(trip), total, loadSaved, attachMap };
}
```

The total followed the group size again and saved trips opened correctly. The map panned smoothly because Vue no longer tracked its internals.

---

## 6. A Reactive Proxy in JavaScript

This demo builds a small reactive proxy with a dependency map and deep wrapping. Five views read different parts of one trip. The demo makes changes and prints which views ran. Then it checks proxy identity and builds snapshots with sharing.

The code needs Node.js 18 or newer and uses no packages.

```js
const readers = new WeakMap();
const proxies = new WeakMap();
const raws = new WeakMap();
const versions = new WeakMap();
let running = null;
let ran = [];

function track(target, key) {
  if (!running) return;
  if (!readers.has(target)) readers.set(target, new Map());
  const byKey = readers.get(target);
  if (!byKey.has(key)) byKey.set(key, new Set());
  byKey.get(key).add(running);
}

function trigger(target, key) {
  versions.set(target, (versions.get(target) ?? 0) + 1);
  [...(readers.get(target)?.get(key) ?? [])].forEach((v) => v.run());
}

function reactive(raw) {
  if (proxies.has(raw)) return proxies.get(raw);
  const proxy = new Proxy(raw, {
    get(target, key, receiver) {
      track(target, key);
      const value = Reflect.get(target, key, receiver);
      return typeof value === "object" && value !== null ? reactive(value) : value;
    },
    set(target, key, value, receiver) {
      const isNew = !Object.prototype.hasOwnProperty.call(target, key);
      const old = target[key];
      const ok = Reflect.set(target, key, value, receiver);
      if (isNew || !Object.is(old, value)) trigger(target, key);
      if (isNew && Array.isArray(target)) trigger(target, "length");
      return ok;
    },
  });
  proxies.set(raw, proxy);
  raws.set(proxy, raw);
  return proxy;
}

function view(name, render) {
  const v = {
    name,
    output: "",
    run() {
      const outer = running;
      running = v;
      v.output = render();
      running = outer;
      ran.push(name);
    },
  };
  v.run();
  return v;
}

const snapshots = new WeakMap();
function snapshot(obj) {
  const raw = raws.get(obj) ?? obj;
  const entries = Object.entries(raw).map(([k, v]) => [k, typeof v === "object" && v !== null ? snapshot(v) : v]);
  const version = versions.get(raw) ?? 0;
  const cached = snapshots.get(raw);
  if (cached && cached.version === version && entries.every(([k, v]) => Object.is(cached.snap[k], v))) return cached.snap;
  const snap = Object.freeze(Array.isArray(raw) ? entries.map(([, v]) => v) : Object.fromEntries(entries));
  snapshots.set(raw, { version, snap });
  return snap;
}

const raw = {
  group: "Shah family",
  travellers: 4,
  days: [
    { place: "Tsomgo Lake", stay: "Gangtok homestay" },
    { place: "Nathula Pass", stay: "Gangtok homestay" },
  ],
};
const trip = reactive(raw);
const { travellers } = trip;

const views = [
  view("header", () => `${trip.group} with ${trip.travellers} travellers`),
  view("day 1", () => `${trip.days[0].place} and stay at ${trip.days[0].stay}`),
  view("day 2", () => `${trip.days[1].place} and ${trip.days[1].jeep ?? "no jeep yet"}`),
  view("route", () => trip.days.map((d) => d.place).join(" then ")),
  view("copied header", () => `${trip.group} with ${travellers} travellers`),
];

function step(label, change) {
  ran = [];
  change();
  console.log(`   ${label.padEnd(30)} ran: ${ran.length ? ran.join(" and ") : "nothing"}`);
}

console.log("1. Five views read different parts of one reactive trip");
step("day 1 stay changes", () => (trip.days[0].stay = "Lake view lodge"));
step("travellers go from 4 to 6", () => (trip.travellers = 6));
step("day 2 gets a new jeep field", () => (trip.days[1].jeep = "shared jeep at 7 am"));
step("a day is pushed for Pelling", () => trip.days.push({ place: "Pelling", stay: "Pelling guest house" }));
step("same stay written again", () => (trip.days[0].stay = "Lake view lodge"));

console.log("\n2. What each view shows now");
views.forEach((v) => console.log(`   ${v.name.padEnd(14)} ${v.output}`));

console.log("\n3. Proxy identity");
console.log(`   reactive(raw) === raw              ${reactive(raw) === raw}`);
console.log(`   reactive(raw) === reactive(raw)    ${reactive(raw) === reactive(raw)}`);
console.log(`   trip.days[0] === trip.days[0]      ${trip.days[0] === trip.days[0]}`);

console.log("\n4. Snapshots for a React screen");
const before = snapshot(trip);
trip.days[2].stay = "Pelling homestay";
const after = snapshot(trip);
const same = (a, b) => (a === b ? "same reference" : "new reference");
console.log(`   whole trip   ${same(before, after)}`);
console.log(`   days array   ${same(before.days, after.days)}`);
console.log(`   day 1        ${same(before.days[0], after.days[0])}`);
console.log(`   day 3        ${same(before.days[2], after.days[2])}`);
console.log(`   frozen       ${Object.isFrozen(after) && Object.isFrozen(after.days[0])}`);
```

Save the file as reactive_proxy.mjs and run `node reactive_proxy.mjs` in a terminal.

```plaintext
1. Five views read different parts of one reactive trip
   day 1 stay changes             ran: day 1
   travellers go from 4 to 6      ran: header
   day 2 gets a new jeep field    ran: day 2
   a day is pushed for Pelling    ran: route
   same stay written again        ran: nothing

2. What each view shows now
   header         Shah family with 6 travellers
   day 1          Tsomgo Lake and stay at Lake view lodge
   day 2          Nathula Pass and shared jeep at 7 am
   route          Tsomgo Lake then Nathula Pass then Pelling
   copied header  Shah family with 4 travellers

3. Proxy identity
   reactive(raw) === raw              false
   reactive(raw) === reactive(raw)    true
   trip.days[0] === trip.days[0]      true

4. Snapshots for a React screen
   whole trip   new reference
   days array   new reference
   day 1        same reference
   day 3        new reference
   frozen       true
```

Here is what each part of the code does.

1. **track and trigger.** A WeakMap from object to a Map from property to the set of views that read it.
2. **reactive.** Wraps an object in a proxy and wraps nested objects on read. It caches one proxy per raw object.
3. **view.** Runs a render function with itself marked as the current reader.
4. **snapshot.** Builds frozen copies and reuses the copy of any object whose version and children did not change.

Each change runs only the view that read that property. Adding the new jeep field reaches the day 2 card because it had already read the missing field. The push reaches the route through the array length. Writing the same stay again runs nothing. The copied header still says 4 travellers. In the snapshots only the trip and the days array and day 3 are new objects.

Try these changes yourself.

1. Change the group name and see which two views run.
2. Add a deleteProperty trap so that removing a day's jeep updates the card.
3. Assign a fresh reactive trip to the variable and check which views still change.

---

## 7. Common Mistakes

These mistakes come from forgetting that the proxy is doing the work.

- Destructuring primitive values out of reactive state.
- Assigning a fresh reactive object instead of changing the existing one.
- Comparing a proxy with the raw object it wraps.
- Putting map and chart and editor instances into deep reactive state.
- Reading the proxy instead of the snapshot in a React render.
- Writing to a snapshot and expecting the state to change.
- Making very large read only data deeply reactive.

---

## 8. Interview Questions

These questions check whether you can explain proxy based state and its traps.

| Question | Short Answer |
|---|---|
| How does proxy based state know what changed? | The get trap records who read each property and the set trap notifies those readers. |
| Why did Vue 3 switch from defineProperty to Proxy? | defineProperty could not see added properties or array index writes. A proxy sees every key. |
| Why does destructuring break reactivity? | A primitive is copied out of the proxy so later writes never reach the copy. |
| Why does Valtio give React a snapshot? | React compares references. A snapshot is an immutable copy whose changed parts get new references. |
| When would you use markRaw? | For library instances or large objects that should not be tracked. |
| What is the main trade off against reducers? | Less code and per property tracking but changes are harder to trace. |
| Is reactive(obj) the same object as obj? | No. It is a proxy around it and comparing the two gives false. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A Proxy wraps an object and traps every read and write.
- Reads build a map of who used which property.
- Writes notify only the readers of the changed property.
- Nested objects are wrapped on demand and new keys are seen.
- React reads frozen snapshots that share unchanged parts.
- Destructured primitives and replaced roots and raw comparisons slip past the proxy.

The next lesson **State Machines for UI** shows how to model a flow as named states so impossible combinations cannot happen.
