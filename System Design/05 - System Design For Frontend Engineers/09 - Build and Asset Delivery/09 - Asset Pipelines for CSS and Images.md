# Asset Pipelines for CSS and Images

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/asset-pipelines-for-css-and-images

The last lesson showed how a dev server serves JavaScript modules on request. A real app also imports stylesheets and images and icons. The build turns those raw files into small and cache friendly outputs before they reach users.

![The CSS pipeline adds prefixes and purges unused classes and splits files while the image pipeline inlines small files and hashes and encodes large ones](../images/asset-pipelines-for-css-and-images/overview.png)

*Two pipelines that run inside the same build.*

This lesson covers what happens when JavaScript imports CSS and images. It explains PostCSS and CSS Modules and utility purging. It covers extraction and splitting and then image inlining and encoding. Runtime formats and srcset and critical CSS live in earlier lessons so here we stay with the build.

---

## 1. Understanding Asset Pipeline Terms

These words show up in bundler docs and build logs.

- **Asset:** Any file that is not JavaScript such as CSS or images or fonts.
- **PostCSS:** A tool that parses CSS and runs plugins over it.
- **Autoprefixer:** A PostCSS plugin that adds vendor prefixes for your browser targets.
- **CSS Modules:** CSS files whose class names are made unique per file.
- **Purging:** Removing utility classes that no source file uses.
- **Data URL:** A file written inline as text inside CSS or JavaScript.

> 💡 **Think of It Like This**
> 
> Think of a sweet shop packing boxes for Diwali orders. Tiny items like elaichi pouches go straight inside the main box.
> 
> Big tins get their own carton with a printed label. Sweets nobody ordered never leave the kitchen.
> 
> **Tiny pouches are inlined images. Labelled cartons are hashed files. Unordered sweets are purged CSS.**

---

## 2. Importing Assets From JavaScript

Modern bundlers treat CSS and images as modules in the same graph as your code.

![A component imports CSS and a PNG and the bundler sends each to its own loader which outputs a stylesheet or a URL string](../images/asset-pipelines-for-css-and-images/imports.png)

*Every asset import joins the module graph.*

```js
import "./card.css";
import styles from "./Button.module.css";
import heroUrl from "./hero.jpg";

export function Hero() {
  return <img src={heroUrl} className={styles.primary} alt="Banarasi saree" />;
}
```

A plain CSS import has a side effect and adds rules to the page. The image import returns a final URL such as a hashed file path. If a file is deleted the build fails at once and you never ship a broken link.

---

## 3. PostCSS and CSS Modules

PostCSS turns the CSS you write into CSS that your target browsers can read.

| Tool | What it does in the build |
|---|---|
| Autoprefixer | Adds webkit prefixes only where targets need them |
| Nesting plugin | Flattens nested rules for older browsers |
| CSS Modules | Renames .primary to something like _primary_x7k2 |
| Lightning CSS | Prefixes and lowers syntax and minifies in Rust |

Your browserslist setting decides which prefixes get added. CSS Modules give each file its own class names so two teams can both write `.title` safely. Lightning CSS can replace PostCSS for most of these jobs and runs much faster.

---

## 4. Utility CSS and Purging

Utility frameworks like Tailwind can produce thousands of small classes.

The build scans your source files for class names and keeps only those it finds. A full utility set can run to megabytes while a purged file is often under 30 KB. The scanner reads plain text so a class built from string pieces at runtime is never found.

> **Golden Rule**
> 
> Golden Rule: Write full class names in source code. A name glued together from parts at runtime gets purged and the style quietly disappears.

---

## 5. Extraction and Code Splitting

In production the CSS is usually pulled out of JavaScript into real stylesheet files.

![Injected style tags live in the JS bundle and apply after scripts run while extracted files ship separately and parse in parallel](../images/asset-pipelines-for-css-and-images/extract.png)

*Dev injects style tags while production extracts files.*

Vite extracts CSS by default and webpack uses a plugin for it. Each lazy route also gets its own CSS file. The stylesheet for the checkout page loads only when that route chunk loads.

---

## 6. Images in the Build

The bundler decides per image whether to inline it or emit a file.

![Images under 4 KB are inlined as base64 data URLs and larger ones are emitted with a content hash and can be encoded to AVIF and WebP](../images/asset-pipelines-for-css-and-images/images.png)

*Size decides between inlining and a separate file.*

Vite inlines files under 4 KB by default through `assetsInlineLimit`. Inlining saves a request but base64 adds about a third to the size and the image cannot be cached alone. Larger images get a hashed name. Tools built on sharp or squoosh can also make AVIF and WebP copies in several widths at build time.

---

## 7. SVG and the Public Folder

SVG and fixed name files need their own rules.

- **SVG as a file:** Imported as a URL and cached like any image.
- **SVG as a component:** Inlined into JSX so you can style it with currentColor.
- **SVGO:** Strips editor metadata and often cuts SVG size in half.
- **Public folder:** Copied as is with no hash for robots.txt and favicon files.

---

## 8. A Real Story: The Chanderi Saree Store That Shipped Megabytes

Chanderi in Madhya Pradesh is known for its light handloom sarees. A local startup runs a web store where weaver families sell directly.

Founder Zeenat Ansari heard that listing pages took ages on buyers' phones. Developer Arvind Koshti opened the network tab first.

> 💡 **Step by Step**
> 
> - Arvind found the full utility stylesheet at 3.4 MB because purging was switched off.
> - He set the content paths and the stylesheet fell to about 18 KB.
> - Weavers uploaded raw camera JPEGs of about 4 MB each.
> - He added a build step that made AVIF and WebP files in three widths.
> - Lead Neelam Bundela moved the logo out of the public folder so a rebrand changed its hash.

![Stylesheet fell from 3.4 MB to 18 KB and photos from 4 MB to about 90 KB while the logo got a hashed name](../images/asset-pipelines-for-css-and-images/story.png)

*Build settings fixed what code changes could not.*

---

## 9. A Tiny Asset Pipeline in JavaScript

This script prefixes a CSS rule and purges unused utilities. It then inlines small images and emits the rest with a short hash. It needs Node.js 18 or newer and no packages.

```js
const INLINE_LIMIT = 4096;

const PREFIX_NEEDED = { "user-select": ["-webkit-"], "backdrop-filter": ["-webkit-"] };

const usedHtml = `<div class="flex p-4 text-sm"><button class="btn rounded">Buy saree</button></div>`;

const utilities = [
  "flex", "grid", "hidden", "p-2", "p-4", "p-8", "m-2", "m-4",
  "text-sm", "text-lg", "text-xl", "rounded", "rounded-lg", "shadow", "shadow-lg", "border",
];

const appCss = `.btn { user-select: none; backdrop-filter: blur(4px); color: #111; }`;

function makeBytes(size, seed) {
  const out = new Uint8Array(size);
  let x = seed;
  for (let i = 0; i < size; i++) {
    x = (Math.imul(x, 1103515245) + 12345) >>> 0;
    out[i] = x >>> 24;
  }
  return out;
}

const images = [
  { name: "icon-cart.png", bytes: makeBytes(1200, 7) },
  { name: "logo.svg", bytes: makeBytes(3100, 11) },
  { name: "hero-saree.jpg", bytes: makeBytes(184000, 23) },
  { name: "weaver-photo.jpg", bytes: makeBytes(96000, 31) },
];

function hash(bytes) {
  let h = 2166136261;
  for (const b of bytes) {
    h ^= b;
    h = Math.imul(h, 16777619) >>> 0;
  }
  return h.toString(16).padStart(8, "0").slice(0, 8);
}

function autoprefix(css) {
  return css.replace(/([a-z-]+):\s*([^;]+);/g, (whole, prop, value) => {
    const prefixes = PREFIX_NEEDED[prop] || [];
    const extra = prefixes.map((p) => `${p}${prop}: ${value};`).join(" ");
    return extra ? `${extra} ${whole}` : whole;
  });
}

function utilityCss(name) {
  return `.${name} { --u: ${name.length}; padding: 0; margin: 0; }`;
}

function purge(names, html) {
  const used = new Set(html.match(/class="([^"]+)"/g).flatMap((m) => m.slice(7, -1).split(" ")));
  return names.filter((n) => used.has(n));
}

const fullUtilities = utilities.map(utilityCss).join("\n");
const keptNames = purge(utilities, usedHtml);
const keptUtilities = keptNames.map(utilityCss).join("\n");
const prefixed = autoprefix(appCss);

console.log("Step 1: autoprefix");
console.log("  in : " + appCss);
console.log("  out: " + prefixed);
console.log("");
console.log("Step 2: purge utilities");
console.log(`  classes before: ${utilities.length}  kept: ${keptNames.length} (${keptNames.join(", ")})`);
console.log(`  bytes before: ${fullUtilities.length}  after: ${keptUtilities.length}`);
console.log("");

const cssOut = prefixed + "\n" + keptUtilities;
const cssBytes = new TextEncoder().encode(cssOut);
const cssBefore = appCss.length + fullUtilities.length;

const manifest = [];
manifest.push({ src: "styles.css", before: cssBefore, out: `assets/styles-${hash(cssBytes)}.css`, after: cssBytes.length });

console.log(`Step 3: images (inline limit ${INLINE_LIMIT} bytes)`);
for (const img of images) {
  const size = img.bytes.length;
  if (size < INLINE_LIMIT) {
    const b64 = Buffer.from(img.bytes).toString("base64");
    const mime = img.name.endsWith(".svg") ? "image/svg+xml" : "image/png";
    console.log(`  ${img.name.padEnd(17)} ${String(size).padStart(6)} B  inline data URL`);
    manifest.push({ src: img.name, before: size, out: `data:${mime};base64,${b64.slice(0, 10)}...`, after: b64.length + mime.length + 13 });
  } else {
    const dot = img.name.lastIndexOf(".");
    const out = `assets/${img.name.slice(0, dot)}-${hash(img.bytes)}${img.name.slice(dot)}`;
    console.log(`  ${img.name.padEnd(17)} ${String(size).padStart(6)} B  emit file`);
    manifest.push({ src: img.name, before: size, out, after: size });
  }
}

console.log("");
console.log("Manifest");
for (const m of manifest) {
  console.log(`  ${m.src.padEnd(17)} ${String(m.before).padStart(6)} -> ${String(m.after).padStart(6)}  ${m.out}`);
}
const totalBefore = manifest.reduce((s, m) => s + m.before, 0);
const totalAfter = manifest.reduce((s, m) => s + m.after, 0);
const requests = manifest.filter((m) => m.out.startsWith("assets/")).length;
console.log("");
console.log(`Total bytes ${totalBefore} -> ${totalAfter}  separate requests ${manifest.length} -> ${requests}`);
```

Save it as assets.mjs and run `node assets.mjs` in a terminal.

```plaintext
Step 1: autoprefix
  in : .btn { user-select: none; backdrop-filter: blur(4px); color: #111; }
  out: .btn { -webkit-user-select: none; user-select: none; -webkit-backdrop-filter: blur(4px); backdrop-filter: blur(4px); color: #111; }

Step 2: purge utilities
  classes before: 16  kept: 4 (flex, p-4, text-sm, rounded)
  bytes before: 680  after: 168

Step 3: images (inline limit 4096 bytes)
  icon-cart.png       1200 B  inline data URL
  logo.svg            3100 B  inline data URL
  hero-saree.jpg    184000 B  emit file
  weaver-photo.jpg   96000 B  emit file

Manifest
  styles.css           748 ->    300  assets/styles-553f8e0b.css
  icon-cart.png       1200 ->   1622  data:image/png;base64,zCYqWH+NfX...
  logo.svg            3100 ->   4162  data:image/svg+xml;base64,0zAsEC3c6b...
  hero-saree.jpg    184000 -> 184000  assets/hero-saree-f6f7afed.jpg
  weaver-photo.jpg   96000 ->  96000  assets/weaver-photo-b9d2e8c7.jpg

Total bytes 285048 -> 286084  separate requests 5 -> 3
```

Purging kept 4 of 16 classes and cut the utilities from 680 bytes to 168. The two small images grew by about a third as data URLs but saved two requests. The large photos kept their bytes and got hashed names that can be cached for a long time.

---

## 10. Common Mistakes

These show up often in real projects.

- **Building class names from string pieces.** Purging removes the style.
- **Raising the inline limit too high.** Large base64 blobs bloat every JS chunk.
- **Putting app images in the public folder.** They skip hashing and optimization.
- **Global class names in a big team.** Styles clash without CSS Modules.
- **Shipping camera photos as is.** Phones download megabytes per page.

---

## 11. Interview Questions

Expect these when an interviewer asks how styles and images reach production.

| Question | Short Answer |
|---|---|
| What does importing an image return? | A final URL or an inline data URL for small files. |
| Why use CSS Modules? | Class names become unique per file so styles never clash. |
| How does utility CSS stay small? | The build scans source files and drops unused classes. |
| Why extract CSS into files? | It parses in parallel and caches apart from JavaScript. |
| When should an image be inlined? | Only when tiny since base64 grows it by a third. |
| What is the public folder for? | Files that must keep an exact name like robots.txt. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- CSS and images join the module graph when JavaScript imports them.
- PostCSS or Lightning CSS adds prefixes and flattens nesting.
- CSS Modules scope class names and purging drops unused utilities.
- Production extracts CSS into files and splits them per route.
- Small images are inlined and large ones get hashed names and modern formats.
- SVGO shrinks SVG and the public folder keeps exact file names.

The next lesson **Environment Variables in Frontend Builds** shows how config values get baked into the bundle.
