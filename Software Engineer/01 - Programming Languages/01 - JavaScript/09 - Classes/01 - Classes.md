# Classes

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-classes

Every idea needed to understand classes was already covered across the entire previous module on prototypes and constructor functions.

class is simply a cleaner way to write that exact same pattern and this topic introduces its basic shape before the rest of this module digs into each individual piece in more depth.

![class is syntax sugar over an already familiar pattern](../images/js-classes/1789367086067-185077222.png)

*Nothing about the underlying mechanism actually changes*

---

## 1. What A Class Actually Is

A class is a template for creating objects written using the class keyword that packages a constructor and a set of shared methods together in one readable block.

> 💡 **What Is A Class?**
> 
> A class is a modern syntax for defining a constructor function and its prototype methods together in a single clearly structured block. It behaves like the constructor function pattern covered in the prototypes module but reads far more clearly.

---

## 2. A Basic Class

Defining a class with a constructor and a method shows the basic shape every class in this module follows.

![Two main pieces make up a typical class body](../images/js-classes/1789367086862-408177681.png)

*The constructor handles setup while regular methods handle shared behavior*

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }

    greet() {
        console.log("Hello, I'm " + this.name);
    }
}

let asha = new Person("Asha");
asha.greet(); // Hello I'm Asha
```

---

## 3. Classes Must Be Called With new

Unlike a constructor function which silently misbehaves without new calling a class without it throws an error immediately.

![A real improvement over the old constructor function pattern](../images/js-classes/1789367088012-109345553.png)

*This alone removes a whole category of mistake covered back in the constructor functions topic*

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }
}

// Person("Asha"); // TypeError, class constructor Person cannot be invoked without new
let asha = new Person("Asha"); // works fine
```

---

## 4. What's Actually Happening Underneath

A class compiles down to a regular function with its methods automatically placed on that function's prototype using exactly the same shape covered throughout the previous module.

![The exact same mechanism from the previous module](../images/js-classes/1789367087430-533635236.png)

*class hides these details behind cleaner syntax rather than replacing them*

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }
    greet() {
        console.log(this.name);
    }
}

console.log(typeof Person); // function, still just a function underneath
console.log(typeof Person.prototype.greet); // function, greet lives on the prototype
```

> **Every idea from the prototypes module still applies here**
> 
> instanceof and the prototype chain and everything else covered earlier all work with classes exactly the same way they work with plain constructor functions since they're built on the same underlying mechanism.

---

## 5. Multiple Methods In One Class

A class can define as many methods as needed and each one automatically becomes a shared method on the resulting prototype.

```javascript
class Counter {
    constructor() {
        this.count = 0;
    }
    increment() {
        this.count++;
    }
    reset() {
        this.count = 0;
    }
}

let counter = new Counter();
counter.increment();
counter.increment();
console.log(counter.count); // 2
```

---

## 6. A Class With No Constructor

Leaving out the constructor entirely still works fine since JavaScript quietly provides an empty default one so the class remains usable.

```javascript
class Greeter {
    sayHi() {
        console.log("Hi there!");
    }
}

let greeter = new Greeter();
greeter.sayHi(); // Hi there!
```

---

## 7. Creating Multiple Independent Instances

Every new call against a class produces a completely independent instance using the same independence covered back in the constructor functions topic applied here without any change.

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }
}

let asha = new Person("Asha");
let raj = new Person("Raj");

console.log(asha.name, raj.name); // Asha Raj
```

> 💡 **An Analogy For Classes**
> 
> A class is like a well organized recipe card compared to a set of scattered handwritten notes covering the exact same dish. The final result tastes identical either way and the recipe card is just far easier for anyone to read and follow correctly.

---

## 8. Class Expressions

A class can also be written as an expression assigned to a variable rather than a standalone declaration and mirrors the same function declaration versus function expression distinction covered much earlier in this course.

```javascript
const Person = class {
    constructor(name) {
        this.name = name;
    }
};

let asha = new Person("Asha");
console.log(asha.name); // Asha
```

---

## 9. Common Mistakes

- Assuming class introduces a genuinely new mechanism instead of cleaner syntax over the existing prototype pattern
- Forgetting classes are always called with new and cannot be called plainly the way regular functions can
- Skipping the constructor entirely when instance specific setup is actually needed
- Expecting instanceof or the prototype chain to behave any differently with classes compared to constructor functions

---

## 10. Key Takeaways

- A class packages a constructor and shared methods together in one readable block
- It compiles down to the exact same function and prototype pattern covered in the previous module
- Classes must always be called with new or they throw an error immediately
- A class with no constructor still works fine using a quiet default one
- Every new call against a class produces a completely independent instance

