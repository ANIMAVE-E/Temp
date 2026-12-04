# Practical Use Cases

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-practical-use-cases

Lexical environments and closures themselves and data privacy and function factories and the classic loop trap have all been covered as separate ideas across this module.

This final topic brings them together into a handful of complete and genuinely useful patterns that show up constantly in real production code.

![Everything from this module coming together](../images/js-practical-use-cases/1789289940010-60836433.png)

*These patterns are exactly why closures matter so much in practice*

---

## 1. Memoization: Caching Expensive Results

A closure can hold onto a cache object between calls and lets a function skip repeating expensive work for an input it's already seen before.

![A private cache remembered between calls](../images/js-practical-use-cases/1789289940975-274737786.png)

*The cache stays hidden inside the closure just like the counters covered earlier in this module*

> 💡 **What Is Memoization?**
> 
> Memoization is the technique of caching a function's results so that calling it again with the same input returns the cached answer instead of redoing the work. A closure is the natural place to keep that cache hidden and persistent between calls.

```javascript
function memoizedSquare() {
    let cache = {};

    return function(n) {
        if (n in cache) {
            return cache[n];
        }
        let result = n * n;
        cache[n] = result;
        return result;
    };
}

let square = memoizedSquare();
console.log(square(4)); // 16, calculated fresh
console.log(square(4)); // 16, returned instantly from the cache
```

---

## 2. Debouncing: Limiting How Often A Function Runs

A closure holding a pending timer lets a function wait until activity has paused before actually running by cancelling and restarting that timer on every new call.

![Only the final call in a burst actually fires](../images/js-practical-use-cases/1789289942075-890187104.png)

*This is a classic real use case for typing input and window resize handling*

```javascript
function debounce(fn, delay) {
    let timerId;

    return function(...args) {
        clearTimeout(timerId);
        timerId = setTimeout(function() {
            fn(...args);
        }, delay);
    };
}

let logSearch = debounce(function(query) {
    console.log("Searching for: " + query);
}, 300);

logSearch("a");
logSearch("ap");
logSearch("app"); // only this final call actually fires after the delay
```

---

## 3. Running A Function Only Once

A closure holding a simple flag can guarantee a function's real logic only ever runs on the very first call no matter how many times it's actually invoked afterward.

![A private flag enforcing a one time rule](../images/js-practical-use-cases/1789289942843-30762390.png)

*Useful for setup code that should never accidentally run twice*

```javascript
function once(fn) {
    let hasRun = false;
    let result;

    return function(...args) {
        if (!hasRun) {
            result = fn(...args);
            hasRun = true;
        }
        return result;
    };
}

let initialize = once(function() {
    console.log("Initializing...");
    return "ready";
});

console.log(initialize()); // Initializing... then ready
console.log(initialize()); // ready, no repeated log this time
```

---

## 4. Throttling: Running At Most Once Per Interval

A closure holding a flag can limit a function to running at most once within a set interval and lets through the first call in a burst while ignoring the rest until that interval passes.

```javascript
function throttle(fn, interval) {
    let isWaiting = false;

    return function(...args) {
        if (!isWaiting) {
            fn(...args);
            isWaiting = true;
            setTimeout(function() {
                isWaiting = false;
            }, interval);
        }
    };
}

let logScroll = throttle(function() {
    console.log("Scroll handled");
}, 1000);

logScroll(); // Scroll handled, runs immediately
logScroll(); // ignored since the interval hasn't passed yet
```

> **Debouncing and throttling solve related but different problems**
> 
> Debouncing waits for a pause before running once while throttling runs immediately and then limits how often it can fire again so picking the right one depends on whether the very first call should happen right away.

---

## 5. A Private Id Generator

A closure holding a counter that only ever increases makes a simple and reliable way to hand out unique ids without exposing that counter to outside tampering.

```javascript
function createIdGenerator() {
    let nextId = 1;
    return function() {
        return nextId++;
    };
}

let generateId = createIdGenerator();
console.log(generateId()); // 1
console.log(generateId()); // 2
console.log(generateId()); // 3
```

---

## 6. Building A Private Event Emitter

A closure can hold a list of registered listeners privately and exposes only the methods needed to subscribe and trigger events without letting outside code touch that list directly.

```javascript
function createEmitter() {
    let listeners = [];

    return {
        on: function(callback) {
            listeners.push(callback);
        },
        emit: function(data) {
            listeners.forEach(listener => listener(data));
        }
    };
}

let emitter = createEmitter();
emitter.on(data => console.log("Received: " + data));
emitter.emit("hello"); // Received: hello
```

> **This pattern scales up into much bigger real systems**
> 
> The same private listener list idea underlies far more sophisticated event systems used throughout real applications and libraries.

---

## 7. Choosing The Right Pattern

| Situation | Pattern To Reach For |
|---|---|
| Repeating an expensive calculation with the same input | Memoization |
| A search box firing requests too often while typing | Debouncing |
| Setup code that must only ever run a single time | Once |
| Needing to notify multiple listeners about an event | A private event emitter |

---

## 8. An Analogy Tying It All Together

> 💡 **An Analogy For These Patterns Together**
> 
> Every pattern in this topic is really the same trick worn as a different outfit: a closure quietly holding some private state that only its own functions are allowed to touch whether that state is a cache or a timer id or a flag or a list of listeners.

---

## 9. Common Mistakes

- Memoizing a function whose results depend on more than just its arguments and ending up with an incorrect cached answer
- Forgetting to clear the previous timer inside a debounce implementation and ending up with duplicate calls
- Reaching for once when a plain if check at the top of a script would already be simple enough
- Exposing the private state directly from one of these patterns and accidentally breaking the whole point of using a closure

---

## 10. Key Takeaways

- Memoization uses a closure held cache to skip repeating expensive work for inputs already seen
- Debouncing uses a closure held timer to wait until activity pauses before actually running
- The once pattern uses a closure held flag to guarantee a function's core logic runs only a single time
- A private event emitter uses a closure to keep its listener list hidden from outside code
- Every one of these patterns is the same underlying idea of a closure protecting some private state on behalf of the functions built around it

