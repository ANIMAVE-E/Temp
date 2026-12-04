# Heap

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-heap

The stack in the previous topic stores simple fixed size values in a strict predictable order.

The heap is the second major memory region and it's where the actual data behind every object and array a program creates genuinely lives.

![The heap is a much larger less structured memory region](../images/js-heap/1789456638705-810722670.png)

*This is exactly where object and array data actually lives*

---

## 1. What The Heap Actually Is

The heap is a large region of memory used for storing objects arrays and other data whose size can grow or isn't known ahead of time.

> 💡 **What Is The Heap?**
> 
> The heap is a large unstructured region of memory used for storing objects arrays and functions whose data can grow dynamically and isn't a fixed known size. Unlike the stack it isn't ordered strictly which lets it hold much more data but makes finding available space slower.

---

## 2. Stack Versus Heap

The stack and the heap serve genuinely different purposes since the stack handles small fixed size values quickly while the heap handles larger dynamically sized data at some cost to speed.

![The stack and heap are two genuinely different memory regions](../images/js-heap/1789456639553-779654065.png)

*Each one is optimized for a different kind of data entirely*

| Aspect | Stack | Heap |
|---|---|---|
| Stores | fixed size values and references | objects arrays and functions |
| Ordering | strict last in first out | no strict ordering at all |
| Speed | very fast | slower since space must be found and tracked |

---

## 3. What Actually Lives In The Heap

Objects arrays and functions all live in the heap since their size can vary and isn't known ahead of time the way a simple number or boolean's size always is.

![Objects arrays and functions all live in the heap](../images/js-heap/1789456640168-57366613.png)

*None of these have the fixed known size the stack actually requires*

```javascript
let user = { name: "Maya", age: 30 }; // this object's actual data lives in the heap
let numbers = [1, 2, 3, 4, 5];         // this array's actual data lives in the heap too
console.log(user.name, numbers.length);
```

---

## 4. The Stack Holds A Reference Into The Heap

A variable pointing to an object doesn't actually hold that object's data directly since the variable itself lives on the stack holding only a reference pointing to where the real data sits in the heap.

![A stack variable holds a reference pointing into the heap](../images/js-heap/1789456641022-324945641.png)

*The actual object data itself sits at that specific heap location*

```javascript
let userA = { name: "Maya" };
let userB = userA; // copies the reference not the actual object data
userB.name = "Alex";
console.log(userA.name); // Alex, since userA and userB both reference the exact same heap object
```

> **This Is Why Objects Behave Differently From Primitives**
> 
> Since two variables can hold a reference to the exact same heap object modifying one through that reference is visible through the other too which is exactly the opposite of how the stack's copied primitive values behave.

---

## 5. Why The Heap Is Slower Than The Stack

Finding available space for a new object and tracking exactly how much memory it actually needs takes real work which is exactly why heap allocation costs more than the simple pointer movement the stack relies on.

```javascript
function createManyObjects(count) {
    let objects = [];
    for (let i = 0; i < count; i++) {
        objects.push({ id: i }); // each of these allocations happens in the heap
    }
    return objects.length;
}
console.log(createManyObjects(1000));
```

> 💡 **An Analogy For The Heap**
> 
> The heap is like a large open storage warehouse where items of any size can be placed anywhere there's room rather than a strict single file line. Finding a specific spot takes more effort but the warehouse itself can hold far more overall.

---

## 6. Comparing Two Objects For Equality

Two variables referencing two separate heap objects with identical content still aren't considered equal since equality comparison checks whether both references actually point to the exact same object in memory.

```javascript
let objA = { name: "Maya" };
let objB = { name: "Maya" };
console.log(objA === objB); // false since these are two separate heap objects
console.log(objA === objA); // true since this compares a reference to itself
```

---

## 7. Nested Objects Still Live In The Heap

An object containing another object nested inside it still stores everything in the heap and the outer object's reference to the inner one works exactly the same way a stack variable's reference into the heap does.

```javascript
let user = {
    name: "Maya",
    address: { city: "Springfield" }, // this nested object also lives in the heap
};
console.log(user.address.city);
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Heap | a large unstructured region storing objects arrays and functions |
| Reference | what a stack variable actually holds pointing into the heap |
| Size | much larger than the stack and can grow as needed |
| Speed | slower than the stack due to the work of finding available space |

---

## 9. Common Mistakes

- Assuming copying an object variable copies its actual heap data rather than just the reference
- Forgetting two variables can reference the exact same object in the heap
- Confusing the heap's larger size with it also being faster than the stack
- Not connecting reference copying back to how objects behave differently from primitives

---

## 10. Key Takeaways

- The heap is a large unstructured region storing objects arrays and functions
- A stack variable holds only a reference pointing into the heap rather than the actual data
- Copying an object variable copies its reference rather than its underlying data
- Two variables can reference the exact same object living in the heap
- The heap is slower than the stack since finding available space takes real work

