# ES Modules

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

Every single topic written so far in this course lived inside one runnable file with no real separation from anything else.

Real programs split code across many files instead and ES modules are the standard built into JavaScript itself for doing that cleanly. This topic introduces what a module actually is before the rest of this module dives into import and export in detail.

![A module is a file with its own private world](../images/js-es-modules/1789368842183-290127102.png)

*Nothing inside it leaks out unless it's deliberately shared*

---

## 1. What An ES Module Actually Is

An ES module is simply a JavaScript file treated as its own self contained unit with its own private scope separate from every other file loaded alongside it.

> 💡 **What Is An ES Module?**
> 
> An ES module is a JavaScript file that gets its own isolated scope rather than sharing one big global scope with every other script on the page. Anything declared inside it stays private unless the file specifically chooses to share it using export.

---

## 2. The Problem Modules Actually Solve

Before modules existed every plain script loaded on a page shared one single global scope so a variable name reused in two different files could silently collide and overwrite each other.

![The old shared global scope problem](../images/js-es-modules/1789368843381-874887667.png)

*This is the exact global namespace pollution issue covered back in the global scope topic*

---

## 3. Every Module Gets Its Own Private Scope

A variable declared at the top level of a module file stays completely private to that file and is invisible to every other module unless it's specifically exported.

![Privacy by default rather than global by default](../images/js-es-modules/1789368844080-983402184.png)

*This flips the old scripting model on its head entirely*

```javascript
// this comment describes what a module file called mathUtils.js might contain
let secretHelper = "only visible inside this file";
// no other module can reach secretHelper at all
```

---

## 4. Marking A File As A Module

A browser treats a script as a module only when it's loaded with type module on the script tag while Node.js treats a file as a module based on its file extension or a setting in package.json.

```javascript
<!-- in an HTML file -->
<script type="module" src="app.js"></script>
```

---

## 5. Modules Run In Strict Mode Automatically

Every ES module runs in strict mode by default with no opt in required at all unlike a plain script which needs an explicit use strict directive to get the same behavior.

![Strict mode comes built in](../images/js-es-modules/1789368844645-525077657.png)

*This matches the same strict mode behavior covered back in earlier topics on this and hoisting*

```javascript
// inside a module, this line behaves as strict mode automatically
function example() {
    console.log(this); // undefined, strict mode default applies here without any extra setup
}
example();
```

---

## 6. A Quick Preview Of Sharing Between Modules

A module shares specific pieces with other files using export and another module reaches those pieces using import and both get covered in full depth across the next several topics in this module.

```javascript
// mathUtils.js
export function add(a, b) {
    return a + b;
}

// app.js
// import { add } from "./mathUtils.js";
// console.log(add(2, 3)); // 5
```

> **This is only a preview for now**
> 
> The exact syntax and rules around export and import get their own dedicated topics right after this one and this section only shows the general shape.

---

## 7. this At The Top Level Of A Module

This connects directly back to the global this topic covered in an earlier module where top level this inside a genuine ES module was shown to be undefined rather than any kind of global object.

```javascript
// at the very top level of a module file
console.log(this); // undefined, exactly as covered in the global this topic
```

---

## 8. Modules Are Loaded Only Once

No matter how many other files import from the same module that module's code only actually runs a single time and every importer shares the exact same already executed result.

> 💡 **An Analogy For ES Modules**
> 
> An ES module is like a specialized department inside a large company. Other departments can request specific reports it produces but nobody outside that department can just wander into its internal meetings or grab whatever they want off its own desks directly.

---

## 9. Common Mistakes

- Forgetting to mark a script as a module and being surprised import and export don't work
- Assuming a variable declared at a module's top level is automatically visible to other files
- Expecting a module's code to rerun every time it's imported somewhere new
- Relying on non strict mode behavior inside a module that actually runs in strict mode automatically

---

## 10. Key Takeaways

- An ES module is a JavaScript file with its own private scope separate from every other file
- Modules solve the old problem of every plain script sharing one single global scope
- A variable stays private to its module unless it's specifically exported
- Every module runs in strict mode automatically with no opt in needed
- A module's code runs only once no matter how many other files import from it

