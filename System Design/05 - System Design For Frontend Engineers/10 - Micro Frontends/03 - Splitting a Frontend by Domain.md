# Splitting a Frontend by Domain

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/splitting-a-frontend-by-domain

Once a company says yes to micro frontends the next fight is about lines. Which team owns which part of the screen? Draw the lines badly and every feature needs three teams to agree.

![A vertical split gives search and cart teams their own area end to end while a horizontal split gives a header team and a UI kit team one layer each and makes features pass through three teams](../images/splitting-a-frontend-by-domain/overview.png)

*Vertical slices keep a feature inside one team.*

This lesson is about where to cut. We compare vertical and horizontal splits and route slices and page fragments. Then we find boundaries from real data and spot the lines that are wrong.

---

## 1. Understanding the Terms

These words come up every time teams argue about lines.

- **Vertical slice:** One business area owned from UI to API calls by one team.
- **Horizontal slice:** One technical layer such as the header or the UI kit.
- **Bounded context:** An area where words mean one thing and one team decides.
- **Fragment:** A piece of one page that another team builds and ships.
- **Shell:** The host app that loads slices and owns shared chrome.
- **Co change:** Two folders that keep showing up in the same commits.

> 💡 **Think of It Like This**
> 
> Picture a Diwali mela. Each stall fries and sells and packs its own dish. A mela committee runs the gate and the lights and the mic.
> 
> Now imagine one team that only fries and another that only bills. Every plate of jalebi crosses two teams.
> 
> **Give each stall its whole dish. Let one committee run the shared ground.**

---

## 2. Vertical Beats Horizontal

A user feature almost always cuts through every layer.

Gift wrap in the cart needs a button and some state and an API call. In a vertical split the cart team does all three. In a horizontal split three teams each do one part. That means three backlogs for one small feature.

| Question | Vertical by domain | Horizontal by layer |
|---|---|---|
| Who ships a feature? | One team | Two or three teams |
| Who gets paged? | The domain owner | Nobody is sure |
| What do teams learn? | The business deeply | One tool deeply |
| Where does it fit? | Product areas | Shared kit and shell only |

Horizontal teams still have a place. A design system team and a shell team serve the vertical teams and never own features.

---

## 3. Bounded Contexts in Plain Words

Domain driven design gives us a useful test for a good slice.

Take the word *product*. In search it means a title and a price and a thumbnail. In checkout it means a SKU and a tax rate and stock. Each meaning lives in its own bounded context and each context is a natural slice.

---

## 4. Split by Route or Within a Page

Most splits start with whole pages and only later add fragments.

![The shell owns the header and footer and nav and loads search and product and cart routes owned by their teams while the product page hosts a recommendations widget built by the search team](../images/splitting-a-frontend-by-domain/routes.png)

*Routes give each team a page and fragments share one page.*

- **Route split.** Each team owns whole URLs like /search or /cart. Simple to debug.
- **Fragment split.** The search team builds a recommendations widget for the product page. It adds props and events between teams.
- **Shared chrome.** Header and footer and nav belong to a platform or shell team. Slices ask for changes and never patch them directly.

> **Golden Rule**
> 
> Golden Rule: Start with routes. Add a fragment only when one team truly owns a widget that lives on another team's page.

---

## 5. Finding the Boundaries

Do not draw lines from an org chart alone. Use three sources together.

![Event storming and a user journey map and git co change counts all feed candidate slices which are checked against team size and backend services before contracts are written](../images/splitting-a-frontend-by-domain/finding.png)

*Three inputs give candidate slices and checks come next.*

Event storming puts domain events like *item added to cart* on sticky notes and clusters hint at contexts. A journey map walks from browse to pay and marks where ownership changes hands. Git history shows which folders really change together. Aim for five to nine engineers per slice. Backend services are a good hint but ten tiny services do not need ten frontend slices.

---

## 6. Signs a Boundary Is Wrong

A bad line shows up within a few sprints.

![Signs of a wrong line are two teams changing together most weeks and chatty events and shared state everywhere and one slice that is far too big](../images/splitting-a-frontend-by-domain/wrong.png)

*These patterns mean the line should move.*

Merge the two chatty slices or move a folder to the team that changes it most. Moving a line is cheaper than living with a bad one.

---

## 7. Contracts at the Boundary

Every line needs a written agreement about what crosses it.

| Contract | Example | Owner |
|---|---|---|
| URL | `/product/:id` and query params | Route owning team |
| Event | `cart:item-added` with id and qty | Team that emits it |
| Props | `productId` passed to a widget | Fragment owning team |

Keep contracts small and versioned. Inside its line a slice may change anything.

---

## 8. A Real Story: The Toy Store That Redrew Its Lines

Sawantwadi in Konkan Maharashtra is famous for painted wooden toys. A local startup sells them online across India.

Founder Ketki Parab had split her frontend by layer. One team owned the header and one the UI kit and one the pages. Developer Ojas Kerkar noticed that even gift wrap needed three teams to sign off.

> 💡 **Step by Step**
> 
> - Lead Rasika Gawde ran an event storming session with all three teams.
> - Ojas pulled git history and counted which folders changed together.
> - Five slices appeared: search and product and cart and checkout and account.
> - A two person platform team took the header and footer and the UI kit.
> - Each slice wrote down its URLs and events before any code moved.

![The toy store moved from a layer split where gift wrap touched three teams to a domain split where only the cart team touched it and only two of twenty three commits crossed a line](../images/splitting-a-frontend-by-domain/story.png)

*The domain split kept almost every change inside one team.*

Rasika now reviews the co change report every week.

---

## 9. Finding Slices from Git History in Node

This script holds past commits with the folders each one touched. It groups folders that changed together at least twice and counts crossing commits under both splits. Node.js 18 is enough with no packages.

```js
const commits = [
  ["search/ui", "search/state", "search/api"],
  ["search/ui", "search/state"],
  ["search/state", "search/api"],
  ["search/ui", "search/api"],
  ["product/ui", "product/state"],
  ["product/ui", "product/api"],
  ["product/ui", "product/state", "product/api"],
  ["product/state", "product/api"],
  ["cart/ui", "cart/state"],
  ["cart/ui", "cart/state", "cart/api"],
  ["cart/state", "cart/api"],
  ["cart/state", "checkout/state"],
  ["checkout/ui", "checkout/state", "checkout/api"],
  ["checkout/ui", "checkout/api"],
  ["checkout/state", "checkout/api"],
  ["account/ui", "account/state"],
  ["account/ui", "account/api"],
  ["account/state", "account/api"],
  ["account/ui", "account/state", "account/api"],
  ["search/ui"],
  ["product/ui", "search/ui"],
  ["account/ui"],
  ["cart/ui"],
];

const THRESHOLD = 2;

const folders = [...new Set(commits.flat())].sort();
const pairCount = new Map();
for (const files of commits) {
  const list = [...new Set(files)].sort();
  for (let i = 0; i < list.length; i++) {
    for (let j = i + 1; j < list.length; j++) {
      const key = `${list[i]}|${list[j]}`;
      pairCount.set(key, (pairCount.get(key) || 0) + 1);
    }
  }
}

const parent = Object.fromEntries(folders.map((f) => [f, f]));
const find = (f) => (parent[f] === f ? f : (parent[f] = find(parent[f])));
const strong = [...pairCount].filter(([, n]) => n >= THRESHOLD).sort();
for (const [key] of strong) {
  const [a, b] = key.split("|");
  const ra = find(a);
  const rb = find(b);
  if (ra !== rb) parent[ra > rb ? ra : rb] = ra > rb ? rb : ra;
}

const groups = new Map();
for (const f of folders) {
  const root = find(f);
  if (!groups.has(root)) groups.set(root, []);
  groups.get(root).push(f);
}

const domainSlice = {};
const slices = [...groups.values()].map((members) => {
  const name = members[0].split("/")[0];
  for (const m of members) domainSlice[m] = name;
  return { name, members };
});

const layerSlice = Object.fromEntries(folders.map((f) => [f, f.split("/")[1]]));

const crossing = (sliceOf) =>
  commits.filter((files) => new Set(files.map((f) => sliceOf[f])).size > 1).length;

console.log(`Commits read: ${commits.length}`);
console.log(`Folders seen: ${folders.length}`);
console.log(`Pairs changed together ${THRESHOLD} or more times: ${strong.length}`);
console.log("");
console.log("Strongest pairs");
const top = [...pairCount].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, 5);
for (const [key, n] of top) console.log(`  ${key.replace("|", " + ").padEnd(32)} ${n}`);
console.log("");
console.log("Proposed slices by domain");
for (const s of slices) console.log(`  ${s.name.padEnd(9)} ${s.members.join(", ")}`);
console.log("");
console.log("Commits that cross a slice boundary");
const v = crossing(domainSlice);
const h = crossing(layerSlice);
console.log(`  Vertical split by domain   ${String(v).padStart(2)} of ${commits.length}`);
console.log(`  Horizontal split by layer  ${String(h).padStart(2)} of ${commits.length}`);
console.log("");
const weak = [...pairCount]
  .filter(([key]) => {
    const [a, b] = key.split("|");
    return domainSlice[a] !== domainSlice[b];
  })
  .map(([key, n]) => `${key.replace("|", " + ")} changed together ${n} time${n === 1 ? "" : "s"}`);
console.log("Cross slice pairs to watch");
for (const w of weak) console.log(`  ${w}`);
```

Save it as slices.mjs and run `node slices.mjs` to see this output.

```plaintext
Commits read: 23
Folders seen: 15
Pairs changed together 2 or more times: 13

Strongest pairs
  account/api + account/state      2
  account/api + account/ui         2
  account/state + account/ui       2
  cart/api + cart/state            2
  cart/state + cart/ui             2

Proposed slices by domain
  account   account/api, account/state, account/ui
  cart      cart/api, cart/state, cart/ui
  checkout  checkout/api, checkout/state, checkout/ui
  product   product/api, product/state, product/ui
  search    search/api, search/state, search/ui

Commits that cross a slice boundary
  Vertical split by domain    2 of 23
  Horizontal split by layer  18 of 23

Cross slice pairs to watch
  cart/state + checkout/state changed together 1 time
  product/ui + search/ui changed together 1 time
```

Only 2 of 23 commits cross a line under the domain split against 18 under the layer split. Those two weak pairs mark where contracts are needed.

---

## 10. Common Mistakes

These turn a clean split into a slow one.

- **Splitting by layer.** Header and kit teams end up blocking every feature.
- **Copying the org chart.** Reporting lines are not domain lines.
- **One slice per backend service.** Tiny slices create chatty screens.
- **No owner for shared chrome.** Every team patches the header its own way.

---

## 11. Interview Questions

These come up when an interviewer asks how you would divide a large frontend.

| Question | Short Answer |
|---|---|
| Vertical or horizontal split? | Vertical by domain so one team ships a feature. |
| What is a bounded context? | An area where terms mean one thing and one team owns it. |
| Route split or fragments? | Start with routes and add fragments only when needed. |
| Who owns the header? | A platform or shell team that serves every slice. |
| How do you find boundaries? | Event storming and journey maps and git co change. |
| How do you know a line is wrong? | Teams change together often and share state everywhere. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Split vertically by domain so a feature stays in one team.
- Bounded contexts mark where words and owners change.
- Start with route slices and add fragments with care.
- Find lines with event storming and journey maps and git history.
- Use backend services as a hint and not a template.
- Write URL and event and props contracts at every edge.

The next lesson **Build Time Integration** shows one way to bring these slices back together into one app.
