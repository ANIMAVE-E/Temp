# Data Types

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-data-types

Every value in JavaScript belongs to some type whether it's a number or a piece of text or something more complex like an object. Knowing exactly which type you're working with is what keeps a program behaving the way you expect.

This topic walks through every type JavaScript actually has and the one big distinction that trips up almost every beginner at some point.

![The full family of JavaScript data types](../images/js-data-types/1789278358226-602542919.png)

*Everything in JavaScript is either a primitive value or an object*

---

## 1. What A Data Type Actually Is

A data type describes what kind of value a variable is holding and what you're allowed to do with it. You can add two numbers together but adding two booleans doesn't mean much. Knowing the type upfront is what tells you which operations actually make sense.

---

## 2. Numbers

JavaScript uses a single number type for both whole numbers and decimals unlike languages such as C++ that split them into int and double and more.

```javascript
let age = 28;
let price = 19.99;
console.log(typeof age); // number
console.log(typeof price); // number
```

> **Watch out for decimal math**
> 
> 0.1 + 0.2 does not equal 0.3 exactly in JavaScript because of how computers store decimals in memory. This is not a JavaScript bug specifically since nearly every language with this kind of number type has the same quirk.

---

## 3. Strings

A string holds text and can be written with single quotes or double quotes or backticks. Backticks additionally let you drop a variable straight into the text without stitching pieces together by hand.

```javascript
let name = "Asha";
let greeting = `Hello, ${name}!`;
console.log(greeting); // Hello, Asha!
```

---

## 4. Booleans

A boolean is either true or false and nothing else. They show up constantly in conditions and comparisons.

```javascript
let isLoggedIn = true;
let hasPermission = false;
console.log(isLoggedIn && hasPermission); // false
```

---

## 5. undefined And null

Both undefined and null represent an absence of a real value but they mean different things. undefined means a variable exists and simply hasn't been given a value yet. null means a value was deliberately set to nothing on purpose.

![undefined versus null](../images/js-data-types/1789278359800-143464497.png)

*One happens automatically when nothing has been assigned yet while the other is a choice you make on purpose*

```javascript
let notYetSet;
console.log(notYetSet); // undefined

let emptyOnPurpose = null;
console.log(emptyOnPurpose); // null
```

---

## 6. bigint And symbol

Two less common primitive types round out the list. bigint handles whole numbers too large for the regular number type to represent accurately. symbol creates a value guaranteed to be unique and is useful mainly for advanced patterns covered much later in this course.

```javascript
const hugeNumber = 9007199254740993n;
console.log(typeof hugeNumber); // bigint

const id = Symbol("id");
console.log(typeof id); // symbol
```

> **You won't reach for these often**
> 
> Most everyday JavaScript never needs bigint or symbol at all. They're worth recognizing when you see them but don't worry about mastering them right now.

---

## 7. Objects As The One Reference Type

Everything that isn't one of the primitives above is an object and that includes plain objects and arrays and even functions. Objects group related data and behavior together under one name.

```javascript
let user = {
    name: "Asha",
    age: 28
};
console.log(typeof user); // object
```

> 💡 **What Is A Primitive?**
> 
> A primitive is a value that stands entirely on its own with nothing else attached to it such as a plain number or a plain string. Objects are the opposite since they're built out of other values grouped together under one name.

---

## 8. Primitive Types Versus Reference Types

This is the single most important distinction in this whole topic. Copying a primitive copies its actual value. Copying an object copies only a reference pointing at the same underlying object so both variables end up sharing it.

```javascript
let a = 5;
let b = a;
b = 10;
console.log(a); // 5, untouched

let obj1 = { count: 5 };
let obj2 = obj1;
obj2.count = 10;
console.log(obj1.count); // 10, obj1 changed too
```

![Copying a primitive versus copying an object](../images/js-data-types/1789278359149-816277171.png)

*A primitive copy is fully independent while an object copy still points at the exact same object*

> 💡 **An Analogy For This**
> 
> Copying a primitive is like writing a number on a sticky note and handing someone a fresh copy of that note. Whatever they scribble on their note never touches yours. Copying an object is like handing someone the address to your house instead. They didn't get their own house. They got directions to the exact same one you live in so anything they change there you'll see too.

---

## 9. Checking A Value's Type With typeof

The typeof operator tells you what type a value actually is and that's useful for debugging or for making a decision based on a value's type.

![What typeof reports for each type](../images/js-data-types/1789278360436-641581811.png)

*Most results are exactly what you'd expect except for one famous exception*

> 💡 **What Is typeof?**
> 
> typeof is an operator you place in front of any value or variable and it hands back a short string naming that value's type such as number or string or boolean.

> **typeof null is object**
> 
> This has been part of JavaScript since its earliest days and fixing it now would break too much existing code across the web so it stays as a quirk everyone eventually has to learn about.

---

## 10. Putting It Together

A small script checking several values in a row shows most of this topic at once.

```javascript
const values = [42, "hello", true, undefined, null, { a: 1 }];

for (const value of values) {
    console.log(value, "->", typeof value);
}
```

---

## 11. Common Mistakes

- Treating undefined and null as if they mean exactly the same thing
- Expecting typeof null to return null instead of the historical object result
- Assuming copying an object gives you an independent copy the way copying a number does
- Reaching for bigint or symbol before actually needing what they specifically solve
- Forgetting that 0.1 plus 0.2 doesn't equal 0.3 exactly because of decimal storage

---

## 12. Key Takeaways

- JavaScript has seven types in total which is six primitives plus objects
- Numbers cover both whole numbers and decimals with a single type
- undefined means nothing was assigned yet while null means empty on purpose
- Objects including arrays and functions are the one reference type in JavaScript
- Copying a primitive copies its value while copying an object copies only a reference to it
- typeof reports a value's type as a string and is a quick way to check what you're working with
- typeof null returning object is a long standing and permanent quirk rather than something you did wrong

