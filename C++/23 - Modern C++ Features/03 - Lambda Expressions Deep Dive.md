# Lambda Expressions Deep Dive

*C++ › Modern C++ Features*

Source: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-lambda-expressions-deep-dive

An earlier module already introduced lambda expressions as a way to write a small function inline. This topic goes past that basic syntax into exactly how capture modes differ and what a lambda actually compiles down to and the pitfalls that show up once lambdas outlive the scope they were written in.

Every idea here still rests on the same core lambda syntax already covered before. This is about using that syntax correctly in more demanding situations.

---

## 1. What A Lambda Actually Is Under The Hood

A lambda expression is shorthand for a compiler generated class with no name. Every variable captured becomes a data member of that class and the lambda's body becomes the implementation of its call operator. Writing a lambda is really writing a tiny class definition without needing to spell out the class syntax by hand.

```cpp
#include <iostream>
int main() {
    int threshold = 10;
    auto isAbove = [threshold](int n) { return n > threshold; };

    // roughly equivalent to writing this class by hand:
    // class IsAboveLambda {
    // public:
    //     IsAboveLambda(int t) : threshold(t) {}
    //     bool operator()(int n) const { return n > threshold; }
    // private:
    //     int threshold;
    // };

    std::cout << isAbove(15) << std::endl;
    return 0;
}
```

![What a lambda compiles down to](images/cpp-lambda-expressions-deep-dive/1789232437083-221619072.png)

*A lambda becomes an unnamed class whose captures are members and whose body is its call operator*

---

## 2. Capture By Value

[x] captures x by copying its current value into the lambda's own storage at the moment the lambda is created. Changes to the original x afterward have no effect on the copy stored inside the lambda.

```cpp
#include <iostream>
int main() {
    int count = 5;
    auto printCount = [count]() { std::cout << count << std::endl; };

    count = 99; // does not affect the copy already captured
    printCount(); // still prints 5
    return 0;
}
```

---

## 3. Capture By Reference

[&x] captures x as an actual reference to the original variable instead of a copy. Changes made through the reference or to the original variable are both visible from either side.

```cpp
#include <iostream>
int main() {
    int count = 5;
    auto printCount = [&count]() { std::cout << count << std::endl; };

    count = 99; // the lambda sees this change since it captured a reference
    printCount(); // prints 99
    return 0;
}
```

> **Reference captures need the source to outlive the lambda**
>
> A lambda holding a reference to a local variable becomes dangerous the moment that variable goes out of scope while the lambda is still around. This exact danger gets its own dedicated section further down in this topic.

---

## 4. Default Capture Modes

[=] captures every variable used in the body by value automatically. [&] captures every variable used in the body by reference automatically. Both save typing but at the cost of making it less obvious at a glance exactly what got captured and how.

```cpp
#include <iostream>
int main() {
    int a = 1, b = 2, c = 3;
    auto sumByValue = [=]() { return a + b + c; };     // all three by value
    auto sumByReference = [&]() { return a + b + c; }; // all three by reference

    std::cout << sumByValue() << " " << sumByReference() << std::endl;
    return 0;
}
```

> **Explicit capture lists read better in most real code**
>
> A capture list naming a b and c states plainly which three variables the lambda depends on. A bare default capture hides that information and forces a reader to scan the entire lambda body to find out. Prefer being explicit once a lambda is anything more than a one line throwaway.

---

## 5. Mixing Default And Explicit Captures

A default capture mode can be combined with specific overrides for individual variables. This is useful when most variables should be captured one way but a single one needs the opposite treatment.

```cpp
#include <iostream>
int main() {
    int total = 0;
    int multiplier = 3;

    // capture everything else by reference, but multiplier specifically by value
    auto accumulate = [&, multiplier](int n) { total += n * multiplier; };

    accumulate(5);
    accumulate(10);
    std::cout << total << std::endl; // 45
    return 0;
}
```

---

## 6. The mutable Keyword

A lambda's call operator is const by default which means a variable captured by value cannot be modified inside the lambda body. Adding mutable removes that restriction and allows the lambda's own internal copy to be changed even though the original variable outside is never affected.

```cpp
#include <iostream>
int main() {
    int counter = 0;
    auto increment = [counter]() mutable {
        counter++; // only allowed because of mutable
        return counter;
    };

    std::cout << increment() << std::endl; // 1
    std::cout << increment() << std::endl; // 2, the lambda's own copy persists between calls
    std::cout << counter << std::endl;      // 0, the original outside variable never changed
    return 0;
}
```

> **mutable only affects the lambda's own copy**
>
> The original counter outside stays completely untouched since counter was captured by value. mutable only lifts the const restriction on the lambda's internal member. It has no effect at all on reference captures which were never const restricted to begin with.

---

## 7. Init Captures For Moving Into A Lambda

Since C++14 a capture can introduce a brand new name with its own initializer instead of just referring to an existing variable. This is the standard way to move an expensive to copy object directly into a lambda instead of copying it.

```cpp
#include <iostream>
#include <vector>
#include <utility>
int main() {
    auto largeData = std::vector<int>{1, 2, 3, 4, 5};

    auto processData = [data = std::move(largeData)]() {
        std::cout << "Size: " << data.size() << std::endl;
    };

    std::cout << "Original size after move: " << largeData.size() << std::endl; // 0
    processData();
    return 0;
}
```

> **This is the only way to move capture before C++14 syntax existed**
>
> Without an init capture the only options were copying the whole vector into the lambda or capturing a reference and hoping the original survives. Moving it in avoids both the copy and the lifetime risk entirely.

---

## 8. Capturing this

A lambda written inside a member function can capture this to access the enclosing object's members. Capturing this by value only copies the pointer itself. The pointed to object is not duplicated so the same lifetime concerns as any other reference capture still apply.

```cpp
#include <iostream>
#include <functional>
class Counter {
public:
    void makeIncrementer(std::function<void()>& out) {
        out = [this]() { value++; }; // captures the pointer to this Counter
    }
    int value = 0;
};

int main() {
    Counter c;
    std::function<void()> increment;
    c.makeIncrementer(increment);
    increment();
    increment();
    std::cout << c.value << std::endl; // 2
    return 0;
}
```

> **Capturing *this by value since C++17**
>
> Capturing *this instead of this copies the entire object into the lambda rather than just a pointer to it. That is the safer choice whenever the lambda might outlive the original object such as when it gets handed off to run on a different thread.

---

## 9. Storing A Lambda In std::function

A lambda's own compiler generated type has no name that can be written down. That makes std::function the standard way to hold one in a class member or a container or anywhere else a named type is required rather than auto.

```cpp
#include <iostream>
#include <functional>
#include <utility>
class EventHandler {
public:
    void setCallback(std::function<void(int)> cb) {
        callback = std::move(cb);
    }
    void trigger(int value) {
        if (callback) callback(value);
    }
private:
    std::function<void(int)> callback;
};

int main() {
    EventHandler handler;
    handler.setCallback([](int v) { std::cout << "Got: " << v << std::endl; });
    handler.trigger(42);
    return 0;
}
```

> **std::function is not free**
>
> Wrapping a lambda in std::function usually costs a small heap allocation and an extra layer of indirection on every call compared to calling the lambda directly through auto or a template parameter. It earns its keep specifically when a named storable reassignable callback type is genuinely needed.

---

## 10. Converting A Capture Free Lambda To A Function Pointer

A lambda that captures nothing at all can convert implicitly to a plain function pointer. That is what makes it possible to pass a lambda anywhere a C style callback function pointer is expected such as older APIs written before lambdas existed.

```cpp
#include <iostream>
void runCallback(void (*callback)(int)) {
    callback(10);
}

int main() {
    auto noCapture = [](int x) { std::cout << x * 2 << std::endl; };
    runCallback(noCapture); // converts cleanly since nothing was captured
    return 0;
}
```

> **Only capture free lambdas qualify**
>
> The moment a lambda captures anything at all it needs somewhere to store that captured state and a plain function pointer has no room for that. Only a capture free lambda can make this conversion.

---

## 11. Recursive Lambdas

A lambda cannot refer to its own name inside its own body directly since that name does not exist yet at the point the lambda expression is being defined. Storing it in a std::function first and capturing that std::function by reference is the standard workaround.

```cpp
#include <iostream>
#include <functional>
int main() {
    std::function<int(int)> factorial = [&factorial](int n) -> int {
        return n <= 1 ? 1 : n * factorial(n - 1);
    };

    std::cout << factorial(5) << std::endl; // 120
    return 0;
}
```

> **Why the std::function wrapper is needed here**
>
> auto cannot be used for factorial's declaration since the lambda's own type depends on referring to itself which is a contradiction the compiler cannot resolve. std::function has a fixed named type that can be declared first and captured by reference before the lambda body is fully defined.

---

## 12. The Dangling Reference Capture Problem

A lambda that captures a local variable by reference and then gets returned from the function or stored somewhere that outlives that local variable ends up holding a reference to memory that no longer exists. Calling it afterward is undefined behavior.

```cpp
#include <iostream>
#include <functional>
std::function<int()> makeDangerousLambda() {
    int local = 42;
    return [&local]() { return local; }; // BUG: local is destroyed when this function returns
}

int main() {
    auto danger = makeDangerousLambda();
    // std::cout << danger() << std::endl; // undefined behavior, local no longer exists
    std::cout << "Not calling the dangerous lambda" << std::endl;
    return 0;
}
```

> **The fix is almost always to capture by value instead**
>
> Changing [&local] to [local] copies the value into the lambda so it survives independently of the original variable's lifetime. Capture by reference should only be used when the lambda is guaranteed not to outlive the scope it was created in.

---

## 13. Lambdas As Comparators

A lambda is a natural fit for a custom comparison passed to std::sort or similar algorithms since it can capture whatever extra context the comparison needs without requiring a separate named function or functor class.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
int main() {
    std::vector<std::string> words = {"banana", "fig", "apple", "kiwi"};

    std::sort(words.begin(), words.end(), [](const std::string& a, const std::string& b) {
        return a.size() < b.size();
    });

    for (const auto& w : words) std::cout << w << " ";
    std::cout << std::endl;
    return 0;
}
```

---

## 14. Immediately Invoked Lambdas

Adding a pair of parentheses right after a lambda's closing brace calls it immediately instead of storing it for later. This is useful for running a small block of setup logic once while keeping any temporary variables it needs scoped tightly instead of leaking into the surrounding function.

```cpp
#include <iostream>
int main() {
    const int config = []() {
        int base = 10;
        int bonus = 5;
        return base + bonus;
    }(); // called immediately, result stored in config

    std::cout << config << std::endl; // 15
    return 0;
}
```

> **Keeps helper variables out of the outer scope**
>
> base and bonus above only exist inside the lambda. Nothing about them leaks into main's own scope. That keeps the surrounding function's variable list shorter and easier to follow.

---

## 15. Generic Lambdas Revisited

The auto topic earlier in this module already introduced auto parameters making a lambda generic. Combined with captures a generic lambda can act as a small reusable piece of logic that adapts to whatever type it is handed at each call site.

```cpp
#include <iostream>
#include <string>
int main() {
    auto logWithPrefix = [prefix = std::string("DEBUG")](const auto& value) {
        std::cout << "[" << prefix << "] " << value << std::endl;
    };

    logWithPrefix(42);
    logWithPrefix(3.14);
    logWithPrefix("a message");
    return 0;
}
```

---

## 16. Common Mistakes

- Capturing a local variable by reference in a lambda that gets returned or stored beyond that variable's lifetime
- Reaching for [=] or [&] out of habit instead of an explicit capture list that documents exactly what the lambda depends on
- Forgetting mutable when a value captured lambda genuinely needs to modify its own internal copy
- Wrapping every small lambda in std::function even when auto or a template parameter would avoid its overhead entirely
- Trying to write a recursive lambda with auto instead of the std::function workaround
- Capturing this in a lambda that runs after the enclosing object has already been destroyed

---

## 17. A Realistic Worked Example

A small event system combines several ideas from this topic: an init capture to move ownership in plus this captured for member access plus std::function to store the result.

```cpp
#include <iostream>
#include <string>
#include <functional>
#include <utility>
class Logger {
public:
    void log(const std::string& msg) {
        std::cout << "[LOG] " << msg << std::endl;
    }
};

class Task {
public:
    Task(Logger& logger, std::string label)
        : callback([&logger, label = std::move(label)]() {
              logger.log("Running task: " + label);
          }) {}

    void run() { callback(); }

private:
    std::function<void()> callback;
};

int main() {
    Logger logger;
    Task task(logger, "cleanup job");
    task.run();
    return 0;
}
```

label is moved into the lambda through an init capture while logger is captured by reference since it is expected to outlive the Task. Storing the whole thing in a std::function member is what lets Task hold onto the callback and call it later from run().

---

## 18. The Size Of A Lambda

A capture free lambda is typically as small as a single function pointer. A lambda that captures several variables grows with each one since every captured value or reference becomes an actual stored member exactly like any ordinary class would.

```cpp
#include <iostream>
int main() {
    auto empty = []() { return 1; };
    int a = 1, b = 2, c = 3;
    auto withCaptures = [a, b, c]() { return a + b + c; };

    std::cout << sizeof(empty) << " " << sizeof(withCaptures) << std::endl;
    return 0;
}
```

> **Why this matters occasionally**
>
> A lambda passed by value into a hot loop or stored in large numbers inside a container can add up in size once it captures several variables. This rarely matters for ordinary application code but is worth knowing about for performance sensitive paths.

---

## 19. Key Takeaways

- A lambda compiles down to a unique unnamed class whose captures are members and whose body is its call operator
- Capture by value copies at creation time while capture by reference stays linked to the original variable
- Default capture modes save typing but hide exactly what a lambda depends on so prefer explicit lists in real code
- mutable allows a value captured lambda to modify its own internal copy without affecting the original variable
- Init captures since C++14 can move an expensive object directly into a lambda
- Capturing this only copies a pointer while capturing *this since C++17 copies the whole object
- std::function stores a lambda under a named type but adds a small runtime cost compared to auto
- A capture free lambda can convert to a plain function pointer for older C style callback APIs
- A recursive lambda needs a std::function wrapper captured by reference since it cannot name its own type
- A lambda that captures a local variable by reference must never outlive that variable's scope
- A lambda's size grows with each captured variable since every capture becomes a real stored member
