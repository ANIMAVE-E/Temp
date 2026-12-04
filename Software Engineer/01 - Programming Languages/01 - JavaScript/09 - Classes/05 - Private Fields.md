# Private Fields

*JavaScript › Classes*

Source: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-private-fields

The underscore convention covered back in the getters and setters topic was only ever a polite suggestion and nothing stopped outside code from ignoring it and reaching in directly anyway.

Private class fields finally give classes a way to enforce that privacy for real and this topic covers the syntax along with how it compares to the closure based privacy pattern covered in an earlier module.

![A hash prefix marks a field as genuinely private](../images/js-private-fields/1789368087546-750526187.png)

*Outside code simply cannot reach a field named this way not even by accident*

---

## 1. What A Private Field Actually Is

A private field is a class property whose name starts with a hash symbol and is reachable only from code written inside that exact same class.

> 💡 **What Is A Private Field?**
> 
> A private field is a class member whose name begins with a hash symbol and is enforced by the language itself to be inaccessible from outside the class body. Unlike an underscore prefix this isn't just a naming convention since attempting to reach it from outside code actually fails.

---

## 2. Declaring A Private Field

A private field is declared at the top of a class body with a hash in front of its name and then assigned to and read from using this.#fieldName inside the class's own methods.

```javascript
class Account {
    #balance = 0;

    deposit(amount) {
        this.#balance += amount;
    }

    getBalance() {
        return this.#balance;
    }
}

let account = new Account();
account.deposit(100);
console.log(account.getBalance()); // 100
```

---

## 3. Private Fields Are Genuinely Enforced

Trying to reach a private field from outside its class fails immediately with a syntax error rather than simply returning undefined and that's a real enforcement the underscore convention never offered.

![A convention versus an actual language guarantee](../images/js-private-fields/1789368088400-323101789.png)

*This is the single biggest upgrade private fields bring over the old underscore habit*

```javascript
class Account {
    #balance = 0;
}

let account = new Account();
// console.log(account.#balance); // SyntaxError, #balance is not accessible from here
```

---

## 4. Private Fields Versus Closure Based Privacy

Closure based privacy covered in an earlier module works by returning an object from a factory function while private fields achieve the same genuine privacy directly inside ordinary class syntax without that extra wrapping.

![Two different roads leading to the same real privacy](../images/js-private-fields/1789368088983-4410455.png)

*Private fields are usually the more natural fit whenever classes are already being used*

```javascript
class Account {
    #balance = 0;
    deposit(amount) {
        this.#balance += amount;
    }
    getBalance() {
        return this.#balance;
    }
}

let account = new Account();
account.deposit(50);
console.log(account.getBalance()); // 50
```

> **Both approaches remain valid depending on the situation**
> 
> Closures still make sense for privacy outside of classes entirely such as inside a plain factory function while private fields fit naturally once a class is already the chosen structure.

---

## 5. Private Methods Too

A method can be made private the exact same way as a field using a hash prefix and lets internal helper logic stay completely hidden from anything outside the class.

![Hidden helper logic reachable only from inside](../images/js-private-fields/1789368089617-617152310.png)

*This mirrors the internal helper function pattern covered back in the data privacy topic on closures*

```javascript
class Logger {
    #formatMessage(message) {
        return "[LOG] " + message;
    }

    log(message) {
        console.log(this.#formatMessage(message));
    }
}

let logger = new Logger();
logger.log("Server started"); // [LOG] Server started
```

---

## 6. Private Fields With Getters And Setters

A private field pairs naturally with a public getter and setter and exposes a controlled interface to it exactly the pattern covered back in the getters and setters topic.

```javascript
class Account {
    #balance = 0;

    get balance() {
        return this.#balance;
    }

    set balance(value) {
        if (value < 0) {
            console.log("Balance cannot be negative");
            return;
        }
        this.#balance = value;
    }
}

let account = new Account();
account.balance = 100;
console.log(account.balance); // 100
```

> 💡 **An Analogy For Private Fields**
> 
> A private field is like a locked drawer built directly into a piece of furniture rather than a drawer with a polite sticky note asking people not to open it. The lock is real and not just a request and only someone with the actual key built into that same piece of furniture can ever reach inside.

---

## 7. Static Private Fields

Combining the static keyword with a hash prefix creates a private field that belongs to the class itself rather than to any instance and tracks shared information no outside code can touch directly.

```javascript
class Counter {
    static #instanceCount = 0;

    constructor() {
        Counter.#instanceCount++;
    }

    static getInstanceCount() {
        return Counter.#instanceCount;
    }
}

new Counter();
new Counter();
console.log(Counter.getInstanceCount()); // 2
```

---

## 8. Checking Whether A Private Field Exists

The in operator works with a private field name to safely check whether a given object actually has that private field without ever exposing its value to the check itself.

```javascript
class Account {
    #balance = 0;

    static isAccount(obj) {
        return #balance in obj;
    }
}

let account = new Account();
console.log(Account.isAccount(account)); // true
console.log(Account.isAccount({}));       // false
```

---

## 9. Common Mistakes

- Trying to access a private field from outside the class using regular dot notation
- Forgetting the hash symbol needs to appear both where a private field is declared and everywhere it's used
- Assuming private fields work with an underscore prefix instead of the actual hash syntax
- Reaching for a whole closure based factory function when a simple private class field would have been enough

---

## 10. Key Takeaways

- A private field's name starts with a hash symbol and is only reachable from inside its own class
- Unlike an underscore prefix this privacy is genuinely enforced by the language itself
- Private fields achieve the same kind of real privacy closures offer but directly inside ordinary class syntax
- Methods can be made private the same way and hide internal helper logic from outside code
- A private field pairs naturally with a public getter and setter for controlled access

