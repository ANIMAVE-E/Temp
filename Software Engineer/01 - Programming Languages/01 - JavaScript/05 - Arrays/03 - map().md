# map()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-map

Transforming every item in an array used to mean writing a loop and creating an empty result array and pushing a transformed value into it one item at a time.

map collapses all of that into a single expressive line and this topic covers exactly how it works along with a few patterns you'll reach for constantly once it clicks.

![map transforms every item into something new](../images/js-map/1789284133323-918617688.png)

*The original array is never touched during this process*

---

## 1. What map Actually Does

map creates a brand new array by running a function on every item of an existing array and collecting whatever that function returns.

> 💡 **What Is map?**
> 
> map is an array method that takes a callback function and applies it to every item in an array and builds a new array out of the returned values. The original array is never modified and the new array always has the same length as the original.

---

## 2. A Basic Example

Doubling every number in an array shows the core idea in its simplest possible form.

```javascript
let numbers = [1, 2, 3, 4];
let doubled = numbers.map(function(n) {
    return n * 2;
});

console.log(doubled); // [ 2, 4, 6, 8 ]
console.log(numbers); // [ 1, 2, 3, 4 ], the original never changed
```

---

## 3. Writing It With An Arrow Function

Most everyday map calls use an arrow function instead since the callback is usually short enough to fit on one line.

```javascript
let numbers = [1, 2, 3, 4];
let doubled = numbers.map(n => n * 2);

console.log(doubled); // [ 2, 4, 6, 8 ]
```

---

## 4. The Callback Receives More Than Just The Item

map's callback actually receives the current item first followed by its index and the whole array though most calls only ever need that first parameter.

![The callback controls exactly what each item becomes](../images/js-map/1789284134261-254695669.png)

*Whatever value it returns replaces that position in the new array*

```javascript
let fruits = ["apple", "banana", "cherry"];
let labeled = fruits.map((fruit, index) => index + ": " + fruit);

console.log(labeled); // [ '0: apple', '1: banana', '2: cherry' ]
```

---

## 5. map Always Returns The Same Length

A map call always produces an array with exactly as many items as the original and it transforms each one without ever adding or removing anything.

![Transformation only never filtering](../images/js-map/1789284134977-207809880.png)

*The next topic on filter is the tool to reach for when items actually need to be removed*

```javascript
let numbers = [1, 2, 3, 4, 5];
let result = numbers.map(n => n * 10);

console.log(numbers.length); // 5
console.log(result.length);  // 5, always matches
```

> **map is the wrong tool for removing items**
> 
> Returning nothing meaningful for certain items inside a map callback doesn't remove them and it just leaves undefined or some placeholder value in their spot since map always keeps every position filled.

---

## 6. Transforming Objects Inside An Array

map works just as well on arrays of objects and is commonly used to pull out a single field or reshape each object into something new.

```javascript
let users = [
    { name: "Asha", age: 28 },
    { name: "Raj", age: 30 }
];

let names = users.map(user => user.name);
console.log(names); // [ 'Asha', 'Raj' ]
```

---

## 7. Chaining map With Other Array Methods

Because map returns a genuine array another array method can be called directly on its result to build up a readable sequence of transformations.

![One transformation feeding directly into the next](../images/js-map/1789284135610-435992254.png)

*This chaining pattern becomes even more powerful once filter joins the mix in the next topic*

```javascript
let numbers = [1, 2, 3, 4];
let result = numbers.map(n => n * 2).map(n => n + 1);

console.log(result); // [ 3, 5, 7, 9 ]
```

> 💡 **An Analogy For map**
> 
> map is like sending every item on an assembly line through the exact same machine one at a time. Each item comes out the other side transformed in the same consistent way while the total number of items on the line never changes.

---

## 8. Passing An Existing Function As The Callback

A named function reference works as map's callback just as well as an inline arrow function and this is especially handy when the transformation logic is reused elsewhere too.

```javascript
function double(n) {
    return n * 2;
}

let numbers = [1, 2, 3];
console.log(numbers.map(double)); // [ 2, 4, 6 ]
```

> **Watch out when passing built in functions this way**
> 
> numbers.map(Number) can misbehave because map also passes the current index as a second argument and Number happens to accept a second argument of its own with a different meaning which produces unexpected results for anything past the first item.

---

## 9. Common Mistakes

- Using map when the goal is actually to remove items instead of transform them
- Forgetting to return a value inside the callback and ending up with an array full of undefined
- Reaching for a manual loop out of habit when map would be shorter and clearer
- Assuming map changes the original array when it always returns a brand new one instead

---

## 10. Key Takeaways

- map builds a new array by running a callback on every item of an existing array
- The original array is never modified and the new array always matches its length
- The callback receives the current item along with its index and the full array
- map is meant for transforming values and not for removing or filtering them
- Because map returns a real array it chains naturally with other array methods

