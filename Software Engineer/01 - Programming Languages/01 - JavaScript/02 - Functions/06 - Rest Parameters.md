# Rest Parameters

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-rest-parameters

Sometimes you genuinely don't know ahead of time how many pieces of data a function will need to accept.

Rest parameters solve that problem cleanly letting a function scoop up any number of leftover arguments into one real array instead of forcing you to guess a fixed number of named parameters.

![Why rest parameters exist at all](../images/js-rest-parameters/1789280793493-280329811.png)

*Named parameters work great for a fixed shape but fall apart once the input count is open ended*

---

## 1. What A Rest Parameter Actually Is

A rest parameter is written with three dots before its name and it gathers every remaining argument into a proper array.

> 💡 **What Is A Rest Parameter?**
> 
> A rest parameter is a special parameter marked with three leading dots that collects all remaining arguments passed to a function into one genuine array. It always sits at the very end of the parameter list.

---

## 2. Basic Syntax

Placing three dots before a parameter name turns it into a rest parameter that captures everything from that point onward.

![The three dots do all the work](../images/js-rest-parameters/1789280794354-888588570.png)

*Whatever arguments land in that position all get bundled into a single array*

```javascript
function sum(...numbers) {
    let total = 0;
    for (const n of numbers) {
        total += n;
    }
    return total;
}

console.log(sum(1, 2, 3, 4)); // 10
console.log(sum(5));          // 5
```

---

## 3. A Rest Parameter Must Come Last

A rest parameter has to be the final parameter in the list because it collects every argument still remaining and leaves nothing behind for anything written after it.

![Position matters](../images/js-rest-parameters/1789280795706-65580333.png)

*A rest parameter can only ever appear at the end of the parameter list*

```javascript
function describe(name, ...traits) {
    console.log(name, "has traits:", traits);
}

describe("Asha", "curious", "focused", "kind");
// Asha has traits: [ 'curious', 'focused', 'kind' ]
```

---

## 4. Rest Parameters Are Real Arrays

Unlike the older arguments object a rest parameter is a genuine array from the moment it's created so every array method is available on it immediately.

![A real array beats an array like object](../images/js-rest-parameters/1789280796424-218819952.png)

*This is one of the biggest practical improvements rest parameters brought over the old arguments object*

```javascript
function getMax(...numbers) {
    return Math.max(...numbers);
}

console.log(getMax(4, 9, 2, 7)); // 9
```

---

## 5. Rest Parameters Work In Arrow Functions

Arrow functions don't get an arguments object of their own but they fully support rest parameters which makes rest the go to option for a variable length argument list in an arrow function.

```javascript
const combine = (...words) => words.join(" ");
console.log(combine("hello", "there", "friend")); // hello there friend
```

> **Rest is not the same as spread even though the syntax looks identical**
> 
> Three dots inside a function's parameter list is called rest and it gathers values together into an array. Three dots used when calling a function or building an array or object is called spread and it does the opposite job by expanding a collection back out into individual values.

---

## 6. Combining Rest With Named Parameters

A function can mix a fixed number of named parameters with a rest parameter as long as the rest parameter is listed last.

```javascript
function createReport(title, ...sections) {
    console.log("Report: " + title);
    sections.forEach(section => console.log("- " + section));
}

createReport("Q1 Summary", "Revenue", "Expenses", "Outlook");
```

> 💡 **An Analogy For Rest Parameters**
> 
> Named parameters are like reserved seats with a specific person's name on each one. A rest parameter is the open standing area behind those seats that can absorb any number of extra guests who show up without a specific reservation.

---

## 7. A Worked Example

A small logging function shows a required first argument paired with an open ended rest parameter for everything else.

```javascript
function logEvent(eventName, ...details) {
    console.log("Event:", eventName);
    console.log("Details:", details);
}

logEvent("login", "user123", "success", "web");
// Event: login
// Details: [ 'user123', 'success', 'web' ]
```

---

## 8. Rest Parameters Don't Count Toward Function.length

A function's length property reports how many parameters come before the first default value or rest parameter so a rest parameter is always excluded from that count entirely.

```javascript
function example(a, b, ...rest) {}
console.log(example.length); // 2, rest is not counted at all
```

---

## 9. Common Mistakes

- Trying to place a rest parameter anywhere other than the very end of the parameter list
- Confusing rest and spread just because they share the same three dot syntax
- Declaring more than one rest parameter in the same function which isn't allowed at all
- Reaching for the old arguments object out of habit when a rest parameter would be simpler and clearer

---

## 10. Key Takeaways

- A rest parameter uses three leading dots to collect every remaining argument into a real array
- A rest parameter must always be the last one in a function's parameter list
- Rest parameters support every normal array method unlike the older arguments object
- Rest works fine inside arrow functions even though those functions have no arguments object of their own
- Rest and spread share the same three dot syntax but perform opposite jobs depending on where they're used

