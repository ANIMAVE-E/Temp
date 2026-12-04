# Types

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

Every topic in this course so far has run as plain JavaScript where a type mismatch only ever surfaces the moment code actually executes.

TypeScript changes exactly that timing by adding an optional type system checked while code is being written rather than waiting for a real bug to surface later at runtime.

![TypeScript checks types while code is being written rather than at runtime](../images/js-types/1789587062868-415553649.png)

*This catches a whole category of bugs long before that code ever actually runs*

---

## 1. What TypeScript Actually Adds

TypeScript is a superset of JavaScript adding an optional static type system that gets checked during development and then compiled away into plain ordinary JavaScript.

```javascript
// let age: number = 25;
let age = 25;
console.log(typeof age === "number");
```

---

## 2. Type Annotations

A type annotation written as a colon followed by a type name tells TypeScript exactly what kind of value a variable is allowed to hold going forward.

![A type annotation attaches an enforced constraint directly to a variable](../images/js-types/1789587064164-665598537.png)

*TypeScript then flags any assignment that would violate that constraint*

```javascript
// let name: string = "Maya";
let name = "Maya";
console.log(typeof name === "string");
```

---

## 3. The Basic Primitive Types

string number and boolean are the three most fundamental TypeScript types matching the exact same primitive values JavaScript itself has always had.

![TypeScript's basic types mirror JavaScript's own fundamental primitive values](../images/js-types/1789587065030-677694491.png)

*string number and boolean form the foundation nearly every other type builds on*

```javascript
// let title: string = "Engineer";
// let count: number = 5;
// let active: boolean = true;
let title = "Engineer";
let count = 5;
let active = true;
console.log(typeof title === "string" && typeof count === "number" && typeof active === "boolean");
```

> 💡 **What Is TypeScript?**
> 
> TypeScript is a superset of JavaScript adding an optional static type system checked during development rather than at runtime. It compiles away into plain JavaScript so a browser or Node never actually runs TypeScript directly.

---

## 4. Typing An Array

An array's type is written as the element type followed by square brackets which constrains every single item inside that array to the exact same type.

```javascript
// let scores: number[] = [90, 85, 78];
let scores = [90, 85, 78];
console.log(scores.every(s => typeof s === "number"));
```

---

## 5. Typing A Function's Parameters And Return Value

A function's parameters and return value can each carry their own type annotation ensuring both the arguments passed in and the value handed back match exactly what's expected.

```javascript
// function add(a: number, b: number): number {
//     return a + b;
// }
function add(a, b) {
    return a + b;
}
console.log(add(2, 3) === 5);
```

---

## 6. Type Inference

TypeScript infers a sensible type automatically even without an explicit annotation which means type checking still applies to a variable whose type was never actually written out by hand.

![TypeScript infers a type automatically even without an explicit annotation](../images/js-types/1789587065980-729439824.png)

*Checking still applies fully to a variable whose type was never written out*

```javascript
// let inferred = 42; // inferred as number automatically
let inferred = 42;
console.log(typeof inferred === "number");
```

---

## 7. Compiling TypeScript To JavaScript

The TypeScript compiler strips every type annotation away entirely producing plain JavaScript that a browser or Node can actually run since neither one understands TypeScript syntax directly.

```javascript
let beforeCompile = "let age: number = 25;";
let afterCompile = "let age = 25;";
console.log(afterCompile.includes(":") === false);
```

> **Type Errors Never Reach Runtime**
> 
> A TypeScript type error is caught by the compiler before code ever runs which is exactly the core benefit distinguishing it from plain JavaScript's runtime only error discovery.

---

## 8. An Analogy For TypeScript's Types

TypeScript's type system behaves like labeled shipping containers confirming a package's contents match its label before it ever actually leaves the dock rather than discovering a mismatch after delivery.

> 💡 **An Analogy For TypeScript**
> 
> TypeScript's type system is like a labeled shipping container confirming a package's contents match its label before it ever leaves the dock. A mismatch gets caught early instead of being discovered only after delivery.

---

## 9. Common Mistakes

- Assuming TypeScript itself runs directly in a browser without first being compiled
- Annotating every single variable manually when inference already covers it
- Forgetting a compiled type error still needs fixing before the build actually succeeds
- Treating any type as a shortcut around fixing a genuine underlying type mismatch

---

## 10. Key Takeaways

- TypeScript adds an optional static type system checked during development
- A type annotation constrains exactly what kind of value a variable can hold
- string number boolean and arrays form TypeScript's most basic types
- Type inference applies checking even without an explicit written annotation
- The TypeScript compiler strips type annotations away into plain JavaScript

