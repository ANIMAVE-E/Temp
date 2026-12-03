# Atomic State Management

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/atomic-state-management

A Redux store starts with one big tree and lets components pick pieces out of it. **Atomic state management** starts from the other end. State is built from many tiny independent units called **atoms**. A component reads only the atoms it needs and redraws only when one of them changes. Values that depend on other values are atoms too. Each one is computed from the atoms it reads and recomputed only when those inputs change.

![Three columns. Atoms hold the status of stall A14 and the status of stall B7 and the id of the selected stall. Derived atoms compute the sold count of all stalls and the details of the selected stall and whether tile B7 is selected. Components are the header with the sold count and the side panel and the tile for stall B7](../images/atomic-state-management/overview.png)

*Small atoms at the bottom. Derived atoms on top of them. Each component reads only what it shows.*

This lesson explains atoms and derived atoms and how they compare with a single store. It shows the Jotai API and the store that actually holds the values. It covers atom families and the memory they can leak. A trade fair company in Greater Noida shows why a floor plan editor moved from one Context to atoms. The demo builds a tiny atom store and counts renders against a single Context value.

---

## 1. Understanding Atomic State

These words come up in every atomic state library.

- **Atom:** The smallest unit of state such as the status of one stall. Components and other atoms can read it.
- **Derived atom:** An atom whose value is computed from other atoms. It recomputes when an atom it read changes.
- **Write only atom:** An atom with no value of its own whose job is to update other atoms. It works like an action.
- **Store:** The place where atom values actually live. The atom itself is only a definition.
- **Provider:** A component that gives part of the tree its own store.
- **Atom family:** A function that returns one atom per id and returns the same atom for the same id every time.
- **Subscription:** The link between a component and an atom it reads. A change to that atom redraws that component.

> 💡 **Think of It Like This**
> 
> Picture a vegetable seller with a handcart in your colony. Each basket on the cart has its own small price card. Tomatoes have one card and potatoes have another. When tomatoes go up he changes only the tomato card. A customer who came for potatoes does not even notice.
> 
> He also keeps one card for a soup pack of tomatoes and carrots and beans. He works out that price from the three cards and rewrites it whenever any of those three changes.
> 
> Now picture the same seller with one big printed board for all forty items. Every small change means a new board. Every customer reads the whole board again to find the one price they care about.
> 
> **Each small price card is an atom. The soup pack card is a derived atom built from three atoms. A customer who looks only at potatoes is a component that subscribes only to what it reads. The big printed board is one Context value that tells every reader about every change.**

---

## 2. Top Down and Bottom Up

A single store and a set of atoms can hold the same data. They differ in where state is defined and how components hear about changes.

![One store from the top has one tree defined in one place and components pick with selectors. Derived values live in memoized selectors and one action log records every change. Atoms from the bottom are small atoms defined next to each feature and components read the atoms they need. Derived values are atoms as well and changes spread across many small atoms](../images/atomic-state-management/two-ways.png)

*Same data. Opposite starting points.*

A plain React Context is the weakest choice for busy data. When its value changes every component that reads it renders again. A store with selectors fixes that but every component needs a selector that returns a stable value. Atoms give that precision without selectors because the unit of subscription is already small.

| Question | One Store | Atoms |
|---|---|---|
| Where is state defined? | In one tree split into slices | Next to the feature that uses it |
| How does a component subscribe? | Through a selector over the whole tree | By reading one atom |
| Where do derived values live? | In memoized selectors | In derived atoms |
| Can unused state be code split? | Slices are often registered up front | An atom loads with the module that defines it |
| Can you see all state at once? | Yes. It is one object | Harder. It is spread across many atoms |
| Is there one log of changes? | Yes. Every action passes the store | Not by default |

Atoms suit screens with many independent values such as editors and dashboards and canvases and long forms. A store with an action log suits flows where many parts react to the same event and where the team wants to read a history of changes.

---

## 3. Atoms in Jotai

Recoil from Meta made atoms popular in React. Jotai is a smaller library built on the same idea. Here is a slice of a stall booking screen.

```js
import { atom, useAtomValue, useSetAtom } from "jotai";

const pricePerStallAtom = atom(45000);
const soldIdsAtom = atom(["A3", "A9"]);

const amountBookedAtom = atom((get) => get(soldIdsAtom).length * get(pricePerStallAtom));

const markSoldAtom = atom(null, (get, set, id) => {
  set(soldIdsAtom, [...get(soldIdsAtom), id]);
});

function Header() {
  const amount = useAtomValue(amountBookedAtom);
  return <h2>Booked ₹{amount}</h2>;
}

function SellButton({ id }) {
  const markSold = useSetAtom(markSoldAtom);
  return <button onClick={() => markSold(id)}>Mark sold</button>;
}
```

Four details make this work.

- **Reads record dependencies.** The derived atom reads two atoms through `get` and recomputes when either of them changes.
- **Writes happen in one place.** The write only atom keeps the update logic in one place like an action does.
- **Reading and writing are separate hooks.** `useSetAtom` does not subscribe. The button never redraws when the amount changes.
- **Updates stay immutable.** The sold list is replaced with a new array so the change is detected by reference.

![The stall A14 atom and the stall A15 atom feed a sold count derived atom. The sold count and a price per stall atom feed an amount booked derived atom. The header shows both numbers](../images/atomic-state-management/graph.png)

*Change the price and only the amount booked and the header react.*

An atom holds no value. A Jotai atom is only a small definition object. The value lives in a store that uses the atom object itself as the key. Recoil asked for a unique string key on every atom and Jotai needs none. Without a Provider every component shares one default store. Wrap part of the tree in a Provider and that part gets its own store. That helps in tests and when two copies of the same widget sit on one page.

Derived atoms can also be async. A component that reads an async atom suspends until the promise settles and the nearest Suspense boundary shows its fallback. Data that lives on the server still fits better in a query cache with refetching rules. Later lessons in this module cover that cache.

---

## 4. Atom Families and Memory

Many screens need one atom per item. A floor plan needs one per stall and a spreadsheet needs one per cell. A family is a function that creates those atoms on demand and keeps them in a map.

```js
const stallAtoms = new Map();

export function stallAtom(id) {
  if (!stallAtoms.has(id)) {
    stallAtoms.set(id, atom({ id, status: "free", exhibitor: "" }));
  }
  return stallAtoms.get(id);
}

export function forgetStall(id) {
  stallAtoms.delete(id);
}
```

Jotai has an `atomFamily` helper that works the same way and gives you a remove function. The map is the reason a family returns the same atom for the same id. It is also a trap.

![Ask for the atom of stall A14. If it is already in the family map the same atom is returned. If not a new atom is created and kept. It stays in memory until it is removed](../images/atomic-state-management/family.png)

*A family remembers every id it has ever seen.*

An editor that stays open all day and loads many layouts keeps every atom it ever created. Remove ids when their items leave the screen for good. The same rule applies to atoms created inside components. Create atoms at module level or inside `useMemo`. An atom created in the body of a component is a brand new atom on every render so its value starts over each time.

> **Golden Rule**
> 
> Make atoms as small as the things that change on their own. Let derived atoms compute everything else and remove per item atoms when their items are gone.

---

## 5. A Real Story: The Floor Plan That Redrew Every Stall

Greater Noida has a large exhibition centre that hosts trade fairs through the year. A company there runs a home decor and handicraft fair with about 400 stalls across four halls. Its sales team books stalls in a floor plan editor in the browser. Each stall is a tile with its status and exhibitor name. A side panel shows the selected stall and a header shows how many stalls are sold and the amount booked.

The first version kept the whole floor plan in one React Context. Every tile read it through `useContext`. In the last week before a fair the team made hundreds of changes a day. Each status change rendered all 400 tiles. Typing an exhibitor name in the side panel did the same for every letter. On the sales team's office laptops the cursor fell behind the typing. Sales head Deepanshu Kasana asked frontend developer Tanya Bhati to fix it before the next fair opened for booking.

![When sales types one letter in a name the single context value changes and all 400 tiles and the panel redraw. With atoms one stall atom changes and only one tile and the side panel redraw](../images/atomic-state-management/story.png)

*One letter used to touch every stall on the map.*

> 💡 **Step by Step**
> 
> - Tanya split the Context into atoms. One atom per stall from a family keyed by stall id and one atom for the selected stall id.
> - Each tile read only its own stall atom.
> - The sold count and the amount booked became derived atoms over the stall atoms and the header read those two.
> - The side panel read a derived atom for the selected stall. Typing a name wrote only to that stall's atom.
> - Her first build still had every tile read the selected id to draw its highlight. Each click redrew all 400 tiles. She gave each tile a derived atom that answers whether it is selected. Only two tiles change their answer on a click.
> - When the team switched to another fair she removed the old fair's stall atoms from the family.

Typing in the side panel kept up with the keyboard again. A click on the map redrew two tiles and the panel. Memory stayed flat through a full day of switching between fairs.

---

## 6. A Tiny Atom Store in JavaScript

This demo builds a small atom store with primitive atoms and derived atoms and subscriptions. It runs the floor plan through one Context value and through atoms and counts renders. It ends with an atom family that forgets or keeps the stalls of a closed hall.

The code needs Node.js 18 or newer and uses no packages.

```js
const HALLS = ["A", "B", "C", "D"];
const IDS = HALLS.flatMap((h) => Array.from({ length: 100 }, (_, i) => `${h}${i + 1}`));
const PRICE = 45000;
const rupees = (n) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 }).format(n);
const startStatus = (id, i) => (i % 7 === 0 || i % 11 === 0 ? "sold" : "free");

const atom = (initOrRead) => (typeof initOrRead === "function" ? { read: initOrRead } : { init: initOrRead });

function atomFamily(make) {
  const cache = new Map();
  const family = (id) => {
    if (!cache.has(id)) cache.set(id, make(id));
    return cache.get(id);
  };
  family.remove = (id) => cache.delete(id);
  family.size = () => cache.size;
  return family;
}

function createStore() {
  const values = new Map();
  const dependents = new Map();
  const listeners = new Map();
  const link = (dep, a) => {
    if (!dependents.has(dep)) dependents.set(dep, new Set());
    dependents.get(dep).add(a);
  };
  const get = (a) => {
    if (!a.read) return values.has(a) ? values.get(a).value : a.init;
    const cached = values.get(a);
    if (cached && [...cached.deps].every(([d, v]) => Object.is(get(d), v))) return cached.value;
    const deps = new Map();
    const value = a.read((d) => {
      const v = get(d);
      deps.set(d, v);
      link(d, a);
      return v;
    });
    values.set(a, { value, deps });
    return value;
  };
  const set = (a, value) => {
    values.set(a, { value });
    const reached = new Set();
    const walk = (x) => {
      if (reached.has(x)) return;
      reached.add(x);
      (dependents.get(x) ?? []).forEach(walk);
    };
    walk(a);
    for (const x of reached) for (const l of listeners.get(x) ?? []) l();
  };
  const sub = (a, onChange) => {
    let last = get(a);
    if (!listeners.has(a)) listeners.set(a, new Set());
    listeners.get(a).add(() => {
      const next = get(a);
      if (!Object.is(next, last)) {
        last = next;
        onChange(next);
      }
    });
  };
  return { get, set, sub };
}

function contextApp() {
  let value = { stalls: Object.fromEntries(IDS.map((id, i) => [id, { id, status: startStatus(id, i) }])), selectedId: "B7" };
  let renders = 0;
  const consumers = IDS.length + 2;
  const provide = (next) => {
    if (next !== value) renders += consumers;
    value = next;
  };
  return {
    markSold: (id) => provide({ ...value, stalls: { ...value.stalls, [id]: { ...value.stalls[id], status: "sold" } } }),
    select: (id) => provide({ ...value, selectedId: id }),
    take: () => {
      const n = renders;
      renders = 0;
      return n;
    },
  };
}

function atomApp({ tilesReadSelectedId = false } = {}) {
  const store = createStore();
  const stallAtom = atomFamily((id) => atom({ id, status: startStatus(id, IDS.indexOf(id)) }));
  const selectedIdAtom = atom("B7");
  const isSelectedAtom = atomFamily((id) => atom((get) => get(selectedIdAtom) === id));
  const soldCountAtom = atom((get) => IDS.filter((id) => get(stallAtom(id)).status === "sold").length);
  const selectedStallAtom = atom((get) => get(stallAtom(get(selectedIdAtom))));
  const rendered = [];
  for (const id of IDS) {
    store.sub(stallAtom(id), () => rendered.push(`tile ${id}`));
    store.sub(tilesReadSelectedId ? selectedIdAtom : isSelectedAtom(id), () => rendered.push(`tile ${id}`));
  }
  let header = store.get(soldCountAtom);
  store.sub(soldCountAtom, (n) => {
    header = n;
    rendered.push("header");
  });
  store.sub(selectedStallAtom, () => rendered.push("side panel"));
  return {
    sold: () => header,
    markSold: (id) => store.set(stallAtom(id), { ...store.get(stallAtom(id)), status: "sold" }),
    select: (id) => store.set(selectedIdAtom, id),
    take: () => rendered.splice(0),
  };
}

const ctx = contextApp();
const atoms = atomApp();
const plainTiles = atomApp({ tilesReadSelectedId: true });
console.log(`400 stalls in four halls with ${atoms.sold()} sold at the start\n`);

console.log("1. Ops marks stall A14 as sold");
ctx.markSold("A14");
atoms.markSold("A14");
const after1 = atoms.take();
console.log(`   one context value        ${String(ctx.take()).padStart(3)} renders`);
console.log(`   atoms                    ${String(after1.length).padStart(3)} renders   ${after1.join(" and ")}`);
console.log(`   header shows ${atoms.sold()} sold and ${rupees(atoms.sold() * PRICE)} booked`);

console.log("\n2. Ops selects stall C3 instead of B7");
ctx.select("C3");
atoms.select("C3");
plainTiles.select("C3");
const after2 = atoms.take();
console.log(`   one context value        ${String(ctx.take()).padStart(3)} renders`);
console.log(`   tiles read selectedId    ${String(plainTiles.take().length).padStart(3)} renders`);
console.log(`   tiles read isSelected    ${String(after2.length).padStart(3)} renders   ${after2.join(" and ")}`);

console.log("\n3. Hall D closes and its 100 stalls leave the layout");
for (const remove of [false, true]) {
  const family = atomFamily((id) => atom({ id, status: "free" }));
  IDS.forEach((id) => family(id));
  if (remove) IDS.filter((id) => id.startsWith("D")).forEach((id) => family.remove(id));
  console.log(`   family ${remove ? "with remove   " : "without remove"}  ${family.size()} stall atoms kept`);
}
```

Save the file as atoms.mjs and run `node atoms.mjs` in a terminal.

```plaintext
400 stalls in four halls with 89 sold at the start

1. Ops marks stall A14 as sold
   one context value        402 renders
   atoms                      2 renders   tile A14 and header
   header shows 90 sold and ₹40,50,000 booked

2. Ops selects stall C3 instead of B7
   one context value        402 renders
   tiles read selectedId    401 renders
   tiles read isSelected      3 renders   tile B7 and tile C3 and side panel

3. Hall D closes and its 100 stalls leave the layout
   family without remove  400 stall atoms kept
   family with remove     300 stall atoms kept
```

Here is what each part of the code does.

1. **atom and atomFamily.** An atom is a plain object with a starting value or a read function. A family caches the atoms it creates.
2. **createStore.** Holds the values. A derived atom records what it read and skips the work while those values stay the same.
3. **set and sub.** A write walks to every derived atom that depends on it. A subscriber runs only when its own atom gives a new value.
4. **contextApp.** One object for the whole floor plan. Any change renders every consumer.
5. **atomApp.** One atom per stall plus derived atoms for the sold count and the selection.

Marking A14 sold renders 402 components with one Context and two with atoms. Selecting C3 renders 401 when every tile reads the selected id and three when each tile reads its own yes or no answer. The family without remove still holds the 100 stalls of the closed hall.

Try these changes yourself.

1. Add an atom for the price per stall and a derived atom for the amount booked.
2. Make the sold count return an object and watch the header render on every change.
3. Add a hall filter atom and a derived atom that lists only the visible stall ids.

---

## 7. Common Mistakes

These mistakes undo the benefits of atoms.

- Putting a whole feature into one large atom and calling it atomic.
- Letting every item read a shared atom such as the selected id.
- Creating atoms inside a component body without `useMemo`.
- Never removing ids from an atom family.
- Returning a new object from a derived atom when a number or string is enough.
- Storing server data in atoms with hand written loading flags.

- **Make It an Atom**: A value that changes on its own and is read by a few components. The status of one stall or the text of one field.
- **Make It a Derived Atom**: Anything you can compute from other atoms. Counts and totals and whether one item is selected.

---

## 8. Interview Questions

These questions check whether atomic state is clear.

| Question | Short Answer |
|---|---|
| What is an atom? | The smallest unit of state. Components and other atoms read it and redraw or recompute when it changes. |
| How is atomic state different from Redux? | Redux starts from one tree and selectors. Atoms start from small units and build derived values on top. |
| Where does a Jotai atom keep its value? | In a store keyed by the atom object. The atom is only a definition. |
| Why use useSetAtom? | It returns the setter without subscribing so the component does not redraw when the value changes. |
| What is an atom family? | A function that creates an atom for each id and hands back the same atom when asked again. |
| What leaks memory with families? | The family keeps every id it has seen until you remove it. |
| When is a single store a better fit? | When many parts react to the same event and the team wants one action log. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Atoms are small independent pieces of state.
- Components subscribe only to the atoms they read.
- Derived atoms compute values and recompute when their inputs change.
- Atom values live in a store and a Provider can scope that store.
- Families create an atom for each item and must forget items that are gone.
- Give each item its own small derived answer instead of a shared atom.

The next lesson **Proxy Based Reactive State** shows libraries that let you change plain objects directly and still update the screen.
