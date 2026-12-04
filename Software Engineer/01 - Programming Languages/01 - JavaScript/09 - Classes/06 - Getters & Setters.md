# Getters & Setters

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-getters-setters-m9

Getters and setters were already covered thoroughly back in the objects module and everything from that topic still applies exactly the same way inside a class.

This topic focuses specifically on how they combine with everything covered so far in this module especially private fields along with a couple of class specific details worth knowing.

![get and set inside a class read exactly like the object literal version](../images/js-getters-setters-m9/1789368203706-619480297.png)

*The syntax and behavior carry over directly from the earlier objects module*

---

## 1. A Quick Recap Inside A Class

A getter and setter inside a class use the exact same get and set keywords covered in the objects module and are just written as part of the class body instead of an object literal.

> 💡 **What Changes Inside A Class?**
> 
> Nothing about how a getter or setter actually behaves changes inside a class since the get and set keywords work identically to their object literal form. What changes is only where the property ends up living once the class is compiled into instances and a shared prototype.

```javascript
class Circle {
    constructor(radius) {
        this.radius = radius;
    }
    get area() {
        return Math.PI * this.radius * this.radius;
    }
}

let circle = new Circle(5);
console.log(circle.area.toFixed(2)); // 78.54
```

---

## 2. Pairing A Getter And Setter With A Private Field

Combining a private field with a public getter and setter was previewed in the previous topic and is one of the most common and genuinely useful patterns in everyday class based code.

![Real privacy paired with a controlled public interface](../images/js-getters-setters-m9/1789368204497-727009142.png)

*This exact combination shows up constantly in well designed classes*

```javascript
class Account {
    #balance = 0;

    get balance() {
        return this.#balance;
    }

    set balance(value) {
        if (value < 0) {
            console.log("Balance cannot be negative");
            return;
        }
        this.#balance = value;
    }
}

let account = new Account();
account.balance = 100;
console.log(account.balance); // 100
```

---

## 3. Where A Class Getter Actually Lives

A getter or setter defined inside a class ends up on the class's shared prototype rather than on each individual instance using the same sharing mechanism every other class method uses.

![Class getters and setters are shared just like any other method](../images/js-getters-setters-m9/1789368205097-775080667.png)

*This differs from an object literal getter which lives directly on that one specific object*

```javascript
class Circle {
    constructor(radius) {
        this.radius = radius;
    }
    get area() {
        return Math.PI * this.radius * this.radius;
    }
}

console.log(Object.getOwnPropertyDescriptor(Circle.prototype, "area").get !== undefined); // true
```

---

## 4. A Getter Alone For A Read Only Property

Defining only a getter with no matching setter inside a class makes that property effectively read only using the exact same behavior covered back in the objects module applied here.

```javascript
class Circle {
    constructor(radius) {
        this.radius = radius;
    }
    get area() {
        return Math.PI * this.radius * this.radius;
    }
}

let circle = new Circle(5);
circle.area = 100; // silently does nothing in non strict code
console.log(circle.area.toFixed(2)); // 78.54, unchanged
```

> **This is a common way to expose a computed value safely**
> 
> A read only getter lets outside code read a derived value like area without ever being able to set it directly to something inconsistent with the radius it was actually calculated from.

---

## 5. Static Getters And Setters

A getter or setter can be marked static which attaches it directly to the class itself rather than to instances and is accessed through the class name the same way a static method is.

![The static keyword applies to getters and setters too](../images/js-getters-setters-m9/1789368205686-862168268.png)

*This follows the exact same static idea covered back in the static methods topic*

```javascript
class Config {
    static #environment = "production";

    static get environment() {
        return Config.#environment;
    }
}

console.log(Config.environment); // production
```

---

## 6. Getters And Setters Are Not Enumerable By Default

A class getter or setter does not show up when looping over an instance's keys unlike a getter defined inside a plain object literal which is enumerable by default.

```javascript
class Circle {
    constructor(radius) {
        this.radius = radius;
    }
    get area() {
        return Math.PI * this.radius * this.radius;
    }
}

let circle = new Circle(5);
console.log(Object.keys(circle)); // [ 'radius' ], area is not listed here
```

> 💡 **An Analogy For Class Getters And Setters**
> 
> A class getter is like a display panel built into a machine that always shows a freshly calculated reading rather than a stored number that could quietly go stale. Every time you look at the panel it recalculates the value right then instead of showing something left over from earlier.

---

## 7. A Worked Example: Temperature Conversion

A getter and setter pair that convert between two related units shows the pattern doing real useful work beyond simple validation.

```javascript
class Temperature {
    #celsius = 0;

    get fahrenheit() {
        return this.#celsius * 9 / 5 + 32;
    }

    set fahrenheit(value) {
        this.#celsius = (value - 32) * 5 / 9;
    }

    get celsius() {
        return this.#celsius;
    }

    set celsius(value) {
        this.#celsius = value;
    }
}

let temp = new Temperature();
temp.celsius = 100;
console.log(temp.fahrenheit); // 212
```

---

## 8. Computed Getter And Setter Names

A getter or setter's name can be computed dynamically with square brackets using the same computed property syntax already familiar from plain object literals and class methods.

```javascript
let propertyName = "area";

class Circle {
    constructor(radius) {
        this.radius = radius;
    }
    get [propertyName]() {
        return Math.PI * this.radius * this.radius;
    }
}

let circle = new Circle(5);
console.log(circle.area.toFixed(2)); // 78.54
```

---

## 9. Common Mistakes

- Calling a getter or setter with parentheses as if it were a regular method
- Forgetting a class getter lives on the shared prototype rather than on each individual instance
- Assuming a class getter shows up in Object.keys the same way a plain property does
- Skipping the private field entirely and directly reading or writing this.balance inside the getter or setter itself

---

## 10. Key Takeaways

- Getters and setters work exactly the same way inside a class as they do in a plain object literal
- Pairing a private field with a public getter and setter is a common and genuinely useful class pattern
- A class getter or setter lives on the shared prototype rather than on each individual instance
- static can be applied to getters and setters the same way it applies to regular methods
- Class getters and setters are not enumerable by default unlike their object literal counterparts

