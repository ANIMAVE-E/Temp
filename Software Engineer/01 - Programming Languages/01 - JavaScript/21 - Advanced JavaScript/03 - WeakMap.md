# WeakMap

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-weakmap-m21

The memory management module earlier in this course already covered WeakMap specifically as a tool for avoiding a memory leak.

This topic revisits WeakMap from a different angle since it's also a genuinely useful pattern for implementing true private data on an object before native private class fields even existed.

![This topic focuses on WeakMap's private data pattern specifically](../images/js-weakmap-m21/1789457653473-393226154.png)

*The memory leak angle was already covered earlier in this course*

---

## 1. WeakMap As A Private Data Pattern

Storing an instance's private data in a WeakMap defined outside the class entirely means code outside that same module has no way to reach it since it was never exposed as a regular property at all.

> 💡 **What Is The WeakMap Private Data Pattern?**
> 
> The WeakMap private data pattern stores an object's private information in a WeakMap defined outside a class and keyed by each instance. Since the WeakMap itself is never exposed code outside that module has no way to reach the data directly achieving true privacy before native private class fields existed.

---

## 2. A Worked Example

Defining a WeakMap in the same file as a class and using each instance as its key lets that class store genuinely private data completely inaccessible from outside that file.

![A WeakMap outside the class stores each instance's private data](../images/js-weakmap-m21/1789457654430-894174615.png)

*Code outside the module has no way to reach it directly at all*

```javascript
const privateBalances = new WeakMap();
class Account {
    constructor(initialBalance) {
        privateBalances.set(this, initialBalance);
    }
    getBalance() {
        return privateBalances.get(this);
    }
    deposit(amount) {
        privateBalances.set(this, privateBalances.get(this) + amount);
    }
}
let account = new Account(100);
account.deposit(50);
console.log(account.getBalance());
console.log(account.privateBalances); // undefined, since it was never a real property at all
```

---

## 3. WeakMap Pattern Versus Native Private Fields

Module 9 covered native private class fields using the hash prefix and those largely replaced this WeakMap pattern for new code though it's still genuinely worth recognizing in older codebases.

![Two genuinely different ways to achieve true object privacy](../images/js-weakmap-m21/1789457655029-2765596.png)

*Native private fields are the modern preferred choice for new code*

| Approach | Detail |
|---|---|
| WeakMap pattern | older approach still seen in existing codebases |
| Native private fields | the modern hash prefixed syntax covered back in Module 9 |

---

## 4. Why WeakMap Specifically Rather Than Map

Using a WeakMap instead of a regular Map for this pattern means an instance's private data doesn't keep that instance alive forever the moment nothing else in the program still references it either.

```javascript
const data = new WeakMap();
class Widget {
    constructor() {
        data.set(this, { created: Date.now() });
    }
}
let widget = new Widget();
widget = null; // the widget and its private data can both now be garbage collected together
```

---

## 5. WeakMap Has No size Or Iteration

Consistent with what was already covered a WeakMap used this way still has no size property and no way to iterate over which instances currently have data stored.

![WeakMap still has no size property or iteration support](../images/js-weakmap-m21/1789457655630-848298697.png)

*This limitation applies here exactly the same way it always does*

> **This Is Rarely A Real Limitation Here**
> 
> Since each instance already knows its own private data through the class's own methods needing to iterate over every instance's private data from outside the class is rarely something the pattern actually needs to support.

---

## 6. Multiple WeakMaps For Multiple Private Properties

A class needing several distinct pieces of private data can use one separate WeakMap for each piece or store them together as one single object value per instance.

```javascript
const names = new WeakMap();
const ages = new WeakMap();
class Person {
    constructor(name, age) {
        names.set(this, name);
        ages.set(this, age);
    }
    describe() {
        return names.get(this) + " is " + ages.get(this);
    }
}
console.log(new Person("Maya", 30).describe());
```

> 💡 **An Analogy For The WeakMap Pattern**
> 
> The WeakMap private data pattern is like a locked filing cabinet kept in a separate room rather than a drawer built directly into each desk. Only someone with the room's own key can ever actually reach what's stored inside it.

---

## 7. Sharing A Private WeakMap Across Related Classes

A single WeakMap defined once can serve as private storage for multiple related classes as long as each class only ever reads and writes its own instances rather than reaching into another class's own data.

```javascript
const state = new WeakMap();
class Counter {
    constructor() {
        state.set(this, 0);
    }
    increment() {
        state.set(this, state.get(this) + 1);
    }
    value() {
        return state.get(this);
    }
}
let counter = new Counter();
counter.increment();
counter.increment();
console.log(counter.value());
```

---

## 8. A Quick Reference Table

| Aspect | Detail |
|---|---|
| Where the WeakMap lives | defined outside the class in the same module |
| The key used | each individual class instance itself |
| Why WeakMap specifically | avoids keeping an instance alive after it's otherwise unreferenced |
| Modern alternative | native private class fields from Module 9 |

---

## 9. Common Mistakes

- Exposing the WeakMap itself as a public property defeating the entire purpose
- Using a regular Map instead and accidentally keeping every instance alive forever
- Forgetting this older pattern still appears often in existing production code
- Reaching for this pattern in brand new code where native private fields would be simpler

---

## 10. Key Takeaways

- A WeakMap defined outside a class can store genuinely private per instance data
- Each instance itself serves as the key into that WeakMap
- Using WeakMap specifically avoids keeping an instance alive after it's otherwise unreferenced
- Native private class fields from Module 9 have largely replaced this pattern for new code
- The pattern is still genuinely worth recognizing when reading existing codebases

