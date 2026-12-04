# Assertions

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-assertions

Unit testing hand rolled a small assertEqual helper checking whether an actual value matched an expected one.

This topic formalizes that exact idea since an assertion is simply a claim a test makes about a value throwing an error immediately whenever that claim turns out to be false.

![An assertion is a claim that throws an error the moment it turns out false](../images/js-assertions/1789584978122-658200092.png)

*Nothing happens at all whenever the claim actually holds true*

---

## 1. Node's Built In assert Module

Node ships a built in assert module requiring no external installation at all providing a solid set of assertion functions ready to use immediately.

![Node's built in assert module needs no installation at all](../images/js-assertions/1789584979502-302770717.png)

*It ships directly with every standard Node.js installation*

```javascript
let assert = require("assert");
console.log(typeof assert.equal);
console.log(typeof assert.ok);
```

---

## 2. assert.ok For A Simple Truthy Check

assert.ok throws whenever its given value is falsy which makes it the simplest possible assertion for confirming a condition actually holds true.

```javascript
let assert = require("assert");
assert.ok(1 + 1 === 2);
console.log("assertion passed");
```

---

## 3. assert.equal Versus assert.deepEqual

assert.equal compares two primitive values directly while assert.deepEqual instead walks an object's entire structure recursively comparing every nested property.

![assert.equal compares primitives while assert.deepEqual compares object structure](../images/js-assertions/1789584980271-306444606.png)

*Choosing the right one depends entirely on what kind of value is being checked*

```javascript
let assert = require("assert");
assert.equal(2 + 2, 4);
assert.deepEqual({ a: 1, b: 2 }, { a: 1, b: 2 });
console.log("both assertions passed");
```

> 💡 **What Is An Assertion?**
> 
> An assertion is a claim a test makes about a value throwing an error immediately whenever that claim turns out false. Node's built in assert module provides functions like ok equal and deepEqual for making these claims.

---

## 4. What Happens When An Assertion Fails

A failed assertion throws an AssertionError immediately which a surrounding try catch can capture to confirm exactly that the assertion behaved as expected.

```javascript
let assert = require("assert");
let threw = false;
try {
    assert.equal(1, 2);
} catch (e) {
    threw = true;
    console.log(e.name === "AssertionError");
}
console.log(threw);
```

---

## 5. assert.throws For Confirming An Error

assert.throws confirms a given function actually throws an error which is exactly the right tool for testing code specifically designed to reject invalid input.

![assert.throws confirms a given function actually throws an error](../images/js-assertions/1789584983422-695872986.png)

*This is the right tool for testing code specifically designed to reject bad input*

```javascript
let assert = require("assert");
function divide(a, b) {
    if (b === 0) {
        throw new Error("cannot divide by zero");
    }
    return a / b;
}
assert.throws(() => divide(10, 0));
console.log("confirmed the function throws");
```

---

## 6. assert.strictEqual And Type Sensitivity

assert.strictEqual compares using triple equals rather than assert.equal's looser double equals so a strict comparison catches a type mismatch a looser one would silently allow through.

```javascript
let assert = require("assert");
assert.equal("5", 5);
let threw = false;
try {
    assert.strictEqual("5", 5);
} catch (e) {
    threw = true;
}
console.log(threw);
```

---

## 7. Assertion Libraries Beyond The Built In Module

Testing frameworks like Jest and Vitest ship their own richer assertion syntax built around a chainable expect function rather than requiring Node's plain assert module directly.

```javascript
function expect(actual) {
    return {
        toBe(expected) {
            if (actual !== expected) {
                throw new Error("expected " + expected + " but got " + actual);
            }
        }
    };
}
expect(2 + 2).toBe(4);
console.log("chainable assertion passed");
```

> **expect Style Assertions Come Next**
> 
> The upcoming Jest and Vitest topics cover this exact chainable expect style in far more depth including many more built in matcher methods.

---

## 8. An Analogy For Assertions

An assertion behaves like a checkpoint guard stopping everything immediately the moment a required condition doesn't actually hold true.

> 💡 **An Analogy For Assertions**
> 
> An assertion is like a checkpoint guard stationed along a path. Everything stops immediately the moment a required condition doesn't actually hold true rather than letting something broken continue on unnoticed.

---

## 9. Common Mistakes

- Using assert.equal's loose comparison when a strict check was actually needed
- Confusing assert.equal for primitives with assert.deepEqual for object structure
- Forgetting assert.throws expects a function reference rather than a called result
- Writing an assertion so vague it would pass even for a badly broken value

---

## 10. Key Takeaways

- An assertion is a claim throwing an error the moment it turns out false
- Node's built in assert module ships ready to use with no installation
- assert.equal compares primitives while assert.deepEqual compares object structure
- assert.throws confirms a given function actually throws an error
- Testing frameworks build their own richer chainable expect style on similar ideas

