# Fragments and Colocated Queries

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/fragments-and-colocated-queries

In a React app the data for one screen usually arrives through one GraphQL query. The components that draw it live in many different files. When the query sits far from those components nobody can tell which field belongs to which part of the screen. Unused fields stay for years and a needed field gets deleted by accident. **Fragments** and **colocated queries** solve that problem. Every component declares the exact fields it reads in its own file and the page query is built by joining those small declarations.

![ProductHeader and NotesPanel and PerfumerCard and ReviewList each ask for their own fields. All four feed the ProductPage query which spreads every fragment. It goes out as one request and each component reads its own fields](../images/fragments-and-colocated-queries/overview.png)

*Each component writes its own fragment. The page sends them all in one request.*

This lesson explains what a fragment is and how fragments follow the component tree. It covers data masking and how Apollo Client and Relay support colocation. An attar house in Kannauj ships a gift badge that says undefined days and then loses its review avatars after a small redesign. The demo replays both bugs and fixes them with colocated fragments.

---

## 1. Understanding Fragments and Colocation

These words come up whenever teams organise GraphQL data across a component tree.

- **Fragment:** A reusable group of fields with a name and a type. It is written as `fragment Name on Type { ... }`.
- **Type condition:** The `on Type` part. It tells the server which type the fields belong to.
- **Fragment spread:** Writing `...Name` inside a query or another fragment. It pulls in that fragment's fields.
- **Colocation:** Keeping a component's data needs in the same file as the component that uses them.
- **Root query:** The one query a page or route sends to the server. In a colocated design it is mostly a list of spreads.
- **Data masking:** A rule that hides every field a component did not request even when the reply holds more.
- **Fragment reference:** The opaque value a parent passes to a child when masking is on. The child turns it into data with its own fragment.

> 💡 **Think of It Like This**
> 
> Think about the book and stationery list a school sends home before the new session. In many schools a clerk typed it years ago and the office reprints it every April. A new computer subject starts and its notebook never makes it onto the list. The art teacher stopped using wax crayons long ago yet parents still buy them because nobody dares to strike a line.
> 
> A better school asks each subject teacher to write her own short section. The office staples the sections together and the parent still buys everything in one trip to the shop. The shopkeeper packs each subject in its own labelled packet. If the maths teacher had been borrowing the compass from the art packet she finds out on the first day and adds a compass to her own section. When the art teacher drops an item she edits only her section and no other class loses anything.
> 
> **Each teacher's section is a fragment written next to the component that uses it. Stapling the sections together is building the root query from spreads. One trip to the shop is one request. The labelled packets are data masking. Striking an item from your own section is deleting a field from your own fragment without breaking another component.**

---

## 2. The Trouble With One Big Page Query

Most teams start with one query per page written in the page file. It works well on day one. The trouble shows up months later after many people have touched it.

```js
const PRODUCT_PAGE = gql`
  query ProductPage($id: ID!) {
    product(id: $id) {
      id
      name
      pricePaise
      notes { top heart base }
      ingredientsStory
      perfumer { id name photoUrl yearsOfPractice bio }
      reviews { id rating text replyText }
    }
  }
`;
```

The page passes slices of this reply down as props to five components. Only the page file knows what was fetched. Only each component knows what it reads. Put the two side by side and the gaps appear.

![dispatchDays was never added yet ShipsBadge reads it. ingredientsStory is fetched and nobody reads it. The perfumer photoUrl was fetched for PerfumerCard and ReviewList quietly reads it too](../images/fragments-and-colocated-queries/who-reads.png)

*The query and the components drift apart one small change at a time.*

Three separate problems hide in that grid.

- **Under fetching:** ShipsBadge reads `dispatchDays` but nobody added it to the query in the page file. The badge renders the word undefined.
- **Over fetching:** `ingredientsStory` belonged to a tab that was removed long ago. Every visitor still downloads it.
- **Hidden coupling:** ReviewList reads the perfumer photo that was fetched for PerfumerCard. Remove the field for one component and the other one breaks.

GraphQL promises that a screen gets exactly the fields it needs. A page query written by hand slowly breaks that promise because no single person can see every reader of every field.

---

## 3. What a Fragment Is

A fragment is part of the GraphQL language itself and not a feature of one client library. It gives a set of fields on a type a name so the set can be reused.

```js
const PERFUMER_CARD = gql`
  fragment PerfumerCard_perfumer on Perfumer {
    id
    name
    yearsOfPractice
  }
`;

const PRODUCT_PAGE = gql`
  query ProductPage($id: ID!) {
    product(id: $id) {
      id
      perfumer {
        ...PerfumerCard_perfumer
      }
    }
  }
  ${PERFUMER_CARD}
`;
```

The server treats a spread as if its fields were written in place. When two spreads request the same field on the same object the reply holds it once. The full text of every fragment still travels with the query unless you use persisted queries. So fragments organise the code and do not shrink the request on their own.

| Rule | What It Means |
|---|---|
| Type condition | A fragment on Perfumer can only be spread where the object could be a Perfumer |
| Every fragment is used | The server rejects a document that defines a fragment nobody spreads |
| No cycles | A fragment cannot spread itself directly or through other fragments |
| Fields merge | The same field from two spreads appears once in the reply |
| Inline fragments | `... on Video { duration }` picks fields for one member of a union or interface without a name |

---

## 4. Colocating Fragments With Components

Colocation means each component owns its fragment and keeps it beside its JSX. A parent never lists what its children read. It spreads their fragments instead.

```js
export function ProductHeader({ product }) {
  return (
    <header>
      <h1>{product.name}</h1>
      <Price paise={product.pricePaise} />
      <ShipsBadge product={product} />
    </header>
  );
}

ProductHeader.fragments = {
  product: gql`
    fragment ProductHeader_product on Product {
      id
      name
      pricePaise
      ...ShipsBadge_product
    }
    ${ShipsBadge.fragments.product}
  `,
};
```

The page query now holds almost no fields of its own. It spreads the fragments of its direct children and each of those brings its own children along.

```js
const PRODUCT_PAGE = gql`
  query ProductPage($id: ID!) {
    product(id: $id) {
      id
      ...ProductHeader_product
      ...NotesPanel_product
      perfumer { ...PerfumerCard_perfumer }
      ...ReviewList_product
    }
  }
  ${ProductHeader.fragments.product}
  ${NotesPanel.fragments.product}
  ${PerfumerCard.fragments.perfumer}
  ${ReviewList.fragments.product}
`;
```

![The ProductPage query holds only the id and spreads four fragments. ProductHeader_product spreads ShipsBadge_product and ReviewList_product spreads ReviewItem_review](../images/fragments-and-colocated-queries/tree.png)

*The fragment tree has the same shape as the component tree.*

Adding a badge inside ProductHeader now means editing two files that sit side by side. The page file never changes. Deleting a component deletes its fragment too.

- **Apollo Client**: Fragments are plain gql documents and each parent interpolates its children's fragments. The useFragment hook reads one fragment's data straight from the cache. Recent versions offer data masking as an opt in setting.
- **Relay**: A compiler reads every graphql tag at build time and generates a type for each fragment. Fragments are found by name so no interpolation is needed. Masking is on by default and a parent passes only fragment references.

Relay's compiler expects every fragment name to start with the name of its file. The usual form is `ComponentName_propName` such as `PerfumerCard_perfumer`. Many Apollo teams copy the habit so a fragment name always points to its file.

---

## 5. Data Masking

Colocation alone does not stop a component from reading a field it never requested. The reply is one merged object so ReviewList can still reach the photo that PerfumerCard wanted. Masking closes that gap.

![Without masking ReviewList reads the photo PerfumerCard requested and breaks when PerfumerCard changes. With masking it sees only its own fields and the gap shows on day one](../images/fragments-and-colocated-queries/masking.png)

*Masking turns a future break into a bug you see today.*

In Relay a ReviewList that renders ReviewItem never sees the rating or the text of a review. It holds a fragment reference and passes it down. ReviewItem calls useFragment with its own fragment and gets exactly those fields. Each fragment component also subscribes to its own fields. So a change to one review re-renders that one ReviewItem and not the whole page.

Masking can also live in the type system. The client preset of GraphQL Code Generator produces fragment types that hide child data from the parent. TypeScript then fails the build when a component reaches into data owned by another component.

> **Golden Rule**
> 
> A component reads only what its own fragment requests. If it needs a field it adds that field to its own fragment even when another fragment already fetches it.

---

## 6. A Real Story: The Attar Page That Said Undefined Days

Kannauj in Uttar Pradesh has made attar for centuries in copper stills. One of its best known scents is mitti attar which smells like the first rain on dry earth.

A family attar house there sells to buyers across India through its own web store. Tabassum Naqvi runs the online side and the store is a React app on Apollo Client. The product page query had grown by hand over three years.

Before Diwali the team added a badge that told gift buyers when a bottle would ship. A developer built ShipsBadge and placed it inside the header. On launch day every product said ships in undefined days. Nobody had added the new field to the page query in another folder.

Two weeks later a redesign removed the perfumer photo from PerfumerCard. A developer tidied the query by deleting photoUrl. The next morning every shop reply under every review had lost its avatar. ReviewList had been reading that photo all along.

Frontend developer Prateek Dixit was asked to stop these surprises. He also found a long ingredients story from a tab removed a year earlier. The reply was about eight times bigger than the page needed.

> 💡 **Step by Step**
> 
> - He wrote a fragment for every component in the same file and named it after the component and its prop.
> - ProductHeader spread the ShipsBadge fragment so the badge got its field wherever the header went.
> - The page query shrank to the product id and four spreads.
> - He turned on data masking in Apollo Client and moved each child to the useFragment hook. ReviewList now had to request photoUrl in its own fragment.
> - GraphQL Code Generator produced a type for every fragment. The build failed whenever a component read a field outside its fragment.
> - Code review got one new rule. A pull request that changes what a component shows also changes that component's fragment.

![Before the change a hand written page query gave an undefined badge and broken avatars and a 3,256 byte reply. After it a fragment sits beside every component and masking makes each one ask for itself. The reply is 392 bytes](../images/fragments-and-colocated-queries/story.png)

*Same page. Each component now owns its own data needs.*

Over the next season the team added a gift wrap note inside the header and a verified buyer tag inside each review. Neither change touched the page query.

---

## 7. Colocated Fragments in JavaScript

This demo runs a tiny GraphQL executor and a product page in plain JavaScript. Each component has a fragment and a render function. The script records every field each component actually reads.

The code needs Node.js 18 or newer and uses no packages.

```js
const field = (name, ...selection) => ({ field: name, selection });
const spread = (fragment) => ({ spread: fragment });
const fragment = (name, on, ...selection) => ({ name, on, selection });

const SERVER_PRODUCT = {
  id: "p9",
  name: "Mitti attar",
  pricePaise: 95000,
  dispatchDays: 2,
  notes: { top: "First rain", heart: "Baked clay", base: "Sandalwood" },
  ingredientsStory: "Clay from dry ponds is baked and distilled into sandalwood oil in copper pots. ".repeat(30),
  perfumer: { id: "u3", name: "Zaheer Ahmad", photoUrl: "/img/u3.webp", yearsOfPractice: 31, bio: "Fourth generation distiller in Kannauj. ".repeat(12) },
  reviews: [
    { id: "r1", rating: 5, text: "Lasts all day", replyText: "Thank you" },
    { id: "r2", rating: 4, text: "Soft and earthy", replyText: "Glad you liked it" },
  ],
};

function deepMerge(target, source) {
  for (const [key, value] of Object.entries(source)) {
    if (value && typeof value === "object" && target[key] && typeof target[key] === "object") deepMerge(target[key], value);
    else target[key] = value;
  }
  return target;
}

function execute(selection, value) {
  if (value == null) return value;
  if (Array.isArray(value)) return value.map((v) => execute(selection, v));
  const out = {};
  for (const entry of selection) {
    if (typeof entry === "string") out[entry] = value[entry];
    else if (entry.spread) deepMerge(out, execute(entry.spread.selection, value));
    else deepMerge(out, { [entry.field]: execute(entry.selection, value[entry.field]) });
  }
  return out;
}

const REF = Symbol("fragmentRef");

function mask(selection, value) {
  if (value == null) return value;
  if (Array.isArray(value)) return value.map((v) => mask(selection, v));
  const out = {};
  for (const entry of selection) {
    if (typeof entry === "string") out[entry] = value[entry];
    else if (entry.field) out[entry.field] = mask(entry.selection, value[entry.field]);
    else out[REF] = value[REF] ?? value;
  }
  return out;
}

function leafPaths(selection, prefix = "product", out = new Set()) {
  for (const entry of selection) {
    if (typeof entry === "string") out.add(`${prefix}.${entry}`);
    else if (entry.spread) leafPaths(entry.spread.selection, prefix, out);
    else leafPaths(entry.selection, `${prefix}.${entry.field}`, out);
  }
  return out;
}

function track(value, path, seen) {
  if (!value || typeof value !== "object") return value;
  return new Proxy(value, {
    get(target, key) {
      const isIndex = Array.isArray(target) && /^\d+$/.test(String(key));
      if (typeof key === "symbol" || (Array.isArray(target) && !isIndex)) return target[key];
      const next = isIndex ? path : `${path}.${key}`;
      const v = target[key];
      if (v === null || typeof v !== "object") seen.add(next);
      return track(v, next, seen);
    },
  });
}

function printSelection(selection, indent) {
  return selection
    .map((e) => {
      if (typeof e === "string") return `${indent}${e}`;
      if (e.spread) return `${indent}...${e.spread.name}`;
      return `${indent}${e.field} {\n${printSelection(e.selection, `${indent}  `)}\n${indent}}`;
    })
    .join("\n");
}

function fragmentNames(selection, found = []) {
  for (const e of selection) {
    if (e.spread && !found.includes(e.spread.name)) {
      found.push(e.spread.name);
      fragmentNames(e.spread.selection, found);
    } else if (e.field) fragmentNames(e.selection, found);
  }
  return found;
}

const rupees = (paise) => `₹${(paise / 100).toLocaleString("en-IN")}`;
const bytes = (data) => Buffer.byteLength(JSON.stringify(data)).toLocaleString("en-IN");

const ShipsBadge = {
  fragment: fragment("ShipsBadge_product", "Product", "id", "dispatchDays"),
  render: (p) => `Ships in ${p.dispatchDays} days`,
};
const ProductHeader = {
  fragment: fragment("ProductHeader_product", "Product", "id", "name", "pricePaise", spread(ShipsBadge.fragment)),
  render: (p) => `${p.name} ${rupees(p.pricePaise)}`,
};
const NotesPanel = {
  fragment: fragment("NotesPanel_product", "Product", field("notes", "top", "heart", "base")),
  render: (p) => `${p.notes.top} then ${p.notes.heart} then ${p.notes.base}`,
};
const PerfumerCard = {
  fragment: fragment("PerfumerCard_perfumer", "Perfumer", "id", "name", "yearsOfPractice"),
  render: (u) => `${u.name} with ${u.yearsOfPractice} years at the still`,
};
const ReviewItem = {
  fragment: fragment("ReviewItem_review", "Review", "rating", "text", "replyText"),
  render: (r) => `${r.rating} stars "${r.text}" reply "${r.replyText}"`,
};
const reviewListFragment = (perfumerFields) =>
  fragment("ReviewList_product", "Product", field("perfumer", ...perfumerFields), field("reviews", "id", spread(ReviewItem.fragment)));
const ReviewList = {
  fragment: reviewListFragment(["id", "photoUrl"]),
  render: (p, view) => `${p.reviews.length} reviews. ${ReviewItem.render(view(ReviewItem, p.reviews[0]))} avatar ${p.perfumer.photoUrl ?? "MISSING"}`,
};

const TREE = [
  ["ProductHeader", ProductHeader, (p) => p],
  ["ShipsBadge", ShipsBadge, (p) => p],
  ["NotesPanel", NotesPanel, (p) => p],
  ["PerfumerCard", PerfumerCard, (p) => p.perfumer],
  ["ReviewList", ReviewList, (p) => p],
];

function renderPage(reply, { masked = false, only = null, components = {} } = {}) {
  const view = (c, data) => (masked ? mask(c.fragment.selection, data?.[REF] ?? data) : data);
  return TREE.filter(([name]) => !only || only.includes(name)).map(([name, base, pick]) => {
    const c = components[name] ?? base;
    return [name, c.render(view(c, pick(reply)), view)];
  });
}

function report(title, query, options = {}) {
  if (title) console.log(title);
  const reply = execute(query, SERVER_PRODUCT);
  const seen = new Set();
  const lines = renderPage(track(reply, "product", seen), options);
  const asked = [...leafPaths(query)].filter((p) => !p.endsWith(".id"));
  const unread = asked.filter((p) => !seen.has(p));
  const missing = [...seen].filter((p) => !asked.includes(p));
  if (!options.only) {
    console.log(`   fields asked      ${asked.length} plus ids for the cache`);
    console.log(`   never read        ${unread.length ? unread.join("  ") : "none"}`);
    console.log(`   read but missing  ${missing.length ? missing.join("  ") : "none"}`);
    console.log(`   reply size        ${bytes(reply)} bytes`);
  }
  for (const [name, text] of lines) console.log(`   ${name.padEnd(17)} ${text}`);
  console.log("");
}

const OLD_QUERY = [
  "id", "name", "pricePaise",
  field("notes", "top", "heart", "base"),
  "ingredientsStory",
  field("perfumer", "id", "name", "photoUrl", "yearsOfPractice", "bio"),
  field("reviews", "id", "rating", "text", "replyText"),
];
report("1. One page query written by hand", OLD_QUERY);

const withoutPhoto = OLD_QUERY.map((e) => (e.field === "perfumer" ? field("perfumer", "id", "name", "yearsOfPractice", "bio") : e));
report("2. photoUrl removed from the page query after the PerfumerCard redesign", withoutPhoto, { only: ["PerfumerCard", "ReviewList"] });

const PAGE_QUERY = ["id", spread(ProductHeader.fragment), spread(NotesPanel.fragment), field("perfumer", spread(PerfumerCard.fragment)), spread(ReviewList.fragment)];
console.log("3. Page query built from fragments");
console.log(printSelection(PAGE_QUERY, "     "));
console.log(`   fragments sent    ${fragmentNames(PAGE_QUERY).join("  ")}`);
report("", PAGE_QUERY);

console.log("4. ReviewList forgets photoUrl while PerfumerCard still asks for it");
const lazyList = { ...ReviewList, fragment: reviewListFragment(["id"]) };
const oldCard = { ...PerfumerCard, fragment: fragment("PerfumerCard_perfumer", "Perfumer", "id", "name", "photoUrl", "yearsOfPractice") };
const pageWith = (card, list) => ["id", spread(ProductHeader.fragment), spread(NotesPanel.fragment), field("perfumer", spread(card.fragment)), spread(list.fragment)];
const avatar = (query, masked) => renderPage(execute(query, SERVER_PRODUCT), { masked, only: ["ReviewList"], components: { ReviewList: lazyList } })[0][1].replace(/.* avatar /, "avatar ");
console.log(`   without masking   ${avatar(pageWith(oldCard, lazyList), false).padEnd(26)} works by luck`);
console.log(`   with masking      ${avatar(pageWith(oldCard, lazyList), true).padEnd(26)} caught on day one`);
console.log(`   PerfumerCard drops photoUrl`);
console.log(`   without masking   ${avatar(pageWith(PerfumerCard, lazyList), false).padEnd(26)} breaks in production`);
```

Save the file as fragments.mjs and run `node fragments.mjs` in a terminal.

```plaintext
1. One page query written by hand
   fields asked      13 plus ids for the cache
   never read        product.ingredientsStory  product.perfumer.bio
   read but missing  product.dispatchDays
   reply size        3,256 bytes
   ProductHeader     Mitti attar ₹950
   ShipsBadge        Ships in undefined days
   NotesPanel        First rain then Baked clay then Sandalwood
   PerfumerCard      Zaheer Ahmad with 31 years at the still
   ReviewList        2 reviews. 5 stars "Lasts all day" reply "Thank you" avatar /img/u3.webp

2. photoUrl removed from the page query after the PerfumerCard redesign
   PerfumerCard      Zaheer Ahmad with 31 years at the still
   ReviewList        2 reviews. 5 stars "Lasts all day" reply "Thank you" avatar MISSING

3. Page query built from fragments
     id
     ...ProductHeader_product
     ...NotesPanel_product
     perfumer {
       ...PerfumerCard_perfumer
     }
     ...ReviewList_product
   fragments sent    ProductHeader_product  ShipsBadge_product  NotesPanel_product  PerfumerCard_perfumer  ReviewList_product  ReviewItem_review
   fields asked      12 plus ids for the cache
   never read        none
   read but missing  none
   reply size        392 bytes
   ProductHeader     Mitti attar ₹950
   ShipsBadge        Ships in 2 days
   NotesPanel        First rain then Baked clay then Sandalwood
   PerfumerCard      Zaheer Ahmad with 31 years at the still
   ReviewList        2 reviews. 5 stars "Lasts all day" reply "Thank you" avatar /img/u3.webp

4. ReviewList forgets photoUrl while PerfumerCard still asks for it
   without masking   avatar /img/u3.webp        works by luck
   with masking      avatar MISSING             caught on day one
   PerfumerCard drops photoUrl
   without masking   avatar MISSING             breaks in production
```

Here is what each part of the code does.

1. **execute.** Picks the requested fields out of the server object and merges spreads into their parent like a GraphQL server.
2. **mask.** Keeps only the fields a fragment lists and holds a hidden reference for each child fragment.
3. **track.** Wraps the reply in a Proxy and notes every field a component touches.
4. **The components.** Five components with a fragment and a render function each. ProductHeader and ReviewList spread the fragments of their children.
5. **report.** Prints the fields fetched but unused and the fields used but never fetched along with the reply size.

Part 1 is the old page. Two fields are fetched and never read while the badge reads a field nobody requested. In part 2 photoUrl leaves the query and ReviewList loses its avatar. Part 3 builds the query from spreads and the reply drops from 3,256 bytes to 392 with nothing missing. Part 4 shows why masking matters. Without it a ReviewList that forgot photoUrl works by luck. With it the gap shows on the first run.

Try these changes yourself.

1. Remove the ShipsBadge spread from ProductHeader and watch the badge break again in part 3.
2. Add bio to the PerfumerCard fragment and see the reply grow while the never read line catches it.

---

## 8. Common Mistakes

These mistakes undo most of the benefit of fragments.

- One shared fragment such as ProductFields reused by every screen. It collects every field over time and brings back over fetching.
- A parent reading data meant for a child because it happens to be in the reply.
- Copying child fields into the parent query instead of spreading the child fragment.
- Leaving id out of fragments so a normalized cache cannot give the object its own entry.
- Spreading fragments on a union or interface in Apollo Client without giving InMemoryCache its possibleTypes map.
- Expecting fragments alone to shrink the reply. It only gets smaller when unused fields leave the fragments.

---

## 9. Interview Questions

These questions check whether fragments and colocation are clear.

| Question | Short Answer |
|---|---|
| What is a GraphQL fragment? | A named group of fields for a type that you spread into queries or other fragments. |
| What does colocation mean? | Each component declares its data needs as a fragment in its own file. |
| What does the page query look like with colocation? | A short list of spreads for its direct children plus the ids it needs. |
| Do fragments reduce what is sent to the server? | No. The full fragment text travels with the query unless you use persisted queries. |
| What is data masking? | Each component sees only the data it requested even though the reply holds more. |
| How does masking prevent breakages? | No component can depend on a field that another component requested. Removing a field from one fragment cannot break a stranger. |
| Why avoid one shared fragment per type? | It grows with every screen that uses it and brings back over fetching. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A fragment gives a group of fields a name and a type.
- Colocation keeps each fragment in the file of the component that reads it.
- Parents spread child fragments and the page query becomes a list of spreads.
- The fragment tree mirrors the component tree.
- Data masking lets a component see only its own fields.
- Fragments organise code and do not shrink the request by themselves.

The next lesson **Backend for Frontend** looks at a small server layer that shapes API responses for one client.
