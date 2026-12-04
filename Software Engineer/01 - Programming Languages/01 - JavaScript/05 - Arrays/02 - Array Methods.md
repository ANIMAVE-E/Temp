# Array Methods

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-array-methods

Arrays come loaded with built in methods covering everything from searching to copying to reshaping and that goes well beyond the handful of basics covered in the previous topic.

Some of the most important ones like map and filter and reduce get their own dedicated topics later in this module so this one focuses on the equally useful methods that don't need that much extra room.

![Two broad categories every array method falls into](../images/js-array-methods/1789284012122-72325756.png)

*Knowing which category a method belongs to prevents a lot of accidental bugs*

---

## 1. Mutating Versus Non Mutating Methods

A mutating method changes the original array directly while a non mutating method leaves the original untouched and returns a brand new array instead.

> 💡 **What Does Mutating Mean?**
> 
> Mutating means changing something in place rather than creating a fresh copy. A mutating array method reaches into the original array and modifies it directly while a non mutating one always produces a separate new array and leaves the original exactly as it was.

---

## 2. slice Copies A Portion

slice returns a new array containing a chosen range of items without touching the original array at all.

![slice copies while splice cuts](../images/js-array-methods/1789284013000-909614855.png)

*These two similarly named methods behave in almost opposite ways*

```javascript
let numbers = [1, 2, 3, 4, 5];
let middle = numbers.slice(1, 3);

console.log(middle);  // [ 2, 3 ]
console.log(numbers); // [ 1, 2, 3, 4, 5 ], completely untouched
```

---

## 3. splice Changes The Original

splice removes or inserts items directly inside the original array and returns whatever items were removed in the process.

```javascript
let numbers = [1, 2, 3, 4, 5];
let removed = numbers.splice(1, 2);

console.log(removed); // [ 2, 3 ], the removed items
console.log(numbers); // [ 1, 4, 5 ], the original was actually changed
```

> **slice and splice sound alike but behave very differently**
> 
> slice is safe to call without worrying about side effects while splice deliberately modifies the array it's called on so mixing the two up is a common and easy mistake to make.

---

## 4. indexOf And includes For Searching

indexOf returns the position of a value or negative one if it isn't found while includes simply returns true or false for whether that value exists at all.

![Two searching methods answering slightly different questions](../images/js-array-methods/1789284013596-997338297.png)

*Choose whichever one matches what you actually need to know*

```javascript
let fruits = ["apple", "banana", "cherry"];

console.log(fruits.indexOf("banana"));  // 1
console.log(fruits.indexOf("mango"));   // -1, not found
console.log(fruits.includes("banana")); // true
console.log(fruits.includes("mango"));  // false
```

---

## 5. join Turns An Array Into A String

join combines every item in an array into a single string separated by whatever character you choose to pass in.

![join and concat both combine things but in different directions](../images/js-array-methods/1789284014180-473822049.png)

*One produces a string while the other produces a bigger array*

```javascript
let fruits = ["apple", "banana", "cherry"];
console.log(fruits.join(", ")); // apple, banana, cherry
console.log(fruits.join(" - ")); // apple - banana - cherry
```

---

## 6. concat Combines Arrays

concat merges two or more arrays together into a brand new array without changing any of the original ones.

```javascript
let first = [1, 2];
let second = [3, 4];
let combined = first.concat(second);

console.log(combined); // [ 1, 2, 3, 4 ]
console.log(first);    // [ 1, 2 ], untouched
```

---

## 7. reverse Flips The Order

reverse flips an array's order in place and that makes it a mutating method worth using carefully.

```javascript
let numbers = [1, 2, 3];
numbers.reverse();

console.log(numbers); // [ 3, 2, 1 ], the original array was changed
```

---

## 8. A Quick Reference Table

| Method | Mutates The Original? |
|---|---|
| slice | No |
| splice | Yes |
| indexOf and includes | No since they only read |
| join and concat | No |
| reverse | Yes |

> 💡 **An Analogy For Mutating Methods**
> 
> A non mutating method is like photocopying a document and marking up only the copy while the original stays untouched in the drawer. A mutating method is like writing directly on the original page in permanent marker and changing it for good with no copy left behind.

---

## 9. Common Mistakes

- Confusing slice and splice and accidentally mutating an array that was meant to stay untouched
- Forgetting reverse changes the original array rather than returning a new reversed one
- Using indexOf when a plain true or false from includes would communicate the intent more clearly
- Assuming concat mutates either of the arrays it combines when it actually leaves both alone

---

## 10. Key Takeaways

- A mutating method changes the original array while a non mutating one returns a new one and leaves the original alone
- slice copies a portion of an array while splice cuts into the original directly
- indexOf finds a position while includes simply answers whether a value exists at all
- join turns an array into a string while concat combines arrays into a bigger array
- reverse flips an array's order in place and counts as a mutating method

