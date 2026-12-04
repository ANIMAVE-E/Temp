# Character Classes

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-character-classes

Patterns covered alternation as one way to match several possible options using a full pipe separated list.

A character class offers a more compact alternative specifically for matching a single character against a defined set written inside square brackets.

![A character class matches any one character from a defined set](../images/js-character-classes/1789458782704-411117582.png)

*Square brackets group the acceptable characters together*

---

## 1. What A Character Class Is

A character class is a set of characters written inside square brackets where the pattern matches any single character appearing in that set.

```javascript
let pattern = /[aeiou]/;
console.log(pattern.test("sky"));
console.log(pattern.test("rhythm"));
```

---

## 2. Matching A Range Of Characters

A dash between two characters inside a class describes an entire range rather than requiring every individual character to be listed separately.

![A dash between two characters inside brackets describes an entire range](../images/js-character-classes/1789458783495-498878877.png)

*This avoids listing every individual character in the range separately*

```javascript
let pattern = /[a-z]/;
console.log(pattern.test("Hello"));
console.log(pattern.test("HELLO"));
let digitPattern = /[0-9]/;
console.log(digitPattern.test("room 5"));
```

---

## 3. Negating A Character Class

A caret placed right after the opening bracket flips the meaning of the class so the pattern instead matches any character absent from that set.

![A caret right after the opening bracket negates a character class](../images/js-character-classes/1789458784078-121472482.png)

*The pattern then matches any character not listed in the set*

```javascript
let pattern = /[^0-9]/;
console.log(pattern.test("hello"));
console.log(pattern.test("12345"));
```

> 💡 **What Is A Character Class?**
> 
> A character class is a set of characters written inside square brackets where the pattern matches any single character from that set. A caret right after the opening bracket negates the set instead.

---

## 4. Shorthand Character Classes

Several common classes have a compact shorthand form such as a backslash d for any digit or a backslash w for any word character avoiding the need to spell out ranges manually every time.

![Shorthand classes cover the most common character sets used in patterns](../images/js-character-classes/1789458784644-377830029.png)

*Backslash d matches digits while backslash w matches word characters*

| Shorthand | Meaning |
|---|---|
| \d | any digit equivalent to [0-9] |
| \w | any word character such as letters digits and underscore |
| \s | any whitespace character including spaces and tabs |

```javascript
let pattern = /\d+/;
console.log(pattern.test("room 42"));
let wordPattern = /\w+/;
console.log(wordPattern.test("hello_world"));
```

---

## 5. Negated Shorthand Classes

Capitalizing a shorthand class flips its meaning entirely so an uppercase D matches any character that isn't a digit rather than one that is.

```javascript
let notDigit = /\D/;
console.log(notDigit.test("abc"));
console.log(notDigit.test("123"));
let notSpace = /\S/;
console.log(notSpace.test("   "));
console.log(notSpace.test("x"));
```

---

## 6. Combining Multiple Classes

Several character classes chained together describe a pattern requiring different kinds of characters at different positions such as a letter followed by two digits.

```javascript
let pattern = /[a-zA-Z]\d\d/;
console.log(pattern.test("a42"));
console.log(pattern.test("42a"));
```

---

## 7. An Analogy For Character Classes

A character class behaves like a guest list at a single door where anyone whose name appears on that list gets through while everyone else stays out.

> 💡 **An Analogy For Character Classes**
> 
> A character class is like a guest list checked at a single door. Anyone whose name appears on the list passes through while everyone else stays outside since a negated class simply flips the list into a blocked list instead.

---

## 8. Escaping A Dash Inside A Class

Placing a dash right at the start or end of a class instead of between two characters matches it literally rather than forming a range.

```javascript
let pattern = /[a-z-]/;
console.log(pattern.test("well-known"));
console.log(pattern.test("5"));
```

---

## 9. Common Mistakes

- Confusing a character class matching one character with matching an exact sequence
- Forgetting the caret must appear right after the opening bracket to negate a class
- Mixing up lowercase and uppercase shorthand classes and their opposite meanings
- Writing an unescaped closing bracket inside a class where it ends the class early

---

## 10. Key Takeaways

- A character class matches any single character from a set written in brackets
- A dash between two characters describes a range instead of listing every character
- A caret right after the opening bracket negates a character class
- Shorthand classes like backslash d w and s cover the most common sets
- Capitalizing a shorthand class flips its meaning to the opposite set

