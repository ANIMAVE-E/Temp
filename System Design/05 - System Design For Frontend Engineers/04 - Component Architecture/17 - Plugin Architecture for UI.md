# Plugin Architecture for UI

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/plugin-architecture-for-ui

Some products serve many kinds of customers who each want a slightly different screen. Take a billing app for small shops. A pharmacy needs batch numbers and expiry dates. A cloth shop needs size and colour. A sweet shop sells by weight. Putting all of that inside the core code fills every component with checks on the shop type. A **plugin architecture** keeps the core small and gives it named extension points. Each kind of shop gets a plugin that fills those points and touches nothing beyond them.

![Three plugins for a pharmacy and a sweet shop and a cloth shop sit on top. Each one fills an extension point such as checkout checks or the invoice footer or cart columns. The core billing app below owns the screens and reads the registry](../images/plugin-architecture-for-ui/overview.png)

*Plugins fill named points and the core stays unaware of them.*

This lesson covers the parts of a UI plugin system. It explains extension points and the registry and the plugin API and how plugins load. It also covers isolation and trust and how VS Code and Figma draw those lines. You will read how a billing software company in Erode removed sixty three shop type checks from its core. A demo then builds a small plugin host in plain JavaScript.

---

## 1. Understanding Plugin Architecture

These words come up whenever a team designs a UI that others can extend.

- **Host:** The core app. It owns the screens and the data and decides where plugins may appear.
- **Plugin:** A separate package of code that adds features only through the host's extension points. Some products call it an extension.
- **Extension point:** A named place where plugins may add something. A column in the cart or a button in the toolbar or a check before payment.
- **Contribution:** One thing a plugin adds to one extension point.
- **Registry:** The host's list of every contribution grouped by extension point.
- **Plugin API:** The small set of functions and read only data the host hands to each plugin. It is the only way a plugin may touch the app.
- **Manifest:** A short description of a plugin with its id and version and the API version it targets.

> 💡 **Think of It Like This**
> 
> Think about a marriage hall on the main road of a small town. The owner does not cook or decorate or play music. The hall gives every function a stage and a dining area and a kitchen with a gas line and power points along the walls. It also hands every vendor a sheet of rules such as music off by ten at night.
> 
> For each wedding a different set of vendors comes in. One family books a caterer and a flower decorator. Another adds a DJ and a mehendi artist. If the DJ's amplifier trips its breaker only that circuit goes dark and dinner carries on. A new kind of vendor never needs the hall to be rebuilt.
> 
> **The hall is the host. Its stage and kitchen and power points are extension points. The rule sheet is the plugin API. Each vendor is a plugin and the booking list for the evening is the registry. The separate circuits are the boundaries that keep one broken plugin from taking down the rest.**

---

## 2. Why Plugins Instead of Shop Type Checks

Most products start with a check like this one. It looks harmless when there are two shop types.

```js
function CartRow({ item, shopType }) {
  return (
    <tr>
      <td>{item.name}</td>
      {shopType === "pharmacy" && <td>{item.batch} exp {item.expiry}</td>}
      {shopType === "textile" && <td>{item.size} {item.colour}</td>}
      {shopType === "sweets" ? <td>{item.grams} g</td> : <td>{item.qty}</td>}
      <td>{formatRupees(item.amount)}</td>
    </tr>
  );
}
```

Now multiply it by every screen and every new kind of customer.

| Question | Checks in the Core | Plugins |
|---|---|---|
| Adding a new shop type | Edit many core files | Write one new plugin |
| A bug in one shop type | Can break every shop | Stays inside one plugin |
| Code each shop downloads | Every shop type's code | The core plus its own plugins |
| Who can build a feature | Only the core team | Any team that knows the plugin API |
| Testing a change | Retest every shop type | Test the plugin against the contract |

- **When Plugins Pay Off**: Many variants of one product. Features built by other teams or partners. Customers who switch features on and off. A core that must stay stable while features change every week.
- **When They Do Not**: One product with one audience. Two variants that rarely change. A small team where a clean component tree is enough. Remember that a plugin API is a contract and contracts are slow to change.

---

## 3. Designing Extension Points and the Plugin API

The host decides where plugins may appear and what they may touch. Everything else is hidden from plugins.

```typescript
interface BillingPlugin {
  id: string;
  apiVersion: 2;
  setup(host: HostApi): void;
}

interface HostApi {
  addCartColumn(col: { id: string; title: string; order: number; Cell: ComponentType<{ item: CartItem }> }): void;
  addCheckoutCheck(check: (cart: Readonly<Cart>) => string | null): void;
  addInvoiceFooter(Footer: ComponentType<{ bill: Readonly<Bill> }>): void;
  getSetting(key: string): string | undefined;
}

export const pharmacyPlugin: BillingPlugin = {
  id: "pharmacy",
  apiVersion: 2,
  setup(host) {
    host.addCartColumn({
      id: "batch",
      title: "Batch and expiry",
      order: 20,
      Cell: ({ item }) => <span>{item.meta.batch} exp {item.meta.expiry}</span>,
    });
    host.addCheckoutCheck((cart) =>
      cart.items.some((i) => i.meta.expiry < currentMonth()) ? "Remove expired medicines before billing" : null
    );
    host.addInvoiceFooter(() => <p>Drug licence {host.getSetting("drugLicence")}</p>);
  },
};
```

Good extension points share a few habits.

- **Read only data.** Plugins get frozen copies of the cart and bill. They change things only by asking the host.
- **An explicit order.** Each contribution says where it wants to sit and the host sorts.
- **A small versioned API.** A plugin states the version it was built for and the host refuses ones it cannot serve.
- **No peeking.** The core never asks which plugin is installed. It only asks the registry what is there.

The host then renders each extension point as a slot filled from the registry.

```js
function CartRow({ item }) {
  const columns = useRegistry("cart.column");
  return (
    <tr>
      <td>{item.name}</td>
      {columns.map(({ id, pluginId, Cell }) => (
        <td key={id}>
          <PluginBoundary pluginId={pluginId} fallback="Not available">
            <Cell item={item} />
          </PluginBoundary>
        </td>
      ))}
      <td>{formatRupees(item.amount)}</td>
    </tr>
  );
}
```

![CartRow renders one cart item and asks the registry for cart columns. It sorts them by order and wraps each cell in its own boundary before the plugin's cell renders](../images/plugin-architecture-for-ui/render-slot.png)

*The slot is generic. Only the registry knows what fills it.*

Notice that each cell is a component and not a plain function the host calls. An error boundary only catches errors thrown while its children render. If the host called the plugin's function inside its own render the error would escape the boundary. Checkout checks run on a button press. Boundaries do not catch errors in event handlers so the host wraps each check in a try block.

---

## 4. Loading and Isolating Plugins

A plugin system is only as good as its walls. The host must decide when plugins load and how much harm a broken one can cause.

```js
const PLUGINS = {
  pharmacy: () => import("./plugins/pharmacy"),
  textile: () => import("./plugins/textile"),
  sweets: () => import("./plugins/sweets"),
};

export async function loadPlugins(enabledIds, host) {
  for (const id of enabledIds) {
    const { default: plugin } = await PLUGINS[id]();
    if (plugin.apiVersion !== HOST_API_VERSION) {
      host.report(`${id} was built for API ${plugin.apiVersion}`);
      continue;
    }
    try {
      plugin.setup(Object.freeze(host.apiFor(id)));
    } catch (err) {
      host.report(`${id} failed during setup`, err);
    }
  }
}
```

![The shop opens the app. The host reads the plugins this shop turned on and imports each one as its own chunk. A plugin built for another API version is skipped and reported. Otherwise setup runs with a narrow host API and its contributions land in the registry](../images/plugin-architecture-for-ui/lifecycle.png)

*Load only what a shop uses. Refuse what the host cannot serve.*

Bundlers such as Vite and webpack turn each dynamic import into its own chunk. A pharmacy never downloads the code for cloth shops. How thick the walls should be depends on who wrote the plugin.

![Built in plugins come from the same repo and review and run in the same page with error boundaries. Partner plugins come from a separate team on a separate release and run in the same page with a narrow frozen API. Third party plugins come from unknown authors and run in an iframe or worker and talk by messages](../images/plugin-architecture-for-ui/trust.png)

*The less you trust the author the thicker the wall.*

Real products draw these lines clearly. VS Code extensions declare contribution points such as commands and menus in their package.json and are activated lazily by activation events. They run in a separate extension host process and never touch the editor's DOM. Figma runs plugin code in a sandbox and shows any plugin UI inside an iframe that talks to the main code through messages. Teams that ship plugins on their own schedule can load separately deployed bundles at runtime with webpack Module Federation.

> **Golden Rule**
> 
> The core renders whatever the registry holds and never tests for a particular plugin. Every plugin speaks only through the host API and sits behind its own boundary.

---

## 5. A Real Story: The Sweet Shops That Could Not Bill

Erode in western Tamil Nadu is known for its turmeric market and its handloom cloth. A company there sells a web billing app to a few thousand small shops across the Kongu region. It started with cloth shops and later added pharmacies and hardware stores and sweet shops.

Every new shop type had been added inside the core. Over two years the cart and the invoice and the product form had collected sixty three checks on the shop type. Developer Keerthana Ramesh added an expiry check for pharmacies inside the shared checkout. She forgot to check the shop type and items with no expiry date counted as expired. For two hours on a Saturday evening sweet shops could not finish a single bill.

Frontend lead Gokul Palanisamy proposed turning each shop type into a plugin.

> 💡 **Step by Step**
> 
> - Gokul listed every place where the core checked the shop type. They fell into five extension points. Cart columns and product form fields and checkout checks and invoice footers and toolbar actions.
> - He wrote a host API with one add function for each point plus read only access to the cart and shop settings.
> - Each shop type became a plugin in its own folder with an id and an API version.
> - The core loaded only the plugins a shop had turned on and each one became its own chunk.
> - Every plugin cell and footer rendered inside its own error boundary and every checkout check ran inside a try block.
> - A lint rule stopped core files from importing anything in the plugins folder.

![Before the change the core had 63 shop type checks and a pharmacy change blocked sweet shops. Every shop loaded every feature and only the core team could add one. After the change the core has zero checks and each check runs only where its plugin is loaded. Each shop loads its own plugins and a new joiner built a bakery plugin](../images/plugin-architecture-for-ui/story.png)

*Same features. The core stopped knowing about shop types.*

The shop type checks in the core went from sixty three to zero. A new joiner built a bakery plugin with eggless labels in four days without touching the core. Months later the cloth shop plugin shipped a size column that crashed on old stock items with no size. Only that column showed a small error mark and billing went on in every cloth shop.

---

## 6. A Tiny Plugin Host in JavaScript

This demo replays the story with plain objects and no React. It shows the old checkout bug first. Then it builds a host with three extension points and loads a different set of plugins for each shop. One plugin is refused for its API version and one column crashes on purpose.

The code needs Node.js 18 or newer and uses no packages.

```js
const TODAY = "2026-01";
const HOST_API_VERSION = 2;

function oldCoreCheckout(shopType, cart) {
  if (shopType === "sweets" && cart.items.some((i) => !i.grams)) return "blocked: Enter the weight of every sweet";
  if (cart.items.some((i) => (i.expiry ?? "") < TODAY)) return "blocked: Remove expired medicines before billing";
  return "bill printed";
}

function createHost(shop) {
  const registry = { "cart.column": [], "checkout.check": [], "invoice.footer": [] };
  const add = (point, pluginId, item) => registry[point].push({ pluginId, ...item });
  return {
    registry,
    log: [],
    forPlugin(pluginId) {
      return {
        addCartColumn: (col) => add("cart.column", pluginId, col),
        addCheckoutCheck: (run) => add("checkout.check", pluginId, { run }),
        addInvoiceFooter: (render) => add("invoice.footer", pluginId, { render }),
        getSetting: (key) => shop.settings[key],
      };
    },
  };
}

function loadPlugins(host, plugins) {
  for (const plugin of plugins) {
    if (plugin.apiVersion !== HOST_API_VERSION) {
      host.log.push(`refused ${plugin.id} (built for API ${plugin.apiVersion})`);
      continue;
    }
    try {
      plugin.setup(Object.freeze(host.forPlugin(plugin.id)));
      host.log.push(`loaded ${plugin.id}`);
    } catch (err) {
      host.log.push(`skipped ${plugin.id} (setup failed: ${err.message})`);
    }
  }
}

function renderCart(host, items) {
  const columns = [...host.registry["cart.column"]].sort((a, b) => a.order - b.order);
  return items.map((item) => {
    const cells = columns.map((col) => {
      try {
        return col.render(Object.freeze({ ...item }));
      } catch {
        return `[${col.title} unavailable]`;
      }
    });
    return [item.name, ...cells, `₹${item.amount}`].join("  |  ");
  });
}

function checkout(host, cart) {
  for (const check of host.registry["checkout.check"]) {
    let message = null;
    try {
      message = check.run(Object.freeze(cart));
    } catch {
      host.log.push(`check from ${check.pluginId} crashed and was skipped`);
    }
    if (message) return `blocked by ${check.pluginId}: ${message}`;
  }
  const footers = host.registry["invoice.footer"].map((f) => f.render());
  return `bill printed${footers.length ? `  footer: ${footers.join(" / ")}` : ""}`;
}

const pharmacy = {
  id: "pharmacy",
  apiVersion: 2,
  setup(host) {
    host.addCartColumn({ title: "batch", order: 20, render: (i) => `${i.batch} exp ${i.expiry}` });
    host.addCheckoutCheck((cart) => (cart.items.some((i) => i.expiry < TODAY) ? "Remove expired medicines before billing" : null));
    host.addInvoiceFooter(() => `Drug licence ${host.getSetting("drugLicence")}`);
  },
};
const sweets = {
  id: "sweets",
  apiVersion: 2,
  setup(host) {
    host.addCartColumn({ title: "weight", order: 10, render: (i) => `${i.grams} g` });
    host.addInvoiceFooter(() => "Best eaten within 3 days");
  },
};
const loyaltyV1 = { id: "loyalty", apiVersion: 1, setup() {} };
const textile = {
  id: "textile",
  apiVersion: 2,
  setup(host) {
    host.addCartColumn({ title: "size", order: 10, render: (i) => `${i.size.toUpperCase()} ${i.colour}` });
  },
};

const sweetCart = { items: [{ name: "Mysore pak box", grams: 500, amount: 320 }, { name: "Kara sev", grams: 250, amount: 90 }] };
const medCart = { items: [{ name: "Paracetamol 500", batch: "PX21", expiry: "2027-04", amount: 30 }, { name: "Cough syrup", batch: "CS07", expiry: "2025-11", amount: 85 }] };
const clothCart = { items: [{ name: "Cotton shirt", size: "m", colour: "blue", amount: 699 }, { name: "Old stock towel", amount: 150 }] };

console.log("1. Old core where a new pharmacy check forgot the shop type");
console.log(`   sweet shop  ${oldCoreCheckout("sweets", sweetCart)}`);

console.log("\n2. Plugins loaded for each shop");
const shops = [
  ["pharmacy", { settings: { drugLicence: "ERD 1187" } }, [pharmacy], medCart],
  ["sweet shop", { settings: {} }, [sweets, loyaltyV1], sweetCart],
  ["cloth shop", { settings: {} }, [textile], clothCart],
];
const hosts = shops.map(([name, shop, plugins]) => {
  const host = createHost(shop);
  loadPlugins(host, plugins);
  console.log(`   ${name.padEnd(11)} ${host.log.join(", ")}`);
  return host;
});

console.log("\n3. Cart rows built from the cart.column extension point");
shops.forEach(([name, , , cart], k) => {
  renderCart(hosts[k], cart.items).forEach((row) => console.log(`   ${name.padEnd(11)} ${row}`));
});

console.log("\n4. Checkout runs only the checks that were registered");
shops.forEach(([name, , , cart], k) => console.log(`   ${name.padEnd(11)} ${checkout(hosts[k], cart)}`));
const fixedMeds = { items: medCart.items.filter((i) => i.expiry >= TODAY) };
console.log(`   ${"pharmacy".padEnd(11)} ${checkout(hosts[0], fixedMeds)}`);

console.log("\n5. What the core knows about shop types");
console.log(`   points ${Object.keys(hosts[0].registry).join(", ")}`);
const hostCode = [createHost, loadPlugins, renderCart, checkout].map(String).join("");
console.log(`   shop type names in host code ${["pharmacy", "sweets", "textile"].filter((t) => hostCode.includes(t)).length}`);
```

Save the file as plugin_host.mjs and run `node plugin_host.mjs` in a terminal.

```plaintext
1. Old core where a new pharmacy check forgot the shop type
   sweet shop  blocked: Remove expired medicines before billing

2. Plugins loaded for each shop
   pharmacy    loaded pharmacy
   sweet shop  loaded sweets, refused loyalty (built for API 1)
   cloth shop  loaded textile

3. Cart rows built from the cart.column extension point
   pharmacy    Paracetamol 500  |  PX21 exp 2027-04  |  ₹30
   pharmacy    Cough syrup  |  CS07 exp 2025-11  |  ₹85
   sweet shop  Mysore pak box  |  500 g  |  ₹320
   sweet shop  Kara sev  |  250 g  |  ₹90
   cloth shop  Cotton shirt  |  M blue  |  ₹699
   cloth shop  Old stock towel  |  [size unavailable]  |  ₹150

4. Checkout runs only the checks that were registered
   pharmacy    blocked by pharmacy: Remove expired medicines before billing
   sweet shop  bill printed  footer: Best eaten within 3 days
   cloth shop  bill printed
   pharmacy    bill printed  footer: Drug licence ERD 1187

5. What the core knows about shop types
   points cart.column, checkout.check, invoice.footer
   shop type names in host code 0
```

Here is what each part of the code does.

1. **oldCoreCheckout.** The shared checkout from the story. The new expiry check forgot to look at the shop type.
2. **createHost.** Holds the registry and hands each plugin an API that tags every contribution with the plugin id.
3. **loadPlugins.** Refuses plugins built for another API version and runs setup inside a try block.
4. **renderCart.** Builds rows from the cart.column point. A crashing cell turns into a short placeholder.
5. **checkout.** Runs only the checks that were registered and prints any footers.

The old core blocks a sweet shop bill for an expired medicine. With plugins the sweet shop never loads the pharmacy check. A loyalty plugin built for API 1 is refused with a clear note. The towel with no size shows a placeholder in one cell while the rest of the cart renders. The last line confirms that the host code names no shop type at all.

Try these changes yourself.

1. Add a toolbar.action extension point and a hardware plugin that adds a Weigh button.
2. Make the pharmacy check throw an error and see checkout skip it with a log line.
3. Give two cart columns the same order and decide how the host should break the tie.

---

## 7. Common Mistakes

These mistakes turn a plugin system back into a tangle.

- Letting core code test for a particular plugin by name.
- Handing plugins the whole store so they can change anything.
- Calling a plugin's render function directly so its error escapes the boundary.
- Loading every plugin for every customer.
- Changing the plugin API without a version number.
- Running untrusted third party code in the same page as the host.

---

## 8. Interview Questions

These questions check whether you can design a UI that others can extend safely.

| Question | Short Answer |
|---|---|
| What is an extension point? | A named place in the host where plugins may add something such as a cart column or a checkout check. |
| How does the host render plugin content? | It asks the registry for the contributions of a point and renders each one inside its own error boundary. |
| How do you stop one plugin from breaking the app? | Read only data and a narrow API plus a boundary around each render and try and catch around each handler. |
| How do you keep bundles small? | Load only the plugins a customer turned on with dynamic import so each one is its own chunk. |
| How do you change the plugin API safely? | Version it. Plugins declare the version they need and the host refuses or adapts the rest. |
| How would you run untrusted plugins? | In an iframe or a worker that talks to the host through messages. Figma shows plugin UI this way. |
| When is a plugin system overkill? | One product with one audience and a few stable variants. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A host owns the screens and exposes named extension points.
- Plugins add contributions to those points through a small plugin API.
- Slots render whatever the registry holds for them.
- Each plugin renders behind its own boundary and gets read only data.
- Load plugins lazily per customer and refuse unknown API versions.
- Thicker walls such as iframes suit untrusted authors.

The next lesson **Layered Frontend Architecture** looks at splitting the app itself into layers with clear rules about which layer may call which.
