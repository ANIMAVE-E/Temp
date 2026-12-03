# BEM and Naming Conventions

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/bem-and-naming-conventions

Every class you write in a normal stylesheet lives in one global space. Two teams can pick the same name and never know it until a page breaks. A naming convention is the oldest fix and BEM is the one most teams still use.

![Global CSS lets names collide so a naming rule makes each class unique with block then element then modifier and one flat class per selector gives low specificity and safe deletes](../images/bem-and-naming-conventions/overview.png)

*A naming rule turns a global space into something you can reason about.*

**CSS Architecture** pointed at BEM in one line and here we go deep. We cover why names matter and how BEM splits a name into three parts. Then come the rules and state classes and namespace prefixes. We finish with other conventions and the tools that enforce BEM.

---

## 1. Understanding the Terms

These words appear in every section below.

- **Block:** A standalone component that makes sense on its own such as `card` or `menu`.
- **Element:** A part of a block with no meaning outside it such as `card__title`.
- **Modifier:** A flag for a variant such as `card--featured` or `card__price--sale`.
- **State class:** A short lived class like `is-open` that JavaScript adds and removes.
- **Namespace prefix:** A letter at the start of a name that tells you its job.

> 💡 **Think of It Like This**
> 
> Think about a big apartment society with one shared parking lot.
> 
> If every slot just said Car nobody would know whose car goes where. So slots get names like Tower B flat 402 car 2. They are long but nobody parks in the wrong place.
> 
> **BEM names work the same way. The name itself says who owns it.**

---

## 2. Why Naming Matters in Global CSS

Without a rule three problems show up as the codebase grows.

- **Collisions.** A `.title` rule from the blog quietly restyles the checkout title.
- **Guessing.** A name like `.box2` tells you nothing about where it is used.
- **Fear of deleting.** Nobody knows which page needs a rule so dead CSS piles up forever.

---

## 3. Block, Element and Modifier

BEM stands for Block Element Modifier and each part has a fixed separator.

![A block like card stands alone and an element lives inside its block while a modifier marks a variant and a state class marks a temporary state](../images/bem-and-naming-conventions/anatomy.png)

*The element part follows a double low line and the modifier part follows a double hyphen.*

```html
<article class="card card--featured">
  <h3 class="card__title">Terracotta horse</h3>
  <p class="card__price card__price--sale">Rs 1200</p>
  <button class="btn btn--primary">Add to cart</button>
</article>
```

The button is its own block nested inside the card block. That is allowed. A block can sit inside any other block and still keep its own name.

---

## 4. Flat Selectors Keep Specificity Low

BEM styles everything with one class per selector.

```css
.card {
  padding: 16px;
}

.card--featured {
  border-color: orange;
}

.card__title {
  font-size: 18px;
}

.card__price--sale {
  color: red;
}
```

Every rule scores `(0,1,0)` and so source order settles every tie. Moving markup never breaks a style because no rule depends on the tree.

> **Golden Rule**
> 
> Golden Rule: Every selector should be a single class and nothing more. If you want to nest then the thing deserves its own element name.

---

## 5. The Rules That Keep BEM Honest

BEM only works when everyone follows a handful of rules.

![Chaining elements and modifiers with no base class and styling tags and deep nesting break the rules while single elements and paired classes and named elements and one class per selector follow them](../images/bem-and-naming-conventions/rules.png)

*Left column shows the habits a reviewer should reject.*

- **Elements belong to a block.** Write `card__title` even when it sits inside `card__body`. Never write `card__body__title`.
- **Modifiers never stand alone.** Use `btn btn--primary` together so the base styles still apply.
- **No tag selectors inside blocks.** `.card h3` breaks when someone swaps the heading level.

---

## 6. State Classes and Namespace Prefixes

Some classes describe a moment and not a variant.

A modifier like `btn--large` is chosen when you write the markup. A state like `is-open` or `is-active` is flipped by script at runtime. Always pair a state with a block as in `.menu.is-open` so the state never leaks.

Prefixes from ITCSS style naming tell you the job of a class before you open any file.

![The c prefix marks components and l marks layout and u marks utilities while js marks hooks that scripts use and stylesheets never touch](../images/bem-and-naming-conventions/prefixes.png)

*A js hook can be renamed in CSS without breaking any script.*

A `js-add-to-cart` hook is for `querySelector` only. Designers can rename `c-btn` freely and the script keeps working.

---

## 7. Other Naming Conventions

BEM is not the only system and the ideas overlap.

| Convention | Main idea |
|---|---|
| OOCSS | Split structure from skin so a layout and a colour theme mix freely |
| SMACSS | Sort rules into base and layout and module and state groups |
| SUIT CSS | BEM with PascalCase blocks like Card and camelCase elements |
| ITCSS | Order files from broad to narrow and prefix names by job |

---

## 8. Pros and Cons of BEM

BEM trades typing for predictability.

| Pros | Cons |
|---|---|
| Predictable names that say where they belong | Long class names in markup |
| Easy to search across the whole repo | Needs manual discipline from every person |
| Specificity stays at one class | Names are still global and can still clash |
| Works with no build tooling at all | Renaming a block touches many files |

Sass makes writing it easier with the parent selector. Inside `.card` you write `&__title` and `&--featured` and the output stays flat. Stylelint can enforce the pattern with the `selector-class-pattern` rule and a BEM regex.

```css
.card {
  padding: 16px;

  &__title {
    font-size: 18px;
  }

  &--featured {
    border-color: orange;
  }
}
```

---

## 9. A Real Story: The Price That Turned Red

Bankura in West Bengal is known for its terracotta horses. An artisans group there sells clay work through its own online store.

Founder Sayantika Hazra saw prices on product cards turn red one morning. Developer Bodhisattwa Patra found a blog rule for `.title span` that matched the price.

> 💡 **Step by Step**
> 
> - Bodhisattwa searched the repo and found five unrelated rules for `.title`.
> - Lead Debolina Sarkhel renamed the product card to `c-product` with `c-product__title` and `c-product__price`.
> - Bodhisattwa replaced every tag selector inside cards with a named element.
> - Debolina added the Stylelint pattern so bad names failed in review.
> - With every name now owned by a block the team deleted nine kilobytes of dead CSS.

![The Bankura store moved from five teams using plain title and dead CSS nobody dared delete and a red price from a blog rule to owned titles and nine kilobytes deleted and lint blocking bad names](../images/bem-and-naming-conventions/story.png)

*Clear ownership made both the bug fix and the cleanup safe.*

The fix took two days.

---

## 10. A BEM Linter in Node

This Node.js 18 script parses each class with a regex into block and element and modifier. It flags an element of an element and uppercase letters. It also flags a modifier missing its base class and a js hook used in a stylesheet.

```js
const BEM = /^(?:([a-z])-)?([a-z][a-z0-9]*(?:-[a-z0-9]+)*)(?:__([a-z0-9]+(?:-[a-z0-9]+)*))?(?:--([a-z0-9]+(?:-[a-z0-9]+)*))?$/;
const PREFIXES = { c: "component", l: "layout", u: "utility", js: "js hook" };

const parse = (name) => {
  if (name.startsWith("js-")) return { name, kind: "js hook", ok: true };
  if (name.startsWith("is-") || name.startsWith("has-")) return { name, kind: "state", ok: true };
  if (name !== name.toLowerCase()) return { name, ok: false, reason: "uppercase letters" };
  if ((name.match(/__/g) ?? []).length > 1) return { name, ok: false, reason: "element of an element" };
  const m = name.match(BEM);
  if (!m) return { name, ok: false, reason: "does not match block__element--modifier" };
  const [, prefix, block, element, modifier] = m;
  return { name, ok: true, kind: PREFIXES[prefix] ?? "component", block, element: element ?? null, modifier: modifier ?? null };
};

const elements = [
  { tag: "article", classes: ["c-card", "c-card--featured"] },
  { tag: "h3", classes: ["c-card__title"] },
  { tag: "div", classes: ["c-card__body__title"] },
  { tag: "span", classes: ["c-card__price--sale"] },
  { tag: "button", classes: ["c-btn--primary", "js-add-to-cart"] },
  { tag: "img", classes: ["c-card__Image"] },
  { tag: "nav", classes: ["l-grid", "c-menu", "is-open"] },
  { tag: "a", classes: ["c-menu__link", "c-menu__link--active"] },
  { tag: "p", classes: ["u-text-center"] },
];

const stylesheetSelectors = [".c-card", ".c-card--featured", ".c-card__title", ".js-add-to-cart", ".c-menu.is-open", ".c-btn--primary"];

const baseOf = (p) => (p.element ? `${p.prefixed}__${p.element}` : p.prefixed);

const violations = [];
const counts = { blocks: new Set(), elements: 0, modifiers: 0, states: 0, hooks: 0 };

for (const el of elements) {
  for (const name of el.classes) {
    const p = parse(name);
    if (!p.ok) {
      violations.push({ rule: p.reason, where: `<${el.tag}> ${name}` });
      continue;
    }
    if (p.kind === "state") { counts.states++; continue; }
    if (p.kind === "js hook") { counts.hooks++; continue; }
    p.prefixed = name.split("__")[0].split("--")[0];
    counts.blocks.add(p.prefixed);
    if (p.element) counts.elements++;
    if (p.modifier) {
      counts.modifiers++;
      const base = baseOf(p);
      if (!el.classes.includes(base)) violations.push({ rule: "modifier without its base class", where: `<${el.tag}> ${name} needs ${base}` });
    }
  }
}

for (const sel of stylesheetSelectors) {
  for (const cls of sel.split(".").filter(Boolean)) {
    if (cls.startsWith("js-")) violations.push({ rule: "js hook used in a stylesheet", where: `selector ${sel}` });
  }
}

const pad = (s, n) => String(s).padEnd(n);
const out = (s) => console.log(s.trimEnd());

console.log("Parsed class names");
console.log(pad("class", 24) + pad("kind", 11) + pad("block", 13) + pad("element", 9) + "modifier");
for (const name of [...new Set(elements.flatMap((e) => e.classes))]) {
  const p = parse(name);
  if (!p.ok) { console.log(pad(name, 24) + "invalid"); continue; }
  out(pad(name, 24) + pad(p.kind, 11) + pad(p.block ?? "", 13) + pad(p.element ?? "", 9) + (p.modifier ?? ""));
}

console.log("");
console.log("Violations");
violations.forEach((v, i) => console.log(`${i + 1}. ${pad(v.rule, 34)}${v.where}`));

console.log("");
console.log(`Elements scanned: ${elements.length}`);
console.log(`Class names: ${elements.reduce((n, e) => n + e.classes.length, 0)}`);
console.log(`Blocks: ${counts.blocks.size}  Elements: ${counts.elements}  Modifiers: ${counts.modifiers}  States: ${counts.states}  JS hooks: ${counts.hooks}`);
console.log(`Selectors checked: ${stylesheetSelectors.length}`);
console.log(`Violations: ${violations.length}`);
```

Save it as bem.mjs and run `node bem.mjs` to see this output.

```plaintext
Parsed class names
class                   kind       block        element  modifier
c-card                  component  card
c-card--featured        component  card                  featured
c-card__title           component  card         title
c-card__body__title     invalid
c-card__price--sale     component  card         price    sale
c-btn--primary          component  btn                   primary
js-add-to-cart          js hook
c-card__Image           invalid
l-grid                  layout     grid
c-menu                  component  menu
is-open                 state
c-menu__link            component  menu         link
c-menu__link--active    component  menu         link     active
u-text-center           utility    text-center

Violations
1. element of an element             <div> c-card__body__title
2. modifier without its base class   <span> c-card__price--sale needs c-card__price
3. modifier without its base class   <button> c-btn--primary needs c-btn
4. uppercase letters                 <img> c-card__Image
5. js hook used in a stylesheet      selector .js-add-to-cart

Elements scanned: 9
Class names: 14
Blocks: 5  Elements: 4  Modifiers: 4  States: 1  JS hooks: 1
Selectors checked: 6
Violations: 5
```

The featured card passes because `c-card` sits on the same element. Its sale price fails because `c-card__price` is missing.

---

## 11. Common Mistakes

These undo BEM without anyone noticing.

- **Mirroring the DOM in names.** Deep element chains break whenever markup moves.
- **Styling js hooks.** Then a script rename breaks the design.
- **Using a modifier as a state.** Runtime toggles belong in `is-` classes.

---

## 12. Interview Questions

These come up when a round turns to CSS at scale.

| Question | Short Answer |
|---|---|
| What problem does BEM solve? | Name collisions and unclear ownership in global CSS. |
| Why avoid an element of an element? | Names would mirror the DOM and break when markup moves. |
| Modifier or state class? | Modifiers are set in markup and states are toggled by script. |
| Why never style js classes? | So scripts and styles can change independently. |
| How do you enforce BEM? | Stylelint selector class pattern with a BEM regex. |
| When is strict naming less needed? | When CSS Modules or scoped styles make names local. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Global CSS needs names that say who owns them.
- `__` starts an element and `--` starts a modifier.
- Keep selectors flat and never chain elements.
- Use `is-` for states and `c-` or `l-` or `u-` or `js-` prefixes for jobs.
- Write BEM with the Sass parent selector and enforce it with Stylelint.
- Tools that scope class names automatically make strict naming optional.

The next lesson is **CSS Modules**.
