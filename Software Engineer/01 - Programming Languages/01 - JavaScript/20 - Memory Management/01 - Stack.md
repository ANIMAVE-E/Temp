# Stack

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-stack

The engine module just finished covering exactly how JavaScript code gets executed down to real machine instructions.

This module shifts to where a running program's actual data lives and the stack is the first of two major memory regions this module covers in detail.

![The stack stores simple fixed size values in an orderly way](../images/js-stack/1789456547286-546798292.png)

*This predictable structure is exactly what makes it fast to use*

---

## 1. What The Stack Actually Is

The stack is a region of memory that stores simple fixed size values in a strict last in first out order which makes adding and removing values from it extremely fast.

> 💡 **What Is The Stack?**
> 
> The stack is a region of memory storing simple fixed size values in a strict last in first out order. It holds things like numbers booleans and references to objects living elsewhere and its predictable structure is exactly what makes reading and writing to it so fast.

---

## 2. How This Relates To The Call Stack

The call stack covered back in the event loop module tracks which function calls are currently active and the memory stack this topic covers is where those same function calls store their own local variables.

![The call stack and the memory stack are closely related](../images/js-stack/1789456548587-314575113.png)

*Local variables inside each active function call live on this same stack*

```javascript
function calculate(a, b) {
    let sum = a + b; // sum lives on the stack for as long as calculate is running
    return sum;
}
console.log(calculate(2, 3));
```

---

## 3. What Actually Lives On The Stack

Simple fixed size values like numbers and booleans live directly on the stack and even an object or array's own reference lives there too even though the actual object data lives somewhere else entirely.

![Numbers booleans and object references all live on the stack](../images/js-stack/1789456549185-253115965.png)

*The actual object data itself lives in the heap covered in the next topic*

```javascript
let age = 30;          // the number itself lives directly on the stack
let isActive = true;   // the boolean itself lives directly on the stack
let user = { name: "Maya" }; // only the reference to this object lives on the stack
console.log(age, isActive, user.name);
```

---

## 4. The Stack Has Limited Size

Unlike the heap covered in the next topic the stack has a relatively small fixed size which is exactly why deep unbounded recursion eventually runs out of room entirely.

![Deep unbounded recursion keeps adding new stack frames](../images/js-stack/1789456549752-671526043.png)

*The stack eventually runs out of available space entirely*

```javascript
function recurseForever() {
    return recurseForever();
}
try {
    recurseForever();
} catch (err) {
    console.log(err.name); // RangeError since the stack ran out of space
}
```

> **This Connects Back To The Call Stack Module**
> 
> A RangeError from infinite recursion is exactly the stack overflow already covered back in the call stack topic since running out of stack space and exhausting the call stack are really the same underlying limit.

---

## 5. Why The Stack Is So Fast

Since every value on the stack has a known fixed size the engine can add and remove values just by moving a single pointer rather than needing to search for available space the way the heap requires.

```javascript
function fastLocalWork() {
    let x = 1;
    let y = 2;
    let z = x + y; // all three of these are cheap fixed size stack operations
    return z;
}
console.log(fastLocalWork());
```

> 💡 **An Analogy For The Stack**
> 
> The stack is like a stack of trays at a cafeteria where you can only ever add or remove the very top tray. That strict ordering is exactly what makes managing the stack so quick compared to searching through a disorganized pile.

---

## 6. Each Function Call Gets Its Own Stack Space

Every active function call has its own dedicated region on the stack for its local variables which is exactly why one function's local variables never interfere with another function's own separate variables.

```javascript
function first() {
    let value = "first's own value";
    second();
    console.log(value); // unaffected by anything second does with its own variables
}
function second() {
    let value = "second's own value";
    console.log(value);
}
first();
```

---

## 7. Primitive Values Are Copied Not Shared

Because a primitive value lives directly on the stack assigning it to another variable copies that value rather than sharing a reference to the exact same underlying data.

```javascript
let a = 5;
let b = a; // copies the value 5 rather than sharing anything
b = 10;
console.log(a, b); // 5 10, since a was never actually affected by changing b
```

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Ordering | strict last in first out |
| Stores | fixed size values and references to objects living in the heap |
| Size | relatively small and fixed leading to a possible overflow |
| Speed | very fast since adding and removing just moves a single pointer |

---

## 9. Common Mistakes

- Assuming an entire object lives directly on the stack rather than just its reference
- Forgetting a RangeError from deep recursion is exactly a stack overflow
- Confusing the memory stack covered here with the call stack tracking function calls
- Expecting the stack to have unlimited space the way the heap effectively does

---

## 10. Key Takeaways

- The stack stores simple fixed size values in a strict last in first out order
- Numbers booleans and object references all live directly on the stack
- The actual data an object reference points to lives elsewhere in the heap
- The stack has a relatively small fixed size which can lead to a stack overflow
- Its predictable structure is exactly what makes the stack so fast to use

