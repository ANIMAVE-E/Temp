# Higher Order Functions

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-higher-order-functions

You've already used higher order functions without necessarily calling them that by name since anything accepting a callback already qualifies.

This topic puts a name to that idea and goes a step further into functions that return other functions which is the piece most people haven't seen yet.

![The two ways a function earns the higher order label](../images/js-higher-order-functions/1789281001768-985313288.png)

*A function only needs to satisfy one of these to count*

---

## 1. What A Higher Order Function Actually Is

A higher order function is any function that either takes another function as an argument or returns a function as its output.

> 💡 **What Is A Higher Order Function?**
> 
> A higher order function is a function that treats other functions as data by accepting one as a parameter or handing one back as a return value. This is only possible because JavaScript lets functions be stored and passed around exactly like any other value.

---

## 2. Functions You Already Know Are Higher Order

Every array method that accepts a callback already fits the definition and you've been using higher order functions since the very first topic on loops and arrays.

![Familiar methods wearing a new label](../images/js-higher-order-functions/1789281003064-614634627.png)

*Nothing new is happening here beyond recognizing what these methods already were*

```javascript
let numbers = [1, 2, 3, 4];
let evens = numbers.filter(function(n) {
    return n % 2 === 0;
});

console.log(evens); // [2, 4]
```

---

## 3. Writing Your Own Function That Takes A Function

A custom function can accept another function too and choose how and when to call it and that's the same idea behind every callback covered earlier.

```javascript
function repeat(times, action) {
    for (let i = 0; i < times; i++) {
        action(i);
    }
}

repeat(3, function(index) {
    console.log("Iteration " + index);
});
```

---

## 4. A Function That Returns A Function

The other half of the definition is a function that builds and hands back a new function instead of a plain value like a number or a string.

![Building a function instead of a value](../images/js-higher-order-functions/1789281003788-844904628.png)

*The returned function can be stored and called later just like any function you write by hand*

```javascript
function makeMultiplier(factor) {
    return function(number) {
        return number * factor;
    };
}

let double = makeMultiplier(2);
let triple = makeMultiplier(3);

console.log(double(5)); // 10
console.log(triple(5)); // 15
```

> **This pattern is sometimes called a function factory**
> 
> Each call to makeMultiplier creates a fresh function that remembers its own factor value through a closure covered in a later topic and that lets you generate a whole family of similar functions from one shared blueprint.

---

## 5. Combining Both Behaviors

A single function can both accept a function and return one at the same time.

```javascript
function withLogging(fn) {
    return function(...args) {
        console.log("Calling with:", args);
        return fn(...args);
    };
}

function add(a, b) {
    return a + b;
}

let loggedAdd = withLogging(add);
console.log(loggedAdd(2, 3)); // logs the arguments then returns 5
```

---

## 6. Why Higher Order Functions Matter

Breaking logic into small focused functions and combining them through higher order functions keeps each individual piece simple while still building something more capable overall.

![Small pieces combining into bigger behavior](../images/js-higher-order-functions/1789281004552-305521493.png)

*This is the same principle that makes array method chains like filter followed by map so readable*

> 💡 **An Analogy For Higher Order Functions**
> 
> A regular function is like a worker who does one specific job every single time. A higher order function is more like a manager who can be handed a different worker for the same task and knows exactly when to bring that worker in without needing to know how the worker actually does the job.

---

## 7. Common Real World Examples

| Higher Order Function | What It Does |
|---|---|
| array.map | Takes a function and returns a brand new transformed array |
| array.sort | Takes a comparison function to decide the order of elements |
| setTimeout | Takes a function and calls it after a chosen delay |
| makeMultiplier style factories | Return a brand new function tailored to whatever was passed in |

---

## 8. A Worked Example Building A Validator Factory

A function that returns a customized validation function shows both halves of the definition working together in one practical example.

```javascript
function makeMinLengthValidator(minLength) {
    return function(value) {
        return value.length >= minLength;
    };
}

let isValidPassword = makeMinLengthValidator(8);
let isValidUsername = makeMinLengthValidator(3);

console.log(isValidPassword("short"));     // false
console.log(isValidPassword("longenough")); // true
console.log(isValidUsername("ab"));         // false
```

---

## 9. Common Mistakes

- Calling a function immediately instead of returning it from a factory function
- Forgetting that a function returned from another function needs its own variable before it can be reused
- Overcomplicating simple logic with unnecessary layers of returned functions
- Assuming higher order functions are a special separate feature rather than a natural result of functions being regular values

---

## 10. Key Takeaways

- A higher order function either accepts a function as an argument or returns one as a result
- Array methods like map and filter and sort already qualify as higher order functions
- A function factory returns a customized function built around whatever arguments it received
- Higher order functions let you compose small focused pieces of logic into bigger behavior

