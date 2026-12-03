# GraphQL Client Caching

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/graphql-client-caching

A GraphQL client does more than send queries. It keeps the answers in memory so the next screen can draw at once without another trip to the server. The way it stores those answers decides a lot. It decides whether a price changed on one screen shows up on every other screen. It decides whether a new item appears in a list and whether a deleted one disappears. Most surprises with Apollo Client or urql come from not knowing what the cache does on its own and what it leaves to you.

![The newArrivals list with three sarees and the detail query for saree 41 both pass through a step that splits each object by type and id. Saree:41 is stored once. Saree:42 and Saree:43 and Weaver:7 and Weaver:9 get their own entries](../images/graphql-client-caching/overview.png)

*Two queries. One copy of each object.*

This lesson compares the two kinds of GraphQL cache and shows how a normalized cache stores objects. It explains which changes update the screen by themselves and which need your code. It also covers custom cache ids and fetch policies. A handloom marketplace in Sambalpur hits four cache bugs in one festive season and the demo replays each one.

---

## 1. Understanding GraphQL Client Caches

These words come up whenever people talk about caching in a GraphQL client.

- **Document cache:** Stores each query result as one whole entry keyed by the query and its variables.
- **Normalized cache:** Splits every result into objects and stores each object once by its type and id.
- **Cache id:** The key of one stored object. Apollo Client builds it from `__typename` and `id` such as `Saree:41`.
- **Reference:** A pointer that a list or a parent object holds instead of a full copy. Apollo writes it as `{ "__ref": "Saree:41" }`.
- **ROOT_QUERY:** The entry that remembers what each top level field returned for its arguments.
- **Fetch policy:** The rule that says whether a query reads the cache or the network or both.
- **Eviction:** Removing an object from the cache on purpose. Garbage collection then removes objects nothing points to.

> 💡 **Think of It Like This**
> 
> Think about the milkman who serves a large gated society. His diary has one line for each home written as tower and flat such as B 304 with two litres a day. His morning route sheets do not copy those details. They only list which homes to visit and in what order.
> 
> When B 304 asks for three litres he changes one line and every route that passes B 304 is correct the next day. A new family in C 101 appears on no route sheet until he adds them himself. A family that leaves gets struck off the diary and the routes. If he wrote only flat 101 he would mix up the families in towers A and C.
> 
> **The diary is the normalized cache and each line is one object stored once. Tower and flat together are the type and id that form the cache id. Route sheets are queries that hold references. Changing one line is a mutation that returns the updated object. Adding the new family to a route is updating a list yourself. Striking a line is eviction. Writing only the flat number is an id that is not unique enough.**

---

## 2. Document Cache and Normalized Cache

GraphQL clients use one of two designs. Both avoid repeat requests. They differ in what happens after data changes.

![A document cache keeps one entry per query and variables and refetches matching results after a change. It is urql's standard choice. A normalized cache keeps one entry per object and rebuilds queries from references so a returned object updates every screen. Apollo Client and Relay and urql Graphcache use it](../images/graphql-client-caching/two-caches.png)

*Whole answers or shared objects.*

urql's document cache watches the `__typename` of every object a mutation returns. Any cached result that contains one of those types is invalidated and fetched again. That is simple and safe but it refetches more than a normalized cache would. It also has a known gap. A result with an empty list holds no objects so the cache cannot tell its type. urql lets you name the missing type through `additionalTypenames` in the query context.

A normalized cache works harder up front and saves work later. The rest of this lesson uses Apollo Client's InMemoryCache as the example. Relay and urql Graphcache follow the same idea with their own APIs.

---

## 3. How a Normalized Cache Stores Data

Apollo Client adds `__typename` to every object in your queries automatically. When a reply arrives it walks the tree. Each object with a type and an id becomes its own entry and its parent keeps a reference in its place. Here is roughly what `cache.extract()` shows after the list query and the detail query.

```json
{
  "ROOT_QUERY": {
    "__typename": "Query",
    "newArrivals({\"first\":3})": [
      { "__ref": "Saree:41" },
      { "__ref": "Saree:42" },
      { "__ref": "Saree:43" }
    ],
    "saree({\"id\":\"41\"})": { "__ref": "Saree:41" }
  },
  "Saree:41": {
    "__typename": "Saree",
    "id": "41",
    "name": "Red ikat silk",
    "pricePaise": 1250000,
    "description": "Double ikat with a temple border",
    "weaver": { "__ref": "Weaver:7" }
  },
  "Weaver:7": { "__typename": "Weaver", "id": "7", "name": "Sumitra Bag" }
}
```

Both queries point at the same Saree:41 entry. The fields from both replies were merged into it. When a component reads a query the cache follows the references and rebuilds the shape the query requested. If any requested field is missing the cache cannot answer from memory and goes to the network.

Two cases break this picture. An object with no id is stored inside its parent so two parents can hold copies that disagree. An id that is unique only inside a parent is worse because two different objects share one cache id and overwrite each other. Type policies let you choose the fields that make up the id.

```js
const cache = new InMemoryCache({
  typePolicies: {
    Variant: { keyFields: ["sareeId", "id"] },
  },
});
```

With these keyFields a variant's cache id looks like `Variant:{"sareeId":"41","id":"1"}`. Every query that returns a Variant must then select both fields.

---

## 4. What Updates Itself and What Does Not

This is the part teams get wrong most often. A normalized cache can update objects it already knows. It cannot guess which lists an object belongs to.

![After a mutation succeeds check whether it returned the object with its id and fields. Without that nothing on screen changes. With it every screen updates by itself unless a list gained or lost an item. That case needs cache.modify or evict](../images/graphql-client-caching/updates.png)

*Edits flow by themselves. List changes need your code.*

| Change | Updates by Itself? | What to Do |
|---|---|---|
| A field of a known object changes | Yes if the mutation returns its id and the changed fields | Ask for those fields in the mutation |
| The mutation returns only ok true | No | Return the object or refetch the affected queries |
| A new object is created | No because no list points at it yet | Add a reference with cache.modify or refetch the list |
| An object is deleted | No | Call cache.evict with its id and then cache.gc |
| Sort order or totals change on the server | No | Refetch the queries that show them |

Here is a mutation that adds a new saree to the top of New Arrivals. Apollo writes the returned saree into the cache before `update` runs so only the list needs your help.

```js
const [addSaree] = useMutation(ADD_SAREE, {
  update(cache, { data }) {
    cache.modify({
      fields: {
        newArrivals(existing = [], { toReference }) {
          return [toReference(data.addSaree), ...existing];
        },
      },
    });
  },
});

const [removeSaree] = useMutation(REMOVE_SAREE, {
  update(cache, { data }) {
    cache.evict({ id: cache.identify(data.removeSaree) });
    cache.gc();
  },
});
```

When the list logic is complex `refetchQueries` on the mutation is a fair choice. It costs one more request and the server decides what the list looks like. A paginated field also needs a merge function so new pages join old ones. Pagination has its own lesson later in this module.

> **Golden Rule**
> 
> A mutation should return every object it changed with its id and every field screens show. Then the cache does the rest. Only lists that gain or lose items need your code.

---

## 5. Fetch Policies

A fetch policy tells a query how to use the cache. Choosing one per screen is a real design decision.

| Policy | What It Does | Good For |
|---|---|---|
| cache-first | Answers from the cache when every field is there and only goes to the network otherwise. The default for useQuery | Catalogue pages and data that rarely changes |
| cache-and-network | Shows cached data at once and always asks the network too. The screen updates when the reply lands | Detail pages where stock or price can change |
| network-only | Skips the cache for reading but still writes the reply into it | A screen that must start from fresh data |
| no-cache | Always asks the network and does not store the reply | One time data such as a payment receipt |
| cache-only | Never asks the network | Data you know is already loaded |

- **Lean on the Cache**: cache-first gives instant screens and fewer requests on slow phones. The risk is showing old values until something refetches.
- **Lean on the Network**: cache-and-network keeps screens fresh while still drawing at once. The cost is a request on every visit.

---

## 6. A Real Story: The Saree That Cost More at Checkout

Sambalpur in western Odisha gives its name to the Sambalpuri ikat sarees woven on handlooms in the villages around it. A marketplace there sells sarees from weaver families to buyers across India. Its buyer app and its staff dashboard both use Apollo Client.

During the Durga Puja rush owner Bikash Meher started getting angry calls. Staff raised the price of a red ikat silk saree from ₹12,500 to ₹13,200. Buyers still saw ₹12,500 on two screens and then ₹13,200 at checkout because the server worked out the bill. A buyer who chose yellow on one saree saw stock that belonged to a red variant of another. New sarees did not show up in New Arrivals until people reloaded the app. Sarees that had been removed stayed in wishlists and opened to an error.

Frontend developer Sasmita Pradhan opened the Apollo Client Devtools in her browser and looked at the cache.

> 💡 **Step by Step**
> 
> - The updatePrice mutation returned only a flag that said ok. She asked the backend to return the full saree and the price changed on every screen at once.
> - Every saree's variants had ids 1 and 2 and 3 so they shared cache ids across sarees. A type policy made the variant id from the saree id and the variant id.
> - The addSaree mutation now used cache.modify to put the new saree at the top of New Arrivals.
> - removeSaree called cache.evict and cache.gc and took the saree out of the wishlist field too.
> - The detail page moved to cache-and-network so stock refreshed on each visit. The catalogue stayed on cache-first.
> - A team rule said every mutation must return the objects it changes with their ids.

![Before the fix updatePrice returned only ok true and variants merged across sarees. New sarees were missing until a reload and deleted sarees stayed in the wishlist. After it mutations return the changed saree and keyFields use the saree id and variant id. cache.modify adds new sarees to the list and evict and gc run after every delete](../images/graphql-client-caching/story.png)

*Four bugs. All of them in how the app talked to its cache.*

Prices matched from the first screen to checkout. Each saree showed its own stock and the support calls about wrong prices stopped before the festival ended.

---

## 7. A Tiny Normalized Cache in JavaScript

This demo builds a small cache that works like Apollo's InMemoryCache in spirit. It splits objects by type and id and supports keyFields and modify and evict and gc. Then it replays the four Sambalpur bugs.

The code needs Node.js 18 or newer and uses no packages.

```js
function createCache({ keyFields = {} } = {}) {
  const store = { ROOT_QUERY: {} };
  const identify = (obj) => {
    const fields = keyFields[obj.__typename];
    if (fields) return `${obj.__typename}:${JSON.stringify(Object.fromEntries(fields.map((f) => [f, obj[f]])))}`;
    return obj.__typename && obj.id !== undefined ? `${obj.__typename}:${obj.id}` : null;
  };
  const write = (value) => {
    if (Array.isArray(value)) return value.map(write);
    if (value === null || typeof value !== "object") return value;
    const fields = Object.fromEntries(Object.entries(value).map(([k, v]) => [k, write(v)]));
    const id = identify(value);
    if (!id) return fields;
    store[id] = { ...store[id], ...fields };
    return { __ref: id };
  };
  const read = (value) => {
    if (Array.isArray(value)) return value.map(read);
    if (value?.__ref) return read(store[value.__ref]);
    if (value && typeof value === "object") return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, read(v)]));
    return value;
  };
  const refsIn = (value, found) => {
    if (Array.isArray(value)) value.forEach((v) => refsIn(v, found));
    else if (value?.__ref && !found.has(value.__ref)) {
      found.add(value.__ref);
      refsIn(store[value.__ref], found);
    } else if (value && typeof value === "object") Object.values(value).forEach((v) => refsIn(v, found));
  };
  return {
    writeQuery: (field, result) => (store.ROOT_QUERY[field] = write(result)),
    writeMutationResult: (result) => write(result),
    readQuery: (field) => read(store.ROOT_QUERY[field]),
    modify: (field, fn) => (store.ROOT_QUERY[field] = fn(store.ROOT_QUERY[field])),
    identify,
    evict: (id) => delete store[id],
    gc() {
      const found = new Set();
      refsIn(store.ROOT_QUERY, found);
      const removed = Object.keys(store).filter((k) => k !== "ROOT_QUERY" && !found.has(k));
      removed.forEach((k) => delete store[k]);
      return removed;
    },
    keys: () => Object.keys(store).filter((k) => k !== "ROOT_QUERY"),
  };
}

const weaver = (id, name) => ({ __typename: "Weaver", id, name });
const variant = (sareeId, colour, left) => ({ __typename: "Variant", id: "1", sareeId, colour, left });
const saree = (id, name, pricePaise, w, v) => ({ __typename: "Saree", id, name, pricePaise, weaver: w, variants: [v] });

const NEW_ARRIVALS = [
  saree("41", "Red ikat silk", 1250000, weaver("7", "Sumitra Bag"), variant("41", "Red", 4)),
  saree("42", "Yellow ikat cotton", 480000, weaver("7", "Sumitra Bag"), variant("42", "Yellow", 0)),
  saree("43", "Green tussar", 990000, weaver("9", "Tulasi Guru"), variant("43", "Green", 2)),
];
const DETAIL_41 = { ...NEW_ARRIVALS[0], description: "Double ikat with a temple border" };

const rupees = (paise) => `₹${(paise / 100).toLocaleString("en-IN")}`;
const load = (cache) => {
  cache.writeQuery('newArrivals({"first":3})', NEW_ARRIVALS);
  cache.writeQuery('saree({"id":"41"})', DETAIL_41);
};
const listLine = (cache) => cache.readQuery('newArrivals({"first":3})').map((s) => `${s.name} ${rupees(s.pricePaise)}`).join("  |  ");

console.log("1. Two queries that share saree 41");
const cache = createCache({ keyFields: { Variant: ["sareeId", "id"] } });
load(cache);
console.log(`   newArrivals   ${listLine(cache)}`);
console.log(`   saree 41      ${cache.readQuery('saree({"id":"41"})').name} ${rupees(cache.readQuery('saree({"id":"41"})').pricePaise)}`);
console.log(`   stored once   ${cache.keys().filter((k) => !k.startsWith("Variant")).join("  ")}`);

console.log("\n2. Staff change the price of saree 41 to ₹13,200");
const detailPrice = () => rupees(cache.readQuery('saree({"id":"41"})').pricePaise);
const listPrice = () => rupees(cache.readQuery('newArrivals({"first":3})')[0].pricePaise);
cache.writeMutationResult({ updatePrice: { ok: true } });
console.log(`   ${"mutation returns ok true only".padEnd(40)} list ${listPrice()}   detail ${detailPrice()}`);
cache.writeMutationResult({ updatePrice: { __typename: "Saree", id: "41", pricePaise: 1320000 } });
console.log(`   ${"mutation returns Saree 41 and its price".padEnd(40)} list ${listPrice()}   detail ${detailPrice()}`);

console.log("\n3. Every saree has a variant whose id is 1");
for (const [label, options] of [["default id Variant:1", {}], ["key from sareeId and id", { keyFields: { Variant: ["sareeId", "id"] } }]]) {
  const c = createCache(options);
  load(c);
  const shown = c.readQuery('newArrivals({"first":3})').map((s) => `${s.id} ${s.variants[0].colour} ${s.variants[0].left} left`);
  console.log(`   ${label.padEnd(26)} ${shown.join("  |  ")}`);
}
console.log(`   ${"cache id with keyFields".padEnd(26)} ${cache.identify(NEW_ARRIVALS[0].variants[0])}`);

console.log("\n4. Staff add saree 44");
const added = saree("44", "Purple ikat silk", 1480000, weaver("12", "Kunti Meher"), variant("44", "Purple", 3));
cache.writeMutationResult({ addSaree: added });
console.log(`   after the mutation alone   ${cache.readQuery('newArrivals({"first":3})').length} items in the list   Saree:44 in cache ${cache.keys().includes("Saree:44")}`);
cache.modify('newArrivals({"first":3})', (refs) => [{ __ref: cache.identify(added) }, ...refs]);
console.log(`   after modify on the list   ${cache.readQuery('newArrivals({"first":3})').length} items in the list   first is ${cache.readQuery('newArrivals({"first":3})')[0].name}`);

console.log("\n5. Staff remove saree 43");
const before = cache.keys().length;
cache.modify('newArrivals({"first":3})', (refs) => refs.filter((r) => r.__ref !== "Saree:43"));
cache.evict("Saree:43");
const removed = cache.gc();
console.log(`   objects in cache  before ${before}  after ${cache.keys().length}`);
console.log(`   gc also removed   ${removed.join("  ")}`);
console.log(`   newArrivals now   ${cache.readQuery('newArrivals({"first":3})').map((s) => s.name).join("  |  ")}`);
```

Save the file as graphql_cache.mjs and run `node graphql_cache.mjs` in a terminal.

```plaintext
1. Two queries that share saree 41
   newArrivals   Red ikat silk ₹12,500  |  Yellow ikat cotton ₹4,800  |  Green tussar ₹9,900
   saree 41      Red ikat silk ₹12,500
   stored once   Weaver:7  Saree:41  Saree:42  Weaver:9  Saree:43

2. Staff change the price of saree 41 to ₹13,200
   mutation returns ok true only            list ₹12,500   detail ₹12,500
   mutation returns Saree 41 and its price  list ₹13,200   detail ₹13,200

3. Every saree has a variant whose id is 1
   default id Variant:1       41 Red 4 left  |  42 Red 4 left  |  43 Red 4 left
   key from sareeId and id    41 Red 4 left  |  42 Yellow 0 left  |  43 Green 2 left
   cache id with keyFields    Variant:{"sareeId":"41","id":"1"}

4. Staff add saree 44
   after the mutation alone   3 items in the list   Saree:44 in cache true
   after modify on the list   4 items in the list   first is Purple ikat silk

5. Staff remove saree 43
   objects in cache  before 11  after 8
   gc also removed   Weaver:9  Variant:{"sareeId":"43","id":"1"}
   newArrivals now   Purple ikat silk  |  Red ikat silk  |  Yellow ikat cotton
```

Here is what each part of the code does.

1. **identify.** Builds the cache id from the type and id or from keyFields when a type policy is given.
2. **write.** Walks a reply. Each object with an id is merged into its own entry and replaced by a reference.
3. **read.** Follows references to rebuild the shape a query requested.
4. **modify and evict and gc.** Change a list field and remove an object and then drop anything nothing points to.

Part 1 stores five objects once even though saree 41 came back in two queries. A mutation that returns only a flag changes nothing while one that returns the saree updates both screens. With the default id all three sarees show the last variant written so a sold out yellow saree claims four red pieces. The new saree in part 4 sits in the cache but no list shows it until modify adds a reference. Garbage collection in part 5 also clears the weaver and the variant that only the removed saree used.

Try these changes yourself.

1. Return a name change from the mutation in part 2 and check both screens.
2. Remove the evict call in part 5 and see what gc keeps.

---

## 8. Common Mistakes

These mistakes cause most stale or mixed up GraphQL screens.

- Mutations that return a status flag instead of the changed object.
- Leaving id out of a query so objects cannot be normalized.
- Ids that are unique only inside a parent with no keyFields policy.
- Expecting a new object to appear in lists by itself.
- Deleting on the server without evicting from the cache.

---

## 9. Interview Questions

These questions check whether you understand what the cache does for you.

| Question | Short Answer |
|---|---|
| How is a normalized cache different from a document cache? | It stores each object once by type and id and rebuilds queries from references. A document cache stores whole results per query. |
| What is the default cache id in Apollo Client? | The __typename joined with id or _id such as Saree:41. |
| When does an edit update every screen by itself? | When the mutation returns the object with its id and the changed fields. |
| Why does a new item not appear in a list? | The cache does not know which lists it belongs to. Add it with cache.modify or refetch. |
| How do you handle a deleted object? | Evict it by its cache id and run garbage collection. |
| What are keyFields for? | Choosing which fields make up the cache id when id is missing or not unique. |
| When would you pick cache-and-network? | When the screen should draw at once from the cache and still refresh values such as stock. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Document caches store whole results. Normalized caches store objects by type and id.
- Queries hold references so one change shows on every screen.
- Mutations must return changed objects with their ids.
- New and deleted items need cache.modify or evict and gc.
- Use keyFields when ids are missing or not unique.
- Pick a fetch policy per screen based on how fresh it must be.

The next lesson **Fragments and Colocated Queries** shows how each component can declare the fields it needs so queries stay small and correct.
