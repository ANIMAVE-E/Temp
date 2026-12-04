# require

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-require

The previous topic introduced CommonJS broadly and mentioned require as the way a file loads another module without spending real time on the function itself.

This topic covers require specifically and exactly what it returns and how it decides where to actually look for the module being requested.

![require loads a module and hands back what it exported](../images/js-require/1789370535249-372068441.png)

*This is CommonJS's direct equivalent to import covered earlier in this module*

---

## 1. What require Actually Does

require is a function that loads a CommonJS module by its file path and returns whatever that module assigned to module.exports.

> 💡 **What Is require?**
> 
> require is a built in function in CommonJS that loads another module and returns its exported value directly. Whatever the required file set as module.exports becomes the return value of the require call itself and nothing more and nothing less.

---

## 2. Storing require's Return Value

The value require returns is used exactly like any other value and is typically stored in a variable right at the call site.

![No special syntax needed to actually use the result](../images/js-require/1789370536612-41071235.png)

*This differs from the curly brace syntax a named ES module import requires*

```javascript
// let mathUtils = require("./mathUtils.js");
// console.log(mathUtils.add(2, 3));

let mathUtils = { add: (a, b) => a + b }; // standing in for what require would return
console.log(mathUtils.add(2, 3)); // 5
```

---

## 3. Requiring A Relative Path

A path starting with ./ or ../ tells require to look for a specific file inside the current project rather than an installed package.

![The same relative path convention covered back in the import topic](../images/js-require/1789370537350-170754611.png)

*require and import both use this exact same convention for local files*

```javascript
// require("./mathUtils.js"); // a file in the same folder
// require("../utils/helpers.js"); // a file one folder up
```

---

## 4. Requiring An Installed Package

A bare name with no leading slash or dot tells require to look inside node_modules for an installed package rather than a specific file path.

```javascript
// const express = require("express");
// require looks inside node_modules for a package named express
```

---

## 5. require Is Cached Automatically

Calling require on the exact same file more than once only actually runs that file's code the first time and every later call reuses the already loaded result instantly.

![The exact caching behavior covered back in the CommonJS topic](../images/js-require/1789370538060-865808724.png)

*This is why requiring the same module in ten different files still only runs it once*

```javascript
let cache = {};
function fakeRequire(path) {
    if (!cache[path]) {
        console.log("loading " + path);
        cache[path] = { loaded: true };
    }
    return cache[path];
}

fakeRequire("./mathUtils.js"); // loading ./mathUtils.js
fakeRequire("./mathUtils.js"); // nothing logged, reused from cache
```

---

## 6. require Can Appear Anywhere

Unlike an ES module's import which must sit at the top level of a file require is a genuine function call able to be written inside a function body or a conditional block instead.

```javascript
function loadFeature(condition) {
    if (condition) {
        // let feature = require("./feature.js");
        console.log("feature would load right here");
    }
}

loadFeature(true);
```

> **This mirrors dynamic import's flexibility from a different angle**
> 
> Static import must always sit at the top level while both require and dynamic import can appear anywhere ordinary code is allowed even though require does so synchronously while dynamic import returns a promise instead.

---

## 7. require Resolves File Extensions Automatically

require typically doesn't need a file extension written out explicitly and automatically tries common extensions like .js on its own when the exact path given doesn't already include one.

```javascript
// require("./mathUtils"); // works even without .js written explicitly
// require("./mathUtils.js"); // also works, spelled out in full
```

> 💡 **An Analogy For require**
> 
> require is like handing someone a delivery address and receiving back exactly whatever package that address's occupant chose to hand over. There's no negotiation over the shape of what comes back since you simply get whatever module.exports was set to at that address.

---

## 8. A Quick Preview Of Circular Requires

Two files that require each other end up creating a genuinely tricky situation covered fully in a dedicated topic later in this module but require's caching behavior is exactly what determines how that situation actually plays out.

```javascript
// a.js requiring b.js which itself requires a.js back
// require's cache prevents an infinite loop but can return a partially finished module
```

---

## 9. Common Mistakes

- Assuming require behaves asynchronously the way dynamic import does
- Forgetting require is cached and expecting a required file's code to rerun on every single call
- Confusing a relative path with a bare package name and getting a module not found error
- Trying to use require inside a genuine ES module file without the right configuration in place

---

## 10. Key Takeaways

- require loads a CommonJS module and returns whatever it assigned to module.exports
- A relative path points to a specific project file while a bare name points to an installed package
- require caches its results so a file's code only actually runs once no matter how many times it's required
- require can appear anywhere in code unlike import which must sit at the top level
- require typically resolves common file extensions automatically without needing them spelled out

