# bind()

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-bind

call and apply both run a function immediately with a chosen this but earlier in this module a note pointed out that fix only lasts for that one specific call.

bind solves that exact limitation by producing a brand new function with this permanently locked in and ready to be called correctly as many times as needed later on.

![bind returns a function instead of running one](../images/js-bind/1789291544953-832861587.png)

*This single difference is what makes bind so different from call and apply*

---

## 1. What bind Actually Does

bind creates and returns a brand new function that whenever it's eventually called always runs the original function with this permanently set to whatever was passed into bind.

> 💡 **What Is bind?**
> 
> bind is a built in method on every function that returns a new function permanently tied to a chosen this value. Unlike call and apply it does not run the original function right away and only prepares a new version of it for later.

---

## 2. A Basic Example

Binding a function to an object and calling the result later shows the core idea clearly.

```javascript
function greet() {
    console.log("Hello, I'm " + this.name);
}

let user = { name: "Asha" };
let boundGreet = greet.bind(user);

boundGreet(); // Hello I'm Asha, this stays locked even called plainly
```

---

## 3. bind Versus call And apply

call and apply both run the function immediately while bind hands back a new function to run whenever you're ready and that's the single defining difference between bind and its two close relatives.

![Immediate execution versus a saved for later function](../images/js-bind/1789291546003-543628492.png)

*This difference decides which of the three tools actually fits a given situation*

---

## 4. Permanently Fixing A Detached Method

bind is the permanent fix for the detached method problem covered earlier in this module and produces a version that keeps its correct this no matter how it ends up being called afterward.

![A lasting solution instead of a one time patch](../images/js-bind/1789291546602-115443857.png)

*This is exactly the gap call left open now closed for good*

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log(this.name);
    }
};

let detachedGreet = user.greet;
let fixedGreet = user.greet.bind(user);

// detachedGreet(); // would throw or log undefined, this is lost
fixedGreet(); // Asha, permanently locked to user
```

---

## 5. Using bind With Callbacks

Passing a bound version of a method into setTimeout or an event listener keeps that method's this intact even though it's being called plainly by whatever system eventually invokes it.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log("Hello, I'm " + this.name);
    }
};

setTimeout(user.greet.bind(user), 0); // Hello I'm Asha, this survives the callback
```

> **Arrow functions solve a similar problem differently**
> 
> An arrow function nested inside a method naturally keeps that method's this without needing bind at all so bind tends to matter most for regular functions passed around as standalone callbacks.

---

## 6. Pre Filling Arguments With Partial Application

bind can also lock in some of a function's arguments alongside this and produces a specialized version of the original function that only needs whatever arguments weren't already filled in.

![bind does more than just fix this](../images/js-bind/1789291547218-116794532.png)

*Locking in arguments this way is often called partial application*

```javascript
function multiply(a, b) {
    return a * b;
}

let double = multiply.bind(null, 2); // locks in a as 2
console.log(double(5)); // 10, only b needed now
```

---

## 7. A Bound Function Cannot Be Rebound

Once a function has been bound calling bind or call or apply on the result again has no effect on changing this any further since the original binding always takes priority.

```javascript
function showThis() {
    console.log(this.name);
}

let userA = { name: "Asha" };
let userB = { name: "Raj" };

let boundToA = showThis.bind(userA);
boundToA.call(userB); // Asha, still bound to userA regardless
```

> 💡 **An Analogy For bind**
> 
> call is like sending someone through a door once with a temporary visitor badge for that single trip. bind is like permanently reissuing their badge so every future trip through that door automatically works the same correct way without needing a new badge each time.

---

## 8. A Bound Function's Name

A function produced by bind carries a name prefixed with bound which is a small detail that can help while reading a stack trace or debugging which functions in a codebase have actually been bound.

```javascript
function greet() {}
let boundGreet = greet.bind({});

console.log(boundGreet.name); // bound greet
```

---

## 9. call apply And bind Compared

| Method | Runs Immediately? | Argument Style | Main Use |
|---|---|---|---|
| call | Yes | Listed individually | A one time this override |
| apply | Yes | Bundled into an array | A one time this override with array based arguments |
| bind | No | Listed individually | A permanently fixed this for later use |

---

## 10. Common Mistakes

- Calling the result of bind immediately when the whole point was to save it for later
- Expecting call or apply to override a this that was already locked in through bind
- Reaching for bind constantly when an arrow function would already solve the same nested this problem more simply
- Forgetting that a bound function still accepts additional arguments beyond any partially applied ones

---

## 11. Key Takeaways

- bind returns a new function with this permanently locked in rather than running the original immediately
- It's the lasting fix for a detached method's lost this rather than a one time patch like call
- A bound function keeps working correctly as a callback even when called plainly later
- bind can also pre fill some of a function's arguments through partial application
- Once bound a function's this cannot be changed again by call or apply or another bind

