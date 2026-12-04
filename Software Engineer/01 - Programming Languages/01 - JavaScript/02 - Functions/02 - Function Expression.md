# Function Expression

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-function-expression

A function doesn't always need a name of its own sitting right after the function keyword. Sometimes the most natural thing to do is create a function and immediately hand it to a variable or an argument slot or a property the same way you would any other value.

That's exactly what a function expression is and this topic covers how it works and how it differs from the function declaration you already know and why the difference actually matters.

![A function expression stored in a variable](../images/js-function-expression/1789280405449-335213419.png)

*The function itself has no name of its own here since the variable is what you call it by*

---

## 1. What A Function Expression Actually Is

A function expression creates a function as part of an expression rather than as a standalone statement and it's most commonly done by assigning it directly to a variable.

> 💡 **What Is A Function Expression?**
> 
> A function expression is a function defined and treated as a value typically written as const someName = function() { }. Instead of the function itself carrying a name at the top level like a declaration does a variable holds a reference to it instead.

---

## 2. Writing A Function Expression

The function keyword still appears but now it sits on the right side of an assignment rather than starting the statement.

```javascript
const greet = function() {
    console.log("Hello there!");
};

greet(); // Hello there!
```

---

## 3. Function Expressions Can Take Parameters Too

Everything you already know about parameters and return values from a function declaration carries over unchanged.

```javascript
const add = function(a, b) {
    return a + b;
};

console.log(add(3, 4)); // 7
```

---

## 4. Named Versus Anonymous Function Expressions

Most function expressions skip giving the function itself a name and rely entirely on the variable which makes them anonymous. You can also give the function its own internal name for clearer debugging.

![An anonymous expression versus a named one](../images/js-function-expression/1789280407590-130063145.png)

*The internal name only shows up in stack traces and doesn't change how you call the function*

```javascript
const anon = function() {
    console.log("I have no name of my own");
};

const named = function sayHi() {
    console.log("My internal name is sayHi");
};

anon();
named();
```

---

## 5. Function Expressions Are Not Hoisted The Same Way

A function declaration is fully available before its line runs because the whole function gets hoisted. A function expression only hoists the variable it's attached to and never the function itself so calling it too early fails.

![Hoisting works very differently for each](../images/js-function-expression/1789280406739-781366743.png)

*Only the variable name exists early on since the function value isn't there yet*

```javascript
// sayBye(); // this would throw an error here

const sayBye = function() {
    console.log("Bye!");
};

sayBye(); // this works because we're past the assignment now
```

> **The error looks different depending on the declaration keyword**
> 
> Calling a let or const function expression too early throws a ReferenceError because of the temporal dead zone while calling a var one too early gives undefined is not a function instead since var gets hoisted with an initial value of undefined.

---

## 6. Passing A Function Expression As An Argument

Because a function expression is just a value it can be written directly where an argument is expected instead of being stored in a variable first.

```javascript
setTimeout(function() {
    console.log("This runs after the delay");
}, 0);
```

![Where function expressions really pull their weight](../images/js-function-expression/1789280408504-608128244.png)

*Being usable as a plain value is what makes them so common as arguments and object properties*

---

## 7. Storing A Function Expression On An Object

A function expression fits naturally as the value of an object property and that's how objects end up with their own methods.

```javascript
const calculator = {
    add: function(a, b) {
        return a + b;
    }
};

console.log(calculator.add(5, 6)); // 11
```

---

## 8. An Analogy For Declarations Versus Expressions

> 💡 **Two Ways To Get A Tool**
> 
> A function declaration is like a tool that's already hanging on the wall of the workshop before you even walk in and ready to grab anytime. A function expression is more like a tool you build on the spot and hand directly to whoever needs it right then whether that's a variable or another function waiting for an argument.

---

## 9. When To Reach For Each One

| Situation | Better Choice |
|---|---|
| A reusable function you'll call from many places | Function declaration for the early hoisting |
| A one off function passed straight into another call | Function expression written inline |
| A function whose creation depends on a condition | Function expression since it's just a value |

---

## 10. Common Mistakes

- Calling a function expression before the line where it's assigned and hitting an error
- Assuming a function expression hoists exactly like a function declaration does
- Forgetting the semicolon after a function expression assignment since it's a statement ending in a value
- Naming every anonymous function expression the same generic thing which makes debugging harder

---

## 11. Key Takeaways

- A function expression creates a function as a value and usually assigns it to a variable
- Only the variable is hoisted with a function expression and never the function itself
- A function expression can be named internally for clearer stack traces or left anonymous
- Function expressions fit naturally as arguments and as object property values
- Choose a declaration for early reusable functions and an expression for inline or conditional ones

