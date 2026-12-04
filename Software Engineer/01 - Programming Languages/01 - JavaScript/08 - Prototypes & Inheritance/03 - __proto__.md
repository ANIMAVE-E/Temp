# __proto__

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-proto

Two earlier topics covered what a prototype is and how the prototype chain gets searched. Neither one covered how to actually reach an object's prototype using a plain property name.

__proto__ is exactly that and this topic covers what it is and why it looks so similar to prototype without actually being the same thing and why modern code tends to avoid it.

![__proto__ exposes the internal prototype link as a property](../images/js-proto/1789366296150-627899394.png)

*It behaves like reading or writing any other property despite what it actually controls*

---

## 1. What __proto__ Actually Is

__proto__ is a special accessor property present on nearly every object that reads or changes that object's own prototype directly.

> 💡 **What Is __proto__?**
> 
> __proto__ is a property that exposes an object's internal prototype link and lets code read or reassign that prototype through ordinary property syntax rather than a dedicated function call. It's an older mechanism that predates the more formal methods covered later in this topic.

---

## 2. Reading A Prototype Through __proto__

Accessing obj.__proto__ returns exactly the same object Object.getPrototypeOf would return for that same object.

```javascript
let animal = { sound: "generic noise" };
let dog = Object.create(animal);

console.log(dog.__proto__ === animal); // true
```

---

## 3. Writing A Prototype Through __proto__

Assigning a new object to __proto__ actually changes what an existing object's prototype is which is something reading alone can never do.

![The same property name does two very different jobs](../images/js-proto/1789366297466-170526837.png)

*Reading is harmless while writing reshapes the object's entire prototype chain*

```javascript
let obj = {};
let newProto = { greeting: "Hello" };

obj.__proto__ = newProto;
console.log(obj.greeting); // Hello, obj now inherits from newProto
```

---

## 4. A Bit Of History

__proto__ began life as a nonstandard feature added by early browsers long before it was ever part of the official language specification.

![A feature that became official mostly for compatibility reasons](../images/js-proto/1789366296884-257154915.png)

*This history explains why __proto__ looks unusual compared to the rest of the language*

> **It was eventually standardized reluctantly**
> 
> Because so many existing websites already depended on __proto__ it was eventually added to the official specification purely for compatibility even though the committee that added it considered it a legacy feature rather than a recommended one.

---

## 5. The Modern Replacement

Object.getPrototypeOf and Object.setPrototypeOf do exactly what __proto__ does but through explicit function calls instead of an unusual looking property name.

```javascript
let animal = { sound: "generic noise" };
let dog = {};

Object.setPrototypeOf(dog, animal);
console.log(Object.getPrototypeOf(dog) === animal); // true
```

---

## 6. __proto__ Versus .prototype

Despite looking related __proto__ and .prototype are two completely different things that happen to share a similar name and that mix up is covered in more depth in the next topic.

![Similar names but completely different purposes](../images/js-proto/1789366298035-436394217.png)

*This naming coincidence is one of the most common sources of confusion around prototypes*

```javascript
function Animal() {}
let dog = new Animal();

console.log(dog.__proto__ === Animal.prototype); // true, but they are not the same concept
```

---

## 7. Why Changing __proto__ Is Usually Discouraged

Reassigning an object's prototype after it's already been created is slow for JavaScript engines to optimize and tends to make code harder to reason about so Object.create is generally preferred for setting up a prototype from the very start instead.

> 💡 **An Analogy For __proto__**
> 
> __proto__ is like a side door into a building that technically still works even though the building now has a proper front entrance everyone is expected to use instead. The side door still opens fine but it's just not the door anyone should be pointed toward anymore.

---

## 8. __proto__ Isn't Guaranteed On Every Object

An object created with Object.create(null) covered back in the very first prototype topic has no __proto__ property at all since it was deliberately built with no prototype to expose in the first place.

```javascript
let bareObject = Object.create(null);
console.log(bareObject.__proto__); // undefined, nothing to expose here
```

---

## 9. Common Mistakes

- Using __proto__ to set an object's prototype after creation instead of Object.create from the start
- Confusing __proto__ with a function's .prototype property despite the similar looking name
- Assuming __proto__ is guaranteed on every single object without exception
- Reaching for the older __proto__ syntax in new code where Object.getPrototypeOf and setPrototypeOf are clearer

---

## 10. Key Takeaways

- __proto__ is an accessor property that reads or changes an object's own prototype
- It began as a nonstandard browser feature before being added to the spec mainly for compatibility
- Object.getPrototypeOf and Object.setPrototypeOf are the modern recommended replacement
- __proto__ and .prototype are unrelated despite the similar name and that distinction the next topic covers further
- Changing a prototype after creation is generally discouraged in favor of setting it up correctly from the start

