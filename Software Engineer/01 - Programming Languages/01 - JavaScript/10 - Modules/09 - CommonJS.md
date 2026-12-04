# CommonJS

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-commonjs

Every module topic covered so far in this course has used ES modules which are the modern standard built directly into the JavaScript language itself.

CommonJS is an older and still very common alternative especially throughout the Node.js ecosystem. This topic introduces it before the next few topics dig into require and module.exports specifically.

![CommonJS is a different module system with its own syntax](../images/js-commonjs/1789370380958-685561331.png)

*It predates ES modules and still shows up constantly in real Node.js projects*

---

## 1. What CommonJS Actually Is

CommonJS is a module system originally built for Node.js and uses require to load modules and module.exports to share values from them instead of import and export.

> 💡 **What Is CommonJS?**
> 
> CommonJS is a module specification that defines require for loading another module and module.exports for sharing values from the current one. It was Node.js's original module system created before JavaScript itself had any built in module syntax of its own.

---

## 2. Why CommonJS Exists At All

JavaScript had no official module system whatsoever when Node.js was first created so Node adopted CommonJS specifically to fill that immediate practical gap.

![A gap filled well before ES modules ever existed](../images/js-commonjs/1789370382109-212668729.png)

*ES modules only became part of the official language specification years after CommonJS was already in wide use*

---

## 3. The Basic Shape Of CommonJS

A CommonJS file exports values by assigning them onto module.exports and another file pulls them back in using require with a path.

```javascript
// mathUtils.js style content
function add(a, b) {
    return a + b;
}

module.exports = { add: add };

// standing in for require("./mathUtils.js") in another file
let mathUtils = { add: add };
console.log(mathUtils.add(2, 3)); // 5
```

---

## 4. require Loads Synchronously

Calling require pauses execution right at that exact line until the required module has fully finished loading and uses a fundamentally different timing model from the promise based dynamic import covered in an earlier topic.

![A blocking load rather than an asynchronous one](../images/js-commonjs/1789370382950-103544177.png)

*This synchronous behavior is one of the biggest practical differences from ES modules*

```javascript
// let mathUtils = require("./mathUtils.js");
// console.log("this line only runs after mathUtils has fully loaded");

function fakeRequire() { return { loaded: true }; }
let mathUtils = fakeRequire();
console.log("this line only runs after mathUtils has fully loaded", mathUtils.loaded);
```

---

## 5. CommonJS Versus ES Modules Syntax

CommonJS uses require and module.exports while ES modules use import and export as two genuinely different syntaxes for accomplishing the same underlying goal of sharing code between files.

![Two different syntaxes aiming at the same underlying goal](../images/js-commonjs/1789370383696-27532121.png)

*A dedicated comparison topic later in this module covers this difference in much more depth*

> **A dedicated comparison topic is coming up later in this module**
> 
> This section only introduces the contrast briefly since the topic on ES modules versus CommonJS covers every meaningful difference between the two in far more depth.

---

## 6. Where CommonJS Still Shows Up Today

CommonJS remains extremely common throughout the Node.js ecosystem especially in older packages and configuration files even as ES modules have become the standard for most new frontend code.

```javascript
// a typical Node.js config file still commonly uses this style
module.exports = {
    port: 3000
};
```

---

## 7. Each Module System Has Its Own File Scope

Just like an ES module has its own private module scope covered in the previous topic a CommonJS file also gets its own separate scope where nothing declared there leaks out unless it's specifically assigned onto module.exports.

> 💡 **An Analogy For CommonJS**
> 
> CommonJS is like an older but still perfectly functional filing system some offices never fully migrated away from. It gets the exact same job done as a newer system while just using a different set of labels and procedures that some teams have simply grown comfortable with over the years.

---

## 8. CommonJS Modules Are Cached Too

Calling require on the same file more than once only actually runs that file's code the first time and every later call simply reuses the already loaded result following the exact same single execution idea covered back in the ES modules topic.

```javascript
// let mathUtilsA = require("./mathUtils.js"); // runs the file's code once
// let mathUtilsB = require("./mathUtils.js"); // reuses the cached result instead

let cache = {};
function fakeRequire(path) {
    if (!cache[path]) {
        console.log("loading " + path + " for the first time");
        cache[path] = { loaded: true };
    }
    return cache[path];
}

fakeRequire("./mathUtils.js"); // loading ./mathUtils.js for the first time
fakeRequire("./mathUtils.js"); // nothing logged, the cached result is reused
```

---

## 9. Common Mistakes

- Mixing require and import in the same file without understanding how each one actually behaves
- Assuming CommonJS and ES modules are simply two names for the exact same thing
- Forgetting require loads synchronously while dynamic import returns a promise instead
- Expecting a CommonJS file to automatically support the import and export keywords without any configuration

---

## 10. Key Takeaways

- CommonJS is an older module system built originally for Node.js using require and module.exports
- It exists because JavaScript had no official module system when Node.js was first created
- require loads a module synchronously and pauses execution until that module finishes loading
- CommonJS and ES modules use completely different syntax to accomplish the same underlying goal
- CommonJS still shows up constantly throughout the Node.js ecosystem even as ES modules become the modern standard

