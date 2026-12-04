# Inheritance

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-inheritance

Every topic in this module has quietly been building toward this one. Prototypes and the prototype chain and Object.create and constructor functions and instanceof all come together right here.

Inheritance means letting one type of object automatically get everything another type already offers and then adding or overriding whatever makes it specifically different. This topic walks through building that manually from scratch.

![Linking one prototype to another sets up inheritance](../images/js-inheritance/1789366951350-843892472.png)

*Everything an instance of the child gets access to flows through this single link*

---

## 1. What Inheritance Actually Means Here

Inheritance in JavaScript means one constructor's instances gain access to everything another constructor's instances already have through the prototype chain rather than any copying of code.

> 💡 **What Is Prototypal Inheritance?**
> 
> Prototypal inheritance is the practice of linking one object's prototype to another so it automatically gains access to that other object's properties and methods through the prototype chain. Nothing gets copied since the objects simply stay connected.

---

## 2. Setting Up A Parent Constructor

A parent constructor is written exactly like any other constructor function covered earlier in this module with shared behavior placed on its prototype as usual.

```javascript
function Animal(name) {
    this.name = name;
}

Animal.prototype.describe = function() {
    console.log(this.name + " is an animal");
};
```

---

## 3. Linking A Child's Prototype To The Parent's

Object.create builds the child's prototype directly from the parent's prototype and that's the exact step that actually establishes the inheritance connection between them.

```javascript
function Animal(name) {
    this.name = name;
}

function Dog(name, breed) {
    Animal.call(this, name); // reuses the parent's setup logic
    this.breed = breed;
}

Dog.prototype = Object.create(Animal.prototype); // the actual inheritance link
Dog.prototype.constructor = Dog; // restores the constructor reference
```

---

## 4. The Three Steps Together

Setting up inheritance manually always follows the same three steps in order and each one builds on top of ideas covered in earlier topics of this module.

![Three steps that always happen in the same order](../images/js-inheritance/1789366952368-585500539.png)

*Skipping any one of these three steps breaks the inheritance chain somewhere*

```javascript
function Animal(name) {
    this.name = name;
}
Animal.prototype.describe = function() {
    console.log(this.name + " is an animal");
};

function Dog(name, breed) {
    Animal.call(this, name);
    this.breed = breed;
}
Dog.prototype = Object.create(Animal.prototype);
Dog.prototype.constructor = Dog;

let rex = new Dog("Rex", "Labrador");
rex.describe(); // Rex is an animal, inherited from Animal
```

---

## 5. Overriding A Method

Defining a method with the same name directly on the child's prototype shadows the parent's version entirely and lets the child specialize behavior it otherwise would have inherited unchanged.

![The closer definition always wins](../images/js-inheritance/1789366952933-491392277.png)

*This is exactly the shadowing behavior covered back in the prototype chain topic*

```javascript
function Animal(name) {
    this.name = name;
}
Animal.prototype.describe = function() {
    console.log(this.name + " is an animal");
};

function Dog(name) {
    Animal.call(this, name);
}
Dog.prototype = Object.create(Animal.prototype);
Dog.prototype.constructor = Dog;

Dog.prototype.describe = function() {
    console.log(this.name + " is a dog");
};

let rex = new Dog("Rex");
rex.describe(); // Rex is a dog, the overridden version ran instead
```

---

## 6. Calling The Parent's Version From An Override

An overridden method can still reach the parent's original version explicitly through the parent's prototype and lets it extend rather than completely replace the inherited behavior.

```javascript
function Animal(name) {
    this.name = name;
}
Animal.prototype.describe = function() {
    console.log(this.name + " is an animal");
};

function Dog(name) {
    Animal.call(this, name);
}
Dog.prototype = Object.create(Animal.prototype);
Dog.prototype.constructor = Dog;

Dog.prototype.describe = function() {
    Animal.prototype.describe.call(this); // runs the parent's version first
    console.log("And specifically, a dog");
};

let rex = new Dog("Rex");
rex.describe();
// Rex is an animal
// And specifically, a dog
```

---

## 7. Confirming The Chain With instanceof

instanceof covered in the previous topic confirms the inheritance link is genuinely in place by checking both the child and parent constructors against the same instance.

```javascript
function Animal(name) {
    this.name = name;
}

function Dog(name, breed) {
    Animal.call(this, name);
    this.breed = breed;
}
Dog.prototype = Object.create(Animal.prototype);
Dog.prototype.constructor = Dog;

let rex = new Dog("Rex", "Labrador");
console.log(rex instanceof Dog);    // true
console.log(rex instanceof Animal); // true, the inheritance link is real
```

> **Forgetting to restore the constructor property is a common gap**
> 
> Overwriting Dog.prototype entirely with Object.create replaces its automatic constructor property too so Dog.prototype.constructor = Dog needs to be set manually right afterward or code that relies on that reference will silently break.

---

## 8. A Preview: Classes Do This Same Thing More Cleanly

Everything covered in this entire topic including every single step is exactly what a class using extends and super accomplishes automatically behind a much more familiar and readable syntax.

![The manual version and the class version do the same job](../images/js-inheritance/1789366953533-422251048.png)

*Understanding the manual version first is exactly what makes classes make sense later*

> 💡 **An Analogy For Inheritance**
> 
> Setting up inheritance manually is like wiring a house's electrical system by hand and running every single connection yourself while understanding exactly how the current flows. Classes covered in a later module are like moving into a house where all that wiring was already installed correctly behind the walls even though the electricity flows through the exact same underlying principles.

---

## 9. Common Mistakes

- Forgetting to call the parent constructor through call and leaving the parent's setup logic skipped entirely
- Skipping the step of restoring Dog.prototype.constructor after replacing the whole prototype object
- Assigning Dog.prototype = Animal.prototype directly instead of Object.create which would make them share the exact same object
- Overriding a method without realizing the parent's original version is still reachable if it's actually needed

---

## 10. Key Takeaways

- Prototypal inheritance links one constructor's prototype to another through the prototype chain
- Setting it up manually takes three steps that call the parent constructor and link the prototypes with Object.create and then restore the constructor property
- A method defined on the child's prototype overrides the parent's version through shadowing
- An overridden method can still call the parent's original version explicitly when needed
- Classes covered in a later module accomplish this exact same pattern with cleaner and more familiar syntax

