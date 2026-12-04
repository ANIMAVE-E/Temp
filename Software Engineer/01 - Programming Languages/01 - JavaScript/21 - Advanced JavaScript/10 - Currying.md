# Currying

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-currying

Functions returning other functions have appeared throughout this module already in closures and higher order patterns.

Currying builds directly on that idea by transforming a function taking several arguments into a chain of functions each taking exactly one.

![Currying transforms a multi argument function into a chain of single argument functions](../images/js-currying/1789458394786-402592175.png)

*Each function in the chain takes exactly one argument before returning the next*

---

## 1. What Currying Actually Means

A curried function never accepts every argument at once since instead it accepts the first argument and returns a new function waiting for the next one.

```javascript
function add(a) {
    return function (b) {
        return function (c) {
            return a + b + c;
        };
    };
}
console.log(add(1)(2)(3));
```

---

## 2. Tracing The Chain Step By Step

Each call in the chain returns the next function rather than the final result until the very last call finally produces the sum.

![Each call in a curried chain returns the next function in line](../images/js-currying/1789458395549-753947664.png)

*Only the final call in the chain actually produces the result*

```javascript
function add(a) {
    return function (b) {
        return function (c) {
            return a + b + c;
        };
    };
}
let addOne = add(1);
let addOneTwo = addOne(2);
console.log(typeof addOneTwo);
console.log(addOneTwo(3));
```

---

## 3. Currying With Arrow Functions

Arrow functions written one after another express a curried chain far more compactly than the nested function keyword version.

```javascript
let add = a => b => c => a + b + c;
console.log(add(1)(2)(3));
```

> 💡 **What Is Currying?**
> 
> Currying is a technique for transforming a function expecting several arguments into a sequence of functions each expecting exactly one. Calling the curried version one argument at a time eventually produces the exact same result the original function would have returned.

---

## 4. Currying Enables Partial Application

Calling a curried function with only its first argument yields a new specialized function that remembers that argument permanently.

![Supplying one argument to a curried function yields a specialized function](../images/js-currying/1789458396099-56326945.png)

*That specialized function remembers the supplied argument permanently*

```javascript
let multiply = a => b => a * b;
let double = multiply(2);
let triple = multiply(3);
console.log(double(5));
console.log(triple(5));
```

---

## 5. A Practical Use Case

Configuration style functions benefit especially well from currying since a preset variant can be created once and then reused many times afterward.

![A curried configuration function produces reusable preset variants](../images/js-currying/1789458396699-746052437.png)

*Each preset remembers its own configuration argument permanently*

```javascript
let discount = rate => price => price - price * rate;
let tenPercentOff = discount(0.1);
console.log(tenPercentOff(200));
console.log(tenPercentOff(50));
```

---

## 6. Writing A Generic Curry Helper

A reusable curry helper avoids manually nesting functions every time by checking how many arguments have accumulated so far.

```javascript
function curry(fn) {
    return function curried(...args) {
        if (args.length >= fn.length) {
            return fn(...args);
        }
        return function (...moreArgs) {
            return curried(...args, ...moreArgs);
        };
    };
}
function sum(a, b, c) {
    return a + b + c;
}
let curriedSum = curry(sum);
console.log(curriedSum(1)(2)(3));
console.log(curriedSum(1, 2)(3));
console.log(curriedSum(1, 2, 3));
```

> **Currying Relies On Closures**
> 
> Every returned function in a curried chain keeps remembering earlier arguments through the exact same closure mechanism covered earlier in this module.

---

## 7. Currying Versus Ordinary Partial Application

A fully curried function always takes its arguments strictly one at a time while ordinary partial application can bind any number of arguments upfront in a single call.

```javascript
function bind(fn, ...boundArgs) {
    return function (...rest) {
        return fn(...boundArgs, ...rest);
    };
}
function sum(a, b, c) {
    return a + b + c;
}
let addFive = bind(sum, 5);
console.log(addFive(2, 3));
```

---

## 8. An Analogy For Currying

A curried function behaves like a vending machine requiring coins to be inserted one at a time rather than accepting every coin bundled together in a single motion.

> 💡 **An Analogy For Currying**
> 
> A curried function is like a vending machine that only accepts one coin at a time. Every coin inserted brings the machine closer to dispensing the final item instead of demanding every coin be handed over at once.

---

## 9. Common Mistakes

- Forgetting a curried chain returns a function until the final argument finally arrives
- Calling a curried function with every argument at once when only a chain was defined
- Assuming a generic curry helper works correctly with variadic functions of unknown length
- Losing track of which arguments a returned function already remembers through closure

---

## 10. Key Takeaways

- Currying transforms a multi argument function into a chain of single argument functions
- Arrow functions chained together express currying far more compactly than nested functions
- Currying naturally enables partial application by remembering earlier arguments
- A generic curry helper checks accumulated argument count against the original function length
- Currying relies entirely on the same closure mechanism covered earlier in this module

