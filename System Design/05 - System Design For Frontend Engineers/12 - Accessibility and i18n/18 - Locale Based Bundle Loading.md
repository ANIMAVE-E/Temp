# Locale Based Bundle Loading

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/locale-based-bundle-loading

Your app may speak twenty languages. A single visitor reads only one of them. Every byte of the other nineteen is wasted download and parse time on that visitor's phone.

![Four common habits on the left with a better approach for each on the right](../images/locale-based-bundle-loading/overview.png)

*Ship only the words this visitor will read on this page.*

This lesson is about shipping only the locale data a user needs. It covers splitting catalogs and picking the locale early and preloading and runtime switching. A Node demo measures the savings.

---

## 1. Understanding the Terms

These words come up whenever you plan how translations reach the browser.

- **Catalog:** The file of translated messages for one locale. You met it in **Translation Keys and Message Formats**.
- **Namespace:** A slice of a catalog that belongs to one feature or route.
- **Locale resolution:** The rules that decide which locale a request gets.
- **Preload:** A hint in the HTML that starts a download before the code asks for it.
- **Flash of untranslated content:** A moment where the screen shows keys or English before the real language appears.

> 💡 **Think of It Like This**
> 
> Picture a state transport bus conductor starting his shift at the depot.
> 
> The depot hands him ticket books printed for his own route. He does not carry books for every route in the state. On a long trip he collects the second book at the halfway depot only if the bus goes that far.
> 
> **The route is the locale. The halfway book is a namespace that loads only when the user reaches that page.**

---

## 2. The Cost of Bundling Every Locale

Imports of every catalog at the top of the app pull all of them into the main chunk.

Say each locale has 100 KB of messages and you support twenty. That is 2 MB of strings before your own code. The browser must download and parse all of it even though one locale is used. Indic catalogs are larger because each character takes three bytes in UTF 8.

| Approach | Bytes for one visitor | Extra requests |
|---|---|---|
| All locales in main bundle | Every catalog | None |
| One locale per build | One full catalog | None |
| Per locale and per namespace | Only what each page needs | One small file per route |

---

## 3. Splitting Catalogs per Locale and Route

Give each locale a folder and each feature its own file.

![Kannada common and checkout and account files with when each one loads and the other five locales never loading](../images/locale-based-bundle-loading/split.png)

*Only the Kannada files this visitor needs ever leave the server.*

Load a file with a dynamic `import()` so the bundler makes a separate chunk. You can also `fetch` a hashed JSON file from your CDN. This is the same idea as **Code Splitting, Lazy Loading and Tree Shaking** applied to words.

```js
const cache = new Map();

export async function loadMessages(locale, ns) {
  const key = locale + "/" + ns;
  if (!cache.has(key)) {
    cache.set(key, import(`./locales/${locale}/${ns}.json`).then((m) => m.default));
  }
  return cache.get(key);
}
```

---

## 4. Choosing the Locale Before First Render

The locale must be known before any text is drawn.

![The server checks the URL prefix then the cookie then the header and falls back to the default locale](../images/locale-based-bundle-loading/resolve.png)

*Each check runs only when the one above it finds nothing.*

Check a URL prefix like `/kn/` or a subdomain first. Then read a saved preference cookie. Then read `Accept-Language` as shown in **Translating Dynamic Content**. Fall back to your default last. The URL wins because a CDN can cache each path safely and a shared link opens in the same language for the friend who taps it.

> **Golden Rule**
> 
> Golden Rule: Put the locale in the URL. It is the only signal that is cacheable and shareable and visible to crawlers.

---

## 5. Preloading and Avoiding a Flash of English

A catalog that loads after the JS adds a full round trip.

![Without preload the catalog request starts after JS runs while with preload both download together](../images/locale-based-bundle-loading/preload.png)

*A preload hint removes one round trip from the first paint.*

The server already knows the locale and route. So it can emit `<link rel="preload" as="fetch">` for the JSON or `rel="modulepreload"` for a JS chunk. Then pick one of two ways to avoid showing English first. Block the render until the catalog promise resolves. Or render on the server and inline the catalog in the HTML so the client hydrates with the same text.

---

## 6. Intl Data and Per Locale Builds

Formatting data is a second payload to think about.

Most modern browsers ship full ICU data for `Intl` dates and numbers and plural rules. Older browsers may lack data for some locales. Detect support with `Intl.PluralRules.supportedLocalesOf` and load a polyfill only on those browsers.

| Strategy | Strength | Weakness |
|---|---|---|
| One build per locale | Strings baked in with no fetch | Build time grows with each locale |
| Runtime loading | One build and small files | Needs preload to avoid a delay |
| Static pages per locale | Fast cached HTML for each path | Many pages to rebuild on change |

`Next.js` i18n routing gives each locale a path prefix and can generate static pages per locale.

---

## 7. Switching Language and Caching

A language switch should feel instant and keep the user's place.

- Load the new catalog and then swap the messages in your i18n store without a reload.
- Update `document.documentElement.lang` and `dir` so screen readers and right to left layout follow.
- Change the URL prefix with the History API and save the choice in the cookie.
- Name files with a content hash and serve them with `Cache-Control: immutable`. A changed catalog gets a new name.
- Load script fonts only for their locale. The subsetting ideas from **Font Loading** apply per script.

---

## 8. A Real Story: The Tour Site That Spoke Everything at Once

A small travel company in Hospet in Karnataka sells guided heritage tours on a website in six languages.

Frontend lead Shreedhar Kuntoji owned the site. Engineer Sahana Talawar built the booking flow and tester Akkamma Yaligar checked every language on cheap phones.

> 💡 **Step by Step**
> 
> - Akkamma found nearly 800 KB of JS before any text on a village network.
> - Shreedhar saw that all six catalogs sat in the main chunk.
> - Sahana split them into common and booking and account files per locale with hashed names.
> - Kannada visitors still saw English for a moment because the locale was read in the browser.
> - Shreedhar moved locale resolution to the server from the URL prefix and added preload tags.
> - The Kannada font now loads only on Kannada pages. Bookings from mobile visitors rose the next month.

![Three problems at the Hospet tour site with what visitors saw and what the team changed](../images/locale-based-bundle-loading/story.png)

*Each fix sent less text and sent it sooner.*

---

## 9. Measuring the Savings in Node

This Node.js 18 script needs no packages. It compares three loading plans and resolves locales for three requests and prints preload tags.

```js
const locales = {
  en: { common: 38, checkout: 22, account: 16 },
  hi: { common: 52, checkout: 30, account: 21 },
  kn: { common: 55, checkout: 31, account: 22 },
  ta: { common: 57, checkout: 33, account: 23 },
  te: { common: 54, checkout: 31, account: 22 },
  mr: { common: 51, checkout: 29, account: 20 },
};
const supported = Object.keys(locales);
const fallback = "en";
const appCode = 180;

const sum = (obj) => Object.values(obj).reduce((a, b) => a + b, 0);
const kb = (n) => `${String(n).padStart(4)} KB`;

const allBundled = appCode + supported.reduce((t, l) => t + sum(locales[l]), 0);
const oneBundled = appCode + sum(locales.kn);
const routeNeeds = { home: ["common"], checkout: ["common", "checkout"] };
const loaded = new Set();
let split = appCode;
const steps = [];
for (const route of ["home", "checkout"]) {
  for (const ns of routeNeeds[route]) {
    if (!loaded.has(ns)) {
      loaded.add(ns);
      split += locales.kn[ns];
    }
  }
  steps.push(`${route} ${split} KB`);
}

console.log("Bytes sent to a Kannada user who visits home then checkout");
console.log(`  a) all 6 locales in the main bundle  ${kb(allBundled)}`);
console.log(`  b) only Kannada in the main bundle   ${kb(oneBundled)}`);
console.log(`  c) Kannada loaded per namespace      ${kb(split)}  (${[...loaded].join(" + ")})`);
console.log(`     running total after each page      ${steps.join(" then ")}`);
console.log(`  saving of c over a                   ${Math.round((1 - split / allBundled) * 100)} percent`);
console.log("");

const fromPath = (path) => {
  const first = path.split("/")[1];
  return supported.includes(first) ? first : null;
};
const fromCookie = (cookie) => {
  const pair = cookie.split(";").map((s) => s.trim()).find((s) => s.startsWith("lang="));
  if (!pair) return null;
  const value = pair.slice(5);
  return supported.includes(value) ? value : null;
};
const fromHeader = (header) => {
  const ranked = header
    .split(",")
    .map((part) => {
      const [tag, q] = part.trim().split(";q=");
      return { base: tag.toLowerCase().split("-")[0], q: q ? Number(q) : 1 };
    })
    .sort((x, y) => y.q - x.q);
  const hit = ranked.find((r) => supported.includes(r.base));
  return hit ? hit.base : null;
};
const resolve = (req) => {
  const steps = [
    ["url", fromPath(req.path)],
    ["cookie", fromCookie(req.cookie)],
    ["header", fromHeader(req.acceptLanguage)],
  ];
  const win = steps.find(([, v]) => v);
  return win ? { locale: win[1], source: win[0] } : { locale: fallback, source: "default" };
};

const requests = [
  { path: "/ta/checkout", cookie: "lang=hi", acceptLanguage: "en-IN,en;q=0.8" },
  { path: "/checkout", cookie: "theme=dark; lang=mr", acceptLanguage: "kn-IN,kn;q=0.9" },
  { path: "/checkout", cookie: "", acceptLanguage: "fr-FR,te;q=0.7,en;q=0.5" },
];

const hash = (s) => {
  let h = 2166136261;
  for (const c of s) h = Math.imul(h ^ c.charCodeAt(0), 16777619) >>> 0;
  return h.toString(16).padStart(8, "0");
};

console.log("Locale resolution in priority order");
requests.forEach((req, i) => {
  const { locale, source } = resolve(req);
  console.log(`  request ${i + 1}  path ${req.path.padEnd(13)} -> ${locale} from ${source}`);
});
console.log("");

const { locale } = resolve(requests[0]);
console.log(`Preload tags for request 1 on the checkout route (${locale})`);
for (const ns of routeNeeds.checkout) {
  const file = `/i18n/${locale}/${ns}.${hash(locale + ns)}.json`;
  console.log(`  <link rel="preload" href="${file}" as="fetch" crossorigin>`);
}
console.log(`  <html lang="${locale}" dir="ltr">`);
```

Save it as locales.mjs and run `node locales.mjs` to see this output.

```plaintext
Bytes sent to a Kannada user who visits home then checkout
  a) all 6 locales in the main bundle   787 KB
  b) only Kannada in the main bundle    288 KB
  c) Kannada loaded per namespace       266 KB  (common + checkout)
     running total after each page      home 235 KB then checkout 266 KB
  saving of c over a                   66 percent

Locale resolution in priority order
  request 1  path /ta/checkout  -> ta from url
  request 2  path /checkout     -> mr from cookie
  request 3  path /checkout     -> te from header

Preload tags for request 1 on the checkout route (ta)
  <link rel="preload" href="/i18n/ta/common.10d4d677.json" as="fetch" crossorigin>
  <link rel="preload" href="/i18n/ta/checkout.023a982a.json" as="fetch" crossorigin>
  <html lang="ta" dir="ltr">
```

Per namespace loading sends about a third of the full bundle. Each request lands on the first signal that names a supported locale.

---

## 10. Common Mistakes

These show up in most first multilingual builds.

- **Static imports of every catalog.** All locales end up in the main chunk.
- **Detecting the locale in the browser only.** English flashes before the real text.
- **Catalogs without hashes.** Stale strings stay or caching stays short.
- **Forgetting the lang attribute after switching.** Screen readers keep the old voice.

---

## 11. Interview Questions

Panels ask these when a product ships in many languages.

| Question | Short Answer |
|---|---|
| Why not bundle every locale? | Each visitor downloads and parses catalogs they never read. |
| In what order do you resolve the locale? | URL then cookie then the language header then the default. |
| How do you avoid a flash of English? | Preload the catalog and block render or inline it on the server. |
| How do you cache catalogs? | Content hashed file names with immutable caching. |
| How does a runtime switch work? | Load the new catalog and swap messages and update lang and dir. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Ship one locale and only the namespaces each route needs.
- Load catalogs with dynamic import or fetch of hashed JSON.
- Resolve the locale on the server with the URL as the first signal.
- Preload the active catalog so it arrives with the JS.
- Load Intl polyfills and script fonts only where needed.
- Switch languages without a reload and update lang and dir.

The Accessibility and i18n module ends here. The next lesson is **Same Origin Policy**.
