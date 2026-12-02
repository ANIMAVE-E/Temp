# Class Templates

*C++ › Templates*

Source: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-class-templates

Function templates generalized a single function across many types. A **class template** does the exact same thing for an entire class and lets one class definition work with any type at all rather than writing a nearly identical class by hand for every type that needs to be stored or wrapped.

---

## 1. The Problem Class Templates Solve

A Box class holding one int and a nearly identical Box class holding one std::string would repeat the exact same structure and behavior with only the stored type actually changing. That is exactly the same duplication problem function templates solved for functions.

```cpp
class IntBox {
public:
    int value;
};

class StringBox {
public:
    std::string value; // identical structure, only the type differs
};
```

---

## 2. Declaring a Class Template

A class template is declared with template followed by a placeholder type name in angle brackets right before the class keyword. Every member variable and member function inside the class can then use that placeholder type T anywhere an ordinary type would normally appear.

![A single Box class template being instantiated as Box of int Box of string and Box of Car depending on what type it is used with](images/cpp-class-templates/1789104829022-507119902.png)

*One class template definition can be instantiated for many different types without rewriting the class for each one.*

```cpp
#include <iostream>
#include <string>
template <typename T>
class Box {
public:
    T value;

    void setValue(T v) { value = v; }
    T getValue() { return value; }
};

int main() {
    Box<int> intBox;
    intBox.setValue(42);

    Box<std::string> stringBox;
    stringBox.setValue("hello");

    std::cout << intBox.getValue() << " " << stringBox.getValue() << std::endl;
    return 0;
}
```

---

## 3. The Type Must Be Specified When Creating an Object

Unlike a function template's argument which is usually deduced automatically a class template's type has to be written explicitly in angle brackets when an object is created since there is no function call argument for the compiler to deduce it from. Box and Box are treated as two entirely separate types by the compiler despite both coming from the exact same template.

---

## 4. Member Functions Defined Outside a Class Template

A class template's member functions can be declared inside the class and defined outside it exactly the way Module 13's Classes and Objects topic covered for ordinary classes. The only difference is that both the template declaration and the class name qualification need to repeat the template syntax.

```cpp
template <typename T>
class Box {
public:
    T value;
    void setValue(T v); // just the declaration
};

template <typename T>
void Box<T>::setValue(T v) { // defined outside, note the repeated template <typename T>
    value = v;
}
```

---

## 5. A Class Template Can Have Multiple Member Variables of the Same Type

Nothing limits a class template to just one member of the placeholder type. A Pair class template can hold two values of the same type T at once which is exactly the shape the standard library's own std::pair follows once Module 19 introduces STL containers properly.

```cpp
#include <iostream>
template <typename T>
class Pair {
public:
    T first;
    T second;

    T sum() { return first + second; }
};

int main() {
    Pair<int> intPair;
    intPair.first = 3;
    intPair.second = 4;
    std::cout << intPair.sum() << std::endl; // 7
    return 0;
}
```

---

## 6. A Class Template With a Constructor

A class template's constructor works exactly like an ordinary constructor and can take parameters of the placeholder type T. That lets an object be built with real values already in place rather than needing a separate setValue call afterward.

```cpp
#include <iostream>
template <typename T>
class Box {
public:
    Box(T initialValue) : value(initialValue) {}
    T value;
};

int main() {
    Box<int> box(42); // constructor takes a T directly
    std::cout << box.value << std::endl;
    return 0;
}
```

---

## 7. A Class Template Only Generates Code for the Types Actually Used

Exactly like a function template a class template produces no real compiled code by itself. Only when Box or Box is actually used somewhere does the compiler generate a real class for that specific type. A class template with a hundred possible uses in theory only ever compiles the handful of instantiations a program genuinely uses.

---

## 8. A Second Worked Example: A Generic Stack

A small Stack class template shows a genuinely useful generic data structure built from scratch following the same underlying shape the standard library's own std::stack follows once Module 19 introduces it properly.

```cpp
#include <iostream>
#include <vector>
template <typename T>
class Stack {
public:
    void push(T value) { items.push_back(value); }
    T pop() {
        T top = items.back();
        items.pop_back();
        return top;
    }
    bool isEmpty() { return items.empty(); }

private:
    std::vector<T> items;
};

int main() {
    Stack<int> intStack;
    intStack.push(1);
    intStack.push(2);
    std::cout << intStack.pop() << std::endl; // 2
    return 0;
}
```

---

## 9. A Third Worked Example: A Generic Key Value Pair

A class template with two different placeholder types shows the shape Module 18's Multiple Template Parameters topic covers fully. A quick preview here demonstrates a KeyValue pair holding a key of one type and a value of a possibly different type at once.

```cpp
#include <iostream>
#include <string>
template <typename K, typename V>
class KeyValue {
public:
    K key;
    V value;
};

int main() {
    KeyValue<std::string, int> entry;
    entry.key = "age";
    entry.value = 30;
    std::cout << entry.key << " " << entry.value << std::endl;
    return 0;
}
```

---

## 10. Common Mistakes with Class Templates

- Forgetting to specify the type in angle brackets when creating an object such as writing Box box; instead of Box box;.
- Assuming Box and Box are somehow related types that can be freely mixed when they are actually two entirely separate types.
- Forgetting to repeat the template  line when defining a member function outside the class body.
- Writing a class template for a case where a single ordinary class would have been simpler and clearer since no genuine type variation was ever needed.

---

## 11. A Fourth Worked Example: A Generic Linked List Node

A Node class template shows templates combining naturally with the pointer based structures Module 9 introduced, letting the exact same node shape work for a list of integers a list of strings or a list of any other type at all.

```cpp
#include <iostream>
template <typename T>
class Node {
public:
    T value;
    Node<T>* next = nullptr;
};

int main() {
    Node<int> first;
    first.value = 1;
    Node<int> second;
    second.value = 2;
    first.next = &second;
    std::cout << first.next->value << std::endl; // 2
    return 0;
}
```

---

## 12. Class Templates and the Standard Library

Every container in Module 19's STL Containers topics such as std::vector std::map and std::pair is itself a class template exactly like Box and Stack in this topic. Understanding how to write one from scratch here makes reading and using those standard library templates feel completely familiar rather than mysterious.

---

## 13. One Sentence Summary Worth Memorizing

A class template lets one class definition serve any type that its members actually need to work with and the compiler generates a real specific class only for the type combinations a program actually uses.

---

## 14. A Fifth Worked Example: A Generic Fixed Size Array Wrapper

A small SafeArray class template shows a genuinely practical everyday use, wrapping a plain array with bounds checking that works identically no matter what element type the array actually stores.

```cpp
template <typename T>
class SafeArray {
public:
    SafeArray(int n) : size(n) { data = new T[n]; }
    ~SafeArray() { delete[] data; }

    T& at(int index) {
        if (index < 0 || index >= size) throw std::out_of_range("index out of bounds");
        return data[index];
    }

private:
    T* data;
    int size;
};
```

---

## 15. A Class Template Can Also Have Its Own Regular Constructors and Destructor

Every rule Module 13 through Module 17 covered about constructors and destructors still applies fully to a class template. SafeArray above manages its own heap allocated array exactly the way an ordinary class would following the Rule of Three principles already established for classes owning raw resources.

---

## 16. Common Mistakes Revisited With Concrete Fixes

- Writing SafeArray array(10) without the angle bracket type argument which fails to compile since the compiler has no way to know what T should be.
- Forgetting a class template managing a raw pointer still needs its own copy constructor and copy assignment operator exactly like any ordinary resource owning class.

---

## 17. A Quick Self Check

Whenever a class gets copied and pasted with only its stored type changed it is worth pausing and asking whether a single class template could replace every one of those copies at once.

---

## 18. This Topic Sets Up the Rest of Module 18

Template Specialization right after this topic covers customizing a template's behavior for one particular type when the generic version genuinely does not fit. Multiple Template Parameters extends everything covered here to templates that work with more than one placeholder type at once.

That single question turns a family of near identical classes into one definition that only ever needs updating in exactly one place.

Keep that habit in mind while designing every future data structure in the rest of this course.

---

## 19. Key Takeaways

- A **class template** lets one class definition work across many different types instead of duplicating the class per type.
- template  is written directly before the class keyword and T can be used anywhere a type would normally appear inside it.
- The type must be specified explicitly in angle brackets when creating an object since there is no argument for the compiler to deduce it from.
- A member function defined outside the class body needs the template declaration repeated along with ClassName:: qualification.
- A class template only generates real compiled code for the specific types it is actually instantiated with.
- Box and Box are two entirely separate types despite coming from the same template definition.
