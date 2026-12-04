# Generators

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-generators

The previous topic manually implemented next by hand every single time a custom iterator was actually needed.

A generator function removes that manual work entirely since it automatically produces a real iterator just by using the yield keyword inside a specially marked function.

![A generator function automatically implements the iterator protocol](../images/js-generators/1789458026178-61091642.png)

*This removes the need to manually write next by hand every time*

---

## 1. What A Generator Actually Is

A generator is a special kind of function that can pause its own execution at a yield statement and resume exactly where it left off the next time it's called again.

> 💡 **What Is A Generator?**
> 
> A generator is a special function marked with an asterisk that can pause its execution using yield and resume exactly where it left off. Calling a generator function doesn't run its body immediately since it returns an iterator and each call to that iterator's next method runs the function until the next yield.

---

## 2. Generator Function Syntax

Placing an asterisk right after the function keyword marks that function as a generator rather than an ordinary function.

![The asterisk after function marks it as a generator](../images/js-generators/1789458027564-448792244.png)

*This single character changes how the entire function behaves*

```javascript
function* simpleGenerator() {
    yield "first";
    yield "second";
    yield "third";
}
let gen = simpleGenerator();
console.log(gen.next());
console.log(gen.next());
console.log(gen.next());
console.log(gen.next());
```

---

## 3. yield Pauses And Resumes Execution

Each yield statement pauses the generator and hands back the value it was given and calling next again picks execution right back up from that exact same paused point.

![yield pauses the generator and produces one value](../images/js-generators/1789458026963-283308967.png)

*The next call to next resumes right where execution paused*

```javascript
function* countUp() {
    console.log("before first yield");
    yield 1;
    console.log("before second yield");
    yield 2;
    console.log("generator finished");
}
let counter = countUp();
counter.next();
counter.next();
counter.next();
```

---

## 4. Generators Automatically Implement The Iterator Protocol

Calling a generator function returns an object that already implements next which means a generator can be used directly with for of without any extra Symbol.iterator setup at all.

```javascript
function* range(from, to) {
    for (let i = from; i <= to; i++) {
        yield i;
    }
}
for (let num of range(1, 3)) {
    console.log(num);
}
console.log([...range(1, 3)]);
```

---

## 5. Generators Versus Manual Iterators

The custom range iterator manually written in the previous topic can be rewritten as a generator with far less code since yield handles producing each value and tracking done automatically.

![A generator replaces manually written next logic entirely](../images/js-generators/1789458028111-308227951.png)

*The same iterable behavior needs noticeably less code this way*

| Approach | Detail |
|---|---|
| Manual iterator | requires writing next and tracking done by hand |
| Generator function | yield automatically handles both of those concerns |

> **This Rewrite Directly Connects Back To Iterators**
> 
> The manually written range object from the previous topic and the generator version here produce the exact same iteration behavior which shows generators as a genuinely simpler way to implement the same iterator protocol.

---

## 6. Passing Values Into next

A value passed into next becomes the result of the yield expression that was paused which lets a generator receive data back from whoever is actually driving it.

```javascript
function* echo() {
    let received = yield "ready";
    console.log("received:", received);
}
let gen = echo();
console.log(gen.next());
gen.next("hello from the caller");
```

> 💡 **An Analogy For Generators**
> 
> A generator is like a storyteller pausing mid sentence exactly on cue and picking the story back up the instant you say to continue. Nothing about the story is lost during that pause since it resumes from precisely where it stopped.

---

## 7. Delegating To Another Generator

yield followed by an asterisk delegates to another iterable letting one generator yield every value produced by a nested generator without manually looping over it first.

```javascript
function* inner() {
    yield "a";
    yield "b";
}
function* outer() {
    yield "start";
    yield* inner();
    yield "end";
}
console.log([...outer()]);
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| function* | marks a function as a generator |
| yield | pauses the generator and produces one value |
| next() | resumes execution until the next yield or the function ends |
| for of on a generator | works automatically since it already implements the iterator protocol |

---

## 9. Common Mistakes

- Forgetting the asterisk that actually marks a function as a generator
- Assuming calling a generator function runs its body immediately
- Not realizing a generator already implements the iterator protocol on its own
- Confusing the value yielded with the value a caller might pass back into next

---

## 10. Key Takeaways

- A generator function is marked with an asterisk after the function keyword
- yield pauses execution and produces one value at a time
- Calling next resumes execution right where the generator last paused
- A generator automatically implements the iterator protocol without extra setup
- A value passed into next becomes the result of the paused yield expression

