# Patterns

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-patterns

Regex basics showed a pattern testing and matching against a string without explaining what actually goes inside that pattern.

This topic breaks down the building blocks composing a pattern starting with the difference between literal characters and metacharacters carrying special meaning.

![A pattern combines literal characters with metacharacters](../images/js-patterns/1789458707916-874902495.png)

*Literal characters match themselves while metacharacters carry special meaning*

---

## 1. Literal Characters Versus Metacharacters

A literal character in a pattern simply matches that exact character while a metacharacter like a dot or a caret instead carries a special instruction for the engine.

```javascript
let literalPattern = /cat/;
console.log(literalPattern.test("concatenate"));
let metaPattern = /c.t/;
console.log(metaPattern.test("cot"));
```

---

## 2. Anchoring A Pattern With Caret And Dollar

A caret anchors a pattern to the very start of a string while a dollar sign anchors it to the very end so the match cannot appear anywhere else.

![Caret anchors a pattern to the start while dollar anchors it to the end](../images/js-patterns/1789458708661-47168489.png)

*Without anchors a pattern can match anywhere inside a string*

```javascript
let startsWithHi = /^hi/;
console.log(startsWithHi.test("hi there"));
console.log(startsWithHi.test("oh hi there"));
let endsWithBye = /bye$/;
console.log(endsWithBye.test("goodbye"));
console.log(endsWithBye.test("bye now"));
```

---

## 3. The Wildcard Dot

A dot matches almost any single character except a newline which makes it useful whenever one character position can vary freely.

![A dot matches almost any single character in that position](../images/js-patterns/1789458709210-471657356.png)

*The pattern c dot t matches cat cot and cut equally*

```javascript
let pattern = /c.t/;
console.log(pattern.test("cat"));
console.log(pattern.test("cot"));
console.log(pattern.test("cut"));
console.log(pattern.test("ct"));
```

---

## 4. Matching A Literal Dot

Escaping a dot with a backslash turns off its special wildcard meaning so the pattern then matches an actual period character instead.

```javascript
let wildcard = /3.14/;
console.log(wildcard.test("3x14"));
let literalDot = /3\.14/;
console.log(literalDot.test("3x14"));
console.log(literalDot.test("3.14"));
```

> 💡 **What Makes A Character Special?**
> 
> A metacharacter is a character inside a pattern carrying a special instruction rather than matching itself literally. A dot for example matches almost any character while an escaped dot matches an actual period.

---

## 5. Alternation With The Pipe Character

A pipe character between two options lets a pattern match either one so a single pattern can describe several acceptable possibilities at once.

![A pipe character between two options matches either one](../images/js-patterns/1789458709810-569717991.png)

*The pattern can describe several acceptable possibilities at once*

```javascript
let pattern = /cat|dog/;
console.log(pattern.test("I have a cat"));
console.log(pattern.test("I have a dog"));
console.log(pattern.test("I have a fish"));
```

---

## 6. Combining Anchors And Alternation

Anchors and alternation combine naturally whenever a pattern needs to check that an entire string equals exactly one of several fixed options.

```javascript
let pattern = /^(yes|no)$/;
console.log(pattern.test("yes"));
console.log(pattern.test("no"));
console.log(pattern.test("maybe"));
```

---

## 7. An Analogy For Patterns

A pattern behaves like a sentence built from ordinary words that mean exactly what they say alongside a few special symbols carrying their own separate instructions.

> 💡 **An Analogy For Patterns**
> 
> A pattern reads like a sentence mixing ordinary words with a handful of special symbols. The ordinary words mean exactly what they say while each special symbol carries its own separate instruction for the reader.

> **Metacharacters Need Escaping To Match Literally**
> 
> Any metacharacter appearing in text you actually want to match literally needs a backslash in front of it inside the pattern.

---

## 8. Grouping A Pattern With Parentheses

Parentheses group part of a pattern together which matters whenever alternation or a repeated section needs to apply to more than one character at once.

```javascript
let pattern = /(ab)+/;
console.log(pattern.test("ababab"));
console.log(pattern.test("a"));
```

---

## 9. Common Mistakes

- Forgetting a dot matches any character instead of an actual period
- Leaving out anchors then being surprised a pattern matches inside a longer string
- Writing alternation without grouping parentheses around the intended options
- Assuming every special character needs no escaping when matched literally

---

## 10. Key Takeaways

- Literal characters match themselves while metacharacters carry special meaning
- A caret anchors the start of a string and a dollar sign anchors the end
- A dot matches almost any single character except a newline
- A pipe character lets a pattern match either of two or more options
- Escaping a metacharacter with a backslash matches it literally instead

