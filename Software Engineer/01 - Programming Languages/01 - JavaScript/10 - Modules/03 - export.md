# export

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-export

The previous topic covered import in depth and pulled specific pieces from another module. export is the other half of that same exchange and decides what a module actually offers in the first place.

This topic covers export's main forms and syntax variations and leaves the deeper individual details of named and default exports specifically for the two topics right after this one.

![export decides what leaves a module](../images/js-export/1789369088195-973903946.png)

*Nothing gets shared unless it's explicitly marked this way*

---

## 1. What export Actually Does

export marks a specific value inside a module as available for other files to import while everything left unmarked stays completely private to that module.

> 💡 **What Is export?**
> 
> export is a keyword that makes a value or function or class inside a module available to other files through import. Anything not explicitly exported stays private to the file it was declared in and matches the private by default behavior covered in the ES modules topic.

---

## 2. Two Kinds Of Export

A module can have as many named exports as needed each identified by its own specific name alongside at most one default export that can be imported under any name the importing file chooses.

![Named and default exports cover two different needs](../images/js-export/1789369088951-814848539.png)

*The next two topics dig into each one specifically*

---

## 3. Exporting Inline

Writing export directly in front of a function or variable declaration exports it immediately right at the point where it's defined.

![The export decision lives right next to the declaration itself](../images/js-export/1789369089536-215985193.png)

*This keeps a reader from having to search elsewhere to know something is exported*

```javascript
export function add(a, b) {
    return a + b;
}

export const PI_APPROX = 3.14;
```

---

## 4. Exporting With A List

A single export statement listing several names together at the bottom of a file keeps every export decision visible in one place instead of scattered throughout the file.

![One centralized list instead of scattered inline markers](../images/js-export/1789369090083-42088381.png)

*Some teams prefer this style specifically for that centralized visibility*

```javascript
function add(a, b) {
    return a + b;
}

function subtract(a, b) {
    return a - b;
}

export { add, subtract };
```

---

## 5. Renaming An Export

The as keyword inside an export list lets a module share a value under a different name than the one it actually uses internally.

```javascript
function add(a, b) {
    return a + b;
}

export { add as sum };
// another file would import it as: import { sum } from "./mathUtils.js";
```

---

## 6. A Brief Look At Default Export

The default keyword marks a single value as a module's default export and that's the topic covered fully right after the dedicated named export topic that comes next.

```javascript
class Calculator {}
export default Calculator;
// another file would import it as: import Calculator from "./Calculator.js";
```

> **Both dedicated topics come next in this exact module**
> 
> This section only shows the shape of default export for context since the next two topics go into named exports and default exports specifically in far more depth.

---

## 7. Re Exporting From Another Module

A module can forward an export it doesn't even use itself by pulling something in through import and immediately passing it back out through export in a single combined statement.

```javascript
// export { add } from "./mathUtils.js";
// this file itself never actually uses add directly, it just passes it along
```

> 💡 **An Analogy For export**
> 
> export is like choosing which items in your house are actually available for a garage sale versus which ones stay inside as your own private belongings. Only the marked items are ever available for a neighbor to come take no matter how much else is sitting inside the house.

---

## 8. Choosing Between Inline And List Style

Neither style is objectively better though picking one consistently across a whole project keeps a codebase easier to read and maintain.

| Style | Advantage |
|---|---|
| Inline export | The export decision is immediately visible right at the declaration |
| Export list | Every export a file offers is summarized in one single place |

---

## 9. Common Mistakes

- Forgetting to export something and being confused why an import can't find it
- Mixing up inline export syntax with the separate export list syntax and writing something that isn't valid either way
- Assuming a module can have more than one default export
- Overlooking that renaming with as only changes the exported name and not the name used inside the module itself

---

## 10. Key Takeaways

- export marks a value as available for other files to import while everything else stays private
- A module can have any number of named exports but at most one default export
- export can be written inline right at a declaration or listed together at the bottom of a file
- The as keyword lets an export share a value under a different name than its internal one
- A module can re export something it imports without ever using that value itself

