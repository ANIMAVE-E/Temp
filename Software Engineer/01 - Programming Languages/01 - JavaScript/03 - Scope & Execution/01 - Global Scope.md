# Global Scope

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-global-scope

Every variable in JavaScript lives somewhere and that somewhere decides exactly which parts of your code are allowed to see and use it.

Global scope sits at the very top of that hierarchy and understanding it properly sets up everything the rest of this module covers about function scope and block scope and the scope chain that connects them all.

![The widest possible scope in JavaScript](../images/js-global-scope/1789281506741-953460747.png)

*A global variable can be reached from literally anywhere in the running program*

---

## 1. What Global Scope Actually Is

Global scope is the outermost layer of a program where a variable declared there becomes visible to every function and every block in that file.

> 💡 **What Is Global Scope?**
> 
> Global scope is the top level area of a program outside every function and every block. A variable declared here is reachable from anywhere else in the code without needing to be passed in explicitly as an argument.

---

## 2. Creating A Global Variable

Declaring a variable at the top level of a file with no surrounding function or block places it directly in global scope.

```javascript
let appName = "MyApp";

function showAppName() {
    console.log(appName); // reaches all the way out to the global variable
}

showAppName(); // MyApp
```

---

## 3. Scope Only Looks Outward

Code inside a function or block can reach out to global variables but global code can never reach inward into a function or block to grab something declared there.

![Visibility only flows in one direction](../images/js-global-scope/1789281507665-497081437.png)

*Inner scopes see outward while outer scope stays blind to what's inside*

```javascript
function setup() {
    let localValue = "only visible in here";
}

setup();
// console.log(localValue); // ReferenceError, localValue never reached global scope
```

---

## 4. The Global Object

Every JavaScript environment provides a global object representing the top level of that environment and it's called window in a browser and global in Node.js.

![How different declarations relate to the global object](../images/js-global-scope/1789281508340-727202558.png)

*Only var actually attaches its variables onto that object today*

```javascript
var oldStyle = "attaches to the global object";
let modernStyle = "does not attach to the global object";

console.log(typeof globalThis.oldStyle);   // string
console.log(typeof globalThis.modernStyle); // undefined
```

> **globalThis works everywhere**
> 
> Browsers and Node.js and other JavaScript environments each named their global object differently so globalThis was introduced as one standard way to reach it no matter where the code is running.

---

## 5. Why Too Many Global Variables Cause Problems

A variable sitting in global scope can be read or overwritten from absolutely anywhere in the program which makes large codebases fragile once too many pieces start relying on the same shared global names.

![The real risk behind global scope](../images/js-global-scope/1789281509215-421422444.png)

*This risk is usually called global namespace pollution and it grows worse as a codebase grows larger*

```javascript
let counter = 0;

function incrementInOneFile() {
    counter++;
}

function resetInAnotherFile() {
    counter = 0; // could silently undo work another part of the program just did
}
```

> 💡 **An Analogy For Global Scope**
> 
> A global variable is like a whiteboard sitting in a shared office hallway that anyone walking by can read or erase. A local variable is more like a sticky note kept inside someone's own desk drawer where only that person ever sees it.

---

## 6. Reducing Reliance On Global Scope

Modern JavaScript encourages keeping variables as local as possible and passing values between functions explicitly through parameters and return values rather than relying on a shared global variable.

```javascript
// relies on a global variable
let total = 0;
function addToTotal(amount) {
    total += amount;
}

// keeps everything local and explicit instead
function calculateTotal(amounts) {
    return amounts.reduce((sum, amount) => sum + amount, 0);
}

console.log(calculateTotal([10, 20, 30])); // 60
```

---

## 7. Global Scope In A Module

A file loaded as a JavaScript module gets its own private top level scope instead of a truly shared global one and that means a variable declared at the top of one module file doesn't leak into another module file automatically.

| Environment | Top Level Scope Behavior |
|---|---|
| A plain script tag in a browser | Top level variables can end up shared across every script on the page |
| An ES module file | Top level variables stay private to that specific module |
| A Node.js CommonJS file | Top level variables stay private to that specific file too |

---

## 8. Accidental Globals From A Missing Keyword

Assigning to a variable name without ever declaring it with let or const or var creates an implicit global variable in non strict code and that's almost always a mistake rather than something intentional.

```javascript
function calculate() {
    total = 100; // missing let or const, quietly creates a global
}

calculate();
console.log(total); // 100, leaked out of the function by accident
```

> **Strict mode catches this for you**
> 
> Adding "use strict" at the top of a file or function turns an accidental undeclared assignment like this into a thrown error instead of a silent global variable which makes the mistake much easier to catch early.

---

## 9. Common Mistakes

- Declaring a variable globally purely out of convenience instead of passing it where it's actually needed
- Assuming a variable declared inside a function somehow becomes visible globally afterward
- Forgetting that var pollutes the actual global object while let and const do not
- Relying on a shared global counter or flag across multiple unrelated functions and causing hard to trace bugs

---

## 10. Key Takeaways

- Global scope sits at the top level of a program and its variables are reachable from anywhere
- Inner scopes can reach outward to global variables but global code can never reach into a function or block
- var attaches its global variables onto the global object while let and const do not
- Too many global variables make a program fragile since anything can read or overwrite them
- Modules give their top level code its own private scope instead of a truly shared global one

