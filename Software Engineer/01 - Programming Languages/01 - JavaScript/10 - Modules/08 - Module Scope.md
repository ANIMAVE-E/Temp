# Module Scope

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-module-scope

An earlier module covered global scope and function scope and block scope in detail and walked through the scope chain that connects them all together.

Module scope adds one more layer to that same chain and this topic covers exactly where it fits and how it differs from the global scope it quietly replaces for anything written inside a module file.

![Module scope sits as its own distinct layer](../images/js-module-scope/1789370035496-717410579.png)

*Every top level variable in a module lives here rather than in true global scope*

---

## 1. What Module Scope Actually Is

Module scope is the scope every module file's top level code runs inside and replaces the shared global scope a plain script would otherwise use.

> 💡 **What Is Module Scope?**
> 
> Module scope is a scope unique to each individual module file and holds whatever variables that file declares at its top level. It behaves like its own private version of global scope and stays isolated from every other module's own top level scope.

---

## 2. Where Module Scope Sits In The Scope Chain

Module scope sits between true global scope and function scope and a function declared inside a module reaches outward through its module scope before it would ever reach true global scope.

![One more layer added to the familiar scope chain](../images/js-module-scope/1789370036425-235330424.png)

*This extends the exact same lookup pattern covered back in the scope chain topic*

```javascript
let moduleVariable = "lives in module scope";

function example() {
    console.log(moduleVariable); // reaches outward through module scope to find it
}

example();
```

---

## 3. Every Module Gets Its Own Separate Scope

Two separate module files each get their own completely independent module scope so a variable declared with the same name in both never actually collides.

![Complete isolation between separate module files](../images/js-module-scope/1789370037055-971838766.png)

*This is exactly the private by default behavior introduced back in the ES modules topic explained through the scope chain lens*

```javascript
// mathUtils.js
{
    let value = "from mathUtils";
    console.log(value);
}

// dateUtils.js
{
    let value = "from dateUtils";
    console.log(value);
}
// these two never collide, each file's value lives in its own separate module scope
```

---

## 4. export Is The Only Way Out Of Module Scope

A variable declared at a module's top level stays trapped in that module's scope unless it's specifically exported using the exact mechanism covered fully in the export topic earlier in this module.

![export is the single deliberate exit from module scope](../images/js-module-scope/1789370037741-932433148.png)

*Without it nothing inside module scope is ever reachable from outside that file*

---

## 5. Module Scope Versus var's Old Global Behavior

A var declared at the top level of a plain script used to attach itself to the actual global object but a var declared at a module's top level stays confined to that module's own scope instead.

```javascript
// inside a module
var moduleLevelVar = "confined to module scope here";
console.log(typeof globalThis.moduleLevelVar); // undefined, var doesn't leak out of module scope
```

> **This connects directly back to the global scope topic**
> 
> The earlier global scope topic showed var attaching itself to the actual global object in a plain script. Module scope removes that specific behavior entirely since a module's top level was never true global scope in the first place.

---

## 6. Functions Nested Inside A Module Still Follow Function Scope Rules

A function declared inside a module still creates its own regular function scope exactly as covered in the earlier scope module and module scope simply acts as its outer enclosing scope instead of true global scope.

```javascript
let name = "Asha";

function greet() {
    let greeting = "Hello"; // function scope, nested inside module scope
    console.log(greeting + " " + name);
}

greet(); // Hello Asha
```

> 💡 **An Analogy For Module Scope**
> 
> Module scope is like a private office inside a larger office building rather than an open plaza shared by the entire city. Anyone inside that specific office can see everything within its own walls but nothing inside it becomes visible to the outside world unless it's deliberately carried out through the door meaning export.

---

## 7. Block Scope Still Nests Inside Module Scope

A let or const declared inside an if statement or a loop at a module's top level still respects block scope exactly as covered in the earlier scope module and nests one level deeper than module scope itself.

```javascript
if (true) {
    let blockScoped = "only visible inside this block";
    console.log(blockScoped);
}
// console.log(blockScoped); // ReferenceError, block scope still applies here
```

---

## 8. Module Scope Runs In Strict Mode

Every module's top level code along with everything nested inside it runs in strict mode automatically and revisits the exact detail covered back in the ES modules topic through the scope lens.

```javascript
// inside a module's top level code
function example() {
    console.log(this); // undefined, strict mode applies throughout module scope
}
example();
```

---

## 9. Common Mistakes

- Assuming a variable declared at a module's top level is automatically available in every other file
- Expecting var inside a module to attach itself to the global object the way it does in a plain script
- Forgetting module scope sits between global scope and function scope rather than replacing the whole scope chain
- Treating two modules that happen to share a variable name as though they'd actually collide

---

## 10. Key Takeaways

- Module scope is the private scope every module file's top level code runs inside
- It sits between true global scope and function scope in the overall scope chain
- Every module gets its own completely separate scope so identical variable names in different files never collide
- export is the only deliberate way a value leaves its module's own scope
- var loses its old habit of attaching to the global object once it's inside module scope

