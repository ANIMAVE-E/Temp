# Constructor Functions

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-constructor-functions

Earlier topics covered this inside a constructor and the prototype property a constructor automatically carries but treated them as two separate ideas rather than one complete pattern.

This topic puts them back together and covers how a full constructor function is actually structured in practice and the conventions and pitfalls that come with using this pattern seriously.

![A constructor function combines two separate ideas into one pattern](../images/js-constructor-functions/1789366544682-831373675.png)

*this handles instance data while prototype handles shared behavior*

---

## 1. What A Constructor Function Actually Is

A constructor function is an ordinary function specifically designed to be called with new and sets up instance data through this while relying on its prototype for any behavior every instance should share.

> 💡 **What Makes A Function A Constructor?**
> 
> A constructor function is defined the same way as any other function and the only real difference is intent and how it's called. It's written expecting to be invoked with new so it can set up a fresh object's own properties through this.

---

## 2. Naming Convention

Constructor functions are capitalized by convention as a purely visual signal to anyone reading the code that this particular function expects to be called with new.

![A naming rule enforced by habit rather than the language itself](../images/js-constructor-functions/1789366545452-269853031.png)

*Nothing in JavaScript actually requires this capitalization to work correctly*

```javascript
function Person(name) {
    this.name = name;
}

function calculateTotal(a, b) {
    return a + b;
}
```

---

## 3. A Complete Constructor Function Layout

Instance specific data gets assigned onto this inside the constructor's body while behavior meant to be shared across every instance gets placed on the constructor's prototype instead.

![Two separate homes for two separate kinds of information](../images/js-constructor-functions/1789366546036-198062138.png)

*Mixing these up leads to either wasted memory or accidentally shared state*

```javascript
function Person(name, age) {
    this.name = name;
    this.age = age;
}

Person.prototype.introduce = function() {
    console.log("I'm " + this.name + " and I'm " + this.age);
};

let asha = new Person("Asha", 28);
asha.introduce(); // I'm Asha and I'm 28
```

---

## 4. Avoid Putting Methods Directly In The Constructor

Assigning a method onto this inside the constructor's body gives every single instance its own separate copy of that function and wastes memory compared to placing it on the prototype once instead.

```javascript
function PersonBad(name) {
    this.name = name;
    this.greet = function() { console.log(this.name); }; // a new copy every single time
}

function PersonGood(name) {
    this.name = name;
}
PersonGood.prototype.greet = function() { console.log(this.name); }; // one shared copy
```

> **The difference only really matters at scale**
> 
> Creating a handful of instances rarely causes a noticeable problem either way but the wasted memory adds up quickly once thousands of instances are involved.

---

## 5. One Constructor Calling Another

A constructor can call another constructor through call by passing its own this along explicitly which lets shared setup logic be reused instead of duplicated across multiple constructors.

![Reusing setup logic between related constructors](../images/js-constructor-functions/1789366546584-1350697.png)

*This is an early preview of the inheritance patterns covered fully in a later topic*

```javascript
function Animal(name) {
    this.name = name;
}

function Dog(name, breed) {
    Animal.call(this, name); // reuses Animal's setup logic
    this.breed = breed;
}

let rex = new Dog("Rex", "Labrador");
console.log(rex.name, rex.breed); // Rex Labrador
```

---

## 6. Validating Arguments Inside A Constructor

Checking arguments right at the top of a constructor catches bad input immediately rather than letting a malformed instance slip quietly into the rest of a program.

```javascript
function Person(name) {
    if (typeof name !== "string" || name.length === 0) {
        throw new Error("name must be a non empty string");
    }
    this.name = name;
}

let asha = new Person("Asha"); // works fine
// let broken = new Person(""); // throws immediately
```

---

## 7. Constructor Functions Versus Classes

Everything covered in this topic still works exactly as described in modern JavaScript though classes covered in a later module wrap this same underlying pattern in cleaner and more familiar looking syntax.

> 💡 **An Analogy For Constructor Functions**
> 
> A constructor function is like a factory blueprint paired with a shared operations manual. The blueprint decides what specific parts go into each individual unit while the manual shared across every unit produced decides how they all behave once built.

---

## 8. Adding Properties Directly On The Constructor

A property placed directly on the constructor function itself rather than on this or the prototype behaves like a value shared across the whole constructor rather than tied to any single instance.

```javascript
function Person(name) {
    this.name = name;
    Person.count = (Person.count || 0) + 1;
}

new Person("Asha");
new Person("Raj");

console.log(Person.count); // 2, tracked on the constructor itself
```

---

## 9. Common Mistakes

- Assigning shared behavior directly onto this instead of the prototype and wasting memory across many instances
- Forgetting to capitalize a constructor function's name and losing that visual signal for other developers
- Calling a constructor without new and getting an unexpected result instead of a properly built object
- Skipping argument validation and letting a malformed instance slip through unnoticed

---

## 10. Key Takeaways

- A constructor function combines this for instance data with prototype for shared behavior
- Capitalizing a constructor's name is a convention signaling it's meant to be called with new
- Placing methods on the prototype avoids duplicating them across every instance
- One constructor can reuse another's setup logic through call
- Classes covered in a later module wrap this exact same pattern in cleaner syntax

