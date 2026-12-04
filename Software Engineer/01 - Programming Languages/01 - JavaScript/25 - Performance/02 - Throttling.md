# Throttling

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-throttling

Debouncing waited for a burst of calls to genuinely pause before letting the very last call in that burst actually run.

Throttling solves a related but different problem by guaranteeing a function runs at most once during every fixed interval no matter how many times it actually gets called.

![Throttling runs a function at most once every fixed interval](../images/js-throttling/1789585592090-961802453.png)

*This holds true no matter how many times the function actually gets called*

---

## 1. What Throttling Actually Does

A throttled function runs immediately on its first call and then ignores every further call until a fixed interval has fully passed.

```javascript
function throttle(fn, interval) {
    let ready = true;
    return function (...args) {
        if (ready) {
            fn(...args);
            ready = false;
            setTimeout(() => { ready = true; }, interval);
        }
    };
}
let count = 0;
let throttled = throttle(() => count++, 50);
throttled();
throttled();
throttled();
console.log(count === 1);
```

---

## 2. Debouncing Versus Throttling

Debouncing waits for activity to fully pause before running once while throttling instead guarantees a steady regular interval even while calls keep arriving continuously.

![Debouncing waits for a pause while throttling guarantees a steady interval](../images/js-throttling/1789585593170-907951680.png)

*Choosing between them depends entirely on which behavior a task actually needs*

| Technique | Behavior During Continuous Activity |
|---|---|
| Debouncing | never runs until activity fully stops |
| Throttling | runs at a steady regular interval anyway |

---

## 3. Ignoring Calls Within An Interval

Every call arriving while a throttled function is still within its cooldown interval simply does nothing at all rather than queuing up to run later.

![Calls within the cooldown interval are ignored until it passes](../images/js-throttling/1789585594254-955746164.png)

*A throttled function can only run again once that interval has fully elapsed*

```javascript
function throttle(fn, interval) {
    let ready = true;
    return function (...args) {
        if (ready) {
            fn(...args);
            ready = false;
            setTimeout(() => { ready = true; }, interval);
        }
    };
}
let calls = [];
let throttled = throttle((value) => calls.push(value), 30);
throttled("a");
throttled("b");
throttled("c");
console.log(calls.length === 1);
console.log(calls[0] === "a");
```

> 💡 **What Is Throttling?**
> 
> Throttling guarantees a function runs at most once every fixed interval no matter how many times it's actually called. It differs from debouncing since it still runs at a steady regular interval rather than waiting for activity to fully stop.

---

## 4. Good Candidates For Throttling

Throttling fits naturally whenever a function needs to keep responding periodically throughout continuous activity like tracking a mouse position or handling a scroll event.

![Throttling fits naturally when a function must keep responding during continuous activity](../images/js-throttling/1789585595140-500963761.png)

*Scroll handlers and mouse tracking are the most classic throttling examples*

- Handling a scroll event without recalculating layout on every single pixel
- Tracking mouse movement without updating state far too frequently
- Updating a progress bar at a steady readable pace

---

## 5. Throttling A Scroll Handler

A throttled scroll handler runs its expensive layout logic at a steady interval rather than on every single scroll event firing many times per second.

```javascript
function throttle(fn, interval) {
    let ready = true;
    return function (...args) {
        if (ready) {
            fn(...args);
            ready = false;
            setTimeout(() => { ready = true; }, interval);
        }
    };
}
function onScroll(position) {
    console.log("scrolled to", position);
}
let throttledScroll = throttle(onScroll, 20);
throttledScroll(10);
throttledScroll(20);
throttledScroll(30);
```

---

## 6. Trailing Call Support

A more complete throttle implementation runs the very last call that arrived during a cooldown period once that cooldown finally ends rather than silently dropping it.

```javascript
function throttle(fn, interval) {
    let ready = true;
    let pendingArgs = null;
    return function (...args) {
        if (ready) {
            fn(...args);
            ready = false;
            setTimeout(() => {
                ready = true;
                if (pendingArgs) {
                    fn(...pendingArgs);
                    pendingArgs = null;
                }
            }, interval);
        } else {
            pendingArgs = args;
        }
    };
}
let calls = [];
let throttled = throttle((v) => calls.push(v), 20);
throttled("a");
throttled("b");
setTimeout(() => console.log(calls.length === 2), 40);
```

> **Both Techniques Reduce How Often A Function Runs**
> 
> Debouncing and throttling both exist to reduce how often an expensive function actually runs but they answer a genuinely different question about exactly when it should fire.

---

## 7. An Analogy For Throttling

Throttling behaves like a water tap fitted with a flow limiter letting only so much water through during any given stretch of time no matter how far the handle gets turned.

> 💡 **An Analogy For Throttling**
> 
> Throttling is like a water tap fitted with a flow limiter. Only so much water passes through during any given stretch of time no matter how far the handle gets turned or how long it stays open.

---

## 8. Leading Versus Trailing Throttle Execution

A leading throttle runs immediately on the first call within an interval while a trailing variant instead waits until the interval ends before running once with the most recent arguments.

```javascript
function throttleTrailing(fn, interval) {
    let timer = null;
    return function (...args) {
        if (!timer) {
            timer = setTimeout(() => {
                fn(...args);
                timer = null;
            }, interval);
        }
    };
}
let calls = [];
let throttled = throttleTrailing((v) => calls.push(v), 20);
throttled("a");
throttled("b");
setTimeout(() => console.log(calls.length === 1), 40);
```

---

## 9. Common Mistakes

- Confusing throttling's steady interval with debouncing's wait for a full pause
- Choosing an interval so long a throttled UI update feels noticeably sluggish
- Dropping the trailing call entirely when a task actually needed that final update
- Applying throttling to a task that only ever needed the final result like debouncing

---

## 10. Key Takeaways

- Throttling guarantees a function runs at most once every fixed interval
- It runs on the first call then ignores further calls until the interval passes
- Throttling differs from debouncing by still firing during continuous activity
- Scroll handlers and mouse tracking are classic throttling use cases
- A trailing call option can run the last pending call once a cooldown ends

