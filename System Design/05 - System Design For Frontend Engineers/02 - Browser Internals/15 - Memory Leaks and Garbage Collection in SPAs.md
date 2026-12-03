# Memory Leaks and Garbage Collection in SPAs

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/memory-leaks-and-garbage-collection-in-spas

A classic website starts fresh on every click because the browser throws the old page away. A single page app never gets that clean slate. The same JavaScript heap lives for hours while views mount and unmount inside it. The **garbage collector** frees anything your code can no longer reach. It cannot free what is still reachable even if you will never use it again. That is a **memory leak**. A small leak in a dashboard that stays open all day can slow every tap by the afternoon and crash the tab by evening.

![GC roots such as globals and the stack and the DOM tree point to the tickets on screen now. They also point to a resize listener that was never removed and that listener still holds an old ticket and its order data. An old page with no path from a root is freed at the next collection](../images/memory-leaks-and-garbage-collection-in-spas/overview.png)

*Reachable means kept. A forgotten listener keeps a whole old view reachable.*

This lesson explains how the garbage collector decides what to free and why a long lived app is more at risk than a classic site. It covers the usual sources of leaks and the code that fixes them and how to find a leak with heap snapshots. You will read how a kitchen display app in Vijayawada stopped crashing at dinner time. A demo then models the collector and shows a leaking board next to a clean one.

---

## 1. Understanding Memory in the Browser

These words come up whenever people talk about memory in a long running page.

- **Heap:** The memory where JavaScript objects and closures and arrays live.
- **Garbage collector:** The part of the engine that finds objects nothing can reach and frees their memory.
- **Root:** A starting point the collector always treats as alive. Globals and the current call stack and the DOM tree are roots.
- **Memory leak:** Memory that stays reachable after your app no longer needs it.
- **Detached DOM node:** An element removed from the page that JavaScript still holds a reference to.
- **Retained size:** How much memory would be freed if one object and everything only it keeps alive went away.

> 💡 **Think of It Like This**
> 
> Think about the cloak room at a big railway station. You hand over a bag and get a token. The bag stays as long as somebody holds that token. Each night the attendant clears every bag whose token has been returned.
> 
> Now picture a tour operator who books cloak room space for every group he brings. He collects each group's tokens and drops them in a drawer at his office. The groups left town weeks ago. Nobody will ever come back for those bags. Yet the attendant cannot clear them because valid tokens still exist.
> 
> By the end of the season the cloak room is full and new travellers are turned away.
> 
> **The cloak room is the heap and the attendant is the garbage collector. A token is a reference. The drawer full of forgotten tokens is a listener or timer or cache that nobody cleaned up.**

---

## 2. How Garbage Collection Decides

Modern engines do not count references. They trace them. The collector starts at the roots and marks every object it can reach by following references. Anything left unmarked is freed.

- **Reachable objects stay.** It does not matter whether your code will ever use them again.
- **Cycles are fine.** Two objects that point at each other are freed together once nothing reachable points at either.
- **The browser holds references too.** A registered event listener and an active timer and a pending callback all keep their closures alive.
- **You cannot force a collection from page code.** You can only make objects unreachable.

V8 and the other major engines split the heap by age because most objects die soon after they are created.

![New objects go to the young space. At a minor collection unreachable ones are freed quickly because most objects die young. Survivors move to the old space. A major collection marks and compacts the old space using helper threads](../images/memory-leaks-and-garbage-collection-in-spas/generations.png)

*Young objects are cleaned often and cheaply. Old ones are cleaned less often.*

Much of the marking now runs on helper threads but some of the work still happens on the main thread. A heap that keeps growing makes collections larger and more frequent. That is why a leaking app first feels sluggish and only later crashes.

---

## 3. Why Single Page Apps Leak

In a classic site every navigation drops the old page and its heap. In a single page app a route change only unmounts components. Anything those components registered with a long lived object survives them.

| Source | What It Keeps Alive | Fix |
|---|---|---|
| Listener on window or document | Its closure and everything the closure uses | Remove it on unmount or pass an AbortSignal |
| setInterval or a repeating timer | Its callback and the component state it reads | Clear it on unmount or share one clock |
| Map or array used as a cache | Every key and value until you delete them | Cap the size or use a WeakMap keyed by objects |
| References to removed elements | Detached DOM nodes and their children | Keep ids instead of nodes |
| Observers and subscriptions | One handler per component | Disconnect and unsubscribe on unmount |
| Closures in long lived callbacks | Large objects they happen to capture | Capture only the small values the callback needs |

Each row has the same shape. Something that lives as long as the app holds a reference to something that should have died with a view.

---

## 4. Fixing Leaks in Code

The cure is to undo every registration when the component goes away. One AbortController can remove many listeners at once.

```js
function Ticket({ order }) {
  const ref = useRef(null);
  const [waiting, setWaiting] = useState(0);

  useEffect(() => {
    const controller = new AbortController();
    const { signal } = controller;
    window.addEventListener("resize", () => fitText(ref.current), { signal });
    socket.addEventListener("message", (event) => applyUpdate(order.id, event), { signal });
    const stopClock = kitchenClock.subscribe(() => setWaiting(minutesSince(order.createdAt)));
    return () => {
      controller.abort();
      stopClock();
    };
  }, [order.id]);

  return <div ref={ref}>{order.number} waiting {waiting} min</div>;
}
```

Caches need a limit or a weak key. A Map keeps insertion order so the oldest entry is easy to drop.

```js
const flashState = new WeakMap();
flashState.set(ticketNode, { startedAt: performance.now() });

const recentOrders = new Map();
function remember(id, order) {
  recentOrders.delete(id);
  recentOrders.set(id, order);
  if (recentOrders.size > 50) recentOrders.delete(recentOrders.keys().next().value);
}
```

- **Map**: Holds its keys and values strongly. Entries stay until you delete them. Any value can be a key and you can loop over the entries.
- **WeakMap**: Holds its keys weakly. When a key object becomes unreachable its entry goes with it. Keys must be objects and you cannot loop over the entries.

---

## 5. Finding a Leak

First confirm the leak exists. Open the Performance monitor in Chrome DevTools and watch the JS heap size and the DOM node count while you repeat one action.

![On a healthy page the heap rises and falls back after each collection and the baseline is the same after visit 1 and visit 50. The DOM node count goes back to normal. On a leaking page each fall ends higher than the one before and the baseline grows with every visit. Detached nodes keep piling up](../images/memory-leaks-and-garbage-collection-in-spas/shapes.png)

*A saw tooth is normal. A staircase is a leak.*

Then find what holds on. The Memory panel takes heap snapshots of every reachable object.

![Load the page and take snapshot one. Repeat the action and undo it five times. Collect garbage and take snapshot two. Compare the snapshots or filter by Detached. Read the retainers to find the holder](../images/memory-leaks-and-garbage-collection-in-spas/snapshots.png)

*Repeat the action several times so the leak stands out from noise.*

1. **Repeat the action several times.** One leaked dialog is noise. Five leaked dialogs are a pattern.
2. **Use the Comparison view.** Sort by the number of new objects and look for your component names.
3. **Type Detached in the class filter.** Every detached element that JavaScript still holds shows up.
4. **Read the Retainers pane.** It shows the chain of references from a root down to the leaked object. The first name you recognise is usually the bug.

> **Golden Rule**
> 
> If the heap baseline climbs while the user repeats the same action something is holding references it should drop. Find the holder in the retainers and undo the registration on unmount.

---

## 6. A Real Story: The Kitchen Tablet That Crashed at Dinner Time

Vijayawada sits on the banks of the Krishna and has hundreds of busy restaurants. A startup there sells a kitchen display app to restaurants across Andhra Pradesh. Orders from the counter and from delivery apps appear as tickets on a tablet fixed to the kitchen wall. Cooks tap a ticket to bump it when the food is ready.

Founder Pavan Kolli kept getting calls at about eight in the evening. The kitchen tablet had crashed to the Aw Snap page with an Out of Memory error. Staff reloaded it and some tickets were missed in the rush. The app had been open since eleven in the morning. For an hour before each crash the ticket animations stuttered.

Frontend developer Sravani Gorantla took two heap snapshots on a test tablet. The first was at start and the second after two hundred fake orders. Only eight tickets were on screen yet the second snapshot held two hundred Ticket components. Filtering by Detached showed almost two hundred ticket nodes no longer in the page. The retainers pointed to a resize listener and a setInterval added by every ticket. They also pointed to a Map from each ticket node to its flash animation state.

> 💡 **Step by Step**
> 
> - She returned a cleanup function from every effect that registered something. Listeners were added with one AbortSignal and aborted on unmount.
> - She replaced the interval per ticket with one shared kitchen clock. It ticked once a second and told only the mounted tickets.
> - She swapped the Map for a WeakMap keyed by the ticket node. The flash state now went away with its node.
> - She added a soak test that pushes five hundred fake orders through the board and compares heap snapshots from before and after.

![The resize listener moved from added per ticket and never removed to removed through an AbortSignal on unmount. The minutes waiting label moved from one setInterval per ticket forever to one shared clock for mounted tickets. Flash animation state moved from a Map keyed by ticket nodes to a WeakMap. The heap after 200 orders went from about 40 MB and climbing to flat at about the morning level. The evening rush went from an Out of Memory crash to no crashes](../images/memory-leaks-and-garbage-collection-in-spas/story.png)

*Nothing was optimised. Things that should have died were finally allowed to.*

The heap now stayed near its morning size until closing time. The stutter before the rush disappeared too because the collector no longer had a growing old space to walk through.

---

## 7. Model the Collector in Code

Real heap sizes change from run to run so this demo models the collector instead. Each object records its size and what it points to. A mark phase starts at the roots and frees everything it cannot reach. Two hundred orders flow through a board that shows eight tickets at a time.

The code needs Node.js 18 or newer and uses no packages.

```js
const TICKET_DATA_KB = 180;
const TICKETS = 200;

function createHeap() {
  const heap = { objects: [] };
  heap.make = (label, kb, refs = []) => {
    const o = { label, kb, refs, weak: [] };
    heap.objects.push(o);
    return o;
  };
  return heap;
}

function createApp(leaky) {
  const heap = createHeap();
  const board = heap.make("div#board", 1);
  const document = heap.make("document", 1, [board]);
  const windowListeners = heap.make("window listeners", 0);
  const timers = heap.make("active timers", 0);
  const nodeState = heap.make(leaky ? "node state Map" : "node state WeakMap", 0);
  const sharedClock = heap.make("one shared clock", 1);
  const roots = [document, windowListeners, timers, nodeState, sharedClock];
  return { heap, leaky, board, windowListeners, timers, nodeState, sharedClock, roots, mounted: [] };
}

function mountTicket(app, n) {
  const { heap } = app;
  const node = heap.make(`ticket node ${n}`, 6);
  const order = heap.make(`order data ${n}`, TICKET_DATA_KB);
  const ticket = heap.make(`Ticket ${n}`, 2, [node, order]);
  app.board.refs.push(node);
  const onResize = heap.make(`onResize ${n}`, 1, [ticket]);
  app.windowListeners.refs.push(onResize);
  if (app.leaky) app.timers.refs.push(heap.make(`waiting timer ${n}`, 1, [ticket]));
  else app.sharedClock.refs.push(ticket);
  app.mounted.push({ ticket, node, onResize });
}

function bumpTicket(app) {
  const { ticket, node, onResize } = app.mounted.shift();
  app.board.refs.splice(app.board.refs.indexOf(node), 1);
  const entry = app.heap.make(`flash state for ${ticket.label}`, 1);
  if (app.leaky) {
    app.nodeState.refs.push(node, entry);
    return;
  }
  app.nodeState.weak.push({ key: node, value: entry });
  app.windowListeners.refs.splice(app.windowListeners.refs.indexOf(onResize), 1);
  app.sharedClock.refs.splice(app.sharedClock.refs.indexOf(ticket), 1);
}

function collect(app) {
  const marked = new Set();
  const visit = (o) => {
    if (marked.has(o)) return;
    marked.add(o);
    o.refs.forEach(visit);
  };
  app.roots.forEach(visit);
  let grew = true;
  while (grew) {
    grew = false;
    for (const holder of app.heap.objects) {
      for (const { key, value } of holder.weak) {
        if (marked.has(holder) && marked.has(key) && !marked.has(value)) {
          visit(value);
          grew = true;
        }
      }
    }
  }
  const freed = app.heap.objects.filter((o) => !marked.has(o));
  app.heap.objects = app.heap.objects.filter((o) => marked.has(o));
  const kb = app.heap.objects.reduce((sum, o) => sum + o.kb, 0);
  const inDom = new Set(app.board.refs);
  const detached = app.heap.objects.filter((o) => o.label.startsWith("ticket node") && !inDom.has(o)).length;
  const tickets = app.heap.objects.filter((o) => o.label.startsWith("Ticket ")).length;
  return { kb, freed: freed.length, detached, tickets };
}

function run(title, leaky) {
  const app = createApp(leaky);
  console.log(title);
  console.log(`   ${"orders so far".padEnd(15)}${"on screen".padStart(10)}${"tickets alive".padStart(15)}${"detached nodes".padStart(16)}${"heap kept".padStart(11)}`);
  for (let n = 1; n <= TICKETS; n++) {
    mountTicket(app, n);
    if (app.mounted.length > 8) bumpTicket(app);
    if (n % 50 === 0) {
      const s = collect(app);
      const row = [String(n).padEnd(15), String(app.mounted.length).padStart(10), String(s.tickets).padStart(15), String(s.detached).padStart(16), `${(s.kb / 1024).toFixed(1)} MB`.padStart(11)];
      console.log(`   ${row.join("")}`);
    }
  }
  console.log(`   window listeners ${app.windowListeners.refs.length}   per ticket timers ${app.timers.refs.length}   node state entries held strongly ${app.nodeState.refs.length / 2}\n`);
}

console.log(`Each ticket keeps ${TICKET_DATA_KB} KB of order data. Eight tickets stay on screen and older ones are bumped.\n`);
run("A. Leaky board", true);
run("B. Board with cleanup and a WeakMap", false);
```

Save the file as heap_model.mjs and run `node heap_model.mjs` in a terminal.

```plaintext
Each ticket keeps 180 KB of order data. Eight tickets stay on screen and older ones are bumped.

A. Leaky board
   orders so far   on screen  tickets alive  detached nodes  heap kept
   50                      8             50              42     9.3 MB
   100                     8            100              92    18.6 MB
   150                     8            150             142    28.0 MB
   200                     8            200             192    37.3 MB
   window listeners 200   per ticket timers 200   node state entries held strongly 192

B. Board with cleanup and a WeakMap
   orders so far   on screen  tickets alive  detached nodes  heap kept
   50                      8              8               0     1.5 MB
   100                     8              8               0     1.5 MB
   150                     8              8               0     1.5 MB
   200                     8              8               0     1.5 MB
   window listeners 8   per ticket timers 0   node state entries held strongly 0
```

Here is what each part of the code does.

1. **createApp.** Sets up the roots. These are the document and window listeners and timers and the node state map and a shared clock.
2. **mountTicket.** Adds a ticket node to the board and registers a resize listener. The leaky board also starts one timer per ticket.
3. **bumpTicket.** Removes the node from the board. Only the clean board also removes the listener and the clock entry. It stores flash state in a weak map.
4. **collect.** Marks everything reachable from the roots. A weak entry is marked only when its key is reachable. Everything else is freed.

The leaky board keeps every ticket it has ever shown. After two hundred orders it holds 200 tickets and 192 detached nodes and about 37 MB. The heap climbs by about 9 MB every fifty orders. That is the staircase from section 5. The clean board holds the 8 tickets on screen and stays at 1.5 MB no matter how many orders pass through.

Try these changes yourself.

1. Make the clean board forget only the listener removal and watch which column starts to grow.
2. Store flash state in a plain Map on the clean board and count the detached nodes.
3. Raise TICKETS to 1000 and work out when a tablet with 512 MB for the tab would run out.

---

## 8. Common Mistakes

These mistakes cause most leaks in long running single page apps.

- Adding listeners to window or document without removing them on unmount.
- Starting an interval in a component and never clearing it.
- Using a plain Map or array as a cache with no size limit.
- Keeping references to DOM nodes after they leave the page.
- Testing only fresh page loads and never a session of several hours.
- Blaming the garbage collector when the code still holds the references.

---

## 9. Interview Questions

These questions check whether you can explain and find memory leaks.

| Question | Short Answer |
|---|---|
| How does the garbage collector decide what to free? | It marks everything reachable from the roots and frees the rest. |
| Can a reference cycle leak in modern JavaScript? | Not by itself. A cycle with no path from a root is freed. |
| Why do SPAs leak more often than classic sites? | The heap is never thrown away. Registrations made by old views survive route changes. |
| What is a detached DOM node? | An element removed from the page that JavaScript still references. |
| When should you use a WeakMap? | When you attach data to an object and want the data to go when the object goes. |
| How do you find a leak? | Repeat an action and compare heap snapshots. Filter by Detached and read the retainers. |
| What is retained size? | The memory freed if that object and everything only it keeps alive were gone. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- The collector frees what is unreachable and keeps everything reachable.
- A leak is memory that is reachable but no longer needed.
- Listeners and timers and caches and detached nodes cause most leaks.
- Undo every registration on unmount and cap or weaken caches.
- A saw tooth heap is healthy and a staircase is a leak.
- Heap snapshots and the retainers pane show who holds on.

The next lesson **Back Forward Cache** shows how browsers keep a whole page alive in memory so the back button can restore it instantly.
