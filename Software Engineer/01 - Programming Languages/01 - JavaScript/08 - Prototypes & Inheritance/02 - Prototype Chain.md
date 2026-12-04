# Prototype Chain

*JavaScript › Prototypes & Inheritance*

Source: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-prototype-chain

The previous topic showed a property lookup travel from an object to its prototype whenever the property wasn't found directly. That prototype can have its own prototype too and so on.

That entire linked sequence of prototypes is called the prototype chain and this topic covers exactly how far it can stretch and where it finally comes to an end.

![A chain of linked prototypes stretching outward](../images/js-prototype-chain/1789292008497-447996960.png)

*Every link in this chain is a potential source for a property lookup*

---

## 1. What The Prototype Chain Actually Is

The prototype chain is the full sequence of prototypes an object is linked to one after another and is formed by each prototype potentially having its own prototype as well.

> 💡 **What Is The Prototype Chain?**
> 
> The prototype chain is the ordered path JavaScript follows when a property isn't found directly on an object and it moves from that object's own prototype to that prototype's own prototype and so on. It ends only when a prototype of null is finally reached.

---

## 2. How A Lookup Walks The Chain

A property lookup checks the object itself first then its prototype then that prototype's own prototype and continues outward one link at a time until a match is found.

![One step at a time until something matches](../images/js-prototype-chain/1789292009544-765786003.png)

*This is essentially the exact same searching pattern as the scope chain covered in an earlier module*

```javascript
let grandparent = { level: "grandparent" };
let parent = Object.create(grandparent);
let child = Object.create(parent);

console.log(child.level); // grandparent, found three links up the chain
```

---

## 3. Where The Chain Finally Ends

Every ordinary object's chain eventually reaches Object.prototype and Object.prototype's own prototype is null which is where the chain genuinely stops.

![null marks the true end of every chain](../images/js-prototype-chain/1789292010243-170354320.png)

*A lookup that reaches this point without a match finally gives up and returns undefined*

```javascript
console.log(Object.getPrototypeOf(Object.prototype)); // null, the very end of the chain
```

---

## 4. Shadowing Works Here Too

A property found closer to the object always wins over one with the same name found further up the chain and that's the same shadowing idea covered back in the scope chain topic applied here to objects instead of variables.

```javascript
let base = { greeting: "Hello" };
let obj = Object.create(base);
obj.greeting = "Hi"; // shadows base's greeting for this object

console.log(obj.greeting);  // Hi
console.log(base.greeting); // Hello, base itself is untouched
```

> **Deleting an own property can reveal what was shadowed underneath**
> 
> Removing obj's own greeting property with delete makes the lookup fall back to base's greeting again since the shadowing property is no longer in the way.

---

## 5. Layered Chains For Shared Behavior

A chain can have several meaningful levels with a specific object linking to a more general shared prototype which itself links to an even more general one that layers shared behavior at each level.

![Multiple layers of increasingly general behavior](../images/js-prototype-chain/1789292010959-81833003.png)

*This layered structure is exactly what a class hierarchy in a later module builds on top of*

```javascript
let vehicleMethods = {
    describe: function() {
        console.log("I am a vehicle");
    }
};

let carMethods = Object.create(vehicleMethods);
carMethods.honk = function() {
    console.log("Beep!");
};

let myCar = Object.create(carMethods);
myCar.describe(); // I am a vehicle, found two links up
myCar.honk();      // Beep!, found one link up
```

---

## 6. Checking A Property Anywhere In The Chain

The in operator checks whether a property exists anywhere along the entire chain unlike hasOwnProperty which only checks the object itself.

```javascript
let base = { greeting: "Hello" };
let obj = Object.create(base);

console.log("greeting" in obj);            // true, found via the chain
console.log(obj.hasOwnProperty("greeting")); // false, not an own property
```

> 💡 **An Analogy For The Prototype Chain**
> 
> The prototype chain is like asking a question to your direct manager and if they don't know the answer they escalate it to their own manager and so on up the chain of command. The question eventually gets answered by whichever level actually knows it or the escalation reaches the very top with nowhere left to go.

---

## 7. for...in Also Walks The Chain

A for...in loop iterates over every enumerable property it can reach through the entire prototype chain rather than just the object's own properties and that sometimes surprises people expecting it to behave like Object.keys.

```javascript
let base = { inherited: "from base" };
let obj = Object.create(base);
obj.own = "on obj";

for (const key in obj) {
    console.log(key);
}
// own
// inherited
```

---

## 8. Getting Just The Own Enumerable Keys

Object.keys only returns an object's own enumerable properties and completely ignores the rest of the prototype chain which makes it the safer choice whenever inherited properties shouldn't be included.

```javascript
let base = { inherited: "from base" };
let obj = Object.create(base);
obj.own = "on obj";

console.log(Object.keys(obj)); // [ 'own' ], inherited is excluded
```

---

## 9. Common Mistakes

- Assuming a lookup only ever checks one single prototype rather than potentially the entire chain
- Forgetting that hasOwnProperty only checks the object itself while the in operator checks the whole chain
- Believing the chain can go on forever rather than always ending at a prototype of null
- Confusing shadowing a property with actually modifying the version further up the chain

---

## 10. Key Takeaways

- The prototype chain is the full sequence of linked prototypes JavaScript searches through for a property
- A lookup checks the object itself first then walks outward one prototype at a time
- The chain always ends at a prototype of null most commonly right after Object.prototype
- A property closer to the object shadows one with the same name further up the chain
- The in operator checks the entire chain while hasOwnProperty checks only the object's own properties

