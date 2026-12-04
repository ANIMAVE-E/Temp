# Arrow Function this

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-arrow-function-this

Two earlier topics established that a regular function's this depends entirely on how it's called and an arrow function breaks that rule completely.

This topic focuses specifically on that difference and why it exists and the exact situations where it turns arrow functions into the right tool for fixing this related bugs from the earlier topics.

![An arrow function has no this of its own](../images/js-arrow-function-this/1789290999272-220874262.png)

*It reaches outward to whatever surrounds it instead of creating a fresh default*

---

## 1. Arrow Functions Don't Have Their Own this

An arrow function doesn't get a fresh this when it's called. Instead it looks outward to whatever this was in the code surrounding it at the moment it was written.

> 💡 **What Makes Arrow Function this Different?**
> 
> An arrow function has no this binding of its own at all. Wherever this shows up inside an arrow function it's actually reaching out to the nearest enclosing scope's this rather than anything belonging to the arrow function itself.

---

## 2. Written Location Decides Arrow Function this

A regular function's this depends on how it's called while an arrow function's this depends on where it was written and that's a fundamentally different rule from everything covered in the earlier this topics.

![Two opposite rules for two kinds of functions](../images/js-arrow-function-this/1789291000229-129015317.png)

*This single difference explains almost every practical use case for arrow functions and this*

```javascript
let obj = {
    name: "Asha",
    regularGreet: function() {
        console.log(this.name);
    },
    arrowGreet: () => {
        console.log(this.name); // this here comes from outside obj entirely
    }
};

obj.regularGreet(); // Asha
obj.arrowGreet();   // undefined, arrow function borrowed this from the outer scope
```

---

## 3. Fixing The Nested Function Problem From Earlier

An arrow function nested inside a method keeps that method's this instead of getting its own separate default and solves exactly the lost this problem the function this topic covered earlier in this module.

![This is the single biggest practical reason arrow functions get used with this](../images/js-arrow-function-this/1789291000845-820393299.png)

*The saved self or that variable workaround from the earlier topic is rarely needed anymore because of this*

```javascript
let user = {
    name: "Asha",
    greet: function() {
        let sayHi = () => {
            console.log(this.name); // reaches out to greet's this instead of getting its own
        };
        sayHi();
    }
};

user.greet(); // Asha
```

---

## 4. Why Arrow Functions Make Poor Methods

Using an arrow function as a method itself backfires since it has no this to receive from being called through an object and reaches outward to whatever surrounded it when it was written instead.

![The exact opposite situation from the previous section](../images/js-arrow-function-this/1789291001511-576706812.png)

*Here the lack of an own this actively causes the bug instead of fixing one*

```javascript
let user = {
    name: "Asha",
    greet: () => {
        console.log(this.name); // this comes from outside the object, not user
    }
};

user.greet(); // undefined
```

> **Regular functions and arrow functions serve opposite roles here**
> 
> A regular function makes the right choice for an object's own methods while an arrow function makes the right choice for a helper function nested inside one of those methods.

---

## 5. Arrow Functions Inside Array Method Callbacks

An arrow function passed as a callback to map or forEach inside a method keeps that method's this and that's exactly why arrow callbacks became so common once they arrived in the language.

```javascript
let team = {
    name: "Engineering",
    members: ["Asha", "Raj"],
    listMembers: function() {
        this.members.forEach(member => {
            console.log(this.name + ": " + member);
        });
    }
};

team.listMembers();
// Engineering: Asha
// Engineering: Raj
```

---

## 6. Arrow Functions Cannot Be Rebound

Because an arrow function never had its own this to begin with the call and apply and bind methods covered later in this module have no effect on changing what this refers to inside one.

```javascript
let arrowFn = () => {
    console.log(this);
};

let fakeContext = { name: "ignored" };
arrowFn.call(fakeContext); // still whatever this was where arrowFn was written, unaffected
```

> 💡 **An Analogy For Arrow Function this**
> 
> A regular function is like a new employee who introduces themselves fresh depending on which room they walk into. An arrow function is like a name badge printed once before any rooms existed and it permanently shows whatever identity was true back at the print shop no matter which room it ends up in later.

---

## 7. Arrow Functions At The Top Level Of A File

An arrow function defined at the very top level of a file borrows whatever this the surrounding module or script already has and follows the same rules covered back in the global this topic.

```javascript
let topLevelArrow = () => {
    console.log(this === module.exports); // true, in a Node.js CommonJS file
};

topLevelArrow();
```

---

## 8. Comparing Regular And Arrow Function this

| Aspect | Regular Function | Arrow Function |
|---|---|---|
| Has its own this | Yes | No |
| Depends on | How it was called | Where it was written |
| Can be rebound with call apply or bind | Yes | No effect at all |
| Good fit for an object's own method | Yes | No |

---

## 9. Common Mistakes

- Using an arrow function as an object's own method and being surprised this doesn't point at that object
- Assuming call or apply or bind can change an arrow function's this the same way they change a regular function's
- Forgetting that an arrow function's this depends on where it was written rather than how it's called
- Overusing the self or that workaround inside code that could just use an arrow function instead

---

## 10. Key Takeaways

- An arrow function has no this of its own and borrows it from the surrounding scope where it was written
- A regular function's this depends on how it's called while an arrow function's this depends on where it's defined
- Arrow functions nested inside a method naturally keep that method's this
- Arrow functions make poor object methods since they have no this of their own to receive
- call and apply and bind have no effect on an arrow function's this since it was never bindable in the first place

