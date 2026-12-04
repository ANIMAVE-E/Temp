# Constructor this

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-constructor-this

Every this rule covered so far in this module depended on how a function was called whether that meant plainly or through an object or through an arrow function's surrounding scope.

The new keyword introduces one more distinct calling style with its own dedicated rule for this and this topic covers exactly what happens when a function gets called that way.

![new creates a fresh object and this points right at it](../images/js-constructor-this/1789291118345-169842476.png)

*This is a completely separate rule from every plain function call covered earlier*

---

## 1. What Happens When A Function Is Called With new

Calling a function with the new keyword creates a brand new empty object and sets this inside that function to point directly at it for the duration of that call.

> 💡 **What Is A Constructor Function?**
> 
> A constructor function is a regular function meant to be called with new specifically to build a new object. By convention its name is capitalized to signal that intent even though JavaScript itself doesn't technically require that capitalization.

---

## 2. The Four Steps Behind new

Calling a function with new actually walks through four distinct steps behind the scenes even though it looks like a single simple operation.

![Four steps hiding behind one keyword](../images/js-constructor-this/1789291119461-530309048.png)

*Understanding these steps individually makes this inside a constructor much less mysterious*

```javascript
function Person(name) {
    this.name = name; // step 3, assigning onto the new object through this
}

let asha = new Person("Asha"); // steps 1 2 and 4 all happen automatically
console.log(asha.name); // Asha
```

---

## 3. Assigning Multiple Properties

A constructor function commonly assigns several properties onto this with one for each piece of data the new object needs to hold.

```javascript
function Person(name, age) {
    this.name = name;
    this.age = age;
}

let raj = new Person("Raj", 30);
console.log(raj.name, raj.age); // Raj 30
```

---

## 4. Adding Methods Inside A Constructor

A constructor can also attach methods onto this and gives every object it creates its own copy of that behavior alongside its data.

```javascript
function Person(name) {
    this.name = name;
    this.greet = function() {
        console.log("Hello, I'm " + this.name);
    };
}

let asha = new Person("Asha");
asha.greet(); // Hello, I'm Asha
```

---

## 5. What Happens Without new

Calling a constructor function without new skips the whole object creation process entirely so this falls back to whatever a plain function call would normally give it instead.

![Forgetting new breaks the entire pattern](../images/js-constructor-this/1789291120210-474374394.png)

*This is one of the most common mistakes when working with constructor functions*

```javascript
function Person(name) {
    "use strict";
    this.name = name; // this is undefined here since new was never used
}

// let broken = Person("Asha"); // TypeError, cannot set properties of undefined
```

> **Classes covered in a later module solve this exact footgun**
> 
> A class constructor throws an error automatically if it's ever called without new and removes this entire category of mistake that plain constructor functions leave wide open.

---

## 6. Every new Call Gets Its Own Object

Calling the same constructor function multiple times creates a completely separate object and a completely separate this on every single call with no sharing between them at all.

![Independence between every constructed object](../images/js-constructor-this/1789291120977-986974121.png)

*This mirrors the same independence covered back in the closures module for separate function calls*

```javascript
function Person(name) {
    this.name = name;
}

let asha = new Person("Asha");
let raj = new Person("Raj");

console.log(asha.name); // Asha
console.log(raj.name);  // Raj, a completely separate object
```

---

## 7. Checking Whether new Was Actually Used

Modern JavaScript provides new.target inside a function to check whether it was actually called with new and lets a constructor defend itself against being called incorrectly.

```javascript
function Person(name) {
    if (!new.target) {
        throw new Error("Person must be called with new");
    }
    this.name = name;
}

let asha = new Person("Asha"); // works fine
// Person("Raj"); // throws the custom error instead of silently misbehaving
```

> 💡 **An Analogy For Constructor Functions**
> 
> A constructor function is like a blank form handed to a new employee on their very first day and this points at that specific employee's own copy of the form. Filling it out never affects anyone else's form since each new hire gets their own completely separate one.

---

## 8. Explicitly Returning An Object Overrides this

If a constructor explicitly returns its own object instead of relying on the automatic behavior that returned object replaces the newly created this entirely. Returning a primitive value like a number or string has no such effect and this still comes back as usual.

```javascript
function Person(name) {
    this.name = name;
    return { name: "overridden" }; // this specific object wins instead of this
}

let person = new Person("Asha");
console.log(person.name); // overridden, not Asha
```

---

## 9. Common Mistakes

- Forgetting the new keyword and accidentally polluting whatever this defaults to instead of creating a new object
- Assuming two objects created by the same constructor somehow share the same this or the same properties
- Using a lowercase name for a constructor function and losing the visual signal that it's meant to be called with new
- Not guarding against a missing new keyword in code where that mistake is likely to happen

---

## 10. Key Takeaways

- Calling a function with new creates a brand new object and sets this to point at it
- A constructor typically assigns properties and sometimes methods onto this to build up the new object
- Forgetting new breaks the whole pattern and lets this fall back to a plain function call's default instead
- Every new call produces a completely independent object with its own separate this
- new.target lets a constructor check whether it was actually called with new and guard against misuse

