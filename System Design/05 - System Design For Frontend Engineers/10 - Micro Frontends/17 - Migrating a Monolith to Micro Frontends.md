# Migrating a Monolith to Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/migrating-a-monolith-to-micro-frontends

Most teams that want micro frontends already run a big frontend that earns money every day. It cannot go dark for a year. So the question is how to move it while users keep shopping.

![Modularise first then extract the shell then move a low risk route then high value domains behind flags and stop when the rest is stable](../images/migrating-a-monolith-to-micro-frontends/overview.png)

*The migration moves in small steps and can stop at any step.*

This lesson is the step by step plan. It covers strangling the old app and running both side by side. Then flags and parity and progress and team ownership.

---

## 1. Understanding the Terms

These words show up in every migration plan.

- **Big bang rewrite:** Freezing the old app and rebuilding everything before one huge launch day.
- **Strangler fig pattern:** New code grows around the old app and takes over one route at a time.
- **Edge router:** A rule layer at the CDN or reverse proxy that picks a backend for each URL prefix.
- **Route flag:** A switch that sends a share of users for one route to the new app or the monolith.

> 💡 **Think of It Like This**
> 
> Think of a busy railway station in Gwalior being rebuilt.
> 
> The railways never shut the station. They build one new platform while trains use the old ones. Passengers walk the same foot bridge. When the new platform works the next old one closes for work.
> 
> **Each platform is a route and the foot bridge is the shared shell. Trains never stop running.**

---

## 2. Why Never a Big Bang Rewrite

A full rewrite looks clean on a whiteboard and fails in real life.

- **Two products for months:** Old bugs still need fixing while the new app is half built.
- **Moving target:** New features keep coming and the rewrite never catches up.
- **One risky launch:** Every problem lands on users on the same day.

Small moves ship value every few weeks and each one can be undone.

---

## 3. The Strangler Fig Pattern

A strangler fig grows around an old tree until the tree is not needed.

![Each URL prefix at the edge maps to a new app or to the old monolith which is also the default target](../images/migrating-a-monolith-to-micro-frontends/strangler.png)

*The edge decides per prefix and the monolith catches the rest.*

Each moved prefix points to a new app and everything else falls through to the monolith. The new part grows route by route. It is the routing idea from **Server Side Composition** used for a new goal.

---

## 4. The Steps in Order

Each step makes the next one safer.

| Step | What happens |
|---|---|
| Step 0: modularise inside | Draw domain boundaries and add lint rules against cross domain imports and name an owner per folder |
| Step 1: extract shared pieces | Pull auth and design tokens and the event bus into a shell while the monolith still renders most pages |
| Step 2: move a low risk route | Pick help or account settings because they are well bounded and then measure |
| Step 3: move high value domains | Move search and product and checkout once the path is proven |

Step 0 turns **Splitting the Frontend by Domain** into folders before it becomes separate apps.

---

## 5. Running Old and New Side by Side

Users should never see a seam between the two worlds.

![The edge checks the path and sends it to the new app or the monolith and both share the session cookie and design tokens](../images/migrating-a-monolith-to-micro-frontends/sidebyside.png)

*Both sides read the same session and the same tokens.*

Routing at the CDN or reverse proxy keeps both apps apart. The other setup mounts the monolith as one big micro frontend inside the new **App Shell**. Either way the session cookie sits on one domain as in **Shared Authentication Across Micro Frontends**. Both sides load the same token file.

> **Golden Rule**
> 
> Golden Rule: A user who moves between an old page and a new page must stay signed in and see the same header and the same colours.

---

## 6. Flags and Quick Rollback

A moved route is not done until it holds up under real traffic.

![A flag sends five percent of users to the new account app and either raises the share or flips back to the monolith](../images/migrating-a-monolith-to-micro-frontends/rollout.png)

*Grow the share slowly and keep the way back open.*

Keep the old route code in the monolith until the new route has run at full traffic for some weeks. Then rollback is one flag change and not a deploy.

---

## 7. Data Parity, Progress and Knowing When to Stop

Moving the screen is easy. Matching what it shows is the hard part.

- **API parity:** The new app calls the same APIs or a thin layer that returns the same fields.
- **Shadow checks:** Compare old and new screens for one user before raising the flag.
- **Progress metric:** Track the share of routes migrated and the monolith bundle size each sprint.
- **When to stop:** A stable corner that rarely changes can stay in the monolith for years.

The goal was faster teams and not a monolith of zero bytes.

---

## 8. Teams Move With Their Domain

A migration is also an org chart change.

When search moves out the search team takes the repo and the pipeline and the pager. A platform group keeps the shell and edge rules. The monolith team shrinks as its people join domain teams.

---

## 9. A Real Story: The Brass Shop That Moved Slowly

Pembarthi in Telangana is known for brass sheet craft. A small shop there sells lamps and plates online.

Founder Sravanthi Gangula wanted a six month rewrite. Developer Upendra Bhukya warned that old bugs would still need fixing.

> 💡 **Step by Step**
> 
> - Lead Vennela Thallapally split the monolith into folders with lint rules and owners.
> - Upendra pulled login and tokens into a small shell in front of the old store.
> - Help pages moved first through an edge rule and errors were watched for a week.
> - Search and account moved next behind route flags.
> - A new account page lost saved addresses and Vennela flipped the flag back in two minutes.
> - After a fix the shop pages moved and order history stayed in the monolith.

![The Pembarthi shop dropped the rewrite plan and moved help first and rolled account back by flag](../images/migrating-a-monolith-to-micro-frontends/story.png)

*Small moves and a flag beat the big rewrite.*

Six of eight routes moved in four months and the old bundle shrank by more than two thirds.

---

## 10. An Edge Router Over Five Phases

This Node.js 18 script keeps an edge table of prefixes and moves routes over five phases. Each phase prints who served each request and the share migrated and the monolith size.

```js
const routeSizes = {
  "/help": 120,
  "/account": 260,
  "/search": 340,
  "/product": 520,
  "/cart": 300,
  "/checkout": 380,
  "/orders": 240,
  "/": 180,
};

const coreSize = 400;

const requests = ["/", "/search?q=brass", "/product/42", "/cart", "/checkout", "/account/address", "/help/returns", "/orders/7"];

const phases = [
  { name: "Phase 1: shell in front of the monolith", moves: {}, flags: {} },
  { name: "Phase 2: help moves first", moves: { "/help": "help-app" }, flags: {} },
  { name: "Phase 3: account and search move", moves: { "/account": "account-app", "/search": "search-app" }, flags: {} },
  { name: "Phase 4: account rolled back by flag", moves: {}, flags: { "/account": false } },
  { name: "Phase 5: shop domains move", moves: { "/product": "shop-app", "/cart": "shop-app", "/checkout": "shop-app" }, flags: { "/account": true } },
];

const edge = {};
for (const prefix of Object.keys(routeSizes)) edge[prefix] = { target: "monolith", enabled: true };

function matchPrefix(path) {
  const clean = path.split("?")[0];
  const prefixes = Object.keys(edge).filter((p) => p !== "/").sort((a, b) => b.length - a.length);
  for (const p of prefixes) if (clean === p || clean.startsWith(p + "/")) return p;
  return "/";
}

function serve(path) {
  const rule = edge[matchPrefix(path)];
  return rule.target !== "monolith" && rule.enabled ? rule.target : "monolith";
}

function stats() {
  const prefixes = Object.keys(edge);
  const migrated = prefixes.filter((p) => edge[p].target !== "monolith" && edge[p].enabled);
  const monolithRoutes = prefixes.filter((p) => !migrated.includes(p));
  const bundle = coreSize + monolithRoutes.reduce((sum, p) => sum + routeSizes[p], 0);
  return { migrated: migrated.length, total: prefixes.length, bundle };
}

const startBundle = stats().bundle;

for (const phase of phases) {
  for (const [prefix, target] of Object.entries(phase.moves)) edge[prefix] = { target, enabled: true };
  for (const [prefix, on] of Object.entries(phase.flags)) edge[prefix].enabled = on;
  console.log(phase.name);
  for (const path of requests) console.log(`  ${path.padEnd(18)} -> ${serve(path)}`);
  const s = stats();
  const pct = Math.round((s.migrated / s.total) * 100);
  const shrink = Math.round(((startBundle - s.bundle) / startBundle) * 100);
  console.log(`  routes migrated: ${s.migrated}/${s.total} (${pct}%)`);
  console.log(`  monolith bundle: ${s.bundle} KB (${shrink}% smaller)`);
  console.log("");
}

const left = Object.keys(edge).filter((p) => edge[p].target === "monolith");
console.log(`Left in the monolith on purpose: ${left.join(" ")}`);
```

Save it as strangler.mjs and run `node strangler.mjs` to see this output.

```plaintext
Phase 1: shell in front of the monolith
  /                  -> monolith
  /search?q=brass    -> monolith
  /product/42        -> monolith
  /cart              -> monolith
  /checkout          -> monolith
  /account/address   -> monolith
  /help/returns      -> monolith
  /orders/7          -> monolith
  routes migrated: 0/8 (0%)
  monolith bundle: 2740 KB (0% smaller)

Phase 2: help moves first
  /                  -> monolith
  /search?q=brass    -> monolith
  /product/42        -> monolith
  /cart              -> monolith
  /checkout          -> monolith
  /account/address   -> monolith
  /help/returns      -> help-app
  /orders/7          -> monolith
  routes migrated: 1/8 (13%)
  monolith bundle: 2620 KB (4% smaller)

Phase 3: account and search move
  /                  -> monolith
  /search?q=brass    -> search-app
  /product/42        -> monolith
  /cart              -> monolith
  /checkout          -> monolith
  /account/address   -> account-app
  /help/returns      -> help-app
  /orders/7          -> monolith
  routes migrated: 3/8 (38%)
  monolith bundle: 2020 KB (26% smaller)

Phase 4: account rolled back by flag
  /                  -> monolith
  /search?q=brass    -> search-app
  /product/42        -> monolith
  /cart              -> monolith
  /checkout          -> monolith
  /account/address   -> monolith
  /help/returns      -> help-app
  /orders/7          -> monolith
  routes migrated: 2/8 (25%)
  monolith bundle: 2280 KB (17% smaller)

Phase 5: shop domains move
  /                  -> monolith
  /search?q=brass    -> search-app
  /product/42        -> shop-app
  /cart              -> shop-app
  /checkout          -> shop-app
  /account/address   -> account-app
  /help/returns      -> help-app
  /orders/7          -> monolith
  routes migrated: 6/8 (75%)
  monolith bundle: 820 KB (70% smaller)

Left in the monolith on purpose: /orders /
```

Phase 4 sends account back with no deploy. Orders and home stay behind on purpose.

---

## 11. Common Mistakes

These show up in most first migrations.

- **Skipping step 0.** Tangled imports get copied into every new app.
- **Deleting old code on day one.** Rollback now needs a full deploy.
- **Two login flows.** Users get signed out when they cross between apps.
- **Chasing one hundred percent.** Months go into moving pages that never change.

---

## 12. Interview Questions

These come up when interviewers ask about adopting micro frontends on a live product.

| Question | Short Answer |
|---|---|
| Why not rewrite everything at once? | Two products for months and one risky launch with no early proof. |
| What is the strangler fig? | An edge layer sends moved prefixes to new apps and the rest to the monolith. |
| Which route do you move first? | A well bounded quiet route like help or account settings. |
| How do you roll back a route? | Flip its flag so the edge sends it to the monolith again. |
| When do you stop migrating? | When the remaining routes are stable and rarely change. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Never plan a big bang rewrite.
- Strangle the monolith with prefix rules at the edge.
- Modularise inside the monolith first.
- Move a quiet route first and measure.
- Roll out per route with flags and keep rollback cheap.
- Track routes migrated and bundle size and stop when the rest is stable.

The Micro Frontends module ends here. The next lesson **What Is a Design System** opens the Design Systems and Styling module.
