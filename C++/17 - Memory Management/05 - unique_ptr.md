# unique_ptr

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-unique-ptr

The previous two topics covered two serious bugs raw pointers make easy to write: memory leaks from a forgotten delete and dangling pointers from using memory after it was freed. **unique_ptr** is the modern C++ tool that eliminates both of these mistakes for the most common ownership pattern where exactly one pointer owns exactly one heap object.

---

## 1. What unique_ptr Actually Is

std::unique_ptr is a class template defined in the  header that wraps a raw pointer and takes over responsibility for calling delete on it automatically. When a unique_ptr goes out of scope its destructor runs delete on the object it owns exactly the same way any ordinary stack object's destructor runs automatically.

![A unique_ptr owning one Car on the heap and automatically running delete through its own destructor once it goes out of scope](images/cpp-unique-ptr/1788934737472-344522510.png)

*unique_ptr ties an object's lifetime to the pointer itself so delete happens automatically instead of manually.*

```cpp
#include <memory>

void useCar() {
    std::unique_ptr<Car> carPtr(new Car()); // owns this Car
    carPtr->speed = 60;
} // carPtr's destructor runs here, automatically deleting the Car, no leak possible
```

---

## 2. The Preferred Way to Create One: make_unique

std::make_unique introduced in C++14 is the preferred way to create a unique_ptr rather than writing new directly. It is slightly safer in certain exception scenarios and it avoids writing the word new at all which is a useful signal that manual memory management is being avoided entirely.

```cpp
auto carPtr = std::make_unique<Car>(); // preferred over unique_ptr<Car>(new Car())
carPtr->speed = 60;
// no delete needed anywhere, ever
```

---

## 3. Accessing the Owned Object

A unique_ptr overloads both the arrow operator and the dereference operator so it can be used almost exactly like a raw pointer for reaching the object it owns even though underneath it is a full class handling the cleanup automatically.

```cpp
auto carPtr = std::make_unique<Car>();
carPtr->speed = 60;       // arrow operator, just like a raw pointer
(*carPtr).speed = 70;     // dereference operator also works
std::cout << carPtr->speed << std::endl;
```

---

## 4. unique_ptr Cannot Be Copied

This is the single most important rule about unique_ptr and it is enforced by the compiler. A unique_ptr's copy constructor and copy assignment operator are both deleted so attempting to copy one fails to compile entirely. This is exactly what guarantees exactly one unique_ptr ever owns a given object at a time and it prevents the double delete and dangling pointer scenarios the previous topics warned about.

```cpp
auto carPtr1 = std::make_unique<Car>();
// auto carPtr2 = carPtr1; // error, unique_ptr cannot be copied
```

---

## 5. unique_ptr Can Be Moved

Ownership can be transferred from one unique_ptr to another using std::move which is covered fully once Module 23 reaches Move Semantics. After a move the original unique_ptr becomes empty and no longer owns anything while the new one takes over ownership completely.

```cpp
auto carPtr1 = std::make_unique<Car>();
auto carPtr2 = std::move(carPtr1); // ownership transferred to carPtr2

// carPtr1 is now empty, carPtr1->speed would be undefined behavior
carPtr2->speed = 60; // fine, carPtr2 now owns the Car
```

---

## 6. Passing a unique_ptr to a Function

A function that only needs to use the object temporarily without taking ownership should accept a raw pointer or reference obtained through get() or a dereference rather than the unique_ptr itself. A function that needs to actually take over ownership should accept the unique_ptr by value which forces the caller to explicitly std::move it in.

```cpp
#include <algorithm>
#include <utility>
#include <iostream>
#include <string>
#include <memory>
class Car {
public:
    std::string brand;
    int speed;
};

void useCarWithoutOwning(Car* car) { car->speed = 60; } // borrows, does not own

void takeOwnership(std::unique_ptr<Car> car) { car->speed = 60; } // now owns it

int main() {
    auto carPtr = std::make_unique<Car>();
    useCarWithoutOwning(carPtr.get()); // get() returns the raw pointer without giving up ownership
    takeOwnership(std::move(carPtr));  // explicit move required, ownership transferred
    return 0;
}
```

---

## 7. unique_ptr and Arrays

unique_ptr also supports owning a dynamically allocated array using the unique_ptr form which correctly calls delete[] instead of plain delete when it goes out of scope. In practice std::vector covered in Module 19 is almost always preferred over a unique_ptr array for this purpose but the array form exists and is worth recognizing.

```cpp
std::unique_ptr<int[]> numbers(new int[10]); // array form
numbers[0] = 1; // supports array indexing
// automatically calls delete[] when it goes out of scope
```

---

## 8. A Second Worked Example: A Resource Manager

A FileManager class holding a unique_ptr to a File resource shows the exact ownership relationship unique_ptr is designed for: FileManager exclusively owns its File and nothing else in the program should or even can share that ownership.

```cpp
#include <iostream>
#include <string>
#include <algorithm>
#include <memory>
class File {
public:
    File(std::string name) { std::cout << "Opening " << name << std::endl; }
    ~File() { std::cout << "Closing file" << std::endl; }
};

class FileManager {
public:
    FileManager(std::string filename) : file(std::make_unique<File>(filename)) {}

private:
    std::unique_ptr<File> file; // FileManager exclusively owns this File
};

int main() {
    FileManager manager("data.txt");
    return 0;
} // File automatically closed when manager goes out of scope
```

---

## 9. A Third Worked Example: Factory Functions Returning unique_ptr

A factory function returning a unique_ptr is a common and idiomatic pattern in modern C++ since it makes ownership transfer completely explicit in the function's own signature unlike a raw pointer return which leaves the caller guessing whether they are now responsible for deleting it.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <memory>
class Car {
public:
    std::string brand;
    int speed;
};

std::unique_ptr<Car> createSportsCar() {
    auto car = std::make_unique<Car>();
    car->speed = 0;
    return car; // ownership moves out to the caller automatically
}

int main() {
    auto myCar = createSportsCar(); // clearly takes ownership, no ambiguity at all
    return 0;
}
```

---

## 10. Common Mistakes with unique_ptr

- Trying to copy a unique_ptr directly instead of using std::move to transfer ownership.
- Calling get() and then later using that raw pointer after the owning unique_ptr has already gone out of scope.
- Using unique_ptr for an array when std::vector would be the more idiomatic and safer everyday choice.
- Writing unique_ptr(new Car()) out of habit instead of the preferred make_unique().

---

## 11. A Fourth Worked Example: unique_ptr Inside a Container

A vector of unique_ptr shows a collection of dynamically allocated objects that all still get cleaned up automatically. Since unique_ptr cannot be copied the vector must be filled using push_back with std::move or emplace_back constructing the pointer in place.

```cpp
std::vector<std::unique_ptr<Car>> fleet;
fleet.push_back(std::make_unique<Car>());
fleet.push_back(std::make_unique<Car>());

for (auto& car : fleet) {
    car->speed = 60;
}
// every Car in fleet is automatically deleted when fleet itself goes out of scope
```

---

## 12. unique_ptr as the Default Choice

> **A widely shared piece of modern C++ guidance**
>
> Most modern C++ style guides recommend reaching for unique_ptr as the default smart pointer for any single owner heap allocation and only reaching for shared_ptr once genuine shared ownership is actually needed. Following this default keeps a codebase both safer and faster than defaulting to shared_ptr everywhere.

---

## 13. One Sentence Summary Worth Memorizing

unique_ptr ties a heap object's lifetime to exactly one variable and guarantees that object gets cleaned up automatically no matter how the surrounding code exits.

---

## 14. unique_ptr and Polymorphism

A unique_ptr can hold a heap allocated Derived object exactly the way a raw Base pointer could in Module 15's runtime polymorphism examples. Calling a virtual function through it dispatches correctly and the derived object still gets fully destroyed exactly once its virtual destructor is in place.

```cpp
class Shape { public: virtual void draw() {} virtual ~Shape() {} };
class Circle : public Shape { public: void draw() override { std::cout << "Circle" << std::endl; } };

std::unique_ptr<Shape> shape = std::make_unique<Circle>();
shape->draw(); // Circle, dynamic binding still works
```

---

## 15. Releasing Ownership Manually

release() gives up ownership of the managed object and returns the raw pointer without deleting anything, leaving the unique_ptr empty afterward. This is rarely needed in ordinary code but occasionally necessary when handing an object off to older code that still expects a plain raw pointer.

```cpp
auto carPtr = std::make_unique<Car>();
Car* raw = carPtr.release(); // carPtr no longer owns anything
// raw must now be deleted manually by whoever received it
delete raw;
```

---

## 16. Resetting a unique_ptr

reset() deletes the currently owned object immediately and optionally starts owning a new one instead. This is the explicit way to free a unique_ptr's object before it would naturally go out of scope on its own.

```cpp
auto carPtr = std::make_unique<Car>();
carPtr.reset(); // deletes the current Car immediately, carPtr is now empty
carPtr.reset(new Car()); // deletes nothing since it was empty, now owns a new Car
```

---

## 17. Common Mistakes Revisited With Concrete Fixes

- Calling release() and forgetting the caller is now fully responsible for deleting the returned raw pointer.
- Reaching for shared_ptr out of uncertainty when the ownership was always genuinely exclusive to one owner.

That one habit of asking whether ownership is genuinely exclusive settles the choice correctly almost every time.

---

## 18. Key Takeaways

- **unique_ptr** owns exactly one heap object and automatically deletes it when the unique_ptr itself goes out of scope.
- std::make_unique is the preferred way to create one rather than writing new directly.
- A unique_ptr cannot be copied which guarantees exactly one owner exists for a given object at any time.
- Ownership can be transferred between unique_ptr variables using std::move.
- get() returns the raw underlying pointer for temporary use without transferring ownership away from the unique_ptr.
- A factory function returning a unique_ptr makes ownership transfer explicit right in its own signature.
