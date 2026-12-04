# Regex Basics

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-regex-basics

String methods covered earlier in this course search for exact fixed text like indexOf or includes looking for one specific substring.

A regular expression goes far beyond that by describing an entire pattern of text such as any three digit number or any word starting with a capital letter.

![A regular expression describes a pattern rather than one exact piece of text](../images/js-regex-basics/1789458647449-800237721.png)

*That pattern can then test or extract matches inside any string*

---

## 1. What A Regular Expression Actually Is

A regular expression is a sequence of characters forming a search pattern that a specialized engine compares against a string looking for matching sections.

```javascript
let pattern = /cat/;
console.log(pattern.test("I have a cat"));
console.log(pattern.test("I have a dog"));
```

---

## 2. Writing A Regex Literal

The most common way to write a regular expression wraps the pattern between two forward slashes with any flags appended immediately after the closing slash.

![A regex literal is written between two forward slashes](../images/js-regex-basics/1789458648348-472763346.png)

*Optional flags appear immediately after the closing slash*

```javascript
let pattern = /hello/i;
console.log(pattern.test("HELLO world"));
console.log(pattern.source);
console.log(pattern.flags);
```

---

## 3. Creating A Regex With The Constructor

A RegExp constructor builds a pattern from a string instead which matters whenever the pattern itself needs to be assembled dynamically at runtime.

```javascript
let word = "hello";
let pattern = new RegExp(word, "i");
console.log(pattern.test("Say HELLO"));
```

> 💡 **What Is A Regular Expression?**
> 
> A regular expression is a pattern describing a family of possible text rather than one single fixed string. A specialized engine compares that pattern against a string to find sections matching the described shape.

---

## 4. How The Regex Engine Finds A Match

The engine scans a string from left to right attempting the pattern at each position and moving forward one character whenever that position fails.

![The regex engine tries a pattern at each position moving forward on failure](../images/js-regex-basics/1789458648989-139011334.png)

*The first position where the pattern succeeds becomes the reported match*

```javascript
let pattern = /cat/;
let text = "the cat sat on the mat";
let match = pattern.exec(text);
console.log(match[0]);
console.log(match.index);
```

---

## 5. Testing A String With test

The test method simply reports whether a pattern matches anywhere inside a string by returning true or false without revealing exactly where.

```javascript
let pattern = /\d+/;
console.log(pattern.test("room 42"));
console.log(pattern.test("no numbers here"));
```

---

## 6. Common Flags

Flags placed after the closing slash change how a pattern behaves such as finding every match instead of only the first or ignoring letter case entirely.

![Flags change how a regular expression applies its pattern](../images/js-regex-basics/1789458649598-718918548.png)

*The g flag finds every match while i ignores letter case*

| Flag | Effect |
|---|---|
| g | finds every match instead of stopping at the first |
| i | ignores letter case while matching |
| m | treats each line of a multiline string separately |

```javascript
let pattern = /o/g;
let text = "roomy corner";
let matches = text.match(pattern);
console.log(matches);
console.log(matches.length);
```

---

## 7. An Analogy For Regular Expressions

A regular expression works like a shape shaped cutout used to check whether pieces of paper passing underneath fit that exact outline.

> 💡 **An Analogy For Regex**
> 
> A regular expression is like a shaped stencil held over passing text. Any section of text fitting inside the stencil's outline counts as a match while everything else simply passes underneath unmatched.

> **Regex Engines Vary Slightly**
> 
> JavaScript's regex engine follows its own specific rules and this course covers exactly those rules rather than every engine found across other languages.

---

## 8. Escaping Special Characters

Certain characters like a dot or a question mark carry special meaning inside a pattern so matching them literally requires a backslash placed directly before them.

```javascript
let pattern = /3\.14/;
console.log(pattern.test("pi is 3.14"));
console.log(pattern.test("pi is 3x14"));
```

---

## 9. Common Mistakes

- Forgetting the g flag then being surprised only the first match was found
- Confusing test which returns a boolean with exec which returns match details
- Writing a regex literal with unescaped forward slashes inside the pattern itself
- Assuming a regex behaves identically across every programming language without checking

---

## 10. Key Takeaways

- A regular expression describes a pattern of text rather than one fixed string
- Regex literals are written between forward slashes with optional flags after
- The engine scans a string left to right trying the pattern at each position
- test reports a boolean while exec reveals the exact matched text and position
- Flags like g i and m change how a pattern is applied across a string

