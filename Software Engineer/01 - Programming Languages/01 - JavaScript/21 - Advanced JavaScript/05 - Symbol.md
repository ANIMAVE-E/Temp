# Symbol

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-symbol

Every primitive type covered throughout this course so far has been a number a string a boolean undefined or null.

Symbol is the one remaining primitive type and it's specifically designed to guarantee a genuinely unique value every single time one is created.

![Symbol is a primitive type guaranteeing a genuinely unique value](../images/js-symbol/1789457845194-977127140.png)

*No two symbols are ever equal even with identical descriptions*

---

## 1. What A Symbol Actually Is

A symbol is a primitive value created by calling Symbol and every single symbol created is guaranteed to be genuinely unique from every other one that has ever existed.

> 💡 **What Is A Symbol?**
> 
> A Symbol is a primitive type in JavaScript where every value created is guaranteed to be unique even if two symbols share the exact same description string. This uniqueness makes symbols useful as object property keys that can never accidentally collide with a string key or another symbol.

---

## 2. Every Symbol Is Genuinely Unique

Calling Symbol with the exact same description string twice still produces two completely separate values that are never equal to each other.

![Every Symbol call produces a genuinely unique value](../images/js-symbol/1789457845996-290826241.png)

*This holds true even when the description string is identical*

```javascript
let a = Symbol("id");
let b = Symbol("id");
console.log(a === b); // false, since each symbol is genuinely unique
console.log(a.description); // id
```

---

## 3. Symbols As Object Property Keys

A symbol used as an object property key can never accidentally collide with a string key or another symbol which makes it useful for adding a property that's guaranteed not to clash with anything else.

![A symbol key can never collide with a string key or another symbol](../images/js-symbol/1789457846612-199862184.png)

*This guarantee is exactly what makes symbols useful as unique keys*

```javascript
let idKey = Symbol("id");
let user = {
    name: "Maya",
    [idKey]: 42,
};
console.log(user[idKey]);
console.log(user.name);
```

---

## 4. Symbol Keys Are Hidden From Normal Iteration

A symbol keyed property doesn't show up in a for in loop or Object.keys which keeps it separate from an object's regular enumerable string keyed properties.

```javascript
let hidden = Symbol("hidden");
let obj = { visible: 1, [hidden]: 2 };
console.log(Object.keys(obj)); // ["visible"], the symbol key doesn't appear here
for (let key in obj) {
    console.log(key); // only logs "visible"
}
```

> **Symbols Are Not Truly Private**
> 
> A symbol keyed property is hidden from normal iteration but Object.getOwnPropertySymbols can still list every symbol key an object has which means symbols provide separation rather than genuine security.

---

## 5. Well Known Symbols

JavaScript defines several built in well known symbols and Symbol.iterator from earlier in this course is exactly one of them controlling how an object behaves in a for of loop.

![Several built in well known symbols control core language behavior](../images/js-symbol/1789457847175-115276384.png)

*Symbol.iterator is the one already seen earlier in this course*

```javascript
let range = {
    from: 1,
    to: 3,
    [Symbol.iterator]() {
        let current = this.from;
        let last = this.to;
        return {
            next() {
                return current <= last ? { value: current++, done: false } : { value: undefined, done: true };
            },
        };
    },
};
console.log([...range]);
```

---

## 6. Global Symbols With Symbol.for

Symbol.for creates or reuses a symbol from a shared global registry which means calling it twice with the same key returns the exact same symbol rather than a fresh unique one.

```javascript
let a = Symbol.for("shared");
let b = Symbol.for("shared");
console.log(a === b); // true, since both calls reused the same registered symbol
```

> 💡 **An Analogy For Symbol**
> 
> A symbol is like a custom made key cut so precisely that no other key anywhere could ever accidentally fit the same lock. Even a duplicate key request cut from the exact same blueprint still produces a genuinely different physical key.

---

## 7. typeof A Symbol

typeof applied to a symbol returns the string symbol which is the same pattern used throughout this course to check any other primitive type.

```javascript
let sym = Symbol("example");
console.log(typeof sym);
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Symbol() | creates a genuinely unique value every single call |
| Symbol.for(key) | reuses a symbol from a shared global registry |
| Symbol keyed property | hidden from for in and Object.keys but not truly private |
| Symbol.iterator | a well known symbol controlling for of behavior |

---

## 9. Common Mistakes

- Assuming two symbols with the same description are ever equal
- Treating a symbol keyed property as genuinely private rather than just hidden from iteration
- Confusing Symbol() with Symbol.for and expecting the same reuse behavior
- Forgetting Object.getOwnPropertySymbols can still reveal an object's symbol keys

---

## 10. Key Takeaways

- Symbol is a primitive type guaranteeing a genuinely unique value every time
- A symbol used as an object key can never collide with a string key or another symbol
- Symbol keyed properties are hidden from for in loops and Object.keys
- Well known symbols like Symbol.iterator control core language behavior
- Symbol.for reuses a symbol from a shared registry rather than creating a fresh one

