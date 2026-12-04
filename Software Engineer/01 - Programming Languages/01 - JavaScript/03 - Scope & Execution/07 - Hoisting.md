# Hoisting

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-hoisting

You've already seen hoisting show up sideways in earlier topics all the way from a function declaration being callable before its own line to var quietly leaking a value of undefined.

This topic pulls all of that together into one clear picture of what hoisting actually is and why var and function declarations and let and const each behave so differently under it.

![Hoisting happens before a single line of code actually runs](../images/js-hoisting/1789282838883-18568481.png)

*This is the same creation phase covered in the execution context topic*

---

## 1. What Hoisting Actually Is

Hoisting is the behavior where JavaScript registers variable and function declarations in a scope before executing any of the code in that scope line by line.

> 💡 **What Is Hoisting?**
> 
> Hoisting is the name given to how JavaScript sets up declarations in advance during a scope's creation phase and this makes certain names usable even on lines that appear before where they were actually declared. It isn't literally moving code around and it's simply how the creation phase already covered in an earlier topic works.

---

## 2. How var Gets Hoisted

A variable declared with var gets its name registered early and automatically starts out as undefined until the line with the actual assignment runs.

![var is hoisted but its value is not](../images/js-hoisting/1789282839761-952083602.png)

*This is exactly why reading a var before its assignment line gives undefined instead of an error*

```javascript
console.log(score); // undefined, not an error
var score = 100;
console.log(score); // 100
```

---

## 3. How Function Declarations Get Hoisted

A function declaration is hoisted completely along with its entire body which is why it can be called from anywhere in its scope even before the line where it's written.

![Function declarations get the full treatment](../images/js-hoisting/1789282840381-36857246.png)

*Nothing about a function declaration is missing during the creation phase*

```javascript
sayHello(); // Hello! works fine even though it's called before the definition

function sayHello() {
    console.log("Hello!");
}
```

---

## 4. Function Expressions Are Not Hoisted The Same Way

Only the variable holding a function expression gets hoisted and not the function itself so calling it too early fails the same way any other early variable access would.

```javascript
// sayBye(); // TypeError, sayBye is not a function yet

var sayBye = function() {
    console.log("Bye!");
};

sayBye(); // works fine now
```

---

## 5. How let And const Get Hoisted

let and const declarations are hoisted too but without a usable value attached to them yet so referencing one before its declaration line throws an error instead of quietly returning undefined.

![Hoisted but not usable yet](../images/js-hoisting/1789282840979-441650456.png)

*The next topic covers this exact in between state in much more depth*

```javascript
// console.log(total); // ReferenceError, total is in the temporal dead zone here
let total = 50;
console.log(total); // 50
```

> **This in between period has its own name**
> 
> The stretch between a let or const variable being hoisted and the line where it's actually declared is called the temporal dead zone and that's the entire focus of the very next topic.

---

## 6. Function Declarations Win Over var With The Same Name

When a var and a function declaration share the exact same name in the same scope the function declaration takes priority during hoisting.

```javascript
console.log(typeof example); // function

var example = "a string";
function example() {
    console.log("I'm a function");
}

console.log(typeof example); // string, the assignment overwrote it during execution
```

---

## 7. Classes Are Hoisted Like let And const

A class declaration is hoisted in the same in between way as let and const and its name exists early but cannot actually be used until the line where the class is defined.

```javascript
// let obj = new Example(); // ReferenceError

class Example {
    greet() {
        console.log("Hi from Example");
    }
}

let obj = new Example(); // works fine here
```

> 💡 **An Analogy For Hoisting**
> 
> Hoisting is like a venue reserving every guest's name tag at the front desk before the event even starts. A function declaration walks in with the full name tag ready to go while a let or const guest has a name tag reserved but isn't allowed to pick it up and use it until their official arrival time.

---

## 8. A Table Comparing Every Declaration Type

| Declaration | Hoisted? | Usable Before Its Line? |
|---|---|---|
| var | Yes | Yes but only as undefined |
| function declaration | Yes fully | Yes completely usable |
| let and const | Yes without a value | No throws a ReferenceError |
| class | Yes without a value | No throws a ReferenceError |

---

## 9. Common Mistakes

- Assuming let and const are not hoisted at all instead of understanding they're hoisted without a usable value
- Relying on a var being undefined early on as if that were intentional rather than a hoisting quirk to avoid
- Forgetting that a function expression stored in a var only has its variable hoisted and not the function itself
- Declaring a variable and a function with the same name in one scope without realizing the function wins during hoisting

---

## 10. Key Takeaways

- Hoisting is how JavaScript registers declarations during a scope's creation phase before any code actually runs
- var is hoisted and starts out as undefined until its assignment line executes
- A function declaration is hoisted completely including its body and can be called before its written line
- let and const are hoisted but stay unusable until their declaration line runs and that period is called the temporal dead zone
- Classes follow the same hoisted but unusable pattern as let and const

