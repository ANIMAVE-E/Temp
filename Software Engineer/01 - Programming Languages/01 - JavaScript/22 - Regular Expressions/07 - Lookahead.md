# Lookahead

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-lookahead

Capturing groups showed parentheses remembering text they matched which still leaves that matched text inside the overall result.

A lookahead takes a different approach entirely by checking what comes right after a position without actually including that following text in the match.

![A lookahead checks the text following a position without matching it](../images/js-lookahead/1789459048738-564910387.png)

*The overall match still stops right where it would without the lookahead*

---

## 1. What A Lookahead Actually Does

A lookahead peeks forward from the current position confirming or rejecting a condition about the following text while leaving that following text completely out of the match itself.

```javascript
let pattern = /cat(?= food)/;
let match = pattern.exec("cat food");
console.log(match[0]);
```

---

## 2. Positive Lookahead

A question mark and an equals sign inside parentheses form a positive lookahead requiring the following text to actually be present right after the current position.

![A positive lookahead requires specific text to follow the current position](../images/js-lookahead/1789459049496-116223628.png)

*That following text still never becomes part of the reported match*

```javascript
let pattern = /\d+(?= dollars)/;
let match = pattern.exec("50 dollars");
console.log(match[0]);
let noMatch = pattern.exec("50 pesos");
console.log(noMatch);
```

---

## 3. Negative Lookahead

A question mark and an exclamation point inside parentheses form a negative lookahead requiring the following text to actually be absent right after the current position.

![A negative lookahead requires specific text to be absent after the current position](../images/js-lookahead/1789459050080-530764704.png)

*The match only succeeds when that forbidden text does not follow*

```javascript
let pattern = /\d+(?! dollars)/;
let match = pattern.exec("50 pesos");
console.log(match[0]);
```

> 💡 **What Is A Lookahead?**
> 
> A lookahead checks whether specific text follows the current position without including that text in the overall match. A positive lookahead requires the text to be present while a negative lookahead requires it to be absent.

---

## 4. The Match Boundary Stays In Place

A lookahead never moves the engine's position forward through the text it checks which is exactly why the same following text can still be matched again separately right afterward.

![A lookahead checks ahead without actually consuming that text](../images/js-lookahead/1789459050630-12903643.png)

*The engine's position stays right after the main match rather than after the lookahead*

```javascript
let pattern = /\d+(?=px)/g;
let text = "10px 20px 30em";
let matches = text.match(pattern);
console.log(matches);
```

---

## 5. Chaining Multiple Lookaheads

Several lookaheads placed one after another can each check a completely separate condition which is a common trick for validating a password against multiple independent rules at once.

```javascript
let pattern = /^(?=.*[A-Z])(?=.*\d).{6,}$/;
console.log(pattern.test("Abcdef1"));
console.log(pattern.test("abcdef"));
```

---

## 6. Lookahead Versus An Ordinary Group

An ordinary capturing group both matches and remembers text while a lookahead only checks a condition and never actually consumes or remembers anything.

| Feature | Ordinary Group |
|---|---|
| Consumes matched text | yes |
| Appears in the reported match | yes |

> **Lookaheads Add Real Assertion Power**
> 
> A lookahead lets a pattern express conditions like must be followed by or must not be followed by which plain groups and quantifiers alone cannot express.

---

## 7. An Analogy For Lookahead

A lookahead behaves like glancing through a window to confirm what's in the next room without ever actually stepping through the doorway yourself.

> 💡 **An Analogy For Lookahead**
> 
> A lookahead is like glancing through a window to confirm what sits in the next room. You never actually step through the doorway which means your own position stays exactly where it already was.

---

## 8. A Practical Use Case: Inserting Thousands Separators

A positive lookahead combined with the global flag inserts a separator at every position followed by a complete group of three digits without disturbing any of the digits themselves.

```javascript
let number = "1234567";
let formatted = number.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
console.log(formatted);
```

---

## 9. Common Mistakes

- Expecting a lookahead's checked text to appear inside the reported match
- Confusing positive lookahead requiring presence with negative requiring absence
- Forgetting chained lookaheads all apply starting from the exact same position
- Overusing lookaheads for simple cases an ordinary pattern could express directly

---

## 10. Key Takeaways

- A lookahead checks following text without including it in the overall match
- Positive lookahead requires the following text to be present
- Negative lookahead requires the following text to be absent
- The engine's position never advances through text a lookahead checks
- Chained lookaheads validate several independent conditions from the same position

