# Content Hashing and Cache Busting

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/content-hashing-and-cache-busting

The last lesson showed how config values get baked into the bundle. Now that bundle has to reach users. Browsers cache JavaScript and CSS hard. So after a deploy many users keep running the old app.js until something forces a fresh download.

![Files with the same name every deploy stay stale in the browser while names built from content change only when the bytes change](../images/content-hashing-and-cache-busting/overview.png)

*Why the file name should come from the file content.*

This lesson covers the stale cache problem and the old fixes. Next come content hashes and the manifest and why HTML is never hashed. Then we cover hash cascades and stable ids and vendor chunks and finish with the deploy mismatch that breaks lazy routes.

---

## 1. Understanding Cache Busting Terms

These words show up in every bundler config.

- **Stale cache:** The browser serves an old copy of a file after a newer one is live.
- **Cache busting:** Any trick that makes the browser fetch a file again.
- **Content hash:** A short code computed from the file bytes and placed in the name.
- **Manifest:** A JSON map from source names to the hashed output names.
- **Hash cascade:** One small change that alters the hashes of files that never changed.
- **Chunk load error:** A failed lazy import because the file is missing on the server.

> 💡 **Think of It Like This**
> 
> Think of a school notice board in a small town. If the principal pins a fresh circular with the same title as last week then parents walk past it.
> 
> If every circular carries its own number then a changed number tells everyone to read again. An old circular keeps its number and nobody rereads it.
> 
> **The circular number is the content hash. The notice board itself is the HTML that always shows the latest numbers.**

---

## 2. The Stale Cache Problem and Old Fixes

A file named app.js looks the same to the browser on every deploy.

| Approach | What goes wrong |
|---|---|
| Plain app.js with long caching | Users run old code until the cache expires |
| Query string like app.js?v=12 | Some CDNs and proxies ignore the query or skip caching it |
| Build timestamp in the name | Every file changes on every build even if untouched |
| Manual version bump | Someone forgets and the old file stays cached |

---

## 3. Content Hashes in File Names

The fix is to name each file after a hash of its own bytes.

![The bundler hashes the chunk bytes and saves the file with the hash in its name and a manifest maps it into the HTML script tag](../images/content-hashing-and-cache-busting/naming.png)

*From chunk bytes to the script tag in the HTML.*

In webpack you write `[name].[contenthash].js` as the output filename. Vite and Rollup do this by default in production. Same bytes always give the same name. Changed bytes always give a different name. So hashed files can be cached for a year and marked immutable.

A manifest like Vite `.vite/manifest.json` maps source names to hashed names. A server rendered app reads it to print script tags and a static site gets them written into index.html.

> **Golden Rule**
> 
> Golden Rule: Hash every asset and never hash the HTML. The HTML is the one fixed address that points to all the changing names.

A hashed index.html would leave nobody able to find the latest one. So HTML keeps a plain name and a short cache life.

---

## 4. The Hash Cascade

A chunk hash can change even when its own code did not.

![When the entry holds chunk names a cart change also changes the entry hash while a runtime file or import map keeps the entry cached](../images/content-hashing-and-cache-busting/cascade.png)

*Moving chunk names out of the entry stops the cascade.*

The entry often holds the hashed names of the chunks it lazy loads. Change the cart chunk and its new name lands inside the entry text so the entry hash changes too. The cascade climbs up every parent in the import chain.

- **Runtime chunk:** webpack `runtimeChunk: "single"` moves the chunk map into one tiny file.
- **Import maps:** The HTML maps bare names to hashed URLs so modules import stable names.
- **Stable ids:** `moduleIds: "deterministic"` stops ids shifting when a module is added elsewhere.
- **Vendor chunk:** React and other libraries sit in their own chunk that rarely changes.

---

## 5. The Deploy Mismatch

Hashing opens a new gap during deploys.

![A tab running old HTML lazy loads a route and works if the old chunk is still on the server or catches the error and reloads once if it is gone](../images/content-hashing-and-cache-busting/mismatch.png)

*Old tabs need old chunks or a safe reload.*

A user opened the app before your deploy and kept it open. Their HTML still points at yesterday's chunk names. If the deploy deleted those files then the next lazy route fails. Keep old assets on the server for a week or two. Then catch the chunk load error and reload the page once. In Vite the `vite:preloadError` event marks it.

---

## 6. A Real Story: The Feed Price Screen That Would Not Update

Bhimavaram in Andhra Pradesh is a big hub for shrimp farming. A local startup runs a web app where pond owners check feed prices and place orders.

Founder Srinivas Bhupathiraju changed feed prices one Monday morning. By Wednesday farmers were still calling about the old rates. Developer Lavanya Penmetsa found that their CDN ignored query strings in its cache key. So the old app.js kept being served.

> 💡 **Step by Step**
> 
> - Lavanya removed the ?v=12 tag and turned on content hashes in the bundler.
> - She gave the HTML a short cache life and the hashed files a long one.
> - The next deploy deleted old chunks and farmers with open tabs saw a blank cart.
> - Lead Harsha Datla changed the upload to keep old files on S3 for two weeks.
> - He added a one time reload when a chunk fails to load.

![The app moved from a query string tag to content hashes and kept old chunks for two weeks so new prices showed on the next visit](../images/content-hashing-and-cache-busting/story.png)

*Hashes fixed stale prices and kept files fixed blank carts.*

---

## 7. A Tiny Hashing Build in JavaScript

This script hashes three files for two builds where only the cart changes. It runs once with chunk names inside the entry and once with a runtime file. It needs Node.js 18 or newer and no packages.

```js
import { createHash } from "node:crypto";

const hash = (text) => createHash("sha256").update(text).digest("hex").slice(0, 8);

const build1 = {
  "vendor.js": "export const react = 'react 18.3.1';",
  "cart.js": "export const total = (items) => items.length * 120;",
  "main.js": "import('./CART').then((m) => m.total([1, 2]));",
};

const build2 = {
  ...build1,
  "cart.js": "export const total = (items) => items.reduce((s, i) => s + i.price, 0);",
};

function bundle(files, useRuntime) {
  const names = {};
  for (const file of ["vendor.js", "cart.js"]) {
    names[file] = file.replace(".js", `.${hash(files[file])}.js`);
  }
  if (useRuntime) {
    const map = JSON.stringify({ cart: names["cart.js"] });
    names["main.js"] = `main.${hash(files["main.js"])}.js`;
    names["runtime.js"] = `runtime.${hash(map)}.js`;
  } else {
    const entry = files["main.js"].replace("CART", names["cart.js"]);
    names["main.js"] = `main.${hash(entry)}.js`;
  }
  return names;
}

function compare(title, useRuntime) {
  console.log(title);
  const before = bundle(build1, useRuntime);
  const after = bundle(build2, useRuntime);
  const fetch = [];
  for (const file of Object.keys(before)) {
    const same = before[file] === after[file];
    console.log(`  ${before[file].padEnd(20)} -> ${after[file].padEnd(20)} ${same ? "cached" : "download"}`);
    if (!same) fetch.push(file);
  }
  console.log(`  returning user downloads: ${fetch.join(", ")}\n`);
}

compare("Entry embeds the chunk name", false);
compare("Chunk names live in a runtime file", true);
```

Save it as hashbuild.mjs and run `node hashbuild.mjs` in a terminal.

```plaintext
Entry embeds the chunk name
  vendor.0d4b0a89.js   -> vendor.0d4b0a89.js   cached
  cart.27f5c7a3.js     -> cart.539862ed.js     download
  main.65709e12.js     -> main.da14f284.js     download
  returning user downloads: cart.js, main.js

Chunk names live in a runtime file
  vendor.0d4b0a89.js   -> vendor.0d4b0a89.js   cached
  cart.27f5c7a3.js     -> cart.539862ed.js     download
  main.0d84587f.js     -> main.0d84587f.js     cached
  runtime.74c9d059.js  -> runtime.d36a72c7.js  download
  returning user downloads: cart.js, runtime.js
```

The vendor file keeps its name in both runs. In the first run the entry holds the cart name so main.js downloads again. In the second only the cart and a tiny runtime change.

---

## 8. Common Mistakes

These show up often.

- **Caching index.html for a long time.** Users never see the new hashed names.
- **Deleting old assets on deploy.** Open tabs hit missing chunks.
- **Using a build timestamp as the version.** Every file busts on every release.
- **Ignoring the cascade.** One small edit forces a large download.
- **Putting libraries in the app chunk.** React downloads again with every feature change.

---

## 9. Interview Questions

Expect these when the talk turns to deploys and caching.

| Question | Short Answer |
|---|---|
| Why use content hashes over ?v=12? | Names change only with bytes and every cache respects a path change. |
| Why not hash index.html? | It is the fixed entry that points at all hashed files. |
| What is a hash cascade? | A child chunk change alters the hash of every parent that embeds its name. |
| How do you stop the cascade? | Use a runtime chunk or import map and deterministic ids. |
| Why split a vendor chunk? | Libraries change rarely so they stay cached across releases. |
| How do you handle a chunk load error? | Keep old assets for a while and reload the page once. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Same file names on every deploy leave users on stale code.
- Query strings and timestamps are weak cache busters.
- Content hashes change a name only when its bytes change.
- A manifest maps source names to hashed names for the HTML.
- HTML keeps a plain name because it points at every asset.
- Runtime chunks and stable ids and vendor chunks stop needless downloads.
- Keep old assets after a deploy and reload once on a chunk load error.

The next lesson **Caching Immutable Assets vs HTML** sets the exact headers for hashed files and HTML.
