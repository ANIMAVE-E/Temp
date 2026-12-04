# Function Declaration

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-function-declaration

Every program eventually repeats the same piece of logic more than once. A function is how JavaScript lets you write that logic a single time and then reuse it wherever you need it.

This topic looks specifically at the function declaration which is the most traditional way to define one and everything that comes with it including parameters and return values and hoisting and the rules around naming and scope.

![The anatomy of a function declaration](../images/js-function-declaration/1789280270329-167643868.png)

*Four pieces make up every function declaration and each one has a specific job*

---

## 1. What A Function Actually Is

A function is a named block of code that runs only when it's called. Think of it as a small reusable machine: you feed it input and it hands back a result.

> 💡 **What Is A Function Declaration?**
> 
> A function declaration is a function defined using the function keyword followed by a name at the top level of your code such as function greet() { }. It's distinct from other ways of writing functions that you'll meet in later topics such as arrow functions and function expressions.

---

## 2. Writing Your First Function Declaration

The syntax starts with the function keyword followed by a name then a pair of parentheses and then a body wrapped in curly braces.

```javascript
function greet() {
    console.log("Hello there!");
}

greet(); // Hello there!
```

---

## 3. Defining Versus Calling

Writing a function only defines it. Nothing inside actually runs until you call it by name followed by parentheses.

![Defining a function is not the same as running it](../images/js-function-declaration/1789280271514-810894558.png)

*The body only executes the moment the function is called by name*

```javascript
function sayGoodbye() {
    console.log("Goodbye!"); // this line never runs on its own
}
// nothing happens here yet

sayGoodbye(); // now it runs
```

---

## 4. Parameters

Parameters are named placeholders listed inside the parentheses that let a function accept input from whoever calls it.

```javascript
function greet(name) {
    console.log("Hello " + name + "!");
}

greet("Asha"); // Hello Asha!
greet("Raj");  // Hello Raj!
```

A function can accept more than one parameter by separating them with commas in the definition.

```javascript
function add(a, b) {
    console.log(a + b);
}

add(2, 3); // 5
```

---

## 5. The return Statement

A function that only logs something is useful but limited. return lets a function hand a value back to whatever called it so that value can be stored or used elsewhere.

![What happens when a function hits return](../images/js-function-declaration/1789280272844-953075540.png)

*A function stops the instant it reaches return and sends that value straight back*

```javascript
function add(a, b) {
    return a + b;
}

let result = add(4, 5);
console.log(result); // 9
```

> **A function without return sends back undefined**
> 
> If a function never reaches a return statement or reaches one with no value after it then calling that function produces undefined rather than nothing at all.

---

## 6. Hoisting Makes Declarations Special

Function declarations are hoisted which means JavaScript makes the entire function available before the code even starts running line by line. That's why a function declaration can be called before the line where it's actually written.

![Why calling a function early still works](../images/js-function-declaration/1789280272193-145140022.png)

*JavaScript scans and stores every function declaration before running any code at all*

```javascript
sayHi(); // works fine even though sayHi is defined below

function sayHi() {
    console.log("Hi!");
}
```

> 💡 **An Analogy For Hoisting**
> 
> Imagine a restaurant kitchen reading the entire menu before opening for the day rather than learning about a dish only when a customer orders it. By the time the first order comes in the whole menu is already known. That's what hoisting does with function declarations before your code starts running.

---

## 7. Function Scope

Variables declared inside a function only exist inside that function and disappear once the function finishes running. Code outside the function can't see or touch them.

```javascript
function calculate() {
    let total = 100;
    console.log(total); // 100
}

calculate();
// console.log(total); // ReferenceError, total does not exist out here
```

---

## 8. Naming A Function

A function name follows the same rules as a variable name and should describe what the function does using a verb where possible such as calculateTotal or fetchUserData rather than something vague like doStuff.

| Good Name | Why It Works |
|---|---|
| calculateTax | Clearly states the action being performed |
| isValidEmail | Starts with is which signals it returns true or false |
| fetchOrders | Names both the action and what it retrieves |

---

## 9. Common Mistakes

- Forgetting the parentheses when calling a function and accidentally logging the function itself
- Expecting a value back from a function that never uses return
- Assuming a variable declared inside a function is available outside it
- Giving a function a vague name that doesn't describe what it actually does
- Confusing a function declaration with the function expressions and arrow functions covered in later topics

---

## 10. Key Takeaways

- A function declaration starts with the function keyword followed by a name and a body
- Parameters let a function accept input and return lets it send a result back
- A function without a return statement sends back undefined
- Function declarations are hoisted so they can be called before the line where they're written
- Variables declared inside a function stay confined to that function
- A good function name describes the action it performs using a clear verb

