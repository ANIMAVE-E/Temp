# Virtual Destructors

*C++ › OOP - Polymorphism*

Source: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-virtual-destructors

The Runtime Polymorphism topic quietly slipped virtual ~Vehicle() into its example without explaining it yet. Deleting a derived object through a base class pointer without a virtual destructor is one of the more dangerous traps in everyday C++ and this topic explains exactly why that single word matters so much.

---

## 1. The Problem: Deleting Through a Base Pointer

Ordinary member function calls are not the only thing affected by whether a function is virtual. A destructor follows the exact same rule. Calling delete on a Vehicle pointer that actually points at a SportsCar will only run Vehicle's destructor if Vehicle's destructor is not virtual leaving SportsCar's own destructor never called at all.

```cpp
#include <iostream>
class Vehicle {
public:
    ~Vehicle() { std::cout << "Vehicle destroyed" << std::endl; } // not virtual
};

class SportsCar : public Vehicle {
public:
    ~SportsCar() { std::cout << "SportsCar destroyed" << std::endl; delete[] tireData; }
    int* tireData = new int[4];
};

int main() {
    Vehicle* ptr = new SportsCar();
    delete ptr; // only prints "Vehicle destroyed", SportsCar's destructor never runs
    return 0;   // tireData just leaked, it was never freed
}
```

![Deleting through a Vehicle pointer with a virtual destructor correctly running both destructors versus a non virtual destructor only running the Vehicle part and leaking the SportsCar part](images/cpp-virtual-destructors/1788862362353-205011342.png)

*A non virtual base destructor silently skips the derived class's own cleanup when deleted through a base pointer.*

---

## 2. The Fix: Mark the Base Destructor virtual

Marking Vehicle's destructor virtual fixes the problem completely. delete through a base pointer then correctly runs the derived class's destructor first followed by the base class's destructor exactly matching the normal construction and destruction order covered back in Module 14.

```cpp
#include <iostream>
class Vehicle {
public:
    virtual ~Vehicle() { std::cout << "Vehicle destroyed" << std::endl; } // now virtual
};

class SportsCar : public Vehicle {
public:
    ~SportsCar() { std::cout << "SportsCar destroyed" << std::endl; delete[] tireData; }
    int* tireData = new int[4];
};

int main() {
    Vehicle* ptr = new SportsCar();
    delete ptr; // correctly prints "SportsCar destroyed" then "Vehicle destroyed"
    return 0;   // tireData is properly freed this time
}
```

---

## 3. This Is Undefined Behavior Not Just a Missed Print Statement

> **A more serious problem than the example output suggests**
>
> The examples above only print a message so the missing SportsCar destructor call is easy to see. The C++ standard actually classifies deleting a derived object through a base pointer with a non virtual destructor as undefined behavior which means a real program could do anything at all in that situation. It is not limited to just skipping a print statement. It can include crashing or corrupting memory in ways that are extremely hard to trace back to the real cause.

---

## 4. A Simple Rule of Thumb Worth Memorizing

Any class that has even one virtual function or that is ever going to be used as a base class deleted through a base pointer should give its destructor virtual too. Following this one rule consistently avoids the entire category of bug this topic covers.

---

## 5. Abstract Classes Especially Need a Virtual Destructor

Since the previous topic's abstract classes are specifically designed to be used through base class pointers this rule applies to them with extra force. Every interface style abstract class such as Serializable from the previous topic should declare a virtual destructor even if that destructor's body stays completely empty.

```cpp
class Serializable {
public:
    virtual std::string toJson() const = 0;
    virtual ~Serializable() {} // empty body is fine, being virtual is what matters
};
```

---

## 6. A Pure Virtual Destructor Is Also Possible

A destructor can technically be declared pure virtual with = 0 the same way an ordinary function can which forces every direct derived class to still be considered abstract at that level. Unusually a pure virtual destructor still requires a function body to be provided outside the class since destruction always has to actually happen for every base part of an object. This is a rare and advanced technique mentioned here mainly so the syntax is recognizable if it comes up.

```cpp
class AbstractBase {
public:
    virtual ~AbstractBase() = 0; // pure virtual destructor, unusual but legal
};

AbstractBase::~AbstractBase() {} // still needs a body defined outside the class
```

---

## 7. A Second Worked Example: Fixing a Leaky Resource Hierarchy

A ResourceHandle hierarchy shows the fix applied to a genuinely resource owning class rather than just a printing example. Without a virtual destructor a FileHandle's actual file cleanup logic would silently never run when deleted through a ResourceHandle pointer.

```cpp
#include <iostream>
class ResourceHandle {
public:
    virtual ~ResourceHandle() {} // virtual, correctly enables full cleanup
};

class FileHandle : public ResourceHandle {
public:
    ~FileHandle() { std::cout << "Closing file" << std::endl; }
};

void releaseResource(ResourceHandle* handle) {
    delete handle; // safely triggers FileHandle's destructor too, thanks to virtual
}

int main() {
    releaseResource(new FileHandle());
    return 0;
}
```

---

## 8. When a Virtual Destructor Is Not Needed

A class that is never used polymorphically through a base pointer at all and is never meant to be inherited from does not strictly need a virtual destructor. Adding one anyway costs a small amount of memory per object for the vtable pointer covered in the Virtual Functions topic. In practice though any class with even one other virtual function should simply make its destructor virtual too as a consistent habit rather than trying to judge each case individually.

---

## 9. Common Mistakes with Virtual Destructors

- Writing a base class meant for inheritance without a virtual destructor and only discovering the leak much later.
- Assuming the missing destructor call is just a minor cosmetic issue rather than genuine undefined behavior.
- Forgetting a virtual destructor specifically on an abstract interface style class where it matters the most.
- Adding virtual to a destructor but forgetting the base class actually needs one at all if it is never used polymorphically.

---

## 10. A Third Worked Example: A Smart Pointer Friendly Base Class

Even once Module 17 introduces smart pointers that automate the delete call itself, a missing virtual destructor still causes the exact same partial destruction problem since the smart pointer still ultimately calls delete on a base pointer underneath. The fix stays exactly the same regardless of whether delete is written by hand or triggered automatically.

```cpp
class Shape {
public:
    virtual void draw() {}
    virtual ~Shape() {} // still required even with smart pointers later
};
```

---

## 11. Checking Whether a Destructor Is Virtual

A quick way to audit an existing class hierarchy is checking whether the base class destructor at the very top has the virtual keyword whenever that base is ever used through a pointer anywhere in the codebase. If it is missing there, every single derived class beneath it inherits the exact same risk this topic covers.

---

## 12. Quick Reference Table for This Topic

| Situation | Is a virtual destructor needed |
|---|---|
| Class is ever deleted through a base pointer | Yes always |
| Class has any other virtual function | Yes as a consistent habit |
| Class is never inherited from and never used polymorphically | No but rarely worth the risk of guessing wrong |

---

## 13. A Fourth Worked Example: Comparing Two Hierarchies Side by Side

Placing a broken hierarchy and a fixed hierarchy next to each other makes the fix impossible to miss. Both classes look nearly identical, the only difference is a single keyword, yet the behavior when deleting through a base pointer is completely different between them.

```cpp
#include <iostream>
class BrokenBase { public: ~BrokenBase() { std::cout << "BrokenBase destroyed" << std::endl; } };
class BrokenDerived : public BrokenBase { public: ~BrokenDerived() { std::cout << "BrokenDerived destroyed" << std::endl; } };

class FixedBase { public: virtual ~FixedBase() { std::cout << "FixedBase destroyed" << std::endl; } };
class FixedDerived : public FixedBase { public: ~FixedDerived() { std::cout << "FixedDerived destroyed" << std::endl; } };

int main() {
    BrokenBase* b = new BrokenDerived();
    delete b; // only BrokenBase destroyed prints, the bug

    FixedBase* f = new FixedDerived();
    delete f; // FixedDerived destroyed then FixedBase destroyed, correct
    return 0;
}
```

---

## 14. Static Analysis Tools Can Catch This Automatically

> **A real safety net worth knowing about**
>
> Many compilers and static analysis tools can warn when a class with virtual functions has a non virtual destructor since this pattern is common enough to deserve automated detection. Turning on these warnings and treating them seriously is one of the most effective ways to catch this specific bug before it ever reaches production.

---

## 15. This Topic Closes Out Module 15's Core Polymorphism Story

Between virtual functions, runtime polymorphism, pure virtual functions and this topic on virtual destructors, every piece needed to build and safely use a polymorphic class hierarchy in C++ is now in place. Module 16 shifts focus to encapsulation and friend functions which round out the object oriented programming foundation this course has been building since Module 13.

---

## 16. Common Mistakes Revisited With Concrete Fixes

- Copying BrokenBase's shape into a brand new base class later in the same project, the fix is always starting new polymorphic base classes with a virtual destructor from the very first line.
- Assuming a warning about a non virtual destructor is optional to fix, the fix is treating it as seriously as any other compiler error since the underlying bug is genuinely undefined behavior.

---

## 17. One Sentence Summary Worth Memorizing

Any base class ever deleted through a pointer to itself needs a virtual destructor or the derived part of that object never gets cleaned up correctly.

---

## 18. Virtual Destructors and the Rest of This Course

Module 17's discussion of smart pointers and Module 19's standard library containers both assume the classes they manage follow this rule correctly. Getting comfortable with virtual destructors now pays off directly once those topics start building polymorphic designs on top of this exact foundation.

---

## 19. A Final Sanity Check Before Moving On

Before writing any class meant to be inherited from it is worth asking one question. Will an object of a derived class ever be deleted through a pointer to this base class. If the honest answer is yes or even maybe the destructor should be virtual.

Answering it honestly every time a new base class is written is the single most reliable defense against the bug this topic covers.

---

## 20. Key Takeaways

- Deleting a derived object through a non virtual base class pointer skips the derived class's own destructor entirely and is undefined behavior.
- A skipped derived destructor means any resource that destructor was responsible for freeing leaks silently.
- Marking a base class destructor **virtual** makes delete through a base pointer correctly run the full derived then base destructor chain.
- Any class meant to be used polymorphically through base class pointers should give its destructor virtual. This matters especially for abstract interface style classes.
- A pure virtual destructor is legal but unusual and still needs a body defined outside the class.
- A class never used polymorphically through a base pointer does not strictly need a virtual destructor but adding one as a habit avoids ever forgetting when it does matter.
