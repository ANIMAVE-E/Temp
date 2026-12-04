# Prototype

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-prototype-m8

The previous topic drew a sharp line between __proto__ and a similarly spelled property called prototype without going into what that second one actually does.

This topic focuses entirely on that property which is the .prototype property every regular function carries and how it becomes the shared prototype for every object built from that function using new.

![Every function carries its own .prototype object](../images/js-prototype-m8/1789366416720-29171178.png)

*This object is what new relies on to set up a freshly built object's prototype*

---

## 1. What Function.prototype Actually Is

Every regular function automatically has a property called prototype pointing at a plain object specifically meant to become the shared prototype for objects built from that function.

> 💡 **What Is Function.prototype?**
> 
> Function.prototype is a property automatically attached to every regular function and holds an object meant to be shared as the prototype for every instance that function creates through new. It exists purely to support that instance creation process.

---

## 2. Seeing It Directly

Logging a function's prototype property reveals a plain object waiting to be used even before that function has ever been called with new.

```javascript
function Person() {}
console.log(typeof Person.prototype); // object
```

---

## 3. How new Uses It

Calling a function with new sets the brand new object's internal prototype link to whatever that function's prototype property currently points at.

![The bridge between a function and the objects it creates](../images/js-prototype-m8/1789366417608-493067819.png)

*This is the exact mechanism that connects a constructor function to every instance it builds*

```javascript
function Person(name) {
    this.name = name;
}

let asha = new Person("Asha");
console.log(Object.getPrototypeOf(asha) === Person.prototype); // true
```

---

## 4. Adding Shared Methods To Function.prototype

Placing a method directly on a function's prototype object lets every instance created from that function share it and uses exactly the memory saving idea covered back in the very first prototype topic.

```javascript
function Person(name) {
    this.name = name;
}

Person.prototype.greet = function() {
    console.log("Hello, I'm " + this.name);
};

let asha = new Person("Asha");
let raj = new Person("Raj");

asha.greet(); // Hello I'm Asha
raj.greet();  // Hello I'm Raj, both share the exact same greet function
```

---

## 5. .prototype Versus An Object's Own Prototype Link

.prototype only exists on functions while every ordinary object including the instances a function creates carries its own separate internal prototype link reachable through __proto__ or getPrototypeOf.

![Two related but distinct concepts finally told apart clearly](../images/js-prototype-m8/1789366418372-171577373.png)

*This is the exact confusion the previous topic warned about now explained fully here*

```javascript
function Person() {}
let asha = new Person();

console.log(typeof Person.prototype);   // object, Person has it
console.log(typeof asha.prototype);     // undefined, asha does not have it
console.log(asha.__proto__ === Person.prototype); // true, asha's own link points at it instead
```

---

## 6. The constructor Property

Every function's prototype object comes with a constructor property automatically pointing back at the function itself and forms a two way link between them.

![A built in reference pointing back to the source function](../images/js-prototype-m8/1789366419469-646881335.png)

*This lets any instance figure out which function actually created it*

```javascript
function Person() {}
let asha = new Person();

console.log(asha.constructor === Person); // true, reached through the prototype chain
```

> **Overwriting the whole prototype object loses this link**
> 
> Replacing Person.prototype entirely with a brand new object also replaces the automatic constructor property unless it's manually added back onto that new object.

---

## 7. Replacing prototype Entirely

Assigning a whole new object to a function's prototype property works too though every existing instance created before that reassignment keeps pointing at the original object rather than the new one.

```javascript
function Person(name) {
    this.name = name;
}

let before = new Person("Asha");

Person.prototype = {
    greet: function() {
        console.log("Hi, I'm " + this.name);
    }
};

let after = new Person("Raj");

// before.greet(); // TypeError, before still points at the original empty prototype
after.greet(); // Hi, I'm Raj, after uses the new prototype
```

> 💡 **An Analogy For Function.prototype**
> 
> Function.prototype is like a shared employee handbook a company keeps on file. Every new hire made with new is handed a link to that exact same handbook rather than their own personal printed copy so updating the handbook updates what every current employee can refer to.

---

## 8. Arrow Functions Have No prototype Property

An arrow function never receives a prototype property at all since it was never meant to be used as a constructor in the first place and that lines up directly with arrow functions being unusable with new.

```javascript
const greet = () => {};
console.log(greet.prototype); // undefined, arrow functions skip this entirely
```

---

## 9. Common Mistakes

- Confusing a function's .prototype property with an ordinary object's own internal prototype link
- Assuming an instance itself has a .prototype property the same way its constructor function does
- Replacing a function's entire prototype object without restoring the constructor property afterward
- Forgetting that instances created before a prototype reassignment don't automatically pick up the new one

---

## 10. Key Takeaways

- Function.prototype is a property every regular function has that holds the object meant to become instances' shared prototype
- new uses that object to set the internal prototype link of every object it creates
- Methods placed on Function.prototype are automatically shared across every instance
- .prototype only exists on functions while every object has its own separate internal prototype link
- The constructor property on a prototype object points back at the function it came from

