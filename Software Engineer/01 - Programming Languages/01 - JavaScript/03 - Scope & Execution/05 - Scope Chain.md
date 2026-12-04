# Scope Chain

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-scope-chain

Lexical scope explained that a function's available variables are fixed by where it was written. The scope chain is the actual mechanism that carries that idea out in practice.

Every time code looks up a variable it walks a chain of scopes in a specific order and this topic breaks down exactly how that chain forms and how far it reaches.

![A chain of scopes linked from the inside out](../images/js-scope-chain/1789282568035-720289874.png)

*Each link represents one enclosing scope stacked on top of the one before it*

---

## 1. What The Scope Chain Actually Is

The scope chain is the ordered sequence of scopes JavaScript searches through when trying to resolve a variable starting with the innermost scope and working outward.

> 💡 **What Is The Scope Chain?**
> 
> The scope chain is the path JavaScript follows to look up a variable and it moves from the current scope outward through every enclosing scope until it either finds the variable or runs out of scopes entirely. It is built directly from the lexical nesting of functions in the source code.

---

## 2. How The Chain Gets Built

Whenever a function is defined inside another function it automatically becomes linked to that outer function's scope and that link becomes part of the chain.

![Nesting functions is what creates the chain in the first place](../images/js-scope-chain/1789282569505-646769169.png)

*No extra setup is required since the chain forms automatically from how the code is written*

```javascript
function grandparent() {
    let a = "grandparent";

    function parent() {
        let b = "parent";

        function child() {
            let c = "child";
            console.log(a, b, c);
        }

        child();
    }

    parent();
}

grandparent(); // grandparent parent child
```

---

## 3. A Multi Level Lookup

When the innermost function references a variable it doesn't have itself JavaScript checks the next scope out then the next and keeps going until a match turns up.

```javascript
let level0 = "global";

function levelA() {
    function levelB() {
        function levelC() {
            console.log(level0); // walks all the way out to global
        }
        levelC();
    }
    levelB();
}

levelA();
```

---

## 4. The Chain Only Looks Outward

A scope can see every variable in the scopes surrounding it but none of those outer scopes can reach back inward to see anything declared deeper in the chain.

```javascript
function outer() {
    function inner() {
        let innerValue = "trapped in inner";
    }
    inner();
    // console.log(innerValue); // ReferenceError, outer cannot see into inner
}

outer();
```

---

## 5. What Happens When Nothing Matches

If a variable isn't found anywhere along the entire chain including global scope JavaScript gives up and throws a ReferenceError instead of quietly returning something like undefined.

![The chain has a definite end](../images/js-scope-chain/1789282570927-857616755.png)

*Reaching the end of the chain without a match always results in an error rather than a silent fallback*

```javascript
function tryToUseUnknown() {
    console.log(doesNotExist); // ReferenceError, not found anywhere in the chain
}

// tryToUseUnknown();
```

---

## 6. Shadowing Stops The Search Early

If a variable with the same name exists in a closer scope the chain stops there and never even checks further out so the closest match always wins.

```javascript
let value = "outer value";

function show() {
    let value = "inner value";
    console.log(value); // inner value, the search stops as soon as it finds a match
}

show();
```

> **This is exactly the shadowing behavior from the block scope topic**
> 
> The scope chain is really the mechanism underneath shadowing since the search simply stops at the first match it finds no matter what's declared further out.

---

## 7. The Chain Is Fixed By Where Code Is Written

Because the scope chain comes directly from lexical scope calling a function from a different location never changes its chain. The chain was already locked in the moment the function was defined.

> 💡 **An Analogy For The Scope Chain**
> 
> The scope chain is like asking a question to your manager and if they don't know the answer they ask their own manager and so on up the chain of command. Each person only escalates the exact same fixed path every time regardless of who originally asked the question.

---

## 8. A Quick Note On Performance

Resolving a variable that sits in the current scope is essentially instant while resolving one that only exists far out in global scope takes a little more work since more links in the chain need checking.

![Deeper lookups cost a tiny bit more](../images/js-scope-chain/1789282573073-847288806.png)

*Modern JavaScript engines optimize this heavily so it rarely matters in everyday code*

---

## 9. Common Mistakes

- Assuming an outer function can reach into an inner function's local variables
- Forgetting that the first match found in the chain wins even if a different variable with the same name exists further out
- Expecting a variable lookup to quietly return undefined instead of throwing when nothing matches anywhere
- Believing that calling a function from a different location changes what its scope chain looks like

---

## 10. Key Takeaways

- The scope chain is the ordered path JavaScript follows outward to resolve a variable
- Nesting a function inside another automatically links it into the surrounding chain
- The search only moves outward and stops the instant a match is found
- Reaching the end of the chain with no match throws a ReferenceError
- The chain is fixed by where a function is written and never changes based on where it's called from

