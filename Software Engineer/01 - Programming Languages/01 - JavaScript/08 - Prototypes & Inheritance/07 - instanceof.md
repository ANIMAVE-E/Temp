# instanceof

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-instanceof

Every earlier topic in this module has been about how prototypes connect objects together. instanceof is the tool that actually asks a useful question using that exact connection.

This topic covers what instanceof checks under the hood and how it differs from typeof and a few situations where it doesn't behave the way people expect.

![instanceof checks the prototype chain directly](../images/js-instanceof/1789366780770-303468423.png)

*This single check is built entirely on ideas covered earlier in this module*

---

## 1. What instanceof Actually Checks

instanceof checks whether a given constructor's prototype property appears anywhere along a value's prototype chain and returns true or false based purely on that.

> 💡 **What Is instanceof?**
> 
> instanceof is an operator that tests whether a constructor's prototype object exists somewhere in another value's prototype chain. It answers the question was this value ultimately linked to that constructor rather than checking a stored label or tag of any kind.

---

## 2. A Basic Example

Checking an instance against the constructor that created it shows the most common and straightforward use case.

```javascript
function Person(name) {
    this.name = name;
}

let asha = new Person("Asha");
console.log(asha instanceof Person); // true
```

---

## 3. What Makes It Return false

Checking against an unrelated constructor whose prototype never appears on the value's chain simply returns false with no error and no exception involved.

![A clean boolean answer either way](../images/js-instanceof/1789366781778-761968988.png)

*There's no in between outcome for instanceof since it's only ever true or false*

```javascript
function Person(name) {
    this.name = name;
}

function Car() {}

let asha = new Person("Asha");
console.log(asha instanceof Car); // false
```

---

## 4. instanceof Works Through Multiple Layers Of Inheritance

Because instanceof searches the entire prototype chain rather than just the immediate prototype it correctly reports true even several layers of inheritance deep.

![Deeper inheritance still counts correctly](../images/js-instanceof/1789366782399-42881074.png)

*This directly relies on the same chain walking behavior covered in the prototype chain topic*

```javascript
function Animal() {}
function Dog() {}
Dog.prototype = Object.create(Animal.prototype);

let rex = new Dog();
console.log(rex instanceof Dog);    // true
console.log(rex instanceof Animal); // true, found further up the chain
```

---

## 5. instanceof Versus typeof

typeof reports a basic category like string or number or object while instanceof specifically checks whether a value was built by a particular constructor which is a much more precise question.

![Two different levels of detail entirely](../images/js-instanceof/1789366783032-56709502.png)

*typeof answers what kind of value while instanceof answers which constructor made it*

```javascript
function Person() {}
let asha = new Person();

console.log(typeof asha);          // object, not specific enough
console.log(asha instanceof Person); // true, specifically identifies the constructor
```

---

## 6. Arrays And instanceof

An array is also an object built from the Array constructor so instanceof correctly identifies it as one unlike typeof which only ever reports object for an array.

```javascript
let numbers = [1, 2, 3];
console.log(numbers instanceof Array);  // true
console.log(typeof numbers);            // object, not specific enough on its own
```

> **Array.isArray is still the recommended check for arrays specifically**
> 
> instanceof Array can give an unreliable answer for an array created in a different execution context such as a different browser iframe so Array.isArray covered back in the array basics topic remains the safer dedicated check.

---

## 7. Reassigning A Prototype Affects instanceof

Since instanceof checks the current prototype chain rather than remembering how an object was originally built changing a constructor's prototype after an instance already exists can change what instanceof reports for that same instance.

```javascript
function Person() {}
let asha = new Person();

console.log(asha instanceof Person); // true

Person.prototype = {}; // an entirely new prototype object now

console.log(asha instanceof Person); // false, asha still points at the old one
```

> 💡 **An Analogy For instanceof**
> 
> instanceof is like checking whether a specific badge appears anywhere on someone's lanyard rather than asking them directly which company they work for. If that particular badge is clipped on anywhere along the lanyard the answer is yes but if it's been swapped out or was never there the answer is simply no.

---

## 8. Customizing instanceof With Symbol.hasInstance

A constructor can override its own default instanceof behavior by defining a special Symbol.hasInstance method that lets it decide the answer using completely custom logic instead of the usual prototype chain search.

```javascript
class EvenNumber {
    static [Symbol.hasInstance](value) {
        return typeof value === "number" && value % 2 === 0;
    }
}

console.log(4 instanceof EvenNumber); // true
console.log(5 instanceof EvenNumber); // false
```

---

## 9. Common Mistakes

- Using typeof when instanceof would answer the actual question being asked more precisely
- Assuming instanceof remembers an object's original constructor rather than checking the current live prototype chain
- Relying on instanceof Array across different execution contexts instead of the more reliable Array.isArray
- Forgetting instanceof only ever returns a plain boolean and never throws for an unrelated constructor

---

## 10. Key Takeaways

- instanceof checks whether a constructor's prototype appears anywhere on a value's prototype chain
- It correctly reports true even several layers deep through multiple levels of inheritance
- instanceof answers a more specific question than typeof since typeof only reports a basic category
- Reassigning a constructor's prototype can change what instanceof reports for existing instances
- Array.isArray remains the safer dedicated check for arrays across different execution contexts

