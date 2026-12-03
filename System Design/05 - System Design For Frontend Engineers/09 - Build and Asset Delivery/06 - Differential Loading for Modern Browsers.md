# Differential Loading for Modern Browsers

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/differential-loading-for-modern-browsers

The last lesson showed that low browser targets add polyfills and lowered syntax to your bundle. Most of your users run a recent Chrome or Safari and never need that extra code. Differential loading builds your app twice and lets each browser download only the version it can run.

![The modern build keeps ES2020 syntax with few polyfills and is small and fast while the legacy build is lowered to ES5 with polyfills and is bigger but runs on old browsers](../images/differential-loading-for-modern-browsers/overview.png)

*One app ships as two builds for two kinds of browsers.*

This lesson covers the two build idea and the module and nomodule pattern. It looks at an old Safari bug and the CI cost and explains why many teams now drop the legacy bundle. A team from Mandya shows how analytics drove their choice and a script compares three strategies.

---

## 1. Understanding Differential Loading Terms

These words come up whenever two builds are on the table.

- **Modern build:** A bundle that targets ES2020 or newer and carries few polyfills.
- **Legacy build:** A bundle lowered to ES5 with polyfills for older browsers.
- **module script:** A tag with `type="module"` that only newer browsers run.
- **nomodule script:** A tag with the `nomodule` attribute that newer browsers skip.
- **Legacy share:** The percent of your visits from browsers that need the legacy build.

> 💡 **Think of It Like This**
> 
> A railway station canteen keeps two menus. The printed one is for regulars who read fast. A big picture board sits near the door for travellers who cannot read the small print.
> 
> Each traveller picks the one that works for them. The canteen still pays to print and update both every week.
> 
> **The modern build is the printed menu. The legacy build is the picture board.**

---

## 2. The module and nomodule Pattern

Two script tags let the browser choose without any server logic.

```html
<script type="module" src="/assets/app.modern.js"></script>
<script nomodule src="/assets/app.legacy.js"></script>
```

![A browser reads both script tags and if it knows type module it runs the modern file and skips nomodule and if not it ignores the module tag and runs the nomodule file](../images/differential-loading-for-modern-browsers/pick.png)

*Support for modules is the switch that picks the build.*

Support for ES modules arrived around 2017. A browser that knows modules also knows most of ES2017. So the module tag became a cheap test for a modern engine. Old browsers do not know the type and skip that tag. They run the nomodule file instead.

---

## 3. The Safari 10.1 Double Download

The pattern had one famous hole in its early days.

Safari 10.1 shipped module support but did not honour the `nomodule` attribute. It ran the modern file and then ran the legacy file too. A short inline script fixed Safari and every bundler copied it. The bug explains why tools still inject glue code.

> **Golden Rule**
> 
> Golden Rule: A pattern is only as good as its worst supported browser. Test the oldest browser in your targets and not only the newest.

---

## 4. Tooling for Two Builds

Two well known tools made this one line of config.

![Vite plugin legacy adds a legacy chunk and runs Babel and core js on the output and is still maintained while Angular CLI built two bundles from version 8 and removed this in version 12 with IE support](../images/differential-loading-for-modern-browsers/tools.png)

*Vite keeps it as an opt in plugin and Angular dropped it.*

```js
import legacy from "@vitejs/plugin-legacy";

export default {
  plugins: [legacy({ targets: ["defaults", "not IE 11"] })],
};
```

Angular CLI 8 built both bundles from your browserslist file. Angular 12 deprecated IE 11 and later versions dropped the legacy path. Vite keeps its plugin for teams that still need it.

---

## 5. The Cost of a Second Build

Two builds are not free even when users never see the cost.

| Cost | What happens |
|---|---|
| Build time | Babel runs over the whole output again |
| CI minutes | Every push pays for both builds |
| Testing | Bugs can hide in the legacy bundle only |
| Debugging | Two source map sets to upload and match |

---

## 6. Why Many Teams Ship One Modern Build

For most apps the legacy share is now tiny.

Internet Explorer is retired and evergreen browsers update themselves. Many teams set targets to Baseline widely available features and ship one modern bundle. Users on very old browsers see a plain fallback page or a basic server rendered view. A bank or a government portal may still need the legacy path.

---

## 7. Serving by User Agent

Some teams pick the build on the server instead of in the browser.

![The server reads the user agent header and picks modern or legacy HTML and without Vary User Agent the CDN serves one copy to every browser while with it the cache splits into thousands of copies](../images/differential-loading-for-modern-browsers/vary.png)

*User agent serving breaks caches in two different ways.*

If the response skips the `Vary: User-Agent` header a CDN may give the modern page to an old browser. If it sends that header the cache keeps a copy for every user agent string. A safer option maps user agents to two cache keys at the edge.

---

## 8. Deciding with Your Own Analytics

Your numbers matter more than any global chart.

1. Export browser and version share for the last few months.
2. Mark which versions fail your modern target.
3. Count the business value of that share and not only the visits.
4. Weigh it against the extra build time and testing.

---

## 9. A Real Story: The Jaggery Orders in Mandya

Mandya in Karnataka is known for sugarcane and jaggery. A local startup runs a web app where jaggery units take bulk orders from traders across the state.

Founder Shilpa Siddaraju saw that each release took longer to reach users. Developer Kiran Puttaswamy found the pipeline still built a legacy bundle with the Vite legacy plugin.

> 💡 **Step by Step**
> 
> - Kiran pulled six months of browser data from their analytics.
> - He found only about 0.3 percent of visits needed the legacy bundle.
> - Lead Darshan Honnappa checked those visits and found few real orders.
> - The team removed the plugin and set Baseline targets in browserslist.
> - Old browsers now get a simple page with a phone number to call.

![Before the change the team shipped modern and legacy bundles with about 9 minute builds and after the change one modern build with about 5 minute builds and a simple page with a call button for old browsers](../images/differential-loading-for-modern-browsers/story.png)

*One build cut pipeline time and kept a path for old phones.*

---

## 10. Comparing Strategies in JavaScript

This demo models a browser mix and three ways to ship the app. It needs Node.js 18 or newer and no packages.

```js
const browsers = [
  { name: "Chrome and Edge 100+", share: 71.6, modules: true, nomodule: true, es2020: true },
  { name: "Safari 15+", share: 15.8, modules: true, nomodule: true, es2020: true },
  { name: "Samsung Internet 20+", share: 10.9, modules: true, nomodule: true, es2020: true },
  { name: "Safari 10.1", share: 0.2, modules: true, nomodule: false, es2020: false },
  { name: "Old Android WebView", share: 1.1, modules: false, nomodule: false, es2020: false },
  { name: "Internet Explorer 11", share: 0.4, modules: false, nomodule: false, es2020: false },
];

const bundles = { modern: 142, legacy: 236 };
const buildSeconds = { modern: 48, legacy: 81, both: 117 };

function singleLegacy(b) {
  return { kb: bundles.legacy, works: true };
}

function moduleNomodule(b) {
  if (!b.modules) return { kb: bundles.legacy, works: true };
  if (!b.nomodule) return { kb: bundles.modern + bundles.legacy, works: true };
  return { kb: bundles.modern, works: true };
}

function modernOnly(b) {
  if (!b.modules) return { kb: 0, works: false };
  return { kb: bundles.modern, works: b.es2020 };
}

const strategies = [
  { label: "Single legacy build", serve: singleLegacy, build: buildSeconds.legacy },
  { label: "module and nomodule", serve: moduleNomodule, build: buildSeconds.both },
  { label: "Modern only", serve: modernOnly, build: buildSeconds.modern },
];

const total = browsers.reduce((sum, b) => sum + b.share, 0);

for (const s of strategies) {
  let kb = 0;
  let working = 0;
  const notes = [];
  for (const b of browsers) {
    const r = s.serve(b);
    kb += r.kb * b.share;
    if (r.works) working += b.share;
    else notes.push(`${b.name} breaks`);
    if (r.kb > bundles.legacy) notes.push(`${b.name} downloads ${r.kb} KB`);
  }
  console.log(s.label);
  console.log(`  Average JS per visit: ${(kb / total).toFixed(1)} KB`);
  console.log(`  Users with a working page: ${((working / total) * 100).toFixed(1)}%`);
  console.log(`  Build time in CI: ${s.build} s`);
  for (const n of notes) console.log(`  Note: ${n}`);
  console.log("");
}
```

Save it as strategies.mjs and run `node strategies.mjs` in a terminal.

```plaintext
Single legacy build
  Average JS per visit: 236.0 KB
  Users with a working page: 100.0%
  Build time in CI: 81 s

module and nomodule
  Average JS per visit: 143.9 KB
  Users with a working page: 100.0%
  Build time in CI: 117 s
  Note: Safari 10.1 downloads 378 KB

Modern only
  Average JS per visit: 139.9 KB
  Users with a working page: 98.3%
  Build time in CI: 48 s
  Note: Safari 10.1 breaks
  Note: Old Android WebView breaks
  Note: Internet Explorer 11 breaks
```

The single legacy build works everywhere but every user pays for 236 KB. Two builds cut the average to about 144 KB and add more than a minute to CI. Modern only is the lightest and fastest. It still breaks 1.7 percent of visits and you need a fallback for them.

---

## 11. Common Mistakes

These show up often in real projects.

- **Keeping a legacy build out of habit.** Check your analytics every year.
- **Never testing the legacy bundle.** Run it in an old browser in CI.
- **Serving by user agent without cache keys.** The CDN mixes up builds.
- **Going modern only with no fallback.** Old browsers see a blank screen.

---

## 12. Interview Questions

Expect these when bundle size and browser support come up together.

| Question | Short Answer |
|---|---|
| What is differential loading? | Two builds where each browser loads only the one it can run. |
| How does module and nomodule work? | New browsers run module tags and old ones run nomodule tags. |
| What was the Safari 10.1 issue? | It ignored nomodule and ran both bundles. |
| Why did Angular drop it? | IE 11 support ended so the legacy build lost its purpose. |
| Why is Vary User Agent risky? | It splits the CDN cache into many copies. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Differential loading ships a modern build and a legacy build.
- Module and nomodule tags let the browser pick.
- Safari 10.1 once ran both bundles since it ignored nomodule.
- Two builds cost build time and testing effort.
- Many teams now go modern only with a fallback page.
- Let your own analytics decide.

The next lesson **Minification and Dead Code Elimination** shows how to shrink whichever build you ship.
