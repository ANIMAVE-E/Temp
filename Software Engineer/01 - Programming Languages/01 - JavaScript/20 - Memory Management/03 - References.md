# References

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-references

The heap in the previous topic mentioned that a stack variable holds a reference pointing to the actual object data living in the heap.

This topic looks specifically at references themselves since understanding exactly how they work explains a huge amount of real behavior around objects arrays and function parameters.

![A reference is a pointer to where an object actually lives](../images/js-references/1789456726309-629503433.png)

*Understanding references explains a lot of real object behavior*

---

## 1. What A Reference Actually Is

A reference is a value that points to where an object's actual data lives in the heap rather than containing that data directly the way a primitive value does.

> 💡 **What Is A Reference?**
> 
> A reference is a value pointing to where an object's actual data lives in the heap. Assigning passing or copying a reference only copies that pointer itself and never the underlying object data which is exactly why multiple variables can end up pointing at the exact same object.

---

## 2. Multiple References To One Object

Several separate variables can each hold a reference pointing to the exact same heap object and modifying that object through any one of those references is visible through every other one too.

![Multiple variables can reference the exact same heap object](../images/js-references/1789456727068-410441265.png)

*A change through any one of them is visible through all of them*

```javascript
let original = { count: 0 };
let alias = original; // alias now references the exact same object as original
alias.count = 5;
console.log(original.count); // 5, since both variables point to the same heap object
```

---

## 3. Passing A Reference Into A Function

Passing an object into a function copies the reference itself rather than the object's actual data which means changes made to that object inside the function are visible outside it too.

![Passing an object copies its reference not its actual data](../images/js-references/1789456727619-798841836.png)

*This is exactly why a function can modify an object passed into it*

```javascript
function addItem(cart) {
    cart.items.push("book"); // modifies the exact same heap object the caller has too
}
let cart = { items: [] };
addItem(cart);
console.log(cart.items); // ["book"], since addItem modified the shared referenced object
```

---

## 4. Reassigning A Parameter Doesn't Affect The Caller

Reassigning a parameter to a brand new object entirely only changes what that local variable points to and has no effect on the original reference the caller still holds.

```javascript
function replaceCart(cart) {
    cart = { items: ["replaced"] }; // only changes this local parameter's own reference
}
let cart = { items: ["original"] };
replaceCart(cart);
console.log(cart.items); // ["original"], since the caller's reference was never actually changed
```

> **This Distinction Trips Up A Lot Of People**
> 
> Mutating a passed object's existing properties is visible outside the function but reassigning the parameter itself to a whole new object is not since reassignment only changes what that local variable happens to point to.

---

## 5. References And Garbage Collection

An object with zero remaining references pointing to it becomes eligible for the garbage collection process covered in the very next topic in this module.

![An object with no references left is eligible for garbage collection](../images/js-references/1789456728169-286603323.png)

*This connection sets up exactly what the next topic covers in depth*

```javascript
let temp = { data: "some value" };
temp = null; // the original object now has zero references pointing to it
console.log(temp);
```

> 💡 **An Analogy For References**
> 
> A reference is like a house address written on several different pieces of paper rather than the house itself copied several times. Renovating the house shows up no matter which piece of paper you're holding since they all point to that exact same house.

---

## 6. Comparing References With Equality

The strict equality operator on two objects checks whether both references point to the exact same underlying object rather than comparing their properties one by one.

```javascript
let a = { value: 1 };
let b = { value: 1 };
let c = a;
console.log(a === b); // false, two separate objects despite identical content
console.log(a === c); // true, both reference the exact same object
```

---

## 7. Arrays Are References Too

Everything covered about object references in this topic applies identically to arrays since an array is really just another kind of object living in the heap.

```javascript
function addToList(list) {
    list.push("new item");
}
let items = ["first"];
addToList(items);
console.log(items); // ["first", "new item"], since arrays are objects referenced the same way
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Reference | a pointer to an object's actual data living in the heap |
| Copying a reference | copies the pointer itself never the underlying object data |
| Passing to a function | copies the reference letting the function modify the same object |
| Reassigning a parameter | only changes what that local variable points to |

---

## 9. Common Mistakes

- Assuming passing an object to a function copies its actual data
- Confusing mutating a passed object with reassigning the parameter itself
- Forgetting multiple variables can reference the exact same underlying object
- Not connecting references back to how garbage collection actually decides what to reclaim

---

## 10. Key Takeaways

- A reference points to an object's actual data living in the heap
- Copying a reference copies the pointer rather than the underlying data
- Passing an object to a function lets that function modify the same shared object
- Reassigning a parameter to a new object doesn't affect the caller's own reference
- An object with zero remaining references becomes eligible for garbage collection

