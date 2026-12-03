# Reduced Motion and User Preferences

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/reduced-motion-and-user-preferences

Every phone and laptop has a settings screen where people tell the system how they need things to look and move. A good frontend reads those settings and obeys them without asking twice.

![Five settings a user can choose in the OS on the left with what the app should do for each on the right](../images/reduced-motion-and-user-preferences/overview.png)

*Each OS setting maps to one clear change on screen.*

We cover each media feature and how to read them in JavaScript. Then we build a preferences layer and test it. A Node script resolves preferences for three users.

---

## 1. Understanding the Terms

These words come up whenever a team talks about user settings.

- **User preference media feature:** A CSS media query that reports a choice the user made in the OS or browser.
- **Forced colours mode:** A mode where the system replaces your colours with a small palette the user picked. Windows high contrast is the usual example.
- **System colour keyword:** A CSS colour name like `CanvasText` that maps to the current system palette.
- **Override:** A value the user picked inside your app that wins over the OS value.
- **Preferences layer:** One small module that reads OS settings and stored overrides and applies the result to the page.

> 💡 **Think of It Like This**
> 
> Think about the ironing man who serves a whole colony from his cart under a neem tree. His habit is light starch on every cotton shirt.
> 
> He reads the care label first and a silk kurta gets low heat. One lady once asked for no starch on her shirts. He wrote it in his notebook against her flat and follows it every week.
> 
> **The care label is the OS preference and his notebook is the in app override. His starch habit is your default design. He never refuses to press something the way a customer asks and that is never blocking zoom.**

---

## 2. Why These Settings Exist

Each setting protects a real group of people.

Large motion makes people with vestibular disorders dizzy. Busy pages can set off migraines. Low vision users need firmer contrast. Others save data or battery. Moving and glassy layers distract people with attention difficulties.

---

## 3. The Full Set of Media Features

Browsers expose one media feature for each of these settings.

We covered `prefers-reduced-motion` in **Motion and Animation Guidelines** and the rest work the same way.

| Media feature | What to do |
|---|---|
| `prefers-contrast: more` | Darken muted text and borders. Drop light grey on white. |
| `prefers-contrast: less` | Soften harsh black on white for users who find it glaring. |
| `forced-colors: active` | The system has replaced your palette. Use system colour keywords. |
| `prefers-reduced-transparency` | Swap frosted glass and see through overlays for solid surfaces. |
| `prefers-reduced-data` | Experimental. Serve smaller images and skip autoplay. The `Save-Data` request header carries the same wish today. |
| `inverted-colors: inverted` | The OS has flipped colours. Flip photos back so faces look normal. |

---

## 4. Forced Colours Done Right

This mode breaks more custom UI than any other setting.

When `forced-colors` is `active` the browser drops your colours and box shadows. A filled button with no border becomes plain floating text.

![Four patterns that break in Windows high contrast on the left with the fix for each on the right](../images/reduced-motion-and-user-preferences/forced.png)

*Keep edges and let the system pick the colours.*

```css
.btn { border: 1px solid transparent; }
@media (forced-colors: active) {
  .btn { border-color: ButtonText; }
  .chip--selected { outline: 2px solid Highlight; }
  .map-thumb { forced-color-adjust: none; }
}
```

A transparent border costs nothing in normal mode and becomes visible in forced colours. Use `forced-color-adjust` with `none` only where real colours carry the meaning. A map or a colour swatch qualifies.

---

## 5. Reading Preferences in JavaScript

CSS handles most cases but some decisions live in code.

`window.matchMedia` returns a `matches` flag. Its change event fires when the user flips the setting while the page is open.

```js
const motionQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
const applyMotion = () => {
  document.documentElement.dataset.osMotion = motionQuery.matches ? "reduce" : "no-preference";
};
applyMotion();
motionQuery.addEventListener("change", applyMotion);
```

---

## 6. Font Size and Zoom

Browser font size and pinch zoom are user preferences too.

Many older users raise the default font size. Text in `px` ignores that while `rem` follows it. Never add `maximum-scale=1` or `user-scalable=no` to the viewport meta tag. They stop pinch zoom and fail WCAG 1.4.4.

> **Golden Rule**
> 
> Golden Rule: The user's setting always beats your design taste. Your job is to make every setting look good and never to switch one off.

---

## 7. A Preferences Layer for the App

Scattered media queries get hard to manage once users can override them.

Give users a settings screen with System as the default choice. Save their pick in `localStorage` for guests and on the account for signed in users.

![OS settings are read with matchMedia and an app override wins when present before data attributes go on the html element](../images/reduced-motion-and-user-preferences/layer.png)

*One module decides and CSS only reads data attributes.*

CSS then targets `[data-motion="reduce"]` and an inline script in the head makes the first paint right. This mirrors the no flash theme toggle from **Design Tokens, Theming and Dark Mode** but covers every preference.

---

## 8. A Real Story: The Cane Payment Portal

A small software firm in Bettiah in West Champaran built a portal where sugarcane farmers check mill payments.

Product lead Sugandha Jaiswal heard farmers could not find the main button. Frontend engineer Pritam Sahani owned the portal and centre operator Mithilesh Choubey tested it on old Windows PCs.

> 💡 **Step by Step**
> 
> - Mithilesh showed that the high contrast theme on his PC had wiped out the Check payment button.
> - Pritam added a transparent border and mapped it to ButtonText inside a forced colours query.
> - He removed maximum scale from the viewport tag and moved text sizes to rem.
> - The banner video now became a still photo for data saver and reduced motion users.
> - Sugandha saw help calls from the centres fall sharply in the next crushing season.

![The Bettiah cane payment portal before and after fixing the button and the payment slip and the banner](../images/reduced-motion-and-user-preferences/story.png)

*Three fixes made the portal work with every setting.*

---

## 9. Resolving Preferences in Node

This Node.js 18 script fakes `matchMedia` and applies a stored override. It builds the data attributes and flags viewport tags that block zoom.

```js
const FEATURES = {
  motion: { query: "prefers-reduced-motion", values: ["no-preference", "reduce"] },
  contrast: { query: "prefers-contrast", values: ["no-preference", "more", "less"] },
  colors: { query: "forced-colors", values: ["none", "active"] },
  transparency: { query: "prefers-reduced-transparency", values: ["no-preference", "reduce"] },
  data: { query: "prefers-reduced-data", values: ["no-preference", "reduce"] },
};

const makeMatchMedia = (os) => (query) => {
  const m = query.match(/^\(([a-z-]+):\s*([a-z-]+)\)$/);
  const [, feature, value] = m;
  const key = Object.keys(FEATURES).find((k) => FEATURES[k].query === feature);
  const current = os[key] ?? FEATURES[key].values[0];
  return { media: query, matches: current === value };
};

const readOs = (matchMedia) => {
  const out = {};
  for (const [key, { query, values }] of Object.entries(FEATURES)) {
    out[key] = values.find((v) => matchMedia(`(${query}: ${v})`).matches);
  }
  return out;
};

const resolve = (os, override, saveData) => {
  const effective = {};
  const source = {};
  for (const key of Object.keys(FEATURES)) {
    const own = override[key];
    effective[key] = own && own !== "system" ? own : os[key];
    source[key] = own && own !== "system" ? "app" : "os";
  }
  if (saveData && effective.data === "no-preference") {
    effective.data = "reduce";
    source.data = "header";
  }
  return { effective, source };
};

const dataAttributes = (effective) =>
  Object.entries(effective)
    .map(([k, v]) => `data-${k}="${v}"`)
    .join(" ");

const settings = (e) => ({
  animation: e.motion === "reduce" ? "fade 150ms" : "slide 300ms",
  panels: e.transparency === "reduce" || e.colors === "active" ? "solid" : "frosted glass",
  images: e.data === "reduce" ? "480w jpeg, no autoplay" : "1200w webp, autoplay on hover",
  borders: e.colors === "active" ? "ButtonText 1px" : e.contrast === "more" ? "#111111 2px" : "#D4D4D4 1px",
});

const zoomBlocked = (meta) => {
  const parts = Object.fromEntries(
    meta.split(",").map((p) => p.trim().split("=").map((s) => s.trim())),
  );
  const reasons = [];
  if (parts["user-scalable"] === "no" || parts["user-scalable"] === "0") reasons.push("user-scalable=no");
  if (parts["maximum-scale"] && Number(parts["maximum-scale"]) < 2) reasons.push(`maximum-scale=${parts["maximum-scale"]}`);
  return reasons;
};

const users = [
  {
    name: "Asha on Android",
    os: { motion: "reduce", data: "reduce" },
    override: {},
    saveData: false,
    meta: "width=device-width, initial-scale=1",
  },
  {
    name: "Ramesh at a Windows PC",
    os: { colors: "active", contrast: "more" },
    override: { motion: "reduce" },
    saveData: true,
    meta: "width=device-width, initial-scale=1, maximum-scale=1",
  },
  {
    name: "Neha on a MacBook",
    os: { motion: "reduce", transparency: "reduce" },
    override: { motion: "no-preference", transparency: "system" },
    saveData: false,
    meta: "width=device-width, initial-scale=1, user-scalable=no",
  },
];

for (const u of users) {
  const os = readOs(makeMatchMedia(u.os));
  const { effective, source } = resolve(os, u.override, u.saveData);
  const s = settings(effective);
  const blocked = zoomBlocked(u.meta);
  console.log(`== ${u.name} ==`);
  for (const key of Object.keys(FEATURES)) {
    console.log(`  ${key.padEnd(13)} os=${os[key].padEnd(14)} effective=${effective[key].padEnd(14)} from ${source[key]}`);
  }
  console.log(`  html ${dataAttributes(effective)}`);
  console.log(`  animation    ${s.animation}`);
  console.log(`  panels       ${s.panels}`);
  console.log(`  images       ${s.images}`);
  console.log(`  borders      ${s.borders}`);
  console.log(`  viewport     ${blocked.length ? `BLOCKS ZOOM (${blocked.join(" and ")})` : "zoom allowed"}`);
  console.log("");
}

const total = users.filter((u) => zoomBlocked(u.meta).length).length;
console.log(`users checked ${users.length} | viewport problems ${total}`);
```

Save it as prefs.mjs and run `node prefs.mjs` to see this output.

```plaintext
== Asha on Android ==
  motion        os=reduce         effective=reduce         from os
  contrast      os=no-preference  effective=no-preference  from os
  colors        os=none           effective=none           from os
  transparency  os=no-preference  effective=no-preference  from os
  data          os=reduce         effective=reduce         from os
  html data-motion="reduce" data-contrast="no-preference" data-colors="none" data-transparency="no-preference" data-data="reduce"
  animation    fade 150ms
  panels       frosted glass
  images       480w jpeg, no autoplay
  borders      #D4D4D4 1px
  viewport     zoom allowed

== Ramesh at a Windows PC ==
  motion        os=no-preference  effective=reduce         from app
  contrast      os=more           effective=more           from os
  colors        os=active         effective=active         from os
  transparency  os=no-preference  effective=no-preference  from os
  data          os=no-preference  effective=reduce         from header
  html data-motion="reduce" data-contrast="more" data-colors="active" data-transparency="no-preference" data-data="reduce"
  animation    fade 150ms
  panels       solid
  images       480w jpeg, no autoplay
  borders      ButtonText 1px
  viewport     BLOCKS ZOOM (maximum-scale=1)

== Neha on a MacBook ==
  motion        os=reduce         effective=no-preference  from app
  contrast      os=no-preference  effective=no-preference  from os
  colors        os=none           effective=none           from os
  transparency  os=reduce         effective=reduce         from os
  data          os=no-preference  effective=no-preference  from os
  html data-motion="no-preference" data-contrast="no-preference" data-colors="none" data-transparency="reduce" data-data="no-preference"
  animation    slide 300ms
  panels       solid
  images       1200w webp, autoplay on hover
  borders      #D4D4D4 1px
  viewport     BLOCKS ZOOM (user-scalable=no)

users checked 3 | viewport problems 2
```

Ramesh gets reduced data from the `Save-Data` header and reduced motion from his in app choice. Neha turned motion back on in the app while her OS still asks for less transparency. Two of the three viewport tags block zoom.

---

## 10. Testing in DevTools

You do not need to change your own OS settings to test.

Open the Command Menu in Chrome DevTools and type Rendering. The panel has emulation dropdowns for each media feature.

![Four Rendering tab emulation options on the left with what to check for each on the right](../images/reduced-motion-and-user-preferences/testing.png)

*Flip each emulation and walk the main screens.*

---

## 11. Common Mistakes

These show up in most preference audits.

- **Box shadow as the only focus style.** Forced colours removes it.
- **Meaning carried by background images.** They vanish in high contrast mode.
- **Reading a preference once at load.** Listen for the change event too.
- **An app toggle with no System option.** Users lose the OS default for good.
- **Blocking zoom to stop layout jumps.** Fix the layout and leave zoom alone.

---

## 12. Interview Questions

Expect these when a design review touches accessibility settings.

| Question | Short Answer |
|---|---|
| What happens in forced colours mode? | The system replaces your colours and drops shadows and background images. |
| Which colours should you use there? | System keywords like CanvasText and ButtonText and Highlight. |
| How do you react to a live setting change? | Use matchMedia and listen for its change event. |
| Why is user scalable set to no a problem? | It blocks pinch zoom and fails WCAG 1.4.4. |
| How do OS and app settings combine? | The app override wins and System falls back to the OS. |
| How do you test without changing the OS? | Use emulation in the DevTools Rendering tab. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Settings exist for vestibular disorders and migraines and low vision and data and focus.
- Respond to reduced motion and contrast and forced colours and transparency and data.
- In forced colours keep borders and use system colour keywords.
- Read settings with matchMedia and listen for changes.
- Use rem and never block zoom in the viewport tag.
- One preferences layer resolves OS values and overrides into html data attributes.
- Test every setting with DevTools Rendering emulation.

The next lesson is **Screen Reader Testing**.
