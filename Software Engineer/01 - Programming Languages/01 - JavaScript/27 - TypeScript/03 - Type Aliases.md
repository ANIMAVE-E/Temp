# Type Aliases

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-aliases

Interfaces gave an object's required shape its own reusable name rather than repeating the exact same property list everywhere it was needed.

A type alias extends that same convenience to any type at all whether it's an object a union a primitive or something built from combining several types together.

![A type alias gives an existing type a new reusable name](../images/js-type-aliases/1789587249456-390994363.png)

*That name can then stand in for the original type everywhere it's needed*

---

## 1. Defining A Basic Type Alias

The type keyword followed by a name and an equals sign assigns a reusable name to whatever type expression comes right after it.

```javascript
// type ID = string;
// let userId: ID = "abc123";
let userId = "abc123";
console.log(typeof userId === "string");
```

---

## 2. Type Aliases For Object Shapes

A type alias can describe an object shape the exact same way an interface does since both approaches ultimately let TypeScript check an object's actual structure against that named shape.

```javascript
// type User = {
//     name: string;
//     age: number;
// };
let user = { name: "Maya", age: 30 };
console.log(typeof user.name === "string" && typeof user.age === "number");
```

---

## 3. Type Alias Versus Interface

A type alias can name literally any type including a union or a primitive while an interface is limited specifically to describing an object's own shape.

![A type alias can name any type while an interface only names object shapes](../images/js-type-aliases/1789587250466-693910029.png)

*This flexibility is the main practical difference between the two features*

| Feature | Can Name |
|---|---|
| Type alias | any type including unions and primitives |
| Interface | only an object's own shape |

> 💡 **What Is A Type Alias?**
> 
> A type alias gives an existing type a new reusable name using the type keyword. Unlike an interface which only describes an object's shape a type alias can name literally any type including a union or a primitive.

---

## 4. Naming A Primitive Type

Aliasing a primitive type like string under a more descriptive name like ID communicates intent clearly even though the underlying type checking behaves identically to the original primitive.

![A primitive type alias like ID communicates intent through a more descriptive name](../images/js-type-aliases/1789587251219-737043430.png)

*The underlying type checking behaves identically to the original primitive type*

```javascript
// type Age = number;
// let currentAge: Age = 30;
let currentAge = 30;
console.log(typeof currentAge === "number");
```

---

## 5. Naming A Union Of Literal Types

A type alias naming a union of specific literal string values gives a limited fixed set of valid options its own clear reusable name rather than repeating that exact union everywhere it's needed.

![A type alias can name a union of several literal string options at once](../images/js-type-aliases/1789587252050-9601719.png)

*That named union gets reused everywhere that exact set of options is needed*

```javascript
// type Status = "pending" | "active" | "done";
let status = "active";
console.log(["pending", "active", "done"].includes(status));
```

---

## 6. Combining Type Aliases Together

A type alias can reference another type alias inside its own definition letting a complex type build up cleanly from several smaller named pieces.

```javascript
// type ID = string;
// type User = { id: ID; name: string };
let user = { id: "u1", name: "Maya" };
console.log(typeof user.id === "string" && typeof user.name === "string");
```

---

## 7. Type Aliases Cannot Be Reopened Like Interfaces

An interface declared twice with the same name automatically merges both declarations together while a type alias declared twice with the same name simply raises a compiler error instead.

> **Choosing Between The Two Comes Down To Style**
> 
> Many teams reach for an interface when describing an object's own shape and reach for a type alias for everything else including unions primitives and combined types.

---

## 8. An Analogy For Type Aliases

A type alias behaves like a nickname attached to a long formal name so everyone can refer to the exact same thing quickly without repeating that full formal description every single time.

> 💡 **An Analogy For Type Aliases**
> 
> A type alias is like a nickname attached to a long formal name. Everyone can refer to the exact same underlying thing quickly without repeating that full formal description every single time it comes up.

---

## 9. Common Mistakes

- Expecting a type alias to merge automatically the way a repeated interface does
- Overusing an alias for a type simple enough to just write out directly
- Forgetting a type alias is purely a compile time convenience with no runtime value
- Choosing between an interface and a type alias inconsistently across the same codebase

---

## 10. Key Takeaways

- A type alias gives an existing type a new reusable name
- It can name any type including a union primitive or object shape
- An interface is limited specifically to describing an object's own shape
- A type alias can reference other type aliases to build up complex types
- A repeated type alias name raises an error rather than merging like an interface

