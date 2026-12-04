# Static Methods

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-static-methods

Every method covered in the previous topic belonged to an instance and needed one to actually be called through.

Some behavior genuinely belongs to the class as a whole instead rather than to any single instance of it and static methods are exactly the tool built for that kind of behavior.

![Two different homes for two different kinds of behavior](../images/js-static-methods/1789367642123-342825783.png)

*A static method skips the instance entirely and attaches straight to the class*

---

## 1. What A Static Method Actually Is

A static method is a method attached directly to a class itself rather than to instances created from that class and is called through the class name instead of through an object.

> 💡 **What Is A Static Method?**
> 
> A static method is a function defined on a class using the static keyword that belongs to the class as a whole rather than to any individual instance. It's called directly on the class name and never needs new or an existing instance to work.

---

## 2. Writing A Static Method

Placing the static keyword in front of a method inside a class body marks it as belonging to the class rather than to instances.

![One keyword changes where a method lives entirely](../images/js-static-methods/1789367642909-980964669.png)

*Everything else about the method's syntax stays exactly the same*

```javascript
class MathHelper {
    static square(n) {
        return n * n;
    }
}

console.log(MathHelper.square(5)); // 25
```

---

## 3. Instances Cannot Call A Static Method

Calling a static method through an instance instead of the class itself fails since static methods were never attached to the instances in the first place.

```javascript
class MathHelper {
    static square(n) {
        return n * n;
    }
}

let helper = new MathHelper();
// helper.square(5); // TypeError, square is not a function on the instance
```

---

## 4. A Static Method's this Refers To The Class

Inside a static method this refers to the class itself rather than any instance and it has no access at all to instance specific data.

![Static methods live in a different world from instance data](../images/js-static-methods/1789367643555-808974551.png)

*This is exactly why static methods work best for behavior that doesn't need any particular instance's data*

```javascript
class Counter {
    static describe() {
        console.log(this.name); // this is the class Counter itself here
    }
}

Counter.describe(); // Counter
```

---

## 5. A Static Method As A Factory

A common use for a static method is building and returning a new instance itself often with some extra logic the plain constructor doesn't handle directly.

```javascript
class Person {
    constructor(name) {
        this.name = name;
    }

    static fromFullName(fullName) {
        let firstName = fullName.split(" ")[0];
        return new Person(firstName);
    }
}

let asha = Person.fromFullName("Asha Sharma");
console.log(asha.name); // Asha
```

---

## 6. Tracking Something Shared Across Every Instance

A static method paired with a static property can track information across every instance ever created which is something no single instance could keep track of on its own.

```javascript
class Person {
    static count = 0;

    constructor(name) {
        this.name = name;
        Person.count++;
    }

    static getCount() {
        return Person.count;
    }
}

new Person("Asha");
new Person("Raj");

console.log(Person.getCount()); // 2
```

> **Static properties follow the exact same static idea**
> 
> A property marked static such as count above lives on the class itself rather than on any instance and tracks shared information exactly the way a static method offers shared behavior.

---

## 7. Common Real World Uses

![A few realistic reasons to reach for a static method](../images/js-static-methods/1789367644219-366697599.png)

*None of these actually need any particular instance's own data to work*

> 💡 **An Analogy For Static Methods**
> 
> A static method is like a front desk service available to anyone visiting a building rather than something tied to any specific apartment inside it. You don't need to actually live there to use the front desk since it belongs to the building itself.

---

## 8. Static Methods Are Inherited By Subclasses Too

A class extending another one inherits its static methods just as automatically as it inherits regular instance methods and previews the inheritance topic covered later in this module.

```javascript
class Shape {
    static describe() {
        console.log("A shape");
    }
}

class Circle extends Shape {}

Circle.describe(); // A shape, inherited from Shape
```

---

## 9. Common Mistakes

- Trying to call a static method through an instance instead of the class itself
- Expecting a static method to have access to this.name or other instance specific data
- Forgetting the static keyword and accidentally defining a regular instance method instead
- Reaching for a static method when the behavior actually needs a specific instance's own data

---

## 10. Key Takeaways

- A static method belongs to the class itself and is called directly on the class name
- Instances cannot call a static method since it was never attached to them
- Inside a static method this refers to the class rather than any instance
- A static method is a natural fit for factory functions and shared utility behavior
- Static properties work the same way and track shared information on the class rather than on instances

