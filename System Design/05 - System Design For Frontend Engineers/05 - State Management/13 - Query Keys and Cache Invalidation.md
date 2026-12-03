# Query Keys and Cache Invalidation

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/query-keys-and-cache-invalidation

A server state cache works only when every entry has a good name and old entries get refreshed at the right moment. The name is the **query key**. It decides which answers are shared between components and which ones stay apart. **Cache invalidation** is how the app tells the cache that some entries are now out of date because something changed on the server. Get the key wrong and two different filters share one answer. Get invalidation wrong and the screen keeps an old price long after the user has saved a new one.

![The root key lots splits into lots list and lots detail. Lots list holds one entry for mill Sangam and one for mill Kanchan. Lots detail holds one entry for lot 41 and one for lot 43](../images/query-keys-and-cache-invalidation/overview.png)

*Keys grow from general to specific so one prefix can reach a whole family of entries.*

This lesson shows what belongs in a query key and how to build keys from a factory. It explains what invalidation does to active and inactive entries and when to write fresh data straight into the cache. A fabric trading app in Bhilwara makes three mistakes in one week. The demo compares three ways to react to one price change.

---

## 1. Understanding Query Keys and Invalidation

These words come up in every query library.

- **Query key:** The name of one cache entry. In TanStack Query it is an array such as `["lots", "list", { mill: "Sangam" }]`.
- **Key hash:** A string built from the key so two keys can be compared. Equal hashes mean the same entry.
- **Query function:** The function that fetches the data for a key. Everything it reads should appear in the key.
- **Prefix match:** A key matches a filter when its first parts are the same as the filter. This is how one call reaches many entries.
- **Invalidation:** Marking matching entries as stale so they are fetched again.
- **Active query:** An entry that some mounted component is using right now. An inactive entry sits in the cache with no screen using it.
- **Key factory:** One object per feature that builds every key for that feature so nobody types keys by hand.

> 💡 **Think of It Like This**
> 
> Think about a juice centre near a college gate. The owner keeps a board with one line for each item. Mango shake small is ₹50 and mango shake large is ₹70. Sweet lime juice is ₹40. Every line names the item in full along with the size. A line that said only mango shake would show one price for two different glasses.
> 
> One morning mangoes cost more at the wholesale market. The owner does not wipe the whole board. He puts a small cross next to every line that starts with mango. A student is ordering a large mango shake right then so he works out that price at once. The other mango lines keep their cross until someone asks for them. Sweet lime and lime soda are never touched.
> 
> **Each line on the board is a cache entry and its full name is the query key. Writing the size into the name is putting every variable in the key. Starting each line with the fruit is ordering the key from general to specific. The cross next to every mango line is invalidation by prefix. Pricing the student's glass at once is refetching an active query. Lines that wait for the next order are inactive entries.**

---

## 2. What Goes Into a Key

The key has one job. Requests that can return different data need different keys. Requests that return the same data should share one key and one entry.

```js
const weakKeys = {
  millLots: ["lots"],
  pageThree: ["lots", "list"],
  oneLot: ["lot41"],
};

const goodKeys = {
  millLots: ["lots", "list", { mill: "Sangam" }],
  pageThree: ["lots", "list", { mill: "Sangam", page: 3 }],
  oneLot: ["lots", "detail", 41],
};
```

Four habits keep keys honest.

- **Every variable goes in.** If the query function reads a filter or a page or an id then the key holds it too.
- **General first and specific last.** The feature name comes first and then the kind of query and then the variables. That order is what makes prefix matching useful.
- **Plain values only.** Strings and numbers and plain objects and arrays. No functions or class instances or dates that change on every render.
- **One shape everywhere.** Two components that need the same lot must build the same key or they will fetch it twice.

TanStack Query hashes keys in a stable way. The order of fields inside an object does not matter so `{ mill, fabric }` and `{ fabric, mill }` point to one entry. The order of items in the array does matter. `["lots", 41]` and `[41, "lots"]` are two different entries.

![With one key named lots for both mills the Kanchan screen shows Sangam lots. With the mill inside the key each mill gets its own entry](../images/query-keys-and-cache-invalidation/collision.png)

*A variable left out of the key makes two different answers share one entry.*

---

## 3. Building Keys With a Factory

Keys typed by hand drift apart. One file writes `"lot"` and another writes `"lots"` and invalidation quietly misses half the cache. A key factory puts every key for a feature in one place.

```js
export const lotKeys = {
  all: ["lots"],
  lists: () => [...lotKeys.all, "list"],
  list: (filters) => [...lotKeys.lists(), filters],
  details: () => [...lotKeys.all, "detail"],
  detail: (id) => [...lotKeys.details(), id],
};

function useLots(filters) {
  return useQuery({
    queryKey: lotKeys.list(filters),
    queryFn: () => fetchLots(filters),
  });
}
```

Each level is built from the level above it. That gives you a ready made handle for every group you may want to refresh.

| Call | Reaches |
|---|---|
| lotKeys.all | Every lot list and every lot detail |
| lotKeys.lists() | Every list for every filter |
| lotKeys.list(filters) | The one list for those filters |
| lotKeys.detail(41) | Only lot 41 |

The TanStack Query ESLint plugin has a rule named `exhaustive-deps`. It warns when the query function uses a variable that the key does not include. It catches the most common key bug before review.

---

## 4. What Invalidation Does

After a change on the server the app must tell the cache which entries are now old. In TanStack Query that is one call with a key prefix.

```js
function useSavePrice() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, price }) => api.savePrice(id, price),
    onSuccess: (savedLot) => {
      queryClient.setQueryData(lotKeys.detail(savedLot.id), savedLot);
      return queryClient.invalidateQueries({ queryKey: lotKeys.lists() });
    },
  });
}
```

The docs describe two effects. Every matching entry is marked stale even if its staleTime has not passed. Entries that a mounted component is using are also refetched in the background. Inactive entries are not fetched now. They refetch the next time a screen uses them.

![When the price save succeeds the returned lot is written into its detail entry. Every key under lots list is invalidated. An entry that a screen is using is refetched right away. Any other entry is marked stale and refetched on next use](../images/query-keys-and-cache-invalidation/invalidate-flow.png)

*Active entries refresh now. Inactive ones wait until someone needs them.*

The callback returns the promise from `invalidateQueries`. The mutation then stays pending until the lists have refetched. A Save button that shows a spinner during that time never shows done above an old price.

| Option | What It Changes | Example |
|---|---|---|
| queryKey | Matches every key that starts with this prefix | lotKeys.lists() reaches every list |
| exact: true | Matches only the key that is exactly equal | Only the Sangam list and no other |
| predicate | A function that decides for each entry | Lists whose filter mentions lot 41's mill |
| refetchType | Which matches refetch now. The default is active | Use all to refresh hidden tabs too |

---

## 5. Invalidate or Write Directly

Invalidation is the safe default because the server sends back the truth. Sometimes you already hold the truth and a second request is waste.

- **Invalidate**: Mark entries stale and let them refetch. Always matches the server even when sorting or totals or permissions change on the server side. Costs one request per active entry.
- **Write With setQueryData**: Put the server's response straight into the cache. No extra request and the screen updates at once. Only safe when the response holds the full new object and nothing else depends on it.

Many teams mix the two. Write the saved lot into its detail entry because the response holds the whole lot. Invalidate the lists because the price change may move the lot to a new place in a list sorted by price. Use `removeQueries` for an entry whose record was deleted so a stale copy cannot come back.

Getting the reach right is the real skill. Too little and an old value stays on screen. Too much and one small save refetches the whole app on a slow phone.

| Change | Write Directly | Invalidate |
|---|---|---|
| Price of lot 41 saved | lotKeys.detail(41) | lotKeys.lists() |
| New lot added | Nothing | lotKeys.lists() |
| Lot 41 deleted | Remove lotKeys.detail(41) | lotKeys.lists() |
| Agent changes language | The agent entry | Nothing in the lots family |

Other libraries use different words for the same idea. SWR revalidates a key when you pass it to `mutate`. In RTK Query queries declare `providesTags` and mutations list the tags they make stale in `invalidatesTags`.

> **Golden Rule**
> 
> Put every variable the fetch reads into the key and build keys from one factory. After a change invalidate the smallest prefix that covers every entry the change could affect.

---

## 6. A Real Story: The Price Nobody Saw Change

Bhilwara in Rajasthan is known for its textile mills and their suiting fabric. A startup there runs a web app for cloth agents who sell to shops across North India. Agents filter lots of fabric by mill and type and open a lot to see its price per metre. Mill staff change prices from the same app.

Three problems arrived in one week. An agent switched the filter from Sangam mill to Kanchan mill and kept seeing Sangam lots until a window focus refetched the list. Then a mill raised lot 41 from ₹176 to ₹182 per metre. The detail page showed ₹182 but every list kept ₹176 for minutes. Agents quoted the old rate and covered the gap from their commission.

A quick fix made it worse. After every save the code called `invalidateQueries` with no key at all. Every active entry refetched. On the patchy connection at one mill a single price change sent eleven requests and the screen flickered while they landed.

Founder Mahesh Kabra asked frontend developer Nikita Somani to fix the cache rules for the whole app.

> 💡 **Step by Step**
> 
> - Nikita searched the code for every query key and found lots and lot and lotList used for the same data.
> - She wrote one key factory for lots and one for agents and replaced every key typed by hand.
> - Every filter and the page number went into the list key so each mill and page got its own entry.
> - After a price save the app wrote the returned lot into its detail entry and invalidated every key under the lists prefix.
> - The save callback returned the invalidation promise so the Save button stayed busy until the lists showed the new price.
> - She turned on the exhaustive deps rule from the TanStack Query ESLint plugin so a missing variable showed up in review.

![Before the fix the list key had no filters and a save refreshed only the detail. The quick fix refetched eleven queries and keys were typed by hand in many files. After the fix every filter is part of the key and a save refreshes every lot list. Each save sends one or two requests and one key factory builds all lot keys](../images/query-keys-and-cache-invalidation/story.png)

*Same cache library. Better names and a smaller reach.*

Each price save now sent one or two requests instead of eleven. Lists showed the new rate about a second after the save. Agents stopped quoting old prices and the flicker was gone.

---

## 7. A Tiny Query Cache in JavaScript

This demo builds a small cache that hashes keys like TanStack Query and matches them by prefix. Every entry stays fresh until it is invalidated. It shows a key without the filter and how keys are compared. Then it reacts to one Bhilwara price change in three ways.

The code needs Node.js 18 or newer and uses no packages.

```js
const server = {
  lots: [
    { id: 41, mill: "Sangam", fabric: "suiting", price: 176 },
    { id: 42, mill: "Sangam", fabric: "shirting", price: 120 },
    { id: 43, mill: "Kanchan", fabric: "suiting", price: 205 },
  ],
};

const api = {
  list: (mill) => () => server.lots.filter((l) => l.mill === mill).map((l) => ({ ...l })),
  detail: (id) => () => ({ ...server.lots.find((l) => l.id === id) }),
  mills: () => ["Sangam", "Kanchan"],
  agent: () => ({ id: 7 }),
  alerts: () => ({ unread: 2 }),
  savePrice(id, price) {
    const lot = server.lots.find((l) => l.id === id);
    lot.price = price;
    return { ...lot };
  },
};

const stable = (value) =>
  JSON.stringify(value, (_, v) =>
    v && typeof v === "object" && !Array.isArray(v)
      ? Object.fromEntries(Object.keys(v).sort().map((k) => [k, v[k]]))
      : v,
  );
const label = (key) => (key.length > 2 ? `${key[1]} ${key[2].mill ?? key[2]}` : key[0]);
const matches = (key, prefix) => prefix.every((part, i) => stable(part) === stable(key[i]));

function createQueryClient() {
  const entries = new Map();
  let requests = 0;
  const run = (e) => {
    requests++;
    e.data = e.fn();
    e.stale = false;
  };
  return {
    query(key, fn) {
      const hash = stable(key);
      if (!entries.has(hash)) entries.set(hash, { key, fn, stale: true });
      const e = entries.get(hash);
      e.fn = fn;
      e.active = true;
      if (e.stale) run(e);
      return e.data;
    },
    leave: (key) => (entries.get(stable(key)).active = false),
    invalidate(prefix) {
      for (const e of entries.values()) {
        if (!matches(e.key, prefix)) continue;
        e.stale = true;
        if (e.active) run(e);
      }
    },
    setData(key, data) {
      const e = entries.get(stable(key));
      e.data = data;
      e.stale = false;
    },
    peek: (key) => entries.get(stable(key)).data,
    keys: (prefix = []) => [...entries.values()].filter((e) => matches(e.key, prefix)).map((e) => label(e.key)),
    waiting: () => [...entries.values()].filter((e) => e.stale).map((e) => label(e.key)),
    requests: () => requests,
  };
}

const lotKeys = {
  all: ["lots"],
  lists: () => [...lotKeys.all, "list"],
  list: (filters) => [...lotKeys.lists(), filters],
  details: () => [...lotKeys.all, "detail"],
  detail: (id) => [...lotKeys.details(), id],
};

const ids = (lots) => lots.map((l) => l.id).join(" ");

console.log("1. A key that leaves out the filter");
const qc1 = createQueryClient();
for (const [mill, key] of [
  ["Sangam", ["lots"]],
  ["Kanchan", ["lots"]],
  ["Sangam", lotKeys.list({ mill: "Sangam" })],
  ["Kanchan", lotKeys.list({ mill: "Kanchan" })],
]) {
  const lots = qc1.query(key, api.list(mill));
  const wrong = lots.some((l) => l.mill !== mill) ? "  wrong mill" : "";
  console.log(`   mill ${mill.padEnd(8)} key ${stable(key).padEnd(34)} lots ${ids(lots)}${wrong}`);
}

console.log("\n2. How keys are compared");
const same = stable(["lots", "list", { mill: "Sangam", fabric: "suiting" }]) === stable(["lots", "list", { fabric: "suiting", mill: "Sangam" }]);
const flipped = stable(["lots", 41]) === stable([41, "lots"]);
console.log(`   object keys in another order   ${same ? "same entry" : "different entries"}`);
console.log(`   array items in another order   ${flipped ? "same entry" : "different entries"}`);

function openScreens() {
  server.lots[0].price = 176;
  const qc = createQueryClient();
  qc.query(lotKeys.list({ mill: "Kanchan" }), api.list("Kanchan"));
  qc.query(lotKeys.detail(43), api.detail(43));
  qc.leave(lotKeys.list({ mill: "Kanchan" }));
  qc.leave(lotKeys.detail(43));
  qc.query(lotKeys.list({ mill: "Sangam" }), api.list("Sangam"));
  qc.query(lotKeys.detail(41), api.detail(41));
  qc.query(["mills"], api.mills);
  qc.query(["agent"], api.agent);
  qc.query(["alerts"], api.alerts);
  return qc;
}

console.log("\n3. Who matches a prefix");
const qc3 = openScreens();
for (const prefix of [lotKeys.all, lotKeys.lists(), lotKeys.detail(41)]) {
  const found = qc3.keys(prefix);
  console.log(`   ${stable(prefix).padEnd(22)} ${String(found.length).padEnd(3)} ${found.join(" and ")}`);
}

console.log("\n4. Lot 41 goes up from ₹176 to ₹182");
const approaches = {
  "do nothing": () => {},
  "invalidate everything": (qc) => qc.invalidate([]),
  "targeted": (qc, saved) => {
    qc.setData(lotKeys.detail(41), saved);
    qc.invalidate(lotKeys.lists());
  },
};
console.log(`   ${"approach".padEnd(22)} ${"requests".padEnd(9)} ${"list".padEnd(6)} ${"detail".padEnd(7)} marked stale for later`);
for (const [name, after] of Object.entries(approaches)) {
  const qc = openScreens();
  const before = qc.requests();
  const saved = api.savePrice(41, 182);
  after(qc, saved);
  const listPrice = qc.peek(lotKeys.list({ mill: "Sangam" })).find((l) => l.id === 41).price;
  const detailPrice = qc.peek(lotKeys.detail(41)).price;
  console.log(`   ${name.padEnd(22)} ${String(qc.requests() - before).padEnd(9)} ${("₹" + listPrice).padEnd(6)} ${("₹" + detailPrice).padEnd(7)} ${qc.waiting().join(" and ") || "none"}`);
}
```

Save the file as query_keys.mjs and run `node query_keys.mjs` in a terminal.

```plaintext
1. A key that leaves out the filter
   mill Sangam   key ["lots"]                           lots 41 42
   mill Kanchan  key ["lots"]                           lots 41 42  wrong mill
   mill Sangam   key ["lots","list",{"mill":"Sangam"}]  lots 41 42
   mill Kanchan  key ["lots","list",{"mill":"Kanchan"}] lots 43

2. How keys are compared
   object keys in another order   same entry
   array items in another order   different entries

3. Who matches a prefix
   ["lots"]               4   list Kanchan and detail 43 and list Sangam and detail 41
   ["lots","list"]        2   list Kanchan and list Sangam
   ["lots","detail",41]   1   detail 41

4. Lot 41 goes up from ₹176 to ₹182
   approach               requests  list   detail  marked stale for later
   do nothing             0         ₹176   ₹176    none
   invalidate everything  5         ₹182   ₹182    list Kanchan and detail 43
   targeted               1         ₹182   ₹182    list Kanchan
```

Here is what each part of the code does.

1. **stable.** Turns a key into a string with object fields sorted. That is why field order does not matter and array order does.
2. **matches.** Checks that each part of a prefix equals the same part of a key.
3. **createQueryClient.** Stores entries by hash with an active flag. Invalidation marks matches stale and refetches only the active ones.
4. **lotKeys.** The key factory from section 3.
5. **openScreens.** Visits the Kanchan list and lot 43 and leaves them. Then it opens the Sangam list and lot 41 with three other cards.

The key without the filter hands Kanchan the Sangam lots. Doing nothing leaves ₹176 on both screens. Invalidating everything fixes the price with five requests. The targeted approach sends one and leaves the hidden Kanchan list stale until someone opens it.

Try these changes yourself.

1. Add a page number to the list filters and check that page 2 gets its own entry.
2. Invalidate `lotKeys.all` in the targeted approach and count the extra request.
3. Add an exact flag to invalidate so it skips entries that only share a prefix.

---

## 8. Common Mistakes

These mistakes cause most stale screens and most wasted refetches.

- Leaving a filter or page or id out of the key.
- Typing keys by hand in many files so their spellings drift.
- Putting the variable before the feature name and losing prefix matching.
- Invalidating only the entry that was edited and forgetting the lists that show it.
- Calling invalidateQueries with no key after every save.
- Writing data with setQueryData when the server also changes sort order or totals.

---

## 9. Interview Questions

These questions check whether keys and invalidation are clear.

| Question | Short Answer |
|---|---|
| What must a query key contain? | Every variable the query function reads. Two requests that can return different data need different keys. |
| Why order keys from general to specific? | So one prefix such as the feature name or the list level reaches a whole group of entries. |
| Does field order inside an object key matter? | Not in TanStack Query because keys are hashed with sorted fields. Array item order does matter. |
| What happens when you invalidate a query? | It is marked stale. If a mounted component uses it then it refetches now. Otherwise it refetches on next use. |
| When would you use setQueryData instead? | When the mutation response holds the full new object and nothing else on the server changed. |
| Why return the invalidation promise from onSuccess? | The mutation stays pending until the refetch is done so the UI never says saved above old data. |
| What is a key factory? | One object per feature that builds all its keys so every file uses the same shape. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A query key names one cache entry and must hold every variable of the fetch.
- Order key parts from the feature down to the variables.
- Build keys from a factory instead of typing them.
- Invalidation marks matches stale and refetches the active ones now.
- Write the response with setQueryData when it is the full truth.
- Invalidate the smallest prefix that covers every affected entry.

The next lesson **Optimistic Updates and Rollback** shows how to change the screen before the server answers and how to undo that change when the request fails.
