# Constructor and Destructor Order in Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-constructor-and-destructor-order-in-inheritance

Module 13 covered how a single class's constructor and destructor run. Once inheritance adds a base class and a derived class into the picture a Car object actually has two constructors and two destructors involved: one from Vehicle and one from Car. C++ defines a strict order for exactly when each one runs and getting that order backwards would leave a derived class building on top of a base that is not ready yet.

---

## 1. Constructors Run Base First

When a Car object is created Vehicle's constructor always runs completely before Car's own constructor body starts. This makes sense logically: Car's constructor might depend on members Vehicle sets up so Vehicle needs to already be fully built before Car adds anything on top of it.

![Vehicle constructor running first then Car constructor then later Car destructor running first followed by Vehicle destructor](images/cpp-constructor-and-destructor-order-in-inheritance/1788861623803-418630741.png)

*Construction runs base first then derived. Destruction reverses that order running derived first then base.*

```cpp
#include <iostream>
class Vehicle {
public:
    Vehicle() { std::cout << "Vehicle constructor" << std::endl; }
    ~Vehicle() { std::cout << "Vehicle destructor" << std::endl; }
};

class Car : public Vehicle {
public:
    Car() { std::cout << "Car constructor" << std::endl; }
    ~Car() { std::cout << "Car destructor" << std::endl; }
};

int main() {
    Car myCar;
    return 0;
}
// Output when myCar is created:
//   Vehicle constructor
//   Car constructor
// Output when myCar goes out of scope at the end of main:
//   Car destructor
//   Vehicle destructor
```

---

## 2. Destructors Run in Reverse: Derived First

Destruction runs in exactly the opposite order from construction. Car's destructor runs first followed by Vehicle's destructor. This also makes sense: Car's destructor might still need to use members that Vehicle owns while cleaning up so Vehicle must not be torn down until after Car has finished its own cleanup.

---

## 3. This Order Is Not Optional

Nothing about this ordering can be changed or reversed by the programmer. C++ enforces base first construction and derived first destruction automatically for every class with a base regardless of what either constructor or destructor's body actually does. Understanding this as a fixed guarantee rather than something that merely happens to work this way in practice is worth internalizing early.

---

## 4. Passing Arguments to a Base Constructor

If Vehicle only offers a parameterized constructor and no default constructor Car's own constructor must explicitly call it through Car's member initializer list exactly the same way a member variable gets initialized there. Leaving it out would fail to compile since C++ cannot invent arguments for a base constructor that requires them.

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    Vehicle(std::string vehicleBrand) : brand(vehicleBrand) {
        std::cout << "Vehicle constructor for " << brand << std::endl;
    }
    std::string brand;
};

class Car : public Vehicle {
public:
    Car(std::string carBrand, int doors)
        : Vehicle(carBrand), numDoors(doors) { // explicitly calls Vehicle's constructor
        std::cout << "Car constructor" << std::endl;
    }
    int numDoors;
};

int main() {
    Car myCar("Toyota", 4); // Vehicle("Toyota") runs first then Car's own body
    return 0;
}
```

---

## 5. What Happens if the Base Constructor Call Is Left Out

If Car's initializer list does not explicitly call Vehicle's constructor and Vehicle has no usable default constructor the code simply fails to compile with an error explaining that no matching Vehicle constructor was found. This is one of the more common compiler errors beginners hit right after adding a parameterized constructor to a base class that other derived classes already depend on.

> **A quick fix for this exact error**
>
> Adding the explicit base constructor call to the derived class's initializer list such as Vehicle(carBrand) above resolves this error immediately. It is worth recognizing this error shape on sight since the fix is always the same small addition.

---

## 6. A Derived Class Never Inherits a Base's Constructors Automatically

A derived class does not automatically gain a usable version of every constructor its base class defines just by inheriting from it. Car needs its own constructor written explicitly even if that constructor's only job is to forward straight through to Vehicle's constructor. This is exactly why Car's constructor above had to be written by hand rather than being inherited for free.

```cpp
class Car : public Vehicle {
public:
    using Vehicle::Vehicle; // inheriting constructors, a C++11 feature that opts back in explicitly
};

int main() {
    Car myCar("Toyota"); // now works, borrowing Vehicle's constructor through the using declaration
    return 0;
}
```

> **Inheriting constructors is an explicit opt in not the default**
>
> The using Base::Base; syntax shown above is a real C++11 feature that lets a derived class opt into reusing its base's constructors without writing forwarding constructors by hand. It has to be written deliberately though since it never happens automatically just from declaring the inheritance relationship itself.

---

## 7. The Order Extends Naturally Down a Multilevel Chain

For the three level SportsCar chain from Module 14's Multilevel Inheritance topic construction runs Vehicle then Car then SportsCar in that order and destruction reverses it to SportsCar then Car then Vehicle. Each level still only needs to explicitly call the constructor directly above it in the chain rather than every ancestor at once.

---

## 8. A Second Worked Example: Tracking Construction With a Log

A small logging example makes the ordering guarantee easy to verify experimentally. Each class in a two level Employee to Manager chain logs its own construction and destruction which prints in exactly the order this topic describes every single time the program runs.

```cpp
#include <iostream>
class Employee {
public:
    Employee() { std::cout << "Employee built" << std::endl; }
    ~Employee() { std::cout << "Employee torn down" << std::endl; }
};

class Manager : public Employee {
public:
    Manager() { std::cout << "Manager built" << std::endl; }
    ~Manager() { std::cout << "Manager torn down" << std::endl; }
};

int main() {
    Manager mgr;
    return 0;
}
// Employee built, Manager built, Manager torn down, Employee torn down
```

---

## 9. Common Mistakes with Constructor and Destructor Order

- Forgetting to explicitly call a base constructor from the derived class's initializer list when the base has no usable default constructor.
- Assuming a derived class automatically inherits its base's constructors without an explicit using Base::Base; declaration.
- Expecting to reorder construction or destruction by writing code differently when the base first derived first pattern is actually enforced automatically by the language.
- Relying on a derived destructor to still safely use base class members after wrongly assuming the base was already torn down when in fact the base is only destroyed after the derived destructor finishes.

---

## 10. Member Objects Inside a Derived Class Follow Their Own Sub Order

If Car itself holds a member object such as an Engine on top of inheriting from Vehicle the full construction order becomes Vehicle first then Engine as Car's own member in its declared order and finally Car's own constructor body. Destruction reverses all of it together running Car's body first then Engine then Vehicle last combining the inheritance rule from this topic with the member destruction order Module 13's Destructors topic already covered.

```cpp
#include <iostream>
class Engine { public: Engine() { std::cout << "Engine built" << std::endl; } ~Engine() { std::cout << "Engine torn down" << std::endl; } };
class Vehicle { public: Vehicle() { std::cout << "Vehicle built" << std::endl; } ~Vehicle() { std::cout << "Vehicle torn down" << std::endl; } };

class Car : public Vehicle {
public:
    Car() { std::cout << "Car built" << std::endl; }
    ~Car() { std::cout << "Car torn down" << std::endl; }
    Engine engine;
};

int main() {
    Car myCar;
    return 0;
}
// Vehicle built, Engine built, Car built
// Car torn down, Engine torn down, Vehicle torn down
```

---

## 11. A Third Worked Example: Multiple Inheritance Construction Order

Combining this topic with Module 14's Multiple Inheritance topic a HybridCar inheriting from both Engine and Battery constructs its bases strictly in the order they were listed in the inheritance declaration. Destruction then reverses that exact same order all the way through.

```cpp
#include <iostream>
class Engine { public: Engine() { std::cout << "Engine built" << std::endl; } ~Engine() { std::cout << "Engine torn down" << std::endl; } };
class Battery { public: Battery() { std::cout << "Battery built" << std::endl; } ~Battery() { std::cout << "Battery torn down" << std::endl; } };

class HybridCar : public Engine, public Battery {
public:
    HybridCar() { std::cout << "HybridCar built" << std::endl; }
    ~HybridCar() { std::cout << "HybridCar torn down" << std::endl; }
};

int main() {
    HybridCar car;
    return 0;
}
// Engine built, Battery built, HybridCar built
// HybridCar torn down, Battery torn down, Engine torn down
```

---

## 12. Why the Compiler Enforces This Rather Than Trusting the Programmer

> **A safety guarantee not just a convention**
>
> Letting a derived constructor run before its base finished setting up would mean the derived constructor could end up reading uninitialized base members which is exactly the kind of undefined behavior C++ works hard to prevent here. Enforcing the order automatically removes an entire category of bug that would otherwise depend on every programmer remembering to get the order right by hand every single time.

---

## 13. A Quick Mental Checklist for Predicting Output

- List every base class involved in the order they appear in the inheritance declaration.
- List every member object in the order it was declared inside the class body.
- Construction order is: bases in listed order then members in declared order then this class's own constructor body.
- Destruction order is the exact same list reversed from end to start.

---

## 14. A Fourth Worked Example: Predicting Output Before Running It

A genuinely useful exercise is writing out the expected construction and destruction order for a new class hierarchy on paper before compiling it then checking that prediction against the actual program output. This habit builds real confidence in the ordering rules faster than reading about them alone ever could.

```cpp
#include <iostream>
class A { public: A() { std::cout << "A built" << std::endl; } ~A() { std::cout << "A torn down" << std::endl; } };
class B : public A { public: B() { std::cout << "B built" << std::endl; } ~B() { std::cout << "B torn down" << std::endl; } };
class C : public B { public: C() { std::cout << "C built" << std::endl; } ~C() { std::cout << "C torn down" << std::endl; } };

int main() {
    C obj;
    return 0;
}
// predict the six lines of output before running this
```

---

## 15. This Ordering Interacts Directly With Virtual Destructors Later

> **A forward pointer worth having in mind**
>
> Everything this topic covers assumes destruction is triggered the normal way through the object's own actual type. Module 15's Virtual Destructors topic covers a specific complication that shows up when a derived object is deleted through a base class pointer instead which can skip the derived part of this exact ordering entirely unless the base destructor is marked virtual.

---

## 16. A Fifth Worked Example: Four Classes Deep

Extending the earlier prediction exercise one level further reinforces how the pattern scales to any chain length without changing at all. A four class chain still just follows bases first for construction and the exact reverse for destruction no matter how many levels are involved.

```cpp
#include <iostream>
class W { public: W() { std::cout << "W" << std::endl; } ~W() { std::cout << "~W" << std::endl; } };
class X : public W { public: X() { std::cout << "X" << std::endl; } ~X() { std::cout << "~X" << std::endl; } };
class Y : public X { public: Y() { std::cout << "Y" << std::endl; } ~Y() { std::cout << "~Y" << std::endl; } };
class Z : public Y { public: Z() { std::cout << "Z" << std::endl; } ~Z() { std::cout << "~Z" << std::endl; } };

int main() {
    Z obj;
    return 0;
}
// W X Y Z then ~Z ~Y ~X ~W
```

---

## 17. This Ordering Applies Even When main Never Explicitly Ends the Scope

A local derived object declared anywhere still follows this exact ordering when its enclosing block ends whether that block is the whole of main or a small nested block somewhere inside it. Nothing about being inside a smaller scope changes the base first construction and derived first destruction rule this topic covers.

---

## 18. One Sentence Summary Worth Memorizing

Construction always flows from the top of a hierarchy downward while destruction always flows from the bottom upward no matter how many classes or member objects are involved.

> **A habit worth building early**
>
> Whenever a hierarchy of more than two classes feels confusing writing out the expected construction and destruction order by hand before running the code almost always clears up the confusion faster than staring at the class declarations alone.

---

## 19. Key Takeaways

- A base class's constructor always finishes running completely before a derived class's own constructor body starts.
- A derived class's destructor always runs before its base class's destructor which is the exact reverse of construction order.
- A derived class must explicitly call a base constructor from its member initializer list whenever the base has no usable default constructor.
- A derived class does not automatically inherit its base's constructors unless it explicitly opts in with a using Base::Base; declaration.
- This base first construction and derived first destruction order extends naturally down a multilevel inheritance chain.
- The construction and destruction order is enforced automatically by C++ and cannot be changed by how the constructors or destructors are written.
