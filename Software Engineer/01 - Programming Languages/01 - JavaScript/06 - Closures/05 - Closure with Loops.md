# Closure with Loops

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-closure-with-loops

An earlier topic briefly previewed a classic trap where a loop full of closures all seemed to remember the exact same value instead of their own individual one.

This topic slows down and walks through why that happens and why let fixes it so cleanly and how developers solved it before let even existed in the language.

![The classic closures inside a loop bug](../images/js-closure-with-loops/1789289573370-136546217.png)

*Every generated closure ends up pointing at the loop's single shared variable*

---

## 1. Seeing The Problem

A loop using var and creating a closure on each pass produces closures that all end up reporting the loop's final value instead of their own individual iteration's value.

```javascript
for (var i = 0; i < 3; i++) {
    setTimeout(function() {
        console.log(i);
    }, 0);
}
// prints 3 3 3, every callback shares the exact same i
```

---

## 2. Why This Actually Happens

var is function scoped rather than block scoped so the entire loop shares just one lexical environment and just one i and every closure created inside the loop ends up pointing at that same single variable.

![One shared environment versus a fresh one per iteration](../images/js-closure-with-loops/1789289574484-167553804.png)

*This is the exact same var versus let difference covered back in the block scope topic*

> 💡 **What's Actually Happening Behind The Scenes?**
> 
> By the time any of the setTimeout callbacks actually run the loop has already finished completely and i has already reached its final value of 3. Since every callback shares that same one variable through its closure they all read the same final value instead of the value i happened to hold during their own specific iteration.

---

## 3. Fixing It With let

Switching the loop's counter from var to let creates a brand new lexical environment for every single iteration so each closure captures its own separate binding instead of sharing one.

![The simplest possible fix in modern code](../images/js-closure-with-loops/1789289575188-505081479.png)

*One word change resolves the entire problem*

```javascript
for (let i = 0; i < 3; i++) {
    setTimeout(function() {
        console.log(i);
    }, 0);
}
// prints 0 1 2, each callback captured its own iteration's i
```

---

## 4. How Developers Fixed This Before let Existed

Before let arrived wrapping the loop body in an immediately invoked function expression manually created a fresh scope for each iteration and achieved the same result the hard way.

![A manual workaround that's rarely needed today](../images/js-closure-with-loops/1789289575786-765000511.png)

*Understanding this still helps when reading older codebases written before let was available*

```javascript
for (var i = 0; i < 3; i++) {
    (function(iCopy) {
        setTimeout(function() {
            console.log(iCopy);
        }, 0);
    })(i);
}
// prints 0 1 2, the IIFE created a fresh scope holding its own copy of i
```

---

## 5. Another Old Workaround: forEach

Switching from a plain for loop to array.forEach also sidesteps the problem entirely since each call to the callback naturally receives its own separate parameter.

```javascript
[0, 1, 2].forEach(function(i) {
    setTimeout(function() {
        console.log(i);
    }, 0);
});
// prints 0 1 2, each call to the forEach callback got its own i parameter
```

> **This works because of how function parameters behave**
> 
> Every call to a function creates a brand new set of parameter variables and that's exactly the same fresh binding per call that let provides inside a for loop.

---

## 6. This Isn't Just About setTimeout

The exact same trap shows up with any closure created inside a var loop including event listeners and callbacks passed into other asynchronous functions and not only setTimeout specifically.

```javascript
let buttons = ["Save", "Cancel", "Delete"];
let handlers = [];

for (let i = 0; i < buttons.length; i++) {
    handlers.push(function() {
        console.log("Clicked: " + buttons[i]);
    });
}

handlers[0](); // Clicked: Save
handlers[2](); // Clicked: Delete
```

---

## 7. A Step By Step Trace Through The Bug

Walking through the var version line by line makes it clear exactly when the problem actually happens.

- The loop runs synchronously all the way through and increments the shared i up to 3 before stopping
- Every setTimeout call schedules its callback but none of them run yet
- Only after the loop finishes and the delay passes do the callbacks actually start running
- By that point i already holds its final value of 3 and every callback reads that same shared value

---

## 8. Closures Inside Nested Loops

The same fix applies just as cleanly when closures are created inside nested loops as long as both loop counters use let rather than var.

```javascript
for (let row = 0; row < 2; row++) {
    for (let col = 0; col < 2; col++) {
        setTimeout(function() {
            console.log("row " + row + " col " + col);
        }, 0);
    }
}
// row 0 col 0
// row 0 col 1
// row 1 col 0
// row 1 col 1
```

> 💡 **An Analogy For This Whole Problem**
> 
> A var loop is like five people all reading off the same single sticky note that keeps getting updated so by the time anyone actually looks at it they all see whatever number was written there last. A let loop is like handing each person their own separate sticky note the moment they arrive so each one keeps the exact number that was true for them specifically.

---

## 9. Common Mistakes

- Using var in a loop that creates closures without realizing they'll all share the same final value
- Reaching for a manual IIFE workaround in modern code when switching to let already solves the problem
- Assuming the bug is specific to setTimeout rather than any closure created inside a var loop
- Forgetting that array methods like forEach avoid this trap naturally through their own parameter passing

---

## 10. Key Takeaways

- A var loop shares one single variable across every closure created inside it
- let creates a fresh binding for every single iteration and gives each closure its own independent copy
- Before let existed an IIFE inside the loop body manually created that same fresh scope
- Array methods like forEach sidestep the problem naturally through their own callback parameters
- This trap applies to any closure created inside a loop and not just setTimeout specifically

