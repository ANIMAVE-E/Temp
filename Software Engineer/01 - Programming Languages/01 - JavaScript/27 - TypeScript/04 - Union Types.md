# Union Types

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-union-types

Type aliases showed types could be combined and named in flexible ways beyond what a plain interface alone could express.

A union type is one of the most useful combinations of all since it lets a single value legitimately be any one of several different listed types rather than being locked to just one.

![A union type allows a value to be one of several listed types](../images/js-union-types/1789587364362-295983914.png)

*TypeScript accepts any value matching at least one of those listed types*

---

## 1. Writing A Basic Union Type

A pipe character placed between two or more types forms a union accepting any value matching at least one of the types listed on either side.

![A pipe character joins two or more types into one union type](../images/js-union-types/1789587365454-77439328.png)

*Either type on either side of the pipe is accepted by that union*

```javascript
// let id: string | number;
let id = "abc123";
id = 42;
console.log(typeof id === "string" || typeof id === "number");
```

---

## 2. Why Union Types Matter

Real data often genuinely varies in shape such as an identifier that could legitimately arrive as either a string or a number and a union type expresses that reality honestly instead of forcing an artificial single type.

```javascript
function formatId(id) {
    return typeof id === "number" ? "#" + id : id;
}
console.log(formatId(42) === "#42");
console.log(formatId("abc") === "abc");
```

---

## 3. Union Types With A Type Alias

Naming a union through a type alias avoids repeating that exact same pipe separated list everywhere the same combination of types is actually needed.

```javascript
// type Identifier = string | number;
// let userId: Identifier = "u1";
let userId = "u1";
console.log(typeof userId === "string" || typeof userId === "number");
```

> 💡 **What Is A Union Type?**
> 
> A union type lets a single value be any one of several listed types joined together with a pipe character. TypeScript accepts a value matching at least one member of that union rather than requiring just one fixed type.

---

## 4. Unions Of Literal String Values

A union built from specific literal string values rather than the broader string type restricts a variable to exactly that fixed limited set of acceptable options.

![A union of literal string values restricts a variable to a fixed limited set](../images/js-union-types/1789587366236-845075309.png)

*Only the exact listed strings are acceptable rather than any arbitrary string*

```javascript
// let status: "pending" | "active" | "done";
let status = "active";
console.log(["pending", "active", "done"].includes(status));
```

---

## 5. Union Types In Function Parameters

A function parameter typed as a union accepts any of the listed types letting that same function handle several genuinely different input shapes through one single signature.

```javascript
// function printId(id: string | number) {
//     console.log(id);
// }
function printId(id) {
    return typeof id;
}
console.log(printId(42) === "number");
console.log(printId("abc") === "string");
```

---

## 6. Narrowing A Union Type

A runtime check like typeof lets TypeScript narrow a broader union down to one specific member inside that check's branch which the next two topics cover in far more depth.

![A runtime check narrows a union type down to one specific member](../images/js-union-types/1789587367154-653078011.png)

*This narrowing process is exactly what the next two topics explore in depth*

```javascript
function describe(value) {
    if (typeof value === "number") {
        return "a number: " + value;
    }
    return "a string: " + value;
}
console.log(describe(5) === "a number: 5");
```

---

## 7. Unions Of Object Shapes

A union can combine entire object shapes too letting a single variable legitimately hold one of several genuinely different structured object types.

| Union Member | Example Shape |
|---|---|
| Circle | radius property |
| Square | side property |

> **Discriminated Unions Add A Shared Tag**
> 
> A shared property like a kind field present on every union member makes narrowing between differently shaped objects especially reliable and easy to read.

---

## 8. An Analogy For Union Types

A union type behaves like a door accepting several different valid keys rather than being cut for just one single specific key shape.

> 💡 **An Analogy For Union Types**
> 
> A union type is like a door accepting several different valid keys. Any key matching one of the accepted shapes opens it rather than the door being cut for just one single specific key.

---

## 9. Common Mistakes

- Accessing a property only some union members actually have without narrowing first
- Confusing a union of literal strings with the broader plain string type
- Writing a union so broad it barely constrains anything meaningfully
- Forgetting each union member needs its own handling inside a narrowing branch

---

## 10. Key Takeaways

- A union type lets a value be any one of several listed types
- A pipe character separates each type listed inside the union
- A union of literal strings restricts a value to a fixed limited set
- A runtime check narrows a broader union down to one specific member
- Unions can combine entire object shapes not just simple primitive types

