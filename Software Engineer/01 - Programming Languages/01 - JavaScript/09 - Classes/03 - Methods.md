# Methods

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-methods

The constructor covered in the previous topic handles setup but a class becomes genuinely useful once it also defines behavior instances can actually call.

This topic focuses on those regular methods and how they're written and shared and how they can call each other while building directly on the prototype ideas covered in the previous module.

![Every class method lands on the shared prototype](../images/js-methods/1789367526963-160562970.png)

*This is the exact same sharing mechanism covered back in the prototypes module*

---

## 1. Writing A Method

> 💡 **What Is A Class Method?**
> 
> A class method is a function defined inside a class body that becomes part of the shared behavior every instance of that class can call. It's written with the same shorthand syntax as an object literal method but ends up living on the class's shared prototype instead of the individual instance.

A method inside a class body is written using a short syntax with no function keyword and no colon required and just a name followed directly by parentheses and a body.

![A noticeably shorter syntax than the old object literal style](../images/js-methods/1789367527736-741601326.png)

*This matches the shorthand method syntax covered back in the objects module*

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

## 2. Methods Live On The Prototype Not The Instance

Every instance of a class shares the exact same method function rather than each one getting its own separate copy which can be confirmed directly by comparing two instances' methods.

```javascript
class Person {
    greet() {
        console.log("Hello");
    }
}

let asha = new Person();
let raj = new Person();

console.log(asha.greet === raj.greet); // true, the exact same shared function
```

---

## 3. A Method Accepting Parameters

A method accepts arguments exactly like any standalone function placed inside its own parentheses just like the constructor's parameters.

```javascript
class Calculator {
    add(a, b) {
        return a + b;
    }
}

let calc = new Calculator();
console.log(calc.add(3, 4)); // 7
```

---

## 4. One Method Calling Another

A method can call a sibling method through this exactly the way it would reach any other property and lets bigger behavior get built out of smaller reusable pieces.

![Composing behavior from several smaller methods](../images/js-methods/1789367528849-493460693.png)

*This is the same idea covered back in the object methods topic applied here to classes*

```javascript
class Order {
    constructor(price, taxRate) {
        this.price = price;
        this.taxRate = taxRate;
    }
    calculateTax() {
        return this.price * this.taxRate;
    }
    total() {
        return this.price + this.calculateTax();
    }
}

let order = new Order(100, 0.1);
console.log(order.total()); // 110
```

---

## 5. Method Chaining

A method that returns this instead of a plain value lets the very next method be called right on that same result and produces a readable chain of calls in a single line.

![Returning this is what makes chaining possible](../images/js-methods/1789367528300-572903994.png)

*Without returning this each method call would need its own separate line instead*

```javascript
class Counter {
    constructor() {
        this.count = 0;
    }
    increment() {
        this.count++;
        return this;
    }
}

let counter = new Counter();
counter.increment().increment().increment();
console.log(counter.count); // 3
```

---

## 6. Computed Method Names

A method's name can be computed dynamically using square brackets around an expression and uses the same computed property syntax already familiar from plain object literals.

```javascript
let methodName = "greet";

class Person {
    [methodName]() {
        console.log("Hello!");
    }
}

let asha = new Person();
asha.greet(); // Hello!
```

> **This is uncommon but occasionally genuinely useful**
> 
> Computed method names show up mostly in code that generates classes dynamically based on some configuration rather than in everyday hand written class definitions.

---

## 7. Methods And this Still Follow The Same Rules

Everything covered in the earlier module on this still applies to class methods exactly the same way including the risk of losing this if a method gets detached and called plainly elsewhere.

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }
    greet() {
        console.log(this.name);
    }
}

let asha = new Person("Asha");
let detachedGreet = asha.greet;
// detachedGreet(); // fails, this is lost since it's called plainly here
```

> 💡 **An Analogy For Class Methods**
> 
> Class methods are like tools kept in a shared toolbox that every instance of the class can reach for. Nobody needs their own personal copy of the hammer since everyone simply borrows the exact same one from the shared box whenever it's needed.

---

## 8. Class Methods Versus Object Literal Methods

A class method and an object literal method both end up as functions attached through a prototype but they get there through slightly different paths worth keeping straight.

| Aspect | Class Method | Object Literal Method |
|---|---|---|
| Where it's defined | Inside a class body | Directly inside an object literal |
| Where it ends up living | The class's prototype shared by every instance | Directly on that one specific object |
| Enumerable by default | No | Yes |

---

## 9. Common Mistakes

- Forgetting to return this from a method meant to support chaining
- Assuming each instance has its own separate copy of a method rather than sharing one
- Detaching a method from its instance and calling it plainly without accounting for the lost this
- Overusing computed method names in ordinary hand written classes where a plain name would be clearer

---

## 10. Key Takeaways

- A class method is written with a short syntax and lands on the class's shared prototype
- Every instance shares the exact same method function rather than each having its own copy
- A method can call sibling methods through this to build bigger behavior from smaller pieces
- Returning this from a method enables a readable chain of calls
- Every rule covered earlier about this still applies to class methods without exception

