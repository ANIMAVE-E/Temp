# Lambda Expressions

*C++ › STL Algorithms and Iterators*

Source: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-lambda-expressions

Every custom comparator and predicate used throughout this module so far required writing a separate named function like descending or isEven before it could be passed to an algorithm. **Lambda expressions** let that same small function be written directly inline exactly where it is needed instead.

---

## 1. What a Lambda Expression Actually Is

A lambda expression is an unnamed function written directly inside another expression most commonly right where it is being passed as an argument to an algorithm like std::sort or std::find_if. It behaves like any other function once it exists. It just never needed a separate name declared for it anywhere.

![A lambda expression comparing two integers written directly inline and passed straight into std::sort as its comparator argument](images/cpp-lambda-expressions/1789151598410-590826441.png)

*A lambda lets a small function be written exactly where it is needed instead of declared separately with its own name.*

```cpp
std::vector<int> numbers = {30, 10, 20};

std::sort(numbers.begin(), numbers.end(), [](int a, int b) {
    return a > b; // descending order, written inline instead of a separate named function
});
// numbers becomes 30 20 10
```

---

## 2. The Parts of a Lambda

A lambda's syntax has four parts. Square brackets called the capture list come first. A parenthesized parameter list follows working exactly like any ordinary function's parameters. A body in braces holds the actual logic. An optional return type can be specified after an arrow when the compiler cannot deduce it on its own.

```cpp
auto add = [](int a, int b) -> int { // explicit return type after the arrow
    return a + b;
};
std::cout << add(3, 4) << std::endl; // 7
```

| Part | Example | Purpose |
|---|---|---|
| Capture list | [] | Controls which outside variables the lambda can use |
| Parameters | (int a int b) | Works exactly like an ordinary function's parameters |
| Body | { return a + b; } | The actual logic that runs |
| Return type | -> int | Usually optional, the compiler deduces it automatically |

---

## 3. Storing a Lambda in a Variable

A lambda can be assigned to a variable using auto exactly the way any other value gets stored. That variable can then be called like an ordinary function anywhere afterward rather than being used only once inline.

```cpp
auto isEven = [](int n) { return n % 2 == 0; };

std::cout << isEven(4) << std::endl; // 1, true
std::cout << isEven(7) << std::endl; // 0, false
```

---

## 4. Capturing Outside Variables

The capture list controls which variables from the surrounding scope a lambda is allowed to use inside its own body. An empty capture list means the lambda can only use its own parameters and nothing from outside at all.

```cpp
int threshold = 50;

// auto isAbove = [](int n) { return n > threshold; }; // error, threshold is not captured

auto isAbove = [threshold](int n) { return n > threshold; }; // captures threshold by value
std::cout << isAbove(60) << std::endl; // 1, true
```

---

## 5. Capturing by Value Versus by Reference

Writing a variable name plainly inside the brackets captures a copy of its current value at the moment the lambda is created. Writing an ampersand before the name instead captures it by reference letting the lambda see and modify the actual outside variable directly. This mirrors the value versus reference distinction Module 7 already covered for function parameters.

```cpp
int counter = 0;

auto increment = [&counter]() { counter++; }; // captures by reference
increment();
increment();
std::cout << counter << std::endl; // 2, the actual outside variable changed
```

---

## 6. Capturing Everything at Once

Writing a plain equals sign or a plain ampersand alone inside the brackets captures every variable the lambda's body actually uses automatically. Equals captures by value and ampersand captures by reference without needing to list each one individually.

```cpp
int a = 1, b = 2, c = 3;
auto sumAll = [=]() { return a + b + c; }; // captures a b and c by value automatically
std::cout << sumAll() << std::endl; // 6
```

> **Naming captures explicitly is often clearer**
>
> Capturing everything with a plain = or & is convenient but can make it harder for a reader to tell exactly which outside variables a lambda actually depends on at a glance. Listing captures explicitly by name is generally considered the more readable style once a lambda's body grows past a line or two.

---

## 7. A Second Worked Example: A Lambda as a Predicate

Passing a lambda directly to std::find_if instead of writing a separate isEven function shows the exact same search from the previous topic rewritten more compactly with the condition living right where it gets used.

```cpp
std::vector<int> numbers = {1, 3, 5, 8, 9};
auto it = std::find_if(numbers.begin(), numbers.end(), [](int n) { return n % 2 == 0; });
std::cout << *it << std::endl; // 8
```

---

## 8. A Third Worked Example: Sorting Custom Objects With a Captured Threshold

A lambda capturing a threshold value from the surrounding scope shows sorting logic that depends on some outside piece of state. A plain standalone comparator function without any capture ability could not express that nearly as cleanly.

```cpp
struct Product { std::string name; double price; };

std::vector<Product> products = {{"Book", 15.0}, {"Pen", 2.0}, {"Laptop", 999.0}};
double budget = 20.0;

std::sort(products.begin(), products.end(), [budget](const Product& a, const Product& b) {
    bool aAffordable = a.price <= budget;
    bool bAffordable = b.price <= budget;
    return aAffordable && !bAffordable; // affordable items sort first
});
```

---

## 9. Common Mistakes with Lambda Expressions

- Trying to use an outside variable inside a lambda without capturing it at all which fails to compile.
- Capturing a fast changing variable by value when the lambda actually needed to see its latest live value through a reference capture instead.
- Writing a lambda so long and complex that a separate named function would have read more clearly.
- Forgetting the explicit return type arrow when a lambda's body has multiple return statements returning different types the compiler cannot reconcile on its own.

---

## 10. A Fourth Worked Example: A Lambda Used With for_each

std::for_each applies a lambda to every element in a range in turn which is a clean alternative to a plain range based for loop whenever that same operation also needs to be reused as a standalone value elsewhere.

```cpp
std::vector<int> numbers = {1, 2, 3};
std::for_each(numbers.begin(), numbers.end(), [](int n) {
    std::cout << n * n << " "; // 1 4 9
});
```

---

## 11. One Sentence Summary Worth Memorizing

A lambda is just a function written exactly where it gets used and every rule that applies to an ordinary function still applies to it underneath.

---

## 12. A Fifth Worked Example: A Lambda Returning a Lambda

A function returning a lambda that itself captures one of that function's own parameters shows a genuinely powerful pattern called a closure, producing a small customized function on demand rather than one fixed piece of logic.

```cpp
#include <iostream>
auto makeMultiplier(int factor) {
    return [factor](int n) { return n * factor; };
}

int main() {
    auto triple = makeMultiplier(3);
    std::cout << triple(5) << std::endl; // 15
    return 0;
}
```

---

## 13. Common Mistakes Revisited With Concrete Fixes

- Capturing a local variable by reference and then using that lambda after the local variable's own scope has already ended when the fix is capturing by value whenever the lambda might outlive the variable.
- Writing a deeply nested lambda inside a lambda inside a lambda when breaking one of them out into a named function would read far more clearly.

---

## 14. A Quick Self Check

Before writing a lambda longer than a couple of lines it is worth asking whether a plain named function would actually communicate the intent more clearly to a future reader.

---

## 15. A Quick Reference for This Topic

| Capture | Meaning |
|---|---|
| [] | Captures nothing from outside |
| [x] | Captures x by value |
| [&x] | Captures x by reference |
| [=] | Captures everything used by value |
| [&] | Captures everything used by reference |

---

## 16. Where This Module Goes Next

Function Objects right after this topic covers a second way to package small pieces of behavior as a value, one that predates lambdas and still shows up throughout real STL code today.

---

## 17. One Sentence Closing Thought

A lambda earns its place the moment writing a separate named function purely to pass it once somewhere would have felt like unnecessary ceremony.

That single test settles the choice between a lambda and a named function reliably almost every time.

Keep that question in mind whenever a piece of logic starts feeling too big to comfortably live inside a pair of square brackets.

---

## 18. Key Takeaways

- A **lambda expression** is an unnamed function written directly inline exactly where it is needed.
- Its four parts are the capture list in square brackets and the parameter list and the body and an optional return type after an arrow.
- The capture list controls which outside variables a lambda can use: by value with a plain name or by reference with an ampersand.
- = and & alone capture everything the lambda's body uses automatically by value or by reference respectively.
- A lambda can be stored in a variable with auto and called like any ordinary function afterward.
