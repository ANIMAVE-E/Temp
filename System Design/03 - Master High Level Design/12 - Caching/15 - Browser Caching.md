# Browser Caching

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/browser-caching

A handloom saree store in Coimbatore sells online. Its home page needs about 3 MB of JavaScript and CSS and fonts and images. Most of its buyers live in small towns and shop on phones over patchy 4G.

The owner notices something odd in the analytics. About 60% of visitors come back every week yet the page takes just as long for them as for first time visitors. The server sends no caching headers so every browser downloads the same 3 MB again on every visit. Buyers on slow networks wait six seconds and many leave.

The files had not changed in weeks. Every phone already had a perfect copy and threw it away.

![The browser uses a fresh cached file with no network or asks the server whether a stale copy changed or downloads the file when it has no copy](../images/browser-caching/overview.png)

*How a browser decides where a file comes from*

This topic explains **browser caching**. You will learn what a browser can store and how it decides whether a saved copy is still good and how sites ship updates without users getting stuck on old files. The exact header rules are covered in full in the **HTTP Cache-Control** topic.

---

## 1. What Is Browser Caching?

Browser caching means the browser keeps copies of files it downloaded so it can reuse them later. The next time a page needs the same file the browser can use its saved copy instead of fetching it over the network.

It is the cache closest to the user. A file served from it costs zero network time and zero server work. No CDN or server cache can beat that.

> 💡 **Think of Your Kitchen Shelf**
> 
> You do not walk to the shop every time you need salt. You keep a packet on the kitchen shelf and use it for weeks.
> 
> Milk is different. You check the date before using it. If the date has passed you either throw it away or ask yourself whether it is still fine.
> 
> **The browser cache is that shelf. Each saved file carries a use by date set by the server. Before that date the browser just uses it. After that date it checks with the server first.**

Three ideas run through the whole topic. A cached copy is **fresh** while it is within its allowed age. After that it becomes **stale**. A stale copy can be **revalidated** which means the browser asks the server whether it changed instead of downloading it again.

---

## 2. What the Browser Can Store

A modern browser has several places to keep data. Only some of them follow HTTP caching headers.

| Store | What It Holds | Controlled By |
|---|---|---|
| Memory cache | Files used by the open tab such as images already on screen | The browser and lives only while the tab is open |
| HTTP disk cache | Responses saved across visits and restarts | HTTP headers from the server |
| Back and forward cache | A frozen snapshot of a whole page | The browser and page behaviour |
| Service worker cache | Responses your own script chose to save | Your JavaScript code |
| Local storage and IndexedDB | App data such as drafts and settings | Your JavaScript code |

When people say browser caching they usually mean the HTTP cache. Most of this topic is about that. Sections 9 and 10 cover service workers and the bfcache.

---

## 3. Fresh or Stale

Every cached response has a freshness lifetime. The server sets it with a header. The browser tracks how old its copy is and compares the two.

### 3.1 How the Server Sets Freshness

- **Cache-Control: max-age=600** says the response stays fresh for 600 seconds after it was sent. This is the modern way.
- **Expires** gives a fixed date and time. It is older and depends on clocks agreeing. When both are present max-age wins.
- **No headers at all** lets the browser guess. This is called heuristic freshness.

### 3.2 The Heuristic Guess

When a response has a Last-Modified date but no freshness headers the browser may treat it as fresh for a share of its age. The HTTP standard suggests about 10% as a typical value. A file last changed 30 days ago could be treated as fresh for about 3 days without the server ever saying so.

This is why sites without caching headers still see odd caching. The fix is to always send clear headers and never leave it to guesses.

### 3.3 Age

The browser works out the age of its copy from when it was received and from the Age header that CDNs attach to responses. A CDN copy that was already 200 seconds old when it reached the browser has only 400 seconds of freshness left under max-age=600.

---

## 4. Revalidation and 304

A stale copy is not thrown away. The browser can ask the server a cheap question instead. Did this file change since my copy?

Two pairs of headers make this work.

| Server Sends | Browser Asks With | Compares |
|---|---|---|
| ETag such as "v7" | If-None-Match: "v7" | A version tag for the exact content |
| Last-Modified with a date | If-Modified-Since with that date | The time of the last change |

If nothing changed the server answers **304 Not Modified** with no body. The browser keeps its copy and marks it fresh again. If the file did change the server sends a normal 200 with the new content and a new ETag.

![The browser finds a stale style.css with ETag v7 and asks the server with If-None-Match which answers 304 so the copy is marked fresh again](../images/browser-caching/revalidate.png)

*Revalidation turns a full download into a tiny 304*

ETags are more precise than dates. A date has one second resolution and can change when a file is copied without any change in content. Many servers build the ETag from a hash of the file. A weak ETag starts with W/ and means the content is equivalent but not byte for byte the same such as the same page compressed in a different way.

Revalidation still costs a round trip. On a phone with 300 ms of latency ten revalidations in a row can add seconds. That is why the best setup avoids revalidation for files that never change as the next section shows.

---

## 5. Cache Busting With File Names

Long cache times create a problem. If app.js is cached for a year and you fix a bug today users will run the old file for a year. Short cache times fix that but throw away most of the benefit.

The standard answer is to put a fingerprint of the content into the file name. A build tool such as Vite or webpack names the file app.3f9a.js where 3f9a comes from a hash of its content. Any change to the code produces a different name such as app.8c21.js.

1. Fingerprinted files get a very long lifetime such as Cache-Control: max-age=31536000 which is one year. Adding immutable tells the browser not to revalidate even on reload.
2. The HTML page is never cached blindly. It gets Cache-Control: no-cache so the browser checks it on every visit. A 304 makes that check cheap.
3. After a deploy the HTML points to the new file names. The browser downloads only the files whose names changed and keeps the rest.

![Before a deploy the HTML points to app.3f9a.js served from the cache and after the deploy it points to app.8c21.js which is downloaded once](../images/browser-caching/busting.png)

*A new file name after each deploy busts the cache safely*

Old files stay cached until the browser evicts them but nothing asks for them any more. Keep old versions on the server or CDN for a few days so users with an open tab that loads them later do not get errors.

Version numbers in a query string such as app.js?v=42 also work. Fingerprints in the file name are preferred because the version changes automatically and some caches handle query strings poorly.

---

## 6. What to Cache and For How Long

Different kinds of responses need different rules. This table is a safe starting point for most websites.

| Response | Suggested Header | Why |
|---|---|---|
| HTML pages | no-cache with an ETag | Always check so users see the latest deploy |
| Fingerprinted JS and CSS | max-age=31536000 and immutable | The name changes whenever the content changes |
| Fingerprinted fonts and images | max-age=31536000 and immutable | Same reason |
| Images without fingerprints such as /logo.png | max-age=86400 with an ETag | Can change but rarely |
| Public API data such as a product list | max-age=60 or a short value | A minute of staleness is fine |
| Personal API data such as my orders | private with no-cache or no-store | Must not leak to shared caches |
| Bank statements and payment pages | no-store | Never write them to disk |

Two directives are often confused. **no-cache** means store it but check with the server before every use. **no-store** means do not keep it at all. Most HTML wants no-cache and only sensitive pages need no-store.

---

## 7. Reloads and User Actions

How the user reaches a page changes how the cache is used.

| Action | What the Browser Does |
|---|---|
| Clicking a link or typing the URL | Uses fresh copies and revalidates stale ones |
| Normal reload | Revalidates the page itself and in modern Chrome reuses fresh subresources |
| Hard reload with Ctrl Shift R | Skips the cache and downloads everything |
| Back and forward buttons | May restore the whole page from the bfcache |
| DevTools with Disable cache ticked | Ignores the cache while DevTools stays open |

A common surprise for developers is testing with DevTools open and the Disable cache box ticked. Every load looks slow and caching seems broken. Real users never see that behaviour.

---

## 8. Partitioning and Privacy

Browsers used to share one cache across all sites. If two sites loaded the same jQuery file from a public CDN the second site got it from the cache for free.

Attackers found ways to abuse that. A page could load a file from another site and time how fast it came back. A fast answer meant the user had visited that other site. To stop this every major browser now **partitions** the cache by the top level site. Safari did it first and Chrome turned it on in version 86 in 2020. Firefox followed soon after.

The result is that a shared CDN copy of a library no longer saves anything across sites. Each site gets its own copy. Self hosting your libraries next to your own code is now just as fast and removes a third party from the critical path.

Privacy also matters on shared devices. A cyber cafe computer may keep cached pages from the last user. Mark personal pages with private so shared caches skip them and use no-store for anything truly sensitive. On logout a site can send the Clear-Site-Data header to ask the browser to wipe its cache and storage for that site.

---

## 9. Service Workers: A Cache You Program

A service worker is a script that sits between your page and the network. It can answer requests from its own Cache Storage with rules you write. This is how progressive web apps work offline.

| Strategy | How It Works | Good For |
|---|---|---|
| Cache first | Use the cached copy and go to the network only when missing | Fingerprinted assets and app shell files |
| Network first | Try the network and fall back to the cache when offline | HTML and fresh data |
| Stale while revalidate | Return the cached copy now and update it in the background | Avatars and feeds and product lists |
| Network only | Never use the cache | Payments and anything personal |

A service worker is powerful and easy to get wrong. A bug that caches index.html with cache first can trap users on an old version until the service worker itself updates. Always version the cache name and delete old caches when a new service worker activates.

---

## 10. The Back and Forward Cache

When a user leaves a page the browser can freeze the whole page in memory including its scroll position and JavaScript state. Pressing back then restores it instantly with no network and no rendering work. Browsers call this feature the bfcache.

Some things keep a page out of it. Pages that use unload event handlers are often excluded. Open connections that cannot be paused may also exclude a page. Pages sent with no-store have usually been kept out of it as well. Chrome DevTools has a bfcache section in the Application panel that tells you exactly why a page did not qualify.

---

## 11. A Worked Example

The Coimbatore store gets 200,000 visits a day. 60% are repeat visits. The home page needs 3 MB in total. About 2.4 MB is JavaScript and CSS and fonts and design images. About 0.5 MB is product photos and 0.1 MB is HTML.

> 💡 **Dry Run**
> 
> - **Before caching:** every visit downloads 3 MB. Daily transfer is 200,000 × 3 MB = 600 GB.
> - **The fix:** fingerprint all build files with a one year lifetime and immutable. Send HTML with no-cache and an ETag. Give product photos one day plus an ETag.
> - **A repeat visit now:** the HTML check returns 304 or a small fresh page. Build files come from the cache. Only new product photos download. That is about 0.3 MB.
> - **New daily transfer:** 80,000 first visits × 3 MB = 240 GB. 120,000 repeat visits × 0.3 MB = 36 GB. Total 276 GB which is less than half of before.
> - **Speed on a 5 Mbps connection:** 3 MB is 24 megabits and takes about 4.8 seconds. 0.3 MB takes about half a second. Repeat buyers now see the page several seconds sooner.
> - **After a deploy:** only the changed bundle gets a new name. A typical deploy changes one 400 KB bundle so repeat visitors download only that one file.

| Measure | Before | After |
|---|---|---|
| Data per repeat visit | 3 MB | About 0.3 MB |
| Daily transfer | 600 GB | 276 GB |
| Transfer time on 5 Mbps for a repeat visit | About 4.8 s | About 0.5 s |
| Requests to the origin for build files | Every visit | Once per deploy per browser |

---

## 12. Checking Caching in DevTools

You can see browser caching at work in a few seconds.

1. Open DevTools and go to the Network panel with Disable cache unticked.
2. Load the page once and then load it again by clicking a link to it.
3. Look at the Size column. Entries that say memory cache or disk cache came from the browser with no network.
4. Rows with status 304 were revalidated. Rows with 200 and a real size were downloaded.
5. Click a row and read the response headers such as Cache-Control and ETag and Age to see why it behaved that way.

Lighthouse also flags static files that are served with short cache lifetimes. It is a quick way to find files that should be fingerprinted.

---

## 13. Common Mistakes

Most browser caching bugs come from a handful of patterns.

- **No caching headers at all:** browsers fall back to guesses and behave differently from each other.
- **Long cache times on files without fingerprints:** users stay stuck on old code after a deploy.
- **Caching the HTML for a long time:** the page keeps pointing to old bundles and new features never appear.
- **Deleting old bundles right after a deploy:** users with an open tab get errors when the old page asks for them.
- **Using no-store everywhere to be safe:** every visit downloads everything and the back button gets slower.
- **Caching personal data as public:** a CDN or shared proxy may serve one user's page to another user.
- **Testing with Disable cache ticked:** the results look nothing like what users experience.

---

## 14. Questions Interviewers Ask

Browser caching comes up in front end design rounds and in any design that serves a website. These answers cover the usual follow ups.

- **How does a browser know whether a cached file is still good?** It compares the age of its copy with max-age. Within that age the copy is fresh and used directly.
- **What happens when the copy is stale?** The browser revalidates using If-None-Match or If-Modified-Since and gets a 304 when nothing changed.
- **How do you cache files for a year and still ship updates?** Put a content hash in the file name and keep the HTML on no-cache.
- **What is the difference between no-cache and no-store?** no-cache stores the response but checks before each use. no-store keeps nothing.
- **Why do shared CDN libraries no longer help across sites?** Browsers partition the cache by top level site to stop history sniffing.
- **How do you make a site work offline?** Use a service worker with a cache first strategy for the app shell and network first for data.

> **Golden Rule**
> 
> Cache files with fingerprinted names for a year and check the HTML on every visit. The browser then downloads each file once per version and never runs stale code.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | The browser reuses saved copies of responses |
| Fresh | Within max-age so used with no network |
| Stale | Past max-age so revalidated before use |
| Revalidation | ETag with If-None-Match or Last-Modified with If-Modified-Since |
| 304 | Not Modified with no body so the copy is reused |
| No headers | Heuristic freshness of about 10% of the file's age |
| Cache busting | Content hash in the file name |
| HTML | no-cache with an ETag |
| Build files | One year with immutable |
| Sensitive pages | no-store |
| Partitioning | Each top level site gets its own cache |
| Service worker | A programmable cache for offline and custom rules |
