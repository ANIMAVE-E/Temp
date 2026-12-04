# Variables

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-variables

Every program needs somewhere to keep a value while it works with it such as a score or a username or a running total that keeps changing. That's exactly what a variable is for.

JavaScript gives you three ways to create one. Only two of them are worth reaching for today. This topic covers all three so you understand exactly why.

![The three ways to declare a variable in JavaScript](../images/js-variables/1789277444288-592329633.png)

*let and const cover almost everything you'll write. var is mostly history at this point.*

---

## 1. What A Variable Actually Is

A variable is a named spot in memory that holds a value. Give it a name once and you can read that value or change it later just by using the name.

```javascript
let score = 10;
console.log(score); // 10
```

---

## 2. Declaring A Variable With let

let is the standard way to create a variable whose value might change later. Use it and reassign it whenever you need to.

```javascript
let score = 10;
score = 20;
console.log(score); // 20
```

---

## 3. const For Values That Never Change

const also creates a variable but locks the assignment in place. Try to reassign it and JavaScript stops you with an error before the program even finishes running.

```javascript
const taxRate = 0.08;
console.log(taxRate); // 0.08
// taxRate = 0.1; // throws a TypeError, const cannot be reassigned
```

> 💡 **const Doesn't Mean Frozen**
> 
> const only locks the variable name to one value. Picture it as a nameplate glued to a specific box rather than a lock on everything inside that box. You can't swap the box itself for a different one. But if that box holds an object or an array the contents inside it can still change freely.

```javascript
const user = { name: "Asha" };
user.name = "Ravi"; // allowed, still the same object
console.log(user.name); // Ravi

// user = { name: "New" }; // throws, this reassigns the box itself
```

---

## 4. var The Older Way

Before let and const existed in 2015 var was the only way to declare a variable. It still works today but it behaves in a few surprising ways that let and const were built specifically to fix.

```javascript
var score = 10;
var score = 20; // allowed, var lets you redeclare the same name
console.log(score); // 20
```

> **Redeclaring is rarely what you actually want**
> 
> Being allowed to declare the same variable name twice sounds harmless until a large file accidentally reuses a name and silently overwrites something a different part of the code was still relying on.

---

## 5. Choosing Between let And const And var

Modern JavaScript has a clear default. Reach for const first. Switch to let only once you know the value genuinely needs to change. Leave var alone entirely unless you're reading old code that already uses it.

| Keyword | Can Reassign | Can Redeclare | Recommended Today |
|---|---|---|---|
| let | Yes | No | Yes when the value changes |
| const | No | No | Yes as the default choice |
| var | Yes | Yes | No keep it out of new code |

---

## 6. Naming A Variable

A variable name can use letters and digits and dollar signs and underscores but can't start with a digit. JavaScript developers almost always write variable names in camelCase which starts lowercase and capitalizes each following word.

```javascript
let firstName = "Asha";
let totalOrderAmount = 249.99;
let isLoggedIn = true;
```

> **A name that describes itself saves everyone time**
> 
> userAge tells a reader exactly what it holds. A tells them nothing at all. Spend the extra few characters. Future you and everyone else reading the code will thank you.

---

## 7. Declaring Several Variables At Once

You can declare more than one variable in a single statement by separating them with a comma. Most style guides today still prefer one line per variable since it reads more clearly.

```javascript
let firstName = "Asha", lastName = "Verma", age = 28;
console.log(firstName, lastName, age);
```

---

## 8. Scope A First Look

Scope decides where in your code a variable is actually visible. let and const are block scoped which means a variable only exists inside the nearest pair of curly braces it was declared in.

```javascript
function checkAge(age) {
    if (age >= 18) {
        let status = "adult";
        console.log(status); // works fine here
    }
    // console.log(status); // fails, status doesn't exist out here
}
checkAge(20);
```

![Block scope inside a function](../images/js-variables/1789277445222-474536283.png)

*status only exists inside the if block that created it even though age is visible throughout the whole function*

> 💡 **What Is Scope?**
> 
> Scope is just the region of your code where a particular variable name is recognized. Step outside that region and the variable might as well not exist at all. The code right next to it can still see it perfectly fine.

---

## 9. Hoisting A First Look

JavaScript actually processes your declarations before running anything and moves them to the top of their scope behind the scenes. This is called hoisting and it explains a few error messages that otherwise look confusing.

![How hoisting affects a let declaration](../images/js-variables/1789277445869-77700971.png)

*The declaration exists early but stays unusable until the line that actually declares it runs*

> 💡 **What Is Hoisting?**
> 
> Hoisting is the engine's habit of noting every variable and function declaration in a scope before actually running any of the code line by line. With let and const the name is reserved early but touching it before its own declaration line still throws an error rather than quietly working.

```javascript
console.log(typeof score); // undefined, var is hoisted and usable early
var score = 10;

// console.log(total); // throws, let exists but isn't usable yet here
let total = 20;
```

---

## 10. Reassigning Versus Redeclaring

Reassigning changes the value an existing variable holds. Redeclaring tries to create a brand new variable with a name that's already taken in the same scope. let and const both block redeclaring on purpose.

![What let and const each allow](../images/js-variables/1789277446473-466086282.png)

*let allows a new value but not a second declaration while const allows neither*

```javascript
let score = 10;
score = 20; // reassignment, fine
// let score = 30; // redeclaration, throws an error
```

---

## 11. Putting It Together

A small script tracking a shopping cart shows let and const doing exactly the jobs they're meant for.

```javascript
const pricePerItem = 15;
let quantity = 2;
let total = pricePerItem * quantity;

console.log("Total:", total); // 30

quantity = 3;
total = pricePerItem * quantity;
console.log("Updated total:", total); // 45
```

pricePerItem never changes so it's a const. quantity and total both change as the cart updates so they're declared with let.

---

## 12. Common Mistakes

- Declaring everything with let out of habit instead of reaching for const first
- Assuming const freezes an object or array when it only locks the variable itself
- Trying to use a let or const variable before its own declaration line and being confused by the error
- Reusing var out of old habit and accidentally redeclaring a name already in use nearby
- Giving a variable a name so short it stops meaning anything a week later

---

## 13. Key Takeaways

- A variable is a named spot in memory holding a value you can read or change
- const locks the variable itself in place but never freezes what an object or array inside it can hold
- let allows reassignment but blocks redeclaring the same name in the same scope
- var predates let and const and allows both reassignment and redeclaring which causes real bugs
- Reach for const by default and switch to let only once a value genuinely needs to change
- let and const are block scoped and only exist inside the braces that declared them
- Hoisting moves declarations to the top of their scope before any code actually runs
- camelCase is the standard naming style for variables in JavaScript

