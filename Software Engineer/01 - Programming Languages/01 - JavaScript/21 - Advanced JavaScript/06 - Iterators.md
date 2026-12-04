# Iterators

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-iterators

Symbol.iterator appeared briefly in the previous topic as one example of a well known symbol without fully explaining what an iterator actually is.

An iterator is a specific object shape JavaScript relies on for producing a sequence of values one at a time and this topic covers exactly how that shape works.

![An iterator produces one value at a time through a next method](../images/js-iterators/1789457936212-199172887.png)

*This exact shape powers for of loops and several other language features*

---

## 1. What An Iterator Actually Is

An iterator is any object implementing a next method that returns an object describing the current value and whether iteration has actually finished.

> 💡 **What Is An Iterator?**
> 
> An iterator is an object implementing the iterator protocol which means it has a next method returning an object with a value and a done property. Calling next repeatedly produces one value at a time until done becomes true at which point iteration is finished.

---

## 2. The Iterator Protocol

Calling next on a real iterator returns an object with a value property holding the current item and a done property reporting whether any values still remain.

![next always returns an object with value and done](../images/js-iterators/1789457937029-948930849.png)

*done false means more values remain while true means iteration finished*

```javascript
function createCounter(max) {
    let current = 0;
    return {
        next() {
            if (current < max) return { value: current++, done: false };
            return { value: undefined, done: true };
        },
    };
}
let counter = createCounter(3);
console.log(counter.next());
console.log(counter.next());
console.log(counter.next());
console.log(counter.next());
```

---

## 3. Iterables Versus Iterators

An iterable is any object implementing Symbol.iterator and calling that method is exactly what produces a real iterator ready to actually be stepped through.

![An iterable's Symbol.iterator method produces a real iterator](../images/js-iterators/1789457937642-495256870.png)

*These are two genuinely different but closely related concepts*

```javascript
let range = {
    from: 1,
    to: 3,
    [Symbol.iterator]() {
        let current = this.from;
        let last = this.to;
        return {
            next() {
                return current <= last ? { value: current++, done: false } : { value: undefined, done: true };
            },
        };
    },
};
let iterator = range[Symbol.iterator]();
console.log(iterator.next());
console.log(iterator.next());
```

---

## 4. What Relies On The Iterator Protocol

for of the spread operator and array destructuring all rely directly on the iterator protocol which is exactly why any object implementing Symbol.iterator automatically works with every one of them.

![Several core language features rely on the iterator protocol](../images/js-iterators/1789457938227-652243396.png)

*Any object implementing Symbol.iterator automatically works with all of them*

```javascript
let range = {
    from: 1,
    to: 3,
    [Symbol.iterator]() {
        let current = this.from;
        let last = this.to;
        return { next: () => current <= last ? { value: current++, done: false } : { value: undefined, done: true } };
    },
};
for (let num of range) {
    console.log(num);
}
console.log([...range]);
```

---

## 5. Built In Iterables

Arrays strings Map and Set are all already iterable out of the box which is exactly why for of and the spread operator work on every single one of them without any extra setup.

```javascript
for (let char of "abc") {
    console.log(char);
}
console.log([..."abc"]);
```

> **Plain Objects Are Not Iterable By Default**
> 
> A plain object has no built in Symbol.iterator method which is exactly why for of throws a TypeError on it directly while for in and Object.keys still work fine since they don't rely on the iterator protocol at all.

---

## 6. A Practical Use Case

Making a custom data structure iterable by implementing Symbol.iterator lets it work seamlessly with for of and the spread operator exactly like any built in collection would.

```javascript
class Playlist {
    constructor(songs) {
        this.songs = songs;
    }
    [Symbol.iterator]() {
        let index = 0;
        let songs = this.songs;
        return {
            next: () => index < songs.length ? { value: songs[index++], done: false } : { value: undefined, done: true },
        };
    }
}
let playlist = new Playlist(["song a", "song b"]);
for (let song of playlist) {
    console.log(song);
}
```

> 💡 **An Analogy For Iterators**
> 
> An iterator is like a vending machine dispensing exactly one item every time its lever is pulled and eventually reporting that it's empty. Each pull is a call to next and the empty report is exactly what done true actually signals.

---

## 7. Manually Consuming An Iterator

An iterator can be stepped through manually by repeatedly calling next directly which is exactly what for of does automatically behind the scenes on any real iterable.

```javascript
let numbers = [10, 20, 30];
let iterator = numbers[Symbol.iterator]();
let result = iterator.next();
while (!result.done) {
    console.log(result.value);
    result = iterator.next();
}
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Iterator | an object with a next method returning value and done |
| Iterable | an object implementing Symbol.iterator to produce an iterator |
| done false | reports more values remain to be produced |
| done true | reports iteration has genuinely finished |

---

## 9. Common Mistakes

- Confusing an iterable with an iterator when they're genuinely different roles
- Assuming a plain object is iterable without implementing Symbol.iterator
- Forgetting done must eventually become true or iteration never actually stops
- Using for of on something that never actually implements the iterator protocol

---

## 10. Key Takeaways

- An iterator implements next returning an object with value and done
- An iterable implements Symbol.iterator to produce a real iterator
- for of the spread operator and destructuring all rely on this same protocol
- Arrays strings Map and Set are all iterable out of the box
- Implementing Symbol.iterator lets a custom data structure work with for of directly

