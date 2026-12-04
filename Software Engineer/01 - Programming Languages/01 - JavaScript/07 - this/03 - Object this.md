# Object this

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-object-this

The previous topic covered this inside a plain function in detail including the confusing default it falls back to when called with nothing in front of it.

This topic focuses on the far more useful and common case already used quietly throughout earlier topics: this inside a method actually called through an object.

![The object right before the dot decides this](../images/js-object-this/1789290887076-968274036.png)

*This is the single rule this entire topic is built around*

---

## 1. The Core Rule: Look At What's Before The Dot

When a method is called through an object using dot notation this inside that method refers to whatever object sits directly before the dot in that specific call.

> 💡 **What Decides this In A Method Call?**
> 
> this inside a method is determined by the object it was called through and specifically whatever appears immediately before the dot at the moment of the call. It has nothing to do with where the method function was originally defined.

---

## 2. A Basic Example

A method reading a property off its own object shows the core rule in its simplest form.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log("Hello, I'm " + this.name);
    }
};

user.greet(); // Hello I'm Asha, this refers to user
```

---

## 3. this Follows The Call Not The Definition

Looking at exactly what sits before the dot in the actual call rather than where the method was originally written is the only thing that matters for deciding this.

![The call site is what matters and not the definition site](../images/js-object-this/1789290888096-991722813.png)

*This connects directly back to the previous topic's core lesson about call time versus definition time*

---

## 4. Sharing One Method Across Different Objects

Assigning the exact same function as a method on two separate objects lets this adapt to whichever object actually made the call without needing two separate copies of the function.

![One function serving multiple objects](../images/js-object-this/1789290888780-914073572.png)

*this is what makes this sharing possible without any duplication*

```javascript
function greet() {
    console.log("Hello, I'm " + this.name);
}

let userA = { name: "Asha", greet: greet };
let userB = { name: "Raj", greet: greet };

userA.greet(); // Hello I'm Asha
userB.greet(); // Hello I'm Raj
```

---

## 5. Accessing Other Properties Through this

A method can use this to reach any of its object's other properties and not just read a single value which makes it possible to update the object's own state from inside one of its methods.

```javascript
let counter = {
    count: 0,
    increment: function() {
        this.count = this.count + 1;
    }
};

counter.increment();
counter.increment();
console.log(counter.count); // 2
```

---

## 6. this Inside A Nested Object's Method

A method defined on a nested object refers to its own immediate parent object through this and not the outer object several levels up the structure.

![this always points to the closest object and never a distant ancestor](../images/js-object-this/1789290889445-410403311.png)

*The dot rule still applies exactly the same way for nested structures*

```javascript
let company = {
    name: "Acme",
    ceo: {
        name: "Priya",
        introduce: function() {
            console.log("I'm " + this.name); // this is ceo, not company
        }
    }
};

company.ceo.introduce(); // I'm Priya
```

> **The dot immediately before the call is what counts**
> 
> In company.ceo.introduce() the object immediately before the final dot is ceo so that's exactly what this refers to inside introduce completely regardless of how deeply nested ceo happens to be.

---

## 7. Calling A Method Through A Variable Reference

Storing an object in a new variable and calling a method through that variable still applies the exact same dot rule since the variable simply refers to the same original object.

```javascript
let user = { name: "Asha", greet: function() { console.log(this.name); } };
let sameUser = user;

sameUser.greet(); // Asha, sameUser is just another name for the same object
```

> 💡 **An Analogy For this In A Method**
> 
> this inside a method is like answering the question who called me by looking at whoever is standing directly in front of you right now rather than by remembering who trained you originally. The same skill set can serve a completely different person depending purely on who's currently asking.

---

## 8. Calling A Method From Inside Bracket Notation

Calling a method reached through bracket notation instead of dot notation still applies the exact same rule since bracket notation is just another way to access a property before calling it.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log(this.name);
    }
};

let methodName = "greet";
user[methodName](); // Asha, this still refers to user
```

---

## 9. Common Mistakes

- Assuming this inside a method refers to where the function was defined rather than how it was called
- Forgetting that a method on a deeply nested object refers to its immediate parent rather than a distant outer object
- Expecting two objects sharing the same method function to somehow share the same this
- Overlooking that storing an object in a new variable doesn't change what this refers to when calling a method through it

---

## 10. Key Takeaways

- this inside a method refers to whatever object sits directly before the dot in the actual call
- The exact same function can serve as a method on multiple objects with this adapting to whichever one made the call
- A method can use this to read or update any of its object's other properties
- A nested object's method refers to its own immediate parent through this rather than a distant outer object
- What matters is the call site and not where the method function was originally defined

