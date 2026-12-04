# filter()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-filter

map transforms every item in an array but it can never remove one. Plenty of everyday tasks need exactly the opposite: keeping only the items that meet some condition.

filter is built specifically for that and this topic covers how it decides what to keep along with how naturally it pairs with map once both are in your toolkit.

![filter keeps only what passes a test](../images/js-filter/1789284226380-819331557.png)

*Everything else simply doesn't make it into the new array*

---

## 1. What filter Actually Does

filter builds a new array containing only the items from an existing array for which a given function returns true.

> 💡 **What Is filter?**
> 
> filter is an array method that tests every item against a callback function and keeps only the items where that callback returns a truthy value. The original array is never modified and the result can hold anywhere from zero items up to every single one.

---

## 2. A Basic Example

Keeping only the even numbers from a list shows the core idea clearly.

```javascript
let numbers = [1, 2, 3, 4, 5, 6];
let evens = numbers.filter(function(n) {
    return n % 2 === 0;
});

console.log(evens);   // [ 2, 4, 6 ]
console.log(numbers); // [ 1, 2, 3, 4, 5, 6 ], the original untouched
```

---

## 3. Writing It With An Arrow Function

Just like map filter callbacks are usually short enough to write as a compact arrow function instead.

```javascript
let numbers = [1, 2, 3, 4, 5, 6];
let evens = numbers.filter(n => n % 2 === 0);

console.log(evens); // [ 2, 4, 6 ]
```

---

## 4. True Keeps It And False Drops It

Whatever the callback returns for a given item decides that item's fate entirely with a truthy result keeping it and a falsy result discarding it.

![A simple binary decision repeated for every item](../images/js-filter/1789284227229-655806375.png)

*There's no in between outcome for any single item*

```javascript
let words = ["apple", "kiwi", "banana", "fig"];
let longWords = words.filter(word => word.length > 4);

console.log(longWords); // [ 'apple', 'banana' ]
```

---

## 5. The Result Can Be Any Length

Unlike map filter's output length depends entirely on how many items actually pass the test and can range anywhere from zero up to the full original length.

![Length is no longer guaranteed](../images/js-filter/1789284227796-690346214.png)

*This is the single biggest structural difference between filter and map*

```javascript
let numbers = [1, 3, 5];
let evens = numbers.filter(n => n % 2 === 0);

console.log(evens); // [ ], every item failed the test
```

> **An empty result is not an error**
> 
> filter returning an empty array simply means nothing matched the condition and that's a completely normal and expected outcome rather than something to guard against.

---

## 6. Filtering Arrays Of Objects

filter works just as naturally on objects and is commonly used to keep only the records matching some specific property value.

```javascript
let users = [
    { name: "Asha", active: true },
    { name: "Raj", active: false },
    { name: "Priya", active: true }
];

let activeUsers = users.filter(user => user.active);
console.log(activeUsers); // Asha and Priya, Raj was dropped
```

---

## 7. Combining filter With map

Chaining filter before map is a common and very readable pattern that keeps only what's needed before transforming exactly that subset.

![Filter first then transform what remains](../images/js-filter/1789284228363-533144191.png)

*This chaining reads almost like a plain English sentence once you get used to it*

```javascript
let numbers = [1, 2, 3, 4, 5, 6];
let result = numbers.filter(n => n % 2 === 0).map(n => n * 10);

console.log(result); // [ 20, 40, 60 ]
```

> 💡 **An Analogy For filter**
> 
> filter is like sorting a basket of mixed fruit and only keeping the ripe ones while setting the rest aside untouched. The basket you end up with might have fewer pieces or even none at all depending entirely on how many actually met the standard.

---

## 8. The Callback Receives Index And Array Too

Just like map's callback filter's callback also receives the current index and the full array as extra parameters beyond the item itself which is useful for tests that depend on position.

```javascript
let numbers = [10, 20, 30, 40];
let everyOther = numbers.filter((n, index) => index % 2 === 0);

console.log(everyOther); // [ 10, 30 ], only even indexes survived
```

---

## 9. Common Mistakes

- Forgetting the callback needs to return a boolean rather than some other unrelated value
- Expecting filter to transform items when its only job is deciding which ones to keep
- Assuming the original array changes when filter always returns a completely separate new array
- Treating an empty result from filter as a bug rather than a valid outcome meaning nothing matched

---

## 10. Key Takeaways

- filter builds a new array containing only the items where the callback returns true
- The original array is never modified by filter
- filter's result can be any length from zero items up to the full original length
- filter and map chain together naturally by first narrowing down and then transforming
- An empty array from filter is a normal outcome and not an error

