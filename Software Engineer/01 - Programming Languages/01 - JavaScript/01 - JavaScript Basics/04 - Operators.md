# Operators

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-operators

An operator is a symbol that does something with one or more values such as adding two numbers or checking whether two things are equal. You've already used a few without thinking about it much.

This topic covers every category of operator you'll actually reach for and the one comparison mistake that catches nearly every beginner at least once.

![The main families of JavaScript operators](../images/js-operators/1789278479390-2521722.png)

*Everything here falls into arithmetic or comparison or logical or assignment*

---

## 1. Arithmetic Operators

These handle basic math and work exactly the way you'd expect from school.

```javascript
console.log(10 + 3); // 13
console.log(10 - 3); // 7
console.log(10 * 3); // 30
console.log(10 / 3); // 3.3333333333333335
console.log(10 % 3); // 1, the remainder
console.log(10 ** 2); // 100, ten to the power of two
```

---

## 2. Assignment Operators

= stores a value in a variable. A whole family of shortcuts combine an operation with an assignment in one step.

```javascript
let score = 10;
score += 5; // same as score = score + 5
console.log(score); // 15

score -= 3;
console.log(score); // 12

score *= 2;
console.log(score); // 24
```

---

## 3. Comparison Operators And The == Versus === Trap

Comparison operators check a relationship between two values and always produce true or false. == converts types before comparing while === compares both the value and the type together with no conversion at all.

```javascript
console.log(5 == "5");  // true, "5" gets converted to a number first
console.log(5 === "5"); // false, different types, no conversion happens
```

![Loose equality versus strict equality](../images/js-operators/1789278480270-492658116.png)

*== quietly converts types before comparing while === refuses to convert anything at all*

> **Default to === almost every time**
> 
> === avoids the surprising conversions == performs behind the scenes and is what most style guides and teams require by default. A dedicated topic later in this course covers exactly how type coercion works if you want the full picture.

---

## 4. The Rest Of The Comparison Family

```javascript
console.log(10 > 5);   // true
console.log(10 < 5);   // false
console.log(10 >= 10); // true
console.log(10 <= 9);  // false
console.log(5 !== "5"); // true, strict not equal
```

---

## 5. Logical Operators

&& means and. || means or. ! flips true to false and false to true. All three are essential for building real conditions.

```javascript
let age = 20;
let hasLicense = true;
console.log(age >= 18 && hasLicense); // true, both must be true
console.log(age >= 18 || hasLicense); // true, at least one is true
console.log(!hasLicense); // false, flipped
```

![How && and || decide when to stop early](../images/js-operators/1789278481125-350813169.png)

*Both operators stop the moment the answer is already known and never bother checking the second value*

> 💡 **What Is Short-Circuiting?**
> 
> Short-circuiting means an operator stops evaluating the moment it already knows the final answer. && stops as soon as it hits something falsy since the whole expression can't possibly be true anymore. || stops as soon as it hits something truthy for the same reason in reverse.

---

## 6. Truthy And Falsy Values

JavaScript treats every value as either truthy or falsy when it shows up somewhere a boolean is expected such as inside an if condition. Only a handful of values count as falsy and everything else is truthy.

| Falsy Values | Everything Else Is Truthy |
|---|---|
| 0 | Any other number |
| "" (empty string) | Any non empty string |
| null and undefined | Any object or array |
| NaN | true itself of course |

> 💡 **What Counts As Falsy?**
> 
> Falsy just means a value behaves like false when JavaScript needs a true or false answer from it. There are exactly six falsy values in the whole language and every single other value you could ever write is truthy by comparison.

---

## 7. The Ternary Operator

The ternary operator packs a whole if else into one line. It asks a question then picks one of two results depending on the answer.

```javascript
let age = 20;
let status = age >= 18 ? "adult" : "minor";
console.log(status); // adult
```

---

## 8. Increment And Decrement

++ adds one to a number and -- subtracts one and both are faster to type than writing out the full addition.

```javascript
let count = 5;
count++;
console.log(count); // 6

count--;
console.log(count); // 5
```

---

## 9. Nullish Coalescing Versus ||

?? looks similar to || but checks for a much narrower condition. It only falls back to its right side when the left side is specifically null or undefined rather than any falsy value at all.

```javascript
let count = 0;
console.log(count || "default"); // "default", 0 is falsy so || falls back
console.log(count ?? "default"); // 0, 0 is neither null nor undefined so ?? keeps it
```

![?? versus || with a real zero value](../images/js-operators/1789278482129-508390504.png)

*|| treats 0 as a reason to fall back while ?? correctly keeps a real 0*

> 💡 **An Analogy For ?? Versus ||**
> 
> || is like a strict bouncer who turns away anything that looks even slightly off including a perfectly real zero or an empty string. ?? is a more precise bouncer who only turns away guests that genuinely don't exist at all which means specifically null or undefined and lets a real zero walk right in.

---

## 10. Putting It Together

A small script using several operator categories at once shows how naturally they combine in real code.

```javascript
let price = 0;
let quantity = 3;
let discount = null;

let finalPrice = (price ?? 10) * quantity;
let hasDiscount = discount !== null && discount > 0;

console.log(finalPrice); // 0, price really was 0
console.log(hasDiscount ? "Discount applied" : "No discount"); // No discount
```

---

## 11. Common Mistakes

- Using == out of habit and getting caught by a surprising type conversion
- Reaching for || when ?? was actually what the situation needed
- Forgetting that 0 and an empty string are both falsy and accidentally treating them as missing values
- Assuming ++ and -- always behave the same whether placed before or after the variable when they actually don't
- Chaining a long ternary until it becomes harder to read than a plain if statement would have been

---

## 12. Key Takeaways

- Arithmetic operators cover the usual math plus % for remainder and ** for exponents
- === compares value and type together with no conversion while == silently converts types first
- && and || short-circuit and stop evaluating the moment the final answer is already known
- Exactly six values in JavaScript are falsy and everything else counts as truthy
- The ternary operator packs a simple if else into a single line
- ?? only falls back for null or undefined while || falls back for any falsy value at all

