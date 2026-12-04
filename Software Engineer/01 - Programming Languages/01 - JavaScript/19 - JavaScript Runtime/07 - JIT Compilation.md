# JIT Compilation

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-jit-compilation

The interpreter in the previous topic runs code directly but mentioned that frequently run code eventually gets handled differently through further optimization.

JIT compilation is exactly that further optimization since it compiles specific pieces of code into faster machine code while the program is already running rather than needing a separate build step beforehand.

![JIT compilation happens while the program is already running](../images/js-jit-compilation/1789456264947-808017556.png)

*This is a fundamentally different timing than traditional ahead of time compilation*

---

## 1. What JIT Compilation Actually Means

JIT stands for just in time and it describes compiling code during execution itself rather than compiling everything upfront before the program ever starts running at all.

> 💡 **What Is JIT Compilation?**
> 
> JIT compilation stands for just in time compilation and it means compiling specific pieces of code into faster machine code while a program is already running. V8 starts by interpreting code and then compiles frequently run functions further once it detects they're worth the extra optimization effort.

---

## 2. How V8 Decides What To Compile Further

V8 monitors how often each function actually runs and once a function crosses a certain threshold of repeated calls it becomes a genuine candidate for further compilation into faster machine code.

![V8 watches execution frequency to decide what deserves further compilation](../images/js-jit-compilation/1789456265813-664544931.png)

*Only genuinely hot functions receive this extra optimization effort*

```javascript
function square(n) {
    return n * n;
}
for (let i = 0; i < 100000; i++) {
    square(i); // running this many times makes it a strong candidate for JIT compilation
}
console.log("loop finished");
```

---

## 3. TurboFan V8's Optimizing Compiler

TurboFan is V8's own optimizing compiler and it takes a function Ignition has already identified as hot and produces highly optimized machine code specifically tailored to how that function has actually been used.

![TurboFan produces highly optimized machine code for hot functions](../images/js-jit-compilation/1789456266432-892030657.png)

*This machine code runs noticeably faster than the interpreted version*

---

## 4. Optimizations Rely On Assumptions

TurboFan's optimized code often assumes something specific about how a function has been called such as always receiving the same type of argument which lets it skip checks a fully general version would otherwise need.

```javascript
function add(a, b) {
    return a + b;
}
for (let i = 0; i < 100000; i++) {
    add(1, 2); // always called with numbers, letting V8 optimize specifically for that pattern
}
console.log("loop finished");
```

---

## 5. Deoptimization When Assumptions Break

If a genuinely optimized function is later called in a way that breaks its underlying assumption V8 deoptimizes it falling back to the slower interpreted version to stay correct.

![A broken assumption triggers deoptimization back to the interpreter](../images/js-jit-compilation/1789456266997-189342081.png)

*Correctness always wins over keeping an invalid optimization active*

> **Inconsistent Argument Types Hurt Performance**
> 
> Calling the same function with wildly different argument types across different calls can repeatedly trigger deoptimization which is exactly why keeping a function's usage pattern consistent tends to help real world performance.

---

## 6. Why This Matters For Writing Real Code

Understanding JIT compilation explains why a function's performance can genuinely improve the more consistently it's actually used which is a real practical reason to favor predictable consistent code patterns.

> 💡 **An Analogy For JIT Compilation**
> 
> JIT compilation is like a delivery route that starts out being planned turn by turn in real time but eventually gets a fully optimized fixed route once the same trip has been made often enough to be worth the extra planning effort.

---

## 7. A Tiered Approach

V8 actually applies several progressively more aggressive levels of optimization rather than jumping straight from interpreting directly to TurboFan's most aggressive output in one single step.

- Ignition interprets code first providing a fast baseline start
- A moderately hot function gets a lighter faster tier of optimization
- A genuinely hot function eventually reaches TurboFan's most aggressive optimization tier

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| JIT compilation | compiling code into machine code while the program is already running |
| TurboFan | V8's optimizing compiler producing highly optimized machine code |
| Hot function | a function called often enough to become worth further optimizing |
| Deoptimization | falling back to the interpreter when an optimization's assumption breaks |

---

## 9. Common Mistakes

- Assuming every single function automatically gets fully optimized machine code
- Calling the same function with wildly inconsistent argument types across many calls
- Forgetting deoptimization can genuinely happen and isn't just a rare theoretical edge case
- Confusing JIT compilation's real time timing with traditional ahead of time compilation

---

## 10. Key Takeaways

- JIT compilation compiles specific code into machine code while the program runs
- V8 monitors execution frequency to decide what's genuinely worth optimizing further
- TurboFan is V8's optimizing compiler producing this highly optimized machine code
- Optimized code relies on assumptions that can break and trigger deoptimization
- Consistent function usage patterns genuinely help real world JIT performance

