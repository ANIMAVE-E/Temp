# Named Export

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-named-export

The previous topic covered export broadly and mentioned named exports as one of the two kinds a module can offer without spending real time on them specifically.

This topic focuses entirely on named exports and covers how many a module can have and how their names actually matter on the importing side.

![A named export shares one specific value under its own name](../images/js-named-export/1789369459166-528568793.png)

*A module isn't limited to just one of these at all*

---

## 1. What A Named Export Actually Is

A named export shares a specific value from a module under its own exact name and that name is exactly what an importing file needs to reference to reach it.

> 💡 **What Is A Named Export?**
> 
> A named export is a value exported from a module under a specific identifiable name rather than as the module's single default. A module can define as many named exports as it needs and each one is imported individually by that exact name.

---

## 2. Writing A Named Export

A named export can be written inline right at a declaration or gathered together in a single export list and both syntax forms were covered back in the previous topic.

```javascript
export function add(a, b) {
    return a + b;
}

export const PI_APPROX = 3.14;
```

---

## 3. Importing A Named Export

Importing a named export uses curly braces around the exact name that module chose when it exported that value.

```javascript
// import { add, PI_APPROX } from "./mathUtils.js";

function add(a, b) { return a + b; }
const PI_APPROX = 3.14;
console.log(add(2, 3), PI_APPROX); // standing in for what the import would give access to
```

---

## 4. The Name Has To Match Exactly

A named import must use the exact name the export used character for character unless the importing file deliberately renames it with the as keyword.

![No flexibility in the name unless you ask for it](../images/js-named-export/1789369459981-990601819.png)

*This is different from a default export which lets the importing side choose any name it likes*

```javascript
// export { add as sum };
// import { sum } from "./mathUtils.js"; // works, matches the renamed export
// import { add } from "./mathUtils.js"; // fails, add was renamed to sum on export
```

---

## 5. A Module Can Have Many Named Exports

Unlike a default export a module can have as many named exports as it actually needs and each one is importable individually or all together through a namespace import covered in an earlier topic.

![No limit on how many named exports a module can offer](../images/js-named-export/1789369460564-697502826.png)

*This flexibility is exactly why named exports fit utility style modules so naturally*

```javascript
export function add(a, b) { return a + b; }
export function subtract(a, b) { return a - b; }
export function multiply(a, b) { return a * b; }
// a single file can offer as many named exports like this as it actually needs
```

---

## 6. Naming Something Different From Its Export Name

The as keyword covered in the previous topic lets a module's internal name differ from the name it actually exports and is useful when the internal name would clash with something else or simply reads better privately.

```javascript
function calculateSum(a, b) {
    return a + b;
}

export { calculateSum as add };
// another file imports it specifically as add, not calculateSum
```

> **This works the same way on the importing side too**
> 
> import { add as sum } lets an importing file rename what it receives locally and stays completely independent of whatever renaming the exporting file itself already did.

---

## 7. When Named Exports Are The Right Fit

Named exports fit naturally whenever a module genuinely offers several related but separate pieces such as a set of utility functions or a collection of shared constants.

![The realistic everyday home for named exports](../images/js-named-export/1789369461146-951588480.png)

*This is a common and deliberate contrast to the single value a default export is meant for*

> 💡 **An Analogy For Named Exports**
> 
> Named exports are like labeled drawers in a shared filing cabinet and each one is clearly marked with exactly what's inside. Anyone needing a specific document goes straight to the drawer labeled with that exact name rather than digging through one single unlabeled pile.

---

## 8. Named Exports Versus Default Export At A Glance

| Aspect | Named Export | Default Export |
|---|---|---|
| How many per module | As many as needed | At most one |
| Import syntax | Curly braces with a matching name | No curly braces and any name allowed |
| Typical use | A module offering several related pieces | A module offering one single main thing |

---

## 9. Common Mistakes

- Misspelling an imported name and getting an error because it doesn't match the export exactly
- Assuming a module can only have one named export the same way it can only have one default export
- Forgetting that renaming with as on export changes what name importers must actually use
- Reaching for a default export when several separate named exports would fit the module better

---

## 10. Key Takeaways

- A named export shares a specific value from a module under its own exact name
- A module can have as many named exports as it actually needs
- The imported name must match the exported name exactly unless it's deliberately renamed
- The as keyword lets a name differ between how it's exported and how it's used internally or on import
- Named exports fit naturally whenever a module offers several related but separate pieces

