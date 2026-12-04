# WeakMap

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-weakmap

Memory leaks in the previous topic covered several common ways something can accidentally stay reachable longer than it actually should.

WeakMap is a built in tool specifically designed to avoid exactly that category of leak since its keys don't prevent garbage collection the way a regular Map's keys would.

![A WeakMap's keys don't prevent garbage collection](../images/js-weakmap/1789456994000-941429827.png)

*This is the single defining trait that makes WeakMap genuinely different from Map*

---

## 1. The Problem With A Regular Map

Using an object as a key in a regular Map keeps that object reachable for as long as the map itself exists even if nothing else in the program still needs it.

> 💡 **What Is A WeakMap?**
> 
> A WeakMap is a key value collection where the keys must be objects and unlike a regular Map those keys don't count as a reachable reference for garbage collection purposes. This lets a WeakMap store data associated with an object without preventing that object from being collected once nothing else references it.

![A regular Map's keys stay reachable as long as the map exists](../images/js-weakmap/1789456994821-209260880.png)

*This alone can cause exactly the kind of leak the previous topic covered*

---

## 2. How WeakMap Solves This

A WeakMap's key doesn't count as a reachable reference at all which means the object used as a key can still be garbage collected normally once nothing else in the program references it.

![A WeakMap key doesn't prevent garbage collection](../images/js-weakmap/1789456995437-864624989.png)

*The key can still be collected normally once nothing else references it*

```javascript
let cache = new WeakMap();
let user = { name: "Maya" };
cache.set(user, "some associated metadata");
console.log(cache.get(user));
user = null; // once nothing else references the original object it becomes eligible for collection
```

---

## 3. WeakMap Keys Must Be Objects

Unlike a regular Map which accepts any value as a key a WeakMap specifically requires every key to be an object since a primitive value can never actually be garbage collected the way an object can.

```javascript
let weak = new WeakMap();
try {
    weak.set("a string key", "value"); // throws since a primitive can't be a WeakMap key
} catch (err) {
    console.log(err.name); // TypeError
}
```

---

## 4. A Practical Use Case

A WeakMap fits naturally for attaching private metadata to an object such as caching an expensive computation's result without preventing that original object from eventually being collected.

![Attaching metadata without preventing eventual collection](../images/js-weakmap/1789456996005-574226675.png)

*This is exactly the kind of use case a WeakMap was designed for*

```javascript
let computeCache = new WeakMap();
function expensiveComputation(obj) {
    if (computeCache.has(obj)) return computeCache.get(obj);
    let result = JSON.stringify(obj).length; // standing in for something genuinely expensive
    computeCache.set(obj, result);
    return result;
}
let data = { value: 42 };
console.log(expensiveComputation(data));
console.log(expensiveComputation(data)); // reused from the cache
```

---

## 5. WeakMap Is Not Iterable

A WeakMap deliberately has no way to list its keys or iterate over its entries since which keys still exist depends entirely on garbage collection timing that a program has no reliable way to observe.

> **This Is A Deliberate Design Choice**
> 
> If a WeakMap were iterable the exact moment an entry disappeared would depend on unpredictable garbage collection timing which is exactly the kind of inconsistency the API was designed to avoid entirely.

> 💡 **An Analogy For WeakMap**
> 
> A WeakMap is like a sticky note attached to a physical object rather than a separate filing cabinet entry referencing it. Once the object itself is thrown away the sticky note naturally goes with it instead of lingering behind in some drawer.

---

## 6. The Full WeakMap API

WeakMap supports set get has and delete exactly like a regular Map does since the difference between the two is purely about garbage collection behavior rather than the actual method surface.

```javascript
let wm = new WeakMap();
let key = {};
wm.set(key, "value");
console.log(wm.has(key));
console.log(wm.get(key));
wm.delete(key);
console.log(wm.has(key));
```

---

## 7. Tracking Whether An Object Has Been Processed

A WeakMap fits naturally for marking whether a given object has already been processed by some function without needing to add any new property directly onto that object itself.

```javascript
let processed = new WeakMap();
function processOnce(obj) {
    if (processed.has(obj)) {
        console.log("already processed, skipping");
        return;
    }
    processed.set(obj, true);
    console.log("processing for the first time");
}
let item = {};
processOnce(item);
processOnce(item);
```

---

## 8. A Quick Reference Table

| Aspect | Map | WeakMap |
|---|---|---|
| Key types allowed | any value | objects only |
| Prevents garbage collection | yes for as long as the map exists | no the key can still be collected |
| Iterable | yes | no |
| Typical use | general purpose key value storage | attaching metadata without leaking memory |

---

## 9. Common Mistakes

- Trying to use a primitive value as a WeakMap key
- Expecting to iterate over or list a WeakMap's current entries
- Reaching for a regular Map when the leak avoiding behavior of WeakMap was actually needed
- Assuming a WeakMap entry disappears at some specific predictable moment

---

## 10. Key Takeaways

- A WeakMap's keys don't prevent garbage collection the way a regular Map's keys would
- Every WeakMap key must be an object rather than any arbitrary value
- This makes WeakMap ideal for attaching metadata without causing a memory leak
- A WeakMap deliberately has no way to iterate over or list its current entries
- Its design directly addresses the exact leak pattern the previous topic covered

