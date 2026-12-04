# Parameters and Arguments

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-parameters-arguments

Every function that does anything useful needs a way to receive information from whoever calls it. That's the entire job of parameters and arguments and the two words get used almost interchangeably in casual conversation.

They actually mean two different things though and knowing the difference makes the rest of this topic including default handling and the arguments object much easier to follow.

![A parameter versus an argument](../images/js-parameters-arguments/1789280627544-943919356.png)

*One is the placeholder written into the function and the other is the real value handed over at call time*

---

## 1. Parameters Versus Arguments

A parameter is the name listed in a function's definition. An argument is the actual value supplied when the function is called.

> 💡 **What Is A Parameter?**
> 
> A parameter is a named placeholder that a function declares it will accept and it only ever exists as a variable name inside the function's own body. The word argument is reserved specifically for the real value passed in at the moment a function is actually called.

```javascript
function greet(name) { // name is the parameter
    console.log("Hello " + name);
}

greet("Asha"); // "Asha" is the argument
```

---

## 2. A Function Can Take Many Parameters

Parameters are separated by commas in the definition and arguments line up with them in the same order they were listed.

```javascript
function introduce(firstName, lastName, age) {
    console.log(firstName + " " + lastName + " is " + age);
}

introduce("Raj", "Sharma", 30);
```

---

## 3. What Happens When The Counts Don't Match

JavaScript doesn't require the number of arguments to match the number of parameters at all. Extra arguments beyond the last parameter are simply ignored unless the function collects them explicitly. Missing arguments leave their parameter set to undefined.

![A mismatch between arguments and parameters doesn't throw an error](../images/js-parameters-arguments/1789280628419-309576427.png)

*JavaScript is far more forgiving here than many other languages*

```javascript
function add(a, b) {
    console.log(a, b);
}

add(5);        // 5 undefined
add(5, 10, 15); // 5 10, the 15 is just dropped
```

---

## 4. The arguments Object

Every regular function automatically gets access to a special array like object called arguments that holds every value passed in regardless of how many parameters were declared.

![The arguments object only exists inside regular functions](../images/js-parameters-arguments/1789280629069-733764412.png)

*Arrow functions have no arguments object of their own at all*

```javascript
function sumAll() {
    let total = 0;
    for (let i = 0; i < arguments.length; i++) {
        total += arguments[i];
    }
    return total;
}

console.log(sumAll(1, 2, 3, 4)); // 10
```

> **arguments is not a real array**
> 
> It looks and behaves a lot like an array with a length property and index access but it doesn't have array methods like map or filter built in so converting it with Array.from is common when those methods are needed.

---

## 5. Arrow Functions Don't Have Their Own arguments

An arrow function has no arguments object of its own. Trying to use arguments inside one either throws an error or reaches out to a surrounding regular function's arguments instead.

```javascript
const sumAll = (...nums) => {
    return nums.reduce((total, n) => total + n, 0);
};

console.log(sumAll(1, 2, 3)); // 6
```

> 💡 **An Analogy For Parameters And Arguments**
> 
> A parameter is like a labeled slot on a form that says enter your age here before anyone has actually filled anything in. An argument is the number someone actually writes into that slot once the form is filled out and handed over.

---

## 6. How Arguments Are Passed

A primitive value like a number or string is copied into the function so changing it inside doesn't affect the original. An object or array argument passes a reference so changing a property on it inside the function does affect the original object.

![Copies versus shared references](../images/js-parameters-arguments/1789280629735-919039979.png)

*This is exactly the same rule that applies to variable assignment in general and not something unique to function calls*

```javascript
function addOne(num) {
    num = num + 1;
}
let x = 5;
addOne(x);
console.log(x); // still 5, num was a copy

function addProperty(obj) {
    obj.active = true;
}
let user = { name: "Asha" };
addProperty(user);
console.log(user); // { name: 'Asha', active: true }, the same object was changed
```

---

## 7. Naming Parameters Clearly

A parameter name should describe what the value represents rather than something generic like x or data. Reading a function's signature should give a good guess at what arguments it expects without needing to open the body at all.

```javascript
// unclear
function process(a, b, c) { }

// clear
function calculateInvoice(price, taxRate, discount) { }
```

| Weak Name | Stronger Name |
|---|---|
| data | userProfile |
| val | temperatureInCelsius |
| cb | onSuccess |

---

## 8. A Worked Example Putting It Together

A small function calculating a discounted price shows named parameters and the arguments object working side by side.

```javascript
function applyDiscount(price, discountPercent) {
    console.log("Received", arguments.length, "arguments");
    let discountAmount = price * (discountPercent / 100);
    return price - discountAmount;
}

console.log(applyDiscount(200, 25)); // 150
```

---

## 9. Common Mistakes

- Assuming an object passed into a function is automatically protected from changes
- Trying to use the arguments object inside an arrow function
- Passing arguments in the wrong order and having them land in the wrong parameters
- Forgetting that a missing argument silently becomes undefined instead of throwing an error

---

## 10. Key Takeaways

- A parameter is the placeholder name in a function's definition while an argument is the real value passed at call time
- Extra arguments are ignored and missing ones become undefined rather than causing an error
- Regular functions get an automatic arguments object while arrow functions do not
- Primitive arguments are copied but object and array arguments share a reference with the original

