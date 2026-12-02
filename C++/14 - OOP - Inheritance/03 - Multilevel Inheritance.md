# Multilevel Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-multilevel-inheritance

Inheritance is not limited to a single link between exactly two classes. A class derived from a base can itself act as the base for a further class forming a chain. This chain of more than two levels is called **multilevel inheritance** and each level in the chain both inherits from the one above it and passes everything down to the one below it.

---

## 1. Building a Three Level Chain

Vehicle can act as the base for Car which itself acts as the base for SportsCar. SportsCar ends up with every public and protected member from both Car and Vehicle plus whatever new members SportsCar declares itself. Nothing needs to be repeated at any level since each class only adds what is genuinely new at that level.

![Vehicle feeding into Car which itself feeds into SportsCar forming a three level inheritance chain](images/cpp-multilevel-inheritance/1788861354499-402357852.png)

*Each level of a multilevel chain builds on everything the level above it already has.*

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    std::string brand;
    void honk() { std::cout << "Beep" << std::endl; }
};

class Car : public Vehicle { // level two
public:
    int numDoors = 4;
};

class SportsCar : public Car { // level three, inherits Car which already inherits Vehicle
public:
    int topSpeedKmh = 300;
};

int main() {
    SportsCar mySportsCar;
    mySportsCar.brand = "Ferrari";  // from Vehicle, two levels up
    mySportsCar.numDoors = 2;       // from Car, one level up
    mySportsCar.topSpeedKmh = 340;  // SportsCar's own member
    mySportsCar.honk();             // from Vehicle, two levels up
    return 0;
}
```

---

## 2. The Chain Can Extend Further Than Three Levels

Nothing in C++ caps how many levels a multilevel chain can have. A fourth class RaceCar could inherit from SportsCar extending the exact same chain one level further picking up everything from Vehicle Car and SportsCar all at once. In practice chains rarely grow past three or four levels before becoming hard to reason about but the language itself places no hard limit.

![A four level chain from Vehicle to Car to SportsCar to RaceCar each level building on everything above it](images/cpp-multilevel-inheritance/1788861355321-539307798.png)

*A multilevel chain can extend past three levels though very long chains get harder to reason about in practice.*

```cpp
class RaceCar : public SportsCar { // level four
public:
    bool hasRollCage = true;
};

int main() {
    RaceCar racer;
    racer.brand = "Ferrari";     // from Vehicle, three levels up
    racer.numDoors = 2;          // from Car, two levels up
    racer.topSpeedKmh = 350;     // from SportsCar, one level up
    racer.hasRollCage = true;    // RaceCar's own member
    return 0;
}
```

---

## 3. Sizeof Grows With Every Level

Exactly as single inheritance showed a derived object physically containing its base class's members a multilevel chain compounds this the same way at every level. sizeof(RaceCar) reflects Vehicle's members plus Car's added members plus SportsCar's added members plus RaceCar's own added members all stacked together in one object.

| Class | What it adds to the size |
|---|---|
| Vehicle | brand and any other Vehicle members |
| Car | numDoors |
| SportsCar | topSpeedKmh |
| RaceCar | hasRollCage |

---

## 4. Reaching a Function From Two Levels Up

The scope resolution technique Single Inheritance introduced for calling a base version explicitly still works across a multilevel chain. SportsCar could call Vehicle::honk() directly even though Vehicle is two levels above it rather than the immediate base directly above SportsCar in the chain.

```cpp
class SportsCar : public Car {
public:
    void loudHonk() {
        Vehicle::honk(); // reaches two levels up the chain directly
        std::cout << "VROOM" << std::endl;
    }
};
```

---

## 5. Multilevel Is Not the Same as Multiple

Multilevel inheritance forms a straight chain: Vehicle to Car to SportsCar with each class having exactly one direct base. Multiple inheritance from the previous topic instead has one class with two or more direct bases at the same level such as HybridCar inheriting from both Engine and Battery at once. The two ideas can also combine in a single design but they solve different problems and it is worth keeping the terms straight.

| Pattern | Shape | Example from this module |
|---|---|---|
| Multilevel inheritance | A straight chain of levels | Vehicle to Car to SportsCar |
| Multiple inheritance | One class two or more direct bases | HybridCar from Engine and Battery |

---

## 6. A Second Worked Example: Employee to Manager to Director

A workplace hierarchy models multilevel inheritance naturally. Employee holds a name and salary. Manager adds a team size on top. Director adds a budget authority on top of everything Manager already provides which itself already includes everything Employee provides.

```cpp
#include <string>
class Employee {
public:
    std::string name;
    double salary = 0;
};

class Manager : public Employee {
public:
    int teamSize = 0;
};

class Director : public Manager {
public:
    double budgetAuthority = 0;
};

int main() {
    Director dir;
    dir.name = "Alex";              // from Employee
    dir.salary = 150000;            // from Employee
    dir.teamSize = 20;              // from Manager
    dir.budgetAuthority = 500000;   // Director's own
    return 0;
}
```

---

## 7. A Third Worked Example: LivingThing to Animal to Dog

A biology themed chain shows the same idea reaching three levels in a different domain. LivingThing holds whether something is alive. Animal adds movement behavior. Dog adds its own fetch behavior on top of everything Animal and LivingThing already provide together.

```cpp
#include <iostream>
class LivingThing {
public:
    bool isAlive = true;
};

class Animal : public LivingThing {
public:
    void move() { std::cout << "Moving" << std::endl; }
};

class Dog : public Animal {
public:
    void fetch() { std::cout << "Fetching" << std::endl; }
};

int main() {
    Dog rex;
    std::cout << rex.isAlive << std::endl; // from LivingThing
    rex.move();  // from Animal
    rex.fetch(); // Dog's own
    return 0;
}
```

---

## 8. Why Very Long Chains Become Hard to Work With

> **A practical design limit worth respecting**
>
> A chain five or six levels deep technically compiles fine but becomes genuinely hard for a reader to trace since understanding one class at the bottom means mentally tracking every level above it. Real codebases tend to keep inheritance chains shallow often just two or three levels and reach for composition once a design starts wanting to go deeper than that.

---

## 9. Common Mistakes with Multilevel Inheritance

- Building a chain so deep that understanding the bottom class requires tracing through four or five levels above it.
- Confusing multilevel inheritance with multiple inheritance which solve different design problems entirely.
- Forgetting that a member two or three levels up the chain is still reachable directly without needing to go through every intermediate level explicitly.
- Assuming sizeof stays constant as a chain grows deeper when it actually grows with every level that adds new members.

---

## 10. Constructor Order Across a Multilevel Chain

Constructing a RaceCar runs every level's constructor starting from the very top of the chain and working down. Vehicle's constructor finishes first then Car's then SportsCar's and finally RaceCar's own constructor body runs last. This is a direct extension of the base first rule Module 14's Constructor and Destructor Order in Inheritance topic covers for a simple two class relationship.

```cpp
#include <iostream>
class Vehicle { public: Vehicle() { std::cout << "Vehicle" << std::endl; } };
class Car : public Vehicle { public: Car() { std::cout << "Car" << std::endl; } };
class SportsCar : public Car { public: SportsCar() { std::cout << "SportsCar" << std::endl; } };

int main() {
    SportsCar s;
    return 0;
}
// Output: Vehicle, Car, SportsCar, exactly top to bottom
```

---

## 11. Destructor Order Reverses the Same Chain

Destruction of that same SportsCar object runs its own destructor first followed by Car's then Vehicle's last exactly reversing construction order across every level of the chain not just between two adjacent ones.

---

## 12. A Fourth Worked Example: A Three Level Employee Chain With Its Own Function at Each Level

A slightly richer version of the Employee chain example shows every level contributing its own function rather than just its own data letting a Director object call describeRole functions inherited from two different ancestor levels at once.

```cpp
#include <iostream>
class Employee {
public:
    void describeRole() { std::cout << "Works at the company" << std::endl; }
};

class Manager : public Employee {
public:
    void describeManagement() { std::cout << "Manages a team" << std::endl; }
};

class Director : public Manager {
public:
    void describeStrategy() { std::cout << "Sets department strategy" << std::endl; }
};

int main() {
    Director dir;
    dir.describeRole();       // from Employee
    dir.describeManagement(); // from Manager
    dir.describeStrategy();   // Director's own
    return 0;
}
```

---

## 13. Multilevel Inheritance and the this Pointer

Inside any function anywhere along the chain this still behaves exactly as Module 13's this Pointer topic described. Inside a function that RaceCar inherited from Vehicle this still points at the actual RaceCar object that made the call. It never points at some intermediate Vehicle shaped piece since there is really only one object in memory containing every level's part together.

---

## 14. Recognizing a Multilevel Design Versus a Flat One

| Question to ask | If yes it suggests |
|---|---|
| Does each new class specialize the one directly above it further | Multilevel inheritance fits naturally |
| Do the new classes instead just add unrelated capabilities | Multiple or hierarchical inheritance likely fits better |

---

## 15. A Fifth Worked Example: A Four Level UI Component Chain

A user interface themed chain shows multilevel inheritance the way many real frameworks actually build their component hierarchies. Widget provides basic positioning. Control adds enabled state on top. Button adds click handling on top of that. IconButton finally adds an icon on top of everything Button already provides.

```cpp
#include <string>
class Widget { public: int x = 0, y = 0; };
class Control : public Widget { public: bool enabled = true; };
class Button : public Control { public: std::string label; };
class IconButton : public Button { public: std::string iconPath; };

int main() {
    IconButton btn;
    btn.x = 10;                 // from Widget
    btn.enabled = true;         // from Control
    btn.label = "Save";         // from Button
    btn.iconPath = "save.png";  // IconButton's own
    return 0;
}
```

---

## 16. Testing a Chain One Level at a Time

A genuinely useful habit when building a new multilevel chain is compiling and testing each level on its own before adding the next one on top. Confirming Car works correctly on top of Vehicle before writing SportsCar on top of Car makes it far easier to isolate which level introduced a bug if something eventually breaks.

---

## 17. A Fifth Worked Example: A Four Level UI Component Chain

A user interface themed chain shows multilevel inheritance the way many real frameworks actually build their component hierarchies. Widget provides basic positioning. Control adds enabled state on top. Button adds click handling on top of that. IconButton finally adds an icon on top of everything Button already provides.

```cpp
#include <string>
class Widget { public: int x = 0; int y = 0; };
class Control : public Widget { public: bool enabled = true; };
class Button : public Control { public: std::string label; };
class IconButton : public Button { public: std::string iconPath; };

int main() {
    IconButton btn;
    btn.x = 10;                 // from Widget
    btn.enabled = true;         // from Control
    btn.label = "Save";         // from Button
    btn.iconPath = "save.png";  // IconButton's own
    return 0;
}
```

---

## 18. Testing a Chain One Level at a Time

A genuinely useful habit when building a new multilevel chain is compiling and testing each level on its own before adding the next one on top. Confirming Car works correctly on top of Vehicle before writing SportsCar on top of Car makes it far easier to isolate which level introduced a bug if something eventually breaks.

---

## 19. Key Takeaways

- **Multilevel inheritance** is a chain where a derived class itself becomes the base class for a further derived class.
- A class at the bottom of the chain inherits every public and protected member from every level above it.
- The chain can extend past three levels though very deep chains become harder to reason about in practice.
- sizeof a class at the bottom of a chain reflects every level's added members stacked together.
- The scope resolution operator can reach a function from any level up the chain not just the immediate base.
- Multilevel inheritance is a straight chain while multiple inheritance is one class with several direct bases at the same level.
