# Block Scope

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-block-scope

Function scope isn't the only boundary JavaScript recognizes. A much smaller boundary called block scope arrived alongside let and const and it changed how carefully you need to think about where a variable actually lives.

This topic covers what counts as a block and how let and const respect that boundary while var completely ignores it and why that distinction ends up mattering the most inside loops.

![Any pair of curly braces creates a block](../images/js-block-scope/1789281702107-73995876.png)

*let and const respect that boundary strictly*

---

## 1. What A Block Actually Is

A block is any section of code wrapped in curly braces including an if statement's body or a loop's body or a standalone pair of braces with nothing in front of them at all.

> 💡 **What Is Block Scope?**
> 
> Block scope is a boundary created by a pair of curly braces where a variable declared with let or const inside those braces cannot be reached from outside them. It's a narrower boundary than function scope since a single function can contain many separate blocks.

---

## 2. let And const Respect Block Boundaries

A variable declared with let or const inside an if statement's braces disappears completely once you step outside those braces.

```javascript
if (true) {
    let message = "inside the block";
    console.log(message); // inside the block
}

// console.log(message); // ReferenceError, message never left the block
```

---

## 3. var Completely Ignores Block Boundaries

A variable declared with var inside the exact same if statement leaks straight past the block and becomes visible to the entire enclosing function instead.

![The core difference this whole topic is built around](../images/js-block-scope/1789281703000-173037091.png)

*This single difference is the biggest practical reason most modern code prefers let and const over var*

```javascript
if (true) {
    var message = "inside the block";
}

console.log(message); // inside the block, var leaked right past the braces
```

---

## 4. Block Scope Inside Loops

A for loop written with let creates a brand new independent variable for every single iteration while the same loop written with var shares one variable across the entire loop.

![Why let fixed a famous old JavaScript bug](../images/js-block-scope/1789281703620-698169773.png)

*Each iteration getting its own variable is exactly what closures captured inside a loop rely on*

```javascript
for (let i = 0; i < 3; i++) {
    setTimeout(function() {
        console.log(i);
    }, 0);
}
// prints 0 1 2, each callback captured its own iteration's i

for (var j = 0; j < 3; j++) {
    setTimeout(function() {
        console.log(j);
    }, 0);
}
// prints 3 3 3, every callback shares the exact same final j
```

> **This example will make much more sense after the closures module**
> 
> For now the key takeaway is simply that let creates a fresh binding per iteration while var does not and that's why the let version behaves the way most people would naturally expect.

---

## 5. A Standalone Block Works Too

Curly braces don't need an if statement or a loop in front of them at all. A bare block on its own still creates real block scope.

![A block scope doesn't need permission from a loop or a condition](../images/js-block-scope/1789281706971-722325224.png)

*This is handy when you want a few temporary variables to disappear right after you're done with them*

```javascript
{
    let temporary = "only exists in this block";
    console.log(temporary);
}
// console.log(temporary); // ReferenceError
```

---

## 6. Block Scope And Shadowing

A variable declared inside a block can reuse the same name as a variable in an outer scope and the inner one simply takes priority while that block is running which is a behavior called shadowing.

```javascript
let color = "blue";

if (true) {
    let color = "red";
    console.log(color); // red, the inner one shadows the outer one
}

console.log(color); // blue, completely unaffected outside the block
```

> 💡 **An Analogy For Block Scope**
> 
> Function scope is like an entire house while block scope is like an individual room inside that house. Closing the door of one room keeps whatever is happening inside it from spilling into the hallway even though the whole house is still one connected building.

---

## 7. Choosing Between let And const In A Block

Reach for const by default for any block scoped variable that never gets reassigned and switch to let only when the value genuinely needs to change later.

| Situation | Better Choice |
|---|---|
| A loop counter that increases each iteration | let since it needs to be reassigned |
| A value calculated once and never changed | const to signal it stays fixed |
| A temporary variable inside a standalone block | const unless there's a real reason to reassign it |

---

## 8. A Gotcha Inside switch Statements

A switch statement's entire body counts as a single block even though it contains multiple case labels so declaring the same let or const name in two different cases throws an error unless each case gets its own curly braces.

```javascript
function describe(value) {
    switch (value) {
        case 1: {
            let label = "one";
            console.log(label);
            break;
        }
        case 2: {
            let label = "two"; // fine, this case has its own block
            console.log(label);
            break;
        }
    }
}

describe(2); // two
```

---

## 9. Common Mistakes

- Expecting var to respect block boundaries the same way let and const do
- Writing a loop with var and being surprised every callback shares the exact same final value
- Forgetting that shadowing a variable name inside a block leaves the outer variable completely untouched
- Declaring everything with let out of habit instead of reaching for const when the value never changes

---

## 10. Key Takeaways

- A block is any section of code wrapped in curly braces
- let and const stay confined to the block they were declared in while var ignores that boundary entirely
- A for loop using let gives every iteration its own fresh variable while var shares one variable across all of them
- A standalone pair of curly braces creates real block scope with no loop or condition required
- Shadowing lets an inner block reuse an outer variable's name without affecting the outer one at all

