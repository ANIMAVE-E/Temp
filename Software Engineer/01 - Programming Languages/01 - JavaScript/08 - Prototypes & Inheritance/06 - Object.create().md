# Object.create()

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-objectcreate

Object.create has appeared briefly in several earlier topics as a way to build an object with a chosen prototype without ever getting its own dedicated deep dive.

This topic covers Object.create fully including its lesser known second argument and how it compares to constructor functions as a way of setting up inheritance directly.

![Object.create builds a new object linked to a chosen prototype](../images/js-objectcreate/1789366660764-306169139.png)

*This single call does exactly what its name suggests and nothing more*

---

## 1. What Object.create Actually Does

Object.create takes an object and returns a brand new object whose prototype is set directly to that argument with no extra steps required.

> 💡 **What Is Object.create?**
> 
> Object.create is a built in method that creates a new object and links its prototype directly to whatever object was passed in as the first argument. It offers the most explicit and direct way to control an object's prototype at the moment of creation.

---

## 2. A Basic Example

Creating an object linked to a shared set of methods shows the core idea clearly.

```javascript
let animalMethods = {
    describe: function() {
        console.log("I am an animal");
    }
};

let dog = Object.create(animalMethods);
dog.describe(); // I am an animal
```

---

## 3. Object.create Versus An Object Literal

An object literal always inherits from Object.prototype automatically with no way to choose otherwise while Object.create lets you pick exactly which object becomes the new one's prototype.

![Automatic versus deliberate prototype selection](../images/js-objectcreate/1789366661653-998359993.png)

*This control is exactly what makes Object.create useful for setting up custom inheritance*

```javascript
let literal = {};
console.log(Object.getPrototypeOf(literal) === Object.prototype); // true, no choice involved

let custom = Object.create({ greeting: "Hi" });
console.log(Object.getPrototypeOf(custom).greeting); // Hi, a chosen prototype instead
```

---

## 4. The Second Argument: Property Descriptors

Object.create accepts an optional second argument shaped exactly like the descriptor object passed to Object.defineProperty and lets the new object's own properties be defined precisely at the moment of creation.

![A lesser known but genuinely useful second argument](../images/js-objectcreate/1789366662252-712545279.png)

*This connects directly back to the property descriptors topic from the objects module*

```javascript
let dog = Object.create({}, {
    name: {
        value: "Rex",
        writable: true,
        enumerable: true
    }
});

console.log(dog.name); // Rex
```

> **This is rarely used compared to the single argument form**
> 
> Most everyday code sticks with just the prototype argument and assigns properties normally afterward since the descriptor object syntax is noticeably more verbose for simple cases.

---

## 5. Object.create(null) Revisited

Passing null instead of an object creates something with absolutely no prototype at all and that's a genuinely different result from passing any actual object.

```javascript
let bareObject = Object.create(null);
console.log(Object.getPrototypeOf(bareObject)); // null
console.log(typeof bareObject.toString);         // undefined, nothing inherited at all
```

---

## 6. Object.create As An Inheritance Tool

Object.create sets up inheritance between two objects directly without needing a constructor function or new at all and offers a more direct alternative for situations that don't actually need repeated instance creation.

![A direct route to inheritance without a constructor](../images/js-objectcreate/1789366662853-969396197.png)

*Constructor functions remain the better fit whenever many similar instances actually need creating repeatedly*

```javascript
let vehicle = {
    describe: function() {
        console.log("I am a " + this.type);
    }
};

let car = Object.create(vehicle);
car.type = "car";
car.describe(); // I am a car
```

---

## 7. Object.create Versus new With A Constructor

Object.create fits a single object needing to inherit from another specific object while a constructor function combined with new fits repeatedly stamping out many similar instances that share a common prototype.

| Situation | Better Fit |
|---|---|
| Setting up one object to inherit from another specific object | Object.create |
| Producing many similar objects with shared prototype behavior | A constructor function with new |
| Needing a completely prototype free object | Object.create(null) |

> 💡 **An Analogy For Object.create**
> 
> Object.create is like handing someone a specific set of house keys directly and gives them immediate and precise access to exactly one particular house. A constructor function is more like a key cutting machine set up to produce keys for an entire neighborhood of similarly built houses.

---

## 8. How Object.create Could Be Built By Hand

Seeing a simplified version of Object.create written from scratch makes it clear it's not magic at all and is just a small function leaning on a temporary constructor function and its prototype property.

```javascript
function myObjectCreate(proto) {
    function Temp() {}
    Temp.prototype = proto;
    return new Temp();
}

let base = { greeting: "Hello" };
let obj = myObjectCreate(base);
console.log(obj.greeting); // Hello
```

---

## 9. Common Mistakes

- Assuming Object.create needs new the same way a constructor function does
- Forgetting Object.create(null) skips even the usual Object.prototype methods entirely
- Overusing the verbose descriptor object second argument when plain property assignment would be simpler
- Reaching for a constructor function when a single one off object with Object.create would have been simpler

---

## 10. Key Takeaways

- Object.create builds a new object linked directly to whatever prototype is passed in
- It gives explicit control over an object's prototype that a plain object literal never offers
- An optional second argument accepts property descriptors to define the new object's own properties precisely
- Object.create(null) produces an object with no prototype at all
- Object.create fits a single inheriting object while constructor functions fit producing many similar instances

