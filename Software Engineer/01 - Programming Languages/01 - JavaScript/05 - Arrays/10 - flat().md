# flat()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-flat

Arrays can hold other arrays inside them and that nesting can go as many levels deep as you like and it occasionally becomes more structure than a piece of code actually wants to deal with.

flat exists specifically to collapse that nesting back down and this topic covers how deep it reaches along with its close relative flatMap.

![flat pulls nested arrays up into one level](../images/js-flat/1789284826239-977123873.png)

*The nested structure disappears and everything ends up sitting side by side*

---

## 1. What flat Actually Does

flat creates a new array with all the items from any nested sub arrays pulled up and merged into the outer array.

> 💡 **What Is flat?**
> 
> flat is an array method that flattens nested arrays into a single level array up to a chosen depth. Calling it with no argument flattens exactly one level and it never modifies the original array.

---

## 2. A Basic Example

An array containing a couple of nested arrays shows the default one level flattening clearly.

```javascript
let nested = [1, [2, 3], 4, [5, 6]];
let flattened = nested.flat();

console.log(flattened); // [ 1, 2, 3, 4, 5, 6 ]
```

---

## 3. Controlling How Deep flat Goes

Passing a number to flat controls exactly how many levels of nesting get collapsed instead of only the default single level.

![Depth is a choice not a fixed rule](../images/js-flat/1789284827052-157741007.png)

*One level is only the default and not the only option available*

```javascript
let deeplyNested = [1, [2, [3, [4, 5]]]];

console.log(deeplyNested.flat());  // [ 1, 2, [ 3, [ 4, 5 ] ] ], only one level
console.log(deeplyNested.flat(2)); // [ 1, 2, 3, [ 4, 5 ] ], two levels
console.log(deeplyNested.flat(3)); // [ 1, 2, 3, 4, 5 ], three levels reaches the bottom
```

---

## 4. Flattening Every Level With Infinity

Passing Infinity as the depth flattens an array completely no matter how many levels of nesting it actually contains.

![A safe choice when nesting depth isn't predictable](../images/js-flat/1789284827722-783952845.png)

*This avoids guessing a specific number that might not go deep enough*

```javascript
let unpredictable = [1, [2, [3, [4, [5, [6]]]]]];
console.log(unpredictable.flat(Infinity)); // [ 1, 2, 3, 4, 5, 6 ]
```

---

## 5. flat Removes Empty Slots Too

As a side effect flat also removes empty slots left behind in a sparse array and cleans those up along with the nesting.

```javascript
let sparse = [1, , 3, , 5];
console.log(sparse.flat()); // [ 1, 3, 5 ], the empty slots are gone
```

> **This is a lesser known but genuinely useful side benefit**
> 
> Cleaning up empty slots isn't flat's primary job but it happens automatically and can save an extra filtering step in code that already deals with sparse arrays.

---

## 6. flatMap Combines map And flat In One Step

flatMap runs a map style transformation on every item and then flattens the result by exactly one level and combines both steps into a single method call.

![Two operations fused into one convenient method](../images/js-flat/1789284828336-958853016.png)

*This is more efficient than calling map followed by a separate flat call*

```javascript
let sentences = ["hello world", "goodbye now"];
let words = sentences.flatMap(sentence => sentence.split(" "));

console.log(words); // [ 'hello', 'world', 'goodbye', 'now' ]
```

---

## 7. flatMap Versus map Followed By flat

Writing map followed by a separate flat call produces the exact same result as flatMap but does so in two passes over the array instead of one.

```javascript
let sentences = ["hello world", "goodbye now"];

let a = sentences.map(s => s.split(" ")).flat();
let b = sentences.flatMap(s => s.split(" "));

console.log(a); // [ 'hello', 'world', 'goodbye', 'now' ]
console.log(b); // [ 'hello', 'world', 'goodbye', 'now' ], identical result
```

> 💡 **An Analogy For flat**
> 
> A nested array is like boxes stacked inside other boxes. flat is like unpacking those inner boxes and laying everything out flat on a table while choosing exactly how many layers of boxes to open before stopping.

---

## 8. Calling flat On An Already Flat Array

Calling flat on an array that isn't nested at all simply returns a shallow copy with nothing changed since there's no nesting for it to collapse.

```javascript
let plain = [1, 2, 3];
let copy = plain.flat();

console.log(copy);   // [ 1, 2, 3 ]
console.log(plain === copy); // false, a genuinely new array was still returned
```

---

## 9. Common Mistakes

- Assuming flat with no argument flattens every level instead of just the first one
- Reaching for map followed by flat when flatMap would do the same job in a single pass
- Guessing a fixed depth number when the nesting could actually go deeper than expected
- Forgetting flat returns a new array rather than modifying the original one

---

## 10. Key Takeaways

- flat collapses nested arrays into a single level array up to a chosen depth
- With no argument flat only flattens exactly one level
- flat(Infinity) flattens an array completely regardless of how deeply it's nested
- flat also removes empty slots left behind in a sparse array as a side effect
- flatMap combines a map transformation with a one level flatten in a single efficient pass

