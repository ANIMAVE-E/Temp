# Scope of Variables

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-scope-of-variables

Every variable covered so far in this module has quietly lived inside a single function, main, without ever raising the question of where exactly a variable is visible and usable, and where it is not. This topic makes that question explicit: **scope** is the region of a program where a given variable's name is actually valid and can be referred to.  
  
Understanding scope precisely matters because C++ allows the same variable name to exist in more than one scope at once, and getting confused about which one a given line of code is actually referring to is a real, common source of subtle bugs.

---

## 1. What Scope Means

**Scope** defines both where a variable's name can be used, and, for most variables, how long it actually exists in memory. C++ has several layers of scope, from the narrowest, a single pair of nested braces, to the widest, an entire source file, and they nest inside one another the way the braces in your code do.

![Global scope containing local scope, which in turn contains block scope, as three nested layers](images/cpp-scope-of-variables/1784627074121-438991758.png)

*Scope nests the same way braces do, global scope is the outermost layer, a function's local scope sits inside it, and a block's scope can sit nested inside that.*

---

## 2. Local Scope: Variables Inside a Function

A variable declared inside a function, including main, has **local scope**. It comes into existence when the function runs and reaches that declaration, and it is destroyed automatically the moment the function returns, its name means nothing anywhere outside that function.

```cpp
#include <iostream>
using namespace std;

int computeTotal(int price, int quantity) {
    int subtotal = price * quantity; // subtotal has local scope
    return subtotal;
}

int main() {
    cout << "Total: " << computeTotal(20, 3) << endl;
    // subtotal does not exist here, it belonged only to computeTotal
    return 0;
}
```

![A variable declared inside a function existing only while that function runs](images/cpp-scope-of-variables/1784627076920-327072103.png)

*subtotal is created when computeTotal runs and destroyed the instant computeTotal returns, main has no access to it at all.*

> **Every function parameter is local too**
>
> A function's parameters, like price and quantity above, follow exactly the same rule as any other local variable, they exist only for the duration of that specific function call.

---

## 3. Global Scope: Variables Outside Any Function

A variable declared outside every function, directly at the top level of a source file, has **global scope**. It exists for the entire lifetime of the program, and, unlike a local variable, it is visible to every function defined afterward in that file.

```cpp
#include <iostream>
using namespace std;

int requestCount = 0; // global scope, visible to every function below

void logRequest() {
    requestCount = requestCount + 1;
    cout << "Request number: " << requestCount << endl;
}

int main() {
    logRequest();
    logRequest();
    cout << "Total so far: " << requestCount << endl; // prints 2
    return 0;
}
```

![A global variable visible from inside both main and a separate function logRequest](images/cpp-scope-of-variables/1784627079540-149391773.png)

*requestCount lives outside every function, so both logRequest and main can read and modify the exact same variable.*

> **A genuine, common pitfall**
>
> Global variables are convenient for sharing state across many functions, but that same convenience is a real risk, any function anywhere in the file can silently change a global's value, which makes larger programs harder to reason about. Prefer passing values explicitly as function parameters, covered in the Functions module, whenever it is practical, and reserve globals for values that genuinely need to be shared everywhere.

---

## 4. Block Scope: Nested Braces Create New Scopes

Every pair of curly braces in C++, not just a function's outer braces, opens a new, nested **block scope**. A variable declared inside an if statement, a loop, or any bare pair of braces exists only from its declaration until that specific closing brace, even other code within the same enclosing function cannot see it.

```cpp
#include <iostream>
using namespace std;

int main() {
    int outerValue = 10; // scoped to the whole main function

    {
        int innerValue = 20; // scoped only to this inner block
        cout << "Inner: " << outerValue << " and " << innerValue << endl;
    }

    cout << "Outer: " << outerValue << endl;
    // cout << innerValue; // this line would fail to compile, innerValue is gone
    return 0;
}
```

![A nested inner block containing a variable that ceases to exist once that inner block ends](images/cpp-scope-of-variables/1784627082465-757356966.png)

*temp exists only between the inner block's opening and closing brace, code outside that specific block cannot see or use it, even though it is still inside the same function.*

| Scope | Where it is visible | When it is destroyed |
|---|---|---|
| Local scope | Inside the function that declared it | When that function returns |
| Global scope | Everywhere in the file, from the declaration onward | When the entire program ends |
| Block scope | Inside the specific pair of braces that declared it | When that specific block ends |

---

## 5. Variable Shadowing

**Shadowing** happens when a variable declared in a narrower scope has the exact same name as a variable already declared in a wider, enclosing scope. Inside the narrower scope, the inner variable's name temporarily hides, or shadows, the outer one, any plain use of that name refers to the closer, inner variable, not the outer one.

```cpp
#include <iostream>
using namespace std;

int score = 100; // global scope

void printScore() {
    int score = 5; // shadows the global score, inside this function only
    cout << "Score inside printScore: " << score << endl; // prints 5
}

int main() {
    printScore();
    cout << "Score in main: " << score << endl; // prints 100, the global one
    return 0;
}
```

![A local variable named score hiding a global variable of the same name inside one function](images/cpp-scope-of-variables/1784627085173-650775582.png)

*Inside printScore, plain score always means the local one, the global score is temporarily inaccessible by its plain name within that function.*

> **Shadowing is legal but genuinely risky**
>
> C++ allows shadowing without even a warning by default in many setups, but reusing a name this way is a real, common source of confusion, a reader skimming the inner function can easily assume score refers to the global one. Many teams' style guides discourage shadowing deliberately for exactly this reason, favoring distinct names instead.

---

## 6. Reaching a Shadowed Global with the Scope Resolution Operator

C++ does provide a way to reach the outer, shadowed global variable from inside a scope that shadows it: the **scope resolution operator**, written as two colons with nothing before them. Writing just the colons directly in front of a name, with no namespace on the left, specifically means "the global one," even while a local variable of the same name is currently shadowing it.

```cpp
#include <iostream>
using namespace std;

int score = 100; // global scope

void printScore() {
    int score = 5; // shadows the global score
    cout << "Local score: " << score << endl;       // prints 5
    cout << "Global score: " << ::score << endl;     // prints 100, reaches past the shadow
}

int main() {
    printScore();
    return 0;
}
```

![Plain score reaching the local variable, the scope resolution operator reaching past it to the global one](images/cpp-scope-of-variables/1784627087092-363484887.png)

*Prefixing a name with the bare scope resolution operator and no namespace on its left deliberately reaches past a local shadow straight to the global variable of the same name.*

> **A narrow escape hatch, not a routine tool**
>
> Reaching for the global scope resolution operator to work around a shadowed name is a genuine capability worth knowing exists, but needing it regularly in real code is usually itself a sign the shadowing should be avoided in the first place, for example by simply giving the local variable a different, clearer name.

---

## 7. Key Takeaways

- **Scope** is the region of a program where a variable's name is valid, and, for most variables, also how long that variable actually exists.
- **Local scope** confines a variable to the function that declared it, destroyed automatically when that function returns.
- **Global scope** makes a variable visible to every function in the file for the entire lifetime of the program, convenient but genuinely risky to overuse.
- Every pair of nested braces opens a new **block scope**, a variable declared inside it disappears once that specific block ends.
- **Shadowing** lets an inner scope's variable hide an outer one of the same name, plain uses of that name inside the inner scope refer to the closer variable.
- The bare **scope resolution operator** lets code inside a shadowing scope deliberately reach past the shadow to the global variable of the same name.
