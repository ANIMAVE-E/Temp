# Static Members

*C++ › OOP - Encapsulation and Friend Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-16-oop-encapsulation-and-friend-functions/cpp-static-members

The very first topic of Module 13 already drew a distinction between member data being duplicated per object and member functions being shared as one copy of code. A **static member** lets a piece of data itself be shared across every object of a class too instead of being duplicated the normal way.

---

## 1. A Static Data Member Is Shared

A member variable declared with the static keyword exists as exactly one single copy shared across every object of that class rather than one copy per object. Changing it through any single object changes it for every object since they are all really looking at the exact same piece of memory.

![A single shared static totalCars counter connected to three separate Car objects each still keeping their own individual brand and speed](images/cpp-static-members/1788862883766-455003651.png)

*A static member exists as one shared copy across every object while ordinary members stay duplicated per object as usual.*

```cpp
#include <iostream>
#include <string>
class Car {
public:
    Car() { totalCars++; } // every new Car increments the one shared counter

    static int totalCars; // declaration inside the class

    std::string brand; // ordinary member, still duplicated per object as usual
};

int Car::totalCars = 0; // definition outside the class, required exactly once

int main() {
    Car car1, car2, car3;
    std::cout << Car::totalCars << std::endl; // 3, one shared counter across all objects
    return 0;
}
```

> **The separate definition line is not optional**
>
> A static data member is only declared inside the class body. It needs a separate definition outside the class exactly once in a source file such as int Car::totalCars = 0; above or the program will fail to link. This is different from an ordinary member which never needs anything outside the class.

---

## 2. Accessing a Static Member Through the Class Name

A static member can be reached through the class name and the scope resolution operator such as Car::totalCars without needing any object to exist at all. It can also be reached through an individual object using the ordinary dot operator such as car1.totalCars though this is somewhat misleading style since it looks like it belongs to car1 specifically when it really does not.

```cpp
std::cout << Car::totalCars << std::endl; // preferred, makes clear this is shared
std::cout << car1.totalCars << std::endl; // also legal but can misleadingly look object specific
```

---

## 3. Static Member Functions

A member function can also be declared static which means it belongs to the class itself rather than to any particular object. A static member function can be called without ever creating an object at all using ClassName::functionName() and it can only directly access other static members since it has no this pointer and therefore no specific object's data to work with.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    Car() { totalCars++; }

    static int getTotalCars() { // static member function
        return totalCars; // fine, totalCars is also static
        // return brand; // error, no object so no this, brand is unreachable here
    }

private:
    static int totalCars;
    std::string brand;
};

int Car::totalCars = 0;

int main() {
    Car car1, car2;
    std::cout << Car::getTotalCars() << std::endl; // 2, called without any object at all
    return 0;
}
```

---

## 4. A Static Member Function Has No this Pointer

Module 13's this Pointer topic already noted this in passing from the opposite direction. A static member function has no calling object so it has no this at all which is exactly why it can only reach other static members directly and cannot reach an ordinary member like brand without being handed a specific object to work with as a parameter.

---

## 5. A Common Real Use: Class Wide Constants

static combined with const is a common way to attach a constant that belongs to the class itself rather than to any object such as a maximum allowed value every object of that class should share. Since C++17 such a constant can even be defined directly inside the class body using static constexpr avoiding the separate outside definition line entirely.

```cpp
class Circle {
public:
    static constexpr double PI = 3.14159; // shared constant, defined right here since C++17

    double area(double radius) const { return PI * radius * radius; }
};
```

---

## 6. A Second Worked Example: A Unique Id Generator

A static counter used inside a constructor to hand out a unique id to every new object shows a genuinely practical everyday use for static members. Each Ticket object automatically gets a different id without any outside code ever needing to manage that numbering itself.

```cpp
#include <iostream>
class Ticket {
public:
    Ticket() { id = nextId; nextId++; } // hands out the next unique id automatically

    int id;
    static int nextId;
};

int Ticket::nextId = 1000;

int main() {
    Ticket t1, t2, t3;
    std::cout << t1.id << " " << t2.id << " " << t3.id << std::endl; // 1000 1001 1002
    return 0;
}
```

---

## 7. A Third Worked Example: A Shared Configuration Flag

A static boolean shared across every instance of a Logger class shows static used to control behavior program wide rather than per object. Flipping the shared flag once through the class name changes what every existing and future Logger object does without touching each one individually.

```cpp
#include <iostream>
#include <string>
class Logger {
public:
    void log(std::string msg) {
        if (verboseMode) std::cout << "[VERBOSE] " << msg << std::endl;
        else std::cout << msg << std::endl;
    }

    static bool verboseMode;
};

bool Logger::verboseMode = false;

int main() {
    Logger::verboseMode = true; // affects every Logger object at once
    Logger logger1;
    logger1.log("Starting up"); // prints with the verbose prefix now
    return 0;
}
```

---

## 8. Common Mistakes with Static Members

- Forgetting the separate outside definition line for a static data member and hitting a linker error rather than a compiler error.
- Trying to reach an ordinary member from inside a static member function without a specific object to work with.
- Accessing a static member through an individual object's dot operator in a way that misleadingly suggests it belongs to that object specifically.
- Assuming each object gets its own copy of a static member when in reality every object shares the exact same one.

---

## 9. A Fourth Worked Example: Static Members Shared Across a Multilevel Chain

A static member declared in a base class stays a single shared value across every derived class too, not just across objects of the base class itself. Every Vehicle SportsCar and Motorcycle object from Module 14's inheritance topics would all share the exact same one totalVehicles counter if it were declared on Vehicle.

```cpp
#include <iostream>
class Vehicle {
public:
    Vehicle() { totalVehicles++; }
    static int totalVehicles;
};

int Vehicle::totalVehicles = 0;

class Car : public Vehicle {};

int main() {
    Car c1, c2;
    Vehicle v1;
    std::cout << Vehicle::totalVehicles << std::endl; // 3, one shared counter across the whole hierarchy
    return 0;
}
```

---

## 10. Static Members and the this Pointer Recap

Module 13's this Pointer topic already explained why a static member function has no this available. This topic supplies the other half of that story, a static member function has no this precisely because static members and static functions were designed to belong to the class as a whole rather than to any individual object.

---

## 11. A Fifth Worked Example: A Static Object Pool Size Limit

A static constant paired with a static counter shows both static techniques from this topic working together. ConnectionPool refuses to create more than maxConnections total connections by checking a shared static count against a shared static limit before allowing a new one.

```cpp
class Connection {
public:
    static bool createNew() {
        if (activeCount >= maxConnections) return false;
        activeCount++;
        return true;
    }

    static int activeCount;
    static const int maxConnections = 5;
};

int Connection::activeCount = 0;
```

---

## 12. A Sixth Worked Example: Static Members in a Utility Class

A class made entirely of static members and static functions with no constructor ever meant to be called works as a simple namespace style utility grouping related functionality under one name without ever needing an actual object at all.

```cpp
#include <iostream>
class MathUtils {
public:
    static double square(double x) { return x * x; }
    static double cube(double x) { return x * x * x; }
};

int main() {
    std::cout << MathUtils::square(4) << std::endl; // 16, no object ever created
    return 0;
}
```

---

## 13. Quick Reference Table for This Topic

| Term | Meaning |
|---|---|
| static data member | One shared copy across every object of a class |
| static member function | Belongs to the class, callable without any object, no this |
| static constexpr | A shared constant defined directly inside the class since C++17 |

---

## 14. Static Members Across the Object Oriented Modules

Static members close out the object oriented toolkit this course has been assembling since Module 13. Every remaining piece, constructors and destructors, inheritance, polymorphism, encapsulation and now shared state, works together the same way in real production C++ classes.

---

## 15. A Quick Self Check

A useful habit when reaching for static is asking whether the value or function genuinely belongs to the class as a whole rather than to any single object. If the honest answer is no an ordinary member almost always fits the design better.

---

## 16. A Seventh Worked Example: Tracking a High Score

A static highScore shared across every Game object shows a genuinely common pattern from real software. Every play session updates the exact same shared value so the current record is always visible no matter which specific Game object happens to check it.

```cpp
#include <iostream>
class Game {
public:
    void finishRound(int score) {
        if (score > highScore) highScore = score;
    }
    static int highScore;
};

int Game::highScore = 0;

int main() {
    Game session1, session2;
    session1.finishRound(500);
    session2.finishRound(750);
    std::cout << Game::highScore << std::endl; // 750, shared across both sessions
    return 0;
}
```

---

## 17. This Topic Closes Out Module 16

Encapsulation and getters and setters and friend functions and friend classes and static members together form a complete picture of how a class controls its own data. Module 17 shifts focus to memory itself covering the stack the heap and the pointers that manage dynamically allocated objects directly.

---

## 18. A Closing Thought on Shared State

Static members are a genuinely useful tool but shared mutable state is also exactly the kind of thing that becomes hard to reason about once a program grows large or starts using multiple threads which is a concern Module 24 returns to directly.

---

## 19. Key Takeaways

- A **static data member** exists as exactly one copy shared across every object of a class instead of being duplicated per object.
- A static data member needs a separate definition outside the class exactly once or the program fails to link. The exception is a static constexpr defined directly in the class.
- A **static member function** belongs to the class itself can be called without any object through ClassName::functionName() and can only directly reach other static members.
- A static member function has no this pointer since it has no calling object.
- static combined with const or constexpr is a common way to attach a shared class wide constant.
- A shared static flag or counter is a genuinely practical everyday use for coordinating behavior or state across every object of a class at once.
