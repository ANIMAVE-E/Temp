# Shared Design System Across Teams

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/shared-design-system-across-teams

The **Communication Between Micro Frontends** lesson let team apps share facts without sharing state. Users see buttons and colours and fonts instead. When five teams ship on their own schedule how do you stop the product from looking like five different websites?

![The shell loads tokens and fonts and the reset once and a shared component layer sits on top while each team app uses tokens only and lint plus visual tests guard drift so five apps look like one product](../images/shared-design-system-across-teams/overview.png)

*Share the look from one place and guard it with checks.*

This lesson covers the drift problem and what to share in layers. Then versions and shared runtime choices. Then CSS isolation and ownership and how to track adoption.

---

## 1. Understanding the Terms

These words come up whenever many apps must share one look.

- **Design system:** The shared tokens and components and rules behind the product look.
- **Design token:** A named value like the brand colour or a spacing step.
- **Visual drift:** Small style differences between apps that grow with every release.
- **Semver:** Major and minor and patch numbers where a major bump breaks things.
- **Adoption tracking:** A report of which app runs which design system version.

> 💡 **Think of It Like This**
> 
> Think of a school in Ilkal with six sections in every grade.
> 
> If each teacher buys uniform cloth from a different shop the school gets five shades of blue. The principal fixes it with one shade card and one approved tailor. Each section still stitches its own uniforms.
> 
> **The shade card is the token file and the tailor is the component layer. The sections are team apps that still ship on their own.**

---

## 2. The Drift Problem

Drift starts small and every release adds a little more.

Five teams each build a primary button with a different radius. Three teams pick slightly different blues from old mockups. Nobody broke a rule because no rule existed.

It costs money too. A brand refresh means five separate projects.

---

## 3. What to Share in Layers

Share in layers so each team can pick its framework and still match.

![A grid with four layers where design tokens as CSS variables come from the shell then framework agnostic components such as web components then thin React or Vue wrappers and finally team screens built only from the layers above](../images/shared-design-system-across-teams/layers.png)

*Lower layers change rarely and work in any framework.*

The base layer is tokens as CSS custom properties. The shell serves them once on `:root` so every app reads the same `--brand` value. **Web Components as Integration Layer** showed that custom properties pass into shadow roots.

The middle layer is framework agnostic. Web components work in React and Vue and plain pages. A CSS only kit with classes like `ds-button` is simpler still. Thin framework wrappers on top are optional.

```css
@layer reset, ds, app;

@layer ds {
  :root {
    --brand: #1d4ed8;
    --on-brand: #ffffff;
    --radius: 8px;
  }
  .ds-button {
    background: var(--brand);
    color: var(--on-brand);
    border-radius: var(--radius);
  }
}
```

---

## 4. Versions and the Shared Runtime

A design system is a package and needs honest version numbers.

Use semver. A patch fixes a bug and a minor adds a component. A major renames a token or changes a prop. If one app runs 2.x and another runs 4.x then users see two products on one site.

![A comparison of one shared runtime served by the shell where fixes land everywhere at once but breaking changes hit every app together against each app bundling its own copy where teams upgrade at their own pace but need adoption tracking](../images/shared-design-system-across-teams/runtime.png)

*Shared runtime trades team freedom for instant consistency.*

The **Shared Dependencies and Routing** lesson showed how to share one copy through an import map or a singleton. Many companies mix the two. Tokens and the reset come from the shell at runtime while components are bundled with a version range.

> **Golden Rule**
> 
> Golden Rule: Tokens come from one place at runtime and hard coded colours never ship.

---

## 5. CSS Isolation and Collisions

Global CSS from one app can quietly restyle another app.

![A grid of four techniques where prefixed class names keep apps apart and CSS Modules hash names at build time and cascade layers let the design system win over stray app CSS and Shadow DOM keeps widget styles inside](../images/shared-design-system-across-teams/isolation.png)

*Pick one isolation method per app and apply it everywhere.*

Prefixes like `ct-` are cheap but need discipline. CSS Modules make clashes impossible. Cascade layers with `@layer` decide order by layer instead of load order. Shadow DOM gives the strongest wall.

Global resets and fonts belong to the shell alone. If two apps each load a reset then the last one to mount wins. Fonts loaded twice waste bandwidth.

---

## 6. Ownership and Guard Rails

A shared system without an owner turns into a shared mess.

A small platform team owns the design system. Others contribute through reviewed pull requests. New components start in one app and move into the system once two teams need them. Every major ships with a migration note.

Two checks keep apps honest. Visual regression tests fail when key components change by a pixel. A Stylelint rule rejects hex colours outside the token file. A weekly adoption report shows which app runs which version.

---

## 7. A Real Story: The Saree Store With Three Blues

Ilkal in north Karnataka is known for its sarees with their woven red pallu. A small brand there sells them online.

Founder Lingaraj Doddamani had four teams building catalogue and cart and checkout and account apps. Developer Shrutika Yatnatti saw buyers ask if the payment page was fake because its blue did not match.

> 💡 **Step by Step**
> 
> - Lead Revanna Ambiger found eight hard coded colours across four apps.
> - Shrutika moved the brand colours into tokens served once by the shell.
> - The checkout reset was found restyling the cart button after it mounted.
> - Revanna put the reset in a layer the shell owned and removed the copy in checkout.
> - A lint rule now blocks hex colours in pull requests.
> - A weekly report showed checkout two majors behind and the team upgraded.

![The Ilkal store replaced three blues with one brand token and moved the reset into a layer owned by the shell and used a weekly adoption report to bring checkout up to date](../images/shared-design-system-across-teams/story.png)

*Tokens and layers and a version report made four apps match.*

Questions about a fake payment page stopped within two weeks.

---

## 8. A Drift and Version Checker in Node

This script scans CSS from four apps for hex colours and token usage and then checks versions. Node.js 18 is enough.

```js
const latest = "4.2.0";

const apps = [
  {
    name: "catalogue",
    version: "4.1.3",
    css: `.ct-card { color: var(--text-strong); background: var(--surface); }
.ct-price { color: var(--brand); border-color: var(--border); }
.ct-badge { background: #1d4ed8; }`,
  },
  {
    name: "cart",
    version: "3.6.0",
    css: `.cr-button { background: var(--brand); color: var(--on-brand); }
.cr-total { color: #111827; }
.cr-alert { background: #2563eb; border-color: #1e40af; }`,
  },
  {
    name: "checkout",
    version: "2.9.1",
    css: `.co-pay { background: #1e3a8a; color: #ffffff; }
.co-error { color: #dc2626; }
.co-link { color: #3b82f6; }
.co-box { border-color: var(--border); }`,
  },
  {
    name: "account",
    version: "4.2.0",
    css: `.ac-header { background: var(--surface); color: var(--text-strong); }
.ac-save { background: var(--brand); color: var(--on-brand); }`,
  },
];

function scan(css) {
  const hex = css.match(/#[0-9a-fA-F]{3,8}\b/g) || [];
  const tokens = css.match(/var\(--[a-z-]+\)/g) || [];
  return { hex, tokens };
}

function major(version) {
  return Number(version.split(".")[0]);
}

console.log("Colour drift per app");
const allHex = new Set();
for (const app of apps) {
  const { hex, tokens } = scan(app.css);
  hex.forEach((h) => allHex.add(h.toLowerCase()));
  const total = hex.length + tokens.length;
  const drift = Math.round((hex.length / total) * 100);
  const flag = drift > 25 ? "  FIX" : "";
  console.log(`  ${app.name.padEnd(10)} tokens ${String(tokens.length).padStart(2)}  hex ${String(hex.length).padStart(2)}  drift ${String(drift).padStart(3)}%${flag}`);
}
console.log(`  distinct hard coded colours: ${allHex.size}`);

console.log("");
console.log(`Design system versions (latest ${latest})`);
for (const app of apps) {
  const behind = major(latest) - major(app.version);
  let status = "ok";
  if (behind === 1) status = "one major behind";
  if (behind > 1) status = `${behind} majors behind  UPGRADE`;
  if (app.version === latest) status = "latest";
  console.log(`  ${app.name.padEnd(10)} ${app.version.padEnd(6)} ${status}`);
}

const stale = apps.filter((a) => major(latest) - major(a.version) > 1).map((a) => a.name);
console.log("");
console.log(`Apps more than one major behind: ${stale.length ? stale.join(", ") : "none"}`);
```

Save it as drift.mjs and run `node drift.mjs` to see this output.

```plaintext
Colour drift per app
  catalogue  tokens  4  hex  1  drift  20%
  cart       tokens  2  hex  3  drift  60%  FIX
  checkout   tokens  1  hex  4  drift  80%  FIX
  account    tokens  4  hex  0  drift   0%
  distinct hard coded colours: 8

Design system versions (latest 4.2.0)
  catalogue  4.1.3  ok
  cart       3.6.0  one major behind
  checkout   2.9.1  2 majors behind  UPGRADE
  account    4.2.0  latest

Apps more than one major behind: checkout
```

Cart and checkout drift the most. Checkout is two majors behind and gets flagged.

---

## 9. Common Mistakes

These show up in most first attempts.

- **Copying hex values from mockups.** Every copy drifts.
- **A design system with no owner.** Nobody reviews changes and quality falls.
- **Each app loading its own reset and fonts.** The last app to mount restyles the rest.
- **React only components.** Teams on other frameworks rebuild them and drift again.
- **No view of versions.** Apps fall majors behind and nobody notices.

---

## 10. Interview Questions

These come up when interviewers ask about consistency across team apps.

| Question | Short Answer |
|---|---|
| How do many apps share one look? | Tokens from the shell plus a shared component layer and lint checks. |
| Why framework agnostic components? | Teams pick their own framework and still use the same core. |
| Shared runtime or bundled copies? | Shared tokens at runtime and bundled components with a version range. |
| How do you stop CSS collisions? | Prefixes or CSS Modules or cascade layers or Shadow DOM. |
| How do you catch drift early? | Visual regression tests and a lint rule against hex colours. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Drift grows when every team picks its own colours and spacing.
- Share tokens first and then framework agnostic components.
- The shell loads tokens and the reset and fonts once.
- Use semver and keep every app within one major of the latest.
- Isolate app CSS with prefixes or modules or layers or Shadow DOM.
- A platform team owns the system and reviews contributions.
- Lint and visual tests and adoption reports catch drift early.

The next lesson **Shared Authentication and Session** looks at keeping one login across every team app.
