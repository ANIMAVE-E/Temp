# Browser Process Model and Site Isolation

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/browser-process-model-and-site-isolation

Let one tab freeze and the others keep working. That works because a modern browser is not one program. It is a team of separate processes and each one does a single job inside its own private memory. Chrome on desktop also keeps every website in a process of its own so that one site cannot read another site's data. This is called **site isolation**. It decides which code shares your main thread and which windows can crash together.

![The browser process owns the tabs and starts a renderer for your page and for a payment iframe and for another tab. Network and GPU and utility processes do the shared jobs](../images/browser-process-model-and-site-isolation/overview.png)

*One browser. Many processes. Each with its own memory.*

This lesson covers the main processes inside a browser and the difference between an origin and a site. It shows why site isolation arrived and what it changes for your pages. You will read how an order desk in Ludhiana lost every open window at once. A JavaScript demo then works out which frames and windows share a renderer.

---

## 1. Understanding the Process Model

A handful of words carry this whole topic.

- **Process:** A running program with its own memory. One process cannot read the memory of another.
- **Thread:** A line of work inside a process. The main thread of a page runs your JavaScript and also does style and layout.
- **Browser process:** The process that owns the window and the tabs and the address bar. It starts and supervises all the others.
- **Renderer process:** The process that turns HTML and CSS and JavaScript into a page. It runs inside a sandbox with very few rights.
- **Origin:** The scheme and host and port of an address. `https://admin.cyclehub.co.in` is one origin.
- **Site:** The scheme plus the registrable domain. That means the name you can buy plus its public ending such as `cyclehub.co.in`.
- **Site isolation:** Placing pages and iframes from different sites in different renderer processes.

> 💡 **Think of It Like This**
> 
> Think about the food court on the top floor of a mall. Every brand runs its own counter with a sealed kitchen behind it. The staff of one brand cannot walk into another kitchen or open its fridge.
> 
> Mall management runs the gates and the seating. All supplies come in through one goods gate where a guard checks every box. If a fryer catches fire in one kitchen the shutter comes down on that counter alone and the rest keep serving.
> 
> A brand with two counters may cook for both from one kitchen. Two different brands never share a kitchen because one could copy the other's recipes.
> 
> **Mall management is the browser process. Each sealed kitchen is a renderer process. The goods gate is the network process. Keeping different brands in different kitchens is site isolation.**

---

## 2. The Processes Inside a Browser

Chrome splits its work across several kinds of process. Firefox and Safari follow the same broad idea with their own names and details.

| Process | What It Does | If It Crashes |
|---|---|---|
| Browser | Draws the tabs and address bar and starts every other process | The whole browser closes |
| Renderer | Parses HTML and runs JavaScript and does style and layout and paint for one site | Only the tabs and frames inside it show a crash page |
| GPU | Talks to the graphics card and puts finished frames on the screen | The browser starts a fresh one |
| Network | Makes every request and checks which responses a renderer may receive | The browser starts a fresh one and requests in flight fail |
| Utility | Runs side jobs such as audio and storage | Only that job stops |

The renderer matters most to frontend engineers. Your HTML and CSS and JavaScript all run there on one main thread. It has no direct access to the disk or the network or the screen and must ask other processes through messages. That is the sandbox. An exploit inside the renderer would need a second bug to break out and reach your files.

To watch them in Chrome open the menu and choose More tools and then Task manager. Each process gets a row with its own memory and CPU use. Tabs that share one process are shown together.

---

## 3. Origin and Site Are Not the Same

Site isolation is built on the idea of a site. A site is wider than an origin and the difference trips up many engineers.

![Scheme and registrable domain count for both origin and site. Subdomain and port count for the origin only](../images/browser-process-model-and-site-isolation/url-parts.png)

*A site ignores the subdomain and the port. An origin does not.*

The registrable domain comes from the **public suffix list**. It names the endings under which anyone can register a name such as `com` and `co.in` and `github.io`. So `ravi.github.io` and `meena.github.io` are two different sites.

- **Same Origin**: Scheme and host and port all match. Pages can reach into each other's DOM and share storage. Most browser security rules draw this line.
- **Same Site**: Scheme and registrable domain match. Subdomains and ports may differ. Site isolation and SameSite cookies draw this line.

Origins decide who can read whose data through normal APIs. Sites decide which pages may share a process.

---

## 4. Why Site Isolation Exists

For many years one renderer could hold pages from many sites. A page and every iframe inside it usually shared one process. Origin checks stopped scripts from reading another site's data and that seemed enough.

In January 2018 researchers published **Spectre**. It is a flaw in the way modern CPUs guess ahead while running code. A script can use precise timing to read memory it was never allowed to see as long as that memory sits inside its own process. Origin checks cannot help because the attack never asks the DOM for anything.

An attacker page could now pull a private response into its own process by asking for it as an image. Spectre could then read the bytes.

![Before site isolation bank JSON requested as an image lands in the attacker's process and Spectre reads it. With site isolation the network process refuses to hand it over](../images/browser-process-model-and-site-isolation/spectre.png)

*Spectre reads memory inside one process. Isolation keeps other sites out of that process.*

Browsers answered in steps. They made timers less precise and turned off `SharedArrayBuffer` because it could be used to build a precise timer. Chrome shipped site isolation to desktop users in version 67 in 2018. Alongside it came **Cross Origin Read Blocking**. The network process will not hand a cross site HTML or JSON or XML response to a renderer that asked for it as an image or a script. Firefox turned on its own version called Fission for desktop users in 2021.

On Android Chrome isolates only some sites such as those where people log in. Every extra process costs memory and phones have less to spare.

> **Golden Rule**
> 
> Serve private JSON with the correct `Content-Type` and the `X-Content-Type-Options: nosniff` header. Read blocking can only protect a response it can recognise.

---

## 5. What It Changes for Your Page

Process placement sounds like a browser detail. On a page with iframes or popups it shapes real choices.

![One tab shows cyclehub.co.in/orders. The main page and its sales chart iframe share renderer 1. The payment iframe from partnerpay.com gets renderer 2 and talks to the page through postMessage. The video iframe from youtube.com gets renderer 3](../images/browser-process-model-and-site-isolation/frames.png)

*Same site frames share a renderer. Cross site frames get their own.*

- **Main thread.** On desktop Chrome an iframe from another site runs on a main thread of its own. A busy loop inside a video embed does not freeze your page there. A same site iframe shares your main thread.
- **Memory.** Every extra process costs memory. A page with embeds from many different sites pays for many processes.
- **Talking across frames.** A page and a cross site iframe talk only through `postMessage`. Each message is copied into the other process and arrives later. Check the origin of every message you receive.
- **Crashes.** When an isolated iframe crashes only that iframe shows a crash icon. Your page keeps running.
- **Popups.** A window opened with `window.open` keeps a link back to its opener. Same site windows linked this way must share one renderer because they can reach into each other's DOM directly.

Some features need stronger walls. `SharedArrayBuffer` came back only for pages that opt in with two response headers. The first cuts the link to popups from other origins. The second makes every embedded file agree to be loaded.

```plaintext
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

When both are set `self.crossOriginIsolated` reports `true`. The cost is real. Every image or script from another origin must then send a `Cross-Origin-Resource-Policy` header or be loaded with CORS. Iframes from other origins need headers of their own. Many third party widgets do neither and stop loading.

> **Golden Rule**
> 
> Put anything you do not trust on a different site and not just a different origin. Site isolation builds its walls between sites.

---

## 6. A Real Story: The Order Desk That Crashed All at Once

Ludhiana is one of the biggest centres for bicycle parts in India. A company there sells chains and brakes and pedals to dealers across the country through an order desk web app built in house.

Support lead Navjot Grewal and her team of eight each kept one order list tab open all day. An Open button called `window.open` and showed the full order in a new window with a sales chart and a live invoice preview. Saving an order refreshed the list through `window.opener`.

One busy Monday every window on Navjot's screen showed the Aw Snap page with the error code Out of Memory. The list and twenty two order windows went down together and three half typed orders were lost. By Friday it had happened on four machines.

Frontend developer Mandeep Bains opened the Chrome Task Manager on a support machine. All the order windows sat under a single process and its memory kept climbing. Every window had been opened by script from the same site with the opener kept. The browser had to keep all of them in one renderer.

> 💡 **Step by Step**
> 
> - She opened each order with the `noopener` feature so it started a fresh browsing context group. Each order window could now get a renderer of its own.
> - With noopener the new window has no opener. A `BroadcastChannel` now tells the list whenever an order is saved.
> - The order form saved a draft to IndexedDB every five seconds.
> - She also found the leak. The chart added a resize listener on every refresh and never removed one.

![Before the change one renderer held the list and every order and one crash closed them all. After opening orders with noopener and using a BroadcastChannel each window had its own renderer and a crash closed a single order window](../images/browser-process-model-and-site-isolation/story.png)

*Same app and same leak. A much smaller blast radius.*

Crashes became rare once the leak was fixed. When one did happen the list stayed open and nobody lost a whole order again.

---

## 7. Work Out Sites and Renderers in Code

This demo works out the origin and site of a few addresses. It places the frames of one tab into renderers with isolation off and on. Then it opens order windows with and without noopener and shows what one crash takes down.

The code needs Node.js 18 or newer and uses no packages.

```js
const PUBLIC_SUFFIXES = new Set(["com", "in", "co.in", "org", "github.io"]);

function siteOf(url) {
  const { protocol, hostname } = new URL(url);
  const parts = hostname.split(".");
  for (let i = 0; i < parts.length; i++) {
    if (PUBLIC_SUFFIXES.has(parts.slice(i).join("."))) {
      return `${protocol}//${parts.slice(Math.max(i - 1, 0)).join(".")}`;
    }
  }
  return `${protocol}//${hostname}`;
}

const originOf = (url) => new URL(url).origin;
const yesNo = (ok) => (ok ? "yes" : "no");

const PAIRS = [
  ["https://cyclehub.co.in/orders", "https://cyclehub.co.in/dealers"],
  ["https://cyclehub.co.in", "https://admin.cyclehub.co.in"],
  ["https://cyclehub.co.in", "https://cyclehub.co.in:8443"],
  ["https://cyclehub.co.in", "http://cyclehub.co.in"],
  ["https://ravi.github.io", "https://meena.github.io"],
  ["https://cyclehub.co.in", "https://checkout.partnerpay.com"],
];

console.log("1. Same origin or same site");
console.log(`   ${"first address".padEnd(31)}${"second address".padEnd(33)}origin  site`);
for (const [a, b] of PAIRS) {
  console.log(`   ${a.padEnd(31)}${b.padEnd(33)}${yesNo(originOf(a) === originOf(b)).padEnd(8)}${yesNo(siteOf(a) === siteOf(b))}`);
}

const FRAMES = [
  ["main page", "https://cyclehub.co.in/orders"],
  ["sales chart iframe", "https://reports.cyclehub.co.in/chart"],
  ["payment iframe", "https://checkout.partnerpay.com/widget"],
  ["video iframe", "https://www.youtube.com/embed/fit101"],
];

function placeFrames(frames, isolate) {
  const processes = new Map();
  return frames.map(([name, url]) => {
    const key = isolate ? siteOf(url) : "the whole tab";
    if (!processes.has(key)) processes.set(key, processes.size + 1);
    return { name, site: siteOf(url), process: processes.get(key) };
  });
}

for (const isolate of [false, true]) {
  console.log(`\n2${isolate ? "b" : "a"}. One tab with three iframes. Site isolation ${isolate ? "on" : "off"}`);
  for (const f of placeFrames(FRAMES, isolate)) {
    console.log(`   ${f.name.padEnd(20)}${f.site.padEnd(32)}renderer ${f.process}`);
  }
}

class Browser {
  constructor() {
    this.groups = 0;
    this.processes = new Map();
    this.windows = [];
  }

  open(name, url, opener, noopener) {
    const group = opener && !noopener ? opener.group : ++this.groups;
    const key = `${group} ${siteOf(url)}`;
    if (!this.processes.has(key)) this.processes.set(key, this.processes.size + 1);
    const win = { name, group, process: this.processes.get(key) };
    this.windows.push(win);
    return win;
  }

  crash(process) {
    return this.windows.filter((w) => w.process === process).map((w) => w.name);
  }
}

for (const noopener of [false, true]) {
  const browser = new Browser();
  const list = browser.open("order list", "https://cyclehub.co.in/orders");
  for (const id of [101, 102, 103]) browser.open(`order ${id}`, `https://cyclehub.co.in/orders/${id}`, list, noopener);
  console.log(`\n3${noopener ? "b" : "a"}. Orders opened ${noopener ? "with noopener" : "with the opener kept"}`);
  for (const w of browser.windows) console.log(`   ${w.name.padEnd(14)}group ${w.group}   renderer ${w.process}`);
  console.log(`   renderer 1 runs out of memory and closes: ${browser.crash(1).join(" + ")}`);
}
```

Save the file as site_isolation.mjs and run `node site_isolation.mjs` in a terminal.

```plaintext
1. Same origin or same site
   first address                  second address                   origin  site
   https://cyclehub.co.in/orders  https://cyclehub.co.in/dealers   yes     yes
   https://cyclehub.co.in         https://admin.cyclehub.co.in     no      yes
   https://cyclehub.co.in         https://cyclehub.co.in:8443      no      yes
   https://cyclehub.co.in         http://cyclehub.co.in            no      no
   https://ravi.github.io         https://meena.github.io          no      no
   https://cyclehub.co.in         https://checkout.partnerpay.com  no      no

2a. One tab with three iframes. Site isolation off
   main page           https://cyclehub.co.in          renderer 1
   sales chart iframe  https://cyclehub.co.in          renderer 1
   payment iframe      https://partnerpay.com          renderer 1
   video iframe        https://youtube.com             renderer 1

2b. One tab with three iframes. Site isolation on
   main page           https://cyclehub.co.in          renderer 1
   sales chart iframe  https://cyclehub.co.in          renderer 1
   payment iframe      https://partnerpay.com          renderer 2
   video iframe        https://youtube.com             renderer 3

3a. Orders opened with the opener kept
   order list    group 1   renderer 1
   order 101     group 1   renderer 1
   order 102     group 1   renderer 1
   order 103     group 1   renderer 1
   renderer 1 runs out of memory and closes: order list + order 101 + order 102 + order 103

3b. Orders opened with noopener
   order list    group 1   renderer 1
   order 101     group 2   renderer 2
   order 102     group 3   renderer 3
   order 103     group 4   renderer 4
   renderer 1 runs out of memory and closes: order list
```

Here is what each part of the code does.

1. **siteOf.** Finds the longest public ending of the host name and keeps one more label in front of it. A tiny list stands in for the real public suffix list.
2. **PAIRS.** Six pairs of addresses checked for the same origin and the same site.
3. **placeFrames.** Gives every site its own renderer when isolation is on. With isolation off the whole tab shares one.
4. **Browser.** A window with an opener joins its opener's group and a noopener window starts a new group. Each pair of group and site gets one renderer.

In the first table a different port changes the origin but not the site. The two github.io addresses are different sites because github.io is a public ending. In the last part the same four windows go from crashing together to crashing alone. The model is simplified. Real Chrome may still put same site tabs together when memory is tight or it reaches its process limit.

Try these changes yourself.

1. Remove github.io from the suffix list and watch the two pages become one site.
2. Open a partnerpay.com window from the list with its opener kept. It joins group 1 and still gets a renderer of its own.

---

## 8. Common Mistakes

These mistakes come from treating the browser as one program.

- Assuming every tab is walled off from every other tab. Same site windows opened by script with an opener share a renderer.
- Hosting untrusted user uploads on a subdomain of the main site. Give them a separate registrable domain so they become a different site.
- Serving private JSON with a vague content type so read blocking cannot recognise it.
- Adding embeds from many different sites without counting the memory each process costs.
- Turning on the cross origin isolation headers without checking that every third party embed still loads.

---

## 9. Interview Questions

These questions check whether the process model is clear in your head.

| Question | Short Answer |
|---|---|
| What is the difference between an origin and a site? | An origin is scheme and host and port. A site is scheme plus registrable domain so subdomains and ports do not matter. |
| Why did browsers adopt site isolation? | Spectre lets code read any memory in its own process. Keeping each site in its own process keeps other sites' data out of reach. |
| Does an iframe from another site share your main thread? | Not on desktop Chrome. It runs in a separate renderer with its own main thread. |
| Why might two tabs crash together? | They share one renderer. Same site windows joined by an opener always do. |
| How does a page talk to an isolated iframe? | Through postMessage. Messages are copied and arrive later so always check the sender's origin. |
| What do COOP and COEP give a page? | Cross origin isolation. That brings back SharedArrayBuffer and more precise timers. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A browser is a team of processes and your page runs in a sandboxed renderer on one main thread.
- An origin is scheme and host and port. A site is scheme plus registrable domain.
- Spectre made it unsafe for two sites to share one process.
- Site isolation puts different sites in different renderers and read blocking guards private responses.
- Same site windows linked by an opener share a renderer and can crash together.

The next lesson **HTML Parsing and the Preload Scanner** goes inside the renderer and shows how it reads HTML and finds files early.
