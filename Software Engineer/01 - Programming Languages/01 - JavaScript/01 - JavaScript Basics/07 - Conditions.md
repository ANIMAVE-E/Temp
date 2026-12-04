# Conditions

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-conditions

A program that always does the exact same thing regardless of the situation isn't very useful. Conditions are how your code makes a decision and runs different paths depending on what's actually true at that moment.

This topic covers every way JavaScript lets you branch your code all the way from a simple if to patterns built entirely out of the logical operators from an earlier topic.

![How an if else if else chain gets evaluated](../images/js-conditions/1789278746804-173253593.png)

*Each condition is checked in order and the first one that's true wins*

---

---

## 1. What A Condition Actually Is

A condition is any expression that JavaScript can evaluate down to true or false. Every if and every switch case and every loop from the next topic all lean on this exact same idea underneath.

---

## 2. The if Statement

if runs a block of code only when its condition is truthy.

```javascript
let age = 20;
if (age >= 18) {
    console.log("You can vote");
}
```

---

## 3. else And else if

else runs when the if condition was false. else if lets you check another condition before falling back to a final else and you can chain as many of these together as you need.

```javascript
let age = 15;
if (age >= 18) {
    console.log("Adult");
} else if (age >= 13) {
    console.log("Teenager");
} else {
    console.log("Child");
}
```

---

## 4. Nested Conditions

A condition can contain another condition inside it which is useful when the second question only makes sense after the first one has already been answered.

```javascript
let isLoggedIn = true;
let hasPermission = false;

if (isLoggedIn) {
    if (hasPermission) {
        console.log("Welcome to the dashboard");
    } else {
        console.log("Access denied");
    }
} else {
    console.log("Please log in");
}
```

![A nested condition checking login and permission separately](../images/js-conditions/1789278748663-161952029.png)

*The inner condition only gets checked once the outer one already passed*

> **Nesting too deeply gets hard to follow**
> 
> Three or four levels of nested if statements usually means the logic is ready to be pulled apart into a separate function or rewritten with early returns instead.

---

## 5. The switch Statement

switch compares one value against several possible matches and runs whichever case fits. It reads more clearly than a long chain of else if statements once you're checking the same variable against many specific values.

```javascript
let day = "Monday";
switch (day) {
    case "Monday":
        console.log("Start of the work week");
        break;
    case "Friday":
        console.log("Almost the weekend");
        break;
    default:
        console.log("Just another day");
}
```

![How a switch statement finds its match](../images/js-conditions/1789278747913-64174084.png)

*Each case is checked in order until one fits or the default case runs*

> 💡 **What Is Fallthrough?**
> 
> Fallthrough happens when a case is missing its break statement. Instead of stopping after running that case's code JavaScript just keeps going straight into the next case underneath it and runs that one too whether it actually matched or not.

```javascript
let day = "Monday";
switch (day) {
    case "Monday":
        console.log("Start of the week");
        // no break here on purpose
    case "Tuesday":
        console.log("This runs too, fallthrough"); // this line runs even though day is "Monday"
        break;
}
```

---

## 6. switch Versus An if else Chain

Both accomplish the same basic goal so the choice usually comes down to readability. switch shines when you're comparing one variable against many exact values. if else chains handle ranges and combined conditions that switch simply can't express cleanly.

| Situation | Better Fit |
|---|---|
| Checking one variable against many exact values | switch |
| Checking a range like age >= 18 | if else |
| Combining several unrelated conditions together | if else |
| Matching against a small fixed set of strings | switch |

---

## 7. Short Circuit Patterns In Real Code

The logical operators from an earlier topic double as a compact way to write a condition without an if statement at all and this shows up constantly in real JavaScript code.

![Using && to conditionally run a function](../images/js-conditions/1789278749346-935494761.png)

*showWelcome only runs at all if isLoggedIn is truthy first*

```javascript
let isLoggedIn = true;
isLoggedIn && console.log("Welcome back");

let userName = null;
let displayName = userName || "Guest";
console.log(displayName); // Guest
```

> 💡 **An Analogy For switch Versus if else**
> 
> An if else chain is like a series of checkpoints you walk through one at a time with each one asking its own separate question. A switch statement is more like a single sorting machine that looks at one label and immediately routes you to the matching lane. That only works cleanly when every lane is checking that exact same label.

---

---

## 8. Guard Clauses As A Cleaner Alternative To Nesting

A guard clause checks for a problem right at the top of a function and returns early instead of wrapping the rest of the function in a nested if block. The main logic stays flat and easy to follow instead of drifting further right with every added check.

```javascript
function processOrder(order) {
    if (!order) return "No order provided";
    if (order.items.length === 0) return "Order is empty";

    return "Processing " + order.items.length + " items";
}

console.log(processOrder(null)); // No order provided
console.log(processOrder({ items: [] })); // Order is empty
console.log(processOrder({ items: [1, 2] })); // Processing 2 items
```

> **Compare this to nesting everything**
> 
> Writing this same logic with nested if statements instead of guard clauses would push the real processing logic two levels deep before it even started for no real benefit.

---

## 9. Putting It Together

A small script grading a test score shows if else and switch and a short circuit pattern all doing real work in one place.

```javascript
let score = 85;
let grade;

if (score >= 90) {
    grade = "A";
} else if (score >= 80) {
    grade = "B";
} else if (score >= 70) {
    grade = "C";
} else {
    grade = "F";
}

console.log("Grade:", grade);

let passed = grade !== "F";
passed && console.log("You passed");
```

---

## 10. Common Mistakes

- Forgetting break inside a switch case and accidentally falling through into the next one
- Nesting if statements several levels deep when a few early returns would read far more clearly
- Reaching for switch to check a range of numbers when if else was actually the right tool
- Writing a long else if chain to check one variable against many exact values instead of a switch
- Using = instead of == or === by accident inside a condition which assigns instead of comparing

---

## 11. Key Takeaways

- if runs a block only when its condition is truthy
- else if lets you check additional conditions before a final else catches everything else
- switch compares one value against several exact matches and reads more clearly for that specific case
- Forgetting break inside a switch case causes fallthrough into the next case
- && and || can express simple conditions compactly without a full if statement
- Deep nesting is usually a sign the logic is ready to be simplified or pulled into its own function

