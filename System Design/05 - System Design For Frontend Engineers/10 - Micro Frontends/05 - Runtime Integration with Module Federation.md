# Runtime Integration with Module Federation

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/runtime-integration-with-module-federation

In **Build Time Integration** every change waited for a host rebuild. Runtime integration removes that wait. The host loads each team's code from another URL in the browser when the page needs it. So each team deploys alone.

![The host shell reads remote URLs from a manifest and loads catalog and cart remote entries from their own CDNs before mounting them](../images/runtime-integration-with-module-federation/overview.png)

*The host fetches remote code from team URLs at runtime.*

This lesson covers the terms and a host and remote config. Then safe loading and shared versions and the newer runtime and Vite. It ends with rollback and the risks.

---

## 1. Understanding the Terms

Module Federation has a small vocabulary that you should know cold.

- **Host:** The app that runs first and loads other apps at runtime.
- **Remote:** An app that exposes modules for a host to load from its own URL.
- **Exposes:** The list of modules a remote makes public such as `./CartDrawer`.
- **Remote entry:** A small file named `remoteEntry.js` that lists what a remote offers.
- **Shared:** Libraries like React that host and remotes agree to load only once.
- **Singleton:** A shared flag that allows exactly one copy of a library on the page.
- **requiredVersion:** The semver range a module accepts for a shared library.

> 💡 **Think of It Like This**
> 
> Think of a railway station platform. The railways build it and give each stall a power point. Each stall owner restocks tea and samosas without asking the station master.
> 
> If one stall is shut the platform still works and a board says it opens soon. All stalls share one water line instead of each digging its own well.
> 
> **Platform is the host and stalls are remotes. The water line is a shared singleton.**

---

## 2. A Host and a Remote Config

Webpack 5 ships the `ModuleFederationPlugin` and Rspack has the same API.

The cart team builds a remote that exposes its drawer.

```js
const { ModuleFederationPlugin } = require("webpack").container;

module.exports = {
  output: { publicPath: "https://cart.shop.in/" },
  plugins: [
    new ModuleFederationPlugin({
      name: "cart",
      filename: "remoteEntry.js",
      exposes: { "./CartDrawer": "./src/CartDrawer.jsx" },
      shared: {
        react: { singleton: true, requiredVersion: "^18.2.0" },
        "react-dom": { singleton: true, requiredVersion: "^18.2.0" },
      },
    }),
  ],
};
```

The host names the remote and the URL of its entry file.

```js
new ModuleFederationPlugin({
  name: "host",
  remotes: { cart: "cart@https://cart.shop.in/remoteEntry.js" },
  shared: {
    react: { singleton: true, requiredVersion: "^18.2.0" },
    "react-dom": { singleton: true, requiredVersion: "^18.2.0" },
  },
});
```

When the cart team deploys a fresh `remoteEntry.js` the host picks it up with no rebuild.

---

## 3. Loading a Remote Safely

A remote is a network call so it can fail like any fetch.

The host loads the remote with a dynamic import inside `React.lazy`. `Suspense` shows a spinner while it loads. An error boundary catches a remote that is down or crashes.

```js
import { lazy, Suspense } from "react";
import { ErrorBoundary } from "react-error-boundary";

const CartDrawer = lazy(() => import("cart/CartDrawer"));

export function CartSlot() {
  return (
    <ErrorBoundary fallback={<p>Cart is busy. Your items are saved.</p>}>
      <Suspense fallback={<p>Loading cart</p>}>
        <CartDrawer />
      </Suspense>
    </ErrorBoundary>
  );
}
```

![A dynamic import fetches the cart remote and either renders the drawer or falls back through an error boundary](../images/runtime-integration-with-module-federation/fallback.png)

*Every remote slot needs a fallback for when it fails.*

> **Golden Rule**
> 
> Golden Rule: Treat every remote as a network call. Wrap it in an error boundary so one broken team never blanks the whole page.

---

## 4. How Shared Singletons Agree on a Version

Version checks for shared libraries happen in the browser and not at build time.

On start each container registers the React version it brought. The runtime picks the highest one and checks it against every `requiredVersion` range. A module whose range is not met gets a console warning and still uses the singleton. With `strictVersion` it throws instead.

![Host and remotes offer React versions and the runtime picks the highest one then checks each requiredVersion range](../images/runtime-integration-with-module-federation/shared.png)

*The highest offered version wins and ranges are checked after.*

The surprise is that the winner can change when any team deploys. A remote that ships React 18.3 quietly upgrades the host too. The **Shared Dependencies and Routing** lesson goes deeper.

---

## 5. Module Federation 2.0 and Vite

Version 2.0 moves the logic into a runtime you can call from code.

The `@module-federation/enhanced` package adds a `mf-manifest.json` file per remote with its exposes and shared versions. It can also generate TypeScript types so the host gets type hints for remote modules.

```js
import { init, loadRemote } from "@module-federation/enhanced/runtime";

const urls = await fetch("/api/remotes").then((r) => r.json());

init({
  name: "host",
  remotes: [
    { name: "cart", entry: urls.cart },
    { name: "catalog", entry: urls.catalog },
  ],
});

const { default: CartDrawer } = await loadRemote("cart/CartDrawer");
```

Vite teams use the `@module-federation/vite` plugin with the same options. A Vite host can even load a webpack remote.

---

## 6. Remote URLs From a Manifest Service

Hard coded remote URLs bring back the rebuild problem.

If the host bakes in the cart URL then changing it needs a host deploy. Put the URLs in a JSON file or a config service that the host reads on boot. Rolling back a bad remote becomes one edit. The **Independent Deployments and Versioning** lesson covers release flows.

---

## 7. The Risks

Runtime freedom moves failures from build time to the user's browser.

![Four runtime risks paired with guards such as error boundaries and singleton ranges and source maps and manifest rollback](../images/runtime-integration-with-module-federation/risks.png)

*Each runtime risk has a guard to plan.*

Debugging is harder because one page runs code from four deploys. Every remote is also one more fetch. The **Performance Cost of Micro Frontends** lesson measures that.

---

## 8. A Real Story: The Dhokra Store That Went Dark

Jagdalpur in Chhattisgarh is famous for Dhokra brass figures. A local startup sells Dhokra horses and lamps across India.

Founder Ramnath Dhruw had a host with catalog and cart and reviews remotes. Their URLs were hard coded in the host. One evening a cart release threw on load. Developer Jyoti Mandavi watched the whole site go blank for two hours.

> 💡 **Step by Step**
> 
> - Lead Salil Tigga found that the host had no error boundary around any remote.
> - Jyoti wrapped each remote slot in an error boundary with a short fallback.
> - Salil moved all remote URLs into a manifest service read on boot.
> - Jyoti marked React as a shared singleton with one agreed range.
> - The team logged the remote version next to every client error.

![The Dhokra store moved from hard coded URLs to a manifest service with fallbacks and one shared React copy](../images/runtime-integration-with-module-federation/story.png)

*A manifest and error boundaries turned outages into short rollbacks.*

The next bad cart release showed a fallback for five minutes until Salil pointed the manifest back.

---

## 9. Simulating Federation in Node

This script fakes a host loading three remotes from an in memory registry. It picks the React singleton and warns on a bad range. It shows a fallback for an offline remote and then rolls catalog back. Node.js 18 is enough with no packages.

```js
const parse = (v) => v.split(".").map(Number);
const compare = (a, b) => {
  const x = parse(a);
  const y = parse(b);
  for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] - y[i];
  return 0;
};
const satisfies = (version, range) => {
  const base = range.slice(1);
  return parse(version)[0] === parse(base)[0] && compare(version, base) >= 0;
};

const registry = {
  "https://cdn.shop.in/catalog/2.4.0/remoteEntry.js": {
    name: "catalog",
    version: "2.4.0",
    exposes: { "./ProductList": "list of 24 products", "./ProductCard": "crash" },
    shared: { react: { version: "18.3.1", requiredVersion: "^18.2.0" } },
  },
  "https://cdn.shop.in/catalog/2.3.0/remoteEntry.js": {
    name: "catalog",
    version: "2.3.0",
    exposes: { "./ProductList": "list of 24 products", "./ProductCard": "card with price" },
    shared: { react: { version: "18.2.0", requiredVersion: "^18.2.0" } },
  },
  "https://cdn.shop.in/cart/1.8.0/remoteEntry.js": "offline",
  "https://cdn.shop.in/reviews/3.1.0/remoteEntry.js": {
    name: "reviews",
    version: "3.1.0",
    exposes: { "./ReviewList": "five star reviews" },
    shared: { react: { version: "17.0.2", requiredVersion: "^17.0.0" } },
  },
};

const host = { name: "host", shared: { react: { version: "18.2.0", requiredVersion: "^18.2.0" } } };

const fallbacks = {
  catalog: "Products are loading slowly. Please refresh.",
  cart: "Cart is busy. Your items are saved.",
  reviews: "Reviews will be back soon.",
};

const boot = (round, manifest, mounts) => {
  console.log(`=== ${round} ===`);
  const loaded = {};
  for (const [name, url] of Object.entries(manifest)) {
    const entry = registry[url];
    if (entry === undefined || entry === "offline") {
      console.log(`fetch ${name.padEnd(8)} FAILED  ${url}`);
      continue;
    }
    loaded[name] = entry;
    console.log(`fetch ${name.padEnd(8)} ok      v${entry.version} exposes ${Object.keys(entry.exposes).join(" ")}`);
  }

  const offers = [{ from: "host", ...host.shared.react }, ...Object.values(loaded).map((e) => ({ from: e.name, ...e.shared.react }))];
  console.log(`react offers: ${offers.map((o) => `${o.from}@${o.version}`).join(" ")}`);
  const chosen = offers.reduce((best, o) => (compare(o.version, best.version) > 0 ? o : best));
  console.log(`singleton react picked: ${chosen.version} from ${chosen.from}`);
  for (const o of offers) {
    if (!satisfies(chosen.version, o.requiredVersion)) {
      console.log(`WARN ${o.from} wants react ${o.requiredVersion} but gets ${chosen.version}`);
    }
  }

  for (const [name, module] of mounts) {
    const entry = loaded[name];
    let shown;
    if (!entry) shown = `fallback: ${fallbacks[name]}`;
    else if (entry.exposes[module] === "crash") shown = `error boundary: ${fallbacks[name]}`;
    else shown = `rendered ${entry.exposes[module]}`;
    console.log(`mount ${`${name}/${module.slice(2)}`.padEnd(20)} ${shown}`);
  }
  console.log("");
};

const manifest = {
  catalog: "https://cdn.shop.in/catalog/2.4.0/remoteEntry.js",
  cart: "https://cdn.shop.in/cart/1.8.0/remoteEntry.js",
  reviews: "https://cdn.shop.in/reviews/3.1.0/remoteEntry.js",
};
const mounts = [
  ["catalog", "./ProductList"],
  ["catalog", "./ProductCard"],
  ["cart", "./CartDrawer"],
  ["reviews", "./ReviewList"],
];

boot("Round 1: catalog 2.4.0 live", manifest, mounts);

console.log("ops: catalog 2.4.0 crashes in ProductCard");
console.log("ops: manifest service sets catalog back to 2.3.0");
console.log("");

boot("Round 2: after rollback", { ...manifest, catalog: "https://cdn.shop.in/catalog/2.3.0/remoteEntry.js" }, mounts);
console.log("host rebuilds: 0");
```

Save it as federation.mjs and run `node federation.mjs` to see this output.

```plaintext
=== Round 1: catalog 2.4.0 live ===
fetch catalog  ok      v2.4.0 exposes ./ProductList ./ProductCard
fetch cart     FAILED  https://cdn.shop.in/cart/1.8.0/remoteEntry.js
fetch reviews  ok      v3.1.0 exposes ./ReviewList
react offers: host@18.2.0 catalog@18.3.1 reviews@17.0.2
singleton react picked: 18.3.1 from catalog
WARN reviews wants react ^17.0.0 but gets 18.3.1
mount catalog/ProductList  rendered list of 24 products
mount catalog/ProductCard  error boundary: Products are loading slowly. Please refresh.
mount cart/CartDrawer      fallback: Cart is busy. Your items are saved.
mount reviews/ReviewList   rendered five star reviews

ops: catalog 2.4.0 crashes in ProductCard
ops: manifest service sets catalog back to 2.3.0

=== Round 2: after rollback ===
fetch catalog  ok      v2.3.0 exposes ./ProductList ./ProductCard
fetch cart     FAILED  https://cdn.shop.in/cart/1.8.0/remoteEntry.js
fetch reviews  ok      v3.1.0 exposes ./ReviewList
react offers: host@18.2.0 catalog@18.2.0 reviews@17.0.2
singleton react picked: 18.2.0 from host
WARN reviews wants react ^17.0.0 but gets 18.2.0
mount catalog/ProductList  rendered list of 24 products
mount catalog/ProductCard  rendered card with price
mount cart/CartDrawer      fallback: Cart is busy. Your items are saved.
mount reviews/ReviewList   rendered five star reviews

host rebuilds: 0
```

Catalog 2.4.0 wins the React negotiation and the reviews remote gets a warning for its old range. Cart is offline and its slot shows a fallback while the rest of the page works. After the rollback catalog renders again and the host never rebuilt.

---

## 10. Common Mistakes

These mistakes turn independent deploys into shared outages.

- **No error boundary.** One failed remote blanks the whole page.
- **Forgetting singleton for React.** Two copies load and hooks fail.
- **Tight requiredVersion ranges.** Every small bump triggers warnings.
- **Hard coding remote URLs.** Rollback needs a host deploy again.
- **Caching the remote entry for days.** Users keep old code after a deploy.

---

## 11. Interview Questions

These come up when an interviewer asks how slices join in the browser.

| Question | Short Answer |
|---|---|
| What is runtime integration? | The host loads remote code from other URLs in the browser. |
| What is remoteEntry.js? | A small file listing what a remote exposes and where its chunks are. |
| Why mark React as a singleton? | So the page loads one copy and hooks keep working. |
| How is a shared version chosen? | The highest offered version wins and ranges are checked after. |
| What if a remote is down? | An error boundary around the lazy import shows a fallback. |
| How do you roll back a remote? | Point the manifest back to the last good remote URL. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- The host loads remotes from their own URLs at runtime.
- Each team deploys alone with no host rebuild.
- Remotes list exposes and publish a `remoteEntry.js` file.
- Shared singletons keep one React copy and pick the highest version.
- Wrap remotes in lazy and Suspense and an error boundary.
- Version 2.0 adds a manifest and type hints and a runtime API.
- Read remote URLs from a manifest so rollback is one edit.

The next lesson **Iframe Based Integration** shows how to join slices with full isolation inside iframes.
