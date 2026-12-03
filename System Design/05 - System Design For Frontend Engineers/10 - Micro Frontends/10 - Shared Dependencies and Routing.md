# Shared Dependencies and Routing

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/shared-dependencies-and-routing

The **App Shell for Micro Frontends** lesson gave each team a slot and a URL prefix. Two questions remain. Which libraries do the apps share? And who decides what happens when the URL changes inside a slot?

![A user opens /shop/item/7 and the shell matches the shop prefix then the shop app loads with the shared React and its own router matches the item route while back still works](../images/shared-dependencies-and-routing/overview.png)

*The shell picks the app and the app picks the screen.*

This lesson covers what to share and which libraries stay inside each app. Then versions and import maps. Then two level routing.

---

## 1. Understanding the Terms

These words come up in every talk about shared code and URLs.

- **Shared dependency:** A library loaded once and used by many team apps.
- **Singleton:** A shared library that must exist as exactly one copy on the page.
- **Version range:** The versions an app accepts such as `^18.2.0` for any 18 release from 18.2 up.
- **Import map:** A JSON script tag that maps bare names like react to real URLs.
- **History API:** The browser feature behind `pushState` and the back button.

> 💡 **Think of It Like This**
> 
> Think of a housing society in Pune with one water tank on the roof that every flat uses.
> 
> Each flat keeps its own kitchen. The society gate decides which wing you enter and flat numbers guide you inside it.
> 
> **Tank means shared singleton and kitchen means private library. Gate and flat numbers are the shell router and the app router.**

---

## 2. The Duplicate Framework Problem

If every team bundles its own React then the page pays twice.

Each copy costs about 45 KB compressed. Worse still, hooks keep their state inside one React instance. A component rendered by one copy that calls a hook from another copy throws an invalid hook call error. Context breaks the same way. A theme provider from one copy is invisible to consumers from the other.

> **Golden Rule**
> 
> Golden Rule: Anything that holds global state must exist exactly once on the page.

---

## 3. What to Share and What to Keep Private

Share as little as you can and share it on purpose.

![A two column grid where React and the router and the design system runtime and global state libraries are shared while date libraries and form helpers and small utilities stay private](../images/shared-dependencies-and-routing/share.png)

*Share the few libraries that hold state and keep the rest inside each app.*

Every shared library ties teams together. A private date library costs a few KB but lets each team upgrade alone.

---

## 4. Singletons and Version Ranges

**Runtime Integration with Module Federation** showed the `shared` config. The real work is choosing the ranges.

Each app declares a range and the runtime picks the highest version that fits all of them. If shop asks for `^18.2.0` and account asks for `^18.3.0` then 18.3.1 serves both. If checkout asks for `^19.0.0` then no version fits. With `strictVersion` on the app fails to load. With it off a second copy loads and the hook problem returns.

---

## 5. Import Maps and Externals

Module Federation is not the only way to share.

![The shell page holds one import map and both the shop and account apps import react by its bare name which the browser maps to one CDN URL so React downloads once](../images/shared-dependencies-and-routing/importmap.png)

*An import map turns a bare name into one shared URL.*

```html
<script type="importmap">
{
  "imports": {
    "react": "https://cdn.example.in/react@18.3.1/index.js",
    "react-dom": "https://cdn.example.in/react-dom@18.3.1/index.js"
  }
}
</script>
```

Each team marks react as an external in its bundler config so the bundle keeps the plain import. The platform team owns the map as the one source of shared versions.

---

## 6. The Upgrade Problem

Sooner or later one team needs a new major version.

| Approach | When it fits |
|---|---|
| Run both majors for a while | One team must move now and can accept extra bytes for a few weeks. |
| Platform wide upgrade window | Teams agree on a sprint and the shared version moves for everyone. |

Running both majors works only if no context or hook crosses the boundary. Set an end date or the second copy stays forever.

---

## 7. Two Levels of Routing

Routing splits the same way as the page.

![A two column grid where the shell router owns prefixes and mounts whole apps and shows the top 404 and reads the manifest while each app router owns its sub paths and swaps screens and shows its own 404 and uses the same browser history](../images/shared-dependencies-and-routing/routing.png)

*The shell owns the first segment and each app owns the rest.*

Both levels must read one history. The shell listens to `popstate` and each app router uses the browser history with a base path like /shop. Never give an app its own memory history in production. Two histories means two routers fighting over the URL and a back button that skips screens.

To move across apps a team calls a shell helper or fires a custom event.

```js
export function goTo(path) {
  window.dispatchEvent(new CustomEvent("shell:go", { detail: { path } }));
}

window.addEventListener("shell:go", (e) => {
  history.pushState(null, "", e.detail.path);
  shell.route(e.detail.path);
});
```

A plain anchor to another app reloads the page and drops all state. Deep links work because the shell routes the first URL like any other. Route ownership lives in the manifest so two teams never claim one prefix.

---

## 8. A Real Story: The Saree Store Where Back Broke

Pochampally in Telangana is famous for its ikat weaving. A local startup sells these sarees online straight from weaver families.

Founder Narsimha Gajam split the site into shop and account and checkout apps. Developer Swathi Chintakindi joined them through a shell. Buyers soon said the cart emptied at random and back sent them to odd pages.

> 💡 **Step by Step**
> 
> - Lead Srikanth Vemula saw invalid hook call errors in the checkout logs.
> - Swathi found checkout bundled its own React because of a stale config.
> - She made React a singleton with one range across all three apps.
> - Srikanth found the account app ran a memory history of its own.
> - Swathi switched it to the browser history with an /account base path.
> - Links to weaver pages now used the shell helper instead of a full reload.

![The Pochampally store moved to one shared React and replaced full reloads with a shell helper and put both routers on one history](../images/shared-dependencies-and-routing/story.png)

*Three fixes gave buyers a steady cart and a working back button.*

Cart drops stopped within a week.

---

## 9. Simulating Sharing and Routing in Node

This script resolves shared versions for three apps and then runs a two level router on a fake history stack. Node.js 18 is enough.

```js
const registry = {
  react: { "18.2.0": 44, "18.3.1": 45, "19.0.0": 47 },
  datelib: { "1.11.10": 7, "2.1.0": 9 },
};

const shareList = new Set(["react"]);

function parse(v) {
  return v.split(".").map(Number);
}

function satisfies(version, range) {
  const [maj, min, pat] = parse(version);
  const [rMaj, rMin, rPat] = parse(range.slice(1));
  if (maj !== rMaj) return false;
  if (min !== rMin) return min > rMin;
  return pat >= rPat;
}

function highestMatch(lib, ranges) {
  const versions = Object.keys(registry[lib]).sort((a, b) => {
    const x = parse(a);
    const y = parse(b);
    return x[0] - y[0] || x[1] - y[1] || x[2] - y[2];
  });
  const fits = versions.filter((v) => ranges.every((r) => satisfies(v, r)));
  return fits.length ? fits[fits.length - 1] : null;
}

function resolve(title, apps) {
  console.log(`== ${title} ==`);
  let naive = 0;
  let total = 0;
  for (const lib of Object.keys(registry)) {
    const ranges = apps.map((a) => a.deps[lib]);
    const own = apps.map((a) => highestMatch(lib, [a.deps[lib]]));
    for (const v of own) naive += registry[lib][v];
    if (shareList.has(lib)) {
      const pick = highestMatch(lib, ranges);
      if (pick) {
        total += registry[lib][pick];
        console.log(`${lib}: shared singleton ${pick} for ${apps.map((a) => a.name).join(", ")}`);
      } else {
        const list = apps.map((a) => `${a.name} ${a.deps[lib]}`).join(", ");
        console.log(`${lib}: CONFLICT no single version fits ${list}`);
        const loaded = [...new Set(own)];
        for (const v of loaded) total += registry[lib][v];
        console.log(`${lib}: would load ${loaded.length} copies ${loaded.join(" and ")}`);
      }
    } else {
      apps.forEach((a, i) => {
        total += registry[lib][own[i]];
        console.log(`${lib}: private ${own[i]} inside ${a.name} (${registry[lib][own[i]]} KB)`);
      });
    }
  }
  console.log(`bytes if every app bundles everything: ${naive} KB`);
  console.log(`bytes with the share plan: ${total} KB`);
  console.log("");
}

resolve("Plan A", [
  { name: "shop", deps: { react: "^18.2.0", datelib: "^1.11.0" } },
  { name: "account", deps: { react: "^18.3.0", datelib: "^2.0.0" } },
  { name: "checkout", deps: { react: "^18.2.0", datelib: "^1.11.0" } },
]);

resolve("Plan B", [
  { name: "shop", deps: { react: "^18.2.0", datelib: "^1.11.0" } },
  { name: "account", deps: { react: "^18.3.0", datelib: "^2.0.0" } },
  { name: "checkout", deps: { react: "^19.0.0", datelib: "^1.11.0" } },
]);

const history = {
  stack: ["/"],
  index: 0,
  listeners: [],
  push(path) {
    this.stack = this.stack.slice(0, this.index + 1);
    this.stack.push(path);
    this.index += 1;
    this.emit();
  },
  back() {
    if (this.index > 0) this.index -= 1;
    this.emit();
  },
  forward() {
    if (this.index < this.stack.length - 1) this.index += 1;
    this.emit();
  },
  current() {
    return this.stack[this.index];
  },
  emit() {
    for (const fn of this.listeners) fn(this.current());
  },
};

const apps = {
  shop: [
    { pattern: "/", view: "product list" },
    { pattern: "/item/:id", view: "item page" },
  ],
  account: [
    { pattern: "/orders", view: "order history" },
    { pattern: "/profile", view: "profile form" },
  ],
};

const manifest = { "/shop": "shop", "/account": "account" };

function matchInner(routes, rest) {
  const parts = rest.split("/").filter(Boolean);
  for (const r of routes) {
    const pp = r.pattern.split("/").filter(Boolean);
    if (pp.length !== parts.length) continue;
    const params = {};
    const ok = pp.every((seg, i) => {
      if (seg.startsWith(":")) {
        params[seg.slice(1)] = parts[i];
        return true;
      }
      return seg === parts[i];
    });
    if (ok) return { view: r.view, params };
  }
  return null;
}

let mounted = null;
let reloads = 0;

function shellRoute(path) {
  const prefix = Object.keys(manifest).find((p) => path === p || path.startsWith(p + "/"));
  if (!prefix) {
    if (mounted) console.log(`  unmount ${mounted}`);
    mounted = null;
    console.log(`  shell 404 page for ${path}`);
    return;
  }
  const app = manifest[prefix];
  if (mounted !== app) {
    if (mounted) console.log(`  unmount ${mounted}`);
    console.log(`  mount ${app}`);
    mounted = app;
  }
  const rest = path.slice(prefix.length) || "/";
  const hit = matchInner(apps[app], rest);
  if (!hit) {
    console.log(`  ${app} inner 404 for ${rest}`);
    return;
  }
  const params = Object.keys(hit.params).length ? ` ${JSON.stringify(hit.params)}` : "";
  console.log(`  ${app} shows ${hit.view}${params}`);
}

history.listeners.push(shellRoute);

function navigate(path) {
  console.log(`navigate ${path}`);
  history.push(path);
}

function step(label, fn) {
  console.log(label);
  fn();
}

console.log("== Router ==");
navigate("/shop/item/7");
navigate("/shop");
navigate("/account/orders");
step("back", () => history.back());
step("back", () => history.back());
step("forward", () => history.forward());
navigate("/account/wishlist");
navigate("/blog/diwali");
console.log(`stack ${JSON.stringify(history.stack)} at ${history.index}`);
console.log(`full page reloads ${reloads}`);
```

Save it as share.mjs and run `node share.mjs` to see this output.

```plaintext
== Plan A ==
react: shared singleton 18.3.1 for shop, account, checkout
datelib: private 1.11.10 inside shop (7 KB)
datelib: private 2.1.0 inside account (9 KB)
datelib: private 1.11.10 inside checkout (7 KB)
bytes if every app bundles everything: 158 KB
bytes with the share plan: 68 KB

== Plan B ==
react: CONFLICT no single version fits shop ^18.2.0, account ^18.3.0, checkout ^19.0.0
react: would load 2 copies 18.3.1 and 19.0.0
datelib: private 1.11.10 inside shop (7 KB)
datelib: private 2.1.0 inside account (9 KB)
datelib: private 1.11.10 inside checkout (7 KB)
bytes if every app bundles everything: 160 KB
bytes with the share plan: 115 KB

== Router ==
navigate /shop/item/7
  mount shop
  shop shows item page {"id":"7"}
navigate /shop
  shop shows product list
navigate /account/orders
  unmount shop
  mount account
  account shows order history
back
  unmount account
  mount shop
  shop shows product list
back
  shop shows item page {"id":"7"}
forward
  shop shows product list
navigate /account/wishlist
  unmount shop
  mount account
  account inner 404 for /wishlist
navigate /blog/diwali
  unmount account
  shell 404 page for /blog/diwali
stack ["/","/shop/item/7","/shop","/account/wishlist","/blog/diwali"] at 4
full page reloads 0
```

Plan A shares one React and saves 90 KB. Plan B hits a major conflict and loads two copies. Back and forward replay one stack with zero reloads.

---

## 10. Common Mistakes

These show up in most first designs.

- **Sharing every library.** Every upgrade now needs all teams to agree.
- **Ignoring the duplicate warning.** Two React copies break hooks in odd places.
- **A memory history inside one app.** The URL and the screen drift apart.
- **Plain links across apps.** Each click reloads the page and loses state.
- **Route prefixes hard coded in the shell.** Two teams can claim the same path.

---

## 11. Interview Questions

These come up when an interviewer asks how team apps share code and URLs.

| Question | Short Answer |
|---|---|
| Why must React be a singleton? | Hooks and context break across two React instances. |
| What should stay private? | Libraries without global state that only one team uses. |
| How do import maps help? | Every app imports a bare name that maps to one CDN URL. |
| How do you handle a new major? | Run both for a short time or plan one upgrade window. |
| Who owns which part of the URL? | The shell owns prefixes and each app owns its sub paths. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Two framework copies waste bytes and break hooks and context.
- Share the framework and router and design system runtime only.
- Singletons with version ranges pick one copy or report a conflict.
- Import maps with externals share libraries too and new majors need a plan.
- The shell routes prefixes and each app routes its sub paths.
- All routers use one browser history so back and forward work.
- Cross app moves go through the shell and route owners live in the manifest.

The next lesson **Communication Between Micro Frontends** looks at how apps send data and events to each other.
