# super

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-super

super appeared briefly in the previous topic just enough to make extends work end to end by calling the parent constructor before setting up subclass specific data.

This topic goes much deeper and covers the strict rules around calling super in a constructor and how it reaches a parent's method from inside an override.

![super is the bridge back to the parent class](../images/js-super/1789368449633-627494031.png)

*It shows up in two distinct forms covered separately throughout this topic*

---

## 1. What super Actually Is

super is a keyword usable inside a subclass that reaches back to its parent class and either calls the parent's constructor or a specific method the parent defines.

> 💡 **What Is super?**
> 
> super is a keyword that provides direct access to a parent class from inside a subclass. Called as a function it invokes the parent's constructor and used as super.methodName it calls a specific method belonging to the parent instead.

---

## 2. super Must Be Called Before this

A subclass constructor that defines its own logic must call super before touching this in any way since this doesn't actually exist yet until the parent constructor has run.

![A strict rule enforced by the language itself](../images/js-super/1789368450550-193553240.png)

*This is stricter than anything required of plain constructor functions covered in an earlier module*

```javascript
class Animal {
    constructor(name) {
        this.name = name;
    }
}

class Dog extends Animal {
    constructor(name, breed) {
        super(name); // must come before this is touched
        this.breed = breed;
    }
}

let rex = new Dog("Rex", "Labrador");
console.log(rex.name, rex.breed); // Rex Labrador
```

> **Skipping super entirely throws a real error**
> 
> Writing this.breed = breed before calling super in a subclass constructor throws a ReferenceError immediately since this has no valid value to work with yet.

---

## 3. A Class With No Constructor Calls super Automatically

A subclass that doesn't define its own constructor still gets one automatically and that default constructor calls super with whatever arguments it received passed straight through.

```javascript
class Animal {
    constructor(name) {
        this.name = name;
    }
}

class Dog extends Animal {} // no constructor written, one is provided automatically

let rex = new Dog("Rex");
console.log(rex.name); // Rex, passed straight through to Animal's constructor
```

---

## 4. Calling A Parent's Method With super

Inside an overridden method super.methodName calls the parent's original version of that exact method and lets the override extend rather than completely replace the inherited behavior.

![Reaching past the override to the original version](../images/js-super/1789368452070-615214592.png)

*This is the class equivalent of the manual call based pattern from the earlier module*

```javascript
class Animal {
    describe() {
        console.log("I am an animal");
    }
}

class Dog extends Animal {
    describe() {
        super.describe(); // runs the parent's version first
        console.log("And specifically, a dog");
    }
}

let rex = new Dog();
rex.describe();
// I am an animal
// And specifically, a dog
```

---

## 5. super Inside Static Methods

super works inside a static method too and reaches the parent class's own static methods the exact same way super.methodName reaches instance methods.

![The static version of the same idea](../images/js-super/1789368452686-198830559.png)

*static methods form their own separate inheritance line covered back in the static methods topic*

```javascript
class Animal {
    static describe() {
        console.log("Animals in general");
    }
}

class Dog extends Animal {
    static describe() {
        super.describe();
        console.log("Dogs specifically");
    }
}

Dog.describe();
// Animals in general
// Dogs specifically
```

---

## 6. super In Object Literal Methods

super isn't limited to classes since it also works inside a shorthand method on a plain object literal as long as that object's prototype was set up to link to another object.

```javascript
let animal = {
    describe() {
        console.log("I am an animal");
    }
};

let dog = {
    describe() {
        super.describe();
        console.log("And specifically, a dog");
    }
};

Object.setPrototypeOf(dog, animal);
dog.describe();
// I am an animal
// And specifically, a dog
```

> 💡 **An Analogy For super**
> 
> super is like a direct phone line to a parent office that a branch office can use for two different purposes. One call sets up the branch using the parent's standard onboarding process while a separate kind of call asks the parent office specifically how they normally handle a particular task before the branch adds its own extra steps on top.

---

## 7. The Two Forms Of super At A Glance

| Form | What It Does | Where It's Used |
|---|---|---|
| super(...) | Calls the parent class's constructor | Only inside a subclass constructor |
| super.methodName() | Calls a specific method belonging to the parent | Inside any method including static ones |

---

## 8. A Multi Level super Chain

super.methodName works correctly across several levels of inheritance too and lets each override reach the version directly above it in the chain.

```javascript
class Animal {
    describe() {
        console.log("I am an animal");
    }
}

class Dog extends Animal {
    describe() {
        super.describe();
        console.log("I am a dog");
    }
}

class Labrador extends Dog {
    describe() {
        super.describe();
        console.log("I am specifically a Labrador");
    }
}

let rex = new Labrador();
rex.describe();
// I am an animal
// I am a dog
// I am specifically a Labrador
```

---

## 9. Common Mistakes

- Trying to use this before calling super inside a subclass constructor
- Forgetting super entirely in a subclass constructor that defines its own logic
- Assuming super.methodName only works inside classes when it also works with plain linked object literals
- Confusing super used as a function call with super.methodName used to reach a parent's method

---

## 10. Key Takeaways

- super called as a function invokes the parent class's constructor
- A subclass constructor must call super before touching this or it throws an error
- A subclass with no constructor still calls super automatically through its default one
- super.methodName inside an override reaches the parent's original version of that method
- super also works inside static methods and inside plain object literal methods with a linked prototype

