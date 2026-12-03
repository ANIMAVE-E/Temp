# Custom Hooks for Shared Logic

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/custom-hooks-for-shared-logic

Copying a block of logic from one component into another feels harmless. It is quick and it works on the day you do it. Then one copy gets a fix and the others do not. A **custom hook** is React's answer. It is a plain function whose name starts with use and that calls other hooks inside it. Any component can call it to reuse the same stateful logic. You write the logic once and you fix it once.

![useOnlineStatus holds logic written once. TripList and ExpenseForm and FuelLog each call it and each keeps its own state](../images/custom-hooks-for-shared-logic/overview.png)

*One piece of logic called by three screens.*

This lesson shows how to pull copied logic into a hook and why hooks share logic but never state. It covers the rules of hooks and why the order of calls matters. It ends with habits that make a hook pleasant to use. You will read how a taxi company in Shillong left its drivers stuck offline with four copies of the same code. A demo then builds a tiny hook runtime in plain JavaScript and replays every bug from the story.

---

## 1. Understanding Custom Hooks

These words come up whenever a team talks about sharing logic between components.

- **Hook:** A function built into React such as useState or useEffect that lets a function component keep state or run side effects.
- **Custom hook:** Your own function that calls one or more hooks. Its name begins with use.
- **Stateful logic:** Code that remembers something between renders or reacts to things over time. Listening for network changes is one example.
- **Rules of Hooks:** Two rules about where hooks may be called. They let React match each call to its stored state.
- **Cleanup:** The function an effect returns. React runs it before the effect runs again and when the component goes away.
- **Dependency array:** The list of values an effect depends on. The effect runs again only when one of them changes.

> 💡 **Think of It Like This**
> 
> Many South Indian families keep their recipe for sambar powder on a card or in an old notebook. It lists the dals and chillies and seeds and the steps to roast and grind them. The card gets copied to a daughter in another city and to a cousin abroad.
> 
> Each house grinds its own batch in its own kitchen. When one jar runs low the other jars stay full. Nobody shares a jar just because they share a recipe. When grandmother decides the powder needs a little less chilli she fixes the card once. Every kitchen gets the change with its next batch.
> 
> The steps also have a fixed order. Each step has its place and swapping two of them spoils the whole batch.
> 
> **The recipe card is a custom hook. Each kitchen is a component and each jar is that component's own state. Fixing the card is fixing the hook in one place. The fixed order of steps is the rule that hooks run in the same order on every render.**

---

## 2. From Copied Code to a Hook

Here is the logic that four screens in this lesson's story had copied. It tracks whether the phone is online and removes its listeners when the screen closes.

```js
function useOnlineStatus() {
  const [online, setOnline] = useState(navigator.onLine);
  useEffect(() => {
    const up = () => setOnline(true);
    const down = () => setOnline(false);
    window.addEventListener("online", up);
    window.addEventListener("offline", down);
    return () => {
      window.removeEventListener("online", up);
      window.removeEventListener("offline", down);
    };
  }, []);
  return online;
}

function ExpenseForm() {
  const online = useOnlineStatus();
  return <SubmitButton disabled={!online} label="Send claim" />;
}
```

Every component that calls the hook gets the same behaviour. The cleanup that removes the listeners lives in one place so a new screen cannot forget it. The component also reads better. It says what it needs and not how to get it.

For subscriptions to a browser value like this the React docs also show a version built on `useSyncExternalStore`. It reads `navigator.onLine` directly and handles subscribing and unsubscribing. The idea is the same. Callers still write one line.

---

## 3. Hooks Share Logic and Not State

This is the point people get wrong most often. Calling the same hook from two components does not connect them.

![useDraft code is written once. Component A and component B both call useDraft for trip 13. A keeps its own text state and B keeps its own text state. Same logic in both and two separate values](../images/custom-hooks-for-shared-logic/not-state.png)

*Each call gets its own state just like each kitchen grinds its own jar.*

Every call to a hook is independent. Two components that call `useDraft("trip-13")` each hold their own text. Typing in one does not change the other. If two components must show the same live value lift the state to their parent or keep it in a store. A hook can still wrap the logic around that shared value.

The code inside a custom hook also runs on every render of the component that calls it. Keep it pure like the rest of the component and put side effects inside effects.

---

## 4. The Rules of Hooks

React gives custom hooks only a few rules. Each one exists for a reason.

1. **Call hooks only at the top level.** Never call them inside a condition or a loop or after an early return statement.
2. **Call hooks only from React functions.** That means function components and other custom hooks. Not plain helpers or event handlers.
3. **Start the name with use and a capital letter.** Tools rely on the name to know which functions to check.
4. **Skip the prefix when no hook is called.** A function that calls no hooks is a plain function and should be named like one.

The first rule matters because React does not know hooks by name. It knows them by the order in which they are called during each render. Skip one call and every hook after it reads the wrong slot.

![On render 1 the note is shown so slot 0 holds the note text and slot 1 holds count as 0. On render 2 the note is hidden so count reads slot 0 and gets the note text while slot 1 is left behind and unread](../images/custom-hooks-for-shared-logic/order.png)

*Skip one call and every later hook reads the wrong slot.*

The `eslint-plugin-react-hooks` package catches most of these mistakes before the code runs. Its rules of hooks check enforces the list above. Its exhaustive deps check warns when an effect uses a value that is missing from its dependency array.

---

## 5. Designing a Good Hook

A hook is a small API like any component. The same care applies.

| Habit | Why It Helps |
|---|---|
| One job per hook | useOnlineStatus and useDraft combine well. A single useTripScreen hook cannot be reused anywhere. |
| Name it for what it gives | useOnlineStatus tells the caller the result. useNetworkListener only describes the insides. |
| Take plain inputs | An id or a key string lets any component use it. |
| Clean up everything it starts | Listeners and timers and sockets must end when the component goes away. |
| Return a small shape | One value or a pair like useState. Use an object when there are more than two things. |
| Wrap a purpose and not a lifecycle | A useMount hook only hides useEffect. The React docs advise against such wrappers. |

Hooks are tested with `renderHook` from React Testing Library. It renders a tiny component that calls the hook. The test reads the result and triggers updates without building a real screen.

> **Golden Rule**
> 
> Pull stateful logic into a custom hook the moment a second component needs it. Name the hook for what it gives and clean up everything it starts.

---

## 6. A Real Story: The Driver App That Stayed Offline

Shillong is the capital of Meghalaya and the starting point for most day trips to Sohra and Dawki. Tourist taxis leave the city every morning and climb roads where the phone signal comes and goes. A taxi company there gives its drivers a web app on their phones. It lists the day's trips and records fuel and tolls and lets drivers send expense claims.

Frontend developer Daniel Lyngdoh's team built the app quickly before the winter season. Four screens needed to know whether the phone was online. Two of them needed drafts so a half typed claim survived a lost signal. Each screen got its own copy of the code. Over a few months the copies drifted apart.

![TripList listens and cleans up and has no draft. ExpenseForm reads the online flag once and never listens and saves drafts under trip_12_draft. FuelLog listens and never cleans up. TripDetail listens and cleans up and looks for drafts under draft-trip-12](../images/custom-hooks-for-shared-logic/story-bug.png)

*Four copies of the same logic and three different bugs.*

The expense form read the online flag once when it opened and never listened again. Drivers who opened it in a dead zone saw a disabled Send claim button long after the signal returned. The fuel log added two listeners on every visit and never removed them. Drafts were saved under one key and looked up under another. A half typed diesel bill vanished when the driver opened the trip screen. Operations manager Ruth Marbaniang ended up typing claims by hand from photos of receipts.

> 💡 **Step by Step**
> 
> - Daniel put the four copies side by side and listed what each one did differently.
> - He wrote useOnlineStatus with the listeners added in an effect and removed in its cleanup.
> - Next came useDraft with one key format and a save after every change.
> - He had expected two calls to useDraft with the same trip to share one draft. They did not. The trip screen reads the saved draft when it opens and that was all drivers needed.
> - All four screens switched to the hooks and the copied code was deleted.
> - He added renderHook tests for going offline and back and for a draft that survives a remount.
> - The hooks lint rules were turned on so a hook inside an if fails the build.

![useOnlineStatus with one cleanup serves TripList and FuelLog and ExpenseForm and TripDetail. useDraft with one key format serves ExpenseForm and TripDetail](../images/custom-hooks-for-shared-logic/story-fix.png)

*Two hooks replaced four copies.*

The Send claim button now came back as soon as the signal did. The number of listeners stayed flat through a full shift. Within a week Ruth stopped typing claims from photos.

---

## 7. A Tiny Hook Runtime in JavaScript

This demo builds a very small stand in for React. It keeps hook state in slots by call order and runs effects and their cleanups after each render. Real React does much more. The slot idea is the same. The demo then replays each bug from the story with the copied code and with the hooks.

The code needs Node.js 18 or newer and uses no packages.

```js
let current = null;

function useState(initial) {
  const inst = current;
  const i = inst.cursor++;
  if (!(i in inst.slots)) inst.slots[i] = typeof initial === "function" ? initial() : initial;
  const setState = (next) => {
    inst.slots[i] = next;
    if (inst.mounted) render(inst);
  };
  return [inst.slots[i], setState];
}

function useEffect(effect, deps) {
  const inst = current;
  const i = inst.cursor++;
  const prev = inst.slots[i];
  const changed = !prev || deps.some((d, k) => !Object.is(d, prev.deps[k]));
  if (changed) {
    inst.slots[i] = { deps, cleanup: prev?.cleanup };
    inst.pending.push(i, effect);
  }
}

function render(inst) {
  current = inst;
  inst.cursor = 0;
  inst.pending = [];
  inst.output = inst.component(inst.props);
  current = null;
  const pending = inst.pending;
  for (let k = 0; k < pending.length; k += 2) {
    const slot = inst.slots[pending[k]];
    if (typeof slot.cleanup === "function") slot.cleanup();
    slot.cleanup = pending[k + 1]();
  }
  return inst.output;
}

const mount = (component, props = {}) => {
  const inst = { component, props, slots: [], mounted: true };
  render(inst);
  return inst;
};

const unmount = (inst) => {
  inst.mounted = false;
  for (const slot of inst.slots) if (typeof slot?.cleanup === "function") slot.cleanup();
};

const net = { online: true, listeners: { online: new Set(), offline: new Set() } };
const win = {
  addEventListener: (type, fn) => net.listeners[type].add(fn),
  removeEventListener: (type, fn) => net.listeners[type].delete(fn),
};
const listenerCount = () => net.listeners.online.size + net.listeners.offline.size;
const setNetwork = (online) => {
  net.online = online;
  for (const fn of net.listeners[online ? "online" : "offline"]) fn();
};
const storage = new Map();

function FuelLogCopy() {
  const [online, setOnline] = useState(net.online);
  useEffect(() => {
    win.addEventListener("online", () => setOnline(true));
    win.addEventListener("offline", () => setOnline(false));
  }, []);
  return online ? "online" : "offline";
}

function ExpenseFormCopy() {
  const [online] = useState(net.online);
  return online ? "online" : "offline";
}

function useOnlineStatus() {
  const [online, setOnline] = useState(net.online);
  useEffect(() => {
    const up = () => setOnline(true);
    const down = () => setOnline(false);
    win.addEventListener("online", up);
    win.addEventListener("offline", down);
    return () => {
      win.removeEventListener("online", up);
      win.removeEventListener("offline", down);
    };
  }, []);
  return online;
}

function useDraft(id, initial = "") {
  const key = `draft:${id}`;
  const [text, setText] = useState(() => storage.get(key) ?? initial);
  useEffect(() => {
    storage.set(key, text);
  }, [key, text]);
  return [text, setText];
}

const FuelLog = () => (useOnlineStatus() ? "online" : "offline");
const ExpenseForm = () => (useOnlineStatus() ? "online" : "offline");

const resetWindow = () => Object.values(net.listeners).forEach((set) => set.clear());

console.log("1. Driver opens the fuel log screen 5 times in one shift");
for (const [label, screen] of [["copied code", FuelLogCopy], ["useOnlineStatus", FuelLog]]) {
  resetWindow();
  for (let i = 0; i < 5; i++) unmount(mount(screen));
  console.log(`   ${label.padEnd(17)}listeners left on window after closing it: ${listenerCount()}`);
}

console.log("\n2. Expense form opened in a dead zone and then the signal comes back");
for (const [label, screen] of [["copied code", ExpenseFormCopy], ["useOnlineStatus", ExpenseForm]]) {
  resetWindow();
  setNetwork(false);
  const form = mount(screen);
  const seen = [form.output];
  setNetwork(true);
  seen.push(form.output);
  unmount(form);
  console.log(`   ${label.padEnd(17)}${seen.join(" -> ")}`);
}

console.log("\n3. Expense form saves a draft for trip 12 and the trip screen looks for it");
const saveDraftCopy = (id, text) => storage.set(`trip_${id}_draft`, text);
const readDraftCopy = (id) => storage.get(`draft-trip-${id}`) ?? "";
saveDraftCopy(12, "Diesel ₹1,800 at Shillong");
console.log(`   copied code      trip screen finds "${readDraftCopy(12)}"`);
const ExpenseDraft = () => {
  const [text, setText] = useDraft("trip-12");
  return { text, setText };
};
const expense = mount(ExpenseDraft);
expense.output.setText("Diesel ₹1,800 at Shillong");
unmount(expense);
const trip = mount(() => useDraft("trip-12")[0]);
console.log(`   useDraft         trip screen finds "${trip.output}"`);
unmount(trip);

console.log("\n4. Two components call useDraft(\"trip-13\") at the same time");
const DraftBox = () => {
  const [text, setText] = useDraft("trip-13");
  return { text, setText };
};
const a = mount(DraftBox);
const b = mount(DraftBox);
a.output.setText("Toll ₹100");
console.log(`   after typing in A   A "${a.output.text}"   B "${b.output.text}"`);
unmount(b);
const b2 = mount(DraftBox);
console.log(`   after B remounts    A "${a.output.text}"   B "${b2.output.text}"`);

console.log("\n5. A hook called inside an if");
const NoteAndCount = ({ showNote }) => {
  if (showNote) useState("Call before pickup");
  const [count] = useState(0);
  return count;
};
const card = mount(NoteAndCount, { showNote: true });
console.log(`   render 1  showNote true   count reads ${JSON.stringify(card.output)}`);
card.props = { showNote: false };
render(card);
console.log(`   render 2  showNote false  count reads ${JSON.stringify(card.output)}`);
```

Save the file as custom_hooks.mjs and run `node custom_hooks.mjs` in a terminal.

```plaintext
1. Driver opens the fuel log screen 5 times in one shift
   copied code      listeners left on window after closing it: 10
   useOnlineStatus  listeners left on window after closing it: 0

2. Expense form opened in a dead zone and then the signal comes back
   copied code      offline -> offline
   useOnlineStatus  offline -> online

3. Expense form saves a draft for trip 12 and the trip screen looks for it
   copied code      trip screen finds ""
   useDraft         trip screen finds "Diesel ₹1,800 at Shillong"

4. Two components call useDraft("trip-13") at the same time
   after typing in A   A "Toll ₹100"   B ""
   after B remounts    A "Toll ₹100"   B "Toll ₹100"

5. A hook called inside an if
   render 1  showNote true   count reads 0
   render 2  showNote false  count reads "Call before pickup"
```

Here is what each part of the code does.

1. **useState and useEffect and render.** A tiny runtime. Each hook call takes the next slot and effects run after the render with their old cleanup first.
2. **mount and unmount.** Start and stop a component. Unmount runs every cleanup.
3. **win and setNetwork.** A fake window that stores listeners and fires online and offline events.
4. **FuelLogCopy and ExpenseFormCopy.** Two of the copied screens from the story.
5. **useOnlineStatus and useDraft.** The shared hooks that replaced them.
6. **NoteAndCount.** Calls a hook inside an if to show what breaks.

The copied fuel log leaves ten listeners behind after five visits while the hook leaves none. The copied expense form stays offline after the signal returns. The copy loses the draft and the hook finds it. Section four shows two calls with the same id holding separate text until B mounts again and reads the saved draft. In the last block count reads the note text once the if skips a call.

Try these changes yourself.

1. Delete the cleanup from useOnlineStatus and run the first section again.
2. Change the key format inside useDraft and notice that every screen follows at once.
3. Move the note useState out of the if and watch count read 0 on both renders.

---

## 8. Common Mistakes

These mistakes come up in almost every codebase that uses hooks.

- Copying stateful logic into a second component instead of extracting a hook.
- Forgetting to remove listeners and timers in the effect cleanup.
- Calling a hook inside a condition or a loop or after an early return statement.
- Expecting two calls of one hook to share state.
- Naming a plain helper with the use prefix when it calls no hooks.
- Building one giant hook that runs a whole screen.

---

## 9. Interview Questions

These questions check whether you understand how hooks work underneath.

| Question | Short Answer |
|---|---|
| What is a custom hook? | A function named with the use prefix that is built from other hooks. It lets components reuse stateful logic. |
| Do two components using the same hook share state? | No. Each call has its own state. Share a value by lifting it or by using a store. |
| Why must hooks run in the same order on every render? | React matches each call to its stored state by order. A skipped call shifts every slot after it. |
| Where can hooks be called? | At the top level of function components and other custom hooks. |
| Why must a hook clean up its effects? | Otherwise listeners and timers outlive the component and leak memory or update stale state. |
| How do you test a custom hook? | Render it with renderHook from React Testing Library and check the result. |
| When should a function not start with use? | When it calls no hooks. Then it is a plain function. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A custom hook is a use function built from other hooks.
- It shares logic between components but every call keeps its own state.
- Call hooks at the top level and only from components or other hooks.
- React tracks hooks by call order so a skipped call breaks every later one.
- Give each hook one job and a name that says what it returns.
- Clean up every listener and timer that a hook starts.

The next lesson **Render Props and Higher Order Components** looks at the two patterns teams used to share logic before hooks and where they still appear today.
