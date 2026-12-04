# sort()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-sort

Every array method covered so far in this module has left the original array alone and quietly returned a new result instead. sort breaks that pattern entirely.

It rearranges the original array's items directly and on top of that its default behavior surprises almost everyone the first time they meet it. This topic covers both of those things carefully.

![sort actually changes the array it's called on](../images/js-sort/1789284723930-217585851.png)

*This makes it one of the few mutating methods covered in this entire module*

---

## 1. What sort Actually Does

sort rearranges the items of an array into a new order and changes the original array itself rather than returning a separate copy.

> 💡 **What Is sort?**
> 
> sort is an array method that reorders the items already inside an array and mutates that array directly instead of building a new one. Its exact ordering rules depend on whether you provide a compare function or leave it out.

---

## 2. Sorting Without A Compare Function

Called with no arguments sort converts every item into a string first and compares those strings alphabetically and that produces surprising results on numbers.

![The default behavior almost everyone gets wrong at least once](../images/js-sort/1789284724751-153348369.png)

*String comparison rarely matches what people expect from numeric sorting*

```javascript
let numbers = [10, 1, 21, 2];
numbers.sort();

console.log(numbers); // [ 1, 10, 2, 21 ], sorted as text not as numbers
```

---

## 3. Sorting Numbers Correctly

Passing a compare function tells sort exactly how to order any two items and for numbers that means subtracting one from the other.

```javascript
let numbers = [10, 1, 21, 2];
numbers.sort((a, b) => a - b);

console.log(numbers); // [ 1, 2, 10, 21 ], properly numeric this time
```

---

## 4. How The Compare Function's Return Value Works

The compare function receives two items at a time and its return value decides how they should be ordered relative to each other.

![Three possible outcomes drive the entire sort](../images/js-sort/1789284725355-233967086.png)

*Every comparison boils down to one of these three cases*

| Return Value | Meaning |
|---|---|
| Negative | The first item should come before the second |
| Positive | The first item should come after the second |
| Zero | Their relative order stays unchanged |

---

## 5. Sorting In Descending Order

Flipping the subtraction order in the compare function reverses the entire sort from ascending to descending.

```javascript
let numbers = [10, 1, 21, 2];
numbers.sort((a, b) => b - a);

console.log(numbers); // [ 21, 10, 2, 1 ], largest to smallest
```

---

## 6. Sorting Strings And Objects

Strings sort correctly with the default behavior alone while objects need a compare function that reaches into whichever property should drive the ordering.

```javascript
let users = [
    { name: "Raj", age: 30 },
    { name: "Asha", age: 25 }
];

users.sort((a, b) => a.age - b.age);
console.log(users); // Asha at 25 comes first, then Raj at 30
```

> **Comparing strings works differently than comparing numbers**
> 
> localeCompare is the safer way to compare two strings inside a sort's compare function since it handles things like accented characters and different languages more correctly than a plain subtraction ever could.

---

## 7. Avoiding Accidental Mutation

Since sort changes the original array spreading it into a brand new array first keeps the original order untouched while still producing a sorted result.

![A quick habit that prevents a whole class of bugs](../images/js-sort/1789284725935-779845817.png)

*This costs almost nothing and avoids surprising side effects elsewhere in a program*

```javascript
let original = [3, 1, 2];
let sorted = [...original].sort((a, b) => a - b);

console.log(sorted);   // [ 1, 2, 3 ]
console.log(original); // [ 3, 1, 2 ], completely untouched
```

> 💡 **An Analogy For sort**
> 
> Most array methods are like photocopying a stack of papers and rearranging only the copy while the original stack stays exactly as it was. sort is like reaching into the original stack itself and physically reordering those same pages in place.

---

## 8. Modern sort Is Stable

A stable sort keeps equal items in their original relative order rather than shuffling them arbitrarily and modern JavaScript guarantees exactly that behavior for sort.

```javascript
let items = [
    { name: "A", group: 1 },
    { name: "B", group: 2 },
    { name: "C", group: 1 }
];

items.sort((a, b) => a.group - b.group);
console.log(items); // A and C stay in their original order within group 1
```

---

## 9. Common Mistakes

- Sorting numbers without a compare function and getting alphabetical rather than numeric order
- Forgetting sort mutates the original array when a fresh copy was actually needed
- Writing a compare function that returns something other than a negative or positive number or zero
- Assuming sort always produces ascending order without checking what the compare function actually does

---

## 10. Key Takeaways

- sort mutates the original array directly rather than returning a separate new one
- Without a compare function sort converts items to strings and compares them alphabetically
- A compare function's negative or positive or zero return value decides the order between two items
- Spreading an array before sorting it keeps the original array's order untouched
- Comparing objects requires a compare function that reaches into the relevant property to sort by

