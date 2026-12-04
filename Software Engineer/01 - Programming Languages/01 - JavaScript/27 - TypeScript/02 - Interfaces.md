# Interfaces

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-interfaces

Types introduced attaching a specific type to a single variable or a function's parameters and return value.

An interface extends that exact same idea to an entire object by describing every property that object must have along with each property's own required type.

![An interface describes the exact shape an object must have](../images/js-interfaces/1789587149182-80196612.png)

*Every property listed inside it becomes a required part of that shape*

---

## 1. Defining A Basic Interface

An interface names a shape and lists each property alongside its type and any object claiming to match that interface must actually provide every single one of those properties.

![An interface pairs a name with a list of required properties and their types](../images/js-interfaces/1789587150197-200339450.png)

*Any object matching that interface must actually provide every listed property*

```javascript
// interface User {
//     name: string;
//     age: number;
// }
let user = { name: "Maya", age: 30 };
console.log(typeof user.name === "string" && typeof user.age === "number");
```

---

## 2. Using An Interface To Type A Function Parameter

A function accepting an object shaped like a given interface guarantees every property that function actually relies on will genuinely be present on whatever gets passed in.

```javascript
// function greet(user: User): string {
//     return "hi " + user.name;
// }
function greet(user) {
    return "hi " + user.name;
}
console.log(greet({ name: "Maya", age: 30 }) === "hi Maya");
```

---

## 3. Optional Properties

A question mark placed right after a property's name marks that property optional letting an object satisfy the interface whether or not that specific property is actually present.

![A question mark marks a property optional on an interface](../images/js-interfaces/1789587150914-803136815.png)

*An object satisfies the interface whether or not that property is present*

```javascript
// interface User {
//     name: string;
//     nickname?: string;
// }
let withNickname = { name: "Maya", nickname: "M" };
let withoutNickname = { name: "Alex" };
console.log(withNickname.nickname === "M");
console.log(withoutNickname.nickname === undefined);
```

> 💡 **What Is An Interface?**
> 
> An interface describes the exact shape an object must have by listing every required property alongside its type. A question mark after a property name marks it optional rather than strictly required.

---

## 4. Extending One Interface With Another

An interface extending another automatically inherits every property the base interface already defines while also adding any further properties of its own.

![An interface extending another inherits every property from the base automatically](../images/js-interfaces/1789587151853-915372262.png)

*This avoids repeating the exact same properties across several related interfaces*

```javascript
// interface Person {
//     name: string;
// }
// interface Employee extends Person {
//     salary: number;
// }
let employee = { name: "Maya", salary: 90000 };
console.log(typeof employee.name === "string" && typeof employee.salary === "number");
```

---

## 5. Readonly Properties

Marking a property readonly on an interface prevents reassigning it after an object is first created which the TypeScript compiler enforces as a compile time check.

```javascript
// interface Config {
//     readonly apiKey: string;
// }
let config = Object.freeze({ apiKey: "abc123" });
config.apiKey = "changed";
console.log(config.apiKey === "abc123");
```

---

## 6. Interfaces For Function Shapes

An interface can also describe a function's own shape specifying exactly what parameter types it accepts and what type it must return.

```javascript
// interface Adder {
//     (a: number, b: number): number;
// }
let add = (a, b) => a + b;
console.log(add(2, 3) === 5);
```

---

## 7. Interfaces Describe Shape Not Behavior

An interface only ever describes what properties and types an object must have without ever specifying how any of that object's methods actually behave internally.

| Concept | What It Describes |
|---|---|
| Interface | an object's required shape |
| Implementation | how a class or object actually behaves |

> **Structural Typing Powers Interfaces**
> 
> TypeScript checks whether an object's actual shape matches an interface rather than requiring that object to explicitly declare it implements that specific interface by name.

---

## 8. An Analogy For Interfaces

An interface behaves like a job posting listing exactly which qualifications a candidate must have without ever specifying how that candidate personally goes about doing the actual work.

> 💡 **An Analogy For Interfaces**
> 
> An interface is like a job posting listing exactly which qualifications a candidate must have. It never specifies how that candidate personally goes about doing the actual work once hired.

---

## 9. Common Mistakes

- Forgetting an optional property still needs a question mark to be truly optional
- Assuming an interface enforces behavior rather than just an object's required shape
- Repeating the same properties across several interfaces instead of using extends
- Confusing readonly's compile time check with a genuine runtime immutability guarantee

---

## 10. Key Takeaways

- An interface describes the exact shape an object must have
- A question mark after a property name marks it optional
- An interface can extend another inheriting all of its properties
- readonly prevents reassigning a property after an object is first created
- TypeScript checks an object's actual shape against an interface structurally

