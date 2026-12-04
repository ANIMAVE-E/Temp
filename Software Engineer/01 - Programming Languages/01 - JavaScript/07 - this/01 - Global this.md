# Global this

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-global-this

this has shown up quietly in earlier topics inside object methods without ever getting its own dedicated explanation.

This module fixes that by covering this thoroughly and starts here with the simplest and most confusing case of all: what this actually refers to at the very top level of a program outside of any function or method.

![this at the very top level of a script](../images/js-global-this/1789290290730-669685569.png)

*What it points to changes depending on where that script is actually running*

---

## 1. What Global this Actually Refers To

At the top level of a script outside any function this refers to some form of the global object rather than anything specific to a particular piece of code.

> 💡 **What Is The Global Object?**
> 
> The global object is the top level object every JavaScript environment provides and it holds global variables and built in functions available everywhere in that environment. Global this usually points to this object though the exact identity of that object depends heavily on where the code is running.

---

## 2. this In A Browser

In a plain script running in a browser top level this refers to window which is the browser's own global object.

```javascript
// in a plain browser script (not Node.js) this line would run
// console.log(this === window); // true

// this is what it looks like guarded so it works everywhere including Node.js
console.log(typeof window !== "undefined" ? this === window : "not a browser here");
```

---

## 3. this In Node.js

In a traditional Node.js CommonJS file top level this refers to module.exports rather than a true global object like window.

![Three different environments and three different answers](../images/js-global-this/1789290292449-973525819.png)

*There's no single universal answer to what top level this points to*

```javascript
console.log(this === module.exports); // true, in a Node.js CommonJS file
```

---

## 4. this Inside An ES Module

Inside a genuine ES module whether in a browser or Node.js top level this is undefined rather than any object at all.

```javascript
// inside a file loaded as an ES module
console.log(this); // undefined
```

> **Modules intentionally break from the older global default**
> 
> ES modules were designed to avoid the inconsistent environment dependent behavior of older scripts so this being undefined at the top level is a deliberate choice rather than an oversight.

---

## 5. Strict Mode Changes This Default Too

A regular function called without being attached to any object normally defaults its this to the global object in non strict code but strict mode leaves this as undefined instead.

![Strict mode removes a confusing fallback](../images/js-global-this/1789290293265-457493681.png)

*Strict mode's version avoids accidentally modifying the real global object by mistake*

```javascript
function checkThisNonStrict() {
    console.log(this); // some form of the global object
}

function checkThisStrict() {
    "use strict";
    console.log(this); // undefined
}

checkThisNonStrict();
checkThisStrict();
```

---

## 6. globalThis: One Consistent Way To Reach It

globalThis was introduced specifically to give every JavaScript environment one standard name for its global object and removes the need to guess whether window or global or something else applies.

![A single reliable name across every environment](../images/js-global-this/1789290294166-563464059.png)

*This solves the exact inconsistency shown in the earlier diagram about different environments*

```javascript
console.log(typeof globalThis); // object, works the same everywhere
```

---

## 7. Why This Matters Beyond Trivia

Code that assumes this always means window will silently break in Node.js or inside a module so understanding these differences avoids confusing bugs when code moves between environments.

> 💡 **An Analogy For Global this**
> 
> Global this is like asking someone what home means without specifying where they currently are standing. The honest answer always depends entirely on context in exactly the way top level this depends entirely on which environment the code happens to be running in.

---

## 8. A Quick Reference Table

| Context | What Top Level this Refers To |
|---|---|
| A plain browser script | window |
| A Node.js CommonJS file | module.exports |
| An ES module | undefined |
| Any environment using globalThis | A consistent reference to the global object |

---

## 9. Common Mistakes

- Assuming this always equals window regardless of which environment the code is actually running in
- Forgetting that strict mode changes what a plainly called function's this defaults to
- Writing environment specific code like window.something instead of the portable globalThis
- Expecting top level this inside an ES module to behave the same as it does in a regular script

---

## 10. Key Takeaways

- Top level this refers to some form of the global object outside any function
- That object is window in a browser and module.exports in Node.js CommonJS and undefined inside an ES module
- Strict mode leaves this as undefined instead of defaulting to the global object
- globalThis provides one consistent way to reach the global object regardless of environment
- Assuming a single universal meaning for this at the top level is a common source of environment specific bugs

