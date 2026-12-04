# Interpreter

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-interpreter

The AST in the previous topic is a structured tree but that tree alone doesn't actually run anything on its own.

An interpreter is what actually takes that tree and starts running the program it represents and this topic looks specifically at V8's own interpreter called Ignition.

![An interpreter reads code and runs it directly](../images/js-interpreter/1789456174766-922833233.png)

*This is what actually turns a static AST into a running program*

---

## 1. What An Interpreter Actually Does

An interpreter reads a program's structured representation and executes it directly step by step without producing a separate translated version first.

> 💡 **What Is An Interpreter?**
> 
> An interpreter is a program that reads code's structured representation and executes it directly statement by statement. It starts running a program quickly since it doesn't need a separate translation step first though this comes at some cost to raw execution speed compared to fully optimized compiled code.

---

## 2. Interpreting Versus Compiling

An interpreter runs code directly while a compiler translates code into a different form first and then runs that translated version and V8 actually uses a genuine mix of both approaches together.

![Interpreting and compiling are two genuinely different execution strategies](../images/js-interpreter/1789456175583-497681109.png)

*V8 actually combines both approaches rather than choosing only one*

| Approach | Trade Off |
|---|---|
| Pure interpreting | starts running almost immediately but tends to run slower overall |
| Pure compiling | takes longer to start but the resulting code often runs faster |

---

## 3. Ignition V8's Own Interpreter

Ignition is V8's interpreter and it converts the AST into a more compact form called bytecode before actually interpreting that bytecode directly.

![Ignition converts the AST into bytecode then interprets it](../images/js-interpreter/1789456176179-894592579.png)

*Bytecode is covered in its own dedicated topic later in this module*

```javascript
function add(a, b) {
    return a + b;
}
console.log(add(2, 3)); // Ignition interprets this function's bytecode to actually produce this result
```

---

## 4. Why Starting With An Interpreter Makes Sense

Most code in a typical program only runs once or a handful of times which means the fast startup an interpreter provides matters more for that code than squeezing out maximum raw execution speed.

![An interpreter trades some execution speed for a much faster start](../images/js-interpreter/1789456176749-698022981.png)

*This tradeoff makes sense for code that only runs a small number of times*

> **Not Every Function Needs To Be Fast**
> 
> A function called once during a page's initial setup rarely benefits from heavy optimization since the cost of optimizing it would likely exceed any actual time saved running it just once.

---

## 5. Hot Code Gets Handled Differently

Code that runs repeatedly such as a function called thousands of times inside a loop is exactly the kind of code V8's compiler covered later in this module steps in to optimize further.

```javascript
function square(n) {
    return n * n;
}
for (let i = 0; i < 100000; i++) {
    square(i); // called this many times this function becomes a strong candidate for further optimization
}
console.log("loop finished");
```

> 💡 **An Analogy For An Interpreter**
> 
> An interpreter is like a live translator repeating each sentence aloud as a speech happens in real time rather than translating the whole speech in advance. It gets started immediately even though a pre translated script might ultimately read more smoothly.

---

## 6. Interpreters Existed Before JIT Compilation Was Common

Early JavaScript engines relied purely on interpreting without any further optimization at all which made JavaScript noticeably slower until modern engines like V8 introduced the mixed approach covered throughout this topic.

- Early engines interpreted code with no further optimization step at all
- This made JavaScript feel notably slower compared to natively compiled languages
- Modern engines like V8 combine interpreting with further optimization to close that gap significantly

---

## 7. Where This Fits In The Bigger Picture

Parsing produces an AST the interpreter runs that AST as bytecode and the next two topics in this module cover exactly how V8's compiler steps in afterward to optimize the code that genuinely needs it.

```javascript
console.log("parsing then interpreting then optional further compilation is the full pipeline this module has been building toward");
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Interpreter | executes code directly without a separate translation step first |
| Ignition | V8's own interpreter converting the AST into bytecode |
| Startup speed | an interpreter's main advantage over a pure compiler |
| Hot code | frequently run code eventually handled by further optimization |

---

## 9. Common Mistakes

- Assuming V8 only interprets code and never compiles anything at all
- Forgetting an interpreter trades some raw speed for a much faster startup
- Not realizing most code in a typical program only runs a handful of times
- Confusing Ignition specifically with V8's separate optimizing compiler

---

## 10. Key Takeaways

- An interpreter executes code directly without a separate translation step
- V8 actually combines interpreting and compiling rather than using only one
- Ignition is V8's interpreter which converts the AST into bytecode first
- An interpreter's fast startup suits code that only runs a small number of times
- Frequently run code gets handled differently by further optimization

