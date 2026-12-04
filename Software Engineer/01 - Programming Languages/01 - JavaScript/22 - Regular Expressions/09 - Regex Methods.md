# Regex Methods

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-regex-methods

Every earlier topic in this module reached for test or exec whenever a pattern actually needed to be run against a string.

This closing topic pulls every method together in one place covering both the RegExp methods and the string methods accepting a regular expression as an argument.

![RegExp methods and string methods work together for every regex task](../images/js-regex-methods/1789459177981-499933669.png)

*Choosing the right method depends entirely on what the task actually needs back*

---

## 1. RegExp.prototype.test

Test simply reports whether a pattern matches anywhere inside a string by returning a plain boolean without revealing any details about where the match happened.

```javascript
let pattern = /\d+/;
console.log(pattern.test("room 42"));
console.log(pattern.test("no numbers"));
```

---

## 2. RegExp.prototype.exec

Exec returns a detailed array describing the match including its index and any captured groups or returns null entirely when nothing matches.

![Test returns a simple boolean while exec returns full match details](../images/js-regex-methods/1789459179081-480198937.png)

*Choosing between them depends on whether match details are actually needed*

```javascript
let pattern = /(\d+)/;
let match = pattern.exec("room 42");
console.log(match[0]);
console.log(match.index);
console.log(pattern.exec("no numbers"));
```

---

## 3. String.prototype.match

Match without the global flag behaves almost identically to exec while match with the global flag instead returns every matched substring as a plain array without capture details.

![Several string methods accept a regular expression as their argument](../images/js-regex-methods/1789459179648-464869075.png)

*Each one serves a different purpose depending on the shape of result needed*

```javascript
let text = "cats and dogs and cats";
let single = text.match(/cats?/);
console.log(single[0]);
let all = text.match(/cats?/g);
console.log(all);
```

---

## 4. String.prototype.matchAll

MatchAll returns every match together with its full capture details unlike the global form of match which strips those details away entirely.

```javascript
let text = "cat:5 dog:3";
let pattern = /(\w+):(\d+)/g;
let matches = [...text.matchAll(pattern)];
matches.forEach(m => console.log(m[1], m[2]));
```

> 💡 **Which Method Returns What?**
> 
> Test returns a boolean while exec returns full match details or null. Match without the g flag mirrors exec while match with g returns only matched text. MatchAll always returns every match together with its full capture details.

---

## 5. String.prototype.replace And replaceAll

Replace swaps the first match for a replacement string while replaceAll swaps every match though a global flagged pattern already achieves that same result with plain replace too.

```javascript
let text = "cat cat cat";
console.log(text.replace("cat", "dog"));
console.log(text.replaceAll("cat", "dog"));
console.log(text.replace(/cat/g, "dog"));
```

---

## 6. String.prototype.search And split

Search returns the index of the first match or negative one when nothing matches while split breaks a string apart at every place a pattern matches.

```javascript
let text = "room 42 hallway 7";
console.log(text.search(/\d+/));
let pieces = "a1b22c333".split(/\d+/);
console.log(pieces);
```

---

## 7. Choosing The Right Method

Picking a method comes down entirely to what shape of result the task actually needs back rather than any single method being universally the best choice.

![The right method depends entirely on what shape of result a task needs back](../images/js-regex-methods/1789459180215-363841094.png)

*A boolean details modified text or split pieces each point to a different method*

| Need | Best Method |
|---|---|
| a yes or no answer | test |
| full match details with capture groups | exec or matchAll |
| modified text | replace or replaceAll |

> **RegExp Methods Versus String Methods**
> 
> Test and exec live on the RegExp object itself while match matchAll replace and split live on the string being searched even though both groups accept the exact same pattern syntax.

---

## 8. An Analogy For The Regex Method Family

Every regex method behaves like a different tool in the exact same toolbox where each tool is shaped for one specific job rather than trying to do everything at once.

> 💡 **An Analogy For Regex Methods**
> 
> The full family of regex methods is like a toolbox holding several specialized tools. Test acts like a simple yes or no gauge while exec and matchAll act like a magnifying glass revealing every detail and replace acts like a tool that swaps parts out entirely.

---

## 9. Common Mistakes

- Using match with the global flag then being surprised capture groups disappeared
- Calling exec repeatedly without the global flag and getting the same match forever
- Forgetting replace without the global flag only swaps the very first match
- Reaching for a complex regex method when a simpler string method already covers the task

---

## 10. Key Takeaways

- Test returns a boolean while exec returns full match details or null
- Match mirrors exec without the g flag but loses capture details with it
- MatchAll always preserves full capture details across every match found
- Replace and replaceAll swap matched text while search and split locate or divide it
- Choosing the right method depends on the shape of result the task actually needs

