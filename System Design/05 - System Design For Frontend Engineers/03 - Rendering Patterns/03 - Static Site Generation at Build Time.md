# Static Site Generation at Build Time

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/static-site-generation-at-build-time

Some pages look exactly the same for every visitor. A travel guide or a docs page or a blog post does not change between one reader and the next. Rendering it again for every request wastes work. **Static site generation** or SSG renders such pages once when you build and deploy the site. The output is a folder of plain HTML files that a CDN serves to everyone. No server code runs when a visitor arrives. Pages come back fast and cheap and they can survive a sudden flood of traffic. The price is that content stays frozen until someone builds the site again.

![Content from a CMS or Markdown files goes into a build that renders every route to HTML. The folder of HTML and hashed assets is uploaded to a CDN in one deploy. Every visitor then gets the same file](../images/static-site-generation-at-build-time/overview.png)

*SSG does the rendering once at deploy time and never per visit.*

This lesson explains what happens during a build and what the visitor receives. It covers what SSG cannot do well and how sites work around it. You will read how a trek guide site in Shimla survived the first snowfall of the season by turning its pages into files. A tiny static site generator in JavaScript then shows the build and its trade offs in action.

---

## 1. Understanding Static Site Generation

These terms come up whenever a team talks about building pages ahead of time.

- **Static site generation:** Rendering pages to HTML files during the build instead of during each request.
- **Build time:** The moment the site is built and deployed. Data fetched then is baked into the HTML.
- **Route list:** The full set of URLs to build. Pages with a parameter such as a slug need that list before the build can start.
- **Static export:** The folder of HTML and CSS and JavaScript and images that the build produces.
- **CDN edge:** A server close to the visitor that holds a copy of each file.
- **Rebuild hook:** A URL that starts a new build. A CMS can call it whenever an editor publishes.

> 💡 **Think of It Like This**
> 
> Think about the morning newspaper. Late at night the press prints one edition and runs off thousands of copies. By six the hawker has dropped a copy at every door. Handing over one more copy costs almost nothing because the real work happened once in the night.
> 
> Every reader gets the same paper. Nobody gets an edition with only their own colony's news. A match that ends at two in the morning misses the press run. Readers see the result only in the next edition.
> 
> **The night press run is the build. Each copy is the same HTML file served from a CDN. The hawker is the CDN edge near the reader. The late match result is content that changed after the build and waits for the next deploy.**

---

## 2. What Happens During a Build

Tools such as Astro and Hugo and Eleventy and Next.js with a static export all follow the same broad steps.

1. **Collect the routes.** The build lists every URL it must produce. Fixed pages are known already. Pages with a slug need a list from the CMS or the file system.
2. **Fetch the data.** For each route the build reads Markdown files or calls the CMS API.
3. **Render to HTML.** Components run once per route and their output is written to a file.
4. **Bundle the assets.** CSS and JavaScript and images get hashed names so they can be cached for a long time.
5. **Upload.** The whole folder goes to a CDN or a storage bucket in one deploy.

In the Next.js App Router the route list comes from `generateStaticParams`. Setting `output: "export"` in the config makes the build write plain files.

```js
export async function generateStaticParams() {
  const guides = await cms.getAllGuides();
  return guides.map((guide) => ({ slug: guide.slug }));
}

export default async function GuidePage({ params }) {
  const { slug } = await params;
  const guide = await cms.getGuide(slug);
  return <Guide guide={guide} />;
}
```

The build calls the first function once and renders the page for every slug it returns. Each tool lays out its output a little differently. The result is roughly the folder below.

```plaintext
dist/
  index.html
  guides/
    kufri-in-winter/index.html
    narkanda-ski-slopes/index.html
  assets/
    guide-7c1d.js
    site-3a90.css
```

---

## 3. What the Visitor Gets

A visit to a static page is about as simple as the web gets.

![One build of 900 guide pages produces 900 HTML files on a CDN. Readers in Shimla and Pune and Kolkata all get the same files](../images/static-site-generation-at-build-time/fanout.png)

*Render once. Serve the same file to everyone.*

- **Very low TTFB.** The file already sits on an edge near the visitor and no code runs.
- **Early content.** Text and image tags are in the HTML just as with SSR.
- **Hydration only where needed.** Interactive parts still load their JavaScript and hydrate. A page of plain text can ship almost none.
- **No server load per visit.** Ten visitors or a million cost your own servers almost nothing because the CDN answers.
- **Simple failure modes.** There is no database or render step to fall over during a rush.

---

## 4. What SSG Cannot Do Well

Every strength of SSG comes from rendering before anyone asks. Every weakness comes from the same place.

| Limit | Why It Happens | Common Workaround |
|---|---|---|
| Content goes stale | The HTML only changes when the site is built again | Rebuild from a CMS hook whenever an editor publishes |
| Builds get slow | Every added page adds to every build | Keep data fetching fast and watch the build time as the site grows |
| No personal content | Every visitor gets the same file | Fetch the user's data in the browser after load |
| Unknown URLs | A page must be in the route list to exist | Use another rendering pattern for those routes |
| Data that changes by the minute | No rebuild schedule can keep up with it | Fetch that part from an API in the browser |

The second row hurts most as a site grows. A full build renders every page even when one word changed.

![At 400 ms a page a full build of 100 pages takes under a minute and 900 pages take about 6 minutes. 4,000 pages take about 27 minutes and 20,000 pages take over 2 hours](../images/static-site-generation-at-build-time/buildtime.png)

*Doubling the pages doubles the wait for every deploy.*

Live data has a standard answer. Parts that change rarely are baked into the HTML. Parts that change often load from a small API after the page shows.

![Guide text and photos and the route map and the packing list are built into the HTML. Road status and weather at the top and homestay rooms still available are fetched in the browser](../images/static-site-generation-at-build-time/split.png)

*Bake in what changes rarely. Fetch what changes often.*

---

## 5. Keeping SSG Practical

A few habits keep a static site fresh and fast as it grows.

1. **Rebuild on publish.** Connect the CMS to a rebuild hook so editors do not have to ask a developer.
2. **Watch build time.** Measure it as the site grows. A build that takes forty minutes makes every typo fix take forty minutes.
3. **Cache the right way.** Hashed assets can be cached for a year. HTML should be revalidated or cleared from the CDN on each deploy so the new build reaches people.
4. **Ship a real 404 page.** Any URL outside the route list lands there.
5. **Keep JavaScript small.** A static page that loads a large bundle gives back much of the speed it gained.

> **Golden Rule**
> 
> Use SSG for pages that look the same for everyone and change less often than you deploy. Load the parts that change faster from an API in the browser.

---

## 6. A Real Story: The Snowfall Guide That Took the Site Down

Shimla is the gateway to the hills of Himachal Pradesh. A travel startup there publishes guides to about nine hundred treks and villages and snow points across the state. Most readers find a guide through search or a link shared in a family group before a weekend trip.

Every page was rendered on one server from the database on each visit. On a normal day that was fine. Then the first snowfall of December arrived. A guide on where to see snow near Shimla that week was shared widely and traffic jumped about forty times within an hour. The server's CPU sat at full load and pages started timing out. The busiest day of the year was the day nobody could read a guide.

Founder Rohan Thakur asked frontend developer Ishani Negi for a fix before the next snowfall. The guides changed perhaps twice a week. Only two things on each page changed every hour. Those were whether the road was open and the weather at the top.

> 💡 **Step by Step**
> 
> - She moved the guides to a static build that rendered all nine hundred pages into HTML files.
> - She uploaded each build to a CDN and kept the old server only for the editors.
> - She replaced the road status and weather in the HTML with an empty box filled from a small JSON API after the page loaded.
> - She connected the CMS to a rebuild hook so publishing a guide started a new build.
> - She added a proper 404 page for trek names that did not exist.

![Before the change pages were rendered on the server for every visit with road and weather inside the HTML. The snowfall rush caused timeouts within an hour and a typo fix went live at once. After it pages are rendered once in each build and road and weather come from a small JSON API. The site had no errors at fifty times the traffic and a typo fix goes live after a six minute build](../images/static-site-generation-at-build-time/story.png)

*The pages moved from a busy server to plain files on a CDN.*

At the next snowfall traffic rose about fifty times and the site did not notice. The team lives with one cost. A typo fix now waits for a six minute build. With three thousand village pages planned that wait will keep growing.

---

## 7. Build a Tiny Static Site in Code

This demo is a very small static site generator. It renders three guides from a fake CMS into a map of files. Then it serves visits from that map and shows what happens when content changes after the build.

The code needs Node.js 18 or newer and uses no packages.

```js
const cms = [
  { slug: "kufri-in-winter", title: "Kufri in Winter", body: "Snow points and the best time to reach before the crowds." },
  { slug: "narkanda-ski-slopes", title: "Narkanda Ski Slope", body: "Gear rental and beginner runs and where to stay." },
  { slug: "chail-day-trip", title: "Chail Day Trip", body: "The cricket ground and the forest walk and the road from Kufri." },
];

const escapeHtml = (text) => text.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);

const renderGuide = (g) =>
  `<!doctype html><html lang="en"><head><title>${escapeHtml(g.title)}</title></head><body><h1>${escapeHtml(g.title)}</h1><p>${escapeHtml(g.body)}</p><div id="road-status"></div><script type="module" src="/assets/guide-7c1d.js"></script></body></html>`;

let renders = 0;

function build(entries) {
  const files = new Map();
  for (const g of entries) {
    files.set(`/guides/${g.slug}/`, renderGuide(g));
    renders += 1;
  }
  files.set("/404", "<!doctype html><title>Not found</title><h1>Guide not found</h1>");
  return files;
}

function serve(files, path) {
  const body = files.get(path);
  return body ? { status: 200, body } : { status: 404, body: files.get("/404") };
}

let ssrRenders = 0;

function serveSsr(path) {
  const g = cms.find((entry) => `/guides/${entry.slug}/` === path);
  if (!g) return { status: 404 };
  ssrRenders += 1;
  return { status: 200, body: renderGuide(g) };
}

const h1 = (html) => html.match(/<h1>(.*?)<\/h1>/)[1];

console.log("Build");
let site = build(cms);
for (const [path, html] of site) if (path !== "/404") console.log(`  ${path}index.html`.padEnd(42) + `${html.length} bytes`);
console.log(`  ${renders} renders during the build\n`);

const before = renders;
const paths = [...site.keys()].filter((p) => p !== "/404");
for (let i = 0; i < 10000; i++) {
  serve(site, paths[i % paths.length]);
  serveSsr(paths[i % paths.length]);
}
console.log("10000 visits after the deploy");
console.log(`  renders during visits with SSG  ${renders - before}`);
console.log(`  renders during visits with SSR  ${ssrRenders}\n`);

console.log("An editor fixes a title in the CMS");
cms[1].title = "Narkanda Ski Slopes";
console.log(`  live site before the rebuild  ${h1(serve(site, "/guides/narkanda-ski-slopes/").body)}`);
site = build(cms);
console.log(`  live site after the rebuild   ${h1(serve(site, "/guides/narkanda-ski-slopes/").body)}\n`);

console.log("A new guide is published after the deploy");
cms.push({ slug: "hatu-peak-walk", title: "Hatu Peak Walk", body: "A short climb to the temple at the top above Narkanda." });
console.log(`  /guides/hatu-peak-walk/ before the rebuild  ${serve(site, "/guides/hatu-peak-walk/").status}`);
site = build(cms);
console.log(`  /guides/hatu-peak-walk/ after the rebuild   ${serve(site, "/guides/hatu-peak-walk/").status}\n`);

console.log("Full build time if each page takes 400 ms to fetch and render");
for (const pages of [100, 900, 4000, 20000]) {
  const minutes = (pages * 400) / 60000;
  console.log(`  ${String(pages).padStart(6)} pages  ${minutes.toFixed(1).padStart(6)} minutes`);
}
```

Save the file as tiny_ssg.mjs and run `node tiny_ssg.mjs` in a terminal.

```plaintext
Build
  /guides/kufri-in-winter/index.html      269 bytes
  /guides/narkanda-ski-slopes/index.html  266 bytes
  /guides/chail-day-trip/index.html       273 bytes
  3 renders during the build

10000 visits after the deploy
  renders during visits with SSG  0
  renders during visits with SSR  10000

An editor fixes a title in the CMS
  live site before the rebuild  Narkanda Ski Slope
  live site after the rebuild   Narkanda Ski Slopes

A new guide is published after the deploy
  /guides/hatu-peak-walk/ before the rebuild  404
  /guides/hatu-peak-walk/ after the rebuild   200

Full build time if each page takes 400 ms to fetch and render
     100 pages     0.7 minutes
     900 pages     6.0 minutes
    4000 pages    26.7 minutes
   20000 pages   133.3 minutes
```

Here is what each part of the code does.

1. **cms.** The content the editors manage.
2. **renderGuide.** Turns one guide into a full HTML page. It escapes the text and leaves an empty box for the road status.
3. **build.** Renders every guide once and stores the result under its URL. It also adds a 404 page.
4. **serve and serveSsr.** The first only looks up a file. The second renders the page again on every visit for comparison.

Ten thousand visits cause zero renders on the static site and ten thousand on the server rendered one. The title fix in the CMS stays invisible until a rebuild. A new guide returns 404 until a build includes it. The last table shows the cost that grows with the site. At 400 ms per page a full build of twenty thousand pages takes over two hours.

Try these changes yourself.

1. Change the time per page from 400 to 50 and see how many pages fit in a ten minute build.
2. Add an author field to each guide and print it on every page.
3. Make build skip guides that did not change since the last build and count the renders.

---

## 8. Common Mistakes

These mistakes either break the promise of one file for everyone or make the build a bottleneck.

- Putting user specific data in pages that every visitor shares.
- Forgetting to rebuild when content changes so the site goes stale.
- Using SSG for pages whose data changes every few minutes.
- Letting build time grow until every typo fix takes half an hour.
- Caching HTML for days at the CDN without clearing it on deploy.
- Shipping a heavy bundle on a page that only needs to show text.

---

## 9. Interview Questions

These questions check whether you know when building ahead of time pays off.

| Question | Short Answer |
|---|---|
| What is static site generation? | Rendering pages to HTML files at build time and serving the same files to every visitor from a CDN. |
| Why is TTFB so low with SSG? | The file already sits on a nearby edge and no code runs per request. |
| What kind of page suits SSG? | Pages that look the same for everyone and change less often than you deploy such as docs and guides and blogs. |
| How does a static page show personal or live data? | It loads that data from an API in the browser after the page shows. |
| What happens when content changes? | Nothing until the site is rebuilt. A CMS hook can start the rebuild on publish. |
| What is the main scaling problem of SSG? | Build time grows with the number of pages. |
| Why must dynamic routes list their paths? | The build can only produce pages for URLs it knows about before it starts. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- SSG renders pages once at build time.
- A CDN serves the same file to every visitor with no server work.
- TTFB is tiny and content shows early.
- Content stays frozen until the next build.
- Personal and fast changing data loads in the browser.
- Build time grows with the number of pages.

The next lesson **Incremental Static Regeneration** keeps the speed of static files while refreshing pages one at a time without a full rebuild.
