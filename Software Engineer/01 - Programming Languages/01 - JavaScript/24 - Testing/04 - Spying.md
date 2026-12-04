# Spying

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-spying

Mocking swapped a real dependency's behavior out entirely for a fake that returns a fixed predetermined value instead.

Spying takes a gentler approach by wrapping a real function so it still runs its genuine behavior while also quietly recording exactly how it was called.

![A spy wraps a real function keeping its real behavior while recording every call](../images/js-spying/1789584919318-431195922.png)

*This differs from a mock which replaces that real behavior entirely*

---

## 1. What A Spy Actually Does

A spy sits between the caller and the real function recording that a call happened along with its arguments before letting the real function actually run as normal.

```javascript
function add(a, b) {
    return a + b;
}
let calls = [];
function spiedAdd(a, b) {
    calls.push([a, b]);
    return add(a, b);
}
console.log(spiedAdd(2, 3) === 5);
console.log(calls.length === 1);
```

---

## 2. Spying Versus Mocking

A mock replaces real behavior entirely with a fake return value while a spy keeps the real behavior fully intact and simply watches it happen from the outside.

![A mock replaces real behavior while a spy keeps it intact and watches](../images/js-spying/1789584922491-547381965.png)

*Both approaches reveal something useful but answer a different kind of question*

```javascript
function multiply(a, b) {
    return a * b;
}
function mockMultiply(a, b) {
    return 999;
}
let spyCalls = [];
function spyMultiply(a, b) {
    spyCalls.push([a, b]);
    return multiply(a, b);
}
console.log(mockMultiply(2, 3) === 999);
console.log(spyMultiply(2, 3) === 6);
```

---

## 3. Wrapping An Existing Function Generically

A reusable spy helper wraps any function passed to it returning a new function that records calls and still delegates to the original underneath.

![A generic spy helper wraps any function with a recording layer](../images/js-spying/1789584923975-770003695.png)

*The wrapped version still calls the original underneath every single time*

```javascript
function createSpy(fn) {
    let calls = [];
    function spy(...args) {
        calls.push(args);
        return fn(...args);
    }
    spy.calls = calls;
    return spy;
}
function greet(name) {
    return "hi " + name;
}
let spiedGreet = createSpy(greet);
console.log(spiedGreet("Maya") === "hi Maya");
console.log(spiedGreet.calls.length === 1);
```

> 💡 **What Is Spying?**
> 
> Spying wraps a real function so it still runs its genuine behavior while also recording exactly how it was called. This differs from mocking which replaces that real behavior entirely with a fake return value.

---

## 4. Inspecting Recorded Arguments

A spy's recorded call history lets a test confirm the code under test actually passed the correct arguments rather than only checking the final returned result.

![A spy records every argument passed to it for a test to inspect later](../images/js-spying/1789584925022-984223091.png)

*This lets a test verify exactly how a function was called not just its result*

```javascript
function createSpy(fn) {
    let calls = [];
    function spy(...args) {
        calls.push(args);
        return fn(...args);
    }
    spy.calls = calls;
    return spy;
}
function log(message) {
    return message;
}
let spiedLog = createSpy(log);
spiedLog("first");
spiedLog("second");
console.log(spiedLog.calls[0][0] === "first");
console.log(spiedLog.calls[1][0] === "second");
console.log(spiedLog.calls.length === 2);
```

---

## 5. Spying On A Method Inside An Object

Spying on an object's method typically saves the original method replaces it with a wrapped version and later restores the original once the test finishes checking it.

```javascript
let calculator = {
    add(a, b) {
        return a + b;
    }
};
let original = calculator.add;
let calls = [];
calculator.add = function (...args) {
    calls.push(args);
    return original.apply(calculator, args);
};
console.log(calculator.add(2, 3) === 5);
console.log(calls.length === 1);
calculator.add = original;
```

---

## 6. Checking How Many Times A Function Was Called

A spy's call count is often exactly what a test needs to confirm something like a callback firing the correct number of times inside a loop.

```javascript
function createSpy(fn) {
    let calls = [];
    function spy(...args) {
        calls.push(args);
        return fn(...args);
    }
    spy.calls = calls;
    return spy;
}
let spy = createSpy(() => {});
[1, 2, 3].forEach(spy);
console.log(spy.calls.length === 3);
```

> **Real Frameworks Provide Built In Spying Tools**
> 
> Jest and Vitest both ship a jest.spyOn or vi.spyOn helper automating exactly this same wrap save and restore pattern with a much richer feature set.

---

## 7. An Analogy For Spying

A spy behaves like a security camera watching a real employee perform their actual job normally while quietly recording exactly what happens for later review.

> 💡 **An Analogy For Spying**
> 
> A spy is like a security camera watching a real employee perform their actual job normally. The employee's real work still genuinely happens while the camera quietly records exactly what occurred for later review.

---

## 8. Checking A Spy's Return Value History

A spy can also record what the real function actually returned on each call which lets a test confirm the underlying behavior produced the correct result every single time.

```javascript
function createSpy(fn) {
    let results = [];
    function spy(...args) {
        let result = fn(...args);
        results.push(result);
        return result;
    }
    spy.results = results;
    return spy;
}
let spiedDouble = createSpy(n => n * 2);
spiedDouble(2);
spiedDouble(3);
console.log(spiedDouble.results[0] === 4);
console.log(spiedDouble.results[1] === 6);
```

---

## 9. Common Mistakes

- Confusing a spy which keeps real behavior with a mock which replaces it entirely
- Forgetting to restore an original method after spying on it inside an object
- Checking only whether a spy was called without inspecting its recorded arguments
- Wrapping a function so many times that the recorded call history becomes unreliable

---

## 10. Key Takeaways

- A spy wraps a real function keeping its genuine behavior while recording calls
- Spying differs from mocking since a mock replaces behavior entirely
- A spy's recorded arguments let a test verify exactly how a function was called
- Spying on an object's method should restore the original once finished
- Real frameworks provide a built in spy helper automating this same pattern

