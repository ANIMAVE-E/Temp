# Type Conversion

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-type-conversion

Sometimes a value arrives as one type but you actually need it as another. A form field always hands you text even when the user typed a number. Type conversion is how you turn one into the other on purpose.

This topic covers doing that conversion deliberately with a function call. The next topic covers what happens when JavaScript does the exact same kind of conversion on its own without being asked.

![The three main conversion targets](../images/js-type-conversion/1789278582124-387175848.png)

*You can explicitly convert almost any value into a number or a string or a boolean*

---

## 1. What Type Conversion Actually Is

Type conversion means explicitly turning a value of one type into a value of a different type using a function built for exactly that. You call it and get a brand new value back since the original is never touched.

---

## 2. Converting To A Number

Number() takes whatever you give it and tries to turn the whole thing into a number. If any part of it can't be understood as a number the result is NaN instead.

```javascript
console.log(Number("42"));    // 42
console.log(Number("42.5"));  // 42.5
console.log(Number("hello")); // NaN
console.log(Number(true));    // 1
console.log(Number(false));   // 0
```

![What Number() does with different inputs](../images/js-type-conversion/1789278583044-996966028.png)

*A clean numeric string converts fine while anything unreadable becomes NaN*

---

## 3. parseInt And parseFloat

parseInt and parseFloat are more forgiving than Number(). They read a string from the left and stop the moment they hit something that isn't part of a valid number. Whatever they managed to read up to that point is what gets returned.

```javascript
console.log(parseInt("42px"));   // 42
console.log(parseFloat("3.14 meters")); // 3.14
console.log(Number("42px"));     // NaN, Number gives up entirely instead
```

![parseInt versus Number on messy input](../images/js-type-conversion/1789278584224-937576597.png)

*parseInt reads as far as it can while Number demands the whole string be valid*

> 💡 **An Analogy For This Difference**
> 
> Number() is an all or nothing reader. Show it one character it doesn't understand anywhere in the string and it throws its hands up and gives you NaN. parseInt is a patient reader who starts from the left and just stops reading the instant things stop making sense. It happily hands back whatever numeric part it managed to collect along the way.

---

## 4. Converting To A String

String() turns almost any value into its text form.

```javascript
console.log(String(42));   // "42"
console.log(String(true)); // "true"
console.log(String(null)); // "null"
```

> **The + trick works too but String() reads clearer**
> 
> Concatenating a number with an empty string also converts it to a string in JavaScript but it relies on a quirky side effect of the + operator rather than stating your intent directly. String(42) says exactly what it does.

---

## 5. Converting To A Boolean

Boolean() converts a value based on the truthy and falsy rules already covered in the operators topic.

```javascript
console.log(Boolean(0));      // false
console.log(Boolean(""));     // false
console.log(Boolean("hello")); // true
console.log(Boolean(42));     // true
```

![Boolean() applied to a few common values](../images/js-type-conversion/1789278583640-517685425.png)

*Every falsy value becomes false and every other value becomes true*

---

## 6. NaN Stands For Not A Number

NaN is a special value that represents a failed number conversion or an invalid math operation. Confusingly its own type is actually number.

```javascript
console.log(typeof NaN); // number, despite the name
console.log(NaN === NaN); // false, NaN never equals itself
```

> 💡 **What Is NaN?**
> 
> NaN means the result of a calculation or a conversion genuinely couldn't produce a real number. JavaScript hands back this special placeholder instead of just crashing outright since it's the language's way of saying a numeric operation simply failed.

---

## 7. Checking For NaN Correctly

Since NaN never equals itself you can't check for it with ===. Number.isNaN() is the correct and reliable way to test for it.

```javascript
let result = Number("hello");
console.log(result === NaN);        // false, this trick never works
console.log(Number.isNaN(result));  // true, this is the correct check
```

---

## 8. Number() Versus parseInt() Versus parseFloat()

| Function | Handles Decimals | Stops At First Invalid Character | Fails Completely On Any Bad Character |
|---|---|---|---|
| Number() | Yes | No | Yes |
| parseInt() | No since it drops decimals | Yes | No |
| parseFloat() | Yes | Yes | No |

---

## 9. Putting It Together

A small script reading form style text input and safely converting it shows several of these tools working together.

```javascript
let rawAge = "28";
let rawHeight = "5.9ft";

let age = Number(rawAge);
let height = parseFloat(rawHeight);

if (Number.isNaN(age)) {
    console.log("Invalid age");
} else {
    console.log("Age:", age, "Height:", height);
}
```

---

## 10. Common Mistakes

- Checking for NaN with === instead of Number.isNaN()
- Using Number() on messy input and being surprised by NaN when parseInt or parseFloat would have handled it fine
- Forgetting that parseInt drops anything after a decimal point
- Assuming String(null) and String(undefined) give you an empty string when they actually spell the word out
- Reaching for the + string trick out of habit instead of the clearer String() call

---

## 11. Key Takeaways

- Type conversion means explicitly turning a value into a different type on purpose
- Number() demands the entire input be a valid number or it returns NaN
- parseInt and parseFloat read from the left and stop at the first character that doesn't fit
- String() and Boolean() convert to text and to true or false respectively
- NaN's own type is number despite what its name suggests
- Number.isNaN() is the only reliable way to check whether a value is NaN

