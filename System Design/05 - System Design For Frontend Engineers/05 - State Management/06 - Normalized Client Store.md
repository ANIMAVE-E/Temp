# Normalized Client Store

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/normalized-client-store

An earlier lesson on the client data model made one point. Store each record once by its id and let lists hold ids. That is where a **normalized client store** starts. Real apps then raise harder questions. APIs send records three levels deep. Two endpoints send different fields for the same user. A record gets deleted while three lists still point at it. A long session keeps piling records into memory. This lesson answers those questions.

![A nested API response with posts and their authors and answers goes through a normalize step on the way in. It fills three tables for users and posts and answers keyed by id. Selectors join them by id for each screen](../images/normalized-client-store/overview.png)

*Split on the way in. Join by id on the way out.*

You will see the shape of a store with several related tables and how to model links between them. You will learn where to normalize and how to merge partial records and how to delete and clean up safely. A farm advice app in Nizamabad shows each rule through a real bug. The demo runs every one of these operations on a small feed.

---

## 1. Understanding a Normalized Store

These words come up whenever a store keeps related records.

- **Entity table:** One collection for each kind of record. It has an `entities` map from id to record and an `ids` array for order.
- **Reference:** An id stored in one record that points at another record such as `authorId` on a post.
- **Normalize:** Split a nested response into tables and replace every nested record with its id.
- **Denormalize:** Join records back by id to build what one screen needs.
- **Upsert:** Insert a record if its id is new and merge it into the stored one if it exists.
- **Dangling id:** An id in a list or record whose entity is no longer in the store.
- **Garbage collection:** Removing records that no list and no open screen refers to.
- **Entity adapter:** A helper from Redux Toolkit that creates an entity table with ready made reducers and selectors.

> 💡 **Think of It Like This**
> 
> Every book that enters a college library gets an accession number stamped inside the cover. The book sits in one place on the shelf. The issue register and each professor's reading list and the new arrivals board only write that number.
> 
> When the publisher sends a corrected title page the librarian pastes it into the same book and keeps every other page. When a torn copy is withdrawn he strikes its number from every reading list too. Otherwise students keep asking for a book that is not there. Books nobody has borrowed in years go to the store room so the shelves have space.
> 
> **The accession register is an entity table and the accession number is the id. Reading lists are lists of ids. Pasting in the corrected page is a merge. Striking the number from every list is a delete that cascades. Moving unused books to the store room is garbage collection.**

---

## 2. The Shape of the Store

A normalized store has one table per kind of record and a few lists that hold ids. Records point at each other by id and never hold each other.

![The users table holds name and village and verified and points to nothing. The posts table holds a title and answerIds and points to its author in users. The answers table holds text and points to a post and an author. Lists hold the feed by crop and the saved posts as post ids only](../images/normalized-client-store/shape.png)

*Four tables. Every link between them is an id.*

Here is the same shape as a TypeScript type. Lists are keyed by query so the turmeric feed and the maize feed share the same post records.

```typescript
type Table<T> = { ids: string[]; entities: Record<string, T> };

type User = { id: string; name: string; village?: string; verified?: boolean; updatedAt: number };
type Post = { id: string; title: string; authorId: string; answerIds: string[] };
type Answer = { id: string; text: string; postId: string; authorId: string };

type CommunityState = {
  users: Table<User>;
  posts: Table<Post>;
  answers: Table<Answer>;
  feedIdsByCrop: Record<string, string[]>;
  savedPostIds: string[];
};
```

Links between tables need one decision. Either the parent keeps a list of child ids or each child keeps its parent id.

- **Parent Keeps Child Ids**: post.answerIds lists the answers in order. Drawing a post is quick. Adding an answer means changing the answer table and the post.
- **Child Keeps Parent Id**: answer.postId is the only link. Adding an answer touches one table. Finding all answers of a post needs a scan or a separate index.

Many teams keep both because screens need the order and deletes need the parent. If you do that then change both inside one reducer so they never disagree. A many to many link such as posts and crop tags works the same way with id arrays on one side or both.

---

## 3. Normalize Once and Join at the Edge

Normalizing belongs in one place. Do it right after a response arrives and before anything is stored. Components should never see the nested shape.

```json
{ "id": "p1", "title": "Yellow patches on leaves",
  "author": { "id": "u1", "name": "Ramesh" },
  "answers": [{ "id": "a1", "text": "Please share a closer photo",
                "author": { "id": "u7", "name": "Lakshmi" } }] }
```

After the normalize step the same data becomes three tables with references.

```json
{ "users":   { "u1": { "id": "u1", "name": "Ramesh" }, "u7": { "id": "u7", "name": "Lakshmi" } },
  "posts":   { "p1": { "id": "p1", "title": "Yellow patches on leaves", "authorId": "u1", "answerIds": ["a1"] } },
  "answers": { "a1": { "id": "a1", "text": "Please share a closer photo", "postId": "p1", "authorId": "u7" } } }
```

You rarely write the tables by hand. Redux Toolkit gives you `createEntityAdapter` for the tables and libraries such as normalizr split nested responses with a schema. Apollo Client does the same thing for GraphQL by keying each object on its type name and id.

```js
import { createEntityAdapter, createSlice } from "@reduxjs/toolkit";

const usersAdapter = createEntityAdapter();

const usersSlice = createSlice({
  name: "users",
  initialState: usersAdapter.getInitialState(),
  reducers: {
    usersReceived: usersAdapter.upsertMany,
    userRemoved: usersAdapter.removeOne,
  },
});

export const { selectById: selectUserById } = usersAdapter.getSelectors((state) => state.users);
```

Joining happens at the other edge. A list component reads only the ids. Each row receives one id and looks up its own post and author. When one author changes only the rows that show that author draw again. The next lesson covers selectors that make these joins cheap.

---

## 4. Merges and Deletes and Clean Up

Writing into a normalized store is where most real bugs live. Three rules cover nearly all of them.

**Merge partial records.** A profile endpoint sends a full user. A feed endpoint sends only a name and a photo. If the feed response replaces the stored user the village and crops vanish from the profile card.

![A profile response with name and village and crops fills user u1 with a full record. A later feed response sends only the name. Replacing the record loses the village and crops. Merging updates the name and keeps the village](../images/normalized-client-store/merge.png)

*Replace drops what the smaller response did not send.*

A merge also needs a guard against old data. Two responses can arrive out of order. Keep an `updatedAt` time or a version from the server on each record and skip any incoming copy that is older.

**Delete everywhere.** Removing a record from its table is not enough. Its id may still sit in lists and in other records.

![A moderator deletes post p2. Deleting only the post record leaves p2 in the saved list and the saved tab crashes. Deleting its answers and pulling p2 from every list lets the saved tab draw the posts left](../images/normalized-client-store/delete.png)

*A delete must reach every list that holds the id.*

**Collect what nobody uses.** A normalized store only grows unless something removes records. When a screen closes drop posts that no list holds and then users and answers that no remaining post needs.

| Write | Careless Way | Safe Way |
|---|---|---|
| New response arrives | Store the nested JSON as it came | Normalize it in one function and upsert each record |
| Partial record arrives | Replace the stored record | Merge fields and skip copies older than the stored one |
| Record is deleted | Remove it from its table only | Remove its children and pull its id from every list |
| Screen is closed | Keep every record forever | Drop records that no list or open screen refers to |

Normalizing is not free. It adds a step on the way in and a join on the way out. Data that is read only and shown on one screen can stay nested. Query caches such as TanStack Query also keep each response under its own key instead of splitting it. They rely on refetching after a change instead.

> **Golden Rule**
> 
> A record lives in one table and everything else holds its id. So every write must think about every place that id appears.

---

## 5. A Real Story: The Badge That Showed on One Answer

Nizamabad in Telangana is known for its turmeric market. A startup there runs an app where farmers post crop questions with a photo and agronomists answer them. Most users open it on budget phones out in the fields.

The first version stored every feed page exactly as the API sent it. Each post carried its author and each answer carried its own author object. Agronomist Lakshmi had answered hundreds of questions. When she was verified the badge appeared only on answers loaded after that moment. Her older answers on the same screen showed no badge. Farmers began asking in replies whether the second Lakshmi was a fake account.

![Lakshmi gets verified. An answer loaded later shows the badge. An older answer and an answer on the saved tab hold old copies and show no badge](../images/normalized-client-store/story-bug.png)

*Three copies of one person. Only the newest one knew.*

Frontend developer Swathi Thota normalized the store in a week. Two new bugs arrived within days. Farmers who opened a profile and came back found the village missing from that profile. The saved tab crashed with `Cannot read properties of undefined` after moderators removed spam posts. Product lead Naresh Bairi asked her to write down a rule for every kind of write.

> 💡 **Step by Step**
> 
> - Every endpoint got one normalize function. Components never saw nested data again.
> - Users and posts and answers became entity tables. Feeds became lists of post ids keyed by crop.
> - Every write became an upsert that merges fields. A small feed author no longer wiped the village of a full profile.
> - Each user record kept its `updatedAt` time from the server so an older copy could not overwrite a newer one.
> - One function deleted a post along with its answers and pulled its id from the feeds and the saved list.
> - When a feed screen closed a cleanup pass dropped posts and users that nothing else still used.

Lakshmi's badge now showed on every answer the moment she was verified. The saved tab stopped crashing. Memory use in long sessions stopped climbing on the budget phones.

---

## 6. A Small Normalized Store in JavaScript

This demo normalizes one nested feed response. Then it verifies an agronomist and compares merge with replace. It deletes a post both ways and runs a cleanup pass after the user leaves the feed.

The code needs Node.js 18 or newer and uses no packages.

```js
const feedResponse = () => [
  {
    id: "p1",
    title: "Yellow patches on leaves",
    author: { id: "u1", name: "Ramesh" },
    answers: [
      { id: "a1", text: "Please share a closer photo", author: { id: "u7", name: "Lakshmi", verified: false } },
      { id: "a2", text: "Same in my field last week", author: { id: "u2", name: "Sunitha" } },
    ],
  },
  {
    id: "p2",
    title: "Rate at the market yard today",
    author: { id: "u2", name: "Sunitha" },
    answers: [{ id: "a3", text: "Rates go up on the board at noon", author: { id: "u7", name: "Lakshmi", verified: false } }],
  },
  {
    id: "p3",
    title: "Drip or flood in the second month",
    author: { id: "u1", name: "Ramesh" },
    answers: [{ id: "a4", text: "It depends on your soil", author: { id: "u7", name: "Lakshmi", verified: false } }],
  },
];

function normalizeFeed(posts) {
  const out = { users: {}, posts: {}, answers: {}, ids: [] };
  for (const post of posts) {
    out.users[post.author.id] = { ...out.users[post.author.id], ...post.author };
    out.posts[post.id] = { id: post.id, title: post.title, authorId: post.author.id, answerIds: post.answers.map((a) => a.id) };
    for (const a of post.answers) {
      out.users[a.author.id] = { ...out.users[a.author.id], ...a.author };
      out.answers[a.id] = { id: a.id, text: a.text, postId: post.id, authorId: a.author.id };
    }
    out.ids.push(post.id);
  }
  return out;
}

const createStore = () => ({ users: {}, posts: {}, answers: {}, lists: { "feed:turmeric": [], saved: [] } });
function receive(store, normalized, mode) {
  for (const table of ["users", "posts", "answers"]) {
    for (const record of Object.values(normalized[table])) {
      store[table][record.id] = mode === "merge" ? { ...store[table][record.id], ...record } : record;
    }
  }
}
const nameOf = (user) => `${user.name}${user.verified ? " (verified)" : ""}`;
const postView = (store, id) => {
  const post = store.posts[id];
  return { title: post.title, by: store.users[post.authorId].name, answers: post.answerIds.map((aid) => nameOf(store.users[store.answers[aid].authorId])) };
};
const sizes = (store) => ["users", "posts", "answers"].map((t) => `${t} ${Object.keys(store[t]).length}`).join("   ");

console.log("1. One nested response and its normalized form");
const nested = feedResponse();
const authorObjects = nested.flatMap((p) => [p.author, ...p.answers.map((a) => a.author)]);
console.log(`   nested       ${authorObjects.length} author objects for ${new Set(authorObjects.map((u) => u.id)).size} people   Lakshmi copied ${authorObjects.filter((u) => u.id === "u7").length} times`);
const store = createStore();
const normalized = normalizeFeed(feedResponse());
receive(store, normalized, "merge");
store.lists["feed:turmeric"] = normalized.ids;
store.lists.saved = ["p2", "p3"];
console.log(`   normalized   ${sizes(store)}   feed ${store.lists["feed:turmeric"].join(" ")}`);

console.log("\n2. Lakshmi becomes a verified agronomist");
nested[0].answers[0].author.verified = true;
const nestedBadges = nested.flatMap((p) => p.answers).filter((a) => a.author.id === "u7" && a.author.verified).length;
console.log(`   nested       answers by Lakshmi showing the badge: ${nestedBadges} of 3`);
store.users.u7 = { ...store.users.u7, verified: true };
const storeBadges = Object.values(store.answers).filter((a) => a.authorId === "u7" && store.users[a.authorId].verified).length;
console.log(`   normalized   answers by Lakshmi showing the badge: ${storeBadges} of 3`);

console.log("\n3. A full profile arrives and then the feed refreshes");
const profile = { users: { u1: { id: "u1", name: "Ramesh", village: "Armoor", crops: ["turmeric", "maize"] } }, posts: {}, answers: {} };
for (const mode of ["replace", "merge"]) {
  const s = createStore();
  receive(s, profile, mode);
  receive(s, normalizeFeed(feedResponse()), mode);
  console.log(`   ${mode.padEnd(12)} Ramesh's village after the refresh: ${s.users.u1.village ?? "missing"}`);
}

console.log("\n4. A moderator deletes post p2");
const careless = structuredClone(store);
delete careless.posts.p2;
try {
  careless.lists.saved.map((id) => postView(careless, id));
} catch (error) {
  console.log(`   delete only      saved tab crashes: ${error.message}`);
}
function removePost(s, id) {
  for (const aid of s.posts[id].answerIds) delete s.answers[aid];
  delete s.posts[id];
  for (const key of Object.keys(s.lists)) s.lists[key] = s.lists[key].filter((x) => x !== id);
}
removePost(store, "p2");
const saved = store.lists.saved.map((id) => postView(store, id));
console.log(`   cascade delete   saved tab shows ${saved.length} post: "${saved[0].title}" by ${saved[0].by}   answers left ${Object.keys(store.answers).length}`);

console.log("\n5. The user leaves the turmeric feed");
store.lists["feed:turmeric"] = [];
function collect(s) {
  const keepPosts = new Set(Object.values(s.lists).flat());
  const keepAnswers = new Set([...keepPosts].flatMap((id) => s.posts[id].answerIds));
  const keepUsers = new Set([...[...keepPosts].map((id) => s.posts[id].authorId), ...[...keepAnswers].map((id) => s.answers[id].authorId)]);
  for (const [table, keep] of [["posts", keepPosts], ["answers", keepAnswers], ["users", keepUsers]]) {
    for (const id of Object.keys(s[table])) if (!keep.has(id)) delete s[table][id];
  }
}
console.log(`   before collect   ${sizes(store)}`);
collect(store);
console.log(`   after collect    ${sizes(store)}`);
const view = postView(store, "p3");
console.log(`   saved post still draws: "${view.title}" by ${view.by}   answers by ${view.answers.join(" and ")}`);
```

Save the file as normalized_store.mjs and run `node normalized_store.mjs` in a terminal.

```plaintext
1. One nested response and its normalized form
   nested       7 author objects for 3 people   Lakshmi copied 3 times
   normalized   users 3   posts 3   answers 4   feed p1 p2 p3

2. Lakshmi becomes a verified agronomist
   nested       answers by Lakshmi showing the badge: 1 of 3
   normalized   answers by Lakshmi showing the badge: 3 of 3

3. A full profile arrives and then the feed refreshes
   replace      Ramesh's village after the refresh: missing
   merge        Ramesh's village after the refresh: Armoor

4. A moderator deletes post p2
   delete only      saved tab crashes: Cannot read properties of undefined (reading 'title')
   cascade delete   saved tab shows 1 post: "Drip or flood in the second month" by Ramesh   answers left 3

5. The user leaves the turmeric feed
   before collect   users 3   posts 2   answers 3
   after collect    users 2   posts 1   answers 1
   saved post still draws: "Drip or flood in the second month" by Ramesh   answers by Lakshmi (verified)
```

Here is what each part of the code does.

1. **feedResponse.** Three posts as the API sends them with authors nested inside posts and answers.
2. **normalizeFeed.** Splits the response into users and posts and answers and keeps the feed order as ids.
3. **receive.** Writes each record into the store either by replacing it or by merging it.
4. **postView.** Joins a post with its author and the authors of its answers for drawing.
5. **removePost and collect.** A cascade delete and a cleanup pass that keeps only what lists still use.

Seven author objects in the response shrink to three users. Verifying Lakshmi reaches one answer in the nested data and all three in the store. Replace loses Ramesh's village while merge keeps it. Deleting only the post crashes the saved tab with the same error the farmers saw. After the cleanup the store holds just what the saved post needs.

Try these changes yourself.

1. Add an `updatedAt` number to users and make `receive` skip older copies.
2. Add a second feed for maize that shares post p3 and check that collect keeps it.
3. Delete user u2 and decide what should happen to the answers she wrote.

---

## 7. Common Mistakes

These mistakes show up after a team has already normalized.

- Normalizing inside components instead of once on the way in.
- Replacing stored records with smaller copies from another endpoint.
- Letting a late response overwrite a newer record.
- Deleting a record but leaving its id in lists and parents.
- Keeping parent and child links in two reducers that drift apart.
- Never removing records so memory grows for the whole session.
- Building one giant joined tree of the whole store on every render.

---

## 8. Interview Questions

These questions check whether you can run a normalized store and not just draw one.

| Question | Short Answer |
|---|---|
| What does a normalized table look like? | An entities map from id to record and an ids array for order. |
| Where should normalizing happen? | Once on the way in. Right after the response arrives. |
| How do you model one post with many answers? | Keep answer ids on the post or the post id on each answer. Update both in one reducer if you keep both. |
| Why merge instead of replace? | Endpoints send different fields. Replacing drops the fields the smaller response did not send. |
| How do you stop an old response overwriting new data? | Compare an updatedAt time or a version and skip older copies. |
| What breaks when you delete a record? | Lists and parents still hold its id. Remove the id everywhere and handle the children. |
| How does a list avoid redrawing every row? | Pass each row an id and let it select its own record. |
| When is normalizing not worth it? | For read only data shown in one place or when a query cache refetches by key. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Keep one table per kind of record with entities by id and an ids array.
- Records and lists refer to each other only by id.
- Normalize once on the way in and join by id at the screen.
- Merge partial records and never let an older copy win.
- Delete a record from every list and parent that holds its id.
- Clean out records nothing refers to so memory stays flat.

The next lesson **Derived State and Selectors** shows how to compute what a screen needs from these tables without storing it twice.
