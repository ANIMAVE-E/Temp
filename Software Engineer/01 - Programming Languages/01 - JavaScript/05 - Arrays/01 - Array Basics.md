# Array Basics

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-array-basics

A single variable can hold one value but most real programs need to work with a whole collection of values at once such as a list of names or a set of scores.

That's exactly what an array is for and this topic covers how to create one and how positions inside it work and the handful of basic operations you'll reach for constantly.

![An array holds an ordered collection of values](../images/js-array-basics/1789283916001-252046087.png)

*Order matters here in a way it doesn't for a plain object*

---

## 1. What An Array Actually Is

An array is an ordered list of values where each value has a specific numbered position that never changes on its own.

> 💡 **What Is An Array?**
> 
> An array is a single variable that holds multiple values in a specific order and each value is accessible through a numbered position called an index. Unlike a plain object an array's order is meaningful and preserved.

---

## 2. Creating An Array

Square brackets with values separated by commas create an array literal which is the most common way an array gets built.

```javascript
let fruits = ["apple", "banana", "cherry"];
console.log(fruits); // [ 'apple', 'banana', 'cherry' ]
```

---

## 3. Arrays Can Hold Any Type

A single array can mix numbers and strings and objects and even other arrays together since JavaScript doesn't require every item to share the same type.

```javascript
let mixed = [42, "hello", true, { name: "Asha" }, [1, 2, 3]];
console.log(mixed.length); // 5
```

---

## 4. Accessing Items By Index

A specific item is reached using square brackets containing its index and indexing always starts counting from zero rather than one.

![Indexing starts at zero not one](../images/js-array-basics/1789283916811-801039120.png)

*This trips up a lot of people coming from everyday counting habits*

```javascript
let fruits = ["apple", "banana", "cherry"];

console.log(fruits[0]); // apple, the first item
console.log(fruits[1]); // banana
console.log(fruits[2]); // cherry, the last item
```

---

## 5. The length Property

Every array carries a length property reporting how many items it currently holds and that number updates automatically as items are added or removed.

![length always stays accurate on its own](../images/js-array-basics/1789283917483-263851381.png)

*There's no need to manually track how many items an array holds*

```javascript
let fruits = ["apple", "banana", "cherry"];
console.log(fruits.length); // 3

fruits.push("date");
console.log(fruits.length); // 4
```

> **The last index is always length minus one**
> 
> Since indexing starts at zero the final item in an array sits at fruits.length minus 1 rather than at fruits.length itself and that's a common source of off by one mistakes.

---

## 6. Changing An Item

Assigning a new value to an existing index replaces whatever was previously stored there.

```javascript
let fruits = ["apple", "banana", "cherry"];
fruits[1] = "blueberry";

console.log(fruits); // [ 'apple', 'blueberry', 'cherry' ]
```

---

## 7. Adding And Removing At Each End

push and pop work on the end of an array while unshift and shift do the same job at the beginning instead.

![Four methods covering both ends of an array](../images/js-array-basics/1789283918098-530231122.png)

*Each pair mirrors the other but targets the opposite side*

```javascript
let fruits = ["apple", "banana"];

fruits.push("cherry");   // adds to the end
console.log(fruits); // [ 'apple', 'banana', 'cherry' ]

fruits.pop();             // removes from the end
console.log(fruits); // [ 'apple', 'banana' ]

fruits.unshift("mango");  // adds to the beginning
console.log(fruits); // [ 'mango', 'apple', 'banana' ]

fruits.shift();            // removes from the beginning
console.log(fruits); // [ 'apple', 'banana' ]
```

---

## 8. Checking Whether A Value Is An Array

typeof reports an array as object which isn't specific enough so Array.isArray exists as the reliable way to check specifically for an array.

```javascript
let fruits = ["apple", "banana"];
console.log(typeof fruits);      // object, not specific enough
console.log(Array.isArray(fruits)); // true, the actual reliable check
```

---

## 9. Looping Over An Array

A for loop or a for...of loop both covered in an earlier topic walk through every item in an array in order.

```javascript
let fruits = ["apple", "banana", "cherry"];

for (const fruit of fruits) {
    console.log(fruit);
}
// apple banana cherry
```

> 💡 **An Analogy For Arrays**
> 
> An array is like a row of numbered lockers lined up in a hallway. Every locker has a fixed position in that row and knowing a locker's number lets you go straight to it instead of checking every locker along the way.

---

## 10. Common Mistakes

- Forgetting indexing starts at zero and reaching for the wrong item by one position
- Using typeof to check for an array when it only ever reports object
- Assuming an array must hold items of a single matching type
- Confusing push and unshift or pop and shift about which end of the array they actually affect

---

## 11. Key Takeaways

- An array is an ordered collection of values each reachable by a numbered index starting at zero
- The length property always reflects the current number of items automatically
- push and pop work on the end of an array while unshift and shift work on the beginning
- Array.isArray is the reliable way to check for an array since typeof only reports object
- An array can freely mix values of different types in the same collection

