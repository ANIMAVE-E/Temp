# WeakSet

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-weakset

WeakMap in the previous topic stores a key and an associated value while letting that key still be garbage collected normally.

WeakSet applies that exact same weak reference idea to a plain collection of objects rather than key value pairs and this topic looks at exactly how it differs from WeakMap.

![WeakSet is a set of objects that doesn't prevent garbage collection](../images/js-weakset/1789457082196-20819267.png)

*It applies the same weak reference idea WeakMap uses to a simpler collection*

---

## 1. What A WeakSet Actually Is

A WeakSet stores a collection of objects without preventing any of them from being garbage collected once nothing else in the program still references them.

> 💡 **What Is A WeakSet?**
> 
> A WeakSet is a collection storing objects rather than key value pairs where membership in the set doesn't prevent an object from being garbage collected. It's commonly used to track whether a specific object has some property such as already being processed without needing to modify that object directly.

---

## 2. WeakSet Versus WeakMap

WeakMap associates each object with some additional value while WeakSet simply tracks whether an object is a member at all without storing any extra data alongside it.

![WeakMap stores an associated value while WeakSet only tracks membership](../images/js-weakset/1789457083473-1535168.png)

*Choosing between them depends on whether extra data actually needs storing*

| Aspect | WeakMap | WeakSet |
|---|---|---|
| Stores | a key and an associated value | just the objects themselves |
| Typical use | attaching metadata to an object | tracking simple membership |
| Keys or members | must be objects | must be objects |

---

## 3. Checking Membership

has checks whether a specific object is currently a member of the WeakSet which is really the entire purpose a WeakSet actually serves.

![WeakSet tracks whether an object is a member at all](../images/js-weakset/1789457084090-21757722.png)

*No additional associated data is ever stored alongside it*

```javascript
let visited = new WeakSet();
let page = { url: "/home" };
visited.add(page);
console.log(visited.has(page)); // true
console.log(visited.has({ url: "/home" })); // false, a genuinely different object
```

---

## 4. A Practical Use Case

Marking an object as already visited or already processed fits naturally in a WeakSet since it avoids adding a custom marker property directly onto the object itself.

![Marking an object as already visited without modifying it directly](../images/js-weakset/1789457084655-376424718.png)

*This is exactly the kind of lightweight tracking a WeakSet was designed for*

```javascript
let processed = new WeakSet();
function processOnce(item) {
    if (processed.has(item)) {
        console.log("already processed, skipping");
        return;
    }
    processed.add(item);
    console.log("processing for the first time");
}
let task = {};
processOnce(task);
processOnce(task);
```

---

## 5. WeakSet Members Must Be Objects

Just like WeakMap keys every WeakSet member must be an object since a primitive value has no way to be garbage collected the way an object living in the heap actually can.

```javascript
let weak = new WeakSet();
try {
    weak.add("a plain string"); // throws since a primitive can't be added to a WeakSet
} catch (err) {
    console.log(err.name); // TypeError
}
```

> **WeakSet Is Also Not Iterable**
> 
> Consistent with WeakMap a WeakSet has no way to iterate over or list its current members since which objects remain depends entirely on garbage collection timing a program can't reliably observe.

---

## 6. Removing A Member

delete removes a specific object from the WeakSet directly which is useful when something genuinely needs to be marked as no longer processed or no longer visited.

```javascript
let visited = new WeakSet();
let page = {};
visited.add(page);
visited.delete(page);
console.log(visited.has(page)); // false
```

> 💡 **An Analogy For WeakSet**
> 
> A WeakSet is like a checklist tracking which specific physical items have already been inspected rather than a filing system storing detailed notes about each one. It only ever answers yes or no to whether a given item has already been seen.

---

## 7. Tracking DOM Elements Without Leaking

A WeakSet fits naturally for marking which specific DOM elements have already had a certain behavior attached without preventing those elements from being reclaimed once they're eventually removed from the page.

```javascript
let enhanced = new WeakSet();
function enhanceElement(el) {
    if (enhanced.has(el)) return;
    enhanced.add(el);
    console.log("enhancement applied for the first time");
}
let el = {}; // standing in for a real DOM element
enhanceElement(el);
enhanceElement(el);
```

---

## 8. A Quick Reference Table

| Method | Purpose |
|---|---|
| add | adds an object to the WeakSet |
| has | checks whether a specific object is currently a member |
| delete | removes a specific object from the WeakSet |
| Not available | no way to iterate list or count current members |

---

## 9. Common Mistakes

- Trying to add a primitive value to a WeakSet
- Expecting to iterate over or count a WeakSet's current members
- Reaching for WeakMap when only simple membership tracking was actually needed
- Assuming two objects with identical content count as the same WeakSet member

---

## 10. Key Takeaways

- A WeakSet stores objects without preventing them from being garbage collected
- It tracks simple membership rather than associating extra data the way WeakMap does
- Every WeakSet member must be an object rather than any arbitrary value
- A WeakSet has no way to iterate over or list its current members
- It fits naturally for lightweight tracking like marking an object as already processed

