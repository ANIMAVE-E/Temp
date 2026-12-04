# Lookbehind

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-lookbehind

Lookahead checked text following a position while leaving that following text out of the actual match.

A lookbehind mirrors that exact same idea but checks text coming before a position instead which fills the one direction lookahead alone could never cover.

![A lookbehind checks the text preceding a position without matching it](../images/js-lookbehind/1789459107802-423476459.png)

*The overall match still starts right where it would without the lookbehind*

---

## 1. What A Lookbehind Actually Does

A lookbehind looks backward from the current position confirming or rejecting a condition about the preceding text while leaving that preceding text completely out of the match itself.

```javascript
let pattern = /(?<=\$)\d+/;
let match = pattern.exec("$50");
console.log(match[0]);
```

---

## 2. Positive Lookbehind

A question mark a less than sign and an equals sign inside parentheses form a positive lookbehind requiring the preceding text to actually be present right before the current position.

![A positive lookbehind requires specific text to precede the current position](../images/js-lookbehind/1789459108563-691727437.png)

*That preceding text still never becomes part of the reported match*

```javascript
let pattern = /(?<=USD )\d+/;
let match = pattern.exec("USD 50");
console.log(match[0]);
let noMatch = pattern.exec("EUR 50");
console.log(noMatch);
```

---

## 3. Negative Lookbehind

A question mark a less than sign and an exclamation point inside parentheses form a negative lookbehind requiring the preceding text to actually be absent right before the current position.

![A negative lookbehind requires specific text to be absent before the current position](../images/js-lookbehind/1789459109147-814248568.png)

*The match only succeeds when that forbidden text does not precede it*

```javascript
let pattern = /(?<!USD )\d+/;
let match = pattern.exec("EUR 50");
console.log(match[0]);
```

> 💡 **What Is A Lookbehind?**
> 
> A lookbehind checks whether specific text precedes the current position without including that text in the overall match. A positive lookbehind requires the text to be present while a negative lookbehind requires it to be absent.

---

## 4. Lookbehind Versus Lookahead

Both assertions share the exact same underlying idea of checking a condition without consuming text while differing only in which direction they check relative to the current position.

![A lookbehind checks backward while a lookahead checks forward](../images/js-lookbehind/1789459109700-771156745.png)

*Both assertions leave the current position entirely unchanged either way*

| Assertion | Direction Checked |
|---|---|
| Lookahead | forward from the current position |
| Lookbehind | backward from the current position |

---

## 5. Combining Lookbehind And Lookahead

Both assertions can appear inside the same pattern together which is especially useful for extracting text sitting cleanly between two known markers.

```javascript
let pattern = /(?<=\[)\w+(?=\])/;
let match = pattern.exec("[hello]");
console.log(match[0]);
```

---

## 6. A Practical Use Case: Currency Extraction

Combining a lookbehind with the global flag extracts every numeric amount following a currency symbol across a longer string in a single pass.

```javascript
let pattern = /(?<=\$)\d+/g;
let text = "items cost $10 $25 and $99";
let matches = text.match(pattern);
console.log(matches);
```

> **Lookbehind Is A Newer Addition**
> 
> Lookbehind support arrived in JavaScript's regex engine later than lookahead which matters mainly for extremely old environments rather than any modern runtime.

---

## 7. An Analogy For Lookbehind

A lookbehind behaves like checking your rear view mirror to confirm what's directly behind you without ever actually turning your car around.

> 💡 **An Analogy For Lookbehind**
> 
> A lookbehind is like checking a rear view mirror to confirm what sits directly behind you. You never actually turn around which means your own position stays exactly where it already was.

---

## 8. Capturing Groups Inside A Lookbehind

A lookbehind can contain its own capturing group whose match becomes available through the usual numbered index even though the lookbehind itself never joins the overall match.

```javascript
let pattern = /(?<=(\w+): )\d+/;
let match = pattern.exec("price: 50");
console.log(match[0]);
console.log(match[1]);
```

---

## 9. Common Mistakes

- Confusing the less than sign direction marker between lookahead and lookbehind
- Expecting a lookbehind's checked text to appear inside the reported match
- Forgetting a lookbehind pattern must have a fixed or well supported length
- Overcomplicating a pattern that a simple split or slice could handle instead

---

## 10. Key Takeaways

- A lookbehind checks preceding text without including it in the overall match
- Positive lookbehind requires the preceding text to be present
- Negative lookbehind requires the preceding text to be absent
- Lookbehind checks backward while lookahead checks forward from the same position
- Lookbehind and lookahead can combine to extract text between two markers

