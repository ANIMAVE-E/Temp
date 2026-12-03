# Caching Immutable Assets vs HTML

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/caching-immutable-assets-vs-html

The last lesson gave every asset a name built from its content. That only pays off when the server sends the right caching headers. One header for every file throws the gain away. Users either download too much or keep seeing the old release.

![Hashed assets never change under one name so they cache for a year while HTML and fixed name files change every deploy so the browser asks the server each visit](../images/caching-immutable-assets-vs-html/overview.png)

*Two classes of files need two different caching rules.*

This lesson splits your files into two classes and gives each one its header. We then add CDN rules and the deploy order and service workers. We finish with how to check headers yourself.

---

## 1. Understanding Caching Header Terms

These words appear in every response you will inspect.

- **Fresh:** A cached copy younger than its `max-age` that the browser uses without asking anyone.
- **Revalidation:** The browser asks the server if its copy is still good.
- **304 Not Modified:** The server answer that means keep your copy and costs no body bytes.
- **Validator:** An `ETag` or `Last-Modified` value the browser sends back to prove which copy it holds.
- **Immutable:** A promise that the bytes behind this URL will never change.
- **Purge:** Telling the CDN to drop its stored copy of a URL right away.

> 💡 **Think of It Like This**
> 
> Think of a family in Pune that buys a printed panchang once a year. Its dates never change so nobody rechecks it. That is a hashed asset.
> 
> The milkman's rate card is different. It can change any morning so the family asks him each day if the rate is the same. Most days he just nods.
> 
> **The nod is a 304. The panchang is a file you cache for a year.**

---

## 2. The Header for Hashed Assets

A hashed file name is tied to one exact set of bytes forever.

```plaintext
Cache-Control: public, max-age=31536000, immutable
```

That is one year. The `public` part lets shared caches like a CDN store it. The `immutable` part tells the browser not to revalidate even when the user presses reload.

This only works because a new release brings new names. If you ever overwrite a hashed file with different bytes then users are stuck with the old one for a year.

---

## 3. The Header for HTML

HTML has a fixed name and points to the current hashed files.

![If the file name has a hash cache it for a year as immutable and otherwise revalidate it with an ETag unless it holds private data in which case never store it](../images/caching-immutable-assets-vs-html/decide.png)

*Pick the header by asking two questions.*

Use `Cache-Control: no-cache` for index.html. It does not mean do not store. It means store it but check with the server before each use. The browser sends `If-None-Match` with the stored `ETag`. An unchanged page returns a tiny 304 and the cached HTML loads at once.

Save `no-store` for pages that hold private data like a bank statement or an order history. It forbids keeping any copy so every visit downloads the full page again.

> **Golden Rule**
> 
> Golden Rule: Hashed files get a year with `immutable`. HTML gets `no-cache` with a validator. Nothing gets one shared rule.

---

## 4. Browser Rules vs CDN Rules

The browser and the CDN read the same header in different ways.

![The browser reads max age and cannot be cleared by you while the CDN reads s maxage first and can be purged by the deploy script](../images/caching-immutable-assets-vs-html/layers.png)

*You control the CDN copy but not the browser copy.*

A shared cache prefers `s-maxage` over `max-age`. So HTML can stay at the edge for a few minutes while the browser still revalidates each visit.

```plaintext
Cache-Control: no-cache, s-maxage=300, stale-while-revalidate=60
```

With `stale-while-revalidate` the edge serves the old HTML for up to a minute after expiry and fetches a new one in the background.

---

## 5. The Deploy Order and CDN Purge

The order of uploads decides whether a visitor ever sees a broken page.

![The build uploads new hashed assets first then uploads index.html then purges index.html at the CDN so the next visit gets everything new](../images/caching-immutable-assets-vs-html/deploy.png)

*Assets first and HTML last and then purge.*

Upload the new hashed files first and keep the old ones for open tabs. Then upload index.html and purge only that URL at the CDN. Purging hashed files only makes the edge fetch them again.

To confirm the result run `curl -I` on both kinds of URL or open the DevTools Network panel and read the response headers.

```bash
curl -I https://example.com/
curl -I https://example.com/assets/app.7b3d.js
```

---

## 6. Fixed Names and Service Workers

Some files cannot carry a hash because others find them by name.

| File | Suggested header |
|---|---|
| robots.txt | `max-age=3600` or `no-cache` |
| manifest.webmanifest | `no-cache` so icon and name changes reach users |
| favicon.ico | A day at most |
| sw.js service worker | `no-cache` and never a long `max-age` |

The service worker script matters most. The browser checks sw.js for changes on navigation. A long cache would delay that check. Browsers skip the HTTP cache for this check by default but a CDN can still serve a stale copy.

When a new worker installs it waits until old tabs close. Then it activates and the new precache of hashed files takes over. Many apps then show a small refresh banner.

---

## 7. A Real Story: The Dosa Menu That Lagged a Day

Davangere in Karnataka is famous for its benne dosa. A local startup runs a site where people order dosa from twelve small eateries.

Founder Mallikarjun Hiremath raised prices one evening after a ghee price hike. The next morning the eateries complained that orders still came in at the old prices. Developer Deepika Angadi opened DevTools and saw `max-age=86400` on every file.

> 💡 **Step by Step**
> 
> - Deepika ran `curl -I` on index.html and app.js and found one rule for both.
> - She set `no-cache` with an `ETag` on the HTML.
> - She gave every hashed file a year with `immutable`.
> - Lead Venkatesh Kulkarni set `s-maxage=300` for HTML at the CDN.
> - He added a purge of index.html as the last step of the deploy script.

![The dosa site moved from one day caching on every file to revalidating HTML and caching hashed files for a year so new prices showed on the next visit](../images/caching-immutable-assets-vs-html/story.png)

*Two rules replaced one rule and prices showed at once.*

---

## 8. Simulating a Returning Visitor

This script follows one visitor over three visits with a deploy between the first two. It runs once with a single one day rule and once with the split. It needs Node.js 18 or newer and no packages.

```js
const releases = {
  v1: { "index.html": { etag: "h1", refs: ["app.4f1a.js", "style.9c2e.css"] } },
  v2: { "index.html": { etag: "h2", refs: ["app.7b3d.js", "style.9c2e.css"] } },
};

const setups = {
  "Everything max-age=86400": () => 86400,
  "HTML no-cache and hashed files immutable": (file) => (file === "index.html" ? 0 : 31536000),
};

const visits = [
  { name: "Visit 1", hour: 0 },
  { name: "Visit 2", hour: 5 },
  { name: "Visit 3", hour: 30 },
];
const deployHour = 3;

function live(hour) {
  return hour >= deployHour ? "v2" : "v1";
}

function run(title, maxAge) {
  console.log(title);
  const cache = new Map();
  for (const visit of visits) {
    const now = visit.hour * 3600;
    const server = releases[live(visit.hour)];
    const result = { cache: [], revalidated: [], downloaded: [] };
    const get = (file, etag, release) => {
      const entry = cache.get(file);
      if (entry && now - entry.stored < maxAge(file)) {
        result.cache.push(file);
        return entry;
      }
      if (entry && entry.etag === etag) {
        entry.stored = now;
        result.revalidated.push(file);
        return entry;
      }
      const fresh = { stored: now, etag, release };
      cache.set(file, fresh);
      result.downloaded.push(file);
      return fresh;
    };
    const html = get("index.html", server["index.html"].etag, live(visit.hour));
    const refs = releases[html.release]["index.html"].refs;
    for (const file of refs) get(file, file, html.release);
    const fresh = html.release === live(visit.hour);
    console.log(`  ${visit.name} at hour ${visit.hour} (server has ${live(visit.hour)})`);
    console.log(`    from cache:     ${result.cache.join(", ") || "none"}`);
    console.log(`    304 revalidate: ${result.revalidated.join(", ") || "none"}`);
    console.log(`    200 download:   ${result.downloaded.join(", ") || "none"}`);
    console.log(`    user sees ${html.release} ${fresh ? "(latest)" : "(STALE)"}`);
  }
  console.log("");
}

console.log(`Deploy of v2 happens at hour ${deployHour}\n`);
for (const [title, maxAge] of Object.entries(setups)) run(title, maxAge);
```

Run it with `node visits.mjs` after saving it as visits.mjs.

```plaintext
Deploy of v2 happens at hour 3

Everything max-age=86400
  Visit 1 at hour 0 (server has v1)
    from cache:     none
    304 revalidate: none
    200 download:   index.html, app.4f1a.js, style.9c2e.css
    user sees v1 (latest)
  Visit 2 at hour 5 (server has v2)
    from cache:     index.html, app.4f1a.js, style.9c2e.css
    304 revalidate: none
    200 download:   none
    user sees v1 (STALE)
  Visit 3 at hour 30 (server has v2)
    from cache:     none
    304 revalidate: style.9c2e.css
    200 download:   index.html, app.7b3d.js
    user sees v2 (latest)

HTML no-cache and hashed files immutable
  Visit 1 at hour 0 (server has v1)
    from cache:     none
    304 revalidate: none
    200 download:   index.html, app.4f1a.js, style.9c2e.css
    user sees v1 (latest)
  Visit 2 at hour 5 (server has v2)
    from cache:     style.9c2e.css
    304 revalidate: none
    200 download:   index.html, app.7b3d.js
    user sees v2 (latest)
  Visit 3 at hour 30 (server has v2)
    from cache:     app.7b3d.js, style.9c2e.css
    304 revalidate: index.html
    200 download:   none
    user sees v2 (latest)
```

With one rule the second visit shows the old release. With the split the visitor sees the new one at once and downloads only the changed script. The third visit costs a single 304.

---

## 9. Common Mistakes

Teams repeat these often.

- **Reading `no-cache` as do not store.** Teams then pick `no-store` and lose cheap 304 answers.
- **One rule for every file.** Either stale HTML or wasted downloads follow.
- **Purging the whole CDN on deploy.** The origin gets flooded for files that never changed.
- **Long caching on sw.js.** App updates reach users days late.
- **Overwriting a hashed file.** Some users keep the wrong bytes for a year.

---

## 10. Interview Questions

These come up when the talk turns to deploys.

| Question | Short Answer |
|---|---|
| What header do hashed assets get? | `public, max-age=31536000, immutable` |
| What does `no-cache` mean? | Store it but revalidate with the server before each use. |
| When do you use `no-store`? | Only for pages with private data. |
| Why use `s-maxage` on HTML? | The CDN holds it briefly while browsers still revalidate. |
| What do you purge on deploy? | Only index.html and other fixed names. |
| How do you check headers? | The DevTools Network panel or `curl -I` on the URL. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Hashed files and fixed name files need different headers.
- Hashed assets get a year plus `immutable`.
- HTML gets `no-cache` with an `ETag` or `Last-Modified`.
- Use `no-store` only for private pages.
- `s-maxage` and `stale-while-revalidate` tune the CDN copy.
- Upload assets first and HTML last and then purge the HTML.
- Keep the cache life of sw.js and the manifest short.

The next lesson **Compression with Gzip and Brotli** makes every one of these downloads smaller.
