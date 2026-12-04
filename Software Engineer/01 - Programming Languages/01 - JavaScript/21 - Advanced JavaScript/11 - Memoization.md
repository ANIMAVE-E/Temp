# Memoization

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-memoization

Closures earlier in this module showed how a returned function can privately remember data across separate calls.

Memoization applies that exact same private memory to performance by caching a function's earlier results so identical work never repeats.

![Memoization stores a function's result then reuses it for the same argument later](../images/js-memoization/1789458478407-320344783.png)

*The cached result is returned instantly instead of being recomputed*

---

## 1. What Memoization Actually Means

A memoized function checks whether it has already computed a result for the given argument before deciding whether to compute anything at all.

```javascript
function memoize(fn) {
    let cache = {};
    return function (n) {
        if (n in cache) {
            return cache[n];
        }
        let result = fn(n);
        cache[n] = result;
        return result;
    };
}
```

---

## 2. Tracing A Cache Hit Versus A Cache Miss

The very first call for a given argument always misses the cache while every later call for that exact same argument hits it instead.

![A memoized function checks its cache before deciding whether to compute anything](../images/js-memoization/1789458479250-551760640.png)

*A cache hit returns instantly while a cache miss computes and stores the result*

```javascript
function memoize(fn) {
    let cache = {};
    return function (n) {
        if (n in cache) return cache[n];
        let result = fn(n);
        cache[n] = result;
        return result;
    };
}
function slowSquare(n) {
    console.log("computing for", n);
    return n * n;
}
let memoSquare = memoize(slowSquare);
console.log(memoSquare(4));
console.log(memoSquare(4));
console.log(memoSquare(5));
```

---

## 3. Why Memoization Matters For Expensive Work

A computation that takes real time to run benefits the most from memoization since repeating it for the same input wastes effort that was already spent once.

![Memoization prevents an expensive computation from ever repeating unnecessarily](../images/js-memoization/1789458479834-890841989.png)

*The first call pays the cost while every later identical call reuses the answer*

```javascript
function fibonacci(n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}
function memoize(fn) {
    let cache = {};
    return function (n) {
        if (n in cache) return cache[n];
        let result = fn(n);
        cache[n] = result;
        return result;
    };
}
let memoFib = memoize(fibonacci);
console.log(memoFib(10));
console.log(memoFib(10));
```

---

## 4. The Cache Lives Inside A Closure

The cache object stays completely private inside the closure returned by memoize since nothing outside that returned function can ever read or modify it directly.

![A memoized function's cache is held privately inside a closure](../images/js-memoization/1789458480384-594613068.png)

*Nothing outside the returned function can read or modify that cache directly*

> 💡 **What Is Memoization?**
> 
> Memoization is a technique for caching a function's results so that calling it again with an argument already seen before returns the stored result instantly. The cache itself lives privately inside a closure created when the memoized function is defined.

---

## 5. Memoizing Functions With Multiple Arguments

A function taking more than one argument needs a cache key built from every argument together rather than relying on a single value alone.

```javascript
function memoize(fn) {
    let cache = {};
    return function (...args) {
        let key = JSON.stringify(args);
        if (key in cache) return cache[key];
        let result = fn(...args);
        cache[key] = result;
        return result;
    };
}
function add(a, b) {
    console.log("computing", a, b);
    return a + b;
}
let memoAdd = memoize(add);
console.log(memoAdd(2, 3));
console.log(memoAdd(2, 3));
```

---

## 6. Using A Map Instead Of A Plain Object

A Map covered earlier in this module avoids the string coercion a plain object forces on every key which matters when the cached argument isn't naturally a string.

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
let memoDouble = memoize(n => n * 2);
console.log(memoDouble(5));
console.log(memoDouble(5));
```

> **Memoization Trades Memory For Speed**
> 
> A growing cache consumes more memory the longer a memoized function runs which is a deliberate tradeoff favoring speed over memory in situations where recomputation would be slower.

---

## 7. An Analogy For Memoization

A memoized function behaves like a student who writes down an answer after solving a problem once so the next identical problem never needs solving again.

> 💡 **An Analogy For Memoization**
> 
> A memoized function is like a student who writes every solved answer into a notebook. The next time an identical problem appears the student simply reads the notebook instead of solving the problem all over again.

---

## 8. Memoization Versus Ordinary Caching

Memoization is really just caching applied specifically to a function's own return value rather than a separate broader concept requiring its own distinct machinery.

```javascript
function memoize(fn) {
    let cache = new Map();
    return function (n) {
        if (cache.has(n)) {
            console.log("cache hit for", n);
            return cache.get(n);
        }
        console.log("cache miss for", n);
        let result = fn(n);
        cache.set(n, result);
        return result;
    };
}
let memoTriple = memoize(n => n * 3);
console.log(memoTriple(2));
console.log(memoTriple(2));
```

---

## 9. Common Mistakes

- Memoizing a function whose result depends on something beyond its arguments alone
- Letting an unbounded cache grow forever without ever limiting or clearing it
- Using a plain object as a cache when arguments aren't naturally safe string keys
- Assuming memoization helps a function that never repeats the exact same argument

---

## 10. Key Takeaways

- Memoization caches a function's results so identical arguments reuse the stored answer
- The cache lives privately inside a closure created when the memoized function is defined
- Expensive computations benefit the most since repeated work is avoided entirely
- Multiple arguments require a combined cache key built from every argument together
- Memoization trades memory for speed by storing results instead of recomputing them

