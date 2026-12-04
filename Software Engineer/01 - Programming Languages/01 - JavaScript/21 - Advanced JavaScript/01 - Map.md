# Map

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-map-m21

This topic covers the Map data structure which is a completely different thing from Array.prototype.map covered back in Module 5 despite sharing the same name.

Map is a built in key value collection offering several real advantages over using a plain object for the exact same purpose.

![Map is a key value collection distinct from a plain object](../images/js-map-m21/1789457295288-581701098.png)

*This topic covers the data structure not the array iteration method*

---

## 1. Map Is Not Array's map Method

The Map class covered here is entirely unrelated to Array.prototype.map from Module 5 since one is a data structure for storing key value pairs and the other transforms an array's elements.

> 💡 **What Is Map?**
> 
> Map is a built in key value collection where any value can be used as a key. It differs from Array.prototype.map covered earlier which transforms array elements and offers real advantages over a plain object such as reliable insertion order and a built in size property.

![The Map data structure and Array's map method are unrelated](../images/js-map-m21/1789457296142-566020181.png)

*They simply happen to share the same word in their names*

---

## 2. Creating A Map And Basic Operations

set adds or updates an entry get reads a value by its key and has checks whether a specific key currently exists in the map.

```javascript
let scores = new Map();
scores.set("alice", 90);
scores.set("bob", 85);
console.log(scores.get("alice"));
console.log(scores.has("bob"));
console.log(scores.has("carol"));
```

---

## 3. Map Versus A Plain Object

A plain object works for simple key value storage but Map offers real advantages like reliably ordered keys a built in size property and safely allowing any value as a key.

![Map offers real advantages over a plain object for key value storage](../images/js-map-m21/1789457296757-601904108.png)

*Choosing between them depends on what those specific advantages matter for*

| Aspect | Plain Object | Map |
|---|---|---|
| Key types | strings and symbols only | any value at all |
| Size | requires Object.keys(obj).length | a direct size property |
| Iteration order | mostly reliable but with edge cases | always reliably insertion order |

---

## 4. Any Value Can Be A Map Key

Unlike a plain object which converts every key into a string a Map key can be an object a function or even a value like NaN without any conversion happening at all.

![A Map key can be literally any value](../images/js-map-m21/1789457297326-184239048.png)

*Objects functions and NaN all work correctly as real Map keys*

```javascript
let objKey = { id: 1 };
let map = new Map();
map.set(objKey, "associated value");
console.log(map.get(objKey));
console.log(map.get({ id: 1 })); // undefined, a genuinely different object
```

---

## 5. Iterating Over A Map

A Map is directly iterable which lets a for of loop walk through every key value pair in the exact order they were originally inserted.

```javascript
let inventory = new Map([["apples", 5], ["bananas", 3]]);
for (let [item, count] of inventory) {
    console.log(item, count);
}
```

> **The size Property Is Always Accurate**
> 
> A Map's size property directly reports how many entries currently exist which avoids the manual counting a plain object would otherwise require through Object.keys.

---

## 6. Removing Entries

delete removes one specific entry by its key while clear removes every entry from the map all at once.

```javascript
let map = new Map([["a", 1], ["b", 2]]);
map.delete("a");
console.log(map.size);
map.clear();
console.log(map.size);
```

> 💡 **An Analogy For Map**
> 
> Map is like a proper filing cabinet with labeled dividers accepting any kind of label rather than a plain box where every label first has to be rewritten as plain text. Both hold things by a key but Map is far more flexible about what that key can actually be.

---

## 7. Converting Between Map And Array

Array.from converts a Map's entries into an array of key value pairs and passing an array of pairs into the Map constructor builds a Map right back from that same shape.

```javascript
let map = new Map([["a", 1], ["b", 2]]);
let asArray = Array.from(map);
console.log(asArray);
let rebuilt = new Map(asArray);
console.log(rebuilt.get("a"));
```

---

## 8. A Quick Reference Table

| Method Or Property | Purpose |
|---|---|
| set(key and value) | adds or updates an entry |
| get(key) | reads the value for a given key |
| has(key) | checks whether a key currently exists |
| size | reports the current number of entries directly |

---

## 9. Common Mistakes

- Confusing the Map data structure with Array.prototype.map
- Reaching for a plain object when Map's real advantages would fit better
- Forgetting Map preserves any key's actual type without converting it to a string
- Using Object.keys style patterns instead of Map's own direct size property

---

## 10. Key Takeaways

- Map is a key value collection completely unrelated to Array's map method
- Any value including an object or function can be used as a Map key
- Map offers real advantages over a plain object like reliable order and a size property
- A Map is directly iterable in insertion order using for of
- delete and clear remove one entry or every entry respectively

