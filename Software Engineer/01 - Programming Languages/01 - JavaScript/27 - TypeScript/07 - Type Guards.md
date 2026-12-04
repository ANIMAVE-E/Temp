# Type Guards

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-guards

Union types let a value legitimately be one of several types while mentioning only briefly that a runtime check narrows that broader union down.

A type guard is exactly that runtime check since it's a specific expression TypeScript recognizes and trusts enough to actually narrow a variable's type inside the branch where that check passes.

![A type guard is a runtime check confirming a value's specific type](../images/js-type-guards/1789587628764-898436861.png)

*TypeScript trusts that check and narrows the type accordingly inside that branch*

---

## 1. The typeof Type Guard

typeof checks a primitive value's own type at runtime and TypeScript recognizes that exact check narrowing a broader union down to just the matching primitive type inside its branch.

![typeof checks a primitive's own type and TypeScript trusts that check](../images/js-type-guards/1789587629762-358937664.png)

*This is the most commonly used type guard for narrowing primitive unions*

```javascript
// function describe(value: string | number) {
//     if (typeof value === "number") {
//         return value.toFixed(2);
//     }
//     return value.toUpperCase();
// }
function describe(value) {
    if (typeof value === "number") {
        return value.toFixed(2);
    }
    return value.toUpperCase();
}
console.log(describe(5) === "5.00");
console.log(describe("hi") === "HI");
```

---

## 2. The instanceof Type Guard

instanceof checks whether a value was actually built from a specific class which TypeScript trusts to narrow a union of class types down to the matching one inside its branch.

![instanceof checks whether a value was built from a specific class](../images/js-type-guards/1789587630478-484940619.png)

*TypeScript narrows a union of class types based on that exact check*

```javascript
class Dog {
    bark() { return "woof"; }
}
class Cat {
    meow() { return "meow"; }
}
function speak(animal) {
    if (animal instanceof Dog) {
        return animal.bark();
    }
    return animal.meow();
}
console.log(speak(new Dog()) === "woof");
console.log(speak(new Cat()) === "meow");
```

---

## 3. The in Operator Type Guard

The in operator checks whether a specific property exists on an object which TypeScript trusts to narrow a union of differently shaped objects based on which one actually has that property.

```javascript
function getArea(shape) {
    if ("radius" in shape) {
        return Math.PI * shape.radius * shape.radius;
    }
    return shape.side * shape.side;
}
console.log(Math.round(getArea({ radius: 2 })) === 13);
console.log(getArea({ side: 4 }) === 16);
```

> 💡 **What Is A Type Guard?**
> 
> A type guard is a runtime check like typeof instanceof or the in operator that TypeScript recognizes and trusts to narrow a broader type down to something more specific inside the branch where that check passes.

---

## 4. Writing A Custom Type Guard Function

A function returning a special is predicate lets a developer define their own reusable type guard for a check TypeScript's built in guards alone couldn't express.

![A custom function returning value is SomeType defines a reusable type guard](../images/js-type-guards/1789587631198-878463003.png)

*This lets a developer express checks TypeScript's built in guards alone can't cover*

```javascript
// function isString(value: unknown): value is string {
//     return typeof value === "string";
// }
function isString(value) {
    return typeof value === "string";
}
function process(value) {
    if (isString(value)) {
        return value.toUpperCase();
    }
    return String(value);
}
console.log(process("hi") === "HI");
console.log(process(5) === "5");
```

---

## 5. Combining Multiple Guards

Several type guards chained together in one condition let a branch narrow down to an even more specific case than any single guard alone could achieve.

```javascript
function handle(value) {
    if (typeof value === "number" && value > 0) {
        return "positive number";
    }
    return "something else";
}
console.log(handle(5) === "positive number");
console.log(handle(-5) === "something else");
```

---

## 6. Type Guards Versus Type Assertions

A type guard verifies a type at runtime with real checked logic while a type assertion simply tells the compiler to trust a claimed type without ever actually verifying anything at all.

| Approach | Actually Verifies At Runtime |
|---|---|
| Type guard | yes |
| Type assertion | no |

> **Prefer Guards Over Assertions When Possible**
> 
> A type guard stays safe even if the underlying assumption turns out wrong while a type assertion can silently let an incorrect type slip through completely unchecked.

---

## 7. Array.isArray As A Built In Guard

Array.isArray checks specifically whether a value is a real array which matters since typeof alone reports object for arrays too and can't distinguish the two on its own.

```javascript
function describeValue(value) {
    if (Array.isArray(value)) {
        return "an array with " + value.length + " items";
    }
    return "not an array";
}
console.log(describeValue([1, 2, 3]) === "an array with 3 items");
console.log(describeValue({}) === "not an array");
```

---

## 8. An Analogy For Type Guards

A type guard behaves like a checkpoint inspector confirming exactly what's inside a package before deciding which specific handling procedure actually applies to it next.

> 💡 **An Analogy For Type Guards**
> 
> A type guard is like a checkpoint inspector confirming exactly what's inside a package. Only once that confirmation happens does the correct handling procedure for that specific contents actually apply.

---

## 9. Common Mistakes

- Reaching for a type assertion when a genuine runtime type guard would be safer
- Forgetting instanceof only works reliably for actual class instances
- Writing a custom type guard whose return value doesn't actually match its own claim
- Overlooking that typeof for arrays returns object rather than a dedicated array type

---

## 10. Key Takeaways

- A type guard is a runtime check TypeScript trusts to narrow a broader type
- typeof narrows primitive unions while instanceof narrows class based unions
- The in operator narrows based on which object shape actually has a property
- A custom type guard function uses a value is SomeType return type
- A type guard verifies at runtime while a type assertion simply claims without checking

