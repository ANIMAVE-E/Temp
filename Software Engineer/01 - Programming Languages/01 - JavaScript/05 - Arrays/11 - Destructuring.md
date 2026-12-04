# Destructuring

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-destructuring-m5

Destructuring was introduced back in the objects module as a general syntax for unpacking values but arrays specifically unlock a handful of practical tricks worth calling out on their own.

This topic builds directly on that earlier foundation and walks through the array specific patterns that show up constantly once you're working with real data.

![Building on the earlier destructuring topic](../images/js-destructuring-m5/1789284927392-596864543.png)

*Everything here assumes you already know the basic syntax from that earlier topic*

---

## 1. A Quick Recap

Array destructuring pulls values out of an array by position using square brackets on the left side of an assignment.

> 💡 **What Makes Array Destructuring Different From Object Destructuring?**
> 
> Array destructuring matches by position rather than by name so the order of the variables in the pattern matters just as much as the order of the values in the array. Object destructuring cares about matching key names instead and completely ignores order.

```javascript
let colors = ["red", "green", "blue"];
let [first, second, third] = colors;

console.log(first, second, third); // red green blue
```

---

## 2. Swapping Two Variables In One Line

Swapping the values held by two variables used to require a temporary third variable but array destructuring does it directly in a single readable line.

![A genuinely useful shortcut](../images/js-destructuring-m5/1789284928235-966772966.png)

*This pattern shows up constantly in sorting algorithms and similar logic*

```javascript
let a = 1;
let b = 2;

[a, b] = [b, a];

console.log(a, b); // 2 1
```

---

## 3. Destructuring A Function's Array Return Value

A function that returns an array of related values can have its result unpacked directly at the call site instead of stored as one combined array first.

![Skipping an extra step entirely](../images/js-destructuring-m5/1789284928886-444703712.png)

*The individual values are ready to use immediately after the call*

```javascript
function getMinMax(numbers) {
    return [Math.min(...numbers), Math.max(...numbers)];
}

let [min, max] = getMinMax([4, 9, 2, 7]);
console.log(min, max); // 2 9
```

---

## 4. Destructuring Inside A for...of Loop

Destructuring works directly inside a for...of loop's variable declaration and that's especially handy for an array made up of smaller paired arrays.

![Unpacking each pair right where it's used](../images/js-destructuring-m5/1789284929467-578942546.png)

*This avoids a separate line inside the loop body just to pull the pieces apart*

```javascript
let coordinates = [[0, 0], [1, 5], [3, 8]];

for (const [x, y] of coordinates) {
    console.log("x: " + x + " y: " + y);
}
// x: 0 y: 0
// x: 1 y: 5
// x: 3 y: 8
```

---

## 5. Destructuring Entries From An Object

Object.entries returns an array of key value pairs and destructuring unpacks each pair cleanly while looping over it.

```javascript
let scores = { math: 90, science: 85 };

for (const [subject, score] of Object.entries(scores)) {
    console.log(subject + ": " + score);
}
// math: 90
// science: 85
```

> **This is one of the most common uses of array destructuring in real code**
> 
> Combining Object.entries with a destructured for...of loop is a common and clean way to iterate over both keys and values of an object at the same time.

---

## 6. Skipping And Defaults Still Apply Here

Everything about skipping positions with an empty comma and supplying default values still works exactly the same way inside these more advanced array destructuring patterns.

```javascript
let [, second, , fourth = "fallback"] = ["a", "b", "c"];
console.log(second); // b
console.log(fourth); // fallback, position 3 didn't exist so the default kicked in
```

---

## 7. An Analogy For These Patterns

> 💡 **An Analogy For Array Destructuring In Practice**
> 
> Basic destructuring is like learning to unpack a single suitcase. These patterns are like learning to unpack several suitcases at once during a loop or swap the contents of two bags without needing a spare bag lying around first.

---

## 8. Combining Array And Object Destructuring

Array and object destructuring can nest inside each other freely and pull apart an array of objects or an object containing arrays in one single statement.

```javascript
let users = [
    { name: "Asha", scores: [90, 85] },
    { name: "Raj", scores: [70, 75] }
];

let [{ name: firstName, scores: [firstScore] }] = users;
console.log(firstName); // Asha
console.log(firstScore); // 90
```

---

## 9. Common Mistakes

- Forgetting array destructuring matches by position and mixing up the order of variables
- Overcomplicating a simple swap by still reaching for a temporary variable out of habit
- Destructuring a function's return value without checking that the function actually returns an array
- Skipping the parentheses required when swapping already declared variables with array destructuring outside a declaration

---

## 10. Key Takeaways

- Array destructuring matches values by position rather than by name
- Two variables can be swapped in a single line using array destructuring with no temporary variable needed
- A function's array return value can be destructured directly at the call site
- Destructuring works naturally inside a for...of loop and is especially useful for arrays of pairs
- Object.entries paired with destructuring is a clean way to loop over both keys and values together

