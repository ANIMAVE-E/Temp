# CSS Architecture

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/css-architecture

Your design system gives teams components and tokens. Yet the CSS behind a large app can still turn into a mess that nobody wants to touch. CSS architecture is the set of rules that decides where styles live and how they are allowed to grow.

![Global CSS grows and rots so you order layers from broad to narrow and pick one approach and colocate styles while tokens and linting keep it healthy](../images/css-architecture/overview.png)

*CSS architecture is a plan for growth and not a single tool.*

This lesson covers why CSS rots and the goals of a good architecture. Then layering with ITCSS and the main families of approaches at a glance. Last come colocation and tokens and folder layout and tooling and how a team should choose.

---

## 1. Understanding the Terms

These words show up in every styling discussion.

- **Cascade:** The browser rules that decide which declaration wins.
- **Specificity:** A score for each selector based on ids and classes and elements.
- **Global namespace:** Every class name in plain CSS can affect any page.
- **Dead CSS:** Rules whose selectors match nothing in the app anymore.
- **Colocation:** Keeping a component file and its styles in the same folder.
- **Token:** A named design value like a colour or a spacing step.

> 💡 **Think of It Like This**
> 
> Think about a joint family kitchen with one big steel almirah.
> 
> Everyone keeps adding jars and nobody labels them. Nobody throws anything out because it might be someone's pickle. Soon the shelves sag and new jars sit on the floor.
> 
> **A kitchen works when every shelf has an owner and a purpose. CSS works the same way.**

---

## 2. Why CSS Rots at Scale

Small apps never feel these problems. Fifty developers feel all of them at once.

![A global namespace and append only files and specificity wars and no owners lead to broken pages and dead rules and stronger selectors and copied cards](../images/css-architecture/rot.png)

*Each cause looks harmless on the day it starts.*

Plain CSS has one shared namespace. A developer who changes `.title` for checkout can break the profile page. So people stop editing old rules and only append new ones. Dead rules pile up and specificity climbs as each fix tries to beat the last one.

---

## 3. Goals of a CSS Architecture

A good setup is judged by how it behaves after two years.

| Goal | What it means in practice |
|---|---|
| Predictable | A rule does what it says and nothing more |
| Reusable | Patterns like a stack or a card are written once |
| Maintainable | A new developer can find and change a style safely |
| Scalable | More teams do not mean more collisions |
| Deletable | Removing a component removes its styles too |

> **Golden Rule**
> 
> Golden Rule: If you cannot delete a style with confidence then your architecture has already failed. Deletability is the real test.

---

## 4. Layering With ITCSS

ITCSS stands for Inverted Triangle CSS. It sorts every rule into layers.

![Settings then tools then generic then elements then objects then components then utilities from top to bottom](../images/css-architecture/itcss.png)

*Each layer reaches fewer elements with higher specificity than the one above.*

The top layers touch everything with very low specificity. The bottom layers touch little with higher specificity. Because the source order follows that shape a later rule rarely needs a stronger selector to win. Utilities sit last so a class like `u-hidden` always beats a component. The next lesson explains the cascade rules that make this work.

---

## 5. The Main Families at a Glance

Every modern approach is a different answer to the global namespace problem.

![Naming conventions like BEM and scoped CSS like CSS Modules or Shadow DOM and CSS in JS and utility first each avoid clashes in their own way](../images/css-architecture/families.png)

*Four families and each gets its own lesson later.*

- **Naming conventions.** BEM names like `card__title--large` keep classes unique by discipline.
- **Scoped CSS.** CSS Modules rename classes per file at build time. Shadow DOM scopes them in the browser.
- **CSS in JS.** Styles sit in the component and often cost runtime work.
- **Utility first.** Tiny classes like `mt-4` are composed in markup so new CSS is rare.

Each family and cascade layers get a full lesson in this module.

---

## 6. Colocation and Tokens

Two habits help no matter which family you pick.

Keep `Card.tsx` and `Card.module.css` in one folder. When the component goes its styles go with it. Tokens are the only place raw values may live. Components read `var(--space-2)` and never type `8px` or a hex colour.

```css
:root {
  --space-2: 8px;
  --color-brand: #b3261e;
}

.card {
  padding: var(--space-2);
  border-color: var(--color-brand);
}
```

Here is a folder layout that follows both habits.

```plaintext
src/
  styles/
    settings/tokens.css
    generic/reset.css
    elements/base.css
    objects/stack.css
    utilities/spacing.css
  components/
    Card/
      Card.tsx
      Card.module.css
    Button/
      Button.tsx
      Button.module.css
```

---

## 7. Tooling That Guards the Rules

Rules that only live in a wiki get broken in the first week.

| Tool | What it enforces |
|---|---|
| Stylelint | Bans id selectors and !important outside utilities and raw colours |
| PostCSS | Adds prefixes and nesting and minifies in the build |
| Coverage tab in DevTools | Shows bytes of CSS never used on a page |
| Unused CSS scanners | Compare selectors against class names in source files |

Run Stylelint in CI so a pull request with `#header a` fails before review.

---

## 8. Choosing for Your Team

No family wins everywhere. Pick by your constraints and then stick to it.

- **Server rendered pages with tight budgets.** Avoid runtime CSS in JS.
- **Many teams on one app.** Scoped CSS or utilities remove naming fights.
- **Widgets embedded on other sites.** Shadow DOM keeps host styles out.

---

## 9. A Real Story: The Applique Store That Fought Itself

Pipli in Odisha is known for bright applique umbrellas and wall hangings. A store there sells them online to buyers across the country.

Founder Basanti Pattnaik noticed a festival banner still showing in March. Developer Lipika Sahoo found one main stylesheet with ids and piles of !important.

> 💡 **Step by Step**
> 
> - Lead Itishree Behera split the big file into seven ITCSS folders.
> - Lipika moved each component style into a module file beside its component.
> - Itishree added Stylelint rules that banned ids and allowed !important only in utilities.
> - Lipika ran the Coverage tab on key pages and listed rules that matched nothing.
> - The team deleted old festival offers and replaced raw colours with tokens.

![The Pipli store moved from one growing file and many important flags and shipped dead offers to seven layers and important only in utilities and dead rules deleted](../images/css-architecture/story.png)

*Order and ownership made deleting safe again.*

New developers now change a card style without asking around first.

---

## 10. A CSS Health Report in Plain Node

This Node.js 18 script holds a small stylesheet and a list of used class names in memory. It scores the specificity of each selector and counts !important flags. Then it finds dead selectors and draws a specificity graph in source order.

```js
const stylesheet = `
:root { --space-2: 8px; --brand: #b3261e; }
*, *::before { box-sizing: border-box; }
body { margin: 0; font-family: system-ui; }
a:hover { text-decoration: underline; }
.o-stack > * + * { margin-top: var(--space-2); }
.c-card { padding: 16px; border: 1px solid #ddd; }
.c-card__title { font-weight: 700; }
.c-card--featured { border-color: var(--brand); }
.c-banner .c-banner__cta { color: white; }
#header nav ul li a.active { color: red !important; }
.c-btn[disabled] { opacity: 0.5; }
.c-btn:focus-visible { outline: 2px solid var(--brand); }
.c-diwali-offer { background: gold !important; }
.u-hidden { display: none !important; }
.u-mt-4 { margin-top: 16px; }
`;

const usedClasses = new Set([
  "o-stack", "c-card", "c-card__title", "c-card--featured",
  "c-btn", "u-hidden", "u-mt-4", "active",
]);
const usedIds = new Set(["header"]);

const parseRules = (css) =>
  [...css.matchAll(/([^{}]+)\{([^}]*)\}/g)].map((m) => ({
    selectors: m[1].split(",").map((s) => s.trim()).filter(Boolean),
    body: m[2],
  }));

const specificity = (selector) => {
  let a = 0;
  let b = 0;
  let c = 0;
  const parts = selector.split(/\s*[>+~]\s*|\s+/).filter(Boolean);
  for (const part of parts) {
    let rest = part;
    rest = rest.replace(/::[\w-]+/g, () => { c++; return ""; });
    rest = rest.replace(/#[\w-]+/g, () => { a++; return ""; });
    rest = rest.replace(/\.[\w-]+/g, () => { b++; return ""; });
    rest = rest.replace(/\[[^\]]*\]/g, () => { b++; return ""; });
    rest = rest.replace(/:[\w-]+/g, () => { b++; return ""; });
    if (/^[a-zA-Z][\w-]*/.test(rest)) c++;
  }
  return [a, b, c];
};

const isDead = (selector) => {
  const classes = [...selector.matchAll(/\.([\w-]+)/g)].map((m) => m[1]);
  const ids = [...selector.matchAll(/#([\w-]+)/g)].map((m) => m[1]);
  return classes.some((x) => !usedClasses.has(x)) || ids.some((x) => !usedIds.has(x));
};

const rows = [];
let importantCount = 0;
for (const rule of parseRules(stylesheet)) {
  const important = (rule.body.match(/!important/g) ?? []).length;
  importantCount += important;
  for (const sel of rule.selectors) {
    rows.push({ sel, spec: specificity(sel), important: important > 0, dead: isDead(sel) });
  }
}

const weight = ([a, b, c]) => a * 4 + b + c * 0.5;
const pad = (s, n) => (s.length > n ? s.slice(0, n - 1) + "~" : s.padEnd(n));

console.log("CSS health report");
console.log("=".repeat(64));
console.log("Specificity in source order");
rows.forEach((r, i) => {
  const bar = "#".repeat(Math.max(1, Math.round(weight(r.spec) * 2)));
  const flags = [r.important ? "!imp" : "", r.dead ? "dead" : ""].filter(Boolean).join(" ");
  console.log(`${String(i + 1).padStart(2)} ${pad(r.sel, 30)} ${r.spec.join(",")} ${pad(bar, 16)} ${flags}`);
});
console.log("=".repeat(64));
const max = rows.reduce((m, r) => (weight(r.spec) > weight(m.spec) ? r : m));
const dead = rows.filter((r) => r.dead);
const idRules = rows.filter((r) => r.spec[0] > 0).length;
console.log(`Selectors        ${rows.length}`);
console.log(`Using ids        ${idRules}`);
console.log(`!important uses  ${importantCount}`);
console.log(`Highest          ${max.sel} (${max.spec.join(",")})`);
console.log(`Dead selectors   ${dead.length}`);
dead.forEach((r) => console.log(`  remove ${r.sel}`));
const spikes = rows.filter((r, i) => i > 0 && weight(r.spec) - weight(rows[i - 1].spec) >= 3).map((r) => r.sel);
console.log(`Spikes           ${spikes.length ? spikes.join(" | ") : "none"}`);
const score = Math.max(0, 100 - idRules * 10 - importantCount * 5 - dead.length * 5 - spikes.length * 5);
console.log(`Health score     ${score} / 100`);
```

Save it as health.mjs and run `node health.mjs` to see this output.

```plaintext
CSS health report
================================================================
Specificity in source order
 1 :root                          0,1,0 ##               
 2 *                              0,0,0 #                
 3 *::before                      0,0,1 #                
 4 body                           0,0,1 #                
 5 a:hover                        0,1,1 ###              
 6 .o-stack > * + *               0,1,0 ##               
 7 .c-card                        0,1,0 ##               
 8 .c-card__title                 0,1,0 ##               
 9 .c-card--featured              0,1,0 ##               
10 .c-banner .c-banner__cta       0,2,0 ####             dead
11 #header nav ul li a.active     1,1,4 ##############   !imp
12 .c-btn[disabled]               0,2,0 ####             
13 .c-btn:focus-visible           0,2,0 ####             
14 .c-diwali-offer                0,1,0 ##               !imp dead
15 .u-hidden                      0,1,0 ##               !imp
16 .u-mt-4                        0,1,0 ##               
================================================================
Selectors        16
Using ids        1
!important uses  3
Highest          #header nav ul li a.active (1,1,4)
Dead selectors   2
  remove .c-banner .c-banner__cta
  remove .c-diwali-offer
Spikes           #header nav ul li a.active
Health score     60 / 100
```

A healthy graph rises slowly from top to bottom. Line 11 is a spike from an id chain with !important. The banner and the Diwali offer match nothing and can go.

---

## 11. Common Mistakes

These make CSS harder every sprint.

- **Styling with ids.** One id outweighs any number of classes.
- **Using !important to win.** It starts a race nobody finishes.
- **Mixing three approaches.** BEM and CSS in JS and utilities in one app confuse everyone.
- **Hard coded values.** A raw hex colour skips the token and drifts.
- **Never deleting.** Dead CSS slows every page load.

---

## 12. Interview Questions

These come up when the round turns to styling at scale.

| Question | Short Answer |
|---|---|
| Why does CSS get messy in big apps? | One global namespace and append only files and rising specificity. |
| What is ITCSS? | Layers from broad and low specificity to narrow and high specificity. |
| How do teams avoid class clashes? | Naming conventions or scoped CSS or CSS in JS or utility classes. |
| How do you find dead CSS? | The Coverage tab and scanners that compare selectors with markup. |
| How would you pick an approach? | Match the team size and framework and runtime budget then enforce it. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- CSS rots through a shared namespace and fear of deleting.
- Aim for predictable and reusable and deletable styles.
- ITCSS orders layers from broad to narrow.
- Pick one family and enforce it with Stylelint.
- Colocate styles and take every value from tokens.
- Measure dead CSS and specificity spikes regularly.

The next lesson is **CSS Specificity and the Cascade**.
