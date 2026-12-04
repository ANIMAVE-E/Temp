# Constructor

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-constructor

The previous topic introduced the constructor method briefly as part of a class's overall shape without spending much time on the method itself.

This topic focuses entirely on the constructor and covers exactly when it runs and its rules and limitations and the kinds of setup work it's actually meant to handle.

![The constructor runs first before anything else](../images/js-constructor/1789367363476-380266000.png)

*Nothing on the new instance exists in a usable state until this method finishes*

---

## 1. What The Constructor Method Actually Does

The constructor method is the piece of a class that runs automatically the moment new creates a fresh instance and is meant specifically for setting up that instance's own data.

> 💡 **What Is The constructor Method?**
> 
> The constructor is a specially named method inside a class body that JavaScript calls automatically whenever new is used to create an instance. It exists to initialize whatever properties that new instance needs right from the start.

---

## 2. A Class Can Only Have One Constructor

Attempting to define a second method named constructor in the same class produces a syntax error immediately since a class only supports exactly one entry point for setup.

![A hard limit enforced by the language itself](../images/js-constructor/1789367364250-79867407.png)

*This differs from function overloading found in some other languages entirely*

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }
}
// a second constructor method here would be a syntax error
```

---

## 3. The Quiet Default Constructor

A class with no constructor written at all still receives one automatically which is an empty default that simply does nothing extra exactly as covered briefly in the previous topic.

![Nothing needs writing for the simplest possible case](../images/js-constructor/1789367364833-970746464.png)

*The default constructor keeps a class usable even with zero setup logic required*

```javascript
class Greeter {
    sayHi() {
        console.log("Hi there!");
    }
}

let greeter = new Greeter(); // the quiet default constructor ran here
greeter.sayHi(); // Hi there!
```

---

## 4. The Order Of Events During new

Calling new against a class creates a fresh object first then runs the constructor with this pointing at that object and then automatically returns the finished result once the constructor finishes.

![Three steps happening in a strict fixed order](../images/js-constructor/1789367365466-474875758.png)

*This mirrors the same steps covered back in the constructor functions topic for plain functions*

```javascript
class Person {
    constructor(name) {
        console.log("constructor running");
        this.name = name;
    }
}

let asha = new Person("Asha");
// constructor running
console.log(asha.name); // Asha
```

---

## 5. Validating Input Inside The Constructor

Checking arguments right at the top of the constructor catches bad input immediately and refuses to create a malformed instance rather than letting one slip quietly into the rest of a program.

```javascript
class Person {
    constructor(name) {
        if (typeof name !== "string" || name.length === 0) {
            throw new Error("name must be a non empty string");
        }
        this.name = name;
    }
}

let asha = new Person("Asha"); // works fine
// let broken = new Person(""); // throws immediately
```

> **This is the exact same idea covered for plain constructor functions**
> 
> Every validation pattern that worked inside a regular constructor function works exactly the same way inside a class constructor since it's the exact same underlying mechanism with different syntax on top.

---

## 6. Default Parameter Values In A Constructor

The constructor's parameters accept default values exactly like any other function's parameters and let an instance be created with sensible fallbacks when some information isn't provided.

```javascript
class Person {
    constructor(name, role = "member") {
        this.name = name;
        this.role = role;
    }
}

let asha = new Person("Asha");
console.log(asha.role); // member, the default kicked in
```

---

## 7. Doing More Than Simple Assignment

A constructor can run any logic needed before the instance is considered ready and not just plain assignment including calculating a derived value from the arguments it receives.

```javascript
class Rectangle {
    constructor(width, height) {
        this.width = width;
        this.height = height;
        this.area = width * height;
    }
}

let rect = new Rectangle(4, 5);
console.log(rect.area); // 20
```

> 💡 **An Analogy For The Constructor**
> 
> The constructor is like the setup checklist completed right when a new employee walks in the door on their first day. Nothing about their desk or their badge or their account access is ready until that checklist finishes and every new hire goes through the exact same checklist regardless of who they are.

---

## 8. Returning An Object From The Constructor

A constructor that explicitly returns its own object has that object replace the newly created instance entirely using the exact same override behavior covered back in the constructor this topic for plain functions. Returning a primitive value like a number has no such effect.

```javascript
class Person {
    constructor(name) {
        this.name = name;
        return { name: "overridden" }; // this specific object wins instead
    }
}

let asha = new Person("Asha");
console.log(asha.name); // overridden, not Asha
```

---

## 9. Common Mistakes

- Trying to define more than one constructor method inside the same class
- Forgetting a class with no written constructor still runs a quiet default one automatically
- Skipping input validation and letting a malformed instance slip through silently
- Assuming the constructor works differently inside a class than it does for a plain constructor function

---

## 10. Key Takeaways

- The constructor runs automatically the instant new creates a new instance
- A class can only ever have one constructor method
- A class with no constructor written still gets a quiet empty default
- new creates the object first then runs the constructor with this pointing at it before returning the result
- The constructor can validate input and run any setup logic needed and not just plain property assignment

