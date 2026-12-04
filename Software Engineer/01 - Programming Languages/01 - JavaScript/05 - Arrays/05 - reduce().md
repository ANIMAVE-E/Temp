# reduce()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-reduce

map transforms every item and filter keeps only some of them but neither one is built for collapsing an entire array down into one single combined value like a total or a summary.

reduce is the method built specifically for that job and it's usually considered the trickiest of the three to fully understand so this topic takes it slowly with several worked examples.

![reduce collapses an array into one single value](../images/js-reduce/1789284324680-505791062.png)

*That single value can be a number or a string or even a brand new object*

---

## 1. What reduce Actually Does

reduce walks through an array item by item and combines each one into a single running result that gets returned once every item has been processed.

> 💡 **What Is reduce?**
> 
> reduce is an array method that runs a callback once for every item and carries forward an accumulated result called the accumulator from one call to the next. By the time it reaches the end of the array that accumulator becomes the single final value reduce returns.

---

## 2. A Basic Example: Summing Numbers

Adding up every number in an array is the classic first example for understanding how reduce actually works.

```javascript
let numbers = [1, 2, 3, 4];
let total = numbers.reduce(function(accumulator, current) {
    return accumulator + current;
}, 0);

console.log(total); // 10
```

---

## 3. Understanding The Accumulator

The accumulator is the value carried from one call of the callback into the next and whatever the callback returns becomes the accumulator for the following item.

![The accumulator is what actually gets built up](../images/js-reduce/1789284325567-360774040.png)

*Each call takes the running result and folds in one more item*

```javascript
let numbers = [1, 2, 3];
numbers.reduce(function(accumulator, current) {
    console.log("accumulator:", accumulator, "current:", current);
    return accumulator + current;
}, 0);
// accumulator: 0 current: 1
// accumulator: 1 current: 2
// accumulator: 3 current: 3
```

---

## 4. The Initial Value

Passing an initial value as reduce's second argument sets what the accumulator starts as before the first item is even processed.

![Providing a starting point matters](../images/js-reduce/1789284326163-688580087.png)

*Leaving out the initial value changes where reduce actually begins*

> **Skipping the initial value uses the first item instead**
> 
> Without a second argument reduce uses the array's very first item as the starting accumulator and begins its actual work from the second item onward and that can produce surprising results on an empty array since there'd be nothing to start with at all.

---

## 5. Writing It With An Arrow Function

The exact same summing example reads noticeably shorter written with an arrow function instead.

```javascript
let numbers = [1, 2, 3, 4];
let total = numbers.reduce((acc, current) => acc + current, 0);

console.log(total); // 10
```

---

## 6. Building An Object With reduce

reduce isn't limited to producing a number since it can build up an entirely different kind of result such as an object counting how many times each value appears.

![reduce can build almost anything](../images/js-reduce/1789284326797-352923836.png)

*The accumulator's shape is entirely up to whatever you decide to return from the callback*

```javascript
let fruits = ["apple", "banana", "apple", "cherry", "banana", "apple"];
let counts = fruits.reduce((acc, fruit) => {
    acc[fruit] = (acc[fruit] || 0) + 1;
    return acc;
}, {});

console.log(counts); // { apple: 3, banana: 2, cherry: 1 }
```

---

## 7. Finding The Maximum Value

reduce can just as easily track something like the largest number seen so far instead of a running total.

```javascript
let numbers = [4, 9, 2, 7, 5];
let max = numbers.reduce((acc, current) => current > acc ? current : acc);

console.log(max); // 9
```

---

## 8. reduce Can Replace map And filter

Because reduce is so flexible it can technically reproduce what map and filter do though reaching for the simpler dedicated method is almost always clearer for a reader.

```javascript
let numbers = [1, 2, 3, 4];

let doubled = numbers.reduce((acc, n) => {
    acc.push(n * 2);
    return acc;
}, []);

console.log(doubled); // [ 2, 4, 6, 8 ], same result map would give more clearly
```

> 💡 **An Analogy For reduce**
> 
> reduce is like rolling a snowball down a hill and picking up a little more snow at every point along the way. By the time it reaches the bottom what started as a handful of items has folded together into one single combined result.

---

## 9. Common Mistakes

- Forgetting to return the accumulator from inside the callback and breaking the chain of accumulation
- Skipping the initial value on an array that might be empty and triggering an error
- Using reduce for a simple transformation or filter when the dedicated method would read more clearly
- Confusing the order of the accumulator and current item parameters in the callback

---

## 10. Key Takeaways

- reduce collapses an array down into one single accumulated value
- The accumulator carries the running result from each call of the callback into the next
- An initial value sets where the accumulator starts and is usually safer to always provide
- reduce can build far more than just numbers and that includes objects and arrays and strings
- reduce technically can replace map and filter but the dedicated methods are usually clearer to read

