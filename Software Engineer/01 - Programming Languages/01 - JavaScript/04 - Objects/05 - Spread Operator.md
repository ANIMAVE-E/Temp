# Spread Operator

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-spread-operator

Rest syntax gathers separate values together into one array or object. The spread operator does the reverse and takes that one array or object apart back into individual values.

They share the exact same three dot symbol which trips a lot of people up at first so this topic focuses specifically on spread and everything it unlocks for copying and combining and passing data around.

![Spread expands while rest collects](../images/js-spread-operator/1789283637634-293710475.png)

*Same three dots but two opposite jobs depending entirely on where they show up*

---

## 1. What The Spread Operator Actually Is

The spread operator uses three dots to expand an array or an object out into its individual elements or properties wherever it's used.

> 💡 **What Is The Spread Operator?**
> 
> The spread operator is three dots placed in front of an array or object that unpacks its contents into whatever context it appears in whether that's a new array literal or a new object literal or a list of function arguments. It always expands a collection rather than gathering one together.

---

## 2. Spreading An Array Into A New Array

Placing three dots before an array inside a new array literal copies each of its elements into that new array.

![A genuine copy rather than a shared reference](../images/js-spread-operator/1789283638475-940234302.png)

*Changing the new array afterward never touches the original one*

```javascript
let original = [1, 2, 3];
let copy = [...original];

copy.push(4);
console.log(original); // [1, 2, 3], untouched
console.log(copy);     // [1, 2, 3, 4]
```

---

## 3. Combining Multiple Arrays

Spreading more than one array into the same array literal merges them together in whatever order they're listed.

```javascript
let fruits = ["apple", "banana"];
let vegetables = ["carrot", "potato"];
let food = [...fruits, ...vegetables];

console.log(food); // [ 'apple', 'banana', 'carrot', 'potato' ]
```

---

## 4. Spreading An Object Into A New Object

The same three dot syntax works on objects too and copies every property into a fresh object.

![Copying and combining objects the same way](../images/js-spread-operator/1789283639092-391337260.png)

*Later properties in the literal always override earlier spread ones with the same key*

```javascript
let user = { name: "Asha", age: 28 };
let updatedUser = { ...user, age: 29 };

console.log(user);        // { name: 'Asha', age: 28 }, untouched
console.log(updatedUser); // { name: 'Asha', age: 29 }, age was overridden
```

---

## 5. Spreading Into Function Arguments

Spreading an array while calling a function passes each of its elements in as a separate individual argument instead of one single array argument.

![Turning an array into a matching set of arguments](../images/js-spread-operator/1789283639726-979545406.png)

*This is especially handy with functions that expect several separate values rather than one array*

```javascript
function add(a, b, c) {
    return a + b + c;
}

let numbers = [1, 2, 3];
console.log(add(...numbers)); // 6
```

---

## 6. Spreading A String

A string can be spread too since it behaves like an array of its individual characters and that becomes handy for quickly turning a string into a real array.

```javascript
let letters = [..."cat"];
console.log(letters); // [ 'c', 'a', 't' ]
```

---

## 7. Spread Only Copies One Level Deep

A spread copy is shallow so a nested object or array inside the copy still points back to the exact same nested object as the original.

```javascript
let original = { name: "Asha", address: { city: "Mumbai" } };
let copy = { ...original };

copy.address.city = "Delhi";
console.log(original.address.city); // Delhi, the nested object was shared, not copied
```

> **This is the same shallow versus deep distinction worth remembering**
> 
> Only the top level of an object or array actually gets copied by spread while anything nested inside stays shared between the original and the copy unless it's spread separately too.

---

## 8. Spread Versus Rest At A Glance

> 💡 **An Analogy For Spread**
> 
> Rest is like sweeping loose items on a table into one single box. Spread is the opposite and tips a box back out onto the table so every item sits there separately again ready to be picked up individually.

| Syntax Position | What Three Dots Mean There |
|---|---|
| Inside a function parameter list | Rest since it gathers arguments into an array |
| Inside a new array or object literal | Spread since it expands a collection into individual pieces |
| Inside a function call's arguments | Spread since it turns an array into separate arguments |

---

## 9. Common Mistakes

- Confusing rest and spread just because they share the same three dot symbol
- Assuming spread creates a fully deep copy when it only copies the top level
- Forgetting that a property listed after a spread overrides whatever the spread already set for that same key
- Spreading a large array into function arguments without considering how many arguments that actually produces

---

## 10. Key Takeaways

- The spread operator expands an array or object into its individual elements or properties
- Spreading into a new array or object literal produces a genuine copy rather than a shared reference
- Spreading into a function call turns an array's elements into separate individual arguments
- A spread copy is shallow so nested objects or arrays inside it remain shared with the original
- Rest and spread use identical syntax but perform exactly opposite jobs depending on where they appear

