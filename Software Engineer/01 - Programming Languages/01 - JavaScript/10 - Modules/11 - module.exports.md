# module.exports

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-moduleexports

The previous topic covered require in depth and that's the function that loads a module and returns whatever it exported.

This topic covers the other half of that exchange in CommonJS called module.exports itself along with a classic gotcha involving its shorthand cousin exports.

![module.exports decides what require actually returns](../images/js-moduleexports/1789370910720-346810275.png)

*This is CommonJS's direct equivalent to export covered earlier in this module*

---

## 1. What module.exports Actually Is

module.exports is a property automatically available inside every CommonJS file and whatever value it holds when that file finishes running is exactly what require returns for it.

> 💡 **What Is module.exports?**
> 
> module.exports is an object every CommonJS file has automatically and starts out empty by default. Assigning something to it decides exactly what another file receives when it requires that module whether that's a single function or a whole object of several exports.

---

## 2. Exporting A Single Value

Assigning directly to module.exports replaces the entire export with whatever was assigned and is commonly a single function or class representing the module's one main purpose.

![A direct assignment replaces everything](../images/js-moduleexports/1789370911836-814967038.png)

*This is CommonJS's equivalent to the default export covered earlier in this module*

```javascript
class Calculator {
    add(a, b) {
        return a + b;
    }
}

module.exports = Calculator;
// require would return the Calculator class itself directly
```

---

## 3. Exporting Multiple Named Values

Attaching properties onto module.exports one at a time instead of replacing it entirely builds up an object holding several separate named exports.

![Building an object of exports piece by piece](../images/js-moduleexports/1789370912682-962353169.png)

*This is CommonJS's equivalent to the several named exports covered earlier in this module*

```javascript
function add(a, b) {
    return a + b;
}

function subtract(a, b) {
    return a - b;
}

module.exports.add = add;
module.exports.subtract = subtract;
// require would return an object with both add and subtract on it
```

---

## 4. An Alternative: Assigning A Whole Object At Once

Instead of attaching properties one at a time an entire object literal holding every export can be assigned to module.exports in a single statement.

```javascript
function add(a, b) { return a + b; }
function subtract(a, b) { return a - b; }

module.exports = {
    add: add,
    subtract: subtract
};
```

---

## 5. exports Is A Shortcut And Not A Separate Thing

Node also provides a plain exports variable that starts out pointing at the exact same object as module.exports purely as a shorter way to attach properties without typing module every time.

![A convenience shortcut with one important limitation](../images/js-moduleexports/1789370913401-788683168.png)

*The next section covers exactly where this shortcut breaks down*

```javascript
exports.add = function(a, b) {
    return a + b;
};
// this line behaves identically to module.exports.add = function...
```

---

## 6. The Classic exports Mistake

Reassigning exports directly instead of attaching a property to it breaks its connection to module.exports entirely since that line simply points the local exports variable somewhere new instead of changing what the module actually exports.

```javascript
// this does NOT work as most people expect
exports = function() {
    console.log("this function is lost");
};
// module.exports still points at the original empty object, not this new function

// the correct way to export a single function instead
module.exports = function() {
    console.log("this one actually works");
};
```

> **This is one of the most common CommonJS mistakes**
> 
> Always attach properties onto exports like exports.add = something or reassign module.exports directly for a single value but never reassign the plain exports variable itself expecting it to change what gets exported.

---

## 7. module.exports Versus export

module.exports plays the same overall role export does in an ES module but the two syntaxes are not interchangeable since a CommonJS file cannot use export the same way an ES module file does.

> 💡 **An Analogy For module.exports**
> 
> module.exports is like a single labeled outgoing tray sitting on a desk. Whatever ends up in that tray by the time the workday ends is exactly what gets picked up and delivered elsewhere whether that's one item or several items organized inside a folder placed in the tray.

---

## 8. Combining A Main Export With Extra Properties

A single main export can still carry additional properties attached directly onto it as a hybrid pattern some libraries use to offer one primary function alongside a few smaller related utilities.

```javascript
function add(a, b) {
    return a + b;
}

add.VERSION = "1.0.0";

module.exports = add;
console.log(module.exports(2, 3));    // 5
console.log(module.exports.VERSION); // 1.0.0
```

---

## 9. Common Mistakes

- Reassigning exports directly and expecting that to actually change what the module exports
- Mixing module.exports = something with exports.something = ... in a way that overwrites earlier exports
- Forgetting module.exports starts out as an empty object by default until something is assigned to it
- Confusing module.exports with the export keyword used in ES modules

---

## 10. Key Takeaways

- module.exports holds whatever value require ultimately returns for that file
- Assigning directly to module.exports replaces the entire export with one single value
- Attaching properties onto module.exports one at a time builds up several named exports instead
- exports is only a shortcut pointing at module.exports and reassigning it directly breaks that connection
- module.exports plays the same role as export in an ES module but uses a completely different syntax

