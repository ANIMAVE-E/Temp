# Machine Code

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-machine-code

Bytecode in the previous topic sits between the AST and something even lower level that a processor can actually run directly.

Machine code is exactly that lowest level representation and this topic completes the full pipeline this module has been building up from source code all the way down to what the processor genuinely executes.

![Machine code is what a processor executes directly](../images/js-machine-code/1789456433810-42489532.png)

*This is the final and lowest level stage in the entire pipeline*

---

## 1. What Machine Code Actually Is

Machine code is the raw binary instructions a specific processor can execute directly without needing any further interpretation or translation at all.

> 💡 **What Is Machine Code?**
> 
> Machine code is the lowest level representation of a program and is made up of raw binary instructions a specific processor can execute directly. It's the final stage of V8's pipeline produced by TurboFan compiling a hot function's bytecode into instructions tailored to the exact processor running it.

---

## 2. The Complete Pipeline

Source code becomes an AST through parsing that AST becomes bytecode through Ignition and a genuinely hot function's bytecode finally becomes real machine code through TurboFan.

![Machine code is the final stage of the complete pipeline](../images/js-machine-code/1789456434633-427591911.png)

*Every earlier topic in this module built up to this exact final step*

```javascript
function square(n) {
    return n * n;
}
for (let i = 0; i < 100000; i++) {
    square(i); // called often enough that this function's bytecode may become real machine code
}
console.log("loop finished");
```

---

## 3. TurboFan Produces Machine Code

TurboFan is specifically the piece of V8 responsible for compiling a hot function's bytecode into genuine machine code tailored to the exact processor architecture the program is currently running on.

![TurboFan compiles hot bytecode into real machine code](../images/js-machine-code/1789456435183-56649495.png)

*This is the exact same TurboFan covered back in the JIT compilation topic*

---

## 4. Why Machine Code Runs So Much Faster

Machine code runs directly on the processor with no interpretation step left at all which is exactly why a hot function compiled all the way down to machine code runs noticeably faster than its interpreted bytecode version.

![Machine code needs no further interpretation at all](../images/js-machine-code/1789456435732-734552607.png)

*This is exactly why it runs faster than the bytecode version*

> **Not Every Function Reaches This Stage**
> 
> Most functions in a typical program run too few times to ever justify the cost of compiling all the way down to machine code which is exactly why V8's tiered approach reserves this final step specifically for genuinely hot code.

---

## 5. Machine Code Is Tied To A Specific Architecture

Unlike the portable bytecode covered in the previous topic machine code is tied to a specific processor architecture which is exactly why the same bytecode can produce different machine code on different machines.

| Representation | Portability |
|---|---|
| Bytecode | portable across different processor architectures |
| Machine code | tied to the specific processor architecture it was compiled for |

---

## 6. Bringing The Whole Module Together

Every topic in this module connects directly since parsing produces an AST Ignition interprets that AST as bytecode and TurboFan eventually compiles genuinely hot bytecode all the way down into this exact machine code.

> 💡 **An Analogy For Machine Code**
> 
> Machine code is like a finished manufactured product ready to be used immediately rather than a set of assembly instructions someone still has to follow. Every earlier stage in this module was really just building toward eventually producing this final usable form.

---

## 7. Deoptimization Can Discard Machine Code

Connecting back to the JIT compilation topic even machine code isn't permanent since deoptimization discards it entirely and falls back to the interpreted bytecode version when an optimization's assumption turns out wrong.

```javascript
console.log("deoptimization discards machine code entirely and falls back to interpreted bytecode when needed");
```

---

## 8. A Quick Reference Table

| Stage | Produces |
|---|---|
| Parsing | an AST representing the code's grammatical structure |
| Ignition | bytecode interpreted directly without full machine compilation |
| TurboFan | machine code for genuinely hot functions specifically |
| Machine code | the final form the processor actually executes directly |

---

## 9. Common Mistakes

- Assuming every function in a program eventually becomes machine code
- Confusing machine code's architecture specific nature with bytecode's portability
- Forgetting machine code is the literal final stage of the entire pipeline this module covered
- Not connecting TurboFan back to the exact same optimizing compiler from the JIT compilation topic

---

## 10. Key Takeaways

- Machine code is the raw binary instructions a processor executes directly
- It's the final stage of V8's pipeline produced by TurboFan for genuinely hot functions
- Machine code runs faster than bytecode since no interpretation step remains at all
- Unlike bytecode machine code is tied to a specific processor architecture
- This entire module built up the complete pipeline from source code down to machine code

