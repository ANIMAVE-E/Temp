# import

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-import

The previous topic briefly previewed import as one half of how modules share code without spending time on the syntax itself.

This topic focuses entirely on import and covers its main syntax variations before the next few topics dig into export and each specific import style in more depth.

![import pulls specific pieces from another file](../images/js-import/1789368952548-950971599.png)

*Only what a module actually exported can ever be imported from it*

---

## 1. What import Actually Does

import brings a specific piece of code that another module exported into the current file and makes it available to use exactly like anything declared locally.

> 💡 **What Is import?**
> 
> import is a statement that pulls one or more exported values from another module file into the current one. The imported value behaves like a local binding inside the importing file even though it was actually defined somewhere else entirely.

---

## 2. Named Imports

Wrapping a name in curly braces imports a specific named export from another module and matches the exact name that module chose when exporting it.

![Curly braces signal a named import](../images/js-import/1789368953296-868909883.png)

*The next topic covers named exports in the depth they deserve*

```javascript
// import { add } from "./mathUtils.js";
// console.log(add(2, 3));

function add(a, b) {
    return a + b;
}
console.log(add(2, 3)); // 5, standing in for what the import would give access to
```

---

## 3. Default Imports

A default import skips the curly braces entirely and imports whatever a module marked as its single default export under whatever local name the importing file chooses.

```javascript
// import Calculator from "./Calculator.js";
// let calc = new Calculator();

class Calculator {}
let calc = new Calculator();
console.log(calc); // standing in for what the default import would give access to
```

---

## 4. Importing Several Named Things At Once

A single import statement can pull in several named exports together separated by commas inside the same pair of curly braces.

```javascript
// import { add, subtract, multiply } from "./mathUtils.js";

function add(a, b) { return a + b; }
function subtract(a, b) { return a - b; }
function multiply(a, b) { return a * b; }

console.log(add(2, 3), subtract(5, 2), multiply(4, 3));
```

---

## 5. Importing Everything As A Namespace

import star as name gathers every named export from a module into a single object and is useful whenever a file needs access to many pieces without listing each one individually.

```javascript
// import * as mathUtils from "./mathUtils.js";
// console.log(mathUtils.add(2, 3));

let mathUtils = {
    add: function(a, b) { return a + b; }
};
console.log(mathUtils.add(2, 3)); // 5, standing in for the namespace import
```

---

## 6. Import Statements Are Hoisted

Every import statement gets processed before any other code in the file actually runs regardless of exactly where in the file it happens to be written.

![Imports are always resolved first](../images/js-import/1789368953880-22416968.png)

*This is a stricter and more predictable version of the hoisting behavior covered back in an earlier module*

> **This is why imports must always sit at the top level**
> 
> Because import statements are processed ahead of everything else they cannot be placed inside an if statement or a function body the way a regular statement can and must always appear directly at the top level of a module file.

---

## 7. Relative Paths Versus Package Names

A path starting with ./ or ../ points to a specific file inside the current project while a bare name without that prefix points to an installed package instead.

![Two different ways to say where something comes from](../images/js-import/1789368954462-438755235.png)

*Mixing these up is a common source of module not found errors*

```javascript
// import { add } from "./mathUtils.js"; // a local project file
// import express from "express"; // an installed package
```

---

## 8. Importing Purely For Side Effects

A module can be imported with no named bindings at all just to run its top level code and this is useful for a file that sets something up globally rather than exporting anything specific to use directly.

```javascript
// import "./setupAnalytics.js";
// nothing is imported by name, the file's own top level code simply runs
```

> 💡 **An Analogy For import**
> 
> import is like ordering specific items off a restaurant's menu rather than walking into their kitchen and taking whatever you want. You can only receive what the kitchen or in other words the module actually chose to put on the menu through its own exports.

---

## 9. Common Mistakes

- Trying to place an import statement inside a function body or a conditional block
- Confusing a named import's curly braces with a default import's lack of them
- Mixing up a relative path and a bare package name and getting a module not found error
- Assuming a namespace import needs individual curly brace imports for every single piece it already contains

---

## 10. Key Takeaways

- import brings a specific exported value from another module into the current file
- A named import uses curly braces while a default import does not
- import star as name gathers every named export from a module into one object
- Import statements are hoisted and must always appear at the top level of a file
- A module can be imported purely for its side effects with no named bindings at all

