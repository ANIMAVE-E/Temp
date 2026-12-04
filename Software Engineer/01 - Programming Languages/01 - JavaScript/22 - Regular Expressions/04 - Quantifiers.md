# Quantifiers

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-quantifiers

Character classes described what a single position in a pattern could match without saying how many times that position could repeat.

A quantifier fills exactly that gap by controlling how many times the piece right before it is allowed to repeat inside a match.

![A quantifier controls how many times the preceding piece of a pattern repeats](../images/js-quantifiers/1789458870728-715748883.png)

*It's written directly after the piece of the pattern it applies to*

---

## 1. The Star Quantifier

A star right after a character or group means that piece can appear zero times or any number of times in a row.

```javascript
let pattern = /ab*c/;
console.log(pattern.test("ac"));
console.log(pattern.test("abc"));
console.log(pattern.test("abbbbc"));
```

---

## 2. The Plus Quantifier

A plus right after a character or group means that piece must appear at least once but can also repeat any additional number of times.

![Star allows zero or more repeats while plus requires at least one](../images/js-quantifiers/1789458871497-33446736.png)

*Both quantifiers allow any higher number of repeats after their minimum*

```javascript
let pattern = /ab+c/;
console.log(pattern.test("ac"));
console.log(pattern.test("abc"));
console.log(pattern.test("abbbbc"));
```

---

## 3. The Question Mark Quantifier

A question mark right after a character or group means that piece is entirely optional appearing either zero times or exactly one time.

```javascript
let pattern = /colou?r/;
console.log(pattern.test("color"));
console.log(pattern.test("colour"));
console.log(pattern.test("colouur"));
```

> 💡 **What Is A Quantifier?**
> 
> A quantifier is a symbol placed right after part of a pattern controlling how many times that piece is allowed to repeat. Star means zero or more while plus means one or more and a question mark means zero or one.

---

## 4. Exact Counts With Curly Braces

Curly braces let a pattern specify an exact number of repeats or a minimum and maximum range instead of relying on the looser star or plus.

![Curly braces specify an exact count or a minimum and maximum range](../images/js-quantifiers/1789458872077-212966268.png)

*This offers far more precise control than star plus or the question mark*

- Curly braces holding a single number require exactly that many repeats
- Curly braces holding two numbers separated by a comma require a repeat count falling between those two numbers
- Curly braces holding a number followed by a trailing comma require at least that many repeats with no upper limit

```javascript
let pattern = /\d{3}/;
console.log(pattern.test("12"));
console.log(pattern.test("123"));
let rangePattern = /\d{2,4}/;
console.log(rangePattern.test("1"));
console.log(rangePattern.test("12345"));
```

---

## 5. Greedy Matching By Default

Every quantifier defaults to greedy behavior which means it grabs as many repeats as possible first before backing off only if the rest of the pattern fails to match.

![A greedy quantifier grabs as much as possible then backs off only if needed](../images/js-quantifiers/1789458872661-218968871.png)

*A lazy quantifier does the opposite by grabbing as little as possible first*

```javascript
let pattern = /<.*>/;
let text = "<a><b>";
let match = pattern.exec(text);
console.log(match[0]);
```

---

## 6. Lazy Matching With A Question Mark

Adding an extra question mark right after a quantifier switches it from greedy to lazy so it grabs as little as possible before expanding only if the rest of the pattern needs more.

```javascript
let pattern = /<.*?>/;
let text = "<a><b>";
let match = pattern.exec(text);
console.log(match[0]);
```

---

## 7. An Analogy For Quantifiers

A greedy quantifier behaves like someone piling as much food as physically possible onto their plate before reluctantly putting a little back only if asked.

> 💡 **An Analogy For Quantifiers**
> 
> A greedy quantifier is like piling as much food as possible onto a plate before reluctantly putting a little back only if asked. A lazy quantifier instead takes the smallest possible portion first and only adds more when truly needed.

---

## 8. Applying A Quantifier To A Group

Wrapping several characters in parentheses lets a quantifier repeat that entire group together rather than just the single character right before it.

```javascript
let pattern = /(ha)+/;
console.log(pattern.test("hahaha"));
console.log(pattern.test("h"));
```

---

## 9. Common Mistakes

- Confusing star meaning zero or more with plus meaning one or more
- Forgetting greedy quantifiers grab as much as possible by default
- Writing curly brace ranges with a space which breaks the intended syntax
- Assuming a lazy quantifier is always the correct choice without checking the pattern's goal

---

## 10. Key Takeaways

- A quantifier controls how many times the piece right before it repeats
- Star means zero or more while plus means one or more repeats
- A question mark makes the preceding piece entirely optional
- Curly braces specify an exact count or a minimum and maximum range
- Quantifiers default to greedy matching unless an extra question mark makes them lazy

