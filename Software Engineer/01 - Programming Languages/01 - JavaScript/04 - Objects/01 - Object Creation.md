# Object Creation

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-object-creation

Almost everything meaningful in a JavaScript program eventually gets represented as an object all the way from a single user profile to an entire configuration file.

This topic covers the different ways to actually create one starting with the object literal you'll use constantly and moving through a few alternatives worth recognizing even if you reach for them far less often.

![An object bundles related data together](../images/js-object-creation/1789283272065-373969688.png)

*Every key inside it maps to some value or some behavior*

---

## 1. What An Object Actually Is

An object is a collection of key and value pairs where each key acts as a label for the piece of data or function stored under it.

> 💡 **What Is An Object?**
> 
> An object is a value made up of properties where each property has a key and a value attached to that key. A key is almost always a string and a value can be absolutely anything including a number or a string or a function or even another object.

---

## 2. The Object Literal

Wrapping key value pairs in curly braces is the object literal syntax and it's by far the most common way an object gets created in everyday code.

![The syntax you'll reach for constantly](../images/js-object-creation/1789283272873-521820711.png)

*Every other creation method in this topic exists for narrower situations*

```javascript
let user = {
    name: "Asha",
    age: 28,
    active: true
};

console.log(user.name); // Asha
```

---

## 3. An Empty Object

An object doesn't need any properties at the moment it's created. Properties can always be added afterward.

```javascript
let config = {};
config.theme = "dark";
config.language = "en";

console.log(config); // { theme: 'dark', language: 'en' }
```

---

## 4. Creating An Object With new Object

Calling new Object creates a blank object that behaves exactly like an empty literal but with more typing to reach the same result.

![An older alternative to the literal syntax](../images/js-object-creation/1789283273975-962446591.png)

*The object literal accomplishes the exact same thing with far less typing*

```javascript
let user = new Object();
user.name = "Raj";

console.log(user); // { name: 'Raj' }
```

> **The object literal is almost always preferred over this**
> 
> new Object() and {} produce identical results in practice so most style guides recommend sticking with the shorter literal syntax unless there's a specific reason not to.

---

## 5. Creating An Object With Object.create

Object.create builds a new object linked directly to whatever prototype object you pass in and gives precise control over where the new object's inherited behavior comes from.

![Direct control over an object's prototype](../images/js-object-creation/1789283274675-908810569.png)

*This method gets covered in far more depth once the prototypes module arrives later in the course*

```javascript
let animalMethods = {
    describe: function() {
        console.log("I am an animal");
    }
};

let dog = Object.create(animalMethods);
dog.describe(); // I am an animal
```

---

## 6. Creating Many Similar Objects With A Function

A plain function returning an object literal is a straightforward way to produce several similar objects without repeating the same shape by hand every time.

```javascript
function createUser(name, age) {
    return {
        name: name,
        age: age
    };
}

let userA = createUser("Asha", 28);
let userB = createUser("Raj", 30);

console.log(userA, userB);
```

---

## 7. Shorthand Property Names

When a variable already holds the exact value you want as a property writing just its name instead of name and colon and value saves repeating that name twice.

```javascript
function createUser(name, age) {
    return { name, age }; // shorthand, same result as { name: name, age: age }
}

console.log(createUser("Asha", 28)); // { name: 'Asha', age: 28 }
```

---

## 8. Choosing The Right Creation Method

> 💡 **An Analogy For Choosing A Creation Method**
> 
> An object literal is like filling out a simple form by hand right there on the spot. A function that returns an object is more like a printing press stamping out identical copies of that same form whenever a fresh one is needed and it saves you from writing every field by hand each time.

| Method | Best Fit |
|---|---|
| Object literal | A single object you're building right now |
| A factory function | Many similar objects sharing the same shape |
| Object.create | Precise control over what a new object inherits from |
| new Object | Rarely needed since the literal does the same job more simply |

---

## 9. Common Mistakes

- Reaching for new Object out of habit when the object literal is simpler and just as capable
- Forgetting shorthand property syntax and writing name colon name repeatedly for no reason
- Assuming Object.create is interchangeable with the object literal when it actually serves a different specific purpose
- Rebuilding the same object shape by hand many times instead of writing one small factory function

---

## 10. Key Takeaways

- An object is a collection of key and value pairs describing data or behavior
- The object literal using curly braces is the most common and simplest way to create one
- new Object produces the same result as a literal with unnecessary extra typing
- Object.create links a new object directly to a chosen prototype for precise inheritance control
- A factory function is the natural choice whenever many objects need to share the same shape

