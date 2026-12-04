# Modules

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-modules

Modules covered earlier in this course focused on the browser flavored import and export syntax running directly inside a script tag.

Node.js supports that same syntax too but it also ships its own older module system called CommonJS which this topic explains alongside how Node decides which system a file actually uses.

![A module lets code stay split across separate files that export and require each other](../images/js-modules/1789459348384-784934470.png)

*Node supports two different systems for expressing that relationship*

---

## 1. CommonJS: require And module.exports

CommonJS is Node's original module system where a file exposes values through module.exports and another file pulls them in by calling require with a path.

![CommonJS pairs module.exports with require](../images/js-modules/1789459349183-513785995.png)

*This was Node's original module system before ESM support arrived*

```javascript
let obj = { name: "Maya" };
module.exports = obj;
console.log(typeof module.exports);
```

---

## 2. Exporting Multiple Named Values

Assigning several properties onto module.exports lets one file expose more than one value which the requiring file then pulls out through destructuring.

```javascript
module.exports.add = function (a, b) {
    return a + b;
};
module.exports.subtract = function (a, b) {
    return a - b;
};
console.log(typeof module.exports.add);
console.log(typeof module.exports.subtract);
```

---

## 3. ES Modules In Node

Node also understands the standard export and import syntax whenever a file uses the .mjs extension or the surrounding package.json declares its type as module.

![Node also fully supports the standard export and import syntax](../images/js-modules/1789459349734-163828419.png)

*This syntax activates through the .mjs extension or a package.json type field*

```javascript
// export function greet(name) { return "hi " + name; }
// import { greet } from "./greetings.mjs";
function greet(name) {
    return "hi " + name;
}
console.log(greet("Maya"));
```

> 💡 **CommonJS Versus ESM In Node?**
> 
> CommonJS is Node's original module system pairing require with module.exports and it runs synchronously. ESM is the newer standard system pairing import with export and Node picks whichever one a file's extension or package.json declares.

---

## 4. How Node Decides Which System To Use

Node checks a file's extension first and then falls back to the nearest package.json's type field whenever a plain .js extension alone leaves the choice ambiguous.

| Signal | Module System |
|---|---|
| .cjs extension | always CommonJS |
| .mjs extension | always ESM |

> **package.json Sets The Default For .js Files**
> 
> A plain .js file follows CommonJS by default unless the nearest package.json sets its type field to module which then flips every .js file in that package to ESM instead.

---

## 5. Every File Is Wrapped In A Hidden Function

Node secretly wraps every CommonJS file inside a function providing require module exports __dirname and __filename automatically without any of those needing an explicit import.

![Node wraps every CommonJS file in a hidden function](../images/js-modules/1789459350283-748421322.png)

*That wrapper is exactly why require and module exist without any import*

```javascript
console.log(typeof require);
console.log(typeof module);
console.log(typeof __dirname);
```

---

## 6. Requiring A Built In Node Module

Node ships several built in modules like path that require pulls in directly by name without needing any external package installed first.

```javascript
let path = require("path");
console.log(path.join("folder", "file.txt"));
```

---

## 7. An Analogy For Modules

A module behaves like a sealed box labeled with exactly what it's willing to share while keeping everything else inside private and out of reach.

> 💡 **An Analogy For Modules**
> 
> A module is like a sealed box labeled with exactly what it's willing to share. Only the labeled contents leave the box through an export while everything else stays sealed inside and completely private.

---

## 8. Caching Behavior Of require

Node caches every module after its very first require call so requiring the exact same path again later simply returns the already cached result instead of re-running the file.

```javascript
let path = require("path");
let pathAgain = require("path");
console.log(path === pathAgain);
```

---

## 9. Common Mistakes

- Mixing require and import syntax inside the exact same file
- Forgetting a .js file follows CommonJS unless package.json says otherwise
- Assuming __dirname exists automatically inside an ESM file the same way it does in CommonJS
- Requiring a module with the wrong relative path from the current file's location

---

## 10. Key Takeaways

- CommonJS pairs require with module.exports as Node's original module system
- ESM pairs import with export following the same syntax browsers use
- A file's extension or the nearest package.json decides which system Node applies
- Every CommonJS file is secretly wrapped in a function providing require and module
- Built in modules like path can be required directly by name with no install needed

