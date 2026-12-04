# Arrow Functions

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-arrow-functions

Arrow functions arrived in modern JavaScript as a shorter way to write a function and quickly became the default choice in a lot of everyday code.

They aren't just shorter syntax though. Arrow functions behave differently in one specific way that trips up a lot of people the first time they run into it and this topic covers both the shorthand and that key difference.

![The same logic written as a regular function and as an arrow function](../images/js-arrow-functions/1789280511443-78156688.png)

*Arrow functions trade the function keyword and braces for a compact arrow*

---

## 1. What An Arrow Function Actually Is

An arrow function is a compact way to write a function expression using the => symbol instead of the function keyword.

> 💡 **What Is An Arrow Function?**
> 
> An arrow function is a function written with a parameter list followed by => and then a body. It is always a function expression and never a standalone function declaration on its own.

---

## 2. Basic Syntax

An arrow function starts with parentheses holding the parameters then an arrow then the body.

```javascript
const add = (a, b) => {
    return a + b;
};

console.log(add(2, 3)); // 5
```

---

## 3. Shortening It Further

When the body is a single expression the curly braces and the return keyword can both be dropped and the expression's result becomes the return value automatically.

![Two shortcuts stack together](../images/js-arrow-functions/1789280512670-847668966.png)

*Fewer parameters and a single expression body both trim the syntax down*

```javascript
const add = (a, b) => a + b;
console.log(add(2, 3)); // 5
```

---

## 4. A Single Parameter Drops Its Parentheses

When an arrow function takes exactly one parameter the parentheses around it become optional.

```javascript
const square = x => x * x;
console.log(square(5)); // 25
```

> **Zero parameters still need parentheses**
> 
> An arrow function with no parameters at all must keep an empty pair of parentheses since there's nothing to drop them for such as () => console.log("done").

---

## 5. Returning An Object Literal

Returning an object directly from a shortened arrow function needs an extra pair of parentheses around it since otherwise JavaScript reads the curly braces as the start of a function body instead of an object.

```javascript
const makeUser = (name) => ({ name: name, active: true });
console.log(makeUser("Asha")); // { name: 'Asha', active: true }
```

---

## 6. Arrow Functions And this

This is the part that actually matters beyond shorter syntax. A regular function gets its own this value every time it's called. An arrow function has no this of its own at all and instead uses whatever this was in the surrounding code where it was defined.

![Where this comes from in each kind of function](../images/js-arrow-functions/1789280513443-666048694.png)

*An arrow function borrows this from its surroundings instead of creating a fresh one*

```javascript
const person = {
    name: "Raj",
    regularGreet: function() {
        console.log("Regular: " + this.name);
    },
    arrowGreet: () => {
        console.log("Arrow: " + this.name);
    }
};

person.regularGreet(); // Regular: Raj
person.arrowGreet();   // Arrow: undefined, this isn't the object here
```

> 💡 **An Analogy For this In Arrow Functions**
> 
> A regular function is like a new employee who introduces themselves fresh at every single meeting they walk into. An arrow function is more like a name tag that was printed once before any meetings started and never changes no matter which room it ends up in.

---

## 7. Why This Matters Inside Callbacks

Arrow functions are especially popular as short callback functions passed into array methods since they keep the outer this intact instead of overriding it by accident.

![Arrow functions as compact callback arguments](../images/js-arrow-functions/1789280514155-559771536.png)

*Their brevity is why they show up constantly with map and filter and similar methods*

```javascript
let numbers = [1, 2, 3, 4];
let doubled = numbers.map(n => n * 2);
console.log(doubled); // [2, 4, 6, 8]
```

---

## 8. What Arrow Functions Cannot Do

- They cannot be used as constructors with the new keyword
- They don't have their own arguments object like a regular function does
- They cannot be used as object methods where this needs to refer to that object
- They cannot be hoisted the way a function declaration can since they're always expressions

---

## 9. Choosing Between An Arrow Function And A Regular One

| Situation | Better Choice |
|---|---|
| A short one line callback for map or filter | Arrow function for the compact syntax |
| An object method that needs this to be the object | Regular function since arrow functions skip their own this |
| A function meant to be used with new as a constructor | Regular function since arrow functions can't be constructors |

---

## 10. Key Takeaways

- An arrow function is a shorter function expression written with the => symbol
- A single expression body can drop both the braces and the return keyword
- A single parameter can drop its surrounding parentheses
- An arrow function has no this of its own and borrows it from the surrounding code
- Arrow functions cannot be used as constructors or as object methods that rely on their own this

