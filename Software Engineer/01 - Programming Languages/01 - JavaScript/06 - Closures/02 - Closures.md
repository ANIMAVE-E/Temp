# Closures

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-closures

Every earlier topic in this module built toward one specific idea and this is the topic where it finally comes together.

A closure is exactly what the previous topic previewed: a function that keeps remembering variables from the scope it was created in long after that scope would normally be gone. This topic explains what makes that possible and why it matters so much.

![The core idea behind every closure](../images/js-closures/1789288834785-620779790.png)

*An inner function's memory of its birthplace outlives that birthplace itself*

---

## 1. What A Closure Actually Is

A closure is a function combined with the lexical environment it was created inside and gives that function ongoing access to variables from its enclosing scope.

> 💡 **What Is A Closure?**
> 
> A closure is a function that remembers and can access variables from the scope where it was defined even after that outer scope has finished executing. Every function in JavaScript technically forms a closure over its surrounding scope though the term usually gets used for the interesting cases where that memory actually matters.

---

## 2. A Basic Example

A counter function returning another function shows a closure in its simplest useful form.

```javascript
function makeCounter() {
    let count = 0;

    return function() {
        count++;
        return count;
    };
}

let counter = makeCounter();
console.log(counter()); // 1
console.log(counter()); // 2
console.log(counter()); // 3
```

---

## 3. How This Actually Works

The returned inner function keeps a reference to makeCounter's lexical environment and that reference is exactly what keeps count alive instead of disappearing once makeCounter finishes running.

![A kept reference is what keeps the environment alive](../images/js-closures/1789288835716-756807090.png)

*This connects directly back to the previous topic on lexical environments*

---

## 4. Each Call Creates An Independent Closure

Calling the outer function again creates a completely separate closure with its own private copy of the variables rather than sharing them with earlier calls.

![No sharing happens between separate closures](../images/js-closures/1789288836413-491274135.png)

*Two counters created from the same function never interfere with each other's state*

```javascript
function makeCounter() {
    let count = 0;
    return function() {
        count++;
        return count;
    };
}

let counterA = makeCounter();
let counterB = makeCounter();

console.log(counterA()); // 1
console.log(counterA()); // 2
console.log(counterB()); // 1, a completely separate count
```

---

## 5. Closures Enable Data Privacy

A variable trapped inside a closure can't be reached directly from outside code at all and is only touchable through whatever functions were defined alongside it which creates genuine privacy.

![A variable with no outside door](../images/js-closures/1789288836996-264924526.png)

*The next topic dedicates itself entirely to this exact use case*

```javascript
function makeCounter() {
    let count = 0;
    return {
        increment: function() { count++; return count; },
        reset: function() { count = 0; }
    };
}

let counter = makeCounter();
console.log(counter.increment()); // 1
// console.log(count); // ReferenceError, count is not reachable from out here
```

> **This is a preview of the very next topic**
> 
> Using closures specifically for privacy is common enough that it gets its own dedicated topic right after this one.

---

## 6. A Common Trap: Closures Inside Loops

A closure created inside a loop using var famously captures the same shared variable across every iteration rather than a fresh one each time and that's a trap the block scope topic already previewed.

```javascript
for (var i = 0; i < 3; i++) {
    setTimeout(function() {
        console.log(i);
    }, 0);
}
// prints 3 3 3, every closure shares the exact same final i

for (let j = 0; j < 3; j++) {
    setTimeout(function() {
        console.log(j);
    }, 0);
}
// prints 0 1 2, let gives each closure its own separate j
```

---

## 7. Closures As Function Factories

A function returning a customized function is the pattern already introduced in the higher order functions topic and is really a closure doing exactly the same remembering trick.

```javascript
function makeMultiplier(factor) {
    return function(number) {
        return number * factor; // factor is remembered by this closure
    };
}

let double = makeMultiplier(2);
let triple = makeMultiplier(3);

console.log(double(5)); // 10
console.log(triple(5)); // 15
```

> 💡 **An Analogy For Closures**
> 
> A closure is like a backpack a function carries with it wherever it goes and it's packed with the variables from the place it was created. No matter where that function ends up being called it can always reach into its own backpack for whatever it packed originally.

---

## 8. Closures And Memory

A variable kept alive by a closure stays in memory for as long as that closure exists and that's normally harmless but worth remembering when a closure sticks around for the lifetime of a whole application.

```javascript
function createLargeDataHolder() {
    let bigData = new Array(1000).fill("data"); // stays alive as long as the closure below does

    return function() {
        return bigData.length;
    };
}

let getLength = createLargeDataHolder();
console.log(getLength()); // 1000
```

> **This is rarely a problem in everyday code**
> 
> Modern engines are smart about only keeping the specific variables an inner function actually uses rather than the entire outer scope so closures don't automatically mean wasted memory.

---

## 9. Common Mistakes

- Using var inside a loop and being surprised every closure shares the exact same final value
- Assuming closures share state between separate calls to the same outer function
- Forgetting that a variable captured by a closure stays alive in memory for as long as that closure exists
- Overusing closures for simple cases where a plain parameter would have worked just as well

---

## 10. Key Takeaways

- A closure is a function paired with the lexical environment it was created inside
- That environment stays alive as long as something still holds a reference to it
- Each call to an outer function creates an independent closure with its own private variables
- Closures enable genuine data privacy by keeping variables reachable only through specific functions
- let inside a loop gives each closure its own separate binding while var shares one across every iteration

