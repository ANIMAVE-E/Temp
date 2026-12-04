# apply()

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-apply

call covered in the previous topic sets this explicitly and passes any extra arguments individually one after another.

apply does exactly the same job in almost every respect with one single difference in how those extra arguments get passed in and this topic focuses specifically on that difference and when it actually matters.

![apply is call's close relative with one different detail](../images/js-apply/1789291416995-114527412.png)

*Everything else about how this gets set works identically to call*

---

## 1. What apply Actually Does

apply runs a function immediately with an explicitly chosen this exactly like call but takes its extra arguments bundled together inside a single array instead of listed individually.

> 💡 **What Is apply?**
> 
> apply is a built in method on every function that invokes it right away with a chosen this value as its first argument and a single array as its second argument and every item inside that array is passed to the function as a separate individual argument.

---

## 2. A Basic Example

Passing an array of arguments through apply shows the core idea clearly.

```javascript
function greet(greeting, punctuation) {
    console.log(greeting + ", I'm " + this.name + punctuation);
}

let user = { name: "Asha" };
greet.apply(user, ["Hi", "!"]); // Hi, I'm Asha!
```

---

## 3. call Versus apply Side By Side

The exact same call written both ways makes the single difference between them completely obvious.

![One line of individual arguments versus one array](../images/js-apply/1789291420415-436489802.png)

*This is the entire difference between the two methods*

```javascript
function add(a, b) {
    return a + b;
}

console.log(add.call(null, 2, 3));   // 5, arguments listed individually
console.log(add.apply(null, [2, 3])); // 5, arguments bundled into an array
```

---

## 4. When apply Genuinely Helps

apply is especially useful whenever the arguments to pass already exist as an array or whenever the exact number of arguments isn't known ahead of time and avoids the need to unpack that array manually first.

![An array of arguments needs no manual unpacking with apply](../images/js-apply/1789291421199-24911100.png)

*This is genuinely the main practical reason to reach for apply over call*

```javascript
function sumAll() {
    return Array.prototype.slice.call(arguments).reduce((total, n) => total + n, 0);
}

let numbers = [1, 2, 3, 4];
console.log(sumAll.apply(null, numbers)); // 10
```

---

## 5. A Classic Use Case: Math.max On An Array

Math.max normally expects individual arguments rather than a single array and apply is a classic way to bridge that gap before the spread operator existed to solve it more directly.

```javascript
let numbers = [4, 9, 2, 7];
console.log(Math.max.apply(null, numbers)); // 9
```

> **This is not needed anymore in modern code**
> 
> Math.max(...numbers) using the spread operator achieves the exact same result far more directly and that's a major reason apply shows up less often in code written after spread became widely available.

---

## 6. Why Spread Made apply Less Common

Combining the spread operator with call reproduces exactly what apply gives directly since spreading an array into call's individual argument list achieves the same effect without needing apply's separate array parameter at all.

![Spread plus call covers most of apply's old territory](../images/js-apply/1789291422050-68475899.png)

*apply still works fine but modern code often reaches for this combination instead*

```javascript
function greet(greeting) {
    console.log(greeting + ", I'm " + this.name);
}

let user = { name: "Asha" };
let args = ["Hi"];

greet.apply(user, args);        // Hi, I'm Asha
greet.call(user, ...args);      // Hi, I'm Asha, same result using spread instead
```

---

## 7. Passing null Or undefined As this

Passing null or undefined as apply's first argument is common when a function doesn't actually depend on this at all and only the array of arguments genuinely matters.

```javascript
function add(a, b) {
    return a + b;
}

console.log(add.apply(null, [3, 4])); // 7, this is irrelevant here
```

> 💡 **An Analogy For apply**
> 
> apply is like handing someone a sealed envelope already containing every item they need rather than passing those items over one at a time by hand. The end result is identical to call but delivered in a single bundled package instead of a sequence of separate handoffs.

---

## 8. null Behaves Differently In Non Strict Mode

Passing null or undefined as this in non strict code doesn't actually leave this as null. It gets silently replaced with the global object instead using the same fallback behavior covered back in the function this topic.

```javascript
function showThis() {
    console.log(this === null); // false, non strict mode substitutes the global object
}

showThis.apply(null, []);
```

---

## 9. Common Mistakes

- Passing individual arguments to apply instead of bundling them into a single array first
- Forgetting that apply runs the function immediately rather than returning something to call later
- Reaching for apply out of habit in modern code where spread plus call or plain spread would be simpler
- Confusing apply's array based argument style with call's individually listed style

---

## 10. Key Takeaways

- apply works exactly like call except its extra arguments are bundled into a single array
- It's especially useful when the arguments already exist as an array or their count isn't known ahead of time
- The classic Math.max over an array trick shows apply's practical value clearly
- Spread combined with call now covers most situations apply used to be needed for
- null or undefined is commonly passed as this when a function doesn't actually depend on it

