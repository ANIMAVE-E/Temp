# setTimeout

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-settimeout

Earlier topics in this module used setTimeout constantly as an example without ever covering the function itself in detail.

setTimeout schedules a callback to run once after a given delay and it's the single most common way to introduce a deliberate wait into asynchronous code.

![setTimeout schedules a callback for later](../images/js-settimeout/1789451313754-193236164.png)

*It runs exactly once after the requested delay passes*

---

## 1. Basic Syntax

setTimeout takes a callback function and a delay in milliseconds and returns an identifier that can be used later to cancel that scheduled callback.

> 💡 **What Is setTimeout?**
> 
> setTimeout is a function that schedules a callback to run once after a specified delay in milliseconds. It doesn't pause the program while waiting since the callback is simply queued to run later once that delay has passed and the call stack is empty.

```javascript
let id = setTimeout(() => {
    console.log("this runs after the delay");
}, 10);
console.log("this logs immediately since setTimeout doesn't block");
```

---

## 2. The Delay Is A Minimum Not A Guarantee

The number passed to setTimeout is the shortest amount of time before the callback becomes eligible to run rather than an exact guarantee since it still has to wait its turn once the delay passes.

![The requested delay is only a lower bound](../images/js-settimeout/1789451314512-702073441.png)

*Busy synchronous code can push the actual delay noticeably longer*

```javascript
let start = Date.now();
setTimeout(() => {
    console.log("actual delay was at least", Date.now() - start, "milliseconds");
}, 10);
let total = 0;
for (let i = 0; i < 5e6; i++) total += i; // this delays the callback further
```

---

## 3. Cancelling A Timer With clearTimeout

Every call to setTimeout returns an identifier and passing that identifier to clearTimeout before the delay elapses cancels the callback entirely so it never runs at all.

![clearTimeout cancels a scheduled callback using its id](../images/js-settimeout/1789451315112-924957684.png)

*The callback never runs once it's been cancelled this way*

```javascript
let id = setTimeout(() => {
    console.log("this should never actually run");
}, 20);
clearTimeout(id);
console.log("timer was cancelled before it could fire");
```

---

## 4. Passing Extra Arguments To The Callback

Any arguments given to setTimeout after the delay are passed straight through to the callback itself which avoids needing to wrap the callback in an extra closure just to supply fixed values.

![Extra arguments flow directly into the callback](../images/js-settimeout/1789451315679-362497689.png)

*This removes the need for a wrapping closure in simple cases*

```javascript
function greet(name, greeting) {
    console.log(greeting + " " + name);
}
setTimeout(greet, 5, "Maya", "hello");
```

---

## 5. A Zero Delay Still Defers

Passing zero or omitting the delay entirely doesn't make setTimeout run immediately since it still waits for the current synchronous code to finish and its own turn in the macrotask queue as covered earlier in this module.

```javascript
console.log("first");
setTimeout(() => console.log("third"), 0);
console.log("second");
// logs first then second then third regardless of the zero delay
```

> 💡 **An Analogy For setTimeout**
> 
> setTimeout is like setting a kitchen timer instead of standing at the oven watching the clock yourself. You're free to keep doing other things and the timer simply rings once the requested time has actually passed.

---

## 6. Nested Timeouts Versus setInterval

Scheduling a new setTimeout from inside a previous one's callback creates a repeating pattern similar to setInterval but with the advantage that each delay only starts counting once the previous callback actually finishes.

```javascript
let count = 0;
function repeat() {
    count++;
    console.log("run number", count);
    if (count < 3) setTimeout(repeat, 5);
}
setTimeout(repeat, 5);
```

---

## 7. Timers In A Loop Capture Variables By Reference

Scheduling several timers inside a loop using var instead of let captures the same shared variable by reference which is a classic closure pitfall covered back in the closures module and shows up constantly with setTimeout specifically.

```javascript
for (let i = 0; i < 3; i++) {
    setTimeout(() => console.log("let captures its own value:", i), 5);
}
// logs 0 then 1 then 2 since let creates a fresh binding each iteration
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| setTimeout(callback and delay) | schedules callback to run once after delay milliseconds |
| The returned id | used to cancel the scheduled callback later |
| clearTimeout(id) | cancels a scheduled callback before it runs |
| Extra arguments | passed directly through to the callback when it finally runs |

---

## 9. Common Mistakes

- Assuming the delay passed to setTimeout is an exact guarantee
- Forgetting to store the returned id when a timer might need to be cancelled later
- Wrapping a callback in an unnecessary closure just to pass fixed arguments
- Expecting a zero delay to skip the macrotask queue entirely

---

## 10. Key Takeaways

- setTimeout schedules a callback to run once after a given delay
- The delay is a minimum wait time rather than an exact guarantee
- clearTimeout cancels a scheduled callback using the id setTimeout returns
- Extra arguments after the delay are passed straight through to the callback
- A zero delay still defers to the macrotask queue rather than running immediately

