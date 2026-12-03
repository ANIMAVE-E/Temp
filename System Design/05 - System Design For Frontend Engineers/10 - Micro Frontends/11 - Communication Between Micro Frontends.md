# Communication Between Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/communication-between-micro-frontends

The **Shared Dependencies and Routing** lesson left each team with its own app and its own URL space. Now the cart app adds an item and the header in another app must show the new count. How should two team apps talk without becoming one tangled app again?

![The cart app adds an item and publishes a small versioned event that the bus checks against a schema before the header updates its count and the recs app shows matching picks](../images/communication-between-micro-frontends/overview.png)

*One app announces a fact and others react to it.*

This lesson covers the low coupling rule and the options ranked from loose to tight. Then event contracts and late subscribers. Then cleanup and debugging.

---

## 1. Understanding the Terms

These words come up whenever team apps share data.

- **Coupling:** How much one app must know about another app to work.
- **Event bus:** A small object where apps publish events and others subscribe by name.
- **Contract:** The agreed event name and version and payload shape between teams.
- **Sticky event:** An event whose last value is kept and replayed to late subscribers.
- **BroadcastChannel:** A browser API that sends messages to other tabs of the same origin.

> 💡 **Think of It Like This**
> 
> Think of a joint family house in Indore during a wedding week.
> 
> Nobody opens another person's suitcase. They write the guest count on the door board and call out news from the courtyard. Elders hand each person a task list in the morning. Only the house keys sit in one shared drawer.
> 
> **The door board is the URL and the courtyard call is an event. The task list is props from the shell and the key drawer is a shared store.**

---

## 2. The Rule of Low Coupling

Teams talk through small explicit contracts and never reach into each other's state.

If the header reads `window.cartApp.store.items` then the cart team can never rename that field. Both apps now ship together. A contract says what is promised and hides the rest.

> **Golden Rule**
> 
> Golden Rule: Share facts through a contract and keep your own state hidden.

---

## 3. The Options From Loose to Tight

Pick the loosest option that solves the problem.

![A grid that ranks URL params as loosest then CustomEvents or a typed bus then BroadcastChannel then props from the shell and finally a shared store as the tightest option for user or cart count](../images/communication-between-micro-frontends/ladder.png)

*Move down this list only when the option above cannot do the job.*

The URL is shared state every app can already read. A filter like `?size=M` survives refresh and sharing. **Iframe Based Integration** used `postMessage` across frames. **Web Components as Integration Layer** fired CustomEvents out of one element. Here events go on `window` or a typed bus for any app.

BroadcastChannel covers other tabs. A logout in one tab can clear every open tab. Props passed by the shell at mount suit inputs known up front like locale. A shared store couples everyone to one shape. Keep it for truly global things like the user and the cart count.

---

## 4. Event Contracts

An event is a public API and deserves the same care.

![A grid listing the parts of an event contract which are a prefixed name and a version number and a payload schema and a sticky flag with an example for each](../images/communication-between-micro-frontends/contract.png)

*Name and version and schema make an event safe to change.*

Keep the names and types in a shared types package such as `@shop/events`.

```typescript
export type CartItemAddedV1 = { sku: string; count: number };
export type CartItemAddedV2 = CartItemAddedV1 & { priceInPaise: number };

export type ShopEvents = {
  "cart:item-added": { 1: CartItemAddedV1; 2: CartItemAddedV2 };
};
```

Types catch mistakes at build time. A runtime schema check still matters because apps deploy at different times. When the cart team ships v2 the header keeps working on v1 fields and reads the price only after a version check.

---

## 5. Late Subscribers and Cleanup

Apps load at different speeds so some events fire before anyone listens.

![The header app mounts late and subscribes to the cart event then the bus replays the last cart count and new events arrive until unmount calls the unsubscribe function](../images/communication-between-micro-frontends/lifecycle.png)

*Replay fixes late listeners and unsubscribe fixes leaks.*

A plain event is gone once fired. For state like the cart count the bus keeps the last value and replays it on subscribe. Do not replay one time actions like a toast because the user would see it twice.

Each subscribe call returns an unsubscribe function. Call it in the unmount hook from **App Shell for Micro Frontends**. A forgotten listener leaks memory and runs handlers for an app that is gone.

---

## 6. Chatty Apps and Debugging

Lots of messages between two apps is a design smell.

If checkout and cart exchange ten events to finish one action then the split is wrong. Those screens belong to one domain and probably to one team. Merge them or move the boundary.

For debugging the bus should log every publish and rejection and subscribe call with the app name. A local storage flag can switch it on in production.

---

## 7. A Real Story: The Block Print Store With a Lying Cart

Bagru near Jaipur is known for hand block printing with natural dyes. A small brand there sells printed bedsheets and dupattas online.

Founder Ramkishan Meghwal split the site into catalogue and cart and header apps. Developer Kirti Sodani wired them with raw CustomEvents. Buyers soon said the header showed zero items while the cart page showed three.

> 💡 **Step by Step**
> 
> - Lead Kanhaiya Bhardwaj logged every event and saw the cart publish before the header loaded.
> - Kirti built a small bus that kept the last cart count and replayed it on subscribe.
> - The logs then showed a catalogue release sending the count as text.
> - Kanhaiya added a schema per event name and version in a shared types package.
> - Kirti found the old recs listener still firing after its app unmounted.
> - Every app now calls its unsubscribe function inside unmount.

![The Bagru store fixed a header showing zero with sticky replay and stopped text counts with a schema check and removed old listeners on unmount](../images/communication-between-micro-frontends/story.png)

*Three small fixes made the header and cart agree again.*

Support tickets about wrong counts stopped within a week.

---

## 8. Building a Typed Event Bus in Node

This script runs a small bus with schemas per version and sticky replay and unsubscribe. Node.js 18 is enough.

```js
const schemas = {
  "cart:item-added": {
    1: { sticky: true, fields: { sku: "string", count: "number" } },
    2: { sticky: true, fields: { sku: "string", count: "number", priceInPaise: "number" } },
  },
};

function createBus() {
  const subs = new Map();
  const last = new Map();
  const log = [];

  function validate(name, version, payload) {
    const spec = schemas[name]?.[version];
    if (!spec) return `unknown event ${name} v${version}`;
    for (const [key, type] of Object.entries(spec.fields)) {
      if (typeof payload[key] !== type) return `field ${key} must be ${type}`;
    }
    return null;
  }

  function publish(from, name, version, payload) {
    const error = validate(name, version, payload);
    if (error) {
      log.push(`REJECT ${from} ${name} v${version}: ${error}`);
      return false;
    }
    const event = { name, version, payload };
    if (schemas[name][version].sticky) last.set(name, event);
    const list = subs.get(name) || [];
    log.push(`PUBLISH ${from} ${name} v${version} to ${list.length} listener(s)`);
    for (const s of list) s.handler(event);
    return true;
  }

  function subscribe(app, name, handler, { replay = true } = {}) {
    const entry = { app, handler };
    if (!subs.has(name)) subs.set(name, []);
    subs.get(name).push(entry);
    log.push(`SUBSCRIBE ${app} ${name}`);
    if (replay && last.has(name)) {
      log.push(`REPLAY ${name} to ${app}`);
      handler(last.get(name));
    }
    return () => {
      subs.set(name, subs.get(name).filter((s) => s !== entry));
      log.push(`UNSUBSCRIBE ${app} ${name}`);
    };
  }

  return { publish, subscribe, log };
}

const bus = createBus();
const screens = { header: "Cart (0)", recs: "no picks yet" };

console.log("Step 1: cart app adds two items before the header exists");
bus.publish("cart", "cart:item-added", 1, { sku: "BAG-11", count: 1 });
bus.publish("cart", "cart:item-added", 1, { sku: "DUP-04", count: 2 });

console.log("Step 2: header mounts late and reads the sticky count");
const offHeader = bus.subscribe("header", "cart:item-added", (e) => {
  const extra = e.version >= 2 ? ` worth Rs ${e.payload.priceInPaise / 100}` : "";
  screens.header = `Cart (${e.payload.count})${extra}`;
});
console.log(`  header shows ${screens.header}`);

console.log("Step 3: recs app subscribes too");
const offRecs = bus.subscribe("recs", "cart:item-added", (e) => {
  screens.recs = `picks for ${e.payload.sku}`;
});
console.log(`  recs shows ${screens.recs}`);

console.log("Step 4: a bad payload with count as text");
const ok = bus.publish("cart", "cart:item-added", 1, { sku: "RUG-02", count: "3" });
console.log(`  accepted ${ok} and header still shows ${screens.header}`);

console.log("Step 5: cart ships v2 with a price field");
bus.publish("cart", "cart:item-added", 2, { sku: "RUG-02", count: 3, priceInPaise: 249900 });
console.log(`  header shows ${screens.header}`);

console.log("Step 6: recs unmounts and cleans up");
offRecs();
bus.publish("cart", "cart:item-added", 2, { sku: "MAT-09", count: 4, priceInPaise: 329900 });
console.log(`  header shows ${screens.header}`);
console.log(`  recs still shows ${screens.recs}`);

console.log("Step 7: unknown version is refused");
bus.publish("cart", "cart:item-added", 3, { sku: "MAT-09", count: 4 });

offHeader();
console.log("");
console.log("Event log");
bus.log.forEach((line, i) => console.log(`${String(i + 1).padStart(2, "0")} ${line}`));
```

Save it as bus.mjs and run `node bus.mjs` to see this output.

```plaintext
Step 1: cart app adds two items before the header exists
Step 2: header mounts late and reads the sticky count
  header shows Cart (2)
Step 3: recs app subscribes too
  recs shows picks for DUP-04
Step 4: a bad payload with count as text
  accepted false and header still shows Cart (2)
Step 5: cart ships v2 with a price field
  header shows Cart (3) worth Rs 2499
Step 6: recs unmounts and cleans up
  header shows Cart (4) worth Rs 3299
  recs still shows picks for RUG-02
Step 7: unknown version is refused

Event log
01 PUBLISH cart cart:item-added v1 to 0 listener(s)
02 PUBLISH cart cart:item-added v1 to 0 listener(s)
03 SUBSCRIBE header cart:item-added
04 REPLAY cart:item-added to header
05 SUBSCRIBE recs cart:item-added
06 REPLAY cart:item-added to recs
07 REJECT cart cart:item-added v1: field count must be number
08 PUBLISH cart cart:item-added v2 to 2 listener(s)
09 UNSUBSCRIBE recs cart:item-added
10 PUBLISH cart cart:item-added v2 to 1 listener(s)
11 REJECT cart cart:item-added v3: unknown event cart:item-added v3
12 UNSUBSCRIBE header cart:item-added
```

The header joins late and still shows two items. The text count is rejected and v2 adds a price. After unsubscribe the recs app no longer reacts.

---

## 9. Common Mistakes

These show up in most first designs.

- **Reading another app's store directly.** Any rename on their side breaks your app.
- **Events without versions.** One payload change breaks every listener at once.
- **A shared store for everything.** All teams end up tied to one release.
- **No replay for state events.** Slow apps show stale counts.
- **Skipping unsubscribe.** Old handlers leak memory and fire twice.

---

## 10. Interview Questions

These come up when an interviewer asks how team apps share data.

| Question | Short Answer |
|---|---|
| How should two team apps talk? | Through small versioned contracts and never through each other's state. |
| Which option is loosest? | The URL and query params since every app can read them. |
| When is a shared store fine? | Only for truly global data like the user or the cart count. |
| How do late apps get state? | Sticky events keep the last value and replay it on subscribe. |
| What does heavy messaging tell you? | The domain split is wrong and the boundary should move. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Teams share facts through contracts and hide their own state.
- Prefer URL params then events then BroadcastChannel then props.
- Use a shared store only for the user or the cart count.
- Every event has a name and a version and a schema in a shared package.
- Sticky events replay the last value to late subscribers.
- Unsubscribe on unmount and log events to debug.
- Chatty apps mean the split needs another look.

The next lesson **Shared Design System Across Teams** looks at keeping every team app looking like one product.
