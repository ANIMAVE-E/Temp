# Parser

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-parser

The last three topics covered engines runtimes and V8 at a fairly broad level without looking at what actually happens the instant raw source code first reaches the engine.

Parsing is exactly that first step since it's the process of reading raw JavaScript text and turning it into a structured representation the rest of the engine can actually work with.

![The parser reads raw text and produces a structured representation](../images/js-parser/1789455992318-209976862.png)

*This is the very first thing that happens to any JavaScript source file*

---

## 1. Parsing Is The First Stage

Before any code can run at all the engine's parser has to read through the entire source text and confirm it actually follows valid JavaScript syntax.

> 💡 **What Is Parsing?**
> 
> Parsing is the process of reading raw source code text and converting it into a structured representation the engine can actually work with. It's the very first stage every JavaScript file goes through and happens before any compilation or execution can begin.

![Parsing is the very first stage before compilation and execution](../images/js-parser/1789455993178-838099565.png)

*Nothing else in the engine can happen until parsing finishes*

---

## 2. Tokenizing Comes First

Before building any larger structure the parser first breaks source code into individual tokens such as keywords identifiers operators and literal values.

![Tokenizing breaks source code into individual meaningful pieces](../images/js-parser/1789455993744-885369540.png)

*Each token is classified by exactly what kind of piece it actually is*

```javascript
let source = "let x = 5;";
console.log(source.split(" ")); // a crude illustration of breaking code into separate pieces
```

---

## 3. What The Parser Actually Produces

The parser's output is a tree shaped structure representing the code's grammatical structure which the very next topic in this module covers in much greater depth.

```javascript
console.log("parsing turns flat source text into a tree shaped structure the engine can actually navigate");
```

---

## 4. A Syntax Error Happens During Parsing

Code that isn't valid JavaScript at all fails right during this parsing stage which is exactly why a SyntaxError happens before a single line of the program has actually run.

![Invalid syntax fails immediately during parsing](../images/js-parser/1789455994310-363170792.png)

*A SyntaxError happens before any code execution begins at all*

```javascript
try {
    eval("let x = ;"); // deliberately invalid syntax
} catch (err) {
    console.log(err.name); // SyntaxError thrown during parsing itself
}
```

> **This Is Why A Syntax Error Can Break An Entire File**
> 
> Since parsing happens before execution a single syntax error anywhere in a file prevents literally everything in that file from running rather than just the specific broken line.

---

## 5. Parsing The Whole File Before Running Anything

The engine generally parses an entire script before executing any of it which connects directly back to hoisting covered earlier in this course since function and variable declarations are already known before the first line actually runs.

```javascript
console.log(typeof laterDeclaredFunction); // function, since parsing already found this declaration
function laterDeclaredFunction() {
    return "hello";
}
```

> 💡 **An Analogy For Parsing**
> 
> Parsing is like proofreading an entire document for grammatical structure before anyone starts actually reading it aloud. Any sentence that's fundamentally broken gets caught during that proofreading pass rather than midway through the reading itself.

---

## 6. Lazy Parsing For Performance

Modern engines don't always fully parse every single function in detail up front since a function that's never actually called can be parsed only shallowly at first and fully parsed later if it's eventually invoked.

- A full parse builds a complete detailed structure for a piece of code
- A lazy or shallow parse only checks that the code is syntactically valid without fully processing it yet
- This tradeoff speeds up loading a large script that contains many functions never actually called

---

## 7. Parsing Handles Comments And Whitespace Too

Comments and most whitespace carry no meaning for actual execution and the parser discards them during this stage which is exactly why formatting and comments never affect a program's actual behavior.

```javascript
function add(a, b) {
    // this comment and the extra spacing below are both discarded during parsing
    return    a + b;
}
console.log(add(2, 3));
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Tokenizing | breaking source code into individual meaningful pieces |
| Parsing | reading source code and producing a structured representation |
| SyntaxError | thrown when code fails to parse as valid JavaScript |
| Lazy parsing | a performance optimization skipping full detail for code not yet called |

---

## 9. Common Mistakes

- Assuming a syntax error only affects the specific broken line rather than the whole file
- Forgetting parsing happens entirely before any code execution begins
- Not connecting hoisting back to the fact that parsing already found every declaration upfront
- Confusing a SyntaxError thrown during parsing with a runtime error thrown during execution

---

## 10. Key Takeaways

- Parsing is the first stage every JavaScript file goes through before running
- Tokenizing breaks source code into individual meaningful pieces first
- A SyntaxError happens during parsing before any execution has actually started
- Parsing an entire file upfront is directly connected to how hoisting works
- Modern engines use lazy parsing to skip full detail for code that's never actually called

