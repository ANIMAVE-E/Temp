# Unit Testing

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

Every function written across this entire course was checked manually by simply calling it once and reading the console output by eye.

Unit testing replaces that manual check with a small automated function confirming a single piece of code behaves exactly as expected every single time it runs.

![A unit test checks a single small unit of code in isolation](../images/js-unit-testing/1789584522850-943352671.png)

*This confirms it behaves exactly as expected without needing a manual check*

---

## 1. What A Unit Actually Means

A unit is typically the smallest testable piece of code such as one single function which is exactly why unit testing focuses so narrowly rather than testing an entire application at once.

```javascript
function add(a, b) {
    return a + b;
}
console.log(add(2, 3) === 5);
```

---

## 2. Writing A Test Function By Hand

A test at its simplest core is just a function that calls the code being tested and checks the result against an expected value throwing an error if they don't match.

```javascript
function add(a, b) {
    return a + b;
}
function assertEqual(actual, expected) {
    if (actual !== expected) {
        throw new Error("expected " + expected + " but got " + actual);
    }
}
assertEqual(add(2, 3), 5);
console.log("test passed");
```

---

## 3. Arrange Act Assert

A well structured test typically arranges its input data acts by calling the code being tested and then asserts the actual result matches what was expected.

![A test arranges its data acts by calling the code and asserts the result](../images/js-unit-testing/1789584525130-748780034.png)

*This structure keeps every test consistent and easy to read*

```javascript
function multiply(a, b) {
    return a * b;
}
// arrange
let a = 4;
let b = 5;
// act
let result = multiply(a, b);
// assert
console.log(result === 20);
```

> 💡 **What Is Unit Testing?**
> 
> Unit testing is writing small automated functions that confirm one single piece of code behaves exactly as expected. Each test typically arranges its input data acts by calling the code and asserts the actual result matches what was expected.

---

## 4. Unit Tests Versus Integration Tests

A unit test isolates one single function on its own while an integration test checks that several pieces actually work correctly together which the next topic explores in far more depth.

![A unit test isolates one function while an integration test checks several pieces together](../images/js-unit-testing/1789584526078-939072698.png)

*Both kinds of tests serve a different but equally important purpose*

```javascript
function double(n) {
    return n * 2;
}
function tripleThenDouble(n) {
    return double(n * 3);
}
console.log(double(5) === 10);
console.log(tripleThenDouble(2) === 12);
```

---

## 5. Testing Edge Cases

A thorough unit test checks unusual inputs like zero negative numbers or an empty string rather than only confirming the one obvious typical case actually works.

```javascript
function divide(a, b) {
    if (b === 0) {
        throw new Error("cannot divide by zero");
    }
    return a / b;
}
console.log(divide(10, 2) === 5);
let threw = false;
try {
    divide(10, 0);
} catch (e) {
    threw = true;
}
console.log(threw);
```

---

## 6. Why Tests Matter

A test suite catches a broken change immediately after it's introduced rather than leaving that same bug to surface much later somewhere far harder to trace back.

- Catching a regression the moment it's introduced rather than much later
- Documenting exactly how a function is meant to behave through real examples
- Giving confidence to refactor code without silently breaking something
- Making a codebase easier for a new contributor to understand quickly

---

## 7. A Test Runner Automates Many Tests At Once

A real test runner discovers every test function across an entire project and reports a clean pass or fail summary instead of a developer calling each test function manually one at a time.

![A test runner collects many small test functions into one pass or fail report](../images/js-unit-testing/1789584527060-78017755.png)

*This is exactly the job frameworks like Jest and Vitest exist to automate*

```javascript
function runTests(tests) {
    let passed = 0;
    tests.forEach((test) => {
        try {
            test();
            passed++;
        } catch (e) {
            console.log("failed:", e.message);
        }
    });
    return passed;
}
let results = runTests([
    () => { if (1 + 1 !== 2) throw new Error("math is broken"); },
    () => { if ("a" + "b" !== "ab") throw new Error("concat is broken"); }
]);
console.log(results);
```

> **Real Frameworks Build On These Same Ideas**
> 
> Jest and Vitest covered later in this module automate exactly this same arrange act assert pattern with a far richer set of built in assertion helpers.

---

## 8. An Analogy For Unit Testing

Unit testing behaves like checking a single gear on its own workbench before ever bolting it into the larger machine it's actually meant to power.

> 💡 **An Analogy For Unit Testing**
> 
> Unit testing is like checking a single gear on its own workbench before bolting it into a larger machine. Confirming that one small piece works correctly on its own makes the whole machine far easier to trust later.

---

## 9. Common Mistakes

- Testing only the obvious happy path while skipping unusual edge cases
- Writing a test so vague it would still pass even if the code were badly broken
- Letting one test secretly depend on another test having already run first
- Testing implementation details instead of the actual observable behavior

---

## 10. Key Takeaways

- A unit test checks a single small piece of code in isolation
- A test arranges its data acts by calling the code and asserts the result
- Unit tests isolate one function while integration tests check several together
- Thorough tests cover edge cases rather than only the obvious typical case
- A test runner automates discovering and reporting on many tests at once

