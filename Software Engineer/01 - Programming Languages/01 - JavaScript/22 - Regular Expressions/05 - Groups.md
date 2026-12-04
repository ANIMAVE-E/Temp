# Groups

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-groups

Quantifiers and alternation both got a brief taste of parentheses already when a repeated or alternated section needed to be treated as one unit.

This topic looks at grouping directly since parentheses serve two closely related jobs bundling part of a pattern together and optionally capturing whatever that part matches.

![Parentheses around part of a pattern form a group](../images/js-groups/1789458931489-364288646.png)

*A group can be treated as one unit by a quantifier or alternation*

---

## 1. What A Group Actually Does

A group is simply part of a pattern wrapped in parentheses which lets the engine treat that entire section as one unit rather than character by character.

```javascript
let pattern = /(ab)+/;
console.log(pattern.test("ababab"));
console.log(pattern.test("a"));
```

---

## 2. Groups Control Quantifier And Alternation Scope

Without a group a quantifier or a pipe only applies to the single character sitting right next to it which is rarely what a pattern actually needs.

![A group lets a quantifier or alternation apply to more than one character](../images/js-groups/1789458932262-496537265.png)

*Without a group only the single adjacent character would be affected*

```javascript
let ungrouped = /ab+/;
console.log(ungrouped.test("a"));
console.log(ungrouped.test("abbbb"));
let grouped = /(ab)+/;
console.log(grouped.test("ababab"));
```

---

## 3. Nesting Groups Inside Each Other

A group can contain another group entirely inside it which lets a pattern express fairly detailed structure like an optional repeated section within a larger repeated section.

![A group can be nested entirely inside another group](../images/js-groups/1789458932879-140456081.png)

*This lets a pattern express fairly detailed layered structure*

```javascript
let pattern = /((ab)+c)+/;
console.log(pattern.test("abcabc"));
console.log(pattern.test("abababc"));
```

> 💡 **What Is A Group?**
> 
> A group is part of a pattern wrapped in parentheses letting the engine treat that section as one unit for a quantifier or alternation to apply to. Ordinary parentheses also capture whatever text they match for later use.

---

## 4. Capturing Versus Non Capturing Groups

Ordinary parentheses remember the text they matched while a question mark and colon right after the opening parenthesis groups a section without remembering anything at all.

![Ordinary parentheses capture their match while question mark colon groups without capturing](../images/js-groups/1789458933445-977410394.png)

*Both forms still control quantifier and alternation scope the exact same way*

```javascript
let capturing = /(ab)+/;
let match = capturing.exec("abab");
console.log(match[1]);
let nonCapturing = /(?:ab)+/;
let match2 = nonCapturing.exec("abab");
console.log(match2[1]);
```

---

## 5. Why Choose A Non Capturing Group

A non capturing group keeps a pattern's match array clean whenever grouping is only needed for scope and the matched text itself doesn't need saving.

```javascript
let pattern = /(?:cat|dog) food/;
let match = pattern.exec("cat food");
console.log(match[0]);
console.log(match.length);
```

> **Full Capturing Detail Comes Next**
> 
> The next topic covers capturing groups in far more depth including numbering multiple groups and referencing them by number.

---

## 6. An Analogy For Groups

A group behaves like a bundle of items tied together with string so an entire bundle can be picked up repeated or set aside as one single unit.

> 💡 **An Analogy For Groups**
> 
> A group is like several items tied together with string into one bundle. The whole bundle can then be repeated moved or treated as one single unit instead of handling every item inside it separately.

---

## 7. Applying A Quantifier Directly To A Non Capturing Group

A non capturing group still accepts a quantifier the exact same way a capturing group does since the only real difference between the two is whether the match gets remembered.

```javascript
let pattern = /(?:ab)*c/;
console.log(pattern.test("c"));
console.log(pattern.test("ababc"));
```

---

## 8. Groups Inside Alternation

Wrapping several alternated options together inside one shared group keeps the rest of the pattern outside that group entirely unaffected by the alternation.

```javascript
let pattern = /^(cat|dog) food$/;
console.log(pattern.test("cat food"));
console.log(pattern.test("dog food"));
console.log(pattern.test("fish food"));
```

---

## 9. Common Mistakes

- Forgetting a quantifier without a group only applies to the single preceding character
- Using an ordinary capturing group when a non capturing one would be cleaner
- Losing track of nested group boundaries in a long complicated pattern
- Assuming a group always captures even when it uses the non capturing syntax

---

## 10. Key Takeaways

- A group wraps part of a pattern in parentheses treating it as one unit
- Groups control the scope a quantifier or alternation applies across
- Groups can be nested entirely inside other groups for layered structure
- Ordinary parentheses capture their match while question mark colon does not
- A non capturing group keeps a match array clean when text doesn't need saving

