# Type Coercion

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-type-coercion

The previous topic covered converting a value to a different type on purpose by calling a function like Number() or String(). JavaScript also converts types entirely on its own in plenty of everyday situations without you asking for it at all.

That automatic behavior is called coercion and it's responsible for some of the most famous confusing moments in the whole language.

![Conversion you ask for versus coercion JavaScript does on its own](../images/js-type-coercion/1789278666916-245811062.png)

*Same idea but a very different level of control*

---

## 1. What Type Coercion Actually Is

Type coercion happens when JavaScript needs two values to be the same type to complete an operation and silently converts one or both of them itself instead of raising an error.

> 💡 **What Is Coercion?**
> 
> Coercion is JavaScript quietly changing a value's type behind the scenes so an operation can go through rather than stopping and asking whether that's actually what you meant. Nothing crashes. The type just changes without any announcement.

---

## 2. The + Operator And String Coercion

+ behaves differently depending on what it's given. Two numbers add normally. The moment either side is a string the other side gets coerced into a string too and the whole thing becomes text stuck together instead of math.

```javascript
console.log(1 + 2);     // 3
console.log("1" + 2);   // "12"
console.log(1 + "2");   // "12"
console.log("1" + "2"); // "12"
```

![How + decides between adding and concatenating](../images/js-type-coercion/1789278668211-343694543.png)

*One string on either side is enough to turn the whole operation into text*

---

## 3. Other Math Operators Coerce Toward Numbers Instead

Unlike + the other math operators only know how to work with numbers so they push everything toward a number instead of a string.

```javascript
console.log("5" - 2);  // 3, the string gets coerced to a number
console.log("5" * "2"); // 10
console.log("5" / "2"); // 2.5
```

> **+ is the one exception in the whole family**
> 
> Every other arithmetic operator coerces toward numbers consistently. + is the odd one out purely because it also means string concatenation and that ambiguity is exactly why it behaves so differently from the rest.

---

## 4. Coercion Inside == Comparisons

== converts both sides to a matching type before comparing them and follows a specific set of rules the JavaScript specification lays out in detail.

![What actually happens inside 5 == '5'](../images/js-type-coercion/1789278668947-689711195.png)

*The string gets converted to a number first and only then does the actual comparison happen*

```javascript
console.log(5 == "5");   // true, "5" becomes 5 first
console.log(0 == false); // true, false becomes 0 first
console.log(null == undefined); // true, a special case built into the rules
```

---

## 5. Coercion Inside if And while Conditions

Every condition you write gets coerced to a boolean using the truthy and falsy rules already covered earlier in this module whether or not the value started out as a boolean.

![A condition coercing its value to true or false](../images/js-type-coercion/1789278669711-215249397.png)

*userName never has to actually be a boolean since JavaScript coerces it either way*

```javascript
let userName = "";
if (userName) {
    console.log("Has a name");
} else {
    console.log("No name provided"); // this runs, "" is falsy
}
```

---

## 6. A Few Famous Surprises

Coercion rules chain together in ways that occasionally produce results that look absurd until you trace through the individual steps.

```javascript
console.log([] + []);   // "", both arrays coerce to empty strings and combine
console.log([] + {});  // "[object Object]"
console.log(1 + true); // 2, true coerces to 1
```

> 💡 **An Analogy For Coercion**
> 
> Coercion is like an overly helpful assistant who never asks a clarifying question. Hand it two mismatched things and instead of stopping to check what you actually meant it quietly guesses a reasonable sounding answer and moves on. Most of the time the guess is harmless. Every so often the guess is exactly the kind of thing that ends up as a confusing bug report.

---

## 7. Why === Sidesteps All Of This

=== refuses to coerce anything at all. If the types don't already match it simply returns false with no conversion attempted. That is exactly why it's the recommended default from the operators topic.

```javascript
console.log(5 === "5"); // false, no coercion happens at all
console.log(5 === 5);   // true, same type and same value
```

---

## 8. Putting It Together

A small script shows coercion happening in three different situations at once.

```javascript
let quantity = "3";
let price = 10;

console.log(quantity + price);      // "310", string concatenation
console.log(quantity * price);      // 30, coerced to numbers for multiplication
console.log(quantity == 3 ? "match" : "no match"); // match
```

---

## 9. Common Mistakes

- Expecting + to always add numbers when a string anywhere nearby turns it into concatenation
- Relying on == and getting an unexpected true or false from a coercion rule you didn't account for
- Assuming a value must already be a boolean before it can be used in an if condition
- Forgetting that null == undefined is a special built in case rather than a general coercion rule
- Debugging a weird result without checking whether coercion is quietly involved somewhere in the expression

---

## 10. Key Takeaways

- Coercion is JavaScript automatically converting a value's type without being explicitly asked to
- + concatenates as soon as either side is a string while every other math operator coerces toward numbers
- == converts types before comparing while === never converts anything at all
- Every if and while condition coerces its value to true or false using the truthy and falsy rules
- Chained coercion rules are exactly what produces JavaScript's most famous confusing one liners
- Defaulting to === avoids nearly every coercion surprise covered in this topic

