# IIFE

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-iife

Most functions get defined once and called somewhere else later and sometimes many times over. Every once in a while though you only need a function to run exactly once right where it's written.

An immediately invoked function expression covers exactly that case and this topic breaks down the slightly unusual syntax it uses along with the real reasons anyone reaches for it.

![The core idea behind an IIFE](../images/js-iife/1789281102571-658607571.png)

*Definition and execution happen together instead of as two separate steps*

---

## 1. What An IIFE Actually Is

An immediately invoked function expression usually shortened to IIFE is a function that runs the instant it's defined instead of waiting to be called somewhere else.

> 💡 **What Is An IIFE?**
> 
> An IIFE is a function expression wrapped in parentheses and immediately followed by a second pair of parentheses that calls it right away. The wrapping parentheses are what force JavaScript to treat the function as an expression rather than a declaration.

---

## 2. Basic Syntax

The outer parentheses turn the function into an expression and the trailing parentheses call it immediately.

![Two separate jobs done by two separate sets of parentheses](../images/js-iife/1789281103520-332464717.png)

*Skipping either pair breaks the pattern entirely*

```javascript
(function() {
    console.log("This runs right away");
})();
```

---

## 3. Why The Outer Parentheses Are Required

Starting a statement with the function keyword makes JavaScript expect a function declaration which cannot be called immediately in the same line. Wrapping it in parentheses forces JavaScript to read it as an expression instead which can be called right away.

```javascript
// this throws a syntax error
// function() {
//     console.log("broken");
// }();

// this works because the parentheses make it an expression
(function() {
    console.log("this works fine");
})();
```

---

## 4. Passing Arguments Into An IIFE

An IIFE accepts arguments exactly like any other function by placing them inside the final pair of parentheses.

```javascript
(function(name) {
    console.log("Hello " + name + "!");
})("Asha");
```

---

## 5. An Arrow Function Version

The same pattern works with an arrow function as long as the outer parentheses still wrap the whole thing.

```javascript
(() => {
    console.log("An arrow function IIFE");
})();
```

---

## 6. The Main Reason IIFEs Exist: Private Scope

Variables declared inside a function stay confined to that function and an IIFE takes advantage of exactly that to keep its internal variables from ever touching the surrounding code.

![A self contained bubble of scope](../images/js-iife/1789281104149-426272817.png)

*This was especially valuable before block scoping existed for every variable declaration*

```javascript
(function() {
    let secret = "hidden";
    console.log(secret);
})();

// console.log(secret); // would throw, secret never escaped the IIFE
```

> **This is often called avoiding global namespace pollution**
> 
> Before modules and bundlers were standard loading multiple scripts on one page risked variables from different files colliding under the same name and an IIFE was a reliable way to keep each script's internal variables fully private.

---

## 7. Why IIFEs Matter Less Today

let and const already create block scoped variables and JavaScript modules give every file its own private scope automatically and that removes most of the original reason people reached for an IIFE in the first place.

![A pattern shaped by an older era of JavaScript](../images/js-iife/1789281104737-650209024.png)

*Understanding it still matters since plenty of existing code was written before these newer tools existed*

> 💡 **An Analogy For An IIFE**
> 
> A regular function is like a light switch on the wall that you can flip on whenever you want later. An IIFE is more like a firework that's lit and goes off in the same motion and does its job once immediately with no separate switch left behind afterward.

---

## 8. A Worked Example: A Simple Counter Module

An IIFE can return an object exposing only the pieces meant to be public while keeping internal details private and this approach is often called the module pattern.

```javascript
const counter = (function() {
    let count = 0;
    return {
        increment: function() {
            count++;
            return count;
        },
        reset: function() {
            count = 0;
        }
    };
})();

console.log(counter.increment()); // 1
console.log(counter.increment()); // 2
counter.reset();
console.log(counter.increment()); // 1
```

---

## 9. Common Mistakes

- Forgetting the wrapping parentheses and hitting a syntax error
- Reaching for an IIFE out of habit when a plain block with let would do the same job today
- Assuming variables inside an IIFE are somehow still accessible from outside it
- Confusing an IIFE with a regular function expression stored in a variable

---

## 10. Key Takeaways

- An IIFE is a function that runs the instant it's defined instead of being called separately later
- Wrapping the function in parentheses is what makes it an expression that can be invoked immediately
- An IIFE's main historical purpose is creating a private scope to avoid leaking variables globally
- Modern let and const and modules cover most of that same need today
- An IIFE can return an object to expose only chosen pieces while keeping the rest private

