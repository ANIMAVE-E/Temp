# Object Properties

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-object-properties

Creating an object is only step one. Reading and changing and removing the properties inside it is what you'll spend most of your actual time doing.

This topic covers both ways to reach into an object's properties along with adding new ones and deleting existing ones and reaching into properties nested several levels deep.

![Two ways to reach the same property](../images/js-object-properties/1789283376716-464829223.png)

*Each notation fits a different situation depending on what the key looks like*

---

## 1. Dot Notation

> 💡 **What Is A Property?**
> 
> A property is a single key and value pair stored on an object. The key names the property and the value is whatever data or function sits behind that name and accessing a property just means reaching in to read or change that value.

Dot notation reaches a property by writing the object's name followed by a period and the property's key directly.

```javascript
let user = {
    name: "Asha",
    age: 28
};

console.log(user.name); // Asha
console.log(user.age);  // 28
```

---

## 2. Bracket Notation

Bracket notation reaches a property using a string inside square brackets instead and this becomes essential whenever the key comes from a variable or isn't a valid identifier on its own.

```javascript
let user = {
    name: "Asha",
    "favorite color": "blue"
};

console.log(user["name"]);           // Asha
console.log(user["favorite color"]); // blue, dot notation can't handle the space here
```

---

## 3. Using A Variable As The Key

Bracket notation lets a variable decide which property gets accessed at runtime and that's something dot notation simply cannot do at all.

```javascript
let user = { name: "Asha", age: 28 };
let key = "name";

console.log(user[key]);  // Asha, key's value decides which property
console.log(user.key);   // undefined, dot notation treats key as a literal property name
```

> **This distinction trips up a lot of beginners**
> 
> user.key looks for a literal property called key while user[key] looks up whatever string is currently stored inside the key variable and those are two completely different lookups.

---

## 4. Adding A New Property

Assigning a value to a key that doesn't exist yet on an object simply creates it on the spot.

![Properties can be added or removed at any time](../images/js-object-properties/1789283377622-863153887.png)

*An object's shape is never fixed once it's been created*

```javascript
let user = { name: "Asha" };
user.age = 28;
user["active"] = true;

console.log(user); // { name: 'Asha', age: 28, active: true }
```

---

## 5. Updating An Existing Property

Assigning to a key that already exists simply overwrites whatever value was there before.

```javascript
let user = { age: 28 };
user.age = 29;

console.log(user.age); // 29
```

---

## 6. Deleting A Property

The delete keyword removes a property from an object entirely rather than just setting it to undefined.

```javascript
let user = { name: "Asha", age: 28 };
delete user.age;

console.log(user);          // { name: 'Asha' }
console.log(user.age);      // undefined
console.log("age" in user); // false, the key is truly gone
```

---

## 7. Checking Whether A Property Exists

Reading a missing property directly just returns undefined quietly and that isn't always reliable if a property genuinely holds undefined as its actual value on purpose. The in operator checks for the key's real existence instead.

![Two different questions that sound similar](../images/js-object-properties/1789283378239-353164308.png)

*Reading a value and checking for existence answer slightly different questions*

```javascript
let user = { name: "Asha", nickname: undefined };

console.log(user.nickname);      // undefined
console.log("nickname" in user); // true, the key genuinely exists
console.log("age" in user);      // false, this key was never set at all
```

> 💡 **An Analogy For The in Operator**
> 
> Reading a missing property is like checking a mailbox and finding it empty and that could mean nobody owns that mailbox or it could just mean nothing arrived today. The in operator is like checking the building directory instead to confirm whether that mailbox actually exists at all regardless of what's currently inside it.

---

## 8. Reaching Into Nested Objects

A property whose value is itself another object can be reached by chaining dots or brackets one level at a time.

![Chaining access one level at a time](../images/js-object-properties/1789283378861-2537075.png)

*Each additional dot or bracket steps one level deeper into the structure*

```javascript
let user = {
    name: "Asha",
    address: {
        city: "Mumbai",
        zip: "400001"
    }
};

console.log(user.address.city);    // Mumbai
console.log(user["address"]["zip"]); // 400001
```

---

## 9. Getting All Keys Or All Values

Object.keys and Object.values pull out an array of just the keys or just the values from an object which is useful whenever you need to loop over everything it contains.

| Method | Returns |
|---|---|
| Object.keys(obj) | An array of every key on the object |
| Object.values(obj) | An array of every value on the object |
| Object.entries(obj) | An array of key value pairs as small arrays |

```javascript
let user = { name: "Asha", age: 28 };

console.log(Object.keys(user));   // [ 'name', 'age' ]
console.log(Object.values(user)); // [ 'Asha', 28 ]
```

---

## 10. Common Mistakes

- Using dot notation with a variable and expecting it to read the variable's value instead of a literal key
- Assuming a missing property throws an error rather than quietly returning undefined
- Confusing reading undefined from a property with the property not existing at all
- Forgetting bracket notation is required for a key containing spaces or starting with a number

---

## 11. Key Takeaways

- Dot notation is short and clear for a fixed known key while bracket notation handles variables and unusual keys
- Assigning to a new key adds a property and assigning to an existing key updates it
- delete removes a property entirely rather than just setting it to undefined
- The in operator checks whether a key genuinely exists rather than relying on reading its value
- Nested objects are reached by chaining dot or bracket access one level at a time

