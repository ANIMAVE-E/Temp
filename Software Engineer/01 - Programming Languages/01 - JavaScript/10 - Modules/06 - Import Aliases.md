# Import Aliases

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-import-aliases

The as keyword appeared in passing across the last few topics and briefly renamed an export here and an import there without ever getting a topic focused entirely on it.

This topic covers import aliasing specifically and why it matters and a related but different kind of alias that build tools add on top of what the language itself provides.

![as gives an imported value a new local name](../images/js-import-aliases/1789369700499-816610936.png)

*The original export name never actually changes anywhere*

---

## 1. What An Import Alias Actually Is

An import alias uses the as keyword to give an imported value a different name inside the importing file than the one it was actually exported under.

> 💡 **What Is An Import Alias?**
> 
> An import alias is a local name chosen for an imported value using the as keyword and it's different from whatever name that value was originally exported as. The alias only affects how the current file refers to that value and nothing about the original module changes.

---

## 2. Renaming A Named Import

Writing as followed by a new name right after the original name inside the curly braces creates a named import alias.

```javascript
// import { add as sum } from "./mathUtils.js";

function add(a, b) { return a + b; }
let sum = add; // standing in for what the alias would give access to
console.log(sum(2, 3)); // 5
```

---

## 3. Resolving A Naming Collision

Two modules that both export something under the exact same name would collide if imported directly together and an alias on one or both sides resolves that conflict cleanly.

![A common and genuinely practical reason to reach for an alias](../images/js-import-aliases/1789369701381-751033583.png)

*Without an alias here the second import would simply overwrite the first*

```javascript
// import { format as formatDate } from "./dateUtils.js";
// import { format as formatCurrency } from "./currencyUtils.js";
// both modules exported something called format, aliasing keeps them apart
```

---

## 4. Aliasing For Clarity

An alias is also useful purely to make an imported name read more clearly in the context of the file using it even when there's no actual naming collision involved.

![A readability choice rather than a forced one](../images/js-import-aliases/1789369702888-781411034.png)

*A generic exported name doesn't always fit naturally into every file that imports it*

```javascript
// import { log as logError } from "./logger.js";
// using logError instead of the generic log makes its purpose clearer at every call site
```

---

## 5. Aliasing A Namespace Import

A namespace import covered back in the import topic is always given its own chosen name after as since there's no original export name to alias in the first place.

```javascript
// import * as mathUtils from "./mathUtils.js";
// the name mathUtils here is entirely chosen by the importing file
```

---

## 6. Default Imports Don't Need as At All

A default import already allows any local name without needing the as keyword at all since a default export was never tied to a specific fixed name to begin with.

```javascript
// import Calculator from "./Calculator.js";
// import MyCalc from "./Calculator.js"; // no as needed, any name already works
```

> **as only matters for named and namespace imports**
> 
> A default import already has full freedom over its local name, so as is not needed there. Writing import Logger as Log is a syntax error, but import { default as Log } from "./logger.js" is valid and gives the default export a local name through the named import form.

---

## 7. Path Aliases From Build Tools

A completely different kind of alias configured through a build tool or bundler rather than the JavaScript language itself shortens a long relative import path into something cleaner like a symbol prefixed shortcut.

![A build tool feature layered on top of plain imports](../images/js-import-aliases/1789369703803-686634976.png)

*This is not part of the JavaScript language specification itself*

```javascript
// without a path alias
// import { add } from "../../../utils/mathUtils.js";

// with a path alias configured in the build tool
// import { add } from "@/utils/mathUtils.js";
```

> 💡 **An Analogy For Aliases**
> 
> An import alias with as is like calling a colleague by a nickname just inside your own team meeting even though their official employee record uses their full legal name elsewhere. A build tool path alias is more like a shorter building address that the mail room understands internally even though it's not the postal service's real registered address.

---

## 8. Aliasing During A Re Export

The re exporting pattern covered back in the export topic can combine with as too and pulls something in from another module while immediately passing it back out under a completely different name.

```javascript
// export { add as sum } from "./mathUtils.js";
// this file forwards mathUtils.js's add export, renamed to sum for anyone importing from here
```

---

## 9. Common Mistakes

- Writing import Logger as Log, which is a syntax error, when import Log from or import { default as Log } from is what was meant
- Forgetting an alias only changes the local name and never the original export's actual name
- Confusing a language level import alias with a build tool's separately configured path alias
- Not aliasing two colliding imports and accidentally letting one silently overwrite the other

---

## 10. Key Takeaways

- An import alias uses as to give an imported value a different local name
- Aliases resolve naming collisions between two modules exporting the exact same name
- An alias can also just make an imported name read more clearly in its new context
- Default imports never need as since they already allow any local name
- A build tool path alias is a separate and unrelated feature that shortens long relative import paths

