# JavaScript Engine

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-javascript-engine

Every topic in this course so far has treated JavaScript purely as a language without ever explaining what actually reads and runs the code being written.

A JavaScript engine is that missing piece since it's the actual program responsible for taking JavaScript source code and making it genuinely run.

![A JavaScript engine reads and runs JavaScript code](../images/js-javascript-engine/1789455731684-21540065.png)

*This module looks at what actually happens inside that engine*

---

## 1. What A JavaScript Engine Actually Is

A JavaScript engine is a program written in a lower level language that reads JavaScript source code and executes it which is what every browser and Node itself embed internally.

> 💡 **What Is A JavaScript Engine?**
> 
> A JavaScript engine is the actual program responsible for reading JavaScript source code and executing it. It's typically written in a lower level language like C++ and is embedded inside every browser and inside Node itself as the thing that genuinely runs JavaScript.

---

## 2. The Language Versus The Engine Running It

JavaScript the language is defined by the ECMAScript specification while an engine is a separate concrete implementation of that specification and these two things are often conflated despite being genuinely distinct.

![The language specification and the engine running it are separate](../images/js-javascript-engine/1789455732540-384984559.png)

*Conflating the two is a common but genuinely mistaken assumption*

```javascript
console.log(typeof globalThis); // globalThis exists because the engine provides it not the language spec alone
```

---

## 3. Several Different Engines Exist

More than one JavaScript engine exists in active use today and each browser vendor historically built and maintained its own separate implementation.

![Several genuinely different engines exist today](../images/js-javascript-engine/1789455733207-829166377.png)

*Each one independently implements the same ECMAScript specification*

| Engine | Used By |
|---|---|
| V8 | Chrome Edge and Node itself |
| SpiderMonkey | Firefox |
| JavaScriptCore | Safari |

---

## 4. The Broad Stages Inside An Engine

Every engine broadly moves source code through parsing compilation and execution and the remaining topics in this module look at each of these stages individually in depth.

![Every engine moves code through these broad stages](../images/js-javascript-engine/1789455733756-623218675.png)

*Later topics in this module examine each stage individually*

```javascript
function greet(name) {
    return "hello " + name;
}
console.log(greet("Maya")); // the engine parsed compiled and executed this function to produce this output
```

---

## 5. Why The Engine Matters For Real Code

Understanding the engine explains real world behavior such as why the exact same code can run at noticeably different speeds across different browsers or why certain patterns run faster than others despite looking equally simple on the surface.

```javascript
function sumArray(arr) {
    let total = 0;
    for (let i = 0; i < arr.length; i++) total += arr[i];
    return total;
}
console.log(sumArray([1, 2, 3, 4, 5])); // how fast this actually runs depends heavily on the engine's own internals
```

> 💡 **An Analogy For A JavaScript Engine**
> 
> A JavaScript engine is like a translator reading a written script aloud in real time rather than the script itself. The same script read by different translators can sound noticeably different even though the words on the page never actually changed.

---

## 6. Engines Also Provide Built In Objects

Beyond just running code an engine also implements the built in objects and functions the ECMAScript specification requires such as Array Object and Promise which is why those exact names work consistently everywhere.

- Array Object and Promise are all built in objects the engine itself implements
- Math and JSON are similarly provided directly by the engine rather than written in plain JavaScript
- This is exactly why these names behave consistently across every environment running a compliant engine

---

## 7. Node Embeds The Same V8 Engine As Chrome

Node isn't a separate JavaScript implementation of its own since it embeds the exact same V8 engine Chrome uses and adds its own additional APIs like the file system on top of that shared foundation.

```javascript
console.log(process.versions.v8); // Node exposes the exact V8 version it embeds
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| JavaScript engine | the program that reads and executes JavaScript source code |
| ECMAScript | the specification an engine implements |
| V8 | the specific engine embedded inside Chrome Edge and Node |
| Broad stages | parsing compilation and execution |

---

## 9. Common Mistakes

- Confusing the JavaScript language itself with a specific engine running it
- Assuming every engine behaves identically in every performance related detail
- Forgetting built in objects like Array come from the engine rather than plain JavaScript
- Not realizing Node embeds the exact same V8 engine that Chrome uses

---

## 10. Key Takeaways

- A JavaScript engine is the actual program that reads and executes JavaScript code
- The language specification and a specific engine implementing it are genuinely separate
- Several different engines exist including V8 SpiderMonkey and JavaScriptCore
- Every engine broadly moves code through parsing compilation and execution
- An engine also implements built in objects like Array Object and Promise

