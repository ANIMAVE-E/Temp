# App Shell for Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/app-shell-for-micro-frontends

Earlier lessons joined team apps in many ways. **Module Federation** joined code and **Server Side Composition** joined HTML on the server. Someone still has to hold the page together in the browser. That holder is the app shell.

![A user opens a URL and the shell reads the remote manifest then finds the matching route prefix and mounts the orders app in a slot while the header and nav stay](../images/app-shell-for-micro-frontends/overview.png)

*The shell picks the right team app for each URL and keeps the frame steady.*

This lesson covers what the shell owns and why it should stay thin. Then the mount contract and `single-spa`. Then preloading and protecting the shell from failure.

---

## 1. Understanding the Terms

These words come up in every app shell design.

- **App shell:** The host app that loads first and owns the frame. Also called the container.
- **Slot:** The DOM element where the active team app is drawn.
- **Route table:** A map from URL prefixes to team apps.
- **Remote manifest:** A JSON file that lists each app with its bundle URL and version.
- **Mount contract:** The functions every team app must export so the shell can start and stop it.
- **Activity function:** A small check that says if an app should be active for the current URL.

> 💡 **Think of It Like This**
> 
> Think of a wedding pandal in a small town. The tent owner puts up the frame and the lights and the entry gate.
> 
> The caterer and the mehendi artist and the band each bring their own setup. When the band leaves they take their wires with them so the next group finds a clean stage.
> 
> **The tent owner is the shell. Each vendor is a team app and taking the wires along is unmount.**

---

## 2. What the Shell Owns

The shell owns only what every page shares.

![A two column grid where the shell owns layout and routing and auth bootstrap and shared services while each team owns its screens and routes and business rules and cleanup](../images/app-shell-for-micro-frontends/owns.png)

*The shell holds the frame and the teams hold the features.*

At startup the shell restores the session once and passes the user down. It also passes shared services like a logger and an analytics client and feature flags. Teams use these through props instead of building their own copies.

While a team bundle downloads the shell shows a skeleton in the slot.

---

## 3. Keep the Shell Thin

A fat shell turns into a new monolith.

The shell should hold no business logic. A platform team owns it and deploys it rarely. Every shell deploy touches every page. So a change that one team needs belongs in that team app.

> **Golden Rule**
> 
> Golden Rule: If only one team needs a piece of code then it does not belong in the shell.

---

## 4. The Mount Contract

The shell knows nothing about React or Vue inside each app. It only knows a contract.

```js
export function mount(el, props) {
  const onResize = () => render(el, props);
  window.addEventListener("resize", onResize);
  const timer = setInterval(() => refresh(props), 30000);
  el.__cleanup = () => {
    window.removeEventListener("resize", onResize);
    clearInterval(timer);
  };
  render(el, props);
}

export function unmount(el) {
  el.__cleanup();
  el.innerHTML = "";
}
```

Unmount must undo everything mount started. A listener left behind keeps the old app alive in memory. A timer left behind keeps calling APIs for a screen nobody sees.

---

## 5. A Framework for the Lifecycle

You do not have to build this from scratch.

`single-spa` is a known framework for app shells. Each registered app exports `bootstrap` and `mount` and `unmount`. You register it with an activity function such as a check that the path starts with /orders. On every URL change the framework calls each activity function and mounts or unmounts apps to match.

![The shell loads a bundle once and runs bootstrap then checks the activity function and mounts the app when it returns true or unmounts it when it returns false and checks again on the next URL change](../images/app-shell-for-micro-frontends/lifecycle.png)

*Bootstrap runs once and mount and unmount follow the URL.*

---

## 6. The Manifest and Preloading

The shell should not hard code bundle URLs.

```js
export const manifest = {
  "catalogue": { "prefix": "/paintings", "url": "https://cdn.example.in/catalogue/4.2.0/app.js" },
  "orders": { "prefix": "/orders", "url": "https://cdn.example.in/orders/2.7.1/app.js" }
};
```

The shell fetches this file at startup with a short cache time. A team ships a new version by updating its own line and the shell needs no redeploy.

The manifest also helps with preloading. When a user lands on the catalogue the orders app is the likely next stop. The shell can add a prefetch hint for that bundle during idle time or when the user hovers on the Orders link.

---

## 7. Protecting the Single Point of Failure

Every page passes through the shell. If it breaks then everything breaks.

![The shell calls mount for the offers app and if mount throws or times out a fallback card with a retry button shows and in both cases the header and nav keep working](../images/app-shell-for-micro-frontends/failure.png)

*A broken team app must never take the frame down with it.*

| Risk | Protection |
|---|---|
| A team app throws during mount | Wrap each mount in an error boundary with fallback UI. |
| A bundle never finishes loading | Add a timeout and show a retry card. |
| The manifest request fails | Keep a last known good copy in local storage. |
| A bad shell deploy | Small shell code with canary releases and fast rollback. |

---

## 8. A Real Story: The Painting Store That Got Slower Every Visit

Nirmal in Telangana is known for its paintings and wooden toys. A local startup sells them online.

Founder Sathaiah Pittala split the site between four teams. Developer Manasa Kodari built an app shell that mounted the catalogue and orders and artisan board and offers apps. Soon sellers said the tab got slower the longer they used it.

> 💡 **Step by Step**
> 
> - Lead Rajender Bollam opened the memory panel and found many resize listeners.
> - Manasa saw the artisan board unmount never removed its listener.
> - She made the shell log a warning when listeners remained after unmount.
> - Then a bad offers release threw an error and blanked the whole page.
> - Rajender wrapped every mount in an error boundary with a fallback card.
> - The team moved price logic out of the shell and cut shell deploys to one a month.

![The Nirmal art store fixed the artisan board cleanup and added an error boundary for the offers app and moved price logic out of the shell](../images/app-shell-for-micro-frontends/story.png)

*Three fixes made the shell steady and lean.*

Sellers stopped reporting slow tabs. A later offers bug showed only a small card while orders kept flowing.

---

## 9. Simulating an App Shell in Node

This script fakes a shell with four apps. The artisans app forgets cleanup and the offers app throws during mount. Node.js 18 is enough.

```js
const manifest = {
  apps: [
    { name: "catalogue", prefix: "/paintings", version: "4.2.0" },
    { name: "orders", prefix: "/orders", version: "2.7.1" },
    { name: "artisans", prefix: "/artisans", version: "1.9.0" },
    { name: "offers", prefix: "/offers", version: "0.3.0" },
  ],
};

const openListeners = new Map();

function fakeWindow(owner) {
  return {
    on(event) {
      const key = `${owner}:${event}`;
      openListeners.set(key, (openListeners.get(key) || 0) + 1);
    },
    off(event) {
      const key = `${owner}:${event}`;
      const left = (openListeners.get(key) || 0) - 1;
      if (left > 0) openListeners.set(key, left);
      else openListeners.delete(key);
    },
  };
}

const registry = {
  catalogue: {
    mount(el, props) {
      fakeWindow("catalogue").on("scroll");
      el.html = `Catalogue for ${props.user}`;
    },
    unmount(el) {
      fakeWindow("catalogue").off("scroll");
      el.html = "";
    },
  },
  orders: {
    mount(el, props) {
      fakeWindow("orders").on("message");
      el.html = `Orders of ${props.user}`;
    },
    unmount(el) {
      fakeWindow("orders").off("message");
      el.html = "";
    },
  },
  artisans: {
    mount(el, props) {
      fakeWindow("artisans").on("resize");
      el.html = `Artisan board for ${props.user}`;
    },
    unmount(el) {
      el.html = "";
    },
  },
  offers: {
    mount() {
      throw new Error("offers.config is undefined");
    },
    unmount(el) {
      el.html = "";
    },
  },
};

function createShell(manifest, registry) {
  const el = { html: "" };
  const props = { user: "manasa", logger: (m) => console.log(`  log  ${m}`) };
  let current = null;

  function match(path) {
    return manifest.apps.find((a) => path === a.prefix || path.startsWith(a.prefix + "/"));
  }

  function leaksOf(name) {
    return [...openListeners.entries()].filter(([k]) => k.startsWith(name + ":"));
  }

  function unmountCurrent() {
    if (!current) return;
    registry[current].unmount(el);
    const leaks = leaksOf(current);
    if (leaks.length) {
      const list = leaks.map(([k, n]) => `${k} x${n}`).join(", ");
      props.logger(`LEAK after unmount of ${current}: ${list}`);
    }
    current = null;
  }

  function navigate(path) {
    console.log(`GO ${path}`);
    const app = match(path);
    const name = app ? app.name : null;
    if (name && name === current) {
      console.log(`  keep ${name} mounted`);
      return;
    }
    unmountCurrent();
    if (!app) {
      el.html = "Page not found";
      console.log(`  view "${el.html}"`);
      return;
    }
    try {
      registry[name].mount(el, props);
      current = name;
      console.log(`  mount ${name}@${app.version}`);
    } catch (err) {
      el.html = `Section ${name} is down. Header and nav still work.`;
      props.logger(`error in ${name}: ${err.message}`);
    }
    console.log(`  view "${el.html}"`);
  }

  return { navigate };
}

console.log(`manifest: ${manifest.apps.map((a) => `${a.prefix} -> ${a.name}`).join(" | ")}`);
const shell = createShell(manifest, registry);
const visits = ["/paintings", "/paintings/peacock-12", "/orders", "/artisans", "/paintings", "/artisans", "/orders", "/offers", "/orders", "/help"];
for (const path of visits) shell.navigate(path);
const total = [...openListeners.values()].reduce((s, n) => s + n, 0);
console.log(`open listeners at end: ${total}`);
for (const [k, n] of openListeners) console.log(`  ${k} x${n}`);
```

Save it as shell.mjs and run `node shell.mjs` to see this output.

```plaintext
manifest: /paintings -> catalogue | /orders -> orders | /artisans -> artisans | /offers -> offers
GO /paintings
  mount catalogue@4.2.0
  view "Catalogue for manasa"
GO /paintings/peacock-12
  keep catalogue mounted
GO /orders
  mount orders@2.7.1
  view "Orders of manasa"
GO /artisans
  mount artisans@1.9.0
  view "Artisan board for manasa"
GO /paintings
  log  LEAK after unmount of artisans: artisans:resize x1
  mount catalogue@4.2.0
  view "Catalogue for manasa"
GO /artisans
  mount artisans@1.9.0
  view "Artisan board for manasa"
GO /orders
  log  LEAK after unmount of artisans: artisans:resize x2
  mount orders@2.7.1
  view "Orders of manasa"
GO /offers
  log  error in offers: offers.config is undefined
  view "Section offers is down. Header and nav still work."
GO /orders
  mount orders@2.7.1
  view "Orders of manasa"
GO /help
  view "Page not found"
open listeners at end: 2
  artisans:resize x2
```

The leak grows by one on each visit to the artisan board. The offers crash shows a fallback and the next page works.

---

## 10. Common Mistakes

These show up in most first shell designs.

- **Business logic in the shell.** Every small change now needs a shell deploy.
- **Unmount that only clears the DOM.** Listeners and timers keep running in the background.
- **No error boundary per app.** One bad release blanks every page.
- **Hard coded bundle URLs.** Each team release forces a shell release.
- **Each app restoring the session.** One page runs several login checks.

---

## 11. Interview Questions

These come up when an interviewer asks how team apps share one page in the browser.

| Question | Short Answer |
|---|---|
| What does an app shell own? | Layout and routing and mounting and auth bootstrap and shared services. |
| Why keep the shell thin? | Every shell deploy touches every page and slows all teams. |
| What must each app export? | A mount function and an unmount function that cleans up. |
| What is an activity function? | A check that says if an app should be active for the URL. |
| How do you protect the shell? | Error boundaries and timeouts and a cached manifest. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- The shell holds the frame and mounts one team app per URL prefix.
- It boots auth once and passes shared services down as props.
- Keep it thin with no business logic and rare deploys.
- Every app exports mount and unmount and unmount must clean up everything.
- `single-spa` gives bootstrap and mount and unmount with activity functions.
- Read bundle URLs from a remote manifest and preload the likely next app.
- Guard every mount with an error boundary and a timeout.

The next lesson **Shared Dependencies and Routing** looks at how apps share libraries and agree on URLs.
