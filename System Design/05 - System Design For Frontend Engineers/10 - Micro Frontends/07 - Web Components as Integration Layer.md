# Web Components as Integration Layer

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/web-components-as-integration-layer

**Iframe Based Integration** gave each app a hard wall and a separate page. Web components give a thinner wall inside one page. Each team ships a custom element. The host places a tag like `cart-widget` and the browser does the rest.

![The host shell loads each team script then places a cart widget tag and a search box tag and talks to them through data in and events out](../images/web-components-as-integration-layer/overview.png)

*The host places tags and the browser wires up each team app.*

This lesson treats the custom element as the contract between teams. It covers mounting and styling and data. Then name clashes and tools and server rendering and lazy loading.

---

## 1. Understanding the Terms

The **Shadow DOM and Custom Elements** lesson covered the basics. Here is the vocabulary for integration.

- **Custom element:** A tag you register with `customElements.define` and back with your own code.
- **Contract:** The tag name plus its attributes and properties and events.
- **Attribute:** A string written in HTML such as `currency="INR"`.
- **Property:** A JavaScript field on the element that can hold any value.
- **CustomEvent:** A DOM event with a `detail` payload that the element dispatches.
- **Shadow root:** A private DOM tree attached to the element with its own styles.

> 💡 **Think of It Like This**
> 
> Think of the switchboard in an Indian home. The electrician fits a standard socket and you plug in a fan or a mixer or a phone charger.
> 
> The socket does not care who made the fan. It only cares that the plug has the right pins.
> 
> **The host page is the switchboard and the tag is the socket shape. Each team builds any appliance that fits those pins.**

---

## 2. The Tag Is the Contract

Teams agree on four things only.

![A two column grid pairing the tag name and attributes and properties and events with cart examples such as currency INR and an item added event](../images/web-components-as-integration-layer/contract.png)

*Data goes in through attributes and properties and comes out as events.*

The host never imports cart code. The cart team can swap React for Vue unnoticed. The **Communication Between Micro Frontends** lesson covers event design in depth.

```html
<cart-widget currency="INR"></cart-widget>
<script type="module">
  const cart = document.querySelector("cart-widget");
  cart.items = [{ sku: "MEKHELA-01", price: 4200, qty: 1 }];
  cart.addEventListener("item-added", (e) => updateBadge(e.detail.count));
</script>
```

---

## 3. Mounting a Framework App Inside

Lifecycle callbacks tell you when to start and stop the inner app.

```js
import { createRoot } from "react-dom/client";
import { Cart } from "./Cart.jsx";

class CartWidget extends HTMLElement {
  static observedAttributes = ["currency"];
  connectedCallback() {
    this.root = createRoot(this.attachShadow({ mode: "open" }));
    this.render();
  }
  attributeChangedCallback() {
    if (this.root) this.render();
  }
  disconnectedCallback() {
    this.root.unmount();
  }
  render() {
    this.root.render(<Cart currency={this.getAttribute("currency")} host={this} />);
  }
}
customElements.define("cart-widget", CartWidget);
```

Only names in `observedAttributes` trigger the change callback. Forget to unmount and the old app keeps its timers and listeners alive.

![The tag is placed and connectedCallback mounts a React root then a watched attribute change renders again and removal triggers disconnectedCallback to unmount](../images/web-components-as-integration-layer/lifecycle.png)

*Mount on connect and unmount on disconnect.*

---

## 4. Shadow DOM and Styling Trade Offs

Shadow DOM keeps team CSS from leaking in either direction.

Global resets and utility classes stop at the boundary. Fonts declared only inside a shadow root may not load in every browser so declare `@font-face` in the host. For theming expose CSS custom properties like `--brand-color` since they inherit through the boundary. To let the host style one inner button add `part="cta"` and the host writes `cart-widget::part(cta)`.

![A two column grid showing what stays outside the shadow root such as host CSS and fonts beside fixes like custom properties and the part selector](../images/web-components-as-integration-layer/shadow.png)

*Shadow DOM blocks styles by default and opens a few doors.*

---

## 5. Attributes Are Strings

This trips up almost every team in the first week.

An attribute can only hold text. Passing an array turns it into `[object Object]`. Pass arrays and objects and callbacks as properties.

> **Golden Rule**
> 
> Golden Rule: Strings go in attributes and everything else goes in properties. Results always come back as events.

---

## 6. Name Clashes and Versioned Tags

The custom element registry is global for the whole page.

A second `define` call with the same name throws an error. Two bundles carrying one shared widget hit it often. Guard with `customElements.get` before defining. When two versions must live together give them versioned names like `cart-widget-v2`. Scoped registries will ease the clash later.

---

## 7. Tools That Output Custom Elements

You rarely write the raw class by hand.

| Tool | How it helps |
|---|---|
| Lit | Small base class with reactive properties and fast templates. |
| Stencil | Compiler that outputs plain custom elements with lazy loading. |
| Angular Elements | Wraps an Angular component as a custom element. |
| Vue defineCustomElement | Turns a Vue component into a custom element class. |
| React 19 | Passes props as properties and listens to custom events on tags. |

Before React 19 every prop reached a custom element as a string.

---

## 8. Server Rendering and Accessibility

Two areas still need care.

Custom elements run in the browser so the server sends an empty tag. Declarative Shadow DOM fixes part of the gap. The server writes `template shadowrootmode="open"` inside the tag and the browser attaches it before scripts run. Lit and Stencil can produce that HTML.

For accessibility an `aria-labelledby` id cannot point across a shadow boundary. Keep labels and inputs in the same tree. Use `delegatesFocus` so focus lands on the inner control.

---

## 9. Loading the Script Lazily

A tag on the page costs nothing until its class is defined.

An undefined tag is a plain inline element. So the host can import the cart bundle only when the user opens the cart. The tag upgrades when the class arrives. Style `cart-widget:not(:defined)` with a fixed height to avoid layout shift.

---

## 10. A Real Story: The Silk Store Cart That Kept Polling

Sualkuchi in Assam is known for muga and pat silk woven on home looms. A local brand sells mekhela chadors online.

Founder Jyotirmoy Baishya wanted the new cart team to ship without touching the old Angular storefront. Developer Rimpi Medhi wrapped the React cart as a custom element with items as a JSON attribute. Then the offers page loaded a second cart bundle and the page crashed.

> 💡 **Step by Step**
> 
> - Lead Nilotpal Talukdar moved items from the attribute to a property.
> - Rimpi added a `customElements.get` guard before each define call.
> - The new cart shipped as `cart-widget-v2` next to the old one.
> - Nilotpal found old carts still polling stock after route changes.
> - Rimpi unmounted the React root inside `disconnectedCallback`.

![The silk store moved cart items to a property and used versioned tag names and unmounted on disconnect](../images/web-components-as-integration-layer/story.png)

*Three contract fixes made the cart widget safe to embed.*

Stock API calls fell by a third and the crash never returned.

---

## 11. Simulating the Contract in Node

This script fakes a tiny registry and element base class with lifecycle hooks and events. It also shows a duplicate define error and a versioned name. Node.js 18 is enough.

```js
const say = (line) => console.log(line);

class FakeEvent {
  constructor(type, detail) {
    this.type = type;
    this.detail = detail;
  }
}

class FakeElement {
  constructor() {
    this.attrs = new Map();
    this.listeners = new Map();
    this.isConnected = false;
  }
  setAttribute(name, value) {
    const old = this.attrs.has(name) ? this.attrs.get(name) : null;
    const next = String(value);
    this.attrs.set(name, next);
    const watched = this.constructor.observedAttributes || [];
    if (watched.includes(name) && this.attributeChangedCallback) {
      this.attributeChangedCallback(name, old, next);
    }
  }
  getAttribute(name) {
    return this.attrs.has(name) ? this.attrs.get(name) : null;
  }
  addEventListener(type, fn) {
    if (!this.listeners.has(type)) this.listeners.set(type, []);
    this.listeners.get(type).push(fn);
  }
  removeEventListener(type, fn) {
    const list = this.listeners.get(type) || [];
    this.listeners.set(type, list.filter((f) => f !== fn));
  }
  dispatchEvent(event) {
    for (const fn of this.listeners.get(event.type) || []) fn(event);
    return true;
  }
}

const registry = {
  defs: new Map(),
  define(name, ctor) {
    if (!/^[a-z][a-z0-9]*-[a-z0-9-]*$/.test(name)) {
      throw new Error(`"${name}" is not a valid custom element name`);
    }
    if (this.defs.has(name)) {
      throw new Error(`the name "${name}" has already been used with this registry`);
    }
    this.defs.set(name, ctor);
  },
  get(name) {
    return this.defs.get(name);
  },
};

const page = {
  children: [],
  createElement(name) {
    const Ctor = registry.get(name);
    const el = Ctor ? new Ctor() : new FakeElement();
    el.tagName = name;
    return el;
  },
  append(el) {
    this.children.push(el);
    el.isConnected = true;
    if (el.connectedCallback) el.connectedCallback();
  },
  remove(el) {
    this.children = this.children.filter((c) => c !== el);
    el.isConnected = false;
    if (el.disconnectedCallback) el.disconnectedCallback();
  },
};

class CartWidget extends FakeElement {
  static observedAttributes = ["currency"];
  constructor() {
    super();
    this._items = [];
    this.app = null;
  }
  set items(value) {
    this._items = value;
    say(`[cart] items property set with ${value.length} entries`);
    this.render();
  }
  get items() {
    return this._items;
  }
  attributeChangedCallback(name, oldValue, newValue) {
    say(`[cart] attribute ${name} changed from ${oldValue} to ${newValue}`);
    this.render();
  }
  connectedCallback() {
    this.app = { mounted: true, timers: 1 };
    say("[cart] connected so the inner app mounts");
    this.render();
  }
  disconnectedCallback() {
    this.app.timers = 0;
    this.app.mounted = false;
    this.app = null;
    say("[cart] disconnected so the inner app unmounts and timers stop");
  }
  render() {
    if (!this.isConnected) {
      say("[cart] not on the page yet so render waits");
      return;
    }
    const currency = this.getAttribute("currency") || "INR";
    const total = this._items.reduce((sum, i) => sum + i.price * i.qty, 0);
    say(`[cart] render ${this._items.length} items total ${currency} ${total}`);
  }
  addItem(item) {
    this._items = [...this._items, item];
    this.render();
    this.dispatchEvent(new FakeEvent("item-added", { sku: item.sku, count: this._items.length }));
  }
}

say("1. Cart team registers its element");
registry.define("cart-widget", CartWidget);
say(`   registry has: ${[...registry.defs.keys()].join(", ")}`);

say("2. Host creates the tag and sets an attribute before it is on the page");
const cart = page.createElement("cart-widget");
cart.setAttribute("currency", "INR");

say("3. Host places the tag on the page");
page.append(cart);

say("4. Host passes rich data as a property");
cart.items = [
  { sku: "MEKHELA-01", price: 4200, qty: 1 },
  { sku: "GAMOSA-07", price: 350, qty: 2 },
];

say("5. Host listens for the item-added event");
let badge = 0;
const onAdded = (e) => {
  badge = e.detail.count;
  say(`[host] heard item-added for ${e.detail.sku} so the badge shows ${badge}`);
};
cart.addEventListener("item-added", onAdded);
cart.addItem({ sku: "STOLE-03", price: 1800, qty: 1 });

say("6. A string attribute cannot carry objects");
const wrong = page.createElement("cart-widget");
wrong.setAttribute("data-items", [{ sku: "X" }]);
say(`   data-items attribute holds the text "${wrong.getAttribute("data-items")}"`);

say("7. Host leaves the route and removes the tag");
cart.removeEventListener("item-added", onAdded);
page.remove(cart);
say(`   app reference after removal: ${cart.app}`);

say("8. A second bundle tries to define the same name");
try {
  registry.define("cart-widget", class extends CartWidget {});
} catch (err) {
  say(`   error: ${err.message}`);
}

say("9. Version two ships under a versioned name");
class CartWidgetV2 extends CartWidget {}
registry.define("cart-widget-v2", CartWidgetV2);
say(`   registry has: ${[...registry.defs.keys()].join(", ")}`);

say("10. A name without a dash is rejected");
try {
  registry.define("cart", CartWidget);
} catch (err) {
  say(`   error: ${err.message}`);
}
```

Save it as contract.mjs and run `node contract.mjs` to see this output.

```plaintext
1. Cart team registers its element
   registry has: cart-widget
2. Host creates the tag and sets an attribute before it is on the page
[cart] attribute currency changed from null to INR
[cart] not on the page yet so render waits
3. Host places the tag on the page
[cart] connected so the inner app mounts
[cart] render 0 items total INR 0
4. Host passes rich data as a property
[cart] items property set with 2 entries
[cart] render 2 items total INR 4900
5. Host listens for the item-added event
[cart] render 3 items total INR 6700
[host] heard item-added for STOLE-03 so the badge shows 3
6. A string attribute cannot carry objects
   data-items attribute holds the text "[object Object]"
7. Host leaves the route and removes the tag
[cart] disconnected so the inner app unmounts and timers stop
   app reference after removal: null
8. A second bundle tries to define the same name
   error: the name "cart-widget" has already been used with this registry
9. Version two ships under a versioned name
   registry has: cart-widget, cart-widget-v2
10. A name without a dash is rejected
   error: "cart" is not a valid custom element name
```

Render waited for the connect. The array attribute became useless text and the second define failed.

---

## 12. Common Mistakes

These mistakes break the contract between teams.

- **Objects in attributes.** They arrive as `[object Object]` text.
- **No unmount on disconnect.** Old apps keep timers and memory alive.
- **Defining without a guard.** A second bundle throws and stops the page.
- **Expecting global CSS inside.** Shadow roots block it so expose custom properties.
- **Labels across the boundary.** Screen readers lose the link between label and input.

---

## 13. Interview Questions

These come up when interviewers ask for a framework neutral join.

| Question | Short Answer |
|---|---|
| Why use web components between micro frontends? | The tag is a browser standard contract that works with any framework. |
| How does data flow? | Attributes and properties go in and CustomEvents come out. |
| Where do you mount a React app? | In connectedCallback and unmount it in disconnectedCallback. |
| How do you theme a shadow root? | CSS custom properties and the part selector. |
| What if two versions load? | Guard the define call and use versioned tag names. |

---

## 14. Quick Revision

Here is the lesson in a few lines.

- Each team ships its micro frontend as a custom element.
- The contract is the tag name and inputs and output events.
- Mount on connect and unmount on disconnect.
- Shadow DOM isolates CSS and theming uses custom properties and parts.
- Pass rich data as properties because attributes are strings.
- Guard define calls and version tag names.
- Use Declarative Shadow DOM for server HTML and load scripts lazily.

The next lesson **Server Side Composition** joins team fragments on the server before the page reaches the browser.
