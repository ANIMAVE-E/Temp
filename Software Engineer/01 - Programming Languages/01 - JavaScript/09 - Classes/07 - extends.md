# extends

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-extends

An earlier module walked through setting up inheritance manually with call and Object.create and a restored constructor property across three separate steps every single time.

extends collapses that entire manual process into one keyword and this topic covers exactly how it works along with method overriding across a class hierarchy.

![extends links one class's prototype to another's](../images/js-extends/1789368327412-386301051.png)

*A single keyword replaces the entire manual setup covered earlier*

---

## 1. What extends Actually Does

extends links a subclass's prototype to a parent class's prototype and gives every instance of the subclass access to everything the parent offers through the prototype chain.

> 💡 **What Is extends?**
> 
> extends is a keyword used when declaring a class that sets up prototypal inheritance from another class automatically. It handles every step that used to require manual setup with Object.create and a restored constructor property.

---

## 2. A Basic Example

A Dog class extending an Animal class shows the basic shape every subclass in this topic follows.

```javascript
class Animal {
    constructor(name) {
        this.name = name;
    }
    describe() {
        console.log(this.name + " is an animal");
    }
}

class Dog extends Animal {}

let rex = new Dog("Rex");
rex.describe(); // Rex is an animal, inherited from Animal
```

---

## 3. extends Does The Same Job As The Manual Steps

Everything extends does automatically is exactly the three step process covered in the earlier module just handled entirely behind the scenes instead of written out by hand.

![The same underlying mechanism without any of the manual bookkeeping](../images/js-extends/1789368328333-107798096.png)

*This is why understanding the manual version first makes extends click so quickly*

---

## 4. Calling The Parent Constructor With super

A subclass with its own constructor must call super with the parent's expected arguments before touching this and is the class equivalent of the Animal.call setup pattern from the earlier module.

```javascript
class Animal {
    constructor(name) {
        this.name = name;
    }
}

class Dog extends Animal {
    constructor(name, breed) {
        super(name); // calls Animal's constructor
        this.breed = breed;
    }
}

let rex = new Dog("Rex", "Labrador");
console.log(rex.name, rex.breed); // Rex Labrador
```

> **super gets its own dedicated topic right after this one**
> 
> This topic only covers enough of super to demonstrate extends working end to end. The next topic goes much deeper into exactly how it behaves.

---

## 5. Overriding A Method

Defining a method with the same name in the subclass shadows the parent's version entirely and lets the subclass specialize behavior it would have otherwise inherited unchanged.

![The closer definition always wins](../images/js-extends/1789368328965-784890615.png)

*This is the exact shadowing behavior covered back in the prototype chain topic*

```javascript
class Animal {
    describe() {
        console.log("I am an animal");
    }
}

class Dog extends Animal {
    describe() {
        console.log("I am a dog");
    }
}

let rex = new Dog();
rex.describe(); // I am a dog, the overridden version ran
```

---

## 6. Confirming The Chain With instanceof

instanceof confirms a subclass instance is genuinely linked to its parent by checking both the subclass and the parent against the exact same instance.

```javascript
class Animal {}
class Dog extends Animal {}

let rex = new Dog();
console.log(rex instanceof Dog);    // true
console.log(rex instanceof Animal); // true, the inheritance link is real
```

---

## 7. Multi Level Inheritance Chains

A class can extend a class that itself extends another class and builds a chain several levels deep where each level inherits everything above it.

![Inheritance can stack across several classes](../images/js-extends/1789368329583-532822294.png)

*Every level in the chain still relies on the exact same prototype mechanism*

```javascript
class Animal {
    describe() {
        console.log("I am an animal");
    }
}

class Dog extends Animal {}

class Labrador extends Dog {}

let rex = new Labrador();
rex.describe(); // I am an animal, found two levels up the chain
```

> 💡 **An Analogy For extends**
> 
> extends is like signing a single form that automatically grants someone membership benefits at every level of a franchise above their specific local branch. One signature handles what would otherwise be a long list of separate manual sign ups at each level.

---

## 8. Extending A Built In Type

A class can extend a built in type like Error and produces a custom error that behaves exactly like a regular one while carrying extra information specific to the situation that created it.

```javascript
class ValidationError extends Error {
    constructor(message, field) {
        super(message);
        this.field = field;
        this.name = "ValidationError";
    }
}

let error = new ValidationError("Invalid email", "email");
console.log(error.message, error.field); // Invalid email email
console.log(error instanceof Error);       // true
```

---

## 9. Common Mistakes

- Forgetting to call super before using this inside a subclass constructor
- Assuming extends works differently from the manual prototype linking covered in the earlier module
- Overriding a method and losing access to the parent's original version without realizing it's still reachable
- Expecting instanceof to fail somewhere along a multi level inheritance chain when it correctly reports true at every level

---

## 10. Key Takeaways

- extends links a subclass's prototype to a parent class's prototype automatically
- It replaces the entire three step manual inheritance process from the earlier module with one keyword
- A subclass constructor must call super before using this
- A method redefined in a subclass shadows the parent's version through the prototype chain
- extends supports multi level inheritance chains spanning several classes

