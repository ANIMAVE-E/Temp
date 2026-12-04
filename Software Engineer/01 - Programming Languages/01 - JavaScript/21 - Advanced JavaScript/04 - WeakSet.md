# WeakSet

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-weakset-m21

The memory management module earlier in this course already covered WeakSet specifically for tracking whether an object was already processed.

This topic looks at two more specific practical patterns built on that same foundation namely branding objects without a visible marker and detecting a cycle while traversing an object graph.

![This topic covers branding and cycle detection specifically](../images/js-weakset-m21/1789457757524-282344987.png)

*The general already processed pattern was covered earlier in this course*

---

## 1. Branding An Object Without A Visible Marker

A WeakSet can track which specific objects belong to a certain category entirely externally which avoids adding any new property directly onto those objects themselves.

> 💡 **What Is The Branding Pattern?**
> 
> The branding pattern uses a WeakSet to track which objects belong to a specific category entirely outside the objects themselves. Unlike adding a visible flag property this keeps the object's own shape completely unchanged while still letting code reliably check membership later.

![A WeakSet tracks category membership without touching the object](../images/js-weakset-m21/1789457758358-704283727.png)

*The object's own shape stays completely unchanged this way*

---

## 2. A Branding Example

Marking which specific request objects have already passed a validation step can use a WeakSet rather than adding a validated property directly onto each request.

```javascript
const validatedRequests = new WeakSet();
function validate(request) {
    console.log("validating request for", request.path);
    validatedRequests.add(request);
}
function handle(request) {
    if (!validatedRequests.has(request)) {
        throw new Error("request must be validated first");
    }
    console.log("handling request for", request.path);
}
let request = { path: "/users" };
validate(request);
handle(request);
```

---

## 3. Branding Versus A Visible Property

Adding a visible property directly onto the object works too but a WeakSet keeps that marker completely invisible to anything inspecting the object's own properties such as JSON.stringify or a for in loop.

![A WeakSet marker stays invisible unlike a direct property](../images/js-weakset-m21/1789457759474-551067105.png)

*This matters when the object's own shape genuinely needs to stay clean*

| Approach | Visible On The Object Itself |
|---|---|
| A WeakSet based marker | no since it stays completely external to the object |
| A direct property flag | yes it shows up in JSON.stringify and for in loops |

---

## 4. Detecting A Cycle While Traversing An Object Graph

A WeakSet tracking which objects have already been visited during a traversal prevents an infinite loop when that object graph happens to contain a circular reference.

![A WeakSet tracks visited objects during traversal](../images/js-weakset-m21/1789457758924-833119888.png)

*This prevents an infinite loop when a circular reference exists*

```javascript
function countNodes(obj, visited = new WeakSet()) {
    if (typeof obj !== "object" || obj === null) return 0;
    if (visited.has(obj)) return 0; // already visited, avoiding an infinite loop
    visited.add(obj);
    let count = 1;
    for (let key in obj) {
        count += countNodes(obj[key], visited);
    }
    return count;
}
let a = { name: "a" };
let b = { name: "b", ref: a };
a.ref = b; // a genuine circular reference
console.log(countNodes(a));
```

> **This Same Idea Powers JSON.stringify's Own Safety Check**
> 
> JSON.stringify itself throws a TypeError on a genuinely circular structure using essentially this same tracking idea internally which is exactly why serializing a circular object always fails immediately rather than hanging forever.

---

## 5. Why WeakSet Fits Both Patterns Well

Both branding and cycle detection only ever need a simple yes or no membership check which is precisely what WeakSet already provides while also avoiding keeping every visited object alive forever afterward.

```javascript
function isBranded(set, obj) {
    return set.has(obj);
}
let brands = new WeakSet();
let item = {};
brands.add(item);
console.log(isBranded(brands, item));
```

> 💡 **An Analogy For These WeakSet Patterns**
> 
> Branding with a WeakSet is like a security guard recognizing familiar faces from memory rather than requiring everyone to wear a visible badge. Cycle detection works the same way by remembering which paths have already been walked to avoid looping back through them again.

---

## 6. Combining Branding With A WeakMap For Extra Data

A WeakSet answers only a yes or no question and a WeakMap can be layered alongside it when a program also needs to remember additional details about why a specific object was branded that way.

```javascript
let flagged = new WeakSet();
let reasons = new WeakMap();
function flag(obj, reason) {
    flagged.add(obj);
    reasons.set(obj, reason);
}
let item = {};
flag(item, "failed validation");
console.log(flagged.has(item), reasons.get(item));
```

---

## 7. A Simpler Alternative For Small Fixed Graphs

For a genuinely small and fixed object graph a simple depth limit can sometimes substitute for full cycle detection though a WeakSet remains the more reliable general solution for a graph of unknown shape.

```javascript
function countWithDepthLimit(obj, depth = 0, maxDepth = 5) {
    if (depth > maxDepth || typeof obj !== "object" || obj === null) return 0;
    let count = 1;
    for (let key in obj) {
        count += countWithDepthLimit(obj[key], depth + 1, maxDepth);
    }
    return count;
}
console.log(countWithDepthLimit({ a: { b: { c: 1 } } }));
```

---

## 8. A Quick Reference Table

| Pattern | What The WeakSet Tracks |
|---|---|
| Branding | which objects belong to a specific category |
| Cycle detection | which objects have already been visited during traversal |
| Shared trait | both only need a simple membership check |

---

## 9. Common Mistakes

- Adding a visible flag property when a WeakSet would keep the object's shape cleaner
- Forgetting to pass the same visited WeakSet through every recursive call
- Reaching for a regular Set for cycle detection and accidentally keeping every node alive
- Assuming two structurally identical objects count as the same WeakSet member

---

## 10. Key Takeaways

- A WeakSet can brand objects as belonging to a category without a visible property
- This keeps the object's own shape completely unchanged for inspection or serialization
- A WeakSet tracking visited objects prevents an infinite loop during graph traversal
- JSON.stringify relies on essentially this same idea to detect circular structures
- Both patterns rely on WeakSet's simple fast membership check without leaking memory

