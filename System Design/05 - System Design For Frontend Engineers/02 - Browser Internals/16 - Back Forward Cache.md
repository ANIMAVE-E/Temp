# Back Forward Cache

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/back-forward-cache

People press the Back button all the time. They view a product and come back to the list. They read an article and return to the search results. Without help each Back means a full page load. The scroll position resets and filters are lost and the user waits again. The **back forward cache** or bfcache solves the problem. When you leave a page the browser can freeze the whole page in memory with its DOM and its JavaScript heap. When you press Back it simply resumes that frozen page. There is no network request and no rendering from scratch. It is one of the largest speed wins on the web and a single line of old code can switch it off.

![A buyer taps a product on the listing page. If the listing is eligible for the cache it is frozen in memory with its JavaScript heap and Back restores it at once with scroll and filters. If not it is thrown away and Back loads it again from the network](../images/back-forward-cache/overview.png)

*Eligible pages come back instantly. Others start over.*

This lesson explains how the bfcache works and which events tell your code about it. It covers what makes a page ineligible and how to handle data that went stale while the page was frozen. It also shows how to test it. You will read how a home furnishing wholesaler in Panipat got instant Back navigations by deleting old code. A demo then replays one Back press three ways.

---

## 1. Understanding the Back Forward Cache

These terms come up whenever people talk about the Back button and performance.

- **Back forward cache:** An in memory store of whole pages that the user recently left. Often shortened to bfcache.
- **HTTP cache:** A different cache that stores responses such as HTML and images. Reusing it still means parsing and rendering the page again.
- **pagehide:** An event fired when the user leaves a page. Its `persisted` property says whether the page may be kept in the cache.
- **pageshow:** An event fired when a page is shown. Its `persisted` property says whether it came back from the cache.
- **Eligible:** A page the browser is willing to cache. Some code and some headers make a page ineligible.
- **Eviction:** The browser dropping a cached page because of a time limit or memory pressure.

> 💡 **Think of It Like This**
> 
> Think about an evening game of carrom at home. The phone rings and you step out for five minutes. If nobody touches the board you come back and play your shot from exactly where you left it.
> 
> Now imagine a house rule that whoever leaves the room must put all the coins back in the box. Every short phone call now ends the game. When you return you set up the board again and the earlier game is gone.
> 
> A paused board has one small risk. Someone may have updated the score sheet while you were away. A careful player glances at it before taking the next shot.
> 
> **The paused board is a page in the bfcache. The house rule is an unload handler. Checking the score sheet is refreshing data in pageshow.**

---

## 2. What Happens on Leave and Return

Two events bracket the whole cycle. Your code should treat them as the start and end of a pause.

![When the page is restored from the cache pagehide fires with persisted true and the page is frozen with its timers paused. Back resumes the same page in memory and pageshow fires with persisted true as well. When the page is not cached pagehide fires with persisted false and unload fires and the page is discarded. Back loads the page all over again and fires load and then pageshow with persisted false](../images/back-forward-cache/events.png)

*One page is paused and resumed. The other is destroyed and rebuilt.*

While a page sits in the cache its JavaScript does not run. Timers and promises wait. When the page is restored they carry on from where they stopped. That is why a restored page can show old data.

```js
window.addEventListener("pagehide", (event) => {
  navigator.sendBeacon("/analytics", JSON.stringify({ type: "leave", cached: event.persisted }));
  if (event.persisted) liveStock.close();
});

window.addEventListener("pageshow", (event) => {
  if (!event.persisted) return;
  liveStock = openStockSocket();
  refreshCartBadge();
  trackPageView({ restoredFromCache: true });
});
```

---

## 3. What Blocks the Cache

Browsers refuse to cache a page when restoring it could break something or expose data. The details differ between browsers. A few causes show up again and again.

| Blocker | Why It Blocks | What to Do |
|---|---|---|
| An unload event handler | unload promises to run when the page is destroyed. A cached page is not destroyed | Use pagehide or visibilitychange instead. Chrome is phasing out unload altogether |
| Cache-Control no-store on the HTML | The site has asked that the page never be kept | Use no-store only on pages with private data such as account and checkout |
| Open connections such as WebSockets | Some browsers will not freeze a page with a live connection | Close them in pagehide and reopen them in pageshow |

Third party scripts are a common source of unload handlers. An old analytics tag or chat widget can make every page on a site ineligible without anyone on the team writing that code.

```js
window.addEventListener("unload", () => sendStats());

document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "hidden") navigator.sendBeacon("/stats", collectStats());
});
```

The first line is the old pattern that blocks the cache. The second is the replacement. The page becomes hidden in more situations than unload ever fired so the data arrives more reliably too.

---

## 4. Working With a Restored Page

A restored page is exactly as the user left it. That is the point. It also means anything that changed in the meantime is out of date.

![In pagehide send analytics with sendBeacon and close sockets and other live connections and save unsent drafts. In pageshow when persisted count a page view for the restore and reopen the connections and refresh cart and login and prices](../images/back-forward-cache/handlers.png)

*Pause cleanly on the way out. Catch up on the way back.*

- **Refresh what can change.** Cart counts and login state and prices and stock levels may differ after a few minutes away.
- **Count restores in analytics.** A restore fires no load event so page views are undercounted unless pageshow is tracked.
- **Respect logout.** If the user logged out in another tab a restored page must check the session before showing private data.

> **Golden Rule**
> 
> Never let an unload handler on to your pages. Pause cleanly in pagehide and catch up in pageshow after a restore.

---

## 5. Single Page Apps and the Cache

The bfcache works across documents. Its role in a single page app depends on where the Back press goes.

- **Back Within the App**: A route change made with history.pushState is handled by your router through popstate. The page never left so the bfcache plays no part. Your router must restore scroll and data itself.
- **Back Into the App**: The user left for a payment page or another site and pressed Back. Here the whole app can be restored from the cache with every store and component intact. The same blockers and the same pageshow refresh apply.

For a multi page site the cache matters on almost every Back press. That makes it one of the strongest arguments for keeping such a site eligible.

---

## 6. Testing and Measuring

Chrome DevTools can check any page in a few seconds.

![Open the DevTools Application panel and run the bfcache test. If the page was restored ship it and watch the field data. If not read the listed reasons and fix them and run the test again](../images/back-forward-cache/testing.png)

*Test locally and then confirm with real users.*

- **DevTools test.** The Application panel has a bfcache section with a test button. It leaves the page and comes back and then lists any reasons the page was not restored.
- **Field reasons.** Chrome exposes `notRestoredReasons` on the navigation timing entry so you can collect blockers from real users.
- **Web vitals.** The web-vitals library reports a restore with the navigation type back-forward-cache. Keep those restores separate in dashboards.

---

## 7. A Real Story: The Rug Catalogue That Forgot Every Filter

Panipat is known for handloom rugs and bedsheets and cushion covers. A wholesaler there runs a multi page catalogue site for shop owners across North India. A buyer filters a listing by size and colour and scrolls through hundreds of rugs. They open a product and come back for the next one.

Founder Naveen Malik kept hearing the same complaint on calls. Every time a buyer pressed Back the listing reloaded from the top. Filters were gone and the scroll position was gone. On mobile data each reload took about three seconds. Many buyers gave up after a few products.

Frontend developer Sakshi Hooda ran the bfcache test in DevTools. The listing was never restored. Two reasons were listed. An old analytics tag added an unload handler. A security plugin set `Cache-Control: no-store` on every HTML page including public listings.

> 💡 **Step by Step**
> 
> - She replaced the old analytics tag with one that sends data on pagehide and visibilitychange using sendBeacon.
> - She limited `no-store` to account and checkout pages. Public pages got `private, no-cache` which still checks with the server on a normal visit.
> - She closed the chat widget socket in pagehide and reopened it in pageshow.
> - She refreshed the cart badge and the stock labels in pageshow after every restore.
> - She added a field report of notRestoredReasons so any new blocker would show up within a day.

![The old analytics tag moved from an unload handler to pagehide and sendBeacon. The HTML cache header moved from no-store on every page to no-store only on account and checkout. Back to the listing went from a full reload of about 3 seconds to a restore from memory at once. Filters and scroll went from lost on every Back to kept exactly. The cart badge on return went from fresh but slow to refreshed in pageshow](../images/back-forward-cache/story.png)

*Nothing new was built. Two lines of old code were removed.*

Back presses on the listing now felt instant. Buyers kept their filters and scroll position and looked at noticeably more products per visit. The fix took two days and most of it was removing code.

---

## 8. Replay a Back Press in Code

This demo models a listing page and the browser's bfcache. A buyer filters the listing and scrolls down. Next they open a product page and add one item to the cart. Then they press Back. The same journey runs three times.

The code needs Node.js 18 or newer and uses no packages.

```js
const server = { cartCount: 2 };

function createListingPage({ unloadHandler, noStore, refreshOnShow }) {
  const page = { state: { search: "", scrollY: 0, cart: server.cartCount }, listeners: {}, log: [] };
  page.on = (type, fn) => (page.listeners[type] ??= []).push(fn);
  page.fire = (type, event = {}) => (page.listeners[type] ?? []).forEach((fn) => fn(event));
  page.headers = noStore ? { "cache-control": "no-store" } : { "cache-control": "private, no-cache" };
  page.on("pagehide", (event) => page.log.push(`pagehide persisted=${event.persisted} and analytics sent with sendBeacon`));
  if (unloadHandler) page.on("unload", () => page.log.push("unload handler ran"));
  page.on("pageshow", (event) => {
    page.log.push(`pageshow persisted=${event.persisted}`);
    if (event.persisted && refreshOnShow) {
      page.state.cart = server.cartCount;
      page.log.push("cart badge refreshed from the server");
    }
  });
  return page;
}

function blockers(page) {
  const reasons = [];
  if (page.listeners.unload?.length) reasons.push("an unload handler");
  if (page.headers["cache-control"].includes("no-store")) reasons.push("Cache-Control no-store on the HTML");
  return reasons;
}

function browse(title, options) {
  const cache = new Map();
  let page = createListingPage(options);
  page.fire("pageshow", { persisted: false });
  page.state.search = "cotton rugs";
  page.state.scrollY = 2400;
  page.log.length = 0;

  const reasons = blockers(page);
  const persisted = reasons.length === 0;
  page.fire("pagehide", { persisted });
  if (persisted) {
    cache.set("/rugs", page);
    page.log.push("page frozen in the back forward cache with its JavaScript heap");
  } else {
    page.fire("unload");
    page.log.push(`page thrown away because of ${reasons.join(" and ")}`);
  }
  const leaving = page.log.splice(0);

  server.cartCount += 1;

  const restored = cache.get("/rugs");
  if (restored) {
    page = restored;
    page.log.push("page resumed from memory with no network request");
    page.fire("pageshow", { persisted: true });
  } else {
    page = createListingPage(options);
    page.log.push("full load from the network then DOMContentLoaded and load");
    page.fire("pageshow", { persisted: false });
  }

  console.log(title);
  for (const line of leaving) console.log(`   leave  ${line}`);
  for (const line of page.log) console.log(`   back   ${line}`);
  const { search, scrollY, cart } = page.state;
  console.log(`   screen search "${search}" scroll ${scrollY} cart ${cart} (server has ${server.cartCount})\n`);
  server.cartCount = 2;
}

console.log("The buyer filters the rug listing and scrolls down. They open a product and add one item to the cart. Then they press Back.\n");
browse("A. Unload handler and no-store on every page", { unloadHandler: true, noStore: true, refreshOnShow: false });
browse("B. Eligible for the cache but nothing refreshed on return", { unloadHandler: false, noStore: false, refreshOnShow: false });
browse("C. Eligible and the cart refreshed in pageshow", { unloadHandler: false, noStore: false, refreshOnShow: true });
```

Save the file as back_forward.mjs and run `node back_forward.mjs` in a terminal.

```plaintext
The buyer filters the rug listing and scrolls down. They open a product and add one item to the cart. Then they press Back.

A. Unload handler and no-store on every page
   leave  pagehide persisted=false and analytics sent with sendBeacon
   leave  unload handler ran
   leave  page thrown away because of an unload handler and Cache-Control no-store on the HTML
   back   full load from the network then DOMContentLoaded and load
   back   pageshow persisted=false
   screen search "" scroll 0 cart 3 (server has 3)

B. Eligible for the cache but nothing refreshed on return
   leave  pagehide persisted=true and analytics sent with sendBeacon
   leave  page frozen in the back forward cache with its JavaScript heap
   back   page resumed from memory with no network request
   back   pageshow persisted=true
   screen search "cotton rugs" scroll 2400 cart 2 (server has 3)

C. Eligible and the cart refreshed in pageshow
   leave  pagehide persisted=true and analytics sent with sendBeacon
   leave  page frozen in the back forward cache with its JavaScript heap
   back   page resumed from memory with no network request
   back   pageshow persisted=true
   back   cart badge refreshed from the server
   screen search "cotton rugs" scroll 2400 cart 3 (server has 3)
```

Here is what each part of the code does.

1. **createListingPage.** Builds a page with its state and its event listeners. Options decide whether it has an unload handler and a no-store header and a pageshow refresh.
2. **blockers.** Lists the reasons the page cannot be cached.
3. **browse.** Leaves the page and changes the cart on the server and then presses Back. It prints every event and what the screen shows at the end.

In version A the page is thrown away and rebuilt. The cart is correct because everything was fetched again. The search and the scroll position are lost. In version B the page comes back from memory with the search and scroll intact. Its cart badge still says 2 while the server has 3. Version C keeps the search and scroll and also refreshes the cart in pageshow.

Try these changes yourself.

1. Turn on only noStore in version C and check what the buyer sees after Back.
2. Add a timer that counts seconds on the page and see that it does not move while the page is frozen.
3. Make pageshow also check a logged out flag and clear the screen when that flag is on.

---

## 9. Common Mistakes

These mistakes either switch the cache off or leave a restored page showing the wrong thing.

- Adding an unload handler or loading a script that adds one.
- Sending no-store on every page instead of only private ones.
- Assuming a restored page has fresh data.
- Counting page views only on load and missing every restore.
- Restoring a page with private data without checking the session first.
- Never running the DevTools test on key pages.

---

## 10. Interview Questions

These questions check whether you can keep a site eligible and handle a restore.

| Question | Short Answer |
|---|---|
| What is the bfcache? | An in memory snapshot of a whole page with its JavaScript heap that the browser resumes on Back or Forward. |
| How is it different from the HTTP cache? | The HTTP cache stores responses that still need parsing and rendering. The bfcache stores the live page. |
| How does a page know it was restored? | pageshow fires with persisted set to true. |
| What commonly blocks it? | unload handlers and a no-store header on the HTML. Open connections can block it in some browsers. |
| What should replace unload? | pagehide or visibilitychange with sendBeacon for analytics. |
| What must you do after a restore? | Refresh data that may have changed and reopen connections and count the page view. |
| How do you test it? | The bfcache test in the DevTools Application panel. In the field use notRestoredReasons. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- The bfcache freezes a whole page in memory when the user leaves.
- Back or Forward resumes it with no network request.
- pagehide and pageshow carry a persisted flag that tells you what happened.
- unload handlers and no-store headers are the usual blockers.
- Refresh stale data and reopen connections in pageshow.
- Test in DevTools and collect notRestoredReasons from real users.

The next lesson **Browser DevTools Performance Panel** shows how to record and read a trace so you can see every task and frame and layout on the main thread.
