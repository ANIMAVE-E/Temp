# Prototype

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-prototype

Every object created in JavaScript is quietly connected to another object behind the scenes whether that connection was ever noticed or not.

That connection is called a prototype and this topic introduces exactly what it is since it's the foundation the rest of this entire module on prototypes and inheritance is built on top of.

![Every object has a hidden link to another object](../images/js-prototype/1789291866887-616137316.png)

*That other object is what gives the first one extra shared behavior*

---

## 1. What A Prototype Actually Is

A prototype is another object that a given object is linked to and used as a fallback source of properties and methods whenever the given object doesn't have its own.

> 💡 **What Is A Prototype?**
> 
> A prototype is an object that another object is internally linked to and provides properties and methods that the linked object can use as if they were its own. Every ordinary object in JavaScript has a prototype unless it was deliberately created without one.

---

## 2. Object.getPrototypeOf Reveals The Link

Object.getPrototypeOf returns whatever object a given object is linked to as its prototype.

```javascript
let obj = {};
console.log(Object.getPrototypeOf(obj) === Object.prototype); // true
```

---

## 3. How Property Lookup Actually Works

Reading a property that isn't found directly on an object doesn't immediately fail. JavaScript checks the object's prototype next and keeps checking further up if that prototype has its own prototype too.

![A property lookup can travel through several linked objects](../images/js-prototype/1789291867995-828342906.png)

*This chain of prototypes is exactly what the next topic calls the prototype chain*

```javascript
let animal = {
    describe: function() {
        console.log("I am an animal");
    }
};

let dog = Object.create(animal);
dog.describe(); // I am an animal, found on the prototype
```

---

## 4. Sharing Behavior Through A Prototype

Placing a method on a prototype lets every object sharing that prototype use it without each one needing its own separate copy and saves memory compared to duplicating the same function repeatedly.

![One shared method instead of many duplicate copies](../images/js-prototype/1789291868888-935373503.png)

*This is one of the main practical reasons prototypes exist at all*

```javascript
let animalMethods = {
    speak: function() {
        console.log(this.name + " makes a sound");
    }
};

let cat = Object.create(animalMethods);
cat.name = "Whiskers";

let bird = Object.create(animalMethods);
bird.name = "Tweety";

cat.speak();  // Whiskers makes a sound
bird.speak(); // Tweety makes a sound
```

---

## 5. Own Properties Versus Inherited Properties

A property set directly on an object is called an own property while one only reachable through the prototype is called an inherited property.

![Two different sources for the same property access](../images/js-prototype/1789291869887-364478874.png)

*Both look identical when simply reading a value but hasOwnProperty tells them apart*

```javascript
let animalMethods = { speak: function() { console.log("..."); } };
let cat = Object.create(animalMethods);
cat.name = "Whiskers";

console.log(cat.hasOwnProperty("name"));  // true, an own property
console.log(cat.hasOwnProperty("speak")); // false, inherited from the prototype
```

---

## 6. Setting A Property Never Touches The Prototype

Assigning a new value to a property always creates or updates an own property on the object itself even if a property with that same name already exists on the prototype.

```javascript
let base = { greeting: "Hello" };
let obj = Object.create(base);

console.log(obj.greeting); // Hello, from the prototype
obj.greeting = "Hi";        // creates a new own property, doesn't touch base
console.log(obj.greeting); // Hi, the own property now
console.log(base.greeting); // Hello, base is untouched
```

> **Reading and writing behave very differently here**
> 
> Reading a missing property travels up through the prototype chain to find one but writing to a property always lands on the object itself rather than ever modifying something further up that chain.

---

## 7. Every Plain Object Prototypes From Object.prototype

A plain object literal automatically inherits from Object.prototype and that's exactly where familiar methods like hasOwnProperty and toString actually come from.

```javascript
let obj = {};
console.log(typeof obj.hasOwnProperty); // function, inherited from Object.prototype
console.log(typeof obj.toString);       // function, also inherited
```

> 💡 **An Analogy For Prototypes**
> 
> A prototype is like a shared instruction manual sitting on a shelf that several appliances can all reach for whenever they need to know how to do something they weren't individually taught. None of them needs their own personal copy of the manual since the shared one is always available.

---

## 8. Creating An Object With No Prototype At All

Passing null to Object.create builds an object with no prototype whatsoever and it doesn't even inherit the usual Object.prototype methods that come with a normal object literal.

```javascript
let bareObject = Object.create(null);
console.log(Object.getPrototypeOf(bareObject)); // null
console.log(typeof bareObject.hasOwnProperty);   // undefined, not even that is inherited
```

> **This is occasionally useful for a pure data container**
> 
> An object with no prototype is sometimes used as a lookup table or dictionary specifically to avoid any accidental collision with inherited method names like toString.

---

## 9. Common Mistakes

- Assuming a property found through the prototype is somehow an own property of the object itself
- Forgetting that setting a property always creates an own property rather than modifying the prototype
- Confusing reading a property which searches the prototype chain with writing one which never does
- Expecting every object automatically inherits from Object.prototype even after being created without one

---

## 10. Key Takeaways

- A prototype is another object a given object is linked to as a fallback source of properties and methods
- Reading a missing property searches the prototype chain while writing one always creates an own property
- Sharing a method through a prototype avoids duplicating that method across many separate objects
- hasOwnProperty distinguishes an object's own properties from ones it only inherits through its prototype
- A plain object literal automatically inherits from Object.prototype which is the source of methods like hasOwnProperty and toString

