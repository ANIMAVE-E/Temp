# Intersection Types

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-intersection-types

Union types let a value legitimately be any one of several listed types satisfying just one of them at a time.

An intersection type goes the opposite direction entirely by combining several types together into one that must satisfy every single one of them simultaneously.

![An intersection type combines several types into one satisfying all of them at once](../images/js-intersection-types/1789587452854-164139716.png)

*This is the direct opposite of a union which only needs to satisfy one member*

---

## 1. Writing A Basic Intersection Type

An ampersand placed between two or more types forms an intersection requiring a value to satisfy every single one of those combined types at the same time.

![An ampersand joins two or more types into one required combination](../images/js-intersection-types/1789587454006-504869547.png)

*Every property from every combined type becomes required all at once*

```javascript
// type Named = { name: string };
// type Aged = { age: number };
// type Person = Named & Aged;
let person = { name: "Maya", age: 30 };
console.log(typeof person.name === "string" && typeof person.age === "number");
```

---

## 2. Intersection Versus Union

A union accepts a value matching just one of several listed types while an intersection requires a value to genuinely combine every single one of those types together at once.

![A union needs only one matching type while an intersection needs every type combined](../images/js-intersection-types/1789587455104-689373864.png)

*Choosing between them depends entirely on whether one or all types are actually required*

```javascript
function isUnionSatisfied(a, b) { return a || b; }
function isIntersectionSatisfied(a, b) { return a && b; }
console.log(isUnionSatisfied(true, false) === true);
console.log(isIntersectionSatisfied(true, false) === false);
```

> 💡 **What Is An Intersection Type?**
> 
> An intersection type combines several types together with an ampersand requiring a value to satisfy all of them at once. This is the direct opposite of a union type which only requires satisfying one listed member.

---

## 3. Combining Interfaces With An Intersection

An intersection can combine two entirely separate interfaces into one required shape which is especially useful when a single object genuinely needs to satisfy several independent contracts at once.

```javascript
// interface Employee { salary: number }
// interface Manager { teamSize: number }
// type ManagingEmployee = Employee & Manager;
let managingEmployee = { salary: 90000, teamSize: 5 };
console.log(typeof managingEmployee.salary === "number" && typeof managingEmployee.teamSize === "number");
```

---

## 4. Building Mixins With Intersections

Several smaller focused object types can each describe one specific capability and an intersection then combines them into one larger richer type sharing every capability at once.

![Several smaller object types combine together with intersections into one larger type](../images/js-intersection-types/1789587455971-173478855.png)

*This mixin style pattern builds rich types from small focused reusable pieces*

```javascript
function withTimestamp(obj) {
    return { ...obj, createdAt: "2026-09-17" };
}
function withId(obj) {
    return { ...obj, id: "abc" };
}
let record = withId(withTimestamp({ name: "Maya" }));
console.log(typeof record.id === "string" && typeof record.createdAt === "string" && typeof record.name === "string");
```

---

## 5. Intersections With Primitive Types Rarely Make Sense

Intersecting two incompatible primitive types like string and number produces a type that can never actually be satisfied since no single value can genuinely be both at once.

| Intersection | Practical Result |
|---|---|
| Two compatible object shapes | a genuinely usable combined type |
| Two incompatible primitives | a type impossible to satisfy |

> **Intersections Shine Brightest With Object Shapes**
> 
> Intersections work best when combining object shapes together since primitives rarely have any meaningful overlap that a combined type could actually represent.

---

## 6. Intersecting A Type Alias With An Interface

An intersection freely mixes a type alias together with an interface since both ultimately just describe a shape TypeScript can combine the exact same way regardless of which syntax originally defined it.

```javascript
// type Timestamped = { createdAt: string };
// interface Named { name: string }
// type Record = Timestamped & Named;
let record = { createdAt: "2026-09-17", name: "Maya" };
console.log(typeof record.createdAt === "string" && typeof record.name === "string");
```

---

## 7. Extending Versus Intersecting An Interface

Interface extends and type intersection both combine shapes together though extends is specific to interfaces while intersection works across type aliases interfaces and everything in between.

```javascript
function combinesViaExtends() { return "interface only"; }
function combinesViaIntersection() { return "works across type aliases and interfaces"; }
console.log(typeof combinesViaExtends() === "string");
console.log(typeof combinesViaIntersection() === "string");
```

---

## 8. An Analogy For Intersection Types

An intersection type behaves like stacking several transparent overlays on top of each other where the final combined image only makes sense once every single overlay is actually present together.

> 💡 **An Analogy For Intersection Types**
> 
> An intersection type is like stacking several transparent overlays on top of each other. The final combined image only makes complete sense once every single overlay is actually present together at the same time.

---

## 9. Common Mistakes

- Confusing an intersection which requires everything with a union which requires only one
- Intersecting incompatible primitive types that produce an unsatisfiable result
- Forgetting every property from every combined type becomes required on the result
- Overcomplicating a type with intersections when a single interface would already work

---

## 10. Key Takeaways

- An intersection type combines several types requiring all of them at once
- An ampersand joins the types listed inside an intersection
- A union needs one matching member while an intersection needs every combined type
- Intersections work especially well combining several focused object shapes
- Intersecting incompatible primitives produces a type impossible to satisfy

