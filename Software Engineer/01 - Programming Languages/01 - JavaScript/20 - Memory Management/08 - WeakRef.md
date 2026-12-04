# WeakRef

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-weakref

WeakMap and WeakSet in the last two topics both apply weak references specifically within the context of a collection.

WeakRef takes that same weak reference idea and applies it directly to a single standalone object without needing any collection wrapped around it at all.

![WeakRef holds a weak reference to a single object directly](../images/js-weakref/1789457175340-167488372.png)

*This is the most direct and minimal form of a weak reference*

---

## 1. What A WeakRef Actually Is

A WeakRef wraps a single object and holds a reference to it that doesn't prevent that object from being garbage collected the same way a WeakMap key or WeakSet member wouldn't.

> 💡 **What Is A WeakRef?**
> 
> A WeakRef is an object wrapping a weak reference to a single target object. Calling deref returns that target object if it's still alive or undefined once it has actually been garbage collected letting code hold a reference without preventing collection.

---

## 2. Creating A WeakRef

new WeakRef takes the object to wrap and returns a WeakRef instance holding a weak reference to it rather than a normal strong reference.

```javascript
let obj = { name: "Maya" };
let weakReference = new WeakRef(obj);
console.log(weakReference.deref().name);
```

---

## 3. Reading The Value With deref

deref returns the original object as long as it's still alive but returns undefined instead once that object has actually been garbage collected.

![deref returns the object while alive or undefined once collected](../images/js-weakref/1789457176141-31294984.png)

*This is the only way to actually read through a WeakRef*

```javascript
let obj = { value: 42 };
let ref = new WeakRef(obj);
let current = ref.deref();
console.log(current ? current.value : "already collected");
```

---

## 4. WeakRef Versus WeakMap And WeakSet

WeakMap and WeakSet both apply weak references within a collection while WeakRef applies that same idea directly to one single standalone object without needing any surrounding collection at all.

![WeakMap and WeakSet wrap weak references in a collection](../images/js-weakref/1789457176756-657179063.png)

*WeakRef applies the same idea to one single object directly*

| Tool | Wraps |
|---|---|
| WeakMap | a key value collection with weakly referenced keys |
| WeakSet | a collection of weakly referenced objects |
| WeakRef | a weak reference to exactly one single object |

---

## 5. Why WeakRef Requires Real Caution

WeakRef is a genuinely advanced tool and most real code never actually needs it directly since WeakMap and WeakSet already cover the overwhelming majority of practical weak reference use cases.

![WeakRef is an advanced tool most code never actually needs](../images/js-weakref/1789457177356-872030913.png)

*WeakMap and WeakSet already cover most practical use cases*

> **Reaching For WeakRef Directly Is Rare**
> 
> The official documentation itself recommends avoiding WeakRef unless there's a genuinely specific need for it since misusing it can introduce subtle bugs that are difficult to reason about and even harder to debug reliably.

---

## 6. A Narrow Practical Use Case

A cache that should let its entries be collected under real memory pressure rather than always keeping them alive indefinitely is one of the few genuinely appropriate uses for WeakRef.

```javascript
let cache = new Map();
function getCachedOrCreate(key, factory) {
    let ref = cache.get(key);
    let existing = ref ? ref.deref() : undefined;
    if (existing) return existing;
    let created = factory();
    cache.set(key, new WeakRef(created));
    return created;
}
let value = getCachedOrCreate("item", () => ({ data: "expensive to create" }));
console.log(value.data);
```

> 💡 **An Analogy For WeakRef**
> 
> A WeakRef is like a note reminding you where something was left rather than an actual claim ticket guaranteeing it's still there. Checking that note might reveal the item is still exactly where you left it or that it's already been cleared away entirely.

---

## 7. FinalizationRegistry A Related Tool

FinalizationRegistry works alongside WeakRef letting code register a callback that runs after an object has actually been garbage collected which is another genuinely advanced tool deserving the same caution as WeakRef itself.

```javascript
let registry = new FinalizationRegistry((heldValue) => {
    console.log("cleanup callback would eventually run for:", heldValue);
});
let obj = {};
registry.register(obj, "identifier for obj");
console.log("registered for eventual cleanup notification");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| new WeakRef(obj) | wraps a single object in a weak reference |
| deref() | returns the object if alive or undefined if already collected |
| Typical use | a narrow specific case like a memory pressure aware cache |
| Recommendation | avoid unless there's a genuinely specific need for it |

---

## 9. Common Mistakes

- Reaching for WeakRef when WeakMap or WeakSet would already solve the problem simply
- Forgetting deref can return undefined at any point once the object is collected
- Using WeakRef casually without a genuinely specific reason that actually needs it
- Assuming a WeakRef's target is guaranteed to survive between two separate deref calls

---

## 10. Key Takeaways

- A WeakRef wraps a weak reference to a single standalone object
- deref returns that object while alive or undefined once it's been collected
- WeakMap and WeakSet apply weak references within a collection while WeakRef applies it directly
- WeakRef is a genuinely advanced tool most real code never actually needs
- A memory pressure aware cache is one of the few appropriate uses for it

