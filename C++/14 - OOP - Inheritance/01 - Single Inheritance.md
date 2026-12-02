# Single Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-single-inheritance

Every class built in Module 13 started completely from scratch. Real programs rarely work that way. A SportsCar and a Sedan both are a kind of vehicle and both already share brand and speed. **Inheritance** lets one class reuse another class's members instead of retyping them and this topic covers its simplest form where one class inherits from exactly one other.

---

## 1. Base Class and Derived Class

The class being inherited from is called the **base class** sometimes called the parent class. The class doing the inheriting is called the **derived class** sometimes called the child class. A derived class automatically gets every public and protected member of its base class plus whatever new members it declares on its own.

![A Vehicle base class with brand and speed and a Car derived class extending it with an extra numDoors member](images/cpp-single-inheritance/1788861105037-779259422.png)

*A derived class starts with everything its base class already has and adds its own members on top.*

```cpp
#include <string>
class Vehicle {
public:
    std::string brand;
    int speed = 0;

    void accelerate() { speed += 10; }
};

class Car : public Vehicle { // Car inherits from Vehicle
public:
    int numDoors = 4; // Car's own new member
};

int main() {
    Car myCar;
    myCar.brand = "Toyota";  // inherited from Vehicle
    myCar.accelerate();      // inherited from Vehicle
    myCar.numDoors = 4;      // Car's own member
    return 0;
}
```

---

## 2. The Inheritance Syntax

A derived class is written as class DerivedName : accessLevel BaseName followed by its own body. The accessLevel keyword here is almost always public for the kind of everyday inheritance covered in this module and public inheritance is exactly what every example in this topic uses. Access Control in Inheritance later in this module explains what changes when protected or private is used there instead.

---

## 3. What a Derived Class Inherits

A derived class inherits every public and protected member variable and member function its base class declares. It also inherits any default member initializers those members were given. The derived class never has to redeclare brand or accelerate() itself since Vehicle already provides them and Car simply reuses that same code and that same shape.

---

## 4. What a Derived Class Cannot Reach

A derived class inherits public and protected members but it never gets access to a base class's private members directly. Car cannot reach a private member of Vehicle even though Car objects still contain that data internally. This is exactly why protected exists: it gives a derived class access that private would block while still keeping outside code shut out.

| Base class member's access level | Reachable from the derived class |
|---|---|
| public | Yes |
| protected | Yes |
| private | No |

---

## 5. A Derived Object Contains Its Base Part Too

A SportsCar object is not just its own added members floating separately somewhere. It genuinely contains a full Vehicle sized piece of memory as part of itself alongside whatever SportsCar itself adds. sizeof(SportsCar) reflects this: it is at least as large as sizeof(Vehicle) plus the size of whatever new members SportsCar declares.

![One SportsCar object in memory containing a Vehicle sized part holding brand and speed alongside its own added topSpeed member](images/cpp-single-inheritance/1788861105852-557432222.png)

*A derived object physically contains its base class's members as part of its own memory layout.*

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    std::string brand;
    int speed = 0;

    void accelerate() { speed += 10; }
};

class SportsCar : public Vehicle {
public:
    int topSpeedKmh = 0;
};

int main() {
    std::cout << sizeof(Vehicle) << std::endl;   // size of brand plus speed
    std::cout << sizeof(SportsCar) << std::endl; // at least that much, plus topSpeedKmh
    return 0;
}
```

---

## 6. Extending Behavior in the Derived Class

A derived class is not limited to adding brand new members. It can also add entirely new member functions that build on top of inherited ones. A SportsCar could add a boost() function that calls the inherited accelerate() function twice giving it a behavior Vehicle never had on its own.

```cpp
class SportsCar : public Vehicle {
public:
    void boost() {
        accelerate(); // reuses the inherited function
        accelerate(); // called twice for a bigger speed jump
    }
};
```

---

## 7. Redefining a Base Function in the Derived Class

A derived class can also declare a function with the exact same name and parameters as one its base class already has. Doing this without the virtual keyword covered fully in Module 15 does not override the base version polymorphically. It simply hides the base version whenever the function is called directly through a Car typed variable or object. That distinction matters a great deal once base class pointers enter the picture in Module 15.

```cpp
#include <iostream>
class Vehicle {
public:
    void honk() { std::cout << "Generic honk" << std::endl; }
};

class Car : public Vehicle {
public:
    void honk() { std::cout << "Car honk" << std::endl; } // hides Vehicle's honk, not yet virtual
};

int main() {
    Car myCar;
    myCar.honk(); // Car honk, the derived version was called directly
    return 0;
}
```

---

## 8. Calling the Base Version Explicitly

Even after a derived class redefines a function the original base version is not gone. It can still be reached explicitly by qualifying the call with the base class name and the scope resolution operator. This is useful when a derived version wants to add behavior on top of the base version rather than replacing it entirely.

```cpp
class Car : public Vehicle {
public:
    void honk() {
        Vehicle::honk();  // explicitly calls the base version first
        std::cout << "Car honk on top" << std::endl; // then adds its own behavior
    }
};
```

---

## 9. A Second Worked Example: Employee to Manager

A workplace themed example shows the exact same pattern in a different domain. An Employee base class holds a name and a salary. A Manager derived class adds a team size on top of everything Employee already provides.

```cpp
#include <iostream>
#include <string>
class Employee {
public:
    std::string name;
    double salary = 0;

    void printInfo() {
        std::cout << name << " earns " << salary << std::endl;
    }
};

class Manager : public Employee {
public:
    int teamSize = 0;
};

int main() {
    Manager mgr;
    mgr.name = "Sana";      // inherited from Employee
    mgr.salary = 90000;     // inherited from Employee
    mgr.teamSize = 5;       // Manager's own member
    mgr.printInfo();        // inherited function works on mgr's own data
    return 0;
}
```

---

## 10. A Third Worked Example: Shape to Circle

A geometry themed example shows inheritance reused for computation rather than just data. A Shape base class holds a name label while a Circle derived class adds a radius and its own area calculating function built on top of what Shape provides.

```cpp
#include <iostream>
#include <string>
class Shape {
public:
    std::string name = "Shape";
    void describe() { std::cout << "This is a " << name << std::endl; }
};

class Circle : public Shape {
public:
    Circle(double r) : radius(r) { name = "Circle"; }
    double area() { return 3.14159 * radius * radius; }
    double radius;
};

int main() {
    Circle c(5.0);
    c.describe();               // inherited from Shape, uses Circle's own name value
    std::cout << c.area() << std::endl; // Circle's own function
    return 0;
}
```

---

## 11. Inheritance Models an Is-A Relationship

Inheritance should only be used when the derived class genuinely is a more specific version of the base class. A Circle is a Shape and a Manager is an Employee which both hold up naturally. A design that instead needs one class to simply use another without actually being a more specific version of it usually fits better as a member variable of that other type which is a relationship called composition rather than inheritance.

> **Composition as the alternative worth knowing about**
>
> A Car does not inherit from Engine since a car is not a kind of engine. A Car instead holds an Engine as a member variable which is composition rather than inheritance. Both patterns reuse another class's functionality. Inheritance models is-a and composition models has-a. Picking the wrong one for a given design is a common source of awkward code.

---

## 12. Common Mistakes with Single Inheritance

- Using inheritance for a has-a relationship that should have been composition instead such as making Car inherit from Engine.
- Redefining a base function without virtual and being surprised later when calling it through a base class pointer does not behave the way it did when called directly.
- Forgetting that a derived class still cannot reach a base class's private members even though it can reach public and protected ones.
- Assuming a derived class automatically inherits its base class's constructors which it does not. This gets covered fully later in this module.

---

## 13. A Derived Class Can Have Its Own Constructor

A derived class is free to define its own constructor exactly like any other class. Module 14's own Constructor and Destructor Order in Inheritance topic covers this in full including how a derived constructor interacts with its base class's constructor. For now it is worth knowing that Car above could add its own constructor without anything about the inheritance relationship changing.

```cpp
class Car : public Vehicle {
public:
    Car(std::string carBrand, int doors) : numDoors(doors) {
        brand = carBrand; // still reaches Vehicle's inherited member directly
    }
    int numDoors;
};
```

---

## 14. Checking Whether a Class Is Actually a Base of Another

std::is_base_of from the type traits library covered briefly here as a preview can check at compile time whether one class is a base of another which is occasionally useful in generic code that needs to verify an inheritance relationship exists before relying on it. This is a more advanced tool than this module needs day to day but worth recognizing by name.

```cpp
#include <type_traits>

static_assert(std::is_base_of<Vehicle, Car>::value, "Car should inherit from Vehicle");
```

---

## 15. A Fourth Worked Example: Animal to Dog

A classic Animal to Dog example reinforces the pattern one more time in a domain many learners already find intuitive. Animal holds a name and a generic makeSound function. Dog inherits from Animal and adds its own fetch behavior on top.

```cpp
#include <iostream>
#include <string>
class Animal {
public:
    std::string name;
    void makeSound() { std::cout << name << " makes a sound" << std::endl; }
};

class Dog : public Animal {
public:
    void fetch() { std::cout << name << " fetches the ball" << std::endl; }
};

int main() {
    Dog myDog;
    myDog.name = "Rex";
    myDog.makeSound(); // inherited
    myDog.fetch();     // Dog's own
    return 0;
}
```

---

## 16. Single Inheritance Is the Foundation for Everything Else in This Module

Every remaining topic in Module 14 and every topic in Module 15 builds directly on the base class and derived class vocabulary this topic introduced. Multilevel inheritance chains single inheritance links together. Hierarchical inheritance branches single inheritance out from one shared base. Virtual functions in Module 15 change how a redefined function like honk() above actually gets resolved when called through a base class pointer.

---

## 17. A Quick Sanity Check Before Reaching for Inheritance

Before writing class Derived colon public Base it helps to say the relationship out loud as a full sentence such as a Dog is an Animal. If that sentence sounds natural inheritance is very likely the right tool. If it sounds forced such as saying a Car is an Engine composition described earlier in this topic is almost always the better fit instead.

---

## 18. A Quick Sanity Check Before Reaching for Inheritance

Before writing class Derived colon public Base it helps to say the relationship out loud as a full sentence such as a Dog is an Animal. If that sentence sounds natural inheritance is very likely the right tool. If it sounds forced such as saying a Car is an Engine composition described earlier in this topic is almost always the better fit instead.

---

## 19. Key Takeaways

- **Inheritance** lets a derived class reuse a base class's members instead of redefining them from scratch.
- A derived class automatically gets every public and protected member of its base class plus any new members it adds itself.
- class Derived : public Base is the syntax used for the everyday public inheritance covered throughout this module.
- A derived class never gets direct access to a base class's private members only to its public and protected ones.
- A derived object physically contains its base class's members as part of its own memory layout.
- A derived class can redefine a base function or call the base version explicitly with Base::functionName().
- Inheritance should model a genuine is-a relationship. A has-a relationship usually fits composition better instead.
