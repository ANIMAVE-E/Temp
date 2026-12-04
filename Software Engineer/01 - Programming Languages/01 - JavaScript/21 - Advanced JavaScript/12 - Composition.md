# Function Composition

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-composition

Currying and memoization both showed functions built by combining smaller pieces rather than writing one large block of logic.

Function composition takes that same spirit further by chaining several small functions together so one function's output becomes the very next function's input.

![Function composition chains functions so one output feeds the next input](../images/js-composition/1789458541536-359406553.png)

*The final function in the chain produces the overall result*

---

## 1. What Function Composition Actually Means

Composing two functions means building a new function that runs one function first and then immediately passes its result into the second.

```javascript
function compose2(f, g) {
    return function (x) {
        return f(g(x));
    };
}
let double = x => x * 2;
let addOne = x => x + 1;
let doubleThenAddOne = compose2(addOne, double);
console.log(doubleThenAddOne(5));
```

---

## 2. Composing In A Left To Right Pipeline

A pipe style composition reads far more naturally than nested composition since each step simply runs in the exact same order it's written.

![A pipe runs each function left to right in the exact order written](../images/js-composition/1789458542301-562325205.png)

*The value flows through every step until the final result appears*

```javascript
function pipe(...fns) {
    return function (x) {
        return fns.reduce((acc, fn) => fn(acc), x);
    };
}
let double = x => x * 2;
let addOne = x => x + 1;
let square = x => x * x;
let pipeline = pipe(double, addOne, square);
console.log(pipeline(3));
```

---

## 3. Composing In A Right To Left Order

A traditional compose function runs its functions in the opposite order from pipe since the rightmost function executes first internally.

![Traditional compose runs functions right to left internally](../images/js-composition/1789458542868-361047931.png)

*The rightmost function in the argument list executes first*

```javascript
function compose(...fns) {
    return function (x) {
        return fns.reduceRight((acc, fn) => fn(acc), x);
    };
}
let double = x => x * 2;
let addOne = x => x + 1;
let square = x => x * x;
let composed = compose(square, addOne, double);
console.log(composed(3));
```

> 💡 **What Is Function Composition?**
> 
> Function composition is a technique for combining several small functions into one larger function where each step's output becomes the very next step's input. A pipe runs its functions left to right while a traditional compose runs them right to left.

---

## 4. Why Small Functions Compose Well

A function doing exactly one small thing composes far more predictably than a large function mixing several unrelated responsibilities together.

![Several small single purpose functions compose into one larger pipeline](../images/js-composition/1789458543454-406889049.png)

*Each small function stays easy to test and reuse on its own*

```javascript
let trim = s => s.trim();
let lower = s => s.toLowerCase();
let removeSpaces = s => s.replace(/\s+/g, "");
function pipe(...fns) {
    return function (x) {
        return fns.reduce((acc, fn) => fn(acc), x);
    };
}
let slugify = pipe(trim, lower, removeSpaces);
console.log(slugify("  Hello World  "));
```

---

## 5. Composition With Array Methods

Array methods chained together like map filter and reduce already form a familiar composition pattern most JavaScript developers use daily without naming it explicitly.

```javascript
let numbers = [1, 2, 3, 4, 5, 6];
let result = numbers
    .filter(n => n % 2 === 0)
    .map(n => n * n)
    .reduce((sum, n) => sum + n, 0);
console.log(result);
```

---

## 6. Composition Versus Currying

Currying focuses on splitting a single function's arguments into a chain while composition focuses on chaining together entirely separate functions.

| Concept | What It Chains Together |
|---|---|
| Currying | one function's arguments taken one at a time |
| Composition | separate functions where output feeds the next input |

> **Composition Often Combines With Currying**
> 
> A curried function frequently appears as one step inside a larger composed pipeline since both techniques favor small reusable pieces.

---

## 7. An Analogy For Function Composition

Composed functions behave like an assembly line where each station performs one specific task before passing the product further down the line.

> 💡 **An Analogy For Function Composition**
> 
> Function composition is like an assembly line where each station performs one specific task on a product before passing it to the next station. The product reaching the end of the line has passed through every station in a fixed predictable order.

---

## 8. Debugging A Composed Pipeline

A pipeline that produces an unexpected result becomes far easier to debug by logging the value between each individual step.

```javascript
function pipe(...fns) {
    return function (x) {
        return fns.reduce((acc, fn) => {
            let result = fn(acc);
            console.log("step produced", result);
            return result;
        }, x);
    };
}
let double = x => x * 2;
let addOne = x => x + 1;
let pipeline = pipe(double, addOne);
console.log(pipeline(3));
```

---

## 9. Common Mistakes

- Confusing pipe's left to right order with compose's right to left order
- Composing functions expecting multiple arguments without adapting them first
- Writing large multi purpose functions that resist being composed cleanly
- Forgetting a composed pipeline runs each function synchronously one after another

---

## 10. Key Takeaways

- Function composition chains functions so one output becomes the next input
- Pipe runs functions left to right while compose runs them right to left
- Small single purpose functions compose far more predictably than large ones
- Array method chains like map filter and reduce already follow this pattern
- Composition and currying favor the exact same small reusable function style

