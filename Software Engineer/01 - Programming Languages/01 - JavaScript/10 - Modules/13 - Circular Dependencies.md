# Circular Dependencies

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-circular-dependencies

A quick preview back in the require topic mentioned that two files requiring each other creates a genuinely tricky situation without explaining exactly why.

This topic finally explains that situation fully and covers what a circular dependency actually is and why require's caching keeps it from becoming an infinite loop and what to actually do about it.

![Two modules requiring each other forms a genuine cycle](../images/js-circular-dependencies/1789371271327-114165653.png)

*This is exactly what the term circular dependency describes*

---

## 1. What A Circular Dependency Actually Is

A circular dependency happens when two or more modules end up requiring each other either directly or through a longer chain and forms a loop rather than a simple straight line of dependencies.

> 💡 **What Is A Circular Dependency?**
> 
> A circular dependency is a situation where module A depends on module B while module B also depends on module A either directly or through a chain of other modules in between. The loop can be as short as two files or stretch across several.

---

## 2. Why It Doesn't Cause An Infinite Loop

require's caching behavior covered back in the require topic is exactly what prevents this from spinning forever since a module already in the middle of loading is never started a second time.

![The same caching mechanism from an earlier topic solves a much bigger problem here](../images/js-circular-dependencies/1789371272777-860830954.png)

*Without this exact behavior a circular require really would loop forever*

---

## 3. What Actually Gets Returned Instead

Because the module in the middle of loading is never restarted the second require simply receives whatever that module has exported so far and that's often an incomplete version rather than the fully finished one.

![An incomplete result rather than an error](../images/js-circular-dependencies/1789371272160-672856682.png)

*This partial result is the actual practical danger circular dependencies create*

```javascript
let cache = {};
let loading = {};

function fakeRequireA() {
    if (cache["a"]) return cache["a"];
    if (loading["a"]) return {}; // still loading, hands back whatever exists so far
    loading["a"] = true;
    let exportsA = { name: "moduleA" };
    cache["a"] = exportsA;
    return exportsA;
}

console.log(fakeRequireA()); // { name: 'moduleA' }
```

---

## 4. A Worked Example Of The Problem

Imagining a and b requiring each other shows exactly where the partial result becomes a genuine problem since whichever file finishes second ends up with an incomplete view of the other.

```javascript
// a.js
// const b = require("./b.js");
// module.exports.name = "a";
// module.exports.greet = function() { console.log("Hello from a"); };

// b.js
// const a = require("./a.js");
// console.log(a); // might only show { } here since a.js hasn't finished exporting yet
// module.exports.name = "b";

let simulatedA = {}; // standing in for what b.js would actually receive from a.js mid load
console.log(simulatedA); // {}
```

> **The exact result depends on the order everything loads in**
> 
> Whichever file gets required first usually ends up finishing its own exports before the second file even gets a chance to read them so the specific outcome of a circular dependency can be surprisingly order dependent.

---

## 5. How To Actually Fix It

Restructuring the code so the cycle simply doesn't exist anymore often by pulling shared logic out into a separate third module both files can depend on instead is the most reliable fix available.

![A real structural fix versus a workaround](../images/js-circular-dependencies/1789371273344-524042125.png)

*The workaround delays the problem rather than genuinely removing it*

```javascript
// instead of a.js and b.js requiring each other directly
// pull the shared piece into shared.js
// a.js requires shared.js, b.js requires shared.js, neither requires the other
```

---

## 6. A Workaround: Requiring Inside A Function

Moving a problematic require call from the top of a file into a function body delays it until that function is actually called and by that point the other module has usually finished loading completely.

```javascript
// b.js
// function useA() {
//     const a = require("./a.js"); // delayed until this function actually runs
//     a.greet();
// }
// module.exports.useA = useA;

function useALater() {
    console.log("a would be fully loaded by the time this actually runs");
}
useALater();
```

> 💡 **An Analogy For Circular Dependencies**
> 
> A circular dependency is like two coworkers each waiting on the other to finish their part of a report before starting their own. Someone eventually has to hand over whatever they have so far rather than waiting forever and that's exactly why the receiving side often ends up with an incomplete draft instead of the finished version.

---

## 7. Circular Dependencies In ES Modules

ES modules handle circular dependencies somewhat more gracefully than CommonJS through live bindings and an imported value can update automatically once the module that exported it finally finishes running rather than staying frozen as a snapshot from partway through loading.

```javascript
// a.js
// export let name = "a";
// import { setNameFromB } from "./b.js";

// b.js
// import { name } from "./a.js";
// console.log(name); // might briefly show an earlier value before a.js fully finishes
// this live binding still updates once a.js completes, unlike CommonJS's frozen snapshot

console.log("ES modules reduce but do not fully eliminate circular dependency issues");
```

---

## 8. Spotting A Circular Dependency Early

Noticing an imported value is unexpectedly empty or missing properties right after a fresh require or import is often the first practical sign a circular dependency is quietly happening somewhere in a project.

> **Mapping out the actual require or import graph helps**
> 
> Tracing exactly which files require or import which other files even just by hand for a small project usually reveals a circular dependency quickly once you know specifically what pattern to look for.

---

## 9. Common Mistakes

- Assuming a circular dependency always throws an obvious error instead of silently returning a partial result
- Not noticing a required value is missing properties simply because the circular load finished in an unexpected order
- Reaching for the requiring inside a function workaround as a permanent fix rather than a temporary patch
- Building a project structure that naturally creates cycles instead of designing shared logic into its own separate module

---

## 10. Key Takeaways

- A circular dependency happens when two or more modules end up depending on each other in a loop
- require's caching prevents an infinite loop but can hand back a partial result instead
- The specific outcome of a circular dependency often depends on the exact order files finish loading
- The most reliable fix is restructuring code so the cycle no longer exists
- Requiring inside a function is a workaround that delays the problem rather than genuinely solving it

