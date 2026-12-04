# Runtime

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-runtime

The last two topics covered engines and V8 specifically which handle parsing compiling and executing raw JavaScript code.

A runtime is the broader environment built around an engine and this topic looks at exactly what that extra layer adds and why the same JavaScript code can behave differently in a browser versus in Node.

![A runtime is the engine plus everything surrounding it](../images/js-runtime/1789455906537-316161714.png)

*This extra layer is exactly what varies between a browser and Node*

---

## 1. The Engine Versus The Runtime

The engine itself only understands the JavaScript language as defined by ECMAScript while the runtime built around it adds everything else like the DOM timers or file system access.

> 💡 **What Is A JavaScript Runtime?**
> 
> A JavaScript runtime is the complete environment a program actually executes in and combines the engine itself with additional APIs the engine alone doesn't provide. A browser runtime adds the DOM and Web APIs while the Node runtime adds file system access and other server side capabilities.

![The engine handles the language while the runtime adds everything around it](../images/js-runtime/1789455907327-630728637.png)

*This extra layer is exactly what a runtime actually contributes*

---

## 2. The Browser Runtime

A browser runtime combines its JavaScript engine with the DOM and a whole family of Web APIs covered earlier in this course such as fetch and localStorage.

![The browser runtime layers the DOM and Web APIs on top of V8](../images/js-runtime/1789455907927-414961.png)

*Neither the DOM nor Web APIs are actually part of the engine itself*

```javascript
console.log(typeof document); // undefined in Node since document comes from the browser runtime not the engine itself
```

---

## 3. The Node Runtime

The Node runtime combines V8 with libuv handling asynchronous I O along with a large set of Node's own core modules like fs and path that a browser doesn't provide at all.

![The Node runtime layers libuv and core modules on top of V8](../images/js-runtime/1789455908477-68767511.png)

*This is exactly why file system access works in Node but not a browser*

```javascript
const fs = require("fs");
console.log(typeof fs.readFile); // fs comes from the Node runtime not from JavaScript itself
```

---

## 4. Why The Same Code Behaves Differently

Code relying on a runtime specific feature like document or fs simply won't work in the other environment even though both environments run the exact same underlying V8 engine.

```javascript
function detectEnvironment() {
    if (typeof window !== "undefined") return "browser";
    if (typeof process !== "undefined" && process.versions && process.versions.node) return "node";
    return "unknown";
}
console.log(detectEnvironment());
```

> **The Core Language Stays Consistent**
> 
> Features that are genuinely part of the language itself like closures classes and promises work identically everywhere since they come from the shared engine rather than from either runtime's own additional layer.

---

## 5. Other Runtimes Beyond Browsers And Node

Node isn't the only server side JavaScript runtime since alternatives like Deno and Bun also exist each combining a JavaScript engine with their own particular set of additional APIs and design choices.

| Runtime | Built Around |
|---|---|
| A browser | V8 SpiderMonkey or JavaScriptCore plus the DOM and Web APIs |
| Node.js | V8 plus libuv and Node's own core modules |
| Deno | V8 plus its own security focused runtime APIs |
| Bun | JavaScriptCore plus its own fast runtime APIs |

> 💡 **An Analogy For A Runtime**
> 
> A JavaScript runtime is like a fully furnished apartment built around a shared building's core structure. The building itself provides the same basic framework everywhere while each individual apartment adds its own specific rooms and fixtures on top of it.

---

## 6. Global Objects Differ Between Runtimes

The global object itself is named differently and shaped differently depending on the runtime since a browser exposes window while Node exposes global each carrying that specific runtime's own additional capabilities.

```javascript
console.log(typeof globalThis); // globalThis works consistently across every runtime unlike window or global specifically
```

---

## 7. Writing Environment Aware Code

Code genuinely meant to run in multiple environments needs to check for runtime specific features before using them rather than simply assuming any one particular runtime is guaranteed to be present.

```javascript
function readFileOrFetch(source) {
    if (typeof window !== "undefined") return "would use fetch in a browser";
    if (typeof process !== "undefined") return "would use fs in Node";
    return "unknown environment";
}
console.log(readFileOrFetch("data.json"));
```

---

## 8. A Quick Reference Table

| Layer | Provides |
|---|---|
| The engine | parsing compiling and executing the JavaScript language itself |
| A browser runtime | the DOM and Web APIs like fetch and localStorage |
| The Node runtime | core modules like fs and path along with libuv |
| Core language features | work identically everywhere since they come from the engine |

---

## 9. Common Mistakes

- Assuming every JavaScript API is part of the language itself rather than a specific runtime
- Writing code that assumes document exists without checking the actual environment first
- Forgetting Node and a browser share the same engine but genuinely different runtime layers
- Overlooking that other runtimes like Deno and Bun exist beyond just browsers and Node

---

## 10. Key Takeaways

- A runtime combines an engine with additional environment specific APIs
- A browser runtime adds the DOM and Web APIs on top of its engine
- The Node runtime adds libuv and core modules like fs on top of V8
- Code relying on a runtime specific feature won't work in a different runtime
- Core language features work identically everywhere since they come from the shared engine

