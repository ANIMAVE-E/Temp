# Multiple Template Parameters

*C++ › Templates*

Source: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-multiple-template-parameters

Every template so far in this module used exactly one placeholder type T. A template is not limited to just one. C++ allows **multiple template parameters** letting a single template combine several independent types at once exactly the shape the Class Templates topic's KeyValue preview already hinted at.

---

## 1. Declaring Multiple Template Parameters

Several placeholder types are listed together inside the same angle brackets in a template declaration separated the usual way any parameter list is written. Each one stays available anywhere inside the template exactly like a single T would be.

![A Pair class template with two placeholder types K and V being instantiated once as Pair of string and int and again as Pair of int and Car](images/cpp-multiple-template-parameters/1789105113518-405762877.png)

*Multiple template parameters let a single template combine several independent types at once.*

```cpp
#include <string>
template <typename K, typename V>
class Pair {
public:
    K key;
    V value;
};

int main() {
    Pair<std::string, int> entry;
    entry.key = "age";
    entry.value = 30;

    Pair<int, std::string> reversed;
    reversed.key = 1;
    reversed.value = "first";
    return 0;
}
```

---

## 2. Multiple Parameters in a Function Template

Function templates support multiple placeholder types exactly the same way class templates do. A function combining two possibly different types such as a key and a value being inserted into some structure can deduce both independently from the arguments supplied at each call site.

```cpp
#include <iostream>
template <typename K, typename V>
void printPair(K key, V value) {
    std::cout << key << ": " << value << std::endl;
}

int main() {
    printPair("age", 30);        // K deduced as const char*, V deduced as int
    printPair(1, "first place"); // K deduced as int, V deduced as const char*
    return 0;
}
```

---

## 3. The Two Placeholder Types Can Be the Same or Different

Nothing requires K and V to actually be different types at any given instantiation. A Pair instantiated with int for both is a perfectly valid instantiation where both placeholder types simply happen to resolve to the exact same real type. That is exactly what the earlier single parameter Pair example from the Class Templates topic was really doing underneath with just one shared placeholder instead of two independent ones.

---

## 4. Default Template Arguments

A template parameter can be given a default type exactly the way an ordinary function parameter can be given a default value. That lets a template be used without specifying every single type explicitly when a sensible default makes sense for the ones left unspecified.

```cpp
#include <string>
template <typename K, typename V = int> // V defaults to int if not specified
class Pair {
public:
    K key;
    V value;
};

int main() {
    Pair<std::string> entry; // V defaults to int here
    entry.key = "age";
    entry.value = 30;
    return 0;
}
```

---

## 5. Combining Multiple Type Parameters With a Non Type Parameter

A template parameter does not have to be a type at all. A non type template parameter such as a fixed integer size can appear alongside ordinary type parameters. This is exactly how std::array covered once Module 19 arrives combines an element type with a compile time fixed size in one template.

```cpp
#include <iostream>
template <typename T, int Size>
class FixedArray {
public:
    T data[Size]; // Size is a compile time constant, not a type

    int getSize() { return Size; }
};

int main() {
    FixedArray<int, 5> arr; // T is int, Size is 5
    std::cout << arr.getSize() << std::endl; // 5
    return 0;
}
```

---

## 6. A Second Worked Example: A Generic Triple

Extending Pair's two type approach to three independent placeholder types shows there is no hard limit on how many a template can combine at once as long as each one genuinely represents a distinct piece of information the class or function needs to work with.

```cpp
#include <string>
template <typename A, typename B, typename C>
class Triple {
public:
    A first;
    B second;
    C third;
};

int main() {
    Triple<std::string, int, double> record;
    record.first = "temperature";
    record.second = 1;
    record.third = 98.6;
    return 0;
}
```

---

## 7. A Third Worked Example: A Generic Function Combining Two Types

A combine function template merging a key of one type with a value of another type into a formatted string shows multiple template parameters used the way real utility functions commonly need them working across any reasonable combination of printable types at once.

```cpp
#include <iostream>
#include <string>
#include <sstream>
template <typename K, typename V>
std::string combine(K key, V value) {
    std::ostringstream oss;
    oss << key << "=" << value;
    return oss.str();
}

int main() {
    std::cout << combine("width", 100) << std::endl;   // width=100
    std::cout << combine(1, "first") << std::endl;      // 1=first
    return 0;
}
```

---

## 8. Common Mistakes with Multiple Template Parameters

- Forgetting to specify both types in the correct order when instantiating a class template with multiple parameters.
- Assuming K and V must always be different types when a template is perfectly happy instantiating both as the same real type.
- Confusing a non type template parameter like a fixed size with an ordinary type parameter since they are declared differently.
- Adding more template parameters than a design genuinely needs which makes a template harder to read and instantiate correctly.

---

## 9. A Fourth Worked Example: A Generic Map Entry With a Comparison Function

Combining two type parameters with a member function that uses both together shows multiple template parameters working as a cohesive unit rather than as two unrelated placeholders that merely happen to sit inside the same class.

```cpp
#include <iostream>
#include <string>
template <typename K, typename V>
class Entry {
public:
    K key;
    V value;

    bool matches(K searchKey) { return key == searchKey; }
};

int main() {
    Entry<std::string, int> e;
    e.key = "score";
    e.value = 95;
    std::cout << e.matches("score") << std::endl; // true
    return 0;
}
```

---

## 10. This Topic Closes Out Module 18

Function templates class templates specialization and multiple template parameters together form the complete generic programming toolkit this course covers. Module 19 puts every one of these ideas to immediate practical use through the standard library's own container templates.

---

## 11. A Fifth Worked Example: A Result Type Holding Success or Failure

A Result class template combining a value type and an error type shows multiple template parameters modeling a genuinely useful pattern for representing either a successful outcome or a failure reason without needing exceptions for ordinary expected failures.

```cpp
#include <iostream>
#include <string>
template <typename T, typename E>
class Result {
public:
    bool success;
    T value;
    E error;

    static Result ok(T v) { Result r; r.success = true; r.value = v; return r; }
    static Result fail(E e) { Result r; r.success = false; r.error = e; return r; }
};

int main() {
    Result<int, std::string> r = Result<int, std::string>::ok(42);
    if (r.success) std::cout << r.value << std::endl;
    return 0;
}
```

---

## 12. Template Parameter Order Matters

The order template parameters are declared in must match the order they are supplied in at every instantiation site. Pair and Pair are two entirely different types built from the same template with the key and value types simply swapped.

---

## 13. A Quick Reference for This Topic

| Concept | Example from this topic |
|---|---|
| Two type parameters | template |
| A default type parameter | template |
| A non type parameter | template |

---

## 14. Common Mistakes Revisited With Concrete Fixes

- Swapping the order of two type arguments at a call site and getting a completely different type back without any compiler warning about the swap itself.
- Adding a third or fourth template parameter to a class that genuinely only ever needed two which makes every future instantiation harder to read for no real benefit.

---

## 15. A Quick Self Check

Before adding another template parameter to an existing template it helps to ask whether that new placeholder represents a genuinely independent piece of information or whether it could be derived from one of the types already present instead.

---

## 16. One Sentence Closing Thought

Multiple template parameters extend every idea this module already covered to templates that genuinely need more than one independent type working together at once.

---

## 17. A Sixth Worked Example: A Generic Event Handler

An EventHandler class template combining an event type and a handler function type shows multiple template parameters modeling a genuinely flexible callback system that works across any event and any matching handler signature at once.

```cpp
template <typename EventType, typename HandlerType>
class EventHandler {
public:
    EventHandler(HandlerType h) : handler(h) {}
    void trigger(EventType event) { handler(event); }
private:
    HandlerType handler;
};
```

---

## 18. A Quick Self Check

Before shipping a template with several parameters it helps to try instantiating it with a couple of realistic type combinations and confirming each one reads clearly at the call site rather than as a wall of angle bracketed types.

---

## 19. A Final Note on Readability

A well named set of template parameters such as K and V for a key value pair reads far more clearly than a generic T1 and T2 that gives no hint at all about what each placeholder actually represents.

---

## 20. Key Takeaways

- A template can declare **multiple template parameters** listed together inside the same angle brackets.
- Both function templates and class templates support multiple placeholder types the same way.
- The different placeholder types are free to resolve to the same real type at any given instantiation.
- A template parameter can be given a default type the same way an ordinary function parameter can be given a default value.
- A template parameter is not limited to types alone since a non type parameter such as a fixed integer size can be combined with ordinary type parameters.
