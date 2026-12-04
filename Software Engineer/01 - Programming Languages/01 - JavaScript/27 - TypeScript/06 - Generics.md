# Generics

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-generics

Every function typed so far in this module locked its parameters to one specific fixed type decided ahead of time.

Generics remove that restriction entirely by letting a function or type work with whatever type is actually passed in while still keeping every bit of TypeScript's own type checking intact.

![A generic works with any type while still staying fully type checked](../images/js-generics/1789587539155-982659260.png)

*This avoids locking a reusable function to one single fixed type*

---

## 1. Writing A Basic Generic Function

Angle brackets placed right after a function's name introduce a type parameter which then gets used throughout that function's own parameters and return type.

![Angle brackets after a function name introduce a reusable type parameter](../images/js-generics/1789587540128-95250169.png)

*That parameter then gets used throughout the function's parameters and return type*

```javascript
// function identity<T>(value: T): T {
//     return value;
// }
function identity(value) {
    return value;
}
console.log(identity(5) === 5);
console.log(identity("hi") === "hi");
```

---

## 2. Why any Isn't The Same As A Generic

Using any accepts absolutely anything while silently throwing away every bit of type checking whereas a generic still enforces that the returned type actually matches whatever type was originally passed in.

![Using any loses all type checking while a generic keeps it for any input type](../images/js-generics/1789587540912-989423051.png)

*A generic preserves the exact relationship between an input and its output*

```javascript
function identityAny(value) {
    return value;
}
function identityGeneric(value) {
    return value;
}
let resultAny = identityAny(5);
let resultGeneric = identityGeneric(5);
console.log(typeof resultGeneric === typeof resultAny);
```

---

## 3. Generic Arrays

A generic function operating on an array parameterizes that array's element type letting the exact same function work correctly whether it receives an array of numbers strings or anything else.

```javascript
// function firstElement<T>(arr: T[]): T {
//     return arr[0];
// }
function firstElement(arr) {
    return arr[0];
}
console.log(firstElement([1, 2, 3]) === 1);
console.log(firstElement(["a", "b"]) === "a");
```

> 💡 **What Are Generics?**
> 
> Generics let a function or type work with whatever type is actually passed in while still keeping full type checking intact. A type parameter written in angle brackets stands in for that not yet known type.

---

## 4. Generic Interfaces

An interface can carry its own type parameter too letting the exact same shape definition work correctly across many different underlying value types.

```javascript
// interface Box<T> {
//     value: T;
// }
let numberBox = { value: 42 };
let stringBox = { value: "hi" };
console.log(typeof numberBox.value === "number" && typeof stringBox.value === "string");
```

---

## 5. Constraining A Generic Type

Adding extends after a type parameter restricts which types are actually allowed letting a generic function safely rely on a specific property or method every accepted type is guaranteed to have.

![extends on a type parameter restricts which types are actually allowed](../images/js-generics/1789587541744-934727197.png)

*This lets a generic function safely rely on something every allowed type shares*

```javascript
// function logLength<T extends { length: number }>(value: T): T {
//     console.log(value.length);
//     return value;
// }
function logLength(value) {
    return value.length;
}
console.log(logLength("hello") === 5);
console.log(logLength([1, 2, 3]) === 3);
```

---

## 6. Multiple Type Parameters

A generic function can accept more than one type parameter at once letting it track several independently varying types through a single reusable signature.

```javascript
// function pair<A, B>(first: A, second: B): [A, B] {
//     return [first, second];
// }
function pair(first, second) {
    return [first, second];
}
let result = pair("age", 30);
console.log(result[0] === "age" && result[1] === 30);
```

---

## 7. Generics In Real Code

Built in structures like Array and Map are themselves generic which is exactly why the exact same Array type works correctly whether it's holding numbers strings or full objects.

| Built In | Generic Parameter |
|---|---|
| Array | the element type it holds |
| Map | its key and value types |

> **Generics Are A Compile Time Only Feature**
> 
> Type parameters exist purely for the compiler's own checking and disappear entirely once TypeScript compiles down into plain runnable JavaScript.

---

## 8. An Analogy For Generics

A generic function behaves like a shipping container built to hold any cargo type safely while still keeping every item properly labeled and correctly matched to its own destination.

> 💡 **An Analogy For Generics**
> 
> A generic function is like a shipping container built to hold any cargo type safely. Every item inside still stays properly labeled and correctly matched to its own destination regardless of what that cargo actually is.

---

## 9. Common Mistakes

- Reaching for any when a proper generic would preserve real type safety instead
- Forgetting a constraint is needed before relying on a shared property across types
- Overcomplicating a function with generics when one single fixed type would suffice
- Confusing a generic's type parameter with an actual runtime value passed to a function

---

## 10. Key Takeaways

- Generics let a function or type work with any type while staying fully checked
- A type parameter in angle brackets stands in for a not yet known type
- Generics preserve real type checking unlike the type erasing any keyword
- extends on a type parameter constrains which types are actually allowed
- Built in structures like Array and Map are themselves generic types

