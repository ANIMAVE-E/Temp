# Runtime Polymorphism

*C++ › OOP - Polymorphism*

Source: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-runtime-polymorphism

The previous topic showed one Vehicle pointer correctly calling a SportsCar's overridden honk(). **Runtime polymorphism** is that same idea used at scale: a single piece of code written once in terms of a base class working correctly across many different derived types without needing to know which specific one it is dealing with at compile time.

---

## 1. One Loop Many Behaviors

An array or container of base class pointers can hold objects of several different derived types at once. Looping through it and calling a virtual function on each element runs each object's own overridden version automatically. The loop itself never needs an if or switch to check which derived type it is currently looking at.

![A Vehicle pointer array holding a Car a Motorcycle and a Truck where calling honk on each one runs that specific type's own overridden version](images/cpp-runtime-polymorphism/1788862110507-588325001.png)

*The same loop over base class pointers correctly triggers each object's own overridden behavior without checking types.*

```cpp
#include <iostream>
#include <vector>
class Vehicle {
public:
    virtual void honk() { std::cout << "Generic honk" << std::endl; }
    virtual ~Vehicle() {} // covered next topic
};

class Car : public Vehicle {
public:
    void honk() override { std::cout << "Car: beep beep" << std::endl; }
};

class Motorcycle : public Vehicle {
public:
    void honk() override { std::cout << "Motorcycle: vroom honk" << std::endl; }
};

class Truck : public Vehicle {
public:
    void honk() override { std::cout << "Truck: HOOOONK" << std::endl; }
};

int main() {
    std::vector<Vehicle*> fleet;
    fleet.push_back(new Car());
    fleet.push_back(new Motorcycle());
    fleet.push_back(new Truck());

    for (Vehicle* v : fleet) {
        v->honk(); // each call runs that object's own overridden version
    }

    for (Vehicle* v : fleet) delete v;
    return 0;
}
```

---

## 2. Why This Is Genuinely Useful

Without runtime polymorphism the loop above would need an if chain or switch checking each object's real type and calling a different function by name for each case. Adding a fourth vehicle type later would mean going back and editing that if chain. With virtual functions adding Bicycle as a new Vehicle subclass with its own honk() just works inside the exact same unchanged loop the moment it gets added to the fleet.

---

## 3. Object Slicing: The Trap Runtime Polymorphism Avoids

Runtime polymorphism specifically requires going through a base class pointer or reference. A plain Vehicle object variable that happens to be assigned from a Car would just be a Vehicle. This is called object slicing and it silently drops everything Car added which is exactly why fleets of polymorphic objects are built from pointers as shown above.

![A Car object being sliced down to just its Vehicle part when assigned into a plain Vehicle variable versus staying fully intact when assigned into a Vehicle pointer](images/cpp-runtime-polymorphism/1788862111125-973877861.png)

*Object slicing drops everything a derived class added when it gets copied into a plain base typed variable instead of a pointer or reference.*

```cpp
Car myCar;
Vehicle slicedVehicle = myCar; // slicing, only the Vehicle part survives
slicedVehicle.honk(); // always runs Vehicle's honk, Car's part is gone entirely

Vehicle* fullPointer = &myCar; // no slicing, the full Car object stays intact
fullPointer->honk(); // correctly runs Car's honk through dynamic binding
```

---

## 4. References Work Just as Well as Pointers

Runtime polymorphism does not require raw pointers specifically. A function taking a Vehicle& reference parameter gets the exact same dynamic binding behavior as a Vehicle* pointer would since a reference also avoids the slicing that a plain by value Vehicle parameter would cause.

```cpp
void makeItHonk(Vehicle& v) { // reference parameter, no slicing, dynamic binding works
    v.honk();
}

int main() {
    Car myCar;
    makeItHonk(myCar); // correctly runs Car's honk
    return 0;
}
```

---

## 5. A Second Worked Example: Processing Mixed Shapes

Extending the Shape example from the previous topic a processShapes function can accept a whole vector of Shape pointers holding any mix of Circle and Square objects and correctly draw every single one without ever checking which specific type each element actually is.

```cpp
#include <iostream>
#include <vector>
class Shape {
public:
    virtual ~Shape() {}
    virtual void draw() = 0;
};

class Circle : public Shape {
public:
    void draw() override { std::cout << "Drawing a circle" << std::endl; }
};

class Square : public Shape {
public:
    void draw() override { std::cout << "Drawing a square" << std::endl; }
};

void processShapes(std::vector<Shape*>& shapes) {
    for (Shape* s : shapes) {
        s->draw(); // dynamic binding picks the right version every time
    }
}

int main() {
    std::vector<Shape*> shapes;
    shapes.push_back(new Circle());
    shapes.push_back(new Square());
    processShapes(shapes); // Drawing a circle, then Drawing a square
    for (Shape* s : shapes) delete s;
    return 0;
}
```

---

## 6. A Third Worked Example: A Simple Payment Processor

A PaymentMethod hierarchy from the earlier Hierarchical Inheritance topic becomes genuinely useful once combined with runtime polymorphism. A single processPayment function can accept any PaymentMethod pointer and correctly run whichever specific payment logic that object actually implements.

```cpp
class PaymentMethod {
public:
    virtual void process(double amount) { std::cout << "Processing generic payment" << std::endl; }
    virtual ~PaymentMethod() {}
};

class CreditCard : public PaymentMethod {
public:
    void process(double amount) override { std::cout << "Charging credit card: " << amount << std::endl; }
};

class BankTransfer : public PaymentMethod {
public:
    void process(double amount) override { std::cout << "Transferring from bank: " << amount << std::endl; }
};

void checkout(PaymentMethod* method, double amount) {
    method->process(amount); // works correctly no matter which PaymentMethod is passed in
}
```

---

## 7. Common Mistakes with Runtime Polymorphism

- Storing objects by value in a container meant to hold several derived types which causes object slicing the moment each one is inserted.
- Forgetting virtual on the base class function entirely which silently falls back to static binding and breaks the whole pattern.
- Passing an object by value into a function that was meant to preserve its real derived type causing the same slicing problem at the function boundary.
- Forgetting to give the base class a virtual destructor which is covered fully in the very next topic and matters a great deal here.

---

## 8. Runtime Polymorphism and Smart Pointers Previewed

Every fleet example in this topic used raw pointers created with new and cleaned up manually with delete. Module 17 introduces unique_ptr and shared_ptr which handle that cleanup automatically while still preserving every bit of the dynamic binding behavior this topic covers, removing the risk of forgetting a delete call entirely.

---

## 9. A Fourth Worked Example: A Uniform Update Loop for Game Objects

A small game themed example shows why runtime polymorphism earns its place in real software design. A single update loop calling update on every GameObject pointer correctly drives wildly different behavior for a Player object versus an Enemy object without the loop itself needing to change at all.

```cpp
class GameObject {
public:
    virtual void update() { std::cout << "Generic update" << std::endl; }
    virtual ~GameObject() {}
};

class Player : public GameObject {
public:
    void update() override { std::cout << "Reading player input" << std::endl; }
};

class Enemy : public GameObject {
public:
    void update() override { std::cout << "Running enemy AI" << std::endl; }
};

void gameLoop(std::vector<GameObject*>& objects) {
    for (GameObject* obj : objects) {
        obj->update(); // one loop, completely different behavior per object
    }
}
```

---

## 10. Checking a Real Type When It Is Genuinely Needed

> **dynamic_cast as an escape hatch**
>
> Runtime polymorphism is designed specifically to avoid needing to check an object's real type at all but occasionally real code genuinely needs to know. dynamic_cast covered fully in Module 25's Type Casting in Depth topic can safely attempt that check when it is truly unavoidable though reaching for it often signals a design that could benefit from an extra virtual function instead.

---

## 11. A Fifth Worked Example: A Uniform Rendering Pipeline

A UIElement hierarchy shows runtime polymorphism driving an entire rendering pass. A single renderAll function walks a mixed vector of Button and Label pointers calling render on each without ever needing to know which specific element type it is currently drawing.

```cpp
class UIElement {
public:
    virtual void render() { std::cout << "Rendering generic element" << std::endl; }
    virtual ~UIElement() {}
};

class Button : public UIElement {
public:
    void render() override { std::cout << "Rendering button" << std::endl; }
};

class Label : public UIElement {
public:
    void render() override { std::cout << "Rendering label" << std::endl; }
};

void renderAll(std::vector<UIElement*>& elements) {
    for (UIElement* e : elements) e->render();
}
```

---

## 12. Runtime Polymorphism Across Function Boundaries

Dynamic binding keeps working correctly even when a base pointer is passed several functions deep, returned from a function, or stored inside another object entirely. As long as the value stays a pointer or reference to the base type all the way through, the object's real overridden behavior is preserved no matter how far it travels through the program.

---

## 13. Common Real World Examples of This Pattern

- A UI framework calling render or draw on a mixed collection of widgets exactly like the example above.
- A game engine calling update on every active game object regardless of its specific type.
- A plugin system calling execute on every loaded plugin through one shared base interface.

---

## 14. Quick Reference Table for This Topic

| Term | Meaning |
|---|---|
| Runtime polymorphism | One piece of code correctly handling many derived types through a base pointer or reference |
| Object slicing | Losing a derived object's extra data when copied into a plain base typed variable |
| dynamic_cast | A safe way to check an object's real type when genuinely needed |

---

## 15. A Sixth Worked Example: A Simple Plugin Style Loader

A Plugin base class shows the shape a real plugin system takes in practice. A loadedPlugins vector holding several different Plugin subclasses lets a single runAll function execute every plugin correctly without the loader itself ever needing to know what any individual plugin actually does.

```cpp
class Plugin {
public:
    virtual void execute() { std::cout << "Base plugin doing nothing" << std::endl; }
    virtual ~Plugin() {}
};

class SpellCheckPlugin : public Plugin {
public:
    void execute() override { std::cout << "Checking spelling" << std::endl; }
};

class BackupPlugin : public Plugin {
public:
    void execute() override { std::cout << "Backing up files" << std::endl; }
};

void runAll(std::vector<Plugin*>& loadedPlugins) {
    for (Plugin* p : loadedPlugins) p->execute();
}
```

---

## 16. Testing Code That Relies on Runtime Polymorphism

> **A genuinely useful testing benefit**
>
> Code written against a base class pointer such as runAll above can be tested with a small fake Plugin subclass built purely for a test without touching the real SpellCheckPlugin or BackupPlugin at all. This ability to substitute a test friendly derived type is one of the practical reasons runtime polymorphism is favored so heavily in real production codebases.

---

## 17. Common Mistakes Revisited With a Concrete Fix

- Storing Plugin objects by value in a vector instead of Plugin pointers, the fix is always storing pointers or a smart pointer type when several derived types need to coexist.
- Forgetting virtual on Plugin's execute function entirely, the fix is checking the base class declaration first whenever dynamic behavior seems to silently not be working.

---

## 18. One Sentence Summary Worth Memorizing

Runtime polymorphism lets code written once against a base class pointer or reference correctly and automatically handle every derived type that exists now or gets added later.

> **Where this leads next**
>
> The next two topics complete the polymorphism picture. Pure virtual functions and abstract classes formalize the idea of a base class that exists purely to define a contract, and virtual destructors close the one remaining gap in safely deleting a derived object through a base pointer.

Both build directly on the vector of base class pointers pattern this topic just established.

---

## 19. Key Takeaways

- **Runtime polymorphism** lets one piece of code written against a base class correctly handle many different derived types.
- A container of base class pointers can hold several different derived types and a virtual call on each one runs its own overridden version.
- New derived types can be added later without changing the code that loops over the base class pointers.
- Runtime polymorphism requires going through a pointer or reference. Assigning a derived object into a plain base class variable causes object slicing instead.
- A reference parameter avoids slicing just as well as a pointer does.
- Object slicing is the single most common trap that silently breaks runtime polymorphism in real code.
