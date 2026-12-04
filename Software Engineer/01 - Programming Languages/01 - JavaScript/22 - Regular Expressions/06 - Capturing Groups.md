# Capturing Groups

*JavaScript › Regular Expressions*

Source: https://algorithmxlr8.io/languages/javascript/module-22-regular-expressions/js-capturing-groups

Groups introduced the difference between capturing parentheses and the non capturing question mark colon form without exploring what capturing actually gives back.

This topic digs into exactly that by extracting the text a capturing group matched numbering multiple groups and even naming them for clearer access later.

![A capturing group remembers the exact text it matched](../images/js-capturing-groups/1789458990201-283490121.png)

*That remembered text becomes available after the match completes*

---

## 1. Extracting A Captured Match

Calling exec on a pattern containing a capturing group returns an array where index zero holds the full match and index one holds whatever the first group captured.

```javascript
let pattern = /(\d{4})-(\d{2})-(\d{2})/;
let match = pattern.exec("2026-09-15");
console.log(match[0]);
console.log(match[1]);
console.log(match[2]);
console.log(match[3]);
```

---

## 2. How Groups Get Numbered

Capturing groups are numbered left to right based on the position of their opening parenthesis regardless of how deeply nested a group happens to be.

![Capturing groups are numbered left to right by their opening parenthesis](../images/js-capturing-groups/1789458990979-162082971.png)

*Each numbered group fills the corresponding index in the match array*

```javascript
let pattern = /((a)(b))(c)/;
let match = pattern.exec("abc");
console.log(match[1]);
console.log(match[2]);
console.log(match[3]);
console.log(match[4]);
```

---

## 3. Named Capturing Groups

A question mark followed by a name inside angle brackets right after the opening parenthesis gives a group a readable name instead of relying purely on its numeric position.

![A named capturing group is accessed by name instead of by number](../images/js-capturing-groups/1789458991581-316203140.png)

*This keeps a pattern's match result far easier to read and maintain*

```javascript
let pattern = /(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})/;
let match = pattern.exec("2026-09-15");
console.log(match.groups.year);
console.log(match.groups.month);
console.log(match.groups.day);
```

> 💡 **What Is A Capturing Group?**
> 
> A capturing group is a parenthesized section of a pattern remembering the exact text it matched. That remembered text becomes available afterward through numbered indices or through a readable name given to the group.

---

## 4. Using Capture Groups With The Global Flag

The g flag changes how exec behaves since calling it repeatedly on the same pattern moves forward through the string returning one full match with its captures each time.

```javascript
let pattern = /(\w+)@(\w+)/g;
let text = "alice@example bob@sample";
let match;
while ((match = pattern.exec(text)) !== null) {
    console.log(match[1], match[2]);
}
```

---

## 5. Backreferences Inside A Pattern

A backreference written as a backslash followed by a group number matches the exact same text that group already captured earlier in the very same pattern.

![A backreference reuses text an earlier group already captured](../images/js-capturing-groups/1789458992129-377077591.png)

*This is useful for finding repeated words or matching balanced pairs*

```javascript
let pattern = /(\w+) \1/;
console.log(pattern.test("hello hello"));
console.log(pattern.test("hello world"));
```

---

## 6. Named Backreferences

A named group can also be referenced by its name inside the same pattern using a special syntax rather than relying on its numeric position.

```javascript
let pattern = /(?<word>\w+) \k<word>/;
console.log(pattern.test("bye bye"));
console.log(pattern.test("bye now"));
```

> **Backreferences Only See Earlier Groups**
> 
> A backreference can only point to a group that appears before it in the pattern since the engine hasn't captured a later group's text yet at that point.

---

## 7. An Analogy For Capturing Groups

A capturing group behaves like a labeled sticky note attached to part of a matched string so that exact piece stays easy to find and reuse afterward.

> 💡 **An Analogy For Capturing Groups**
> 
> A capturing group is like a labeled sticky note stuck onto part of a matched string. Numbered groups get a plain sticky note while named groups get one with a readable label written on it.

---

## 8. Using Capture Groups Inside String Replace

Replace accepts special dollar sign placeholders referring to numbered capture groups letting the replacement text reuse pieces of the original match.

```javascript
let text = "2026-09-15";
let result = text.replace(/(\d{4})-(\d{2})-(\d{2})/, "$2/$3/$1");
console.log(result);
```

---

## 9. Common Mistakes

- Forgetting index zero in a match array is the full match rather than the first group
- Losing track of numbering once nested groups make counting harder
- Writing a backreference that points to a group appearing later in the pattern
- Mixing up match.groups for named groups with the plain numeric indices

---

## 10. Key Takeaways

- A capturing group remembers the exact text it matched for later use
- Groups are numbered left to right by the position of their opening parenthesis
- A named group is accessed through match.groups using a readable name
- A backreference reuses text an earlier group in the same pattern already captured
- The g flag lets exec step through every match in a string one at a time

