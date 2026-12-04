# Getters & Setters

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-getters-setters

Most properties on an object just store a plain value with nothing happening behind the scenes when you read or change it.

A getter and a setter let a property run actual code the moment it's read or assigned while still looking exactly like a normal property from the outside and this topic covers how to define and use both.

![A getter runs on read and a setter runs on write](../images/js-getters-setters/1789283721618-139740122.png)

*Both still look like plain properties to whoever is using the object*

---

## 1. What A Getter Actually Is

A getter is a method that runs automatically whenever its associated property is read and lets that property return a computed value instead of a fixed stored one.

> 💡 **What Is A Getter?**
> 
> A getter is a special kind of method defined with the get keyword that runs whenever code reads the property it's attached to. From the outside it looks exactly like reading a plain property even though a function actually runs behind that read.

---

## 2. Writing A Getter

The get keyword in front of a method name turns that method into a getter accessed without parentheses like a plain property.

![No parentheses needed even though a function runs](../images/js-getters-setters/1789283722481-37367137.png)

*This is exactly what makes a getter feel invisible to whoever is using the object*

```javascript
let person = {
    firstName: "Asha",
    lastName: "Sharma",
    get fullName() {
        return this.firstName + " " + this.lastName;
    }
};

console.log(person.fullName); // Asha Sharma, no parentheses needed
```

---

## 3. What A Setter Actually Is

A setter is a method that runs automatically whenever its associated property is assigned and lets that assignment be validated or transformed before anything actually gets stored.

> 💡 **What Is A Setter?**
> 
> A setter is a special kind of method defined with the set keyword that runs whenever code assigns a value to the property it's attached to. It receives that assigned value as a parameter and decides what to do with it whether that means storing it directly or checking it first.

---

## 4. Writing A Setter

The set keyword in front of a method name turns that method into a setter triggered by a normal looking assignment.

![A plain looking assignment triggers real logic](../images/js-getters-setters/1789283723177-347823435.png)

*This is where validation and transformation naturally belong*

```javascript
let person = {
    firstName: "Asha",
    lastName: "Sharma",
    set fullName(value) {
        let parts = value.split(" ");
        this.firstName = parts[0];
        this.lastName = parts[1];
    }
};

person.fullName = "Raj Gupta";
console.log(person.firstName); // Raj
console.log(person.lastName);  // Gupta
```

---

## 5. Pairing A Getter With A Setter

A getter and a setter often work together on the same property name so reading it computes a value while assigning it updates the underlying data behind that value.

```javascript
let temperature = {
    celsius: 0,
    get fahrenheit() {
        return this.celsius * 9 / 5 + 32;
    },
    set fahrenheit(value) {
        this.celsius = (value - 32) * 5 / 9;
    }
};

temperature.celsius = 100;
console.log(temperature.fahrenheit); // 212

temperature.fahrenheit = 32;
console.log(temperature.celsius); // 0
```

---

## 6. Using A Setter To Validate Input

Because a setter receives the assigned value as a normal parameter it can check that value before deciding whether to actually store it.

```javascript
let account = {
    _balance: 0,
    get balance() {
        return this._balance;
    },
    set balance(value) {
        if (value < 0) {
            console.log("Balance cannot be negative");
            return;
        }
        this._balance = value;
    }
};

account.balance = 100;
console.log(account.balance); // 100

account.balance = -50;
console.log(account.balance); // 100, the invalid assignment was rejected
```

> **The leading underscore is just a naming convention**
> 
> Prefixing an internal property like _balance with an underscore signals to other developers that it's meant to be accessed through the getter and setter rather than touched directly even though JavaScript itself doesn't enforce that at all.

---

## 7. Common Use Cases

![Where getters and setters genuinely earn their place](../images/js-getters-setters/1789283724110-686572551.png)

*They shine whenever a property needs logic behind it rather than a plain stored value*

> 💡 **An Analogy For Getters And Setters**
> 
> A plain property is like a jar you can reach into directly and grab whatever is sitting inside. A getter and setter are more like a vending machine slot that looks just as simple to use but actually runs a small process behind the scenes every time you interact with it.

---

## 8. A Getter Alone Creates A Read Only Property

Defining only a getter with no matching setter makes that property effectively read only since there's nothing in place to actually handle an assignment to it.

```javascript
let circle = {
    radius: 5,
    get area() {
        return Math.PI * this.radius * this.radius;
    }
};

console.log(circle.area); // roughly 78.54

circle.area = 100; // silently does nothing in non strict code
console.log(circle.area); // still roughly 78.54, area was never actually stored
```

---

## 9. Common Mistakes

- Calling a getter or setter with parentheses as if it were a regular method
- Forgetting that a setter needs to actually store the value somewhere or the assignment silently does nothing useful
- Creating a getter without a matching setter and then being surprised an assignment to it fails or gets ignored
- Overusing getters and setters for properties that genuinely never need any logic behind them at all

---

## 10. Key Takeaways

- A getter runs code when its property is read while a setter runs code when its property is assigned
- Both are accessed exactly like plain properties with no parentheses required
- A getter and setter can share the same property name and work together as a computed pair
- A setter is a natural place to validate or transform a value before it's actually stored
- An internal property is often prefixed with an underscore by convention to signal it should go through the getter and setter instead of being touched directly

