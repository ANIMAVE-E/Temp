# Memory Optimization

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-memory-optimization

Memory management earlier in this course explained how garbage collection reclaims memory a program no longer references.

Memory optimization goes a step further by actively shaping how a program allocates and structures its data in the first place to keep overall memory usage genuinely low.

![Memory optimization shapes how a program allocates data to keep usage low](../images/js-memory-optimization/1789586120899-30231199.png)

*This builds directly on the garbage collection concepts covered earlier*

---

## 1. Measuring Memory Usage Directly

process.memoryUsage reports exactly how much heap memory a running script is currently using which turns memory optimization from a guess into something actually measured.

![process.memoryUsage reports the current heap size as a real number](../images/js-memory-optimization/1789586121987-6363039.png)

*This turns memory optimization from a guess into something actually measured*

```javascript
let usage = process.memoryUsage();
console.log(typeof usage.heapUsed === "number");
console.log(usage.heapUsed > 0);
```

---

## 2. Avoiding Unnecessary Allocations In A Loop

Creating a brand new object or array inside every iteration of a hot loop forces the garbage collector to work far harder than reusing one single object would.

```javascript
function wasteful(n) {
    let results = [];
    for (let i = 0; i < n; i++) {
        results.push({ value: i });
    }
    return results.length;
}
console.log(wasteful(1000) === 1000);
```

---

## 3. Reusing An Object Instead Of Recreating It

Mutating one existing object across many iterations avoids the repeated allocation a fresh object every single time would otherwise require.

```javascript
function efficient(n) {
    let reused = { value: 0 };
    let total = 0;
    for (let i = 0; i < n; i++) {
        reused.value = i;
        total += reused.value;
    }
    return total;
}
console.log(efficient(1000) === 499500);
```

> 💡 **What Is Memory Optimization?**
> 
> Memory optimization actively shapes how a program allocates and structures data to keep overall memory usage low and measures that directly through process.memoryUsage rather than guessing. Reusing objects and typed arrays are two concrete techniques.

---

## 4. Typed Arrays For Large Numeric Data

A typed array like Float64Array stores numbers in a fixed compact binary layout using noticeably less memory per element than a plain array holding the exact same numeric values.

![A typed array stores numbers in a fixed compact memory layout](../images/js-memory-optimization/1789586122783-654507712.png)

*This uses noticeably less memory per element than a plain array of numbers*

```javascript
let plainArray = [1, 2, 3, 4, 5];
let typedArray = new Float64Array([1, 2, 3, 4, 5]);
console.log(typedArray.length === plainArray.length);
console.log(typedArray[2] === plainArray[2]);
```

---

## 5. Object Pooling

A pool of pre created objects reused repeatedly avoids the allocation churn a constant cycle of creating and discarding new objects would otherwise force onto the garbage collector.

![Object pooling reuses existing objects instead of repeatedly creating and discarding new ones](../images/js-memory-optimization/1789586124605-244051527.png)

*This avoids the allocation churn that repeated creation would otherwise force*

```javascript
function createPool(size) {
    let pool = [];
    for (let i = 0; i < size; i++) {
        pool.push({ inUse: false, value: null });
    }
    return pool;
}
function acquire(pool) {
    let obj = pool.find(o => !o.inUse);
    if (obj) obj.inUse = true;
    return obj;
}
let pool = createPool(2);
let first = acquire(pool);
console.log(first.inUse === true);
```

---

## 6. Avoiding Closures That Retain Large Data

A closure capturing a large piece of data keeps that entire piece alive in memory for as long as the closure itself survives even if the returned function only ever needs a tiny part of it.

```javascript
function processLargeData(bigArray) {
    let summary = bigArray.length;
    return function () {
        return summary;
    };
}
let getSummary = processLargeData(new Array(1000).fill(0));
console.log(getSummary() === 1000);
```

---

## 7. Choosing Compact Data Structures

A Set or Map often uses memory more efficiently than a plain array for lookup heavy tasks since it avoids the linear scanning cost that would otherwise force a much larger structure to compensate.

| Structure | Best For |
|---|---|
| Array | ordered sequential data |
| Set or Map | fast membership or key based lookups |

> **Measure Before Optimizing**
> 
> Optimizing memory usage without first measuring it risks spending real effort on a change that barely moves the actual number process.memoryUsage would report.

---

## 8. An Analogy For Memory Optimization

Memory optimization behaves like packing a suitcase deliberately choosing compact items and reusing the same travel kit rather than tossing in a brand new container for every single small thing.

> 💡 **An Analogy For Memory Optimization**
> 
> Memory optimization is like packing a suitcase deliberately. Choosing compact items and reusing the same travel kit fits everything in far more efficiently than tossing in a brand new container for every single small thing.

---

## 9. Common Mistakes

- Optimizing memory usage without ever measuring it with process.memoryUsage first
- Allocating a fresh object inside a hot loop instead of reusing one
- Using a plain array for large numeric data instead of a typed array
- Letting a closure retain far more data than the returned function actually needs

---

## 10. Key Takeaways

- process.memoryUsage turns memory optimization into something actually measured
- Reusing objects in a hot loop avoids unnecessary repeated allocation
- Typed arrays store numeric data in a noticeably more compact memory layout
- Object pooling avoids the allocation churn of constant creation and discarding
- A closure should only retain the specific data the returned function actually needs

