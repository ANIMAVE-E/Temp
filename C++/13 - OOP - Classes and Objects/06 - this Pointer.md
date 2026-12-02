# this Pointer

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-this-pointer

car1.accelerate() and car2.accelerate() both run the exact same one copy of accelerate()'s code as the Classes and Objects topic already explained. That single shared function still needs a way to know which object's speed to actually change on any given call. The **this pointer** is how it knows.

---

## 1. What this Actually Is

Inside any non static member function C++ implicitly provides a hidden pointer named **this** which points to the exact object the function was called on. this is not declared anywhere by the programmer. It is set up automatically every time a member function runs and every plain member variable access inside that function is really shorthand for going through this.

![The shared accelerate function body using this to point at whichever specific Car object it was called on](images/cpp-this-pointer/1788860935849-963443568.png)

*The same member function code runs for every object but this always points at the specific object a given call was made on.*

```cpp
class Car {
public:
    void accelerate() {
        this->speed += 10; // explicit, exactly equivalent to plain speed += 10
    }

    int speed = 0;
};

int main() {
    Car car1, car2;
    car1.accelerate(); // inside this call this points at car1
    car2.accelerate(); // inside this call this points at car2
    return 0;
}
```

---

## 2. Every Non Static Member Function Has Its Own this

this is available inside every member function that is not marked static covered fully once Module 16 reaches Static Members. A static member function belongs to the class itself rather than to any particular object which is exactly why it has no this to work with at all. Trying to use this inside a static function is a compile error.

---

## 3. Resolving a Name Conflict

this becomes genuinely necessary rather than just implicit when a constructor's parameter shares a name with the member variable it is meant to initialize. Writing plain speed inside such a constructor would refer to the parameter not the member because the parameter is the closer name in scope. this->speed removes the ambiguity by explicitly reaching for the member.

```cpp
class Car {
public:
    Car(std::string brand, int speed) {
        this->brand = brand; // this->brand is the member, plain brand is the parameter
        this->speed = speed;
    }

    std::string brand;
    int speed;
};
```

> **A common alternative style**
>
> Some codebases avoid this naming collision entirely by giving constructor parameters a different name from the member such as a leading underscore or a trailing underscore on the member itself. Both styles are common in real C++ code and this-> stays useful even then for clarity.

---

## 4. this Is a Pointer Not a Reference

The type of this inside a member function of Car is Car* not Car. this holds the address of the calling object exactly the way any other pointer covered in Module 9 holds an address. Reaching a member through this uses the arrow operator this->member which is shorthand for (*this).member exactly matching how the arrow operator already worked for any other pointer to an object.

```cpp
#include <iostream>
class Car {
public:
    void printAddress() {
        std::cout << this << std::endl; // prints the memory address this object lives at
    }
};

int main() {
    Car car1, car2;
    car1.printAddress(); // prints car1's own address
    car2.printAddress(); // prints a different address, car2's own
    return 0;
}
```

---

## 5. Dereferencing this With the Star Operator

Since this is a pointer *this dereferences it back into the actual object itself rather than a pointer to that object. Writing *this inside a member function refers to the whole calling object by value in expression terms which is exactly what gets used a moment from now to return the calling object itself from a member function.

---

## 6. Returning *this by Reference for Chaining

A member function can return *this which dereferences the this pointer to return the calling object itself by reference. Doing this lets several calls on the same object be chained together in a single expression which is a common pattern in builder style classes.

![setBrand returning the object itself which lets setSpeed be called right after it followed by setColor all on the same object in one chained expression](images/cpp-this-pointer/1788860936701-947254336.png)

*Returning a reference to the calling object through this is what allows several member function calls to be chained together.*

```cpp
#include <string>
class Car {
public:
    Car& setBrand(std::string b) { brand = b; return *this; } // returns the object itself
    Car& setSpeed(int s) { speed = s; return *this; }

    std::string brand;
    int speed;
};

int main() {
    Car car1;
    car1.setBrand("Toyota").setSpeed(60); // chained because each call returns *this
    return 0;
}
```

---

## 7. Why the Return Type Has to Be a Reference

Returning Car instead of Car& from setBrand would return a brand new copy of the object rather than the original one meaning setSpeed called right after it would end up modifying that throwaway copy instead of car1 itself. Returning Car& avoids the copy entirely and makes every chained call operate on the exact same original object all the way through the chain.

---

## 8. this Inside a const Member Function

A member function marked const covered already through the getters used throughout this module changes the type of this from ClassName* to const ClassName*. That is exactly what a const member function guarantees: through this the function can read the object's members but the compiler refuses to compile any line that tries to modify one.

```cpp
class Car {
public:
    void printSpeed() const {
        // this is const Car* here, speed can be read but not modified
        std::cout << speed << std::endl;
        // speed = 100; // error, this function promised not to modify the object
    }
    int speed = 0;
};
```

---

## 9. this Cannot Be Used Inside a static Member Function

A static member function has no calling object at all which is exactly why it has no this pointer to work with. Trying to write this or a plain member variable name that would normally go through this inside a static function fails to compile. Module 16's Static Members topic explains this distinction from the opposite direction in full.

```cpp
class Car {
public:
    static int totalCars;
    // static void badExample() { this->totalCars++; } // error, no this in a static function
    static void goodExample() { totalCars++; } // fine, totalCars is itself static
};
```

---

## 10. A Second Worked Example: Linking Nodes Together

this shows up naturally anywhere a class needs to hand a pointer to its own current object over to something else such as a simple linked list node connecting itself to the next node in a chain.

```cpp
#include <iostream>
class ListNode {
public:
    int value;
    ListNode* next = nullptr;

    void linkTo(ListNode* other) {
        this->next = other; // this-> makes it explicit that next belongs to the calling node
    }
};

int main() {
    ListNode first;
    ListNode second;
    first.value = 1;
    second.value = 2;
    first.linkTo(&second); // first's next now points at second
    std::cout << first.next->value << std::endl; // 2
    return 0;
}
```

---

## 11. A Third Worked Example: A Fluent Config Builder

A slightly larger chaining example shows how natural this style reads once several setter functions are all chained together to build up a configuration object in a single expression instead of one assignment per line.

```cpp
#include <string>
class ServerConfig {
public:
    ServerConfig& setHost(std::string h) { host = h; return *this; }
    ServerConfig& setPort(int p) { port = p; return *this; }
    ServerConfig& setUseHttps(bool value) { useHttps = value; return *this; }

    std::string host;
    int port = 80;
    bool useHttps = false;
};

int main() {
    ServerConfig config;
    config.setHost("example.com").setPort(443).setUseHttps(true); // one fluent chain
    return 0;
}
```

---

## 12. Guarding Against Self Assignment

Comparing an incoming reference against this is a real technique used to detect when an object is being assigned to itself such as car1 = car1 which can otherwise cause subtle bugs in a class managing its own resources. Module 17 revisits this exact pattern properly once copy assignment and dynamic memory are covered together.

```cpp
class Car {
public:
    Car& operator=(const Car& other) {
        if (this == &other) return *this; // guards against car1 = car1
        brand = other.brand;
        return *this;
    }
    std::string brand;
};
```

---

## 13. Passing this to an Outside Function

A member function is also free to hand this off to some other function that expects a pointer to the class such as registering the current object with an external system that needs to call back into it later. This is a genuinely common pattern in event driven and callback style code where an object needs a way to identify itself to something outside its own class.

```cpp
class Button {
public:
    void registerWith(EventSystem& system) {
        system.subscribe(this); // hands the current object's address to something outside itself
    }
};
```

---

## 14. A Quick Mental Model to Remember this By

| Question | Answer |
|---|---|
| What type is this inside a Car member function | Car* |
| What does *this refer to | The calling object itself |
| When is this unavailable | Inside a static member function |
| What changes inside a const member function | this becomes const Car* |

---

## 15. Common Mistakes with this

- Trying to use this inside a static member function where no calling object and therefore no this exists at all.
- Returning Car instead of Car& from a chained setter which silently breaks the chain by operating on a throwaway copy instead of the original object.
- Forgetting that inside a const member function this becomes a pointer to a const object meaning any attempt to modify a member through it fails to compile.
- Writing this-> everywhere out of habit even when there is no actual naming conflict which adds noise without adding any real clarity.

---

## 16. this and the Object It Points to Never Change Mid Function

Once a member function begins running the address held by this stays fixed for that entire call. It never shifts to point at a different object partway through even if the function happens to work with several other objects of the same class along the way through their own separate parameters or references.

---

## 17. A Fourth Worked Example: Comparing this Against a Parameter

A small isSameCar function shows this being compared directly against the address of another object entirely which is exactly the same technique the self assignment guard used earlier only applied to a plain comparison instead of an assignment operator.

```cpp
#include <iostream>
class Car {
public:
    bool isSameCar(const Car* other) {
        return this == other; // compares addresses, true only if they are the exact same object
    }
};

int main() {
    Car car1, car2;
    std::cout << car1.isSameCar(&car1) << std::endl; // 1, true, same object
    std::cout << car1.isSameCar(&car2) << std::endl; // 0, false, different objects
    return 0;
}
```

> **This is an identity check not a value check**
>
> isSameCar above checks whether two pointers refer to the exact same object in memory. It says nothing about whether two different Car objects happen to hold equal brand and speed values. That would need its own operator== overload covered in Module 15's Operator Overloading topic instead.

---

## 18. Key Takeaways

- Inside a non static member function **this** is an implicit pointer to the exact object the function was called on.
- Every plain member variable access inside a member function is really shorthand for going through this.
- this-> is needed to resolve a naming conflict when a constructor parameter shares a name with the member it initializes.
- this has type ClassName* and becomes const ClassName* inside a const member function.
- Returning *this by reference from a member function lets multiple calls on the same object be chained together in one expression.
- A static member function has no this since it has no calling object to point at.
- Comparing this against an incoming reference is the standard way to guard against an object being assigned to itself.
- this can be handed off to an outside function such as an event system when an object needs to identify itself for a later callback.
