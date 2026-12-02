# Type Casting in Depth (static_cast, dynamic_cast, and more)

*C++ › Advanced Topics*

Source: https://algorithmxlr8.io/languages/cpp/module-25-advanced-topics/cpp-type-casting-in-depth-static-cast-dynamic-cast-and-more

The old C style cast written as (Type)value picks whichever kind of conversion it can manage silently and without ever announcing which one it actually performed. That ambiguity is exactly what C++ named casts were designed to remove since each one states a single specific intent and gets checked according to that intent's own rules.

This topic covers all four named casts in depth along with why the older style is now almost always considered a mistake in modern C++.

---

## 1. What This Topic Means By Casting In Depth

A cast changes how a value is treated either by genuinely converting it to a new type or by reinterpreting the same bits as a different type. This topic goes through static_cast and dynamic_cast and reinterpret_cast and const_cast individually and covers exactly what each one promises and what it deliberately does not check.

![Choosing which named cast fits a given situation](images/cpp-type-casting-in-depth-static-cast-dynamic-cast-and-more/1789236725693-397185812.png)

*Each of the four named casts maps to a distinct kind of conversion with its own safety guarantees*

---

## 2. static_cast For Related Types

static_cast handles conversions between types that the compiler can verify make sense at compile time such as numeric conversions or converting between related pointer types in a class hierarchy. It performs no runtime check at all and simply trusts that the conversion is valid based purely on the types involved.

```cpp
#include <iostream>
int main() {
    double pi = 3.14159;
    int truncated = static_cast<int>(pi); // 3, explicit and searchable

    int count = 65;
    char letter = static_cast<char>(count); // 'A'

    std::cout << truncated << " " << letter << std::endl;
    return 0;
}
```

> **Explicit and searchable is the whole point**
>
> Every static_cast in a codebase can be found with a simple text search. A C style cast blends invisibly into ordinary parenthesized expressions and cannot be searched for reliably at all. That alone is a strong reason to prefer the named form.

---

## 3. static_cast With Class Hierarchies

Converting a derived class pointer up to a base class pointer is always safe and static_cast handles it without complaint. Converting the other direction from a base pointer down to a derived pointer compiles fine with static_cast too but performs no runtime verification that the object actually is that derived type.

```cpp
#include <iostream>
class Animal { public: virtual ~Animal() {} };
class Dog : public Animal { public: void bark() { std::cout << "Woof" << std::endl; } };

int main() {
    Dog dog;
    Animal* animalPtr = static_cast<Animal*>(&dog); // upcast, always safe

    Dog* dogPtr = static_cast<Dog*>(animalPtr); // downcast, compiles but unchecked
    dogPtr->bark(); // fine here since animalPtr genuinely points to a Dog

    return 0;
}
```

> **A dangerous downcast still compiles cleanly**
>
> If animalPtr had actually pointed to some other Animal subclass instead of a Dog static_cast would still compile and dogPtr->bark() would be undefined behavior with no warning at all. static_cast trusts the programmer completely for this specific case.

---

## 4. dynamic_cast For Checked Downcasting

dynamic_cast performs the same downcast as static_cast but actually checks at runtime whether the object genuinely is the target type. It uses the same virtual function mechanism covered in the polymorphism modules earlier in this course. A pointer cast that fails returns nullptr instead of an invalid pointer.

```cpp
#include <iostream>
class Animal { public: virtual ~Animal() {} };
class Dog : public Animal { public: void bark() { std::cout << "Woof" << std::endl; } };
class Cat : public Animal { public: void meow() { std::cout << "Meow" << std::endl; } };

int main() {
    Animal* animalPtr = new Cat();

    Dog* dogPtr = dynamic_cast<Dog*>(animalPtr); // safely checked
    if (dogPtr) {
        dogPtr->bark();
    } else {
        std::cout << "animalPtr is not actually a Dog" << std::endl;
    }

    delete animalPtr;
    return 0;
}
```

> **Requires at least one virtual function**
>
> dynamic_cast relies on the same runtime type information a class only carries when it has at least one virtual function which is typically a virtual destructor at minimum. Attempting dynamic_cast on a class hierarchy with no virtual functions at all fails to compile.

---

## 5. dynamic_cast With References Throws Instead

A failed dynamic_cast on a pointer produces nullptr since there is no way to represent a null reference. A failed dynamic_cast on a reference instead throws std::bad_cast which needs to be caught the same way any other exception does.

```cpp
#include <iostream>
#include <stdexcept>
class Animal { public: virtual ~Animal() {} };
class Dog : public Animal {};
class Cat : public Animal {};

int main() {
    Cat cat;
    Animal& animalRef = cat;

    try {
        Dog& dogRef = dynamic_cast<Dog&>(animalRef); // throws, cat is not a Dog
    } catch (const std::bad_cast& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 6. reinterpret_cast For Raw Reinterpretation

reinterpret_cast performs no meaningful conversion at all. It just tells the compiler to treat the same underlying bits as a different type with essentially no safety checking of any kind. This already appeared briefly under file handling for treating an int's raw memory as bytes for a binary write.

```cpp
#include <iostream>
int main() {
    int value = 12345;
    char* bytes = reinterpret_cast<char*>(&value); // treat the int's memory as raw bytes

    for (size_t i = 0; i < sizeof(int); i++) {
        std::cout << static_cast<int>(static_cast<unsigned char>(bytes[i])) << " ";
    }
    std::cout << std::endl;
    return 0;
}
```

> **The most dangerous of the four by a wide margin**
>
> reinterpret_cast offers essentially no guarantees at all. It is appropriate for a narrow set of low level situations like serializing raw bytes or interfacing with hardware or a C API that expects a specific pointer representation. It should be treated with real suspicion anywhere else it shows up.

---

## 7. const_cast As A Quick Recap

const_cast was already covered in depth in the previous topic on const correctness. It is the one named cast that only ever adds or removes const or volatile. It never changes a value's actual type the way the other three casts can.

```cpp
#include <iostream>
void legacyPrint(char* text) { std::cout << text << std::endl; }

int main() {
    const char* message = "hello";
    legacyPrint(const_cast<char*>(message)); // only safe if legacyPrint truly never modifies text
    return 0;
}
```

---

## 8. Why C Style Casts Fall Out Of Favor In Modern C++

A single C style cast written as (Type)value can silently perform a static_cast or a const_cast or a reinterpret_cast or even a combination of them depending purely on the types involved. There is no way to tell which one just by reading the code. The named casts remove that ambiguity entirely by requiring the intent to be stated explicitly.

| Aspect | C Style Cast | Named Casts |
|---|---|---|
| What it does | Whichever of static_cast, const_cast, or reinterpret_cast applies, chosen silently | Exactly what its own name says, nothing more |
| Searchable in a codebase | No, blends into ordinary parenthesized expressions | Yes, a simple text search finds every one |
| Safety for downcasting | No runtime check, same as static_cast | dynamic_cast checks at runtime |
| Readability of intent | Requires knowing both types to guess the behavior | States the intent directly in the code |

---

## 9. static_cast For Explicit Constructor Calls

static_cast can also explicitly invoke a converting constructor or conversion operator. This is useful for making an implicit conversion visible in the code rather than letting it happen silently.

```cpp
#include <iostream>
class Meters {
public:
    explicit Meters(double v) : value(v) {}
    double value;
};

int main() {
    double distance = 5.0;
    Meters m = static_cast<Meters>(distance); // explicit constructor call, visible in the code

    std::cout << m.value << std::endl;
    return 0;
}
```

> **Why this matters for an explicit constructor**
>
> Meters(double) marked explicit cannot be used for an implicit conversion at all. static_cast is one of the few ways to still invoke it deliberately when a genuine conversion really is intended. That makes the intent visible right at the call site.

---

## 10. static_cast Between Unrelated Pointer Types Does Not Compile

static_cast enforces a real relationship between the source and target types. Two completely unrelated pointer types with no inheritance connection between them cannot be converted with static_cast at all. That is exactly the kind of mistake this cast is designed to catch at compile time.

```cpp
#include <iostream>
class Animal {};
class Vehicle {};

int main() {
    Animal a;
    // Vehicle* v = static_cast<Vehicle*>(&a); // would not compile, unrelated types
    std::cout << "Only reinterpret_cast could force this, and it should not" << std::endl;
    return 0;
}
```

> **A real safety boundary**
>
> reinterpret_cast could technically force this exact conversion to compile despite it making no logical sense at all. static_cast refusing to compile it here is a genuine safety feature rather than a limitation to work around.

---

## 11. dynamic_cast To void*

dynamic_cast can also convert a polymorphic pointer to void*. It returns a pointer to the most derived object regardless of which base class pointer the cast started from. This is a niche capability mostly useful for debugging or logging the object's true address.

```cpp
#include <iostream>
class Base { public: virtual ~Base() {} };
class Derived : public Base {};

int main() {
    Derived d;
    Base* basePtr = &d;

    void* mostDerived = dynamic_cast<void*>(basePtr);
    std::cout << (mostDerived == static_cast<void*>(&d)) << std::endl; // 1, true
    return 0;
}
```

---

## 12. Common Mistakes

- Using static_cast for a downcast where the object's actual type genuinely is not known for certain
- Forgetting to check a dynamic_cast pointer result for nullptr before dereferencing it
- Forgetting that dynamic_cast on a reference throws rather than returning something that needs a null check
- Reaching for reinterpret_cast between genuinely unrelated types instead of a proper conversion and risking undefined behavior
- Attempting dynamic_cast on a class hierarchy with no virtual functions at all
- Leaving old C style casts in code instead of migrating them to the named cast that actually matches the intent

---

## 13. A Realistic Worked Example

A small shape processing function shows dynamic_cast used correctly. It checks a collection of base class pointers and reacts differently depending on each object's actual runtime type.

```cpp
#include <iostream>
class Shape { public: virtual ~Shape() {} virtual double area() const = 0; };

class Circle : public Shape {
public:
    Circle(double r) : radius(r) {}
    double area() const override { return 3.14159 * radius * radius; }
    double radius;
};

class Square : public Shape {
public:
    Square(double s) : side(s) {}
    double area() const override { return side * side; }
    double side;
};

void describeShape(const Shape* shape) {
    if (const Circle* c = dynamic_cast<const Circle*>(shape)) {
        std::cout << "Circle with radius " << c->radius << std::endl;
    } else if (const Square* s = dynamic_cast<const Square*>(shape)) {
        std::cout << "Square with side " << s->side << std::endl;
    } else {
        std::cout << "Unknown shape with area " << shape->area() << std::endl;
    }
}

int main() {
    Circle circle(5.0);
    Square square(4.0);

    describeShape(&circle);
    describeShape(&square);
    return 0;
}
```

Each dynamic_cast attempt safely returns nullptr when the shape is not the type being checked for. That lets the if chain fall through to the next possibility without ever risking an invalid pointer. This pattern earns its keep specifically when the exact shape needs to be identified for reasons beyond what the shared virtual interface already provides.

---

## 14. Numeric Conversions And Narrowing

static_cast between numeric types performs the conversion but does not protect against a value that does not fit in the target type. A narrowing conversion like double to int simply truncates while a large int cast down to a smaller integer type wraps around according to well defined but easy to miss rules.

```cpp
#include <iostream>
int main() {
    double bigValue = 1e20; // far too large for an int to represent correctly
    int result = static_cast<int>(bigValue); // undefined behavior since it does not fit at all

    int normal = 300;
    unsigned char small = static_cast<unsigned char>(normal); // 44, wraps around modulo 256
    std::cout << small << std::endl;
    return 0;
}
```

> **static_cast trusts the programmer here too**
>
> Neither of these narrowing conversions produces a warning or an error from static_cast itself. Checking that a value actually fits before converting it down to a smaller type is the programmer's responsibility rather than something the cast verifies automatically.

---

## 15. A Second Worked Example Safe Downcasting In A Plugin System

A plugin style architecture where a base interface pointer might represent several different concrete plugin types is a natural fit for dynamic_cast since the calling code genuinely cannot know in advance which specific plugin it received.

```cpp
#include <iostream>
class Plugin { public: virtual ~Plugin() {} virtual void run() = 0; };

class AudioPlugin : public Plugin {
public:
    void run() override { std::cout << "Running audio plugin" << std::endl; }
    void setVolume(int v) { std::cout << "Volume set to " << v << std::endl; }
};

class VideoPlugin : public Plugin {
public:
    void run() override { std::cout << "Running video plugin" << std::endl; }
};

void configureIfAudio(Plugin* plugin) {
    if (AudioPlugin* audio = dynamic_cast<AudioPlugin*>(plugin)) {
        audio->setVolume(80); // only AudioPlugin has this extra method
    }
    plugin->run();
}

int main() {
    AudioPlugin audio;
    VideoPlugin video;

    configureIfAudio(&audio);
    configureIfAudio(&video);
    return 0;
}
```

configureIfAudio works correctly with any Plugin subclass. It only reaches for AudioPlugin's extra setVolume method when dynamic_cast confirms the object genuinely is an AudioPlugin and simply skips that step entirely for every other plugin type.

---

## 16. A Quick Reference Across All Four Named Casts

| Cast | Checked How | Typical Use |
|---|---|---|
| static_cast | Compile time only, no runtime check | Numeric conversions and known safe upcasts or downcasts |
| dynamic_cast | Runtime check using virtual function information | Safe downcasting when the exact type is not known in advance |
| reinterpret_cast | No check at all | Raw byte level reinterpretation, low level or hardware interop |
| const_cast | Compile time only, does not change the underlying type | Adding or removing const to interoperate with an older API |

Reaching for the row that actually matches the situation at hand rather than defaulting to whichever cast happens to compile is what separates deliberate type casting from a workaround that happens to silence an error.

> **A final habit worth building**
>
> Whenever an existing C style cast is spotted while reading or editing code pausing to identify which of the four named casts it actually corresponds to and rewriting it that way pays off the same way replacing a macro constant with constexpr does.

This brings casting to a close alongside const correctness and the preprocessor and namespaces as part of this course's advanced topics rounding out core C++ mechanics. Header files and compilation units are next.

---

## 17. Key Takeaways

- static_cast handles compile time verified conversions between related types with no runtime check
- A static_cast downcast compiles cleanly but has no way to verify the object actually is the target type
- dynamic_cast checks a downcast at runtime and returns nullptr for a failed pointer cast or throws std::bad_cast for a failed reference cast
- dynamic_cast requires the class hierarchy to have at least one virtual function
- reinterpret_cast performs a raw bit level reinterpretation with essentially no safety guarantees at all
- const_cast only adds or removes const or volatile and never changes the underlying type
- A C style cast silently picks whichever named cast applies with no way to tell which one from reading the code
- Named casts are searchable in a codebase in a way C style casts simply are not
- Always check a dynamic_cast pointer result for nullptr or catch std::bad_cast for a reference before using the result
- static_cast can explicitly invoke a converting constructor for a type marked explicit
- A narrowing numeric static_cast is not checked for whether the value actually fits in the target type
