# Persisting State Across Reloads

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/persisting-state-across-reloads

Press reload and everything the app holds in memory is gone. The store and component state and half typed text all vanish. Users reload more often than developers expect and phones quietly discard tabs left in the background. **Persisting state** means writing chosen parts of client state to browser storage and reading them back when the app starts again. The storage call is one line. The design work is choosing what to keep and labelling it so a later release can still read it and deciding when to throw it away.

![Allowed fields from the store are saved with a version and a time. After a reload good data is merged into the new store and bad data is deleted](../images/persisting-state-across-reloads/overview.png)

*Save a small labelled slice. Check it before you trust it on the way back.*

This lesson sorts client state into what deserves to survive a reload and what does not. It shows how to save with a key and a version and an expiry and how to load saved data without trusting it. A sports goods company in Jalandhar shows what goes wrong when a team saves everything. The demo runs a small persisted store through a price change and an old release and a shared computer.

---

## 1. Understanding Persisted State

These words come up whenever an app saves state between visits.

- **Persisted state:** The part of client state written to browser storage so it outlives the page.
- **Rehydration:** Reading saved state back into a fresh store when the app starts.
- **Allowlist:** The fields that may be saved. Anything not on the list stays in memory only.
- **Envelope:** A small wrapper saved around the data. It holds a version number and the time of saving.
- **Migration:** A function that upgrades data saved by an older release to the current shape.
- **Expiry:** The age after which saved data is thrown away instead of restored.
- **Storage key:** The name the data is saved under. A good key names the app and the feature and the user.

The examples use localStorage because it is simple. Module 7 compares every storage option in depth. This lesson is about what to store and how.

> 💡 **Think of It Like This**
> 
> Think about a student leaving the college hostel for two months of summer vacation. The hostel lets him leave one trunk in the store room. His books and notes and winter blanket go in because they are his and costly to replace. The mess menu and this term's timetable stay out because the hostel hands out new ones in July.
> 
> He never leaves his ATM card in the trunk because the store room key passes through many hands. He paints his name and roll number and the year on the lid. When he returns the rooms have been renumbered so he converts the old number on the lid. A trunk nobody claims for two years is emptied. If the books are soaked he throws them out.
> 
> **The trunk is browser storage and packing it is the allowlist. Mess menus are server data that you fetch again. An ATM card is a secret that never goes in. The name on the lid is a key scoped to one user and the year is the version. Renumbering rooms is a migration and the two year rule is expiry. Checking for damage is validating saved data before the app trusts it.**

---

## 2. What a Reload Wipes

Before choosing what to save it helps to see what already comes back on its own.

| Kind of State | After a Reload | Where It Should Come From |
|---|---|---|
| Store and component state | Gone | Defaults plus whatever you saved |
| Filters and sort and the open item | Kept when they live in the URL | The URL as the lesson on URL as state showed |
| Lists and prices from the API | Gone from memory | The server again |
| Login session | Kept when it lives in a cookie | The cookie and the server |

Anything the URL or a cookie or the server already brings back needs no second copy. What remains is state that exists only in this browser.

---

## 3. Choosing What to Persist

Run every piece of state through one question. Does only this browser have it and would losing it hurt?

![Persist drafts and preferences and a guest cart and dismissed tips. Leave out API prices and secrets and open dialogs and personal data on shared computers](../images/persisting-state-across-reloads/choose.png)

*Keep what only this browser knows. Leave out what the server owns or what should not outlive the moment.*

Here is the reasoning behind each choice.

| State | Persist It? | Why |
|---|---|---|
| An order or comment not yet sent | Yes | Only this browser has it and retyping hurts |
| Theme and language and list view | Yes | Small and personal and rarely changes |
| Cart of a guest who has not logged in | Yes | No server account exists yet to hold it |
| Prices and stock and product lists | No. Fetch them again | They go stale and the server owns them |
| Access tokens and other secrets | No | Any script running on the page can read storage |
| Open dialogs and loading flags | No | A spinner restored from yesterday means nothing |

Query caches get their own rule. Libraries such as TanStack Query can persist their cache so a returning user sees the last data at once. They pair it with a maximum age and the usual stale rules still trigger a refetch. That is a speed trick on top of the server and never a replacement for it.

> **Golden Rule**
> 
> Persist what only this browser knows and the user would hate to lose. Fetch everything the server owns again.

---

## 4. Saving With a Key and a Version

Never write raw state straight into storage. Wrap it in a small envelope and save it under a clear key. Here is one saved draft under the key `sg:orderDraft:u_812`.

```json
{
  "v": 2,
  "savedAt": 1762403400000,
  "data": {
    "draft": {
      "lines": { "BALL-LE": { "qty": 40, "seenPrice": 410 } },
      "note": "Pack bats and balls in separate cartons"
    },
    "prefs": { "view": "grid" }
  }
}
```

- **The key** names the app and the feature and the user so two people on one computer never share a draft.
- **The version** says which shape the data has. Raise it whenever that shape changes.
- **The saved time** lets the loader enforce an expiry.
- **The data** holds only allowlisted fields. The price the user last saw is a hint and not the truth.

When you write matters as much as what you write. localStorage calls are synchronous and run on the main thread. Writing a large store after each keystroke makes typing lag on cheap phones. Wait for a short pause and write once. Then write again when the page is hidden. Mobile browsers often discard background tabs without running unload handlers.

```js
const VERSION = 2;
const pick = (state) => ({ draft: state.draft, prefs: state.prefs });

function persist(store, key, waitMs = 500) {
  let timer;
  const write = () => {
    clearTimeout(timer);
    try {
      const envelope = { v: VERSION, savedAt: Date.now(), data: pick(store.getState()) };
      localStorage.setItem(key, JSON.stringify(envelope));
    } catch (err) {
      reportStorageError(err);
    }
  };
  store.subscribe(() => {
    clearTimeout(timer);
    timer = setTimeout(write, waitMs);
  });
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "hidden") write();
  });
}
```

Writes can fail. Storage can be full or the user may have blocked site data. A failed save should never break the page. Report it and keep working from memory.

---

## 5. Loading Without Trusting

Saved data was written by some older release on some earlier day. Treat it like input from outside and check it before it reaches the store.

![Saved data must parse and be younger than the expiry and pass a shape check after migrations. Any failure deletes the key and the app uses defaults](../images/persisting-state-across-reloads/load.png)

*Saved data must pass every check or it is deleted.*

In code the whole path fits in one function. Any failure along the way lands in the same place.

```js
const migrations = {
  1: (old) => ({
    draft: {
      lines: Object.fromEntries(old.items.map((it) => [it.sku, { qty: it.qty, seenPrice: null }])),
      note: old.note ?? "",
    },
    prefs: old.prefs ?? { view: "grid" },
  }),
};

function load(key) {
  try {
    const saved = JSON.parse(localStorage.getItem(key));
    if (!saved || Date.now() - saved.savedAt > MAX_AGE) throw new Error("missing or expired");
    let data = saved.data;
    for (let v = saved.v; v < VERSION; v++) data = migrations[v](data);
    if (!isValidDraft(data)) throw new Error("bad shape");
    return { ...defaults(), ...data };
  } catch {
    localStorage.removeItem(key);
    return defaults();
  }
}
```

- **Merge over defaults.** A field added in this release is missing from older saves. Spreading saved data over defaults fills the gap.
- **Refresh what came from the server.** A restored cart keeps product ids and quantities. Names and prices and stock come from a fresh request.
- **Load early when it changes the first paint.** A dark theme read after the first render flashes white. With server rendering read storage after hydration as the hydration mismatch lesson showed. A value the server needs for the first paint belongs in a cookie.

Libraries ship the same checklist. Zustand's persist middleware takes a partialize function and a version and a migrate function. redux-persist has a whitelist and a version and a migrate option.

---

## 6. Owners and Lifetimes

Saved data has an owner and a lifetime. Plan both on the first day.

- **Scope by User**: Put the user id in every key and remove that user's keys at logout. On a shop counter computer or in a cyber cafe this keeps one person's data away from the next.
- **Scope by Time**: Give drafts an expiry such as fourteen days and let preferences live longer. Remove keys from versions you no longer migrate.

Tell the user when something was restored. A small line such as Draft restored from yesterday with a discard button builds trust.

---

## 7. A Real Story: The Price List That Came Back From Yesterday

Jalandhar in Punjab is one of India's best known centres for sports goods. Its bats and balls and hockey sticks reach shops across the country.

A sports goods maker there sells to about 900 retail shops through a web ordering app. Owners build orders of forty to eighty lines over two or three days. To stop lost orders the team had added a plugin that saved the entire Redux store to localStorage after every change. It held the full catalogue with prices and the draft order and UI flags.

Founder Gagandeep Sidhu started getting angry calls within a month. After the yearly price revision owners reloaded their drafts and saw last year's prices. They were billed at the new prices and disputed the invoices. A release that changed the draft from a list to a map crashed the app at start for anyone with an old draft saved. The screen stayed white until support walked each owner through clearing site data. At a distributor in Phagwara two salesmen shared one counter computer and each saw the other's draft. On old laptops typing a note lagged because each keystroke rewrote the whole catalogue.

Frontend developer Mehak Bhatia rebuilt persistence around one question. What does only this browser know?

> 💡 **Step by Step**
> 
> - She replaced the full store copy with an allowlist of draft lines and the order note and view preferences.
> - Each line kept the product id and quantity and the price last seen. Real prices came from the server after a reload.
> - A banner said how many prices had changed since the draft was saved.
> - Every save went into an envelope with a version and a time. A migration turned old list drafts into the new map shape.
> - Anything unreadable or older than fourteen days or failing a shape check was deleted and the app started clean.
> - Keys included the user id and logout removed them. Writes waited for a 500 ms pause and one more ran when the page was hidden.

![Four problems and their fixes. A full store copy became a small allowlist and stale prices became fresh ones. Crashes gave way to migrations and a shared draft became one key per user](../images/persisting-state-across-reloads/story.png)

*Same storage. A much smaller and safer slice inside it.*

Price disputes stopped with the next revision. The white screen never returned because a bad save now costs one draft and not a broken app.

---

## 8. Build a Persisted Store in JavaScript

This demo fakes localStorage and a clock in memory. It compares a full store copy with an allowlisted and versioned save. It then feeds the loader damaged and expired data and shares one computer between two users.

The code needs Node.js 18 or newer and uses no packages.

```js
const DAY = 24 * 60 * 60 * 1000;
const clock = { now: Date.UTC(2026, 10, 6, 4, 30) };

function createStorage() {
  const map = new Map();
  let writes = 0;
  let chars = 0;
  return {
    getItem: (key) => (map.has(key) ? map.get(key) : null),
    setItem(key, value) {
      writes++;
      chars += key.length + value.length;
      map.set(key, String(value));
    },
    removeItem: (key) => map.delete(key),
    keys: () => [...map.keys()],
    stats: () => `${String(writes).padStart(2)} ${writes === 1 ? "write " : "writes"}  ${chars.toLocaleString("en-IN")} characters written`,
  };
}

function createTimers() {
  let tasks = [];
  return {
    set(fn, ms) {
      const task = { at: clock.now + ms, fn };
      tasks.push(task);
      return task;
    },
    clear(task) {
      tasks = tasks.filter((t) => t !== task);
    },
    advance(ms) {
      const end = clock.now + ms;
      for (;;) {
        tasks.sort((a, b) => a.at - b.at);
        if (!tasks.length || tasks[0].at > end) break;
        const task = tasks.shift();
        clock.now = task.at;
        task.fn();
      }
      clock.now = end;
    },
  };
}

const serverPrices = { "BALL-LE": 410, "BAT-KW": 2450, "PAD-JR": 1180 };
const named = [
  { sku: "BALL-LE", name: "Leather cricket ball", price: 410 },
  { sku: "BAT-KW", name: "Kashmir willow bat", price: 2450 },
  { sku: "PAD-JR", name: "Junior batting pads", price: 1180 },
];
const filler = Array.from({ length: 297 }, (_, i) => ({ sku: `SKU-${1000 + i}`, name: `Practice item number ${i + 1}`, price: 300 + ((i * 37) % 900) }));

const defaults = () => ({ draft: { lines: {}, note: "" }, prefs: { view: "grid" } });
const freshState = () => ({ catalogue: [...named, ...filler], ...defaults(), ui: { sizeChartOpen: false } });

const VERSION = 2;
const MAX_AGE = 14 * DAY;
const pick = (state) => ({ draft: state.draft, prefs: state.prefs });
const keyFor = (userId) => `sg:orderDraft:${userId}`;

function createSaver(storage, key, timers, waitMs = 500) {
  let pending = null;
  let task = null;
  const flush = () => {
    if (!pending) return;
    try {
      storage.setItem(key, JSON.stringify({ v: VERSION, savedAt: clock.now, data: pick(pending) }));
      pending = null;
    } catch {
      return;
    }
  };
  return {
    save(state) {
      pending = state;
      if (task) timers.clear(task);
      task = timers.set(flush, waitMs);
    },
    flush,
  };
}

const migrations = {
  1: (old) => ({
    draft: { lines: Object.fromEntries(old.items.map((it) => [it.sku, { qty: it.qty, seenPrice: null }])), note: old.note ?? "" },
    prefs: old.prefs ?? { view: "grid" },
  }),
};

const isValid = (data) => Boolean(data?.draft?.lines) && Object.values(data.draft.lines).every((l) => Number.isInteger(l.qty) && l.qty > 0);

function load(storage, key) {
  const start = defaults();
  const raw = storage.getItem(key);
  if (raw === null) return { state: start, note: "nothing saved so it started fresh" };
  const drop = (why) => {
    storage.removeItem(key);
    return { state: start, note: `${why} so it was deleted` };
  };
  let saved;
  try {
    saved = JSON.parse(raw);
  } catch {
    return drop("unreadable JSON");
  }
  const age = clock.now - saved.savedAt;
  if (age > MAX_AGE) return drop(`saved ${Math.round(age / DAY)} days ago`);
  let data = saved.data;
  for (let v = saved.v; v < VERSION; v++) {
    if (!migrations[v]) return drop(`no migration from v${v}`);
    data = migrations[v](data);
  }
  if (!isValid(data)) return drop("failed the shape check");
  const state = { ...start, ...data, prefs: { ...start.prefs, ...data.prefs } };
  const lines = Object.keys(state.draft.lines).length;
  const count = `${lines} ${lines === 1 ? "line" : "lines"}`;
  return { state, note: saved.v === VERSION ? `restored ${count}` : `migrated v${saved.v} to v${VERSION} with ${count}` };
}

function priceDraft(draft, priceOf) {
  let total = 0;
  let changed = 0;
  for (const [sku, line] of Object.entries(draft.lines)) {
    const now = priceOf(sku);
    total += now * line.qty;
    if (line.seenPrice !== null && line.seenPrice !== now) changed++;
  }
  return { total, changed };
}

function buildOrder(state) {
  const add = (sku, qty) => (state.draft.lines[sku] = { qty, seenPrice: state.catalogue.find((p) => p.sku === sku).price });
  add("BALL-LE", 40);
  add("BAT-KW", 6);
  add("PAD-JR", 10);
}

const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const note = "Pack bats and balls in separate cartons";

console.log(`1. Typing a ${note.length} letter note on a page with 300 products`);
{
  const storage = createStorage();
  const state = freshState();
  for (const ch of note) {
    state.draft.note += ch;
    storage.setItem("store", JSON.stringify(state));
  }
  console.log(`   whole store on every change    ${storage.stats()}`);
}
{
  const storage = createStorage();
  const timers = createTimers();
  const state = freshState();
  const saver = createSaver(storage, keyFor("u_812"), timers);
  for (const ch of note) {
    state.draft.note += ch;
    saver.save(state);
    timers.advance(150);
  }
  timers.advance(500);
  console.log(`   allowlist after a 500 ms pause ${storage.stats()}`);
}

console.log("\n2. Reload the next morning after a price change");
{
  const naive = createStorage();
  const designed = createStorage();
  const timers = createTimers();
  const state = freshState();
  buildOrder(state);
  state.ui.sizeChartOpen = true;
  naive.setItem("store", JSON.stringify(state));
  const saver = createSaver(designed, keyFor("u_812"), timers);
  saver.save(state);
  saver.flush();
  clock.now += 16 * 60 * 60 * 1000;
  serverPrices["BALL-LE"] = 445;

  const old = JSON.parse(naive.getItem("store"));
  const oldPrice = (sku) => old.catalogue.find((p) => p.sku === sku).price;
  const a = priceDraft(old.draft, oldPrice);
  console.log(`   whole store     size chart open ${String(old.ui.sizeChartOpen).padEnd(5)}  ball ${rupees(oldPrice("BALL-LE"))}  total ${rupees(a.total)}`);

  const { state: back } = load(designed, keyFor("u_812"));
  const fresh = { ...freshState(), ...back };
  const b = priceDraft(fresh.draft, (sku) => serverPrices[sku]);
  console.log(`   allowlist only  size chart open ${String(fresh.ui.sizeChartOpen).padEnd(5)}  ball ${rupees(serverPrices["BALL-LE"])}  total ${rupees(b.total)}  ${b.changed} price changed since saved`);
}

console.log("\n3. A release changes the draft from a list to a map");
{
  const oldDraft = { items: [{ sku: "BALL-LE", qty: 40 }, { sku: "BAT-KW", qty: 6 }, { sku: "PAD-JR", qty: 10 }], note: "" };
  const naive = createStorage();
  naive.setItem("store", JSON.stringify(oldDraft));
  try {
    const s = JSON.parse(naive.getItem("store"));
    Object.keys(s.draft.lines);
  } catch (err) {
    console.log(`   no version           crash at start: ${err.message}`);
  }
  const designed = createStorage();
  designed.setItem(keyFor("u_812"), JSON.stringify({ v: 1, savedAt: clock.now - DAY, data: oldDraft }));
  console.log(`   version and migrate  ${load(designed, keyFor("u_812")).note}`);
}

console.log("\n4. Saved data the loader should not trust");
{
  const storage = createStorage();
  const key = keyFor("u_812");
  const cases = [
    ["cut off mid write", '{"v":2,"savedAt":17624'],
    ["saved long ago", JSON.stringify({ v: 2, savedAt: clock.now - 20 * DAY, data: defaults() })],
    ["negative quantity", JSON.stringify({ v: 2, savedAt: clock.now, data: { draft: { lines: { "BAT-KW": { qty: -3, seenPrice: 2450 } }, note: "" } } })],
    ["saved before prefs", JSON.stringify({ v: 2, savedAt: clock.now, data: { draft: { lines: { "BAT-KW": { qty: 2, seenPrice: 2450 } }, note: "" } } })],
  ];
  for (const [label, raw] of cases) {
    storage.setItem(key, raw);
    const { state, note: why } = load(storage, key);
    console.log(`   ${label.padEnd(20)} ${why}  and view is ${state.prefs.view}`);
  }
}

console.log("\n5. Two salesmen share one counter computer");
{
  for (const scoped of [false, true]) {
    const storage = createStorage();
    const timers = createTimers();
    const keyOf = (id) => (scoped ? keyFor(id) : "sg:orderDraft");
    const first = freshState();
    buildOrder(first);
    const saver = createSaver(storage, keyOf("u_812"), timers);
    saver.save(first);
    saver.flush();
    if (scoped) storage.removeItem(keyOf("u_812"));
    const { state } = load(storage, keyOf("u_907"));
    const label = scoped ? "one key per user and logout" : "one shared key";
    console.log(`   ${label.padEnd(28)} second salesman sees ${Object.keys(state.draft.lines).length} lines  keys left: ${storage.keys().join(" ") || "none"}`);
  }
}
```

Save the file as persist_store.mjs and run `node persist_store.mjs` in a terminal.

```plaintext
1. Typing a 39 letter note on a page with 300 products
   whole store on every change    39 writes  7,62,918 characters written
   allowlist after a 500 ms pause  1 write   153 characters written

2. Reload the next morning after a price change
   whole store     size chart open true   ball ₹410  total ₹42,900
   allowlist only  size chart open false  ball ₹445  total ₹44,300  1 price changed since saved

3. A release changes the draft from a list to a map
   no version           crash at start: Cannot read properties of undefined (reading 'lines')
   version and migrate  migrated v1 to v2 with 3 lines

4. Saved data the loader should not trust
   cut off mid write    unreadable JSON so it was deleted  and view is grid
   saved long ago       saved 20 days ago so it was deleted  and view is grid
   negative quantity    failed the shape check so it was deleted  and view is grid
   saved before prefs   restored 1 line  and view is grid

5. Two salesmen share one counter computer
   one shared key               second salesman sees 3 lines  keys left: sg:orderDraft
   one key per user and logout  second salesman sees 0 lines  keys left: none
```

Here is what each part of the code does.

1. **createStorage and createTimers.** A fake localStorage that counts writes and a fake clock for the 500 ms pause.
2. **createSaver.** Writes one envelope of allowlisted fields after a pause. Its flush method is what a hidden page would call.
3. **load and migrations.** Parse and check the age and migrate and check the shape. Any failure deletes the key.
4. **priceDraft.** Totals a draft and counts lines whose price changed since saving.

The full store copy wrote over seven lakh characters for one short note while the allowlist wrote 153 characters once. After the price change the full copy showed the old ball price and reopened the size chart. The allowlisted version priced the order at ₹44,300 and flagged one changed price. An old list draft crashed the naive loader and migrated cleanly in the versioned one. With one shared key the second salesman saw three lines that were not his.

Try these changes yourself.

1. Remove the migration for version 1 and watch the old draft get deleted instead of crashing the app.
2. Add a new field called deliveryDate to the defaults and check that older saves still load.
3. Lower the expiry to twelve hours and watch the overnight draft in part 2 get deleted.

---

## 9. Common Mistakes

These mistakes turn a helpful feature into a source of bugs.

- Copying the entire store instead of an allowlist.
- Restoring prices or stock from storage and trusting them.
- Saving tokens or card details where any script can read them.
- Writing raw data with no version and no saved time.
- Parsing saved data without a guard so one bad value breaks the start.
- Using one key for every user on a shared computer.

> **Golden Rule**
> 
> Saved data is untrusted input from an older version of your own app. Version it and check it and be ready to throw it away.

---

## 10. Interview Questions

These questions check whether you can design persistence for a real app.

| Question | Short Answer |
|---|---|
| What state should survive a reload? | Drafts and preferences and a guest cart. State only this browser has. |
| Why not persist API data like prices? | It goes stale and the server owns it. Keep ids and quantities and refetch the rest. |
| What goes in a saved envelope? | A version and the time of saving and the allowlisted data. |
| How do you handle a new data shape after a release? | Raise the version and add a migration from the old shape. Delete anything you cannot migrate. |
| What if saved data is corrupt? | Parse inside a guard and check the shape. On failure delete the key and use defaults. |
| When should the app write to storage? | After a short pause in changes and again when the page becomes hidden. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A reload wipes memory but the URL and cookies and the server survive it.
- Persist only what this browser alone knows such as drafts and preferences.
- Never persist secrets or trust stored prices and stock.
- Save an envelope with a version and a time under a key that names the user.
- Load inside a guard and expire and migrate and validate before merging over defaults.
- Write after a pause and when the page is hidden and clear user keys at logout.

The next lesson **State Hydration from the Server** shows how data the server already fetched lands in the client store before the app starts.
