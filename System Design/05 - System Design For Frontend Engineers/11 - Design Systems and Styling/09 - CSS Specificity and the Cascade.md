# CSS Specificity and the Cascade

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/css-specificity-and-the-cascade

You write `.btn { color: white }` and the button stays grey. Adding !important works until someone else does the same. Every one of these fights is decided by a fixed algorithm in the browser called the cascade.

![The browser checks origin and importance then inline style then cascade layers then specificity and finally source order](../images/css-specificity-and-the-cascade/overview.png)

*The cascade asks five questions in a fixed order and stops at the first one that decides.*

We walk the full cascade order and treat specificity as a three part score. Then the selectors that bend it and how inheritance differs. Last come DevTools habits and rules that keep a codebase calm.

---

## 1. Understanding the Terms

Keep these words straight and the rest of the lesson reads easily.

- **Declaration:** One property and value pair such as `color: red`.
- **Origin:** Who wrote the rule. The browser or the user or the site author.
- **Cascade:** The ordered checks that pick one winning declaration per property.
- **Specificity:** A score of three numbers computed from a selector.
- **Inheritance:** A child taking a value from its parent when no rule sets it.
- **Computed value:** The final value the browser uses after every check.

> 💡 **Think of It Like This**
> 
> Think about an admission list at a government college.
> 
> First they sort by quota and then by marks inside a quota. On a tie in marks the earlier applicant gets the seat.
> 
> **The cascade works the same way. Each check runs only when every check above it ended in a tie.**

---

## 2. The Full Cascade Order

The browser runs these checks for every property on every element.

| Step | What the browser compares |
|---|---|
| 1. Origin and importance | Browser and user and author styles with the !important flip |
| 2. Inline style | A style attribute beats any selector of the same origin |
| 3. Cascade layers | Later layers win and unlayered styles beat all layers |
| 4. Specificity | The three part score of the selector |
| 5. Source order | The declaration that appears last wins |

Layers get a full lesson next.

Specificity is only the fourth check.

---

## 3. Origins and the Importance Flip

Three origins supply styles and !important reverses their order.

![Normal declarations rank browser defaults then user settings then author styles while important declarations rank author then user then browser](../images/css-specificity-and-the-cascade/origins.png)

*The flip lets a user with low vision force a large font over your site.*

Normally your author styles beat user settings and browser defaults. With !important the order turns over and a user important rule beats yours. That flip exists for accessibility.

---

## 4. Specificity Is Three Numbers

Specificity is a tuple written as a b c and never a single number.

![An id adds to the first slot and a class or attribute or pseudo class adds to the middle slot and a tag or pseudo element adds to the last slot while universal selectors and combinators add nothing](../images/css-specificity-and-the-cascade/score.png)

*Count each part into its own slot and never carry over.*

Compare the first slot and move right only on a tie. So `(0,11,0)` loses to `(1,0,0)` because eleven classes never roll over into an id. The universal selector `*` and the combinators `>` and `+` and `~` and the space add nothing at all.

| Selector | Ids | Classes | Tags |
|---|---|---|---|
| `li` | 0 | 0 | 1 |
| `ul li.active` | 0 | 1 | 2 |
| `.nav .item:hover` | 0 | 3 | 0 |
| `#menu a` | 1 | 0 | 1 |
| `* > .card` | 0 | 1 | 0 |

---

## 5. The Selectors That Bend the Score

Four functional pseudo classes follow special rules.

`:is()` and `:not()` and `:has()` take the score of their most specific argument. So `:is(#buy, .btn)` scores `(1,0,0)` even when the element matched only through `.btn`.

`:where()` always scores zero no matter what sits inside it. Libraries should ship base styles inside it so any app class overrides them.

```css
:where(.lib-button) {
  padding: 8px 16px;
  color: #333;
}

.pay-button {
  color: #fff;
}
```

> **Golden Rule**
> 
> Golden Rule: Library defaults go in :where so one plain class in the app wins. Never make your users fight your selectors.

---

## 6. Inheritance Is Not the Cascade

The cascade picks among rules that target an element. Inheritance only fills the gap when no rule does.

![Text properties like color and font family and line height pass to children while box properties like margin and border and width do not](../images/css-specificity-and-the-cascade/inherit.png)

*Text styles flow down the tree and box styles stay put.*

An inherited value has no specificity at all. Even `*` with a zero score beats a colour inherited from `#app`. Four keywords give you control.

| Keyword | What it does |
|---|---|
| `inherit` | Takes the parent value even for margin |
| `initial` | Uses the spec starting value |
| `unset` | Acts as inherit for text properties and initial for the rest |
| `revert` | Rolls back to the browser or user value |

---

## 7. How Wars Escalate

Most pain comes from a chain of quick fixes.

A developer styles `#header a`. A teammate writes `#header nav a.link` to beat it. The next person adds !important. Then a component sets an inline style and someone answers with another !important. Each step raises the bar for every future change.

---

## 8. Reading It in DevTools

Chrome and Firefox show the cascade result directly.

- **Styles pane.** Rules appear from strongest to weakest. A struck through declaration lost.
- **Computed tab.** Shows the final value of each property. Expand it to see every rule that tried.
- **Hover a selector.** Chrome shows its specificity in a tooltip.

---

## 9. A Real Story: The Pay Button That Turned Grey

Jaunpur in Uttar Pradesh is famous for its imarti. A family sweets store there sells boxes through its own site.

Founder Nusrat Zaidi saw orders drop after a theme change. Developer Tauseef Abbas found the pay button had turned grey because a vendor widget styled it with `#checkout button`.

> 💡 **Step by Step**
> 
> - Tauseef hovered the selector in DevTools and saw a score of `(1,0,1)` against his `(0,1,0)`.
> - Lead Ehsan Jafri counted eleven new !important flags added in two weeks to win such fights.
> - Ehsan wrapped every vendor rule in `:where()` so each dropped to zero.
> - Tauseef removed the flags and checked the Computed tab after each.
> - The team added a lint rule that rejects id selectors and !important outside utilities.

![The Jaunpur store moved from a grey pay button and eleven important flags and vendor id rules to a brand colour button and two flags and vendor rules wrapped in where](../images/css-specificity-and-the-cascade/story.png)

*Lowering the vendor scores fixed the button without one new override.*

Orders came back within a day.

---

## 10. A Mini Cascade Resolver in Plain Node

This Node.js 18 script describes one button and a list of declarations. It drops selectors that do not match and sorts the rest by the real cascade rules. Last it shows what `:where()` does to a score.

```js
const element = { tag: "button", id: "buy", classes: ["btn", "btn-primary"] };

const layerOrder = ["reset", "library"];

const declarations = [
  { selector: "button", property: "color", value: "buttontext", origin: "user-agent", important: false, layer: null },
  { selector: "button", property: "margin", value: "2px", origin: "user-agent", important: false, layer: null },
  { selector: "button", property: "color", value: "#222", origin: "author", important: false, layer: "reset" },
  { selector: ":where(.btn)", property: "margin", value: "8px", origin: "author", important: false, layer: "library" },
  { selector: ".btn", property: "margin", value: "12px", origin: "author", important: false, layer: "library" },
  { selector: "button", property: "margin", value: "4px", origin: "author", important: false, layer: null },
  { selector: ".card", property: "color", value: "blue", origin: "author", important: false, layer: null },
  { selector: ".btn.btn-primary", property: "color", value: "navy", origin: "author", important: false, layer: null },
  { selector: "#buy", property: "color", value: "red", origin: "author", important: false, layer: null },
  { selector: ":is(#buy, .btn)", property: "color", value: "orange", origin: "author", important: false, layer: null },
  { selector: "style", property: "color", value: "green", origin: "author", important: false, layer: null, inline: true },
  { selector: ".btn-primary", property: "color", value: "white", origin: "author", important: true, layer: null },
].map((d, i) => ({ ...d, order: i + 1 }));

const splitArgs = (s) => s.split(",").map((x) => x.trim()).filter(Boolean);

const parseCompound = (sel) => {
  const parts = [];
  let rest = sel.trim();
  while (rest.length) {
    let m;
    if ((m = rest.match(/^:(where|is|not)\(([^)]*)\)/))) parts.push({ kind: m[1], args: splitArgs(m[2]) });
    else if ((m = rest.match(/^#([\w-]+)/))) parts.push({ kind: "id", name: m[1] });
    else if ((m = rest.match(/^\.([\w-]+)/))) parts.push({ kind: "class", name: m[1] });
    else if ((m = rest.match(/^\*/))) parts.push({ kind: "universal" });
    else if ((m = rest.match(/^[a-z][\w-]*/i))) parts.push({ kind: "tag", name: m[0] });
    else throw new Error("cannot parse " + rest);
    rest = rest.slice(m[0].length);
  }
  return parts;
};

const matches = (sel, el) =>
  parseCompound(sel).every((p) => {
    if (p.kind === "tag") return p.name === el.tag;
    if (p.kind === "id") return p.name === el.id;
    if (p.kind === "class") return el.classes.includes(p.name);
    if (p.kind === "universal") return true;
    if (p.kind === "not") return !p.args.some((a) => matches(a, el));
    return p.args.some((a) => matches(a, el));
  });

const compare = (x, y) => x[0] - y[0] || x[1] - y[1] || x[2] - y[2];

const specificity = (sel) =>
  parseCompound(sel).reduce(
    (acc, p) => {
      let add = [0, 0, 0];
      if (p.kind === "id") add = [1, 0, 0];
      if (p.kind === "class") add = [0, 1, 0];
      if (p.kind === "tag") add = [0, 0, 1];
      if (p.kind === "is" || p.kind === "not") add = p.args.map(specificity).sort(compare).at(-1);
      return [acc[0] + add[0], acc[1] + add[1], acc[2] + add[2]];
    },
    [0, 0, 0],
  );

const originRank = (d) => {
  const normal = { "user-agent": 1, user: 2, author: 3 };
  const important = { author: 4, user: 5, "user-agent": 6 };
  return d.important ? important[d.origin] : normal[d.origin];
};

const layerRank = (d) => {
  const unlayered = layerOrder.length;
  const idx = d.layer === null ? unlayered : layerOrder.indexOf(d.layer);
  return d.important ? unlayered - idx : idx;
};

const cascadeCompare = (x, y) =>
  originRank(x) - originRank(y) ||
  Number(Boolean(x.inline)) - Number(Boolean(y.inline)) ||
  layerRank(x) - layerRank(y) ||
  compare(x.spec, y.spec) ||
  x.order - y.order;

const pad = (s, n) => String(s).padEnd(n);
const fmt = (s) => `(${s.join(",")})`;

console.log(`Element: <${element.tag} id="${element.id}" class="${element.classes.join(" ")}">`);
console.log(`Layer order: ${layerOrder.join(" then ")} then unlayered`);

for (const property of ["color", "margin"]) {
  const all = declarations.filter((d) => d.property === property);
  const skipped = all.filter((d) => !d.inline && !matches(d.selector, element));
  const ranked = all
    .filter((d) => d.inline || matches(d.selector, element))
    .map((d) => ({ ...d, spec: d.inline ? [0, 0, 0] : specificity(d.selector) }))
    .sort(cascadeCompare)
    .reverse();
  console.log("");
  console.log(`Property: ${property}`);
  console.log(pad("rank", 6) + pad("selector", 18) + pad("origin", 12) + pad("imp", 5) + pad("layer", 10) + pad("spec", 9) + pad("order", 7) + "value");
  ranked.forEach((d, i) => {
    console.log(
      pad(i + 1, 6) + pad(d.inline ? "inline style" : d.selector, 18) + pad(d.origin, 12) + pad(d.important ? "yes" : "no", 5) +
        pad(d.layer ?? "none", 10) + pad(d.inline ? "inline" : fmt(d.spec), 9) + pad(d.order, 7) + d.value,
    );
  });
  for (const d of skipped) console.log(`skipped ${d.selector} because it does not match`);
  console.log(`Winner for ${property}: ${ranked[0].value}`);
}

console.log("");
console.log("Wrapping in :where");
for (const sel of [".btn.btn-primary", "#buy", ":is(#buy, .btn)"]) {
  const wrapped = sel.startsWith(":is(") ? sel.replace(":is(", ":where(") : `:where(${sel})`;
  console.log(pad(sel, 18) + pad(fmt(specificity(sel)), 9) + "becomes  " + pad(wrapped, 26) + fmt(specificity(wrapped)));
}
```

Save it as cascade.mjs and run `node cascade.mjs` to see this output.

```plaintext
Element: <button id="buy" class="btn btn-primary">
Layer order: reset then library then unlayered

Property: color
rank  selector          origin      imp  layer     spec     order  value
1     .btn-primary      author      yes  none      (0,1,0)  12     white
2     inline style      author      no   none      inline   11     green
3     :is(#buy, .btn)   author      no   none      (1,0,0)  10     orange
4     #buy              author      no   none      (1,0,0)  9      red
5     .btn.btn-primary  author      no   none      (0,2,0)  8      navy
6     button            author      no   reset     (0,0,1)  3      #222
7     button            user-agent  no   none      (0,0,1)  1      buttontext
skipped .card because it does not match
Winner for color: white

Property: margin
rank  selector          origin      imp  layer     spec     order  value
1     button            author      no   none      (0,0,1)  6      4px
2     .btn              author      no   library   (0,1,0)  5      12px
3     :where(.btn)      author      no   library   (0,0,0)  4      8px
4     button            user-agent  no   none      (0,0,1)  2      2px
Winner for margin: 4px

Wrapping in :where
.btn.btn-primary  (0,2,0)  becomes  :where(.btn.btn-primary)  (0,0,0)
#buy              (1,0,0)  becomes  :where(#buy)              (0,0,0)
:is(#buy, .btn)   (1,0,0)  becomes  :where(#buy, .btn)        (0,0,0)
```

For colour the important class beats the inline style and the id. For margin a plain `button` rule beats `.btn` because unlayered styles beat layered ones.

---

## 11. Common Mistakes

These turn a small style change into an afternoon of guessing.

- **Adding scores as one number.** Classes never add up to an id.
- **Styling with ids.** One id outweighs any count of classes.
- **Reaching for !important.** Fix the order or the layer instead.
- **Using :is in library code.** It keeps the highest score inside it.

---

## 12. Interview Questions

These come up when a styling bug is part of the round.

| Question | Short Answer |
|---|---|
| What order does the cascade use? | Origin and importance then inline then layers then specificity then source order. |
| Does 11 classes beat one id? | No. Slots compare left to right and never carry over. |
| How do :is and :where differ? | :is takes its strongest argument while :where is always zero. |
| What does !important do to origins? | It reverses them so user and browser important rules win. |
| Inheritance versus cascade? | Inheritance fills a value only when no rule targets the element. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- The cascade checks origin then inline then layers then specificity then order.
- !important flips the origin order in favour of users.
- Specificity is three slots compared left to right.
- :is and :not and :has take their strongest argument while :where is zero.
- Keep selectors flat with one class and read the Computed tab.

The next lesson is **Cascade Layers and Scoping**.
