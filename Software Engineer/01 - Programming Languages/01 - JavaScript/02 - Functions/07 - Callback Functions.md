# Callback Functions

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-callback-functions

Handing a function to another function as if it were just another piece of data is one of the habits that makes JavaScript feel different from a lot of other languages.

That handed off function is called a callback and understanding it properly unlocks a huge amount of everyday JavaScript from array methods to timers to handling events.

![The basic shape of a callback](../images/js-callback-functions/1789280904382-871246944.png)

*One function decides when a second function should actually run*

---

## 1. What A Callback Actually Is

A callback is simply a function passed into another function so that the outer function can call it at the appropriate moment.

> 💡 **What Is A Callback Function?**
> 
> A callback function is a function given to another function as an argument with the expectation that the receiving function will call it later at a time of its own choosing. Functions being passed around like this is only possible because JavaScript treats functions as regular values.

---

## 2. A First Simple Example

A function that accepts another function and runs it demonstrates the whole idea in its simplest form.

```javascript
function processOrder(callback) {
    console.log("Order processed");
    callback();
}

processOrder(function() {
    console.log("Callback ran after processing");
});
```

---

## 3. Callbacks With Arguments

A callback can accept its own arguments just like any other function and the outer function decides what values to pass in when it finally calls it.

```javascript
function calculate(a, b, callback) {
    let result = a + b;
    callback(result);
}

calculate(3, 4, function(sum) {
    console.log("The sum is " + sum);
});
```

---

## 4. Synchronous Versus Asynchronous Callbacks

A synchronous callback runs right away as part of the same call. An asynchronous callback runs later once something else finishes such as a timer or a network request.

![Two very different timings for the same idea](../images/js-callback-functions/1789280906900-636278677.png)

*The callback pattern itself stays identical even though the timing changes completely*

```javascript
// synchronous, runs immediately
[1, 2, 3].forEach(function(n) {
    console.log(n);
});

// asynchronous, runs after the delay
setTimeout(function() {
    console.log("This runs later");
}, 100);
```

---

## 5. Callbacks In Array Methods

Array methods rely on callbacks constantly since they need a way to know what to do with each individual item.

![The most common home for callbacks in everyday code](../images/js-callback-functions/1789280907688-562822334.png)

*You'll meet these array methods again in much more depth in a later topic*

```javascript
let numbers = [1, 2, 3, 4];

let doubled = numbers.map(function(n) {
    return n * 2;
});

console.log(doubled); // [2, 4, 6, 8]
```

---

## 6. Named Callbacks Versus Anonymous Ones

A callback doesn't have to be written inline as an anonymous function. Passing a named function reference works exactly the same way and often reads more clearly once the callback grows beyond a line or two.

```javascript
function logItem(item) {
    console.log("Item: " + item);
}

["apple", "banana"].forEach(logItem); // reuses logItem as the callback directly
```

> **Pass the function itself and not the result of calling it**
> 
> Writing forEach(logItem) passes the function reference as the callback while writing forEach(logItem()) calls logItem immediately and passes whatever it returns instead which almost never does what you want.

---

## 7. The Error First Callback Pattern

A common convention in older asynchronous code reserves the first callback argument for an error and every argument after it for the actual result.

![A widely used naming convention rather than a language rule](../images/js-callback-functions/1789280908603-216128233.png)

*Checking that first error argument before touching anything else became standard practice for years*

```javascript
function readFileFake(path, callback) {
    let success = true;
    if (success) {
        callback(null, "file contents here");
    } else {
        callback(new Error("File not found"));
    }
}

readFileFake("data.txt", function(error, data) {
    if (error) {
        console.log("Something went wrong");
    } else {
        console.log(data);
    }
});
```

> **This pattern is less common in brand new code today**
> 
> Promises and async and await covered in a later topic replaced a lot of manual error first callbacks but plenty of existing libraries and older codebases still rely on this exact pattern so recognizing it stays useful.

---

## 8. Callback Hell

Nesting callback after callback to handle several dependent steps in a row produces deeply indented code that becomes hard to read and even harder to maintain and developers nicknamed this exact situation callback hell.

```javascript
function step1(callback) { callback(1); }
function step2(value, callback) { callback(value + 1); }
function step3(value, callback) { callback(value + 1); }

step1(function(result1) {
    step2(result1, function(result2) {
        step3(result2, function(result3) {
            console.log("Finally done: " + result3);
        });
    });
});
```

> 💡 **An Analogy For Callback Hell**
> 
> A single callback is like leaving one instruction taped to a door for someone to follow after you leave. Callback hell is more like a chain of instructions each one hidden inside an envelope glued to the back of the previous envelope and by the fourth or fifth layer nobody can tell what's actually happening without unwrapping everything at once.

---

## 9. Common Mistakes

- Calling a callback immediately instead of passing the function reference itself
- Forgetting that an asynchronous callback might not have run yet by the time the next line executes
- Nesting too many callbacks and losing track of the overall flow
- Ignoring the error argument in an error first callback and assuming everything always succeeds

---

## 10. Key Takeaways

- A callback is a function passed into another function to be called later
- A synchronous callback runs immediately while an asynchronous one runs after something else finishes
- Array methods lean heavily on callbacks to process each item individually
- The error first pattern reserves the first callback argument for an error and the rest for the result
- Deeply nested callbacks lead to callback hell which later patterns like promises were built to solve

