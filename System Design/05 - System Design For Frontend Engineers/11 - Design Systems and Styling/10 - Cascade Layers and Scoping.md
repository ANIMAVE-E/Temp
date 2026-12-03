# Cascade Layers and Scoping

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/cascade-layers-and-scoping

Specificity tells you who wins between two selectors. It does not tell you how to keep a big stylesheet calm when vendors and teams all write CSS into one page. Cascade layers and `@scope` give you that control in plain CSS.

![You declare layer order once and later layers win and unlayered styles beat every layer while scope limits reach and the nearer scope root wins a tie](../images/cascade-layers-and-scoping/overview.png)

*Layers decide which group wins and scope decides where a rule can reach.*

We cover how layers are declared and ordered and how !important behaves inside them. Then we cover scoping with donut scope and proximity. Last comes a plan to move an old codebase onto layers.

---

## 1. Understanding the Terms

These words come up in every section below.

- **Cascade layer:** A named group of rules whose priority comes from its position in a list.
- **Layer order:** The sequence in which layers were first named. Later means stronger.
- **Unlayered styles:** Rules written outside any `@layer` block.
- **Scope root:** The element where a `@scope` rule starts to apply.
- **Lower boundary:** An inner element where the scope stops.
- **Proximity:** How many steps up the tree the nearest scope root sits.

> 💡 **Think of It Like This**
> 
> Think about a joint family deciding dinner.
> 
> Grandmother sets the base menu. Parents can change it and the children get the final say on dessert. Nobody wins by arguing louder.
> 
> **Layers work the same way. Position in the list beats the strength of the selector.**

---

## 2. Declaring Layers and Their Order

Write one statement at the very top of your main stylesheet and the order is locked.

```css
@layer reset, base, vendor, components, utilities;

@layer components {
  #checkout .card .btn {
    background: grey;
  }
}

@layer utilities {
  .bg-brand {
    background: orange;
  }
}
```

The utility wins even though its selector scores far lower. Layer position is compared before specificity. Any rule written outside a layer beats all of them.

![Layers run from reset to base to vendor to components to utilities and unlayered styles sit above all of them](../images/cascade-layers-and-scoping/stack.png)

*Broad rules go low and narrow helpers go high.*

A layer first named later in the file joins at the end. That is why the order statement belongs at the top before any import can sneak in.

---

## 3. Vendor CSS and Nested Layers

Third party styles are the classic source of selector wars.

You can drop a whole file into a low layer at import time. Its id selectors then lose to one plain class in your components layer.

```css
@import url("datepicker.css") layer(vendor);

@layer components {
  @layer button {
    .btn {
      padding: 8px 16px;
    }
  }
}

@layer components.card {
  .card {
    border-radius: 8px;
  }
}

@layer {
  .promo {
    color: red;
  }
}
```

Nested layers use a dot in the name such as `components.button`. They order among themselves inside the parent and the whole group still sits where the parent sits. A layer with no name is anonymous and nobody can add rules to it later.

---

## 4. The !important Reversal

Important declarations walk the layer list backwards.

![Normal declarations rank reset lowest and unlayered highest while important declarations rank unlayered lowest and reset highest](../images/cascade-layers-and-scoping/flip.png)

*The flip lets a low layer protect a rule nobody above should touch.*

An important rule in `reset` beats an important rule in `utilities`. An important unlayered rule is the weakest of all important rules. A reset layer can guard accessibility rules like a visible focus ring.

> **Golden Rule**
> 
> Golden Rule: Fix priority with layer order and not with !important. Keep the flag for the few rules a low layer must protect.

---

## 5. How Layers End Specificity Wars

Most wars start because the only lever was a heavier selector.

- **Vendors stop winning.** Their ids sit in a low layer and lose to your classes.
- **Utilities win by design.** They sit in the top layer without any flag.
- **Support is broad.** Every evergreen browser has shipped layers since early 2022.

---

## 6. Scoping With @scope

Layers decide priority. Scope decides which elements a rule may touch at all.

```css
@scope (.card) to (.card__content) {
  :scope {
    padding: 16px;
  }

  a {
    color: orange;
  }
}
```

The `.card` element is the scope root and `:scope` selects it. The `to` part names a lower boundary. Links inside `.card__content` are left alone. This shape is called donut scope because the middle is cut out.

![The card is the scope root so its title and footer links are styled while the content area is the lower boundary and the user text inside it is left untouched](../images/cascade-layers-and-scoping/donut.png)

*Donut scope styles the frame of a component and skips the hole in the middle.*

Scope also adds a cascade step called proximity. It runs after specificity and before source order. When two scoped rules tie the one whose root is fewer steps away wins.

---

## 7. Comparing Scoping Methods

Teams have scoped CSS for years in other ways.

| Method | How it scopes |
|---|---|
| BEM naming | People pick unique class names by rule |
| CSS Modules | The build hashes class names per file |
| Shadow DOM | The browser walls off a component tree |
| @scope | The browser limits reach with a root and a boundary |

`@scope` needs no build step and no naming discipline. Firefox shipped it last.

---

## 8. A Real Story: The Grey Buy Button

Gadwal in Telangana is known for its cotton sarees with silk borders. A weavers cooperative there sells online through a small storefront.

Manager Ishwari Patgar noticed the buy button had turned grey after a new payment widget shipped. Developer Chinmay Nadig traced it to a vendor rule with an id in it.

> 💡 **Step by Step**
> 
> - Chinmay wrapped the whole old stylesheet in a `legacy` layer so nothing changed visually.
> - He moved the widget CSS into a `vendor` layer below legacy with an import.
> - Lead Varsha Gowdar added `components` and `utilities` layers above legacy for new work.
> - The buy button got one class in components and turned saffron again.
> - Varsha used a donut scope so card rules stopped restyling links in seller blog posts.

![The Gadwal store moved from a grey vendor button and forty important flags and restyled blog links to a saffron button and three flags and blog links left alone by a donut scope](../images/cascade-layers-and-scoping/story.png)

*Order and boundaries fixed the page without one heavier selector.*

That is the migration plan for any old codebase. Wrap existing CSS in a legacy layer first and then add new layers above it. Move rules out of legacy one component at a time.

---

## 9. A Layer and Scope Resolver in Node

This Node.js 18 script ranks declarations by importance then layer then specificity then source order. It then walks a tiny DOM tree to show donut scope and checks proximity on two nested themes.

```js
const layerOrder = ["reset", "base", "vendor", "components", "utilities"];

const declarations = [
  { property: "color", value: "grey", selector: "#checkout .vendor-btn", spec: [1, 1, 0], layer: "vendor", important: false },
  { property: "color", value: "orange", selector: ".btn", spec: [0, 1, 0], layer: "components", important: false },
  { property: "padding", value: "12px", selector: ".btn", spec: [0, 1, 0], layer: "components", important: false },
  { property: "padding", value: "8px", selector: ".p-2", spec: [0, 1, 0], layer: "utilities", important: false },
  { property: "padding", value: "10px", selector: "button", spec: [0, 0, 1], layer: null, important: false },
  { property: "font-size", value: "16px", selector: "button", spec: [0, 0, 1], layer: "reset", important: true },
  { property: "font-size", value: "14px", selector: ".text-sm", spec: [0, 1, 0], layer: "utilities", important: true },
  { property: "font-size", value: "18px", selector: "#pay.btn", spec: [1, 1, 0], layer: null, important: true },
  { property: "font-size", value: "20px", selector: "#pay", spec: [1, 0, 0], layer: null, important: false },
].map((d, i) => ({ ...d, order: i + 1 }));

const layerRank = (d) => {
  const unlayered = layerOrder.length;
  const idx = d.layer === null ? unlayered : layerOrder.indexOf(d.layer);
  return d.important ? unlayered - idx : idx;
};

const compareSpec = (x, y) => x[0] - y[0] || x[1] - y[1] || x[2] - y[2];

const cascadeCompare = (x, y) =>
  Number(x.important) - Number(y.important) ||
  layerRank(x) - layerRank(y) ||
  compareSpec(x.spec, y.spec) ||
  x.order - y.order;

const pad = (s, n) => String(s).padEnd(n);

console.log(`Layer order: ${layerOrder.join(" < ")} < unlayered`);

for (const property of ["color", "padding", "font-size"]) {
  const ranked = declarations.filter((d) => d.property === property).sort(cascadeCompare).reverse();
  console.log("");
  console.log(`Property: ${property}`);
  console.log(pad("rank", 6) + pad("selector", 24) + pad("layer", 12) + pad("imp", 5) + pad("spec", 9) + pad("order", 7) + "value");
  ranked.forEach((d, i) => {
    console.log(
      pad(i + 1, 6) + pad(d.selector, 24) + pad(d.layer ?? "unlayered", 12) + pad(d.important ? "yes" : "no", 5) +
        pad(`(${d.spec.join(",")})`, 9) + pad(d.order, 7) + d.value,
    );
  });
  console.log(`Winner for ${property}: ${ranked[0].value} from ${ranked[0].layer ?? "unlayered"}`);
}

const el = (tag, cls, children = []) => ({ tag, cls, children });

const tree = el("div", "card", [
  el("h3", "card__title"),
  el("a", "card__link"),
  el("div", "card__content", [el("p", "card__text"), el("a", "user__link")]),
  el("footer", "card__footer", [el("a", "footer__link")]),
]);

const walk = (node, root, limit, inside, insideLimit, depth, rows) => {
  const isRoot = node.cls === root;
  const nowInside = inside || isRoot;
  const nowLimited = insideLimit || (nowInside && !isRoot && limit !== null && node.cls === limit);
  const inScope = nowInside && !nowLimited;
  rows.push({ label: "  ".repeat(depth) + `${node.tag}.${node.cls}`, inScope, matched: inScope && node.tag === "a" });
  for (const c of node.children) walk(c, root, limit, nowInside, nowLimited, depth + 1, rows);
  return rows;
};

const full = walk(tree, "card", null, false, false, 0, []);
const donut = walk(tree, "card", "card__content", false, false, 0, []);

console.log("");
console.log("Rule: @scope (.card) { a { color: orange } }");
console.log("Donut: @scope (.card) to (.card__content) { a { color: orange } }");
console.log(pad("element", 26) + pad("no limit", 12) + "with limit");
full.forEach((r, i) => {
  const mark = (x) => (x.matched ? "MATCH" : x.inScope ? "in scope" : "outside");
  console.log(pad(r.label, 26) + pad(mark(r), 12) + mark(donut[i]));
});
console.log(`Links styled without limit: ${full.filter((r) => r.matched).length}`);
console.log(`Links styled with limit: ${donut.filter((r) => r.matched).length}`);

const proximity = (path) => {
  const scopes = [
    { root: "light", value: "black", order: 1 },
    { root: "dark", value: "white", order: 2 },
  ];
  const hits = scopes
    .map((s) => ({ ...s, hops: path.length - 1 - path.lastIndexOf(s.root) }))
    .filter((s) => s.hops < path.length);
  hits.sort((a, b) => a.hops - b.hops || b.order - a.order);
  return hits[0];
};

console.log("");
console.log("Proximity: @scope (.light) p and @scope (.dark) p");
for (const path of [["dark", "light", "p"], ["light", "dark", "p"]]) {
  const w = proximity(path);
  console.log(`${pad(path.map((x) => (x === "p" ? "p" : "." + x)).join(" > "), 22)} nearest root .${w.root} at ${w.hops} hops gives ${w.value}`);
}
```

Save it as layers.mjs and run `node layers.mjs` to see this output.

```plaintext
Layer order: reset < base < vendor < components < utilities < unlayered

Property: color
rank  selector                layer       imp  spec     order  value
1     .btn                    components  no   (0,1,0)  2      orange
2     #checkout .vendor-btn   vendor      no   (1,1,0)  1      grey
Winner for color: orange from components

Property: padding
rank  selector                layer       imp  spec     order  value
1     button                  unlayered   no   (0,0,1)  5      10px
2     .p-2                    utilities   no   (0,1,0)  4      8px
3     .btn                    components  no   (0,1,0)  3      12px
Winner for padding: 10px from unlayered

Property: font-size
rank  selector                layer       imp  spec     order  value
1     button                  reset       yes  (0,0,1)  6      16px
2     .text-sm                utilities   yes  (0,1,0)  7      14px
3     #pay.btn                unlayered   yes  (1,1,0)  8      18px
4     #pay                    unlayered   no   (1,0,0)  9      20px
Winner for font-size: 16px from reset

Rule: @scope (.card) { a { color: orange } }
Donut: @scope (.card) to (.card__content) { a { color: orange } }
element                   no limit    with limit
div.card                  in scope    in scope
  h3.card__title          in scope    in scope
  a.card__link            MATCH       MATCH
  div.card__content       in scope    outside
    p.card__text          in scope    outside
    a.user__link          MATCH       outside
  footer.card__footer     in scope    in scope
    a.footer__link        MATCH       MATCH
Links styled without limit: 3
Links styled with limit: 2

Proximity: @scope (.light) p and @scope (.dark) p
.dark > .light > p     nearest root .light at 1 hops gives black
.light > .dark > p     nearest root .dark at 1 hops gives white
```

The vendor rule scores `(1,1,0)` and still loses to `.btn` in components. The unlayered `button` beats both layered padding rules. For font size the important rule in reset beats every other important rule.

---

## 10. Common Mistakes

These undo the benefit of layers quietly.

- **No order statement up front.** Layers then rank by whichever file loaded first.
- **Leaving new code unlayered.** It silently beats every layer you built.
- **Important in a high layer.** It loses to important rules in lower layers.
- **Forgetting the boundary is excluded.** The lower boundary element itself sits outside the scope.

---

## 11. Interview Questions

These come up when the round turns to styling at scale.

| Question | Short Answer |
|---|---|
| Does a high specificity rule beat a later layer? | No. Layer order is checked before specificity. |
| Where do unlayered styles rank? | Above every layer for normal declarations. |
| What does !important do to layers? | It reverses them so earlier layers win. |
| How would you tame vendor CSS? | Import it into a low layer with layer(vendor). |
| What is donut scope? | A scope with a root and a lower boundary that skips the inner part. |
| How do you migrate an old app? | Wrap old CSS in a legacy layer and add new layers above. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Declare the layer list once at the top and later layers win.
- Unlayered styles beat all layers and !important reverses layer order.
- Import vendor CSS into a low layer and nest layers with a dot.
- `@scope` with a `to` boundary gives donut scope and the nearer root wins.
- Migrate by wrapping old CSS in a legacy layer first.

The next lesson is **BEM and Naming Conventions**.
