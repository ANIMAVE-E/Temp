# Dynamic Import

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-dynamic-import

Every import covered so far in this module has been static and sits at the top of a file and gets resolved before any of that file's actual code runs.

Dynamic import works completely differently and loads a module on demand from anywhere inside a program's actual running logic. This topic covers exactly how it works and where it genuinely earns its place.

![Dynamic import loads a module while code is already executing](../images/js-dynamic-import/1789369878444-503802724.png)

*It behaves like a regular function call rather than a special top level statement*

---

## 1. What Dynamic import Actually Is

Dynamic import calls import as if it were a function and passes a module path to get back a promise that eventually resolves to that module.

> 💡 **What Is Dynamic Import?**
> 
> Dynamic import is a function like call to import that loads a module at runtime and returns a promise resolving to that module's contents. Unlike static import it can be written anywhere ordinary code is allowed to appear and not just at the top level of a file.

---

## 2. Basic Syntax

Calling import with a path returns a promise that's resolved using then or awaited inside an async function exactly like any other promise covered in a later module.

```javascript
// import("./mathUtils.js").then(function(module) {
//     console.log(module.add(2, 3));
// });

Promise.resolve({ add: (a, b) => a + b }).then(function(module) {
    console.log(module.add(2, 3)); // 5, standing in for what a dynamic import would resolve to
});
```

---

## 3. Static Import Versus Dynamic Import

Static import always sits at the top level of a file and gets resolved before anything else runs while dynamic import is a real expression that can run anywhere and whenever the program actually decides to call it.

![Two fundamentally different loading moments](../images/js-dynamic-import/1789369879220-535715475.png)

*This difference is exactly why dynamic import enables patterns static import simply cannot*

```javascript
function loadFeature(condition) {
    if (condition) {
        // import("./feature.js"); // only runs when this specific branch is reached
        console.log("feature would load here");
    }
}

loadFeature(true);
```

---

## 4. Using await With Dynamic Import

Inside an async function awaiting a dynamic import reads almost identically to a static import while still only running exactly when that line of code is actually reached.

```javascript
async function loadAndUse() {
    // let module = await import("./mathUtils.js");
    let module = await Promise.resolve({ add: (a, b) => a + b });
    console.log(module.add(2, 3)); // 5
}

loadAndUse();
```

---

## 5. What A Dynamic Import Resolves To

A dynamic import's promise resolves to the module's entire namespace object and gives access to every named export and the default export the exact same way a namespace import does for static imports.

![The resolved value looks just like a namespace import](../images/js-dynamic-import/1789369880570-89301216.png)

*Named exports and default exports are both reachable off this same resolved object*

```javascript
// let module = await import("./mathUtils.js");
// module.add(2, 3); // a named export
// module.default; // the default export, if that module has one
```

---

## 6. Real Use Cases

Dynamic import genuinely earns its place whenever loading something upfront would be wasteful such as a feature most users never trigger or a module chosen based on a runtime condition.

![The realistic situations dynamic import solves well](../images/js-dynamic-import/1789369879854-477155739.png)

*Static import simply cannot achieve any of these on its own*

| Use Case | Why Dynamic Import Fits |
|---|---|
| A rarely used feature | Avoids loading code most visitors never actually trigger |
| Code splitting a large app | Breaks one big bundle into smaller pieces loaded only when needed |
| Conditional module choice | Picks which specific module to load based on runtime logic |

> **This is exactly what code splitting means in practice**
> 
> Modern build tools automatically create separate loadable chunks around dynamic import calls and that's the actual mechanism behind the term code splitting used constantly across modern frontend tooling.

---

## 7. Dynamic Import Can Appear Anywhere

Unlike static import a dynamic import call can be written inside a function or inside a conditional block or in response to any runtime event since it's genuinely just an ordinary expression.

> 💡 **An Analogy For Dynamic Import**
> 
> Static import is like packing every item you might conceivably need before leaving the house whether you end up using it or not. Dynamic import is like stopping at a store along the way and picking something up only the exact moment you actually realize you need it.

---

## 8. Handling A Failed Dynamic Import

Because a dynamic import returns a promise a failed load such as a missing file or a network error can be caught the exact same way any other rejected promise is handled.

```javascript
async function loadFeature() {
    try {
        // let module = await import("./missingFile.js");
        let module = await Promise.reject(new Error("Module not found"));
        console.log(module);
    } catch (error) {
        console.log("Failed to load: " + error.message);
    }
}

loadFeature(); // Failed to load: Module not found
```

---

## 9. Common Mistakes

- Using dynamic import everywhere out of habit when a plain static import would already be simpler
- Forgetting a dynamic import returns a promise and needs then or await to actually use its result
- Expecting a dynamic import to behave like a synchronous statement that blocks the next line
- Overlooking that a dynamic import resolves to the whole module namespace rather than one single value directly

---

## 10. Key Takeaways

- Dynamic import calls import as a function and returns a promise resolving to a module
- It can appear anywhere in code unlike static import which must sit at the top level
- await works with dynamic import exactly like it does with any other promise
- The resolved value is the module's full namespace object including named and default exports
- Dynamic import fits code splitting and conditional loading and rarely used features especially well

