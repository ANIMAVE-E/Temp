# Iframe Based Integration

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/iframe-based-integration

**Runtime Integration with Module Federation** put remote code straight into the host page. Iframes go the other way. Each micro frontend lives on its own URL and the host shows it inside a frame. Nothing is shared unless you send it on purpose.

![The host shell draws its header and menu then embeds an orders frame and a dealer frame from their own URLs and talks to them through postMessage](../images/iframe-based-integration/overview.png)

*Each app runs in its own frame and speaks only through messages.*

This lesson covers isolation and fit and cost. Then safe messages and security headers and cookies. It ends with sizing and URL sync.

---

## 1. Understanding the Terms

A few words come up in every iframe discussion.

- **Host:** The outer page that owns the layout and embeds the frames.
- **Frame:** An `iframe` element that loads a full page from another URL.
- **Origin:** The scheme and host and port of a URL such as `https://orders.toys.in`.
- **postMessage:** The browser API that sends data between windows of any origin.
- **sandbox:** An attribute that strips powers from framed code unless you allow them back.
- **Same site:** Two URLs that share a registrable domain like `toys.in`.

> 💡 **Think of It Like This**
> 
> Think of a bank branch with glass cabins. The cashier and the loan officer each sit in their own cabin with their own drawer and their own rules.
> 
> You never reach inside a cabin. You pass a slip through a small window and the cashier checks who sent it before acting.
> 
> **The branch is the host and each cabin is a frame. The slip window is postMessage.**

---

## 2. Why the Isolation Is So Strong

A frame is a separate browsing context with its own window and document.

- **Own JavaScript globals.** The frame has its own `window` and its own copy of every library.
- **No CSS leaks.** Styles in the frame cannot touch the host and host styles cannot reach in.
- **Crashes stay inside.** An error in the orders app leaves the host and other frames running.
- **Any stack.** One frame can run React 16 while another runs Angular or plain jQuery.

---

## 3. Where Iframes Fit and What They Cost

Iframes shine when isolation matters more than polish.

![A two column grid listing where iframes fit such as legacy apps and payment pages beside costs such as duplicate frameworks and trapped modals](../images/iframe-based-integration/fit.png)

*Iframes trade a smooth experience for hard walls.*

Every frame starts its own framework so startup is slower and memory grows. A frame has no idea how tall its content is. Shared links and the back button only see the host URL. Focus moves oddly and screen readers need a `title` on every frame. A modal inside a frame cannot cover the host header.

> **Golden Rule**
> 
> Golden Rule: Pick iframes for code you do not trust or cannot change. For your own product screens the cost in speed and feel is usually too high.

---

## 4. Talking Through postMessage

The host and frames share nothing so every exchange is a message.

```js
const ALLOWED = new Set(["https://orders.toys.in"]);

window.addEventListener("message", (event) => {
  if (!ALLOWED.has(event.origin)) return;
  const msg = event.data;
  if (msg?.type === "resize" && Number.isInteger(msg.height)) {
    frame.style.height = msg.height + "px";
  }
});

frame.contentWindow.postMessage({ type: "init", theme: "light" }, "https://orders.toys.in");
```

Any window can post to yours. So check `event.origin` against an allow list and validate the data shape. When sending name the target origin instead of a star. The **Communication Between Micro Frontends** lesson goes further.

![An incoming message is dropped when its origin is not allowed or its data does not match a known type and otherwise the handler runs](../images/iframe-based-integration/messages.png)

*Check the origin first and the schema second.*

---

## 5. Sandbox and Clickjacking Headers

Security works in both directions.

For untrusted code add `sandbox` and allow back only what it needs like `allow-scripts allow-forms`. The `allow` attribute controls features like camera or `payment`. When your own app is framed send `Content-Security-Policy: frame-ancestors https://toys.in` so only your host can embed it. Older browsers read `X-Frame-Options` instead. This stops clickjacking.

![Four iframe risks paired with guards such as the sandbox attribute and frame ancestors and origin checks and same site subdomains](../images/iframe-based-integration/guards.png)

*Each risk has a header or attribute that guards it.*

---

## 6. Cookies in Cross Site Frames

Browsers now treat cookies inside third party frames very differently.

Safari and Firefox block cookies in cross site frames out of the box. Chrome partitions storage per top level site. A frame from `orders.otherbrand.com` inside `toys.in` may look logged out. Serve frames from a subdomain like `orders.toys.in` so they stay same site. The **Shared Authentication and Session** lesson covers the details.

---

## 7. Auto Resizing and URL Sync

Two small helpers remove most of the clunky feel.

```js
new ResizeObserver(() => {
  parent.postMessage({ type: "resize", height: document.body.scrollHeight }, "https://toys.in");
}).observe(document.body);

window.addEventListener("popstate", () => {
  parent.postMessage({ type: "navigate", path: location.pathname }, "https://toys.in");
});
```

The frame reports its height and its route changes. The host grows the frame and updates its own URL with `history.replaceState`. On a fresh load the host passes the inner path in the frame `src` so shared links land on the right screen.

---

## 8. A Real Story: The Lacquer Toy Portal With Two Scroll Bars

Etikoppaka in Andhra Pradesh is known for bright lacquer wooden toys. A local brand sells them to shops through a dealer portal.

Founder Suryanarayana Addepalli wanted the old invoice tool inside the new React portal. Developer Hemalatha Kollipara framed it from its own domain in a fixed box. Dealers saw two scroll bars and lost logins on iPhones. Shared invoice links opened the dashboard.

> 💡 **Step by Step**
> 
> - Lead Rambabu Chintalapudi moved the invoice tool to a subdomain of the store.
> - Logins on iPhones started working because the frame was now same site.
> - Hemalatha added a ResizeObserver that posted the page height to the host.
> - The frame reported each route and the host wrote it into its own URL.
> - Rambabu added an origin allow list and a `frame-ancestors` header.

![The toy portal moved its framed invoice tool to a subdomain with auto height and URL sync](../images/iframe-based-integration/story.png)

*Three small fixes made the frame feel like part of the portal.*

Support calls about invoices dropped from about twenty a week to two.

---

## 9. Simulating Frames and Messages in Node

This script fakes a host and two framed apps on a small message bus. The host accepts only allow listed origins with a valid type. It handles a resize and a navigation that updates the host URL. Node.js 18 is enough with no packages.

```js
const HOST_ORIGIN = "https://toys.example.in";
const ALLOWED = new Set(["https://orders.toys.example.in", "https://dealers.toys.example.in"]);
const TYPES = {
  resize: (d) => Number.isInteger(d.height) && d.height > 0 && d.height < 5000,
  navigate: (d) => typeof d.path === "string" && d.path.startsWith("/"),
  ready: () => true,
};

const log = [];
const say = (line) => log.push(line);

const bus = {
  queue: [],
  post(fromOrigin, toOrigin, data) {
    this.queue.push({ origin: fromOrigin, target: toOrigin, data });
  },
  flush(listeners) {
    let tick = 0;
    while (this.queue.length) {
      const msg = this.queue.shift();
      tick += 1;
      const listener = listeners[msg.target];
      if (listener) listener({ origin: msg.origin, data: msg.data }, tick);
    }
  },
};

const host = {
  url: "/shop",
  frames: {
    "https://orders.toys.example.in": { id: "orders", height: 150 },
    "https://dealers.toys.example.in": { id: "dealers", height: 150 },
  },
  rejected: 0,
  onMessage(event, tick) {
    const t = String(tick).padStart(2, "0");
    if (!ALLOWED.has(event.origin)) {
      host.rejected += 1;
      say(`[${t}] REJECT origin ${event.origin} not in allow list`);
      return;
    }
    const data = event.data;
    const check = data && TYPES[data.type];
    if (!check || !check(data)) {
      host.rejected += 1;
      say(`[${t}] REJECT bad message from ${event.origin} ${JSON.stringify(data)}`);
      return;
    }
    const frame = host.frames[event.origin];
    if (data.type === "ready") {
      say(`[${t}] ${frame.id} frame is ready`);
      bus.post(HOST_ORIGIN, event.origin, { type: "init", theme: "light" });
    } else if (data.type === "resize") {
      say(`[${t}] ${frame.id} height ${frame.height}px to ${data.height}px`);
      frame.height = data.height;
    } else if (data.type === "navigate") {
      const next = `/shop/${frame.id}${data.path}`;
      say(`[${t}] ${frame.id} navigated so host URL ${host.url} to ${next}`);
      host.url = next;
    }
  },
};

const makeFrame = (name) => ({
  onMessage(event, tick) {
    const t = String(tick).padStart(2, "0");
    if (event.origin !== HOST_ORIGIN) {
      say(`[${t}] ${name} ignores message from ${event.origin}`);
      return;
    }
    say(`[${t}] ${name} got ${event.data.type} with theme ${event.data.theme}`);
  },
});

const listeners = {
  [HOST_ORIGIN]: host.onMessage,
  "https://orders.toys.example.in": makeFrame("orders").onMessage,
  "https://dealers.toys.example.in": makeFrame("dealers").onMessage,
};

bus.post("https://orders.toys.example.in", HOST_ORIGIN, { type: "ready" });
bus.post("https://dealers.toys.example.in", HOST_ORIGIN, { type: "ready" });
bus.post("https://orders.toys.example.in", HOST_ORIGIN, { type: "resize", height: 640 });
bus.post("https://evil.example.com", HOST_ORIGIN, { type: "navigate", path: "/login" });
bus.post("https://dealers.toys.example.in", HOST_ORIGIN, { type: "resize", height: "tall" });
bus.post("https://dealers.toys.example.in", HOST_ORIGIN, { type: "navigate", path: "/invoices/42" });
bus.post("https://dealers.toys.example.in", HOST_ORIGIN, { type: "deleteAll" });
bus.flush(listeners);

say("--- summary ---");
for (const f of Object.values(host.frames)) say(`${f.id.padEnd(8)} height ${f.height}px`);
say(`host URL ${host.url}`);
say(`rejected ${host.rejected} messages`);
console.log(log.join("\n"));
```

Save it as frames.mjs and run `node frames.mjs` to see this output.

```plaintext
[01] orders frame is ready
[02] dealers frame is ready
[03] orders height 150px to 640px
[04] REJECT origin https://evil.example.com not in allow list
[05] REJECT bad message from https://dealers.toys.example.in {"type":"resize","height":"tall"}
[06] dealers navigated so host URL /shop to /shop/dealers/invoices/42
[07] REJECT bad message from https://dealers.toys.example.in {"type":"deleteAll"}
[08] orders got init with theme light
[09] dealers got init with theme light
--- summary ---
orders   height 640px
dealers  height 150px
host URL /shop/dealers/invoices/42
rejected 3 messages
```

The evil origin is dropped before its data is read. A text height and an unknown type fail the schema check. The dealer frame moved to invoice 42 and the host URL followed.

---

## 10. Common Mistakes

These mistakes turn strong walls into open doors or clumsy screens.

- **Skipping the origin check.** Any page can send commands to your host.
- **Posting with a star target.** Private data can reach whatever page now sits in the frame.
- **No `frame-ancestors` header.** Other sites can frame your app for clickjacking.
- **Frames on a different site.** Cookies get blocked and users look logged out.
- **Fixed frame heights.** Content gets cut off or shows two scroll bars.

---

## 11. Interview Questions

These come up when the interviewer asks for the most isolated way to join apps.

| Question | Short Answer |
|---|---|
| Why use iframes for micro frontends? | Each app gets its own globals and styles and crashes stay inside. |
| How do host and frame talk? | Through postMessage with an origin check and a message schema. |
| How do you stop clickjacking? | Send a CSP frame ancestors header or the older X Frame Options header. |
| Why do logins fail in some frames? | Cross site frames lose cookies to blocking or storage partitioning. |
| How do you size a frame? | A ResizeObserver inside posts its height and the host applies it. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Each micro frontend runs on its own URL inside an iframe.
- Isolation is the strongest of any approach and any stack works.
- Good fits are legacy apps and payments and untrusted content.
- Costs are startup time and memory and sizing and deep links.
- Check `event.origin` and validate every message.
- Use `sandbox` and `frame-ancestors` for safety.
- Keep frames same site and sync height and URL with messages.

The next lesson **Web Components as Integration Layer** shows a lighter wall that still lets apps share one page.
