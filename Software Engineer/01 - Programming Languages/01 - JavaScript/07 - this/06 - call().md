# call()

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-call

Every this rule covered so far in this module has been about how this gets decided automatically based on the shape of a function call.

call is the first tool in this module that lets you override that entirely and explicitly choose this yourself no matter how the function would normally have been called.

![call runs a function immediately with a chosen this](../images/js-call/1789291243181-528566404.png)

*This is the most direct way to control this in the whole language*

---

## 1. What call Actually Does

call is a method available on every function that runs that function immediately while explicitly setting what this should be for that one specific call.

> 💡 **What Is call?**
> 
> call is a built in method on every function that invokes it right away with a chosen this value passed as its first argument followed by any other arguments the function itself needs listed individually one after another.

---

## 2. A Basic Example

Calling a plain function through call and passing an object as this shows the core idea clearly.

```javascript
function greet() {
    console.log("Hello, I'm " + this.name);
}

let user = { name: "Asha" };
greet.call(user); // Hello I'm Asha
```

---

## 3. Passing Arguments Through call

Everything after call's first argument gets passed to the function individually one argument at a time exactly like calling the function normally would.

![The this argument and the regular arguments sit side by side](../images/js-call/1789291244215-755765117.png)

*call keeps the familiar comma separated argument style*

```javascript
function greet(greeting) {
    console.log(greeting + ", I'm " + this.name);
}

let user = { name: "Asha" };
greet.call(user, "Hi"); // Hi, I'm Asha
```

---

## 4. Borrowing A Method From Another Object

call lets one object temporarily use a method that actually belongs to a completely different object without needing to copy that method over first.

![Borrowing behavior without duplicating it](../images/js-call/1789291245016-120968383.png)

*The method itself never actually moves between the objects*

```javascript
let userA = {
    name: "Asha",
    greet: function() {
        console.log("Hello, I'm " + this.name);
    }
};

let userB = { name: "Raj" };

userA.greet.call(userB); // Hello I'm Raj, borrowed userA's method
```

---

## 5. Fixing A Detached Method's Lost this

A method copied out of its object and called plainly loses its connection to that object entirely which is a problem covered earlier in this module and call is one direct way to force the correct this back for a single run.

![call solves the exact detached method problem from earlier](../images/js-call/1789291245648-523381275.png)

*It provides a direct manual fix for that exact scenario*

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log(this.name);
    }
};

let greetFn = user.greet;
greetFn.call(user); // Asha, this was forced back through call
```

> **This is a manual fix rather than a permanent one**
> 
> call only fixes this for that one specific call. Using the borrowed function again later without call still loses its connection to the original object and that's exactly the gap bind covered in the next topic is designed to close permanently.

---

## 6. Using call For Built In Array Like Objects

call is a classic way to borrow real array methods for array like objects that aren't actual arrays such as the arguments object covered back in an earlier module.

```javascript
function sumAll() {
    let numbersArray = Array.prototype.slice.call(arguments);
    return numbersArray.reduce((total, n) => total + n, 0);
}

console.log(sumAll(1, 2, 3)); // 6
```

---

## 7. call With No Arguments Passed For this

Calling call with no first argument or with undefined or null leaves this defaulting to whatever a plain call would normally give it in the current mode.

```javascript
function showThis() {
    "use strict";
    console.log(this);
}

showThis.call(); // undefined, same as a plain call in strict mode
```

> 💡 **An Analogy For call**
> 
> call is like handing someone a temporary visitor badge that lets them walk through a door as if they belonged there but only for this one specific trip through the building. Once that trip ends the badge no longer applies unless it's handed over again for the next one.

---

## 8. A Quick Preview Of apply And bind

call is one of three related tools covered across this module for controlling this explicitly and each solves a slightly different version of the same underlying problem.

| Method | Arguments Format | Runs Immediately? |
|---|---|---|
| call | Listed individually one after another | Yes |
| apply | Passed together as a single array | Yes |
| bind | Listed individually one after another | No since it returns a new function for later |

---

## 9. Common Mistakes

- Forgetting that call runs the function immediately rather than returning a new function to call later
- Passing an array as the second argument instead of listing individual arguments the way call actually expects
- Assuming call permanently fixes a detached method's this rather than only for that one specific call
- Reaching for call when the function is already being called correctly as a normal method

---

## 10. Key Takeaways

- call runs a function immediately with an explicitly chosen this passed as its first argument
- Arguments after that first one get passed to the function individually just like a normal call
- call lets one object borrow a method that actually belongs to a different object
- call only fixes this for that one specific call and doesn't permanently attach it
- call is a classic way to borrow real array methods for array like objects

