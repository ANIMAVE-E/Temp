# Bytecode

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-bytecode

Ignition in the interpreter topic was described as converting the AST into bytecode before actually interpreting it directly.

This topic looks specifically at what bytecode actually is and why V8 introduces this extra intermediate step rather than interpreting the AST directly or jumping straight to machine code.

![Bytecode sits between an AST and actual machine code](../images/js-bytecode/1789456348336-456902563.png)

*It's a compact intermediate representation designed for fast interpretation*

---

## 1. What Bytecode Actually Is

Bytecode is a compact low level instruction format that's simpler than an AST but still not the raw machine code a processor directly understands.

> 💡 **What Is Bytecode?**
> 
> Bytecode is a compact intermediate instruction format sitting between an AST and actual machine code. Ignition converts a function's AST into bytecode and then interprets that bytecode directly which is faster and more memory efficient than working with the full tree structure repeatedly.

---

## 2. Where Bytecode Fits In The Pipeline

Source code becomes an AST through parsing that AST becomes bytecode through Ignition and only a genuinely hot function's bytecode eventually becomes real machine code through TurboFan.

![Source code moves through AST then bytecode then possibly machine code](../images/js-bytecode/1789456349150-28283731.png)

*Each stage transforms the code into a progressively more efficient form*

```javascript
function greet(name) {
    return "hello " + name;
}
console.log(greet("Maya")); // this function's AST became bytecode which Ignition actually interpreted to produce this
```

---

## 3. Why Bytecode Exists At All

Bytecode is smaller and simpler to work with than a full AST which lets Ignition interpret it quickly without needing to repeatedly walk a large tree structure for every single execution.

![Bytecode's compact size makes fast interpretation possible](../images/js-bytecode/1789456349715-381712922.png)

*This is exactly why V8 introduces this extra intermediate step at all*

---

## 4. Bytecode Is Not Machine Code

Bytecode still needs Ignition to interpret it and isn't something a processor can execute directly the way genuine machine code produced by TurboFan actually can.

![Bytecode and machine code are two genuinely different representations](../images/js-bytecode/1789456350331-391055228.png)

*Only machine code runs directly on the processor without any further interpretation*

| Representation | Who Runs It |
|---|---|
| Bytecode | interpreted by Ignition rather than run directly by the processor |
| Machine code | run directly by the processor itself with no interpretation needed |

---

## 5. Bytecode Is Portable Across Machines

Since bytecode isn't tied to any specific processor architecture the exact same bytecode can be interpreted consistently regardless of what hardware the engine happens to be running on.

> **Machine Code Is Architecture Specific**
> 
> Unlike bytecode actual machine code is tied to a specific processor architecture which is exactly why TurboFan only compiles bytecode into machine code for the specific machine currently running that program.

---

## 6. You Can Inspect Bytecode Directly

Node itself can be run with a special flag that prints out the actual bytecode V8 generates for a given piece of code which makes this otherwise invisible intermediate step genuinely visible.

```javascript
console.log("running node with --print-bytecode reveals the actual bytecode V8 generates for a script");
```

> 💡 **An Analogy For Bytecode**
> 
> Bytecode is like a detailed shorthand set of instructions rather than either a full narrative description or a finished physical product. It's compact enough to work through quickly while still needing someone to actually carry out each individual instruction.

---

## 7. Bytecode Also Saves Memory

Holding a compact bytecode representation in memory takes noticeably less space than keeping a full AST around for every single function which matters a lot for a program containing many rarely used functions.

```javascript
console.log("a compact bytecode representation uses far less memory than keeping every function's full AST around");
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Bytecode | a compact intermediate format between an AST and machine code |
| Produced by | Ignition converting a function's parsed AST |
| Interpreted by | Ignition itself rather than run directly by the processor |
| Portability | not tied to any specific processor architecture |

---

## 9. Common Mistakes

- Confusing bytecode with actual machine code a processor can run directly
- Assuming every function's bytecode automatically becomes machine code
- Forgetting bytecode exists specifically to make interpretation faster and more efficient
- Overlooking that bytecode itself is portable across different processor architectures

---

## 10. Key Takeaways

- Bytecode is a compact intermediate format between an AST and machine code
- Ignition converts a function's AST into bytecode and then interprets it directly
- Bytecode makes interpretation faster than repeatedly walking a full AST would be
- Bytecode still needs interpretation and isn't run directly by the processor
- Only a genuinely hot function's bytecode eventually becomes real machine code

