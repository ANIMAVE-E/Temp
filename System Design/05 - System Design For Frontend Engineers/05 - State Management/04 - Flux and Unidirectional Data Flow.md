# Flux and Unidirectional Data Flow

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/flux-and-unidirectional-data-flow

Picture a screen where the thread list and the unread badge and the chat window all hold the same objects and change them whenever they like. Each one also listens to the others and reacts to their changes. It works on day one. A month later the badge says one unread message when there are none and nobody can say which part set it. **Unidirectional data flow** fixes this with one rule. Data moves around a loop in one direction only. Facebook presented **Flux** in 2014 as the architecture it used with React to enforce that rule.

![An action such as THREAD_OPENED goes to the dispatcher which handles one action at a time. The dispatcher hands it to the stores which update their own data. Views redraw from the stores and user events create new actions](../images/flux-and-unidirectional-data-flow/overview.png)

*Action to dispatcher to stores to views and back to an action.*

This lesson shows what goes wrong when data flows every way and how the parts of Flux stop it. It covers actions and the dispatcher and stores and views along with waitFor and the rule against nested dispatches. You will read how a load board in Namakkal fixed an unread badge that would not tell the truth. A demo then builds a tiny dispatcher and replays the same bug both ways.

---

## 1. Understanding Flux

These words come up whenever people discuss Flux and one way data flow.

- **Unidirectional data flow:** Data moves in a single direction around a loop. Views never change data directly.
- **Two way binding:** A view and a model update each other automatically. A change on either side flows to the other.
- **Action:** A plain object that says what happened such as a thread being opened. It has a type and any data the stores need.
- **Action creator:** A small helper function that builds an action and hands it to the dispatcher.
- **Dispatcher:** The single hub that every action passes through. Every store receives each action and only one action runs at a time.
- **Store:** Holds the data and rules for one area of the app. It changes only when it handles an action and then announces that it changed.
- **View:** A component that reads from stores and draws. On user input it creates an action instead of editing data.
- **waitFor:** A dispatcher method that lets one store wait until other stores have handled the current action.

> 💡 **Think of It Like This**
> 
> Think about the kitchen of a busy restaurant. A waiter never walks in to stir a pot. He writes the order on a kitchen order ticket and drops it at the pass. The person at the pass reads one ticket at a time and calls it out to every station.
> 
> The tandoor and the curry station each update their own work. If the curry station needs to know how many rotis are going out it waits for the tandoor to finish first. Finished plates go back out to the tables. Guests never walk into the kitchen to add salt themselves.
> 
> **The ticket is the action and the pass is the dispatcher. Each station is a store and the plates on the table are the views. Waiting for the tandoor is waitFor. A guest adding salt in the kitchen is a view changing data directly.**

---

## 2. The Trouble With Data That Flows Every Way

Before Flux many apps let views and models change each other freely. AngularJS made two way binding popular through its ng-model directive and many hand written apps used shared objects with change events.

![The thread list and the thread view and the unread badge and the message service all read and write the same shared thread objects. The thread list and the message service also send events to the badge in both directions](../images/flux-and-unidirectional-data-flow/tangle.png)

*Every part can change the data and react to every other part.*

Two way flow is pleasant for a single form field. Across a whole screen it causes three problems.

- **No single place to look.** Any of five components could have changed a value. Finding the culprit means reading all of them.
- **Cascades.** A change triggers a listener that makes another change that triggers another listener. The order depends on who subscribed first.
- **Silent edits.** A component that edits an object without firing an event leaves every listener out of date.

---

## 3. The Four Parts of Flux

Flux replaces the tangle with a loop and a few strict rules.

1. **Every change starts as an action.** A click or a socket message or a finished request becomes a plain object with a type.
2. **One dispatcher sends each action to every store.** Stores decide for themselves which actions they care about.
3. **Stores change only inside their own handlers.** They expose read methods and no setters. After a change they announce it.
4. **Views read and draw.** They subscribe to stores and redraw on change. User input becomes a new action.

Here is the shape of that code for the unread badge.

```js
const openThread = (id) => dispatcher.dispatch({ type: "THREAD_OPENED", id });

threadStore.token = dispatcher.register((action) => {
  if (action.type === "THREAD_OPENED") {
    markRead(action.id);
    threadStore.emitChange();
  }
});

unreadStore.token = dispatcher.register(() => {
  dispatcher.waitFor([threadStore.token]);
  count = countUnread(threadStore.getThreads());
  unreadStore.emitChange();
});
```

The unread store depends on the thread store. Calling `waitFor` makes the dispatcher run the thread store's handler first for this action. The count is then computed from data that is already up to date.

![THREAD_OPENED for Salem load goes to the dispatcher. The unread store asks to wait. The thread store marks the thread read. The unread store then recounts to 1 and the badge redraws with 1](../images/flux-and-unidirectional-data-flow/waitfor.png)

*waitFor fixes the order between stores for one action.*

The original dispatcher has one more rule. It throws an error if anyone dispatches while an action is still being handled. That stops cascades at the source. If a store needs something else to happen it should do it inside the same handler. Side effects such as playing a sound belong in the view or the action creator.

> **Golden Rule**
> 
> Views never write to stores. They send actions and stores decide what changes.

---

## 4. Flux Compared With Two Way Flow

The two styles answer the same questions very differently.

| Question | Two Way Flow | Flux |
|---|---|---|
| Who can change the data? | Any view or listener | Only a store inside its own action handler |
| How do you find why a value changed? | Read every component that touches it | Read the action log and the store handlers |
| What happens after one change? | Listeners may set off more changes | One action finishes before the next begins |
| What can you replay? | Nothing simple | The same actions give the same state |
| What does it cost? | Very little code at first | More files and some boilerplate |

- **Where Two Way Flow Is Fine**: A single input bound to a local value. A small form with no shared data. A prototype that will be thrown away.
- **Where One Way Flow Pays Off**: Shared data read by many parts of a screen. Live updates arriving while the user acts. Bugs that must be reproduced from a report.

Few teams use the original Flux library today. Its ideas live on in React's useReducer and in the stores that came after it. They all keep the same loop of action then update then redraw.

---

## 5. A Real Story: The Badge That Kept Saying One

Namakkal in western Tamil Nadu is known across India for its poultry farms and for the workshops that build lorry bodies. A startup there runs a load board where truck owners find loads and chat with brokers about rates.

Its chat screen had a thread list and an open thread and an unread badge in the header. Each part held the same thread objects and changed them directly. The badge kept its own count and listened for events from the list and the message service. Truck owners complained that the badge said one unread message when everything was read. They kept opening threads to find a message that did not exist.

![The badge shows 3 and 3 are unread. Opening Salem load drops the badge to 1. A new message lands in the open thread so the badge adds 1 while the view marks it read. Opening Erode load drops the badge to 1 when nothing is unread](../images/flux-and-unidirectional-data-flow/story-bug.png)

*The badge and the real count drifted apart one step at a time.*

Frontend developer Saranya Murugesan spent two days adding logs to five components before she found the cause. A message that arrived in the open thread raised the badge through an event. The thread view then marked it read directly and fired no event. CTO Elango Periyasamy asked her to fix the pattern and not just this one path.

> 💡 **Step by Step**
> 
> - Saranya listed every way the thread data could change. There were four. Threads loaded and a thread opened and a message arrived and a message was sent.
> - Each became an action with a type. The socket handler and the click handlers now only dispatched actions.
> - A thread store became the only owner of threads and their read flags. It marked a message read at once when its thread was open.
> - An unread store waited for the thread store and recounted from it. The badge stopped keeping a count of its own.
> - The list and the header and the chat window became views that read from the two stores and redrew on change.
> - Development builds logged every action so a bug report could be replayed step by step.

The phantom badge disappeared. The next chat bug arrived with an action log from a tester's phone. Saranya replayed it locally and found the cause in under an hour.

---

## 6. A Tiny Dispatcher in JavaScript

This demo plays the same four steps through two designs. The first lets components change shared objects and listen to each other. The second uses a small dispatcher with waitFor and two stores. It then tries a nested dispatch and replays the action log.

The code needs Node.js 18 or newer and uses no packages.

```js
const SCRIPT = [
  { type: "THREADS_LOADED", threads: [{ id: "Salem load", unread: 2 }, { id: "Erode load", unread: 1 }] },
  { type: "THREAD_OPENED", id: "Salem load" },
  { type: "MESSAGE_RECEIVED", id: "Salem load" },
  { type: "THREAD_OPENED", id: "Erode load" },
];

const realTotal = (threads) => threads.reduce((sum, t) => sum + t.unread, 0);

console.log("1. Components that change shared objects and listen to each other");
const model = { threads: [], open: null };
const badge = { count: 0 };
const listeners = { opened: [], message: [] };
listeners.opened.push((t, before) => (badge.count -= before));
listeners.message.push(() => (badge.count += 1));
const threadList = {
  load(threads) {
    model.threads = structuredClone(threads);
    badge.count = realTotal(model.threads);
  },
  open(id) {
    const t = model.threads.find((x) => x.id === id);
    const before = t.unread;
    t.unread = 0;
    model.open = id;
    listeners.opened.forEach((l) => l(t, before));
  },
};
const messageService = {
  receive(id) {
    model.threads.find((x) => x.id === id).unread += 1;
    listeners.message.forEach((l) => l());
    if (model.open === id) model.threads.find((x) => x.id === id).unread = 0;
  },
};
for (const step of SCRIPT) {
  if (step.type === "THREADS_LOADED") threadList.load(step.threads);
  if (step.type === "THREAD_OPENED") threadList.open(step.id);
  if (step.type === "MESSAGE_RECEIVED") messageService.receive(step.id);
  console.log(`   ${`${step.type} ${step.id ?? ""}`.padEnd(29)} badge ${badge.count}   really unread ${realTotal(model.threads)}`);
}

function createDispatcher() {
  const callbacks = new Map();
  let pending = new Set();
  let handled = new Set();
  let current = null;
  let nextId = 1;
  const invoke = (id) => {
    pending.add(id);
    callbacks.get(id)(current);
    handled.add(id);
  };
  return {
    log: [],
    register(callback) {
      const id = nextId++;
      callbacks.set(id, callback);
      return id;
    },
    waitFor(ids) {
      for (const id of ids) {
        if (pending.has(id)) {
          if (!handled.has(id)) throw new Error("circular wait between stores");
          continue;
        }
        invoke(id);
      }
    },
    dispatch(action) {
      if (current) throw new Error("Cannot dispatch in the middle of a dispatch");
      current = action;
      pending = new Set();
      handled = new Set();
      this.log.push(action);
      try {
        for (const id of callbacks.keys()) if (!pending.has(id)) invoke(id);
      } finally {
        current = null;
      }
    },
  };
}

function createApp() {
  const dispatcher = createDispatcher();
  const threadStore = { threads: [], open: null };
  const unreadStore = { count: 0 };
  unreadStore.token = dispatcher.register(() => {
    dispatcher.waitFor([threadStore.token]);
    unreadStore.count = realTotal(threadStore.threads);
  });
  threadStore.token = dispatcher.register((action) => {
    if (action.type === "THREADS_LOADED") threadStore.threads = structuredClone(action.threads);
    if (action.type === "THREAD_OPENED") {
      threadStore.open = action.id;
      threadStore.threads.find((t) => t.id === action.id).unread = 0;
    }
    if (action.type === "MESSAGE_RECEIVED" && threadStore.open !== action.id) threadStore.threads.find((t) => t.id === action.id).unread += 1;
  });
  const run = (action) => dispatcher.dispatch(action);
  return { dispatcher, threadStore, unreadStore, run };
}

console.log("\n2. The same steps through one dispatcher and two stores");
const app = createApp();
for (const step of SCRIPT) {
  app.run(step);
  console.log(`   ${`${step.type} ${step.id ?? ""}`.padEnd(29)} badge ${app.unreadStore.count}   really unread ${realTotal(app.threadStore.threads)}`);
}

console.log("\n3. A store that starts a second action inside the first");
const noisy = createApp();
noisy.dispatcher.register((action) => {
  if (action.type === "MESSAGE_RECEIVED") noisy.dispatcher.dispatch({ type: "SOUND_PLAYED" });
});
noisy.run(SCRIPT[0]);
try {
  noisy.run(SCRIPT[2]);
} catch (error) {
  console.log(`   blocked: ${error.message}`);
}
console.log("   the view plays the sound after the stores finish instead");

console.log("\n4. Replaying the action log into a fresh app");
const replay = createApp();
for (const action of app.dispatcher.log) replay.run(action);
const same = JSON.stringify(replay.threadStore.threads) === JSON.stringify(app.threadStore.threads) && replay.unreadStore.count === app.unreadStore.count;
console.log(`   ${app.dispatcher.log.map((a) => a.type).join(" > ")}`);
console.log(`   ${app.dispatcher.log.length} actions replayed   badge ${replay.unreadStore.count}   same state as the live app ${same ? "yes" : "no"}`);
```

Save the file as flux_badge.mjs and run `node flux_badge.mjs` in a terminal.

```plaintext
1. Components that change shared objects and listen to each other
   THREADS_LOADED                badge 3   really unread 3
   THREAD_OPENED Salem load      badge 1   really unread 1
   MESSAGE_RECEIVED Salem load   badge 2   really unread 1
   THREAD_OPENED Erode load      badge 1   really unread 0

2. The same steps through one dispatcher and two stores
   THREADS_LOADED                badge 3   really unread 3
   THREAD_OPENED Salem load      badge 1   really unread 1
   MESSAGE_RECEIVED Salem load   badge 1   really unread 1
   THREAD_OPENED Erode load      badge 0   really unread 0

3. A store that starts a second action inside the first
   blocked: Cannot dispatch in the middle of a dispatch
   the view plays the sound after the stores finish instead

4. Replaying the action log into a fresh app
   THREADS_LOADED > THREAD_OPENED > MESSAGE_RECEIVED > THREAD_OPENED
   4 actions replayed   badge 0   same state as the live app yes
```

Here is what each part of the code does.

1. **SCRIPT.** Four steps. Threads load and Salem load opens and a message lands in it and Erode load opens.
2. **threadList and messageService.** The old design. They edit shared objects and nudge the badge through listeners.
3. **createDispatcher.** Registers callbacks and passes every action to all of them. It supports waitFor and refuses a dispatch inside a dispatch.
4. **createApp.** Builds a thread store and an unread store. The unread store is registered first and uses waitFor to run after the thread store.
5. **replay.** Feeds the recorded actions into a fresh app and compares the state.

In the first design the badge ends at 1 while nothing is unread. In the Flux design the badge matches the real count after every step. The nested dispatch is blocked with the same message the original Flux dispatcher uses. Replaying four logged actions rebuilds exactly the same state.

Try these changes yourself.

1. Delete the waitFor line and watch the badge lag one step behind.
2. Add a MESSAGE_SENT action that never changes the unread count.
3. Print the action log after each step to see the full history.

---

## 7. Common Mistakes

These mistakes bring back the problems Flux was meant to solve.

- Letting views edit store data directly instead of dispatching.
- Dispatching a new action from inside a store handler.
- Keeping a second copy of a value in another store instead of computing it.
- Making one store read another without waitFor.
- Putting network calls and timers inside store handlers.
- Creating a separate action type for every button instead of for every event.

---

## 8. Interview Questions

These questions check whether the one way loop is clear.

| Question | Short Answer |
|---|---|
| What is unidirectional data flow? | Data moves one way around a loop. Views send actions and stores update and views redraw from stores. |
| What parts make up Flux? | Actions and the dispatcher and stores and views. |
| Why is there only one dispatcher? | So every action is handled in order and one action finishes before the next starts. |
| What does waitFor do? | It makes one store wait until other stores have handled the current action. |
| Why block a dispatch during a dispatch? | It stops cascades where one change silently sets off another. |
| How does Flux help debugging? | Every change is an action so a log of actions can replay a bug. |
| When is two way binding still fine? | For a single local input with no shared data. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Two way flow lets any part change shared data and causes cascades.
- Flux sends every change around one loop in one direction.
- Actions describe what happened and the dispatcher delivers them one at a time.
- Stores own their data and change it only inside their handlers.
- waitFor orders stores and nested dispatches are blocked.
- An action log makes bugs easy to replay.

The next lesson **Redux Store Design** looks at the single store that grew out of these ideas and how to shape it.
