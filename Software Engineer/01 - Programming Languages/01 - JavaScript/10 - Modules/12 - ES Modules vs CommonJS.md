# ES Modules vs CommonJS

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules-vs-commonjs

Every earlier topic in this module introduced ES modules and CommonJS separately and occasionally mentioned a difference in passing without ever placing them fully side by side.

This topic finally does exactly that and compares both systems directly across every meaningful dimension covered piecemeal throughout the rest of this module.

![Two genuinely different module systems coexisting in modern JavaScript](../images/js-es-modules-vs-commonjs/1789371049182-194632649.png)

*Both remain common enough that recognizing each one on sight matters*

---

## 1. A Full Syntax Comparison

> 💡 **What Actually Makes Them Different?**
> 
> ES modules and CommonJS differ in syntax and in how and when they load code and in how predictable their imports and exports are before the code ever runs. Every section in this topic walks through one of those specific differences in turn.

The most visible difference is syntax itself since ES modules use import and export while CommonJS uses require and module.exports for the exact same underlying goal.

![Two completely different vocabularies for the same idea](../images/js-es-modules-vs-commonjs/1789371050119-563231328.png)

*Recognizing which syntax a file uses is usually the fastest way to tell the two apart*

```javascript
// ES module style
// import { add } from "./mathUtils.js";
// export function add(a, b) { return a + b; }

// CommonJS style
// const { add } = require("./mathUtils.js");
// module.exports.add = function(a, b) { return a + b; };

console.log("both styles accomplish the same goal with different syntax");
```

---

## 2. Synchronous Versus Asynchronous Loading

require loads a module synchronously and blocks execution right at that line while ES modules are designed around asynchronous loading even though a browser or Node.js often handles that asynchronous work behind the scenes.

![A fundamentally different loading philosophy](../images/js-es-modules-vs-commonjs/1789371050749-797830514.png)

*This connects directly back to the require topic and the dynamic import topic covered earlier*

---

## 3. Static Versus Dynamic Structure

An ES module's import and export statements must sit at the top level and are fixed before any code actually runs while a CommonJS require call is a genuine function call that can appear anywhere and only gets resolved while the code is running.

![Knowable ahead of time versus only knowable at runtime](../images/js-es-modules-vs-commonjs/1789371137482-200385056.png)

*This static structure is exactly what enables the tooling benefits covered in the next section*

---

## 4. Why ES Modules Enable Better Tooling

Because an ES module's imports and exports are fixed and analyzable without ever running the code build tools can figure out exactly what's actually used and strip out the rest using a technique commonly called tree shaking.

> **This is genuinely difficult to do reliably with CommonJS**
> 
> Since a require call can happen conditionally or with a dynamically built path a tool can't always be fully certain what a CommonJS file will actually require without running it and that makes aggressive dead code elimination much harder to apply safely.

---

## 5. Strict Mode Behavior

Every ES module runs in strict mode automatically with no opt in required while a CommonJS file behaves like a regular script and needs its own explicit use strict directive to get that same behavior.

```javascript
// inside an ES module, this needs no setup at all
function example() {
    console.log(this); // undefined automatically
}

// inside a CommonJS file without "use strict", regular non strict rules would apply instead
console.log("strict mode requires an explicit opt in outside of ES modules");
```

---

## 6. File Extensions And Configuration

Node.js typically decides which system a file uses based on its extension using mjs for ES modules and cjs for CommonJS or a type field set inside package.json when a file simply uses the plain js extension.

| Signal | What It Tells Node.js |
|---|---|
| .mjs extension | Treat this specific file as an ES module |
| .cjs extension | Treat this specific file as CommonJS |
| type module in package.json | Treat every plain .js file in this project as an ES module by default |

---

## 7. Mixing The Two Together

CommonJS cannot use import directly and an ES module cannot use require directly though Node.js does provide limited interop allowing an ES module to import certain CommonJS modules under specific conditions.

> 💡 **An Analogy For The Two Systems**
> 
> ES modules and CommonJS are like two different but related languages spoken in overlapping communities. Someone fluent in one can usually understand roughly what the other means but the actual words and grammar simply don't mix together directly without some kind of translation happening in between.

---

## 8. Which One Should You Actually Use

New JavaScript projects generally reach for ES modules by default today while CommonJS remains common mainly in older Node.js codebases and certain configuration files that predate the newer standard.

---

## 9. Common Mistakes

- Mixing require and import in the same file without understanding Node.js's interop rules
- Assuming CommonJS supports the exact same tree shaking benefits ES modules offer
- Forgetting a CommonJS file needs its own explicit use strict directive that ES modules never require
- Confusing which file extension or package.json setting actually controls which module system applies

---

## 10. Key Takeaways

- ES modules use import and export while CommonJS uses require and module.exports
- require loads synchronously while ES modules are built around asynchronous loading
- ES module imports and exports are static and analyzable ahead of time while require calls are only knowable at runtime
- That static structure is what enables tree shaking and other build tool optimizations for ES modules
- New projects generally default to ES modules today while CommonJS remains common in older Node.js code

