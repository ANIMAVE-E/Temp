# Object Methods

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-object-methods

An object isn't limited to holding plain data like numbers and strings. It can hold behavior too in the form of a function attached directly to one of its properties.

A property like that is called a method and this topic covers how to write one and how this connects a method back to its own object and a couple of syntax choices worth knowing about.

![A method is just a function living on an object](../images/js-object-methods/1789283465424-82851260.png)

*Calling it works exactly like calling any other function once you reach it*

---

## 1. What A Method Actually Is

A method is a property whose value happens to be a function and calling it works the same way as accessing any other property followed by parentheses.

> 💡 **What Is A Method?**
> 
> A method is a function stored as a property on an object so that it can be called through that object using dot or bracket notation. The only real difference between a method and a regular standalone function is where it lives and how it gets called.

---

## 2. Writing A Basic Method

Assigning a function as the value of a property turns that property into a method.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log("Hello, I am " + this.name);
    }
};

user.greet(); // Hello, I am Asha
```

---

## 3. How this Connects A Method To Its Object

Inside a method this refers to the object the method was called through and that lets that method reach the object's own properties without hardcoding the object's name.

![this is what makes a method reusable across objects](../images/js-object-methods/1789283466411-460048241.png)

*The same method definition works correctly no matter which object it's attached to*

```javascript
let userA = { name: "Asha", greet: function() { console.log(this.name); } };
let userB = { name: "Raj", greet: userA.greet };

userA.greet(); // Asha
userB.greet(); // Raj, this adapts to whichever object called it
```

---

## 4. Shorthand Method Syntax

Modern JavaScript allows dropping the colon and the function keyword entirely when writing a method and that produces a noticeably shorter and cleaner definition.

![Two ways to write the exact same method](../images/js-object-methods/1789283467058-678054905.png)

*The shorthand version behaves identically to the longer function keyword version*

```javascript
let user = {
    name: "Asha",
    greet() {
        console.log("Hello, I am " + this.name);
    }
};

user.greet(); // Hello, I am Asha
```

---

## 5. Arrow Functions Make Poor Methods

An arrow function used as a method doesn't get its own this at all and instead borrows this from whatever scope the object literal was written inside and that almost never points at the object you actually wanted.

![A common pitfall worth avoiding](../images/js-object-methods/1789283467641-410213076.png)

*This is exactly the behavior covered back in the arrow functions and execution context topics*

```javascript
let user = {
    name: "Asha",
    greet: () => {
        console.log(this.name); // this does not refer to user here
    }
};

user.greet(); // undefined
```

> **Use a regular function or shorthand syntax for any method that needs this**
> 
> Save arrow functions for callbacks inside a method where you specifically want to keep the outer this intact rather than for the method definition itself.

---

## 6. A Method Calling Another Method

One method on an object can call a sibling method through this exactly the way it would reach any other property.

```javascript
let calculator = {
    value: 10,
    double() {
        this.value = this.value * 2;
    },
    show() {
        console.log(this.value);
    }
};

calculator.double();
calculator.show(); // 20
```

---

## 7. Methods Can Accept Parameters Too

A method accepts arguments exactly like any standalone function and they're placed inside its parentheses right alongside whatever it does with this.

```javascript
let calculator = {
    value: 10,
    add(amount) {
        this.value += amount;
    }
};

calculator.add(5);
console.log(calculator.value); // 15
```

---

## 8. Built In Methods You've Already Been Using

Plenty of methods used constantly throughout this course were already object methods behind the scenes such as console.log itself which is a method on the console object.

> 💡 **An Analogy For Methods**
> 
> A plain property is like a label on a jar describing what's inside it. A method is more like a jar with a built in lever that actually does something when you pull it and this inside that lever always knows which specific jar it's attached to.

---

## 9. Common Mistakes

- Writing a method as an arrow function and being surprised that this doesn't point at the object
- Forgetting parentheses when calling a method and accidentally logging the function itself
- Hardcoding an object's name inside its own method instead of using this to stay flexible
- Assuming a method copied to a different object still refers back to its original object

---

## 10. Key Takeaways

- A method is simply a function stored as a property on an object
- this inside a method refers to whichever object the method was actually called through
- Shorthand method syntax drops the colon and function keyword for a cleaner definition
- Arrow functions make poor methods since they don't get their own this at all
- A method can call sibling methods and accept parameters exactly like any standalone function

