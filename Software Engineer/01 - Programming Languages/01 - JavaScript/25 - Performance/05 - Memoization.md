# Memoization

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-memoization-m25

Memoization already appeared earlier in this course as a closure based technique for reusing a function's previously computed result.

This topic returns to that exact same idea from a purely performance angle by actually measuring the real speed difference memoization produces on a genuinely expensive computation.

![Memoization turns an expensive repeated computation into a measurable speed improvement](../images/js-memoization-m25/1789585900386-195703914.png)

*This topic focuses specifically on measuring that improvement directly*

---

## 1. A Genuinely Expensive Computation

A recursive Fibonacci function without any caching repeats an enormous number of identical calculations which makes it a perfect candidate for demonstrating a real measurable speedup.

```javascript
function fibonacci(n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}
console.log(fibonacci(20) === 6765);
```

---

## 2. Measuring The Uncached Cost

Timing a function's execution with Date.now before and after the call reveals exactly how many real milliseconds an uncached computation actually costs.

![Timing an uncached run against a cached run produces a real measured speedup](../images/js-memoization-m25/1789585901500-888355755.png)

*This turns memoization's benefit from a theory into an actual measured number*

```javascript
function fibonacci(n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}
let start = Date.now();
fibonacci(28);
let elapsed = Date.now() - start;
console.log(elapsed >= 0);
```

---

## 3. Measuring The Cached Cost

A memoized version of the exact same function stores every result the moment it's first computed so every repeated call after that first one returns essentially instantly.

```javascript
function memoize(fn) {
    let cache = new Map();
    return function (n) {
        if (cache.has(n)) return cache.get(n);
        let result = fn(n);
        cache.set(n, result);
        return result;
    };
}
function fibonacci(n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}
let memoFib = memoize(fibonacci);
memoFib(28);
let start = Date.now();
memoFib(28);
let elapsed = Date.now() - start;
console.log(elapsed < 5);
```

> 💡 **Why Memoize For Performance?**
> 
> Memoizing an expensive computation trades a small amount of memory for a large measurable speed improvement on repeated calls. Timing an uncached run against a cached run turns that improvement from a theory into an actual measured number.

---

## 4. The Memory Tradeoff Behind Performance Gains

An unbounded cache keeps growing forever the longer a memoized function runs which trades a genuinely real memory cost for the speed benefit it delivers on repeated calls.

![Caching every result forever trades growing memory usage for faster repeated calls](../images/js-memoization-m25/1789585903664-657164749.png)

*This tradeoff needs to be managed rather than ignored in a long running application*

```javascript
function memoize(fn) {
    let cache = new Map();
    let wrapped = function (n) {
        if (cache.has(n)) return cache.get(n);
        let result = fn(n);
        cache.set(n, result);
        return result;
    };
    wrapped.cacheSize = () => cache.size;
    return wrapped;
}
let cached = memoize(n => n * 2);
cached(1);
cached(2);
cached(3);
console.log(cached.cacheSize() === 3);
```

---

## 5. Limiting Cache Size With Eviction

A cache with a fixed size limit evicts its oldest entry once that limit is reached which keeps memory usage bounded rather than letting a cache grow without any limit at all.

![A size limited cache evicts its oldest entry to make room for a new one](../images/js-memoization-m25/1789585904866-48506174.png)

*This keeps memory usage bounded instead of growing without any limit*

```javascript
function memoizeLimited(fn, limit) {
    let cache = new Map();
    let calls = 0;
    let wrapped = function (n) {
        if (cache.has(n)) return cache.get(n);
        calls++;
        if (cache.size >= limit) {
            let oldestKey = cache.keys().next().value;
            cache.delete(oldestKey);
        }
        let result = fn(n);
        cache.set(n, result);
        return result;
    };
    wrapped.calls = () => calls;
    return wrapped;
}
let limited = memoizeLimited(n => n * 2, 2);
limited(1);
limited(2);
limited(3);
limited(1);
console.log(limited.calls() === 4);
```

---

## 6. When Memoization Doesn't Help Performance

A cheap function or one rarely called with the exact same argument twice gains little to nothing from memoization since the caching overhead itself can outweigh any real benefit.

| Situation | Memoization Benefit |
|---|---|
| Expensive repeated call | large measurable speedup |
| Cheap or rarely repeated call | little to no real benefit |

> **React's useMemo Applies This Same Idea**
> 
> A framework like React offers a useMemo hook caching an expensive calculation's result between renders following exactly this same performance driven memoization pattern.

---

## 7. An Analogy For Performance Memoization

Memoizing for performance behaves like a chef pre chopping ingredients for a dish ordered constantly while never bothering with the same prep work for a dish nobody ever actually orders twice.

> 💡 **An Analogy For Performance Memoization**
> 
> Memoizing for performance is like a chef pre chopping ingredients for a dish ordered constantly. That same prep work makes no sense for a dish nobody ever actually orders twice since the effort would simply go to waste.

---

## 8. Comparing The Real Speedup Ratio

Dividing the uncached elapsed time by the cached elapsed time produces a concrete speedup ratio turning memoization's benefit into one single comparable number.

```javascript
function fibonacci(n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}
function memoize(fn) {
    let cache = new Map();
    return function (n) {
        if (cache.has(n)) return cache.get(n);
        let result = fn(n);
        cache.set(n, result);
        return result;
    };
}
let memoFib = memoize(fibonacci);
let uncachedStart = Date.now();
fibonacci(26);
let uncachedTime = Math.max(Date.now() - uncachedStart, 1);
memoFib(26);
let cachedStart = Date.now();
memoFib(26);
let cachedTime = Math.max(Date.now() - cachedStart, 1);
console.log(uncachedTime / cachedTime >= 1);
```

---

## 9. Common Mistakes

- Memoizing a cheap function where the caching overhead outweighs any real benefit
- Letting an unbounded cache grow forever inside a long running application
- Assuming memoization helps without ever actually measuring a real speedup
- Memoizing a function whose result depends on something beyond its own arguments

---

## 10. Key Takeaways

- Memoization trades memory for a measurable speed improvement on repeated calls
- Timing an uncached run against a cached run turns that benefit into a real number
- An unbounded cache trades growing memory usage for that same speed benefit
- A size limited cache evicts its oldest entry to keep memory usage bounded
- Cheap or rarely repeated functions gain little from memoization overall

