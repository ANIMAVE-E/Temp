# Callbacks

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-callbacks

The previous topic introduced asynchronous code in general terms without showing the actual mechanism JavaScript uses to run something once a task finishes.

A callback is that mechanism since it's simply a function passed into another function specifically so it can be called later once the right moment arrives.

![A callback is a function handed to another function](../images/js-callbacks/1789450408732-707839994.png)

*It gets called back later at the appropriate moment*

---

## 1. What A Callback Actually Is

A callback is nothing more than a regular function passed as an argument to another function which then decides exactly when to call it.

> 💡 **What Is A Callback?**
> 
> A callback is a function passed into another function as an argument so that the receiving function can invoke it at the appropriate time. Callbacks are not a special syntax feature since functions in JavaScript are already values that can be passed around like any other.

```javascript
function greet(name, callback) {
    let message = "Hello " + name;
    callback(message);
}
greet("Maya", (message) => {
    console.log(message);
});
```

---

## 2. Synchronous Callbacks

Not every callback is asynchronous since many run immediately and finish before the outer function itself even returns as seen throughout the array methods covered earlier in this course.

![forEach calls its callback immediately for each item](../images/js-callbacks/1789450409565-647438679.png)

*The whole call finishes before forEach itself returns*

```javascript
[1, 2, 3].forEach((num) => {
    console.log("processing", num);
});
console.log("forEach already finished by the time this runs");
```

---

## 3. Asynchronous Callbacks

An asynchronous callback is scheduled to run later once some outside event finishes such as a timer expiring or a network response finally arriving.

![setTimeout schedules its callback for later](../images/js-callbacks/1789450410416-980187883.png)

*The surrounding code keeps running without waiting for it*

```javascript
console.log("before");
setTimeout(() => {
    console.log("callback ran after the delay");
}, 10);
console.log("after");
// logs before then after then callback ran after the delay
```

---

## 4. The Error First Callback Pattern

Node's built in APIs almost always call a callback with an error as the first argument and the actual result as the second so failure can always be checked in exactly the same place.

![err comes first and data comes second by convention](../images/js-callbacks/1789450411149-715211500.png)

*This pattern shows up constantly throughout Node's core APIs*

```javascript
function fetchUser(id, callback) {
    if (id < 0) {
        callback(new Error("invalid id"));
        return;
    }
    callback(null, { id, name: "Maya" });
}
fetchUser(-1, (err, user) => {
    if (err) {
        console.log("failed:", err.message);
    } else {
        console.log("got user:", user);
    }
});
fetchUser(1, (err, user) => {
    if (err) {
        console.log("failed:", err.message);
    } else {
        console.log("got user:", user);
    }
});
```

---

## 5. Callbacks Let Functions Stay Generic

Accepting a callback lets one function support many different behaviors without needing to know in advance exactly what the caller wants done with its result.

```javascript
function processArray(arr, callback) {
    let result = [];
    for (let item of arr) {
        result.push(callback(item));
    }
    return result;
}
console.log(processArray([1, 2, 3], (n) => n * 2));
console.log(processArray([1, 2, 3], (n) => n * n));
```

> 💡 **An Analogy For Callbacks**
> 
> A callback is like leaving your number with a restaurant instead of waiting by the door for your table. You're free to do other things and the restaurant simply calls you back the moment it's actually ready.

---

## 6. Callbacks Inside Callbacks

A callback can itself start another asynchronous operation with its own callback and this nesting is exactly what eventually grows into the callback hell problem covered in the very next topic.

```javascript
function step1(callback) {
    setTimeout(() => callback("step one done"), 5);
}
function step2(input, callback) {
    setTimeout(() => callback(input + " then step two done"), 5);
}
step1((result1) => {
    step2(result1, (result2) => {
        console.log(result2);
    });
});
```

---

## 7. Losing This Inside A Regular Function Callback

A regular function passed as a callback doesn't automatically keep the this value from where it was defined which often surprises anyone expecting it to behave like a normal method call.

```javascript
const counter = {
    value: 0,
    increment() {
        setTimeout(function () {
            console.log(this === undefined || this === global);
        }, 5);
    }
};
counter.increment(); // logs true since a regular function callback loses this
```

An arrow function callback avoids this entirely since it never has its own this and instead keeps whatever this was in the surrounding scope where it was written.

```javascript
const counter = {
    value: 5,
    increment() {
        setTimeout(() => {
            console.log(this.value);
        }, 5);
    }
};
counter.increment(); // logs 5 since the arrow function keeps the outer this
```

---

## 8. A Quick Reference Table

| Kind Of Callback | Example |
|---|---|
| Synchronous | the callback passed to Array.forEach or Array.map |
| Asynchronous | the callback passed to setTimeout or fs.readFile |
| Error first | the callback convention used throughout Node's core APIs |

---

## 9. Common Mistakes

- Forgetting to check the error argument first in an error first callback
- Assuming every callback runs asynchronously when many run immediately
- Calling a callback more than once by accident inside the same function
- Nesting callbacks so deeply the code becomes difficult to read and maintain

---

## 10. Key Takeaways

- A callback is simply a function passed into another function to be called later
- Some callbacks run synchronously while others run asynchronously
- Node's built in APIs commonly follow the error first callback pattern
- Callbacks let a function stay generic without knowing exactly what the caller wants done
- Deeply nested callbacks are the exact problem the next topic addresses directly

