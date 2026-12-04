# Set

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-set

Map in the previous topic stores key value pairs while enforcing nothing about whether values themselves repeat.

Set takes a different approach entirely since it's a collection specifically enforcing that every value it holds stays genuinely unique.

![Set is a collection of unique values with no duplicates allowed](../images/js-set/1789457351378-600266822.png)

*This single defining trait shapes every other Set behavior*

---

## 1. What A Set Actually Is

A Set stores a collection of values where each one can only appear once and adding a value that's already present simply has no effect at all.

> 💡 **What Is Set?**
> 
> Set is a built in collection storing unique values where duplicates are automatically ignored. Adding a value already present in the set simply does nothing which makes Set naturally useful for deduplication and fast membership checks.

---

## 2. Basic Operations

add inserts a value has checks whether a value is currently a member and delete removes one specific value from the set.

```javascript
let tags = new Set();
tags.add("javascript");
tags.add("javascript"); // ignored since it's already present
tags.add("typescript");
console.log(tags.size);
console.log(tags.has("javascript"));
```

---

## 3. Duplicates Are Automatically Ignored

Attempting to add a value that's already a member of the set doesn't throw an error or cause any visible effect since the operation simply does nothing at all.

![Adding an already present value simply does nothing](../images/js-set/1789457352342-900392492.png)

*No error is thrown and the set's contents stay exactly the same*

---

## 4. Deduplicating An Array

Passing an array directly into the Set constructor is a common concise way to remove duplicate values since the resulting set automatically keeps only the unique ones.

![Passing a duplicate filled array into Set removes the duplicates](../images/js-set/1789457352943-474509242.png)

*This is one of the most common practical uses for Set*

```javascript
let numbers = [1, 2, 2, 3, 3, 3, 4];
let unique = [...new Set(numbers)];
console.log(unique);
```

---

## 5. Set Versus Array For Membership Checks

Checking whether a value exists in a Set stays fast regardless of how large the set grows while the same check on an array gets progressively slower as the array's own size increases.

![Set membership checks stay fast at any size](../images/js-set/1789457353493-70862002.png)

*An array's includes check gets progressively slower as it grows*

| Structure | Membership Check Speed |
|---|---|
| Set | stays fast regardless of how many values it holds |
| Array | gets progressively slower as the array grows larger |

---

## 6. Iterating Over A Set

A Set is directly iterable which lets a for of loop walk through every value in the exact order they were originally added.

```javascript
let colors = new Set(["red", "green", "blue"]);
for (let color of colors) {
    console.log(color);
}
```

> **A Set Has No Index Based Access**
> 
> Unlike an array a Set has no way to read a value by numeric position since its values are only ever accessed by iterating or checking membership directly.

---

## 7. A Practical Use Case

Tracking which specific ids have already been processed fits naturally in a Set since checking whether an id was already seen is exactly the fast membership check a Set was designed for.

```javascript
let seenIds = new Set();
function processOnce(id) {
    if (seenIds.has(id)) {
        console.log(id, "already processed, skipping");
        return;
    }
    seenIds.add(id);
    console.log(id, "processing for the first time");
}
processOnce(1);
processOnce(2);
processOnce(1);
```

> 💡 **An Analogy For Set**
> 
> A Set is like a guest list where writing the same name down twice never actually creates two entries. Checking whether a specific name is already on the list is quick regardless of how long that list eventually grows.

---

## 8. A Quick Reference Table

| Method Or Property | Purpose |
|---|---|
| add(value) | adds a value ignoring it if already present |
| has(value) | checks whether a value is currently a member |
| delete(value) | removes a specific value from the set |
| size | reports the current number of unique values directly |

---

## 9. Common Mistakes

- Trying to access a Set value by numeric index the way an array allows
- Forgetting adding a duplicate value simply has no effect rather than throwing an error
- Using an array for a membership check heavy task where Set would perform far better
- Assuming two objects with identical content count as the same Set value

---

## 10. Key Takeaways

- Set stores a collection of values where each one can only appear once
- Adding an already present value simply has no effect at all
- Passing an array into the Set constructor is a common way to deduplicate it
- Set membership checks stay fast regardless of how large the set grows
- A Set is directly iterable in insertion order but has no index based access

