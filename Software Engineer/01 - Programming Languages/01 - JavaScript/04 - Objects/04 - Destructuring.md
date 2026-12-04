# Destructuring

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-destructuring

Pulling several values out of an object or an array used to mean writing one assignment line per value and that got repetitive fast on anything with more than a couple of fields.

Destructuring solves exactly that by letting you unpack multiple values in one single statement and this topic covers how it works for both objects and arrays along with a handful of useful variations.

![Unpacking values in a single step](../images/js-destructuring/1789283545694-632706059.png)

*This is the core idea behind every form of destructuring covered in this topic*

---

## 1. What Destructuring Actually Is

Destructuring is a syntax that unpacks values from an object or an array directly into their own variables in a single statement.

> 💡 **What Is Destructuring?**
> 
> Destructuring is a pattern matching syntax that extracts values out of an object or array and assigns them straight to variables based on either a key name or a position. It replaces writing a separate assignment line for every single value you need.

---

## 2. Object Destructuring

Wrapping variable names in curly braces on the left side of an assignment pulls out object properties that share those exact same names.

![Matching by property name](../images/js-destructuring/1789283546525-300294120.png)

*The variable names inside the braces must match the object's actual keys*

```javascript
let user = { name: "Asha", age: 28 };
let { name, age } = user;

console.log(name); // Asha
console.log(age);  // 28
```

---

## 3. Renaming While Destructuring

A colon after the property name lets you assign that property's value to a variable with a completely different name.

```javascript
let user = { name: "Asha", age: 28 };
let { name: userName, age: userAge } = user;

console.log(userName); // Asha
console.log(userAge);  // 28
```

---

## 4. Default Values While Destructuring

An equals sign after a variable name supplies a fallback value used whenever the matching property is missing from the object entirely.

```javascript
let user = { name: "Asha" };
let { name, role = "member" } = user;

console.log(name); // Asha
console.log(role); // member, role wasn't on user so the default kicked in
```

---

## 5. Array Destructuring

Square brackets on the left side of an assignment pull values out of an array by position rather than by name.

![Matching by position instead of name](../images/js-destructuring/1789283547161-959590566.png)

*Array destructuring cares only about order and completely ignores any property names*

```javascript
let colors = ["red", "green", "blue"];
let [first, second] = colors;

console.log(first);  // red
console.log(second); // green
```

---

## 6. Skipping Values In An Array

Leaving a gap between commas skips over that position entirely without needing to store it in a throwaway variable.

```javascript
let colors = ["red", "green", "blue"];
let [first, , third] = colors;

console.log(first); // red
console.log(third); // blue, green was skipped over
```

---

## 7. Destructuring With Rest

Adding three dots before the final variable collects every remaining item into a fresh array using the same rest syntax covered back in an earlier topic.

```javascript
let numbers = [1, 2, 3, 4, 5];
let [firstNum, ...rest] = numbers;

console.log(firstNum); // 1
console.log(rest);     // [2, 3, 4, 5]
```

> **Rest works with object destructuring too**
> 
> Destructuring an object with a rest pattern collects every property except the ones already named into a brand new object using the exact same rest idea as it does for arrays.

---

## 8. Nested Destructuring

A destructuring pattern can mirror a nested object or array's own shape to pull values out from several levels deep in one single statement.

![Patterns can nest just like the data they're unpacking](../images/js-destructuring/1789283547762-666501293.png)

*This keeps deeply nested access short and readable in a single line*

```javascript
let user = {
    name: "Asha",
    address: {
        city: "Mumbai"
    }
};

let { address: { city } } = user;
console.log(city); // Mumbai
```

---

## 9. Destructuring Function Parameters

A function's parameters can destructure an object argument directly and that saves a separate line just to pull values out at the top of the function body.

```javascript
function greet({ name, age }) {
    console.log("Hello " + name + ", age " + age);
}

greet({ name: "Raj", age: 30 }); // Hello Raj, age 30
```

> 💡 **An Analogy For Destructuring**
> 
> Destructuring is like opening a delivery box and taking exactly the labeled items you need straight into your hands rather than pulling the entire box out and digging through it item by item afterward. Each label tells you precisely which item goes where.

---

## 10. Common Mistakes

- Confusing object destructuring's brace syntax with array destructuring's bracket syntax
- Forgetting that object destructuring matches by property name while array destructuring matches by position
- Destructuring a property that doesn't exist and being surprised by undefined instead of an error
- Overusing deeply nested destructuring patterns until the line becomes harder to read than a few plain property accesses

---

## 11. Key Takeaways

- Destructuring unpacks values from an object or array into variables in one single statement
- Object destructuring matches by property name while array destructuring matches by position
- A destructured variable can be renamed and given a default value at the same time
- Rest syntax inside a destructuring pattern collects everything left over into a new array or object
- A destructuring pattern can nest to match the shape of nested data and can be used directly in function parameters

