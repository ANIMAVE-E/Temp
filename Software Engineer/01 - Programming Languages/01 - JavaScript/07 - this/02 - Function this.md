# Function this

*JavaScript › this*

Source: https://algorithmxlr8.io/languages/javascript/module-7-this/js-function-this

The previous topic covered this at the very top level of a script. Once code moves inside an actual function it starts behaving very differently and depends heavily on how that function gets called.

This topic focuses specifically on this inside a plain regular function and covers the default rules that apply before any of the special cases covered in the rest of this module come into play.

![this is decided at call time and not at definition time](../images/js-function-this/1789290701814-189255790.png)

*This single idea explains almost every confusing this related bug in JavaScript*

---

## 1. this Is Decided When A Function Is Called

Unlike a variable captured by a closure this is not fixed based on where a function was written. It's determined fresh every single time that function is actually called.

> 💡 **What Decides this Inside A Function?**
> 
> The value of this inside a regular function is determined by how that function is called and not by where it was defined. The exact same function can receive a completely different this on each separate call depending on the call itself.

---

## 2. Calling A Function Plainly

A function called with nothing in front of it and no object and no dot falls back to a default value for this rather than pointing at anything meaningful.

![The plain call is the simplest and most common source of confusion](../images/js-function-this/1789290702845-256016014.png)

*Neither of these defaults is usually what a beginner expects*

```javascript
function showThis() {
    "use strict";
    console.log(this);
}

showThis(); // undefined, called with nothing in front of it
```

---

## 3. Calling A Function As A Method

Attaching a function to an object and calling it through that object gives this a genuinely useful value equal to the object it was called through.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        console.log(this.name);
    }
};

user.greet(); // Asha, this refers to user
```

---

## 4. A Detached Method Loses Its this

Copying a method out into a plain variable and calling it from there breaks its connection to the original object completely since this depends entirely on how a function is called rather than where it came from.

![A surprisingly common source of bugs](../images/js-function-this/1789290703560-332735794.png)

*This exact scenario shows up constantly with callbacks and event handlers*

```javascript
let user = {
    name: "Asha",
    greet: function() {
        "use strict";
        console.log(this.name);
    }
};

let greetFn = user.greet;
// greetFn(); // TypeError, this is undefined here since it was called plainly
```

> **This is exactly why callbacks lose their this so often**
> 
> Passing a method as a callback such as into setTimeout or an event listener calls that function plainly later on and this same detachment happens even though the code looks like it should still be connected to the original object.

---

## 5. Nested Regular Functions Don't Inherit this

A regular function defined inside a method doesn't automatically share that method's this. It gets its own separate default this when called plainly and that surprises a lot of people the first time they hit it.

![A nested function starts fresh with its own this](../images/js-function-this/1789290704162-337210448.png)

*Arrow functions covered in the next topic fix exactly this specific problem*

```javascript
let user = {
    name: "Asha",
    greet: function() {
        "use strict";
        function inner() {
            console.log(this); // undefined, inner was called plainly on its own
        }
        inner();
    }
};

user.greet();
```

---

## 6. A Common Old Workaround: Saving this In A Variable

Before arrow functions existed saving this into a regular variable often called self or that was a common way to keep access to it inside a nested function.

```javascript
let user = {
    name: "Asha",
    greet: function() {
        let self = this; // saved before entering the nested function
        function inner() {
            console.log(self.name); // reaches this through the saved variable instead
        }
        inner();
    }
};

user.greet(); // Asha
```

> 💡 **An Analogy For this In A Regular Function**
> 
> this inside a regular function is like a name tag handed out fresh at the door of every single meeting depending entirely on how that meeting was entered. Walking in through the front door gives one name tag while sneaking in through a side entrance gives a completely different one even though it's the same person attending both times.

---

## 7. Non Strict Mode's Fallback To The Global Object

Without strict mode a plainly called function's this falls back to the global object instead of undefined and that's a legacy default that strict mode was introduced partly to remove.

```javascript
function showThisNonStrict() {
    console.log(typeof this); // object, some form of the global object in non strict code
}

showThisNonStrict();
```

---

## 8. Comparing this Across Different Call Styles

| Call Style | What this Refers To |
|---|---|
| A plain call with no object | undefined in strict mode or the global object otherwise |
| A method call through an object | The object the method was called through |
| A nested regular function inside a method | Its own default this rather than the method's |

---

## 9. Common Mistakes

- Assuming a method keeps its connection to this after being copied into a plain variable
- Forgetting that a nested regular function doesn't inherit its enclosing method's this
- Passing a method directly as a callback and being surprised when this no longer points where expected
- Confusing where a function is written with how it's actually called when reasoning about this

---

## 10. Key Takeaways

- this inside a regular function is decided by how that function is called and not where it was defined
- A plain call with no object in front of it falls back to undefined in strict mode
- Calling a function as a method gives this the value of the object it was called through
- A method detached from its object and called plainly loses access to that object through this
- A nested regular function does not inherit its enclosing method's this and gets its own default instead

