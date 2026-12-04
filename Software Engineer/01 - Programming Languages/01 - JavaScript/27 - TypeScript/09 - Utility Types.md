# Utility Types

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-utility-types

Generics showed how a type parameter lets a single reusable definition adapt to whatever type actually gets passed in.

Utility types are TypeScript's own built in generic helpers applying that exact same idea to derive a brand new type directly from an existing one without redefining it from scratch.

![A built in utility type derives a new type directly from an existing one](../images/js-utility-types/1789587827763-894193276.png)

*This avoids redefining a related type completely from scratch every time*

---

## 1. Partial Makes Every Property Optional

Partial wraps an existing type and marks every single one of its properties optional which is especially useful for representing a partial update to an object.

![Partial marks every property of an existing type optional](../images/js-utility-types/1789587828782-948867220.png)

*This suits representing a partial update rather than a complete object*

```javascript
// type User = { name: string; age: number };
// function updateUser(updates: Partial<User>) { }
function updateUser(updates) {
    return updates;
}
let result = updateUser({ name: "Maya" });
console.log(result.name === "Maya");
console.log(result.age === undefined);
```

---

## 2. Required Makes Every Property Mandatory

Required does the exact opposite of Partial by stripping away optionality entirely which forces every listed property to actually be present on the resulting type.

```javascript
// type Config = { host?: string; port?: number };
// function connect(config: Required<Config>) { }
function connect(config) {
    return typeof config.host === "string" && typeof config.port === "number";
}
console.log(connect({ host: "localhost", port: 3000 }) === true);
```

---

## 3. Pick And Omit Trim A Type's Properties

Pick keeps only the specifically chosen properties from a type while Omit does the reverse by removing exactly the chosen properties and keeping everything else.

![Pick keeps only chosen properties while Omit removes exactly the chosen ones](../images/js-utility-types/1789587829532-785199150.png)

*Both utilities trim an existing type down without redefining it manually*

```javascript
// type User = { id: string; name: string; password: string };
// type PublicUser = Omit<User, "password">;
let user = { id: "u1", name: "Maya", password: "secret" };
let { password, ...publicUser } = user;
console.log(publicUser.password === undefined);
console.log(publicUser.name === "Maya");
```

> 💡 **What Are Utility Types?**
> 
> Utility types are TypeScript's own built in generic helpers deriving a new type directly from an existing one. Partial makes properties optional while Required makes them mandatory and Pick or Omit trim which properties a type keeps.

---

## 4. Record Builds An Object Type From Key And Value Types

Record takes a key type and a value type together producing an object type mapping every one of those keys to that exact value type.

![Record combines a key type and a value type into a mapped object type](../images/js-utility-types/1789587830382-329684190.png)

*Every key in the resulting type maps consistently to that same value type*

```javascript
// type Scores = Record<string, number>;
let scores = { math: 90, science: 85 };
console.log(Object.values(scores).every(v => typeof v === "number"));
```

---

## 5. Readonly Locks Every Property

Readonly wraps a type marking every one of its properties readonly which the compiler then enforces by rejecting any later attempt to reassign one.

```javascript
// type Point = { x: number; y: number };
// let origin: Readonly<Point> = { x: 0, y: 0 };
let origin = Object.freeze({ x: 0, y: 0 });
origin.x = 5;
console.log(origin.x === 0);
```

---

## 6. ReturnType Extracts A Function's Return Type

ReturnType inspects an existing function and extracts exactly the type that function returns which avoids manually duplicating a return type that's already defined by the function itself.

```javascript
// function createUser() { return { id: "u1", name: "Maya" }; }
// type NewUser = ReturnType<typeof createUser>;
function createUser() {
    return { id: "u1", name: "Maya" };
}
let user = createUser();
console.log(typeof user.id === "string" && typeof user.name === "string");
```

> **Utility Types Are Purely Compile Time**
> 
> Every utility type disappears entirely once TypeScript compiles down into plain JavaScript since they only ever shape how the compiler checks code rather than affecting anything at runtime.

---

## 7. Exclude And NonNullable

Exclude removes specific members from a union while NonNullable removes just null and undefined which is a common cleanup step before working with a value that must genuinely always exist.

```javascript
// type Status = "pending" | "active" | "done";
// type ActiveOrDone = Exclude<Status, "pending">;
let status = "active";
let excluded = ["pending"];
console.log(excluded.includes(status) === false);
```

---

## 8. An Analogy For Utility Types

Utility types behave like a set of stencils each cutting a slightly different derived shape from the exact same original template without ever needing that template redrawn by hand.

> 💡 **An Analogy For Utility Types**
> 
> Utility types are like a set of stencils each cutting a slightly different derived shape from the exact same original template. The original template never needs to be redrawn by hand for every new derived shape.

---

## 9. Common Mistakes

- Manually recreating a type Partial or Pick could already derive automatically
- Confusing Pick which keeps chosen properties with Omit which removes them
- Forgetting Readonly's enforcement is purely a compile time check not a runtime one
- Reaching for Record when a more specific interface would communicate intent better

---

## 10. Key Takeaways

- Utility types derive a new type directly from an existing one
- Partial makes every property optional while Required makes them all mandatory
- Pick keeps chosen properties while Omit removes exactly those chosen ones
- Record maps every key of a given type to a consistent value type
- ReturnType extracts a function's own return type automatically

