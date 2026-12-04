# Data Privacy

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-data-privacy

The previous topic mentioned in passing that closures can keep a variable genuinely private. This topic takes that idea and turns it into a practical and repeatable pattern.

Real data privacy in JavaScript almost always comes down to exactly this technique so understanding it well pays off across a huge range of everyday code.

![A variable with no door in from outside](../images/js-data-privacy/1789288960067-864802377.png)

*This is the entire foundation the rest of this topic builds on*

---

## 1. Why Plain Objects Don't Give You Privacy

A normal object property is always readable and writable from anywhere that has a reference to that object and nothing stops outside code from reaching in and changing it directly.

> 💡 **What Does Private Actually Mean Here?**
> 
> Private in this context means a piece of data that cannot be read or changed except through specific functions chosen to expose it. JavaScript objects don't provide this by default so closures became the classic way to achieve it before newer language features arrived.

```javascript
let account = { balance: 100 };
account.balance = -500; // nothing stops this direct overwrite at all
console.log(account.balance); // -500
```

---

## 2. Using A Closure For Privacy

Declaring a variable inside a function and returning only specific methods that touch it keeps that variable completely unreachable from outside code.

![Two very different levels of protection](../images/js-data-privacy/1789288962233-615688632.png)

*Only the closure version actually blocks direct outside access*

```javascript
function createAccount() {
    let balance = 100;

    return {
        deposit: function(amount) {
            balance += amount;
        },
        getBalance: function() {
            return balance;
        }
    };
}

let account = createAccount();
account.deposit(50);
console.log(account.getBalance()); // 150
// console.log(account.balance); // undefined, balance is not directly reachable
```

---

## 3. Hiding Internal Helper Functions Too

A closure can hide entire helper functions and not just plain values which lets an object expose a clean simple interface while keeping its implementation details completely out of reach.

![A clean public surface hiding a messier private interior](../images/js-data-privacy/1789288963335-239927946.png)

*This pattern is often called the module pattern*

```javascript
function createLogger() {
    function formatMessage(message) {
        return "[LOG] " + message; // an internal helper nobody outside needs to see
    }

    return {
        log: function(message) {
            console.log(formatMessage(message));
        }
    };
}

let logger = createLogger();
logger.log("Server started"); // [LOG] Server started
```

---

## 4. Adding Validation Through A Private Setter

Because the only way to change a private variable is through the functions you expose those functions can validate any new value before accepting it.

![Validation becomes unavoidable rather than optional](../images/js-data-privacy/1789288964282-823029929.png)

*Outside code has no way to bypass the check since there's no direct path to the variable at all*

```javascript
function createAccount() {
    let balance = 0;

    return {
        deposit: function(amount) {
            if (amount <= 0) {
                console.log("Deposit must be positive");
                return;
            }
            balance += amount;
        },
        getBalance: function() {
            return balance;
        }
    };
}

let account = createAccount();
account.deposit(-50); // Deposit must be positive
console.log(account.getBalance()); // 0
```

> **Modern JavaScript offers an alternative worth knowing**
> 
> Classes now support genuinely private fields using a hash prefix covered in a later module and that achieves similar privacy with different syntax. Closures remain common for standalone objects and factory functions outside of classes.

---

## 5. A Counter Module Example

A small counter combining several of these ideas together shows the pattern in a complete practical form.

```javascript
function createCounter(start) {
    let count = start;

    return {
        increment: function() { count++; return count; },
        decrement: function() { count--; return count; },
        current: function() { return count; }
    };
}

let counter = createCounter(10);
console.log(counter.increment()); // 11
console.log(counter.decrement()); // 10
console.log(counter.current());   // 10
```

> 💡 **An Analogy For Closure Based Privacy**
> 
> A closure with a returned public interface is like a vending machine. You can press the buttons on the outside to get a snack or check what's available but there's no way to reach in and rearrange the inventory directly since the actual mechanism stays sealed away inside.

---

## 6. Read Only Access With No Setter At All

Leaving out any method that changes a private variable makes it effectively read only from outside code and that's useful for values that should never change once a closure is created.

```javascript
function createId(value) {
    return {
        getId: function() { return value; }
        // no setter at all, value can never be changed once this closure exists
    };
}

let id = createId("user-123");
console.log(id.getId()); // user-123
```

---

## 7. Combining Closures With Object.freeze

Freezing the returned object using the same Object.freeze covered back in the property descriptors topic adds an extra layer preventing anyone from replacing or removing the exposed methods themselves.

```javascript
function createAccount() {
    let balance = 0;
    return Object.freeze({
        deposit: function(amount) { balance += amount; },
        getBalance: function() { return balance; }
    });
}

let account = createAccount();
account.deposit = function() { console.log("hijacked"); }; // silently ignored
account.deposit(50);
console.log(account.getBalance()); // 50
```

---

## 8. Common Real World Uses

| Use Case | What The Closure Hides |
|---|---|
| A counter or id generator | The running count or the last generated id |
| An API client | An access token or a base configuration object |
| A cache | The stored entries and the internal lookup logic |
| A form validator | Internal rule definitions that shouldn't be tampered with |

---

## 9. Common Mistakes

- Returning the private variable directly from a method instead of only ever reading or updating it internally
- Forgetting to validate input inside an exposed method and defeating the entire point of the privacy pattern
- Assuming a plain object property offers the same protection as a closure without actually testing it
- Adding unnecessary closure based privacy for values that never actually needed protecting in the first place

---

## 10. Key Takeaways

- A plain object property offers no real protection since it's always directly reachable from outside code
- A closure keeps a variable reachable only through the specific functions returned alongside it
- This pattern can hide internal helper functions in addition to plain values
- Exposed methods can validate any change to a private variable since there's no way around them
- Classes offer an alternative private field syntax covered later but closures remain a common and reliable tool outside of classes

