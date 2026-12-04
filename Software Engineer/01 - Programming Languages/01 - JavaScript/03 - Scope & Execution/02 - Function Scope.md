# Function Scope

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-function-scope

A function is more than just a reusable block of logic. Every time it runs it creates its own private space for variables that no other part of the program can reach.

That private space is function scope and it's one of the oldest and most reliable ways JavaScript keeps different parts of a program from tripping over each other.

![A function creates its own bubble of variables](../images/js-function-scope/1789281605107-593349261.png)

*That bubble exists only while the function is actually running*

---

## 1. What Function Scope Actually Is

Function scope means a variable declared inside a function only exists inside that function and cannot be reached from anywhere outside it.

> 💡 **What Is Function Scope?**
> 
> Function scope is the region of code bounded by a function's opening and closing curly braces where variables declared with var or let or const inside that function stay confined to it. Once the function finishes running its local variables are gone entirely.

---

## 2. A Basic Demonstration

A variable declared with let inside a function is completely invisible once you step outside that function.

```javascript
function calculate() {
    let result = 42;
    console.log(result); // 42
}

calculate();
// console.log(result); // ReferenceError, result never left the function
```

---

## 3. Every Function Call Gets A Fresh Scope

Calling the same function multiple times creates a brand new independent scope on every single call so earlier calls never interfere with later ones.

```javascript
function makeGreeting(name) {
    let greeting = "Hello " + name;
    return greeting;
}

console.log(makeGreeting("Asha")); // Hello Asha
console.log(makeGreeting("Raj"));  // Hello Raj, a completely separate greeting variable
```

---

## 4. Different Functions Cannot See Each Other's Local Variables

Two functions sitting side by side in the same file each get their own separate scope and neither one can reach into the other's local variables.

![Sibling functions stay fully isolated from each other](../images/js-function-scope/1789281606517-714913409.png)

*This isolation is exactly what makes function scope so reliable for keeping code independent*

```javascript
function functionOne() {
    let secret = "only for functionOne";
}

function functionTwo() {
    // console.log(secret); // ReferenceError, secret belongs to functionOne alone
}

functionOne();
functionTwo();
```

---

## 5. Nested Functions Can See Outward

A function defined inside another function can reach variables from that outer function even though the reverse never works.

![Inner functions inherit access to their outer function's scope](../images/js-function-scope/1789281607374-883630605.png)

*This inward to outward visibility is the foundation the closures topic later builds directly on top of*

```javascript
function outer() {
    let outerValue = "from outer";

    function inner() {
        console.log(outerValue); // reaches out to the enclosing function
    }

    inner();
}

outer(); // from outer
```

---

## 6. var Ignores Blocks Inside A Function

A variable declared with var inside a block like an if statement still belongs to the entire enclosing function rather than just that block and that's different from how let and const behave in the same spot.

![var reaches past the block it was written in](../images/js-function-scope/1789281608085-497597476.png)

*This is one of the clearest reasons let and const largely replaced var in modern code*

```javascript
function checkAge(age) {
    if (age >= 18) {
        var canVote = true;
    }
    console.log(canVote); // true, var leaked out of the if block
}

checkAge(20);
```

> **The next two topics dig into this further**
> 
> Block scope and lexical scope build directly on this exact difference between var and let and const so keeping this example in mind will make both of those topics click faster.

---

## 7. Parameters Are Also Function Scoped

A function's parameters behave exactly like variables declared with let inside that function and follow the same scoping rules.

```javascript
function greet(name) {
    console.log(name);
}

greet("Asha");
// console.log(name); // ReferenceError, name only exists inside greet
```

> 💡 **An Analogy For Function Scope**
> 
> A function is like a hotel room with its own private safe. Whatever you lock inside that safe during your stay stays there and disappears entirely once checkout happens while a guest in a completely different room has no way to see or touch what's inside your particular safe.

---

## 8. Function Scope Versus Global Scope At A Glance

Comparing the two side by side makes it clear why keeping variables local is usually the safer default.

| Aspect | Global Scope | Function Scope |
|---|---|---|
| Where a variable is visible from | Anywhere in the program | Only inside the function it was declared in |
| Risk of accidental overwrites | High since anything can reach it | Low since it stays isolated to one function |
| Lifetime | Lasts for the entire program | Lasts only while that function call is running |

---

## 9. Common Mistakes

- Expecting a local variable from one function to be visible in a completely unrelated function
- Forgetting that var ignores block boundaries and leaks out of an if statement or a loop
- Assuming a function's parameters are visible outside that function just like any other local variable
- Relying on a variable's value surviving between separate calls to the same function without storing it somewhere outside that function

---

## 10. Key Takeaways

- Function scope confines a variable to the function where it was declared
- Every call to a function creates a brand new independent scope
- Sibling functions cannot see each other's local variables at all
- A nested function can reach outward into its enclosing function's scope but never the other way around
- var ignores block boundaries inside a function while let and const respect them

