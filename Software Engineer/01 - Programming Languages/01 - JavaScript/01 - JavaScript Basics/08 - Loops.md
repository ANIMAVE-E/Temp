# Loops

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-loops

Doing something once is easy. Doing it a hundred times without copying and pasting the same line a hundred times is what a loop is for.

This topic covers every kind of loop JavaScript offers and the two keywords that let you control one from the inside while it's still running.

![How a for loop actually runs step by step](../images/js-loops/1789280110800-887186887.png)

*Setup happens once and then the condition and body and increment keep cycling until the condition fails*

---

## 1. What A Loop Actually Is

A loop repeats a block of code either a set number of times or for as long as some condition stays true.

> 💡 **What Is An Iteration?**
> 
> An iteration is just one single pass through a loop's body. A loop that runs five times has gone through five iterations and each one is a single time the body actually executed.

---

## 2. The for Loop

A for loop packs setup and a condition and an update step into one line and that makes it the standard choice whenever you know roughly how many times you need to repeat something.

```javascript
for (let i = 0; i < 5; i++) {
    console.log(i);
}
// prints 0 1 2 3 4
```

---

## 3. The while Loop

A while loop checks its condition before every single pass and keeps going for as long as that condition stays true. It fits situations where you don't know the exact number of repetitions ahead of time.

```javascript
let count = 0;
while (count < 3) {
    console.log(count);
    count++;
}
// prints 0 1 2
```

---

## 4. The do while Loop

A do while loop runs its body once before checking the condition at all and that guarantees at least one pass no matter what.

```javascript
let count = 10;
do {
    console.log(count); // runs once even though the condition is already false
} while (count < 5);
```

![while checks first and do while runs first](../images/js-loops/1789280111727-999281661.png)

*The only real difference is whether the very first pass is guaranteed or not*

---

## 5. for...of For Iterating Over Values

for...of walks through an array or a string and hands you each individual value directly with no index tracking required.

```javascript
let fruits = ["apple", "banana", "cherry"];
for (const fruit of fruits) {
    console.log(fruit);
}
// prints apple banana cherry
```

---

## 6. for...in For Iterating Over Keys

for...in walks through an object and hands you each property name instead of a value which is exactly what you want when the keys themselves matter.

```javascript
let user = { name: "Asha", age: 28 };
for (const key in user) {
    console.log(key, user[key]);
}
// prints name Asha then age 28
```

![for...of versus for...in](../images/js-loops/1789280112483-172327660.png)

*One gives you values and the other gives you the names those values are stored under*

> **for...of is almost always what you want for an array**
> 
> for...in was originally built for objects and technically works on arrays too but it iterates keys as strings and can pick up unexpected extra properties. Reach for for...of on arrays and save for...in specifically for plain objects.

---

## 7. break And continue

break exits a loop immediately regardless of what the condition still says. continue skips straight to the next iteration without running the rest of the current one.

![break stops everything while continue only skips one round](../images/js-loops/1789280113081-647584374.png)

*Two very different levels of control over a running loop*

```javascript
for (let i = 0; i < 10; i++) {
    if (i === 5) break;
    console.log(i);
}
// prints 0 1 2 3 4, then stops entirely
```

```javascript
for (let i = 0; i < 5; i++) {
    if (i === 2) continue;
    console.log(i);
}
// prints 0 1 3 4, skips just 2
```

> 💡 **An Analogy For break And continue**
> 
> continue is like skipping just one aisle in a store because it doesn't have what you need today and then carrying on with the rest of your shopping list as usual. break is walking straight out of the store entirely and being done for the day regardless of what's left on the list.

---

## 8. Nested Loops

A loop can contain another loop inside it and that's useful for working through something like a grid where you need to visit every combination of row and column.

```javascript
for (let row = 1; row <= 2; row++) {
    for (let col = 1; col <= 2; col++) {
        console.log("Row " + row + " Col " + col);
    }
}
```

---

## 9. Avoiding An Infinite Loop

A loop whose condition never becomes false runs forever and can freeze or crash whatever is running it. This almost always happens by forgetting to update the variable the condition actually depends on.

```javascript
// let i = 0;
// while (i < 5) {
//     console.log(i); // i never changes, this would run forever
// }

let i = 0;
while (i < 5) {
    console.log(i);
    i++; // this line is what actually stops it
}
```

---

## 10. Putting It Together

A small script finding the first even number in a list shows for and break working together.

```javascript
let numbers = [3, 7, 8, 12, 5];
let firstEven = null;

for (const num of numbers) {
    if (num % 2 === 0) {
        firstEven = num;
        break;
    }
}

console.log(firstEven); // 8
```

---

## 11. Common Mistakes

- Forgetting to update the loop's counter and accidentally writing an infinite loop
- Using for...in on an array when for...of was the correct tool
- Confusing break with continue and skipping the wrong amount of the loop
- Reaching for do while when a plain while loop would have been clearer since the extra guaranteed pass wasn't actually needed
- Nesting loops several levels deep on a large dataset without considering how slow that gets

---

## 12. Key Takeaways

- A for loop packs setup and a condition and an update into one line and fits a known number of repetitions
- while checks its condition before every pass while do while guarantees at least one pass first
- for...of hands you values directly while for...in hands you an object's key names
- break exits a loop completely while continue only skips the current iteration
- An infinite loop almost always traces back to a condition that never becomes false
- Nested loops let you work through every combination of two or more collections at once

