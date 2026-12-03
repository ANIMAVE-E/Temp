# Deploying a Static Frontend

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/deploying-a-static-frontend

The last lesson made builds fast. Now those files must reach users without breaking anyone already on the site. A static deploy looks like a file copy but its order decides whether users see a blank page.

![A static frontend ships index.html and hashed JS and CSS with no server code while storage holds the files and a CDN serves them and the API lives on another origin](../images/deploying-a-static-frontend/overview.png)

*Static files sit in storage behind a CDN and the API lives elsewhere.*

We cover hosting and the safe upload order and SPA routing. We end with headers and rollback and the CI pipeline.

---

## 1. Understanding Static Deploy Terms

These words come up in every hosting setup.

- **Static frontend:** HTML and JS and CSS files with no server code running per request.
- **Origin:** The place the CDN fetches files from such as an S3 bucket.
- **Purge:** Telling the CDN to drop a cached file so the next request fetches it again.
- **SPA fallback:** Serving index.html for app routes that have no real file.
- **Atomic deploy:** A release that goes live all at once.
- **Active pointer:** The one setting that picks the live stored build.

> 💡 **Think of It Like This**
> 
> A state bus depot is changing routes at a small town bus stand. The buses must be ready before the timetable board is repainted.
> 
> If the board goes up first then passengers wait for buses that do not exist yet. Old buses keep running for a while because people who boarded earlier still need to reach home.
> 
> **The buses are your hashed assets. The timetable board is index.html and it changes last.**

---

## 2. Where Static Sites Are Hosted

Every option comes down to storage plus a CDN.

| Option | What you manage | Good fit |
|---|---|---|
| S3 with CloudFront or Cloudflare | Bucket and CDN rules and headers | Teams that want full control |
| Netlify or Vercel | A config file and the build command | Fast setup with previews built in |
| Cloudflare Pages | A project linked to the repo | Global edge with a free tier |
| GitHub Pages | A branch or an Actions workflow | Docs and small public sites |

The API sits on its own origin such as api.example.in so the host runs no server code.

---

## 3. The Safe Upload Order

index.html names the asset files. So those files must exist before it does.

![Upload hashed assets first then index.html last then purge index.html on the CDN and keep old assets around](../images/deploying-a-static-frontend/order.png)

*Assets go up first and the HTML goes up last.*

The **Content Hashing and Cache Busting** lesson gave every asset a unique name so new uploads never touch old ones. **Caching Immutable Assets vs HTML** kept HTML on a short cache. A purge of index.html makes the switch instant for new visitors. **Compression with Gzip and Brotli** and **Source Maps** are handled at build time as before.

> **Golden Rule**
> 
> Golden Rule: Never delete the assets of the last release right after a deploy. Open tabs still ask for their lazy chunks.

A tab opened an hour ago still asks for the old checkout chunk. Keep old files for a few weeks and let a storage lifecycle rule clean them up.

---

## 4. SPA Routing and Real 404s

A single page app has routes like /orders/42 with no file behind them.

![A missing path that looks like a file returns a real 404 while any other path serves index.html with status 200 so the client router can draw the page](../images/deploying-a-static-frontend/fallback.png)

*App routes get index.html and missing files get a real 404.*

Rewrite unknown paths to index.html so a refresh or a shared link works but never for missing assets. Otherwise a missing chunk comes back as HTML and the browser fails to parse it as JavaScript.

```plaintext
/assets/*   404 if the file is missing
/*          /index.html   200
```

---

## 5. HTTPS and Custom Domains and Headers

The CDN is also your front door for security.

Point the custom domain at the CDN with a CNAME record. Platforms issue a free TLS certificate and CloudFront takes one from ACM. Redirect all HTTP traffic to HTTPS.

A static site has no server to add headers so set them as CDN response rules. A Content Security Policy limits where scripts may load from. HSTS tells browsers to use HTTPS only.

---

## 6. Atomic Deploys and Instant Rollback

The best deploys never edit files that users are reading.

![Every build is stored whole in its own folder and an active pointer chooses one so deploy and rollback both just move the pointer](../images/deploying-a-static-frontend/pointer.png)

*Deploy and rollback both move one pointer.*

Each build goes into its own folder such as builds/42. A deploy uploads the whole folder and then moves the pointer. Rollback moves it back with no rebuild and no upload. Netlify and Vercel work this way.

---

## 7. From Push to Live in CI

A good pipeline runs the same steps for every commit.

| Stage | What happens |
|---|---|
| Install and test | Cached install then lint and type check and unit tests |
| Build | One production build with hashed file names |
| Upload | Assets with long cache headers then HTML with a short one |
| Switch | Move the pointer or purge index.html on the CDN |

Build time variables like `VITE_API_URL` bake values into the bundle and force one build per environment. Runtime config loads a small `/config.json` at startup so one build moves from staging to production unchanged.

---

## 8. A Real Story: The Sale That Showed a Blank Page

Khurja in Uttar Pradesh is famous for its ceramic pottery. A local startup sells cups and planters in bulk to shops online.

Founder Nazia Rastogi got calls about a blank page during a Diwali sale. Developer Tanvir Ahmad deployed with a sync that uploaded all files in parallel and deleted old ones.

> 💡 **Step by Step**
> 
> - Tanvir saw that the small index.html finished before the large bundles.
> - He split the deploy into an asset upload and then an HTML upload with a purge.
> - He removed the delete flag and added a thirty day lifecycle rule for old files.
> - Lead Ashish Khanna moved every build into its own folder behind an origin path.
> - The next bad release was rolled back by moving the pointer in under a minute.

![The pottery order site moved from HTML first uploads and deleted assets and slow rebuilds to assets first and kept files and a pointer rollback](../images/deploying-a-static-frontend/story.png)

*Order and kept files and a pointer fixed the blank page.*

---

## 9. Simulating a Deploy in Node

This script models a bucket and a CDN in memory. A visitor and an old open tab make requests after every step. It needs Node.js 18 or newer and no packages.

```js
const builds = {
  v1: {
    "index.html": ["app.1a2b.js", "vendor.9c8d.js"],
    lazy: "checkout.3e4f.js",
    files: ["app.1a2b.js", "vendor.9c8d.js", "checkout.3e4f.js"],
  },
  v2: {
    "index.html": ["app.5d6e.js", "vendor.9c8d.js"],
    lazy: "checkout.7a8b.js",
    files: ["app.5d6e.js", "vendor.9c8d.js", "checkout.7a8b.js"],
  },
};

const makeSite = () => {
  const bucket = new Map();
  bucket.set("index.html", "v1");
  for (const f of builds.v1.files) bucket.set(f, "v1");
  const cdn = new Map([["index.html", "v1"]]);
  return { bucket, cdn };
};

const loadHtml = (site) => {
  if (!site.cdn.has("index.html")) site.cdn.set("index.html", site.bucket.get("index.html"));
  return site.cdn.get("index.html");
};

const fetchAsset = (site, file) => (site.bucket.has(file) ? 200 : 404);

const visit = (site, stats) => {
  const version = loadHtml(site);
  const missing = builds[version]["index.html"].filter((f) => fetchAsset(site, f) === 404);
  stats.total += 1;
  if (missing.length) stats.broken += 1;
  return `new visitor got ${version} html ${missing.length ? `BROKEN 404 ${missing.join(" ")}` : "ok"}`;
};

const openTab = (site, stats) => {
  const status = fetchAsset(site, builds.v1.lazy);
  stats.total += 1;
  if (status === 404) stats.broken += 1;
  return `open v1 tab loads ${builds.v1.lazy} ${status === 404 ? "BROKEN 404" : "ok"}`;
};

const steps = {
  uploadHtml: (s) => s.bucket.set("index.html", "v2"),
  uploadApp: (s) => s.bucket.set("app.5d6e.js", "v2"),
  uploadChunk: (s) => s.bucket.set("checkout.7a8b.js", "v2"),
  purgeHtml: (s) => s.cdn.delete("index.html"),
  deleteOld: (s) => {
    s.bucket.delete("app.1a2b.js");
    s.bucket.delete("checkout.3e4f.js");
  },
};

const runDeploy = (title, order) => {
  console.log(`== ${title} ==`);
  const site = makeSite();
  const stats = { total: 0, broken: 0 };
  order.forEach((name, i) => {
    steps[name](site);
    console.log(`step ${i + 1} ${name.padEnd(11)} | ${visit(site, stats)} | ${openTab(site, stats)}`);
  });
  console.log(`broken requests ${stats.broken} of ${stats.total}`);
  console.log("");
};

runDeploy("Bad order: HTML first then delete old files", ["uploadHtml", "purgeHtml", "uploadApp", "uploadChunk", "deleteOld"]);
runDeploy("Good order: assets first then HTML then purge", ["uploadApp", "uploadChunk", "uploadHtml", "purgeHtml"]);

console.log("== Rollback by switching the pointer ==");
const releases = { "build-41": "checkout works", "build-42": "checkout works", "build-43": "pay button throws" };
let active = "build-43";
const serve = () => `active ${active} -> ${releases[active]}`;
console.log(serve());
active = "build-42";
console.log("switch pointer to build-42 and purge index.html");
console.log(serve());
console.log(`files copied 0  builds kept ${Object.keys(releases).length}`);
```

Run it with `node deploy.mjs` after saving it as deploy.mjs.

```plaintext
== Bad order: HTML first then delete old files ==
step 1 uploadHtml  | new visitor got v1 html ok | open v1 tab loads checkout.3e4f.js ok
step 2 purgeHtml   | new visitor got v2 html BROKEN 404 app.5d6e.js | open v1 tab loads checkout.3e4f.js ok
step 3 uploadApp   | new visitor got v2 html ok | open v1 tab loads checkout.3e4f.js ok
step 4 uploadChunk | new visitor got v2 html ok | open v1 tab loads checkout.3e4f.js ok
step 5 deleteOld   | new visitor got v2 html ok | open v1 tab loads checkout.3e4f.js BROKEN 404
broken requests 2 of 10

== Good order: assets first then HTML then purge ==
step 1 uploadApp   | new visitor got v1 html ok | open v1 tab loads checkout.3e4f.js ok
step 2 uploadChunk | new visitor got v1 html ok | open v1 tab loads checkout.3e4f.js ok
step 3 uploadHtml  | new visitor got v1 html ok | open v1 tab loads checkout.3e4f.js ok
step 4 purgeHtml   | new visitor got v2 html ok | open v1 tab loads checkout.3e4f.js ok
broken requests 0 of 8

== Rollback by switching the pointer ==
active build-43 -> pay button throws
switch pointer to build-42 and purge index.html
active build-42 -> checkout works
files copied 0  builds kept 3
```

The bad order breaks a visitor after the purge and the open tab once old files go. The good order breaks nobody and rollback copies no files.

---

## 10. Common Mistakes

These cause most broken static deploys.

- **Uploading HTML first.** Visitors get a page that names files not uploaded yet.
- **Deleting old assets on deploy.** Open tabs fail on their next lazy chunk.
- **Fallback for every path.** Missing scripts come back as a web page.
- **Forgetting the purge.** The CDN keeps serving the old index.html.

---

## 11. Interview Questions

These come up when the talk turns to shipping the app.

| Question | Short Answer |
|---|---|
| What makes a frontend static? | Only files are served and no code runs per request. |
| In what order do you upload files? | Hashed assets first and index.html last and then a purge. |
| Why keep old assets? | Open tabs still load their old lazy chunks. |
| How should SPA fallback work? | Unknown routes get index.html and missing files get a 404. |
| Where do security headers go? | In CDN response rules since there is no server. |
| How do you roll back fast? | Move the active pointer to an older stored build. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- A static frontend is files in storage behind a CDN with the API elsewhere.
- Upload assets first and HTML last and then purge HTML.
- Keep old assets for weeks so open tabs keep working.
- Rewrite app routes to index.html but return 404 for missing files.
- Use HTTPS on a custom domain and set CSP and HSTS at the CDN.
- Store every build whole and switch a pointer to deploy or roll back.

The next lesson **Preview Deployments** gives every pull request its own live link.
