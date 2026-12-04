# every()

*JavaScript › Arrays*

Source: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-every

some already answered whether at least one item in an array meets a condition. Plenty of situations need the opposite kind of check that confirms every single item meets it instead.

every handles exactly that job and this topic covers how it works along with a surprising detail about how it behaves on an empty array.

![every checks whether all items pass](../images/js-every/1789284621536-203897598.png)

*A single failing item is enough to make the whole result false*

---

## 1. What every Actually Does

every tests every item in an array against a callback and returns true only if every single one of them satisfies that condition.

> 💡 **What Is every?**
> 
> every is an array method that checks whether all items in an array satisfy a given condition and returns true only when none of them fail that test. It answers a stricter question than some since some only needs one passing item rather than every single one.

---

## 2. A Basic Example

Checking whether every number in a list is positive shows the core idea clearly.

```javascript
let numbers = [4, 9, 2, 7];
let allPositive = numbers.every(n => n > 0);

console.log(allPositive); // true
```

---

## 3. every Stops At The First Failure

The instant every finds an item that fails the condition it stops checking immediately and returns false rather than continuing through the rest of the array.

![One failure is enough to end the search early](../images/js-every/1789284622402-980618059.png)

*This mirrors the same early stopping behavior seen in some just for the opposite result*

```javascript
let numbers = [4, 9, -2, 7, 3];
let allPositive = numbers.every(n => n > 0);

console.log(allPositive); // false, stopped at -2 without checking 7 or 3
```

---

## 4. every On An Empty Array

Calling every on an empty array returns true and that surprises a lot of people at first since there are no items to check at all.

![A genuinely surprising default](../images/js-every/1789284623317-710097132.png)

*With no items able to fail the condition every considers it automatically satisfied*

```javascript
let empty = [];
console.log(empty.every(n => n > 0)); // true
```

> **This is called vacuous truth**
> 
> A condition applied to zero items is considered true by default in mathematics and logic since there's nothing present that could violate it and JavaScript's every follows that same convention here.

---

## 5. every On Arrays Of Objects

every works naturally on arrays of objects too and is commonly used to confirm that a whole list of records satisfies some required condition.

```javascript
let users = [
    { name: "Asha", verified: true },
    { name: "Raj", verified: true }
];

let allVerified = users.every(user => user.verified);
console.log(allVerified); // true
```

---

## 6. every Versus some

every and some are close relatives that answer opposite ends of the same kind of question since one asks whether all items pass and the other asks whether any single one does.

![Two related questions with very different defaults](../images/js-every/1789284624254-123330989.png)

*Keeping their empty array behavior straight is the part most worth remembering*

```javascript
let numbers = [3, 7, 12];

console.log(numbers.some(n => n > 10));  // true, at least one qualifies
console.log(numbers.every(n => n > 10)); // false, not all of them qualify
```

---

## 7. A Practical Use Case: Form Validation

every is a natural fit for confirming that a whole form is valid before allowing a submission to proceed.

```javascript
let fields = [
    { name: "email", valid: true },
    { name: "password", valid: true }
];

let formIsValid = fields.every(field => field.valid);
if (formIsValid) {
    console.log("Form can be submitted");
}
```

> 💡 **An Analogy For every**
> 
> every is like a teacher checking that every single student in a class passed an exam rather than just checking whether at least one did. Even one failing student is enough to change the answer to the question for the entire class.

---

## 8. every's Callback Also Receives Index And Array

Just like the other array methods covered so far every's callback receives the current index and the full array as extra parameters beyond the item itself.

```javascript
let numbers = [10, 20, 30];
let allLargeAfterFirst = numbers.every((n, index) => index === 0 || n >= 20);

console.log(allLargeAfterFirst); // true
```

---

## 9. Common Mistakes

- Forgetting every returns true on an empty array rather than false
- Confusing every's all must pass requirement with some's only one needs to pass requirement
- Assuming every checks the entire array unconditionally when it actually stops at the first failure
- Writing a manual loop with a flag variable when every already expresses the same logic more clearly

---

## 10. Key Takeaways

- every returns true only if every single item in an array satisfies a given condition
- It stops checking the instant a failing item is found
- every returns true on an empty array due to vacuous truth rather than an empty result meaning nothing to check
- every asks a stricter question than some since it requires all items to pass instead of just one
- every is a natural fit for confirming an entire collection meets some required standard

