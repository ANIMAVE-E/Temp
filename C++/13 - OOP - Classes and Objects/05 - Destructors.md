# Destructors

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-destructors

A constructor handles an object's setup. A **destructor** is its mirror image. It is a special member function that runs automatically right before an object's memory goes away and it is the proper place to release anything that object was holding onto such as a dynamically allocated resource.

---

## 1. What a Destructor Looks Like

A destructor shares its class's name exactly like a constructor but it is prefixed with a tilde and it never takes any parameters at all. A class can only ever have exactly one destructor. Unlike constructors destructors are never overloaded because C++ needs to know unambiguously which single function to call when an object is destroyed.

![A Car object's lifetime from construction through use to going out of scope where the destructor runs automatically](images/cpp-destructors/1788854787772-137057668.png)

*A destructor runs automatically once at the end of an object's lifetime with no way to call it more than once for the same object.*

```cpp
#include <iostream>
#include <string>
class Car {
public:
    Car() { std::cout << "Car created" << std::endl; }

    ~Car() { std::cout << "Car destroyed" << std::endl; } // destructor

    std::string brand;
};

int main() {
    Car car1; // "Car created" prints here
    std::cout << "Using car1" << std::endl;
    return 0;
} // "Car destroyed" prints here automatically as car1 goes out of scope
```

---

## 2. When a Destructor Actually Runs for a Local Object

For an object declared as a normal local variable the destructor runs the moment that object goes out of scope which usually means the closing brace of the block it was declared in. This applies to any block not just a whole function. An object declared inside an if block or a loop body gets destroyed at that inner block's closing brace even if the surrounding function keeps running afterward.

![A temporary Car object created inside an inner block and destroyed right at that inner block's closing brace while the outer scope keeps running](images/cpp-destructors/1788854788419-665006013.png)

*A local object's destructor runs at the end of whichever specific block it was declared in not necessarily at the end of the whole function.*

```cpp
#include <iostream>
class Car {
public:
    ~Car() { std::cout << "Car destroyed" << std::endl; }
};

int main() {
    std::cout << "Start" << std::endl;
    {
        Car temp; // created here
        std::cout << "Inside inner block" << std::endl;
    } // temp destroyed right here, not at the end of main
    std::cout << "End" << std::endl;
    return 0;
}
// Output order: Start, Inside inner block, Car destroyed, End
```

---

## 3. When a Destructor Runs for a Heap Object

For an object created with new on the heap covered fully in Module 17 the destructor only runs when delete is explicitly called on it and forgetting that delete call is exactly what causes a memory leak. Nothing about scope or a closing brace triggers it automatically the way it does for a local stack object.

| Where the object lives | When its destructor runs |
|---|---|
| Local variable on the stack | Automatically at the end of its enclosing scope |
| Created with new on the heap | Only when delete is called on it explicitly |

---

## 4. Destructors Run in Reverse Order for Multiple Local Objects

When several local objects are declared one after another in the same scope their destructors run in the exact opposite order from how they were constructed. The last object created is the first one destroyed. This mirrors how a stack data structure works which is a fitting coincidence given these objects live on the call stack.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    Car(std::string n) : name(n) { std::cout << name << " created" << std::endl; }
    ~Car() { std::cout << name << " destroyed" << std::endl; }
    std::string name;
};

int main() {
    Car first("first");
    Car second("second");
    Car third("third");
    return 0;
}
// Construction order: first second third
// Destruction order: third second first, exactly reversed
```

---

## 5. Why Destructors Matter

A class that opens a file allocates memory manually or acquires any other limited resource needs a destructor to release that resource reliably. Without one that resource stays held even after the object is gone which is exactly the kind of leak Module 17 covers in depth. The compiler does generate a free empty destructor automatically for a class that defines none just like it does for constructors but that free version does nothing beyond destroying the object's own members.

> **A preview of RAII**
>
> Tying a resource's release to a destructor so it happens automatically and reliably is the foundation of a pattern called RAII covered properly in Module 21. Everything needed to understand it starts right here with how a destructor's timing works.

---

## 6. A Second Worked Example: A File Handle Wrapper

A small FileHandle class shows the pattern concretely without needing real file operations yet. Its constructor simulates opening a resource and its destructor simulates closing it automatically making it impossible to forget the closing step the way manual open and close calls scattered through code could easily allow.

```cpp
#include <iostream>
#include <string>
class FileHandle {
public:
    FileHandle(std::string filename) : name(filename) {
        std::cout << "Opening " << name << std::endl;
    }
    ~FileHandle() {
        std::cout << "Closing " << name << std::endl; // guaranteed to run
    }
    std::string name;
};

void processFile() {
    FileHandle file("data.txt"); // opened here
    std::cout << "Working with the file" << std::endl;
} // closed automatically here, even without an explicit close call anywhere

int main() {
    processFile();
    return 0;
}
```

---

## 7. A Third Worked Example: Counting Active Objects With a Destructor

Combining a destructor with the static member idea previewed in Module 13's first topic lets a class track exactly how many of its objects currently exist at any given moment by decrementing a shared counter every time one gets destroyed.

```cpp
#include <iostream>
class Session {
public:
    Session() { activeCount++; }
    ~Session() { activeCount--; }

    static int activeCount;
};

int Session::activeCount = 0;

int main() {
    Session s1;
    {
        Session s2;
        std::cout << Session::activeCount << std::endl; // 2
    } // s2 destroyed here
    std::cout << Session::activeCount << std::endl; // 1
    return 0;
}
```

---

## 8. Common Mistakes with Destructors

- Forgetting that a destructor for a heap object only runs when delete is explicitly called rather than automatically the way a stack object's does.
- Assuming destruction order for several local objects matches construction order when it is actually always the exact reverse.
- Writing a class that acquires a resource in its constructor but forgets to release that same resource in its destructor.
- Trying to overload a destructor with a parameter when a class can only ever have exactly one destructor with no parameters at all.

---

## 9. A Destructor Should Never Throw an Exception

> **A strict rule worth knowing before Module 21 explains why in full**
>
> Letting an exception escape a destructor is considered a serious bug in C++ and can even terminate the entire program outright in certain situations. Module 21's Exception Handling topics explain the full reasoning but the short version is that a destructor might already be running as part of cleaning up after a different exception and having two exceptions in flight at once leaves the language with no sensible way to proceed.

---

## 10. Destructors and Arrays of Objects

An array of objects such as the fleet array from the Classes and Objects topic gets every one of its elements destroyed automatically when the array itself goes out of scope. The destruction order for an array runs in reverse index order meaning the last element is destroyed first exactly mirroring the reverse order already covered for separately declared local objects.

```cpp
#include <iostream>
class Car {
public:
    Car(int id) : carId(id) {}
    ~Car() { std::cout << "Destroying car " << carId << std::endl; }
    int carId;
};

int main() {
    Car fleet[3] = { Car(0), Car(1), Car(2) };
    return 0;
}
// Destruction order: Destroying car 2, Destroying car 1, Destroying car 0
```

---

## 11. A Fourth Worked Example: A Scoped Timer Using a Destructor

A small ScopedTimer class shows a genuinely practical everyday use for a destructor beyond just freeing memory. Its constructor records a start time and its destructor automatically reports how long the surrounding block of code took to run without any explicit stop call needed anywhere.

```cpp
#include <iostream>
#include <string>
class ScopedTimer {
public:
    ScopedTimer(std::string label) : name(label) {
        std::cout << "Starting " << name << std::endl;
    }
    ~ScopedTimer() {
        std::cout << "Finished " << name << std::endl; // reports automatically when the block ends
    }
    std::string name;
};

void doExpensiveWork() {
    ScopedTimer timer("doExpensiveWork");
    // ... actual work would happen here
} // "Finished doExpensiveWork" prints automatically right here

int main() {
    doExpensiveWork();
    return 0;
}
```

---

## 12. The Rule of Three Previewed

A class that writes its own destructor is usually a class that manages some resource directly and that same class typically also needs to define its own copy constructor and copy assignment operator to handle what happens when one such object gets copied. This grouping is known in C++ as the Rule of Three and Module 17 revisits it properly once dynamic memory and pointers make the reasoning fully concrete.

---

## 13. A Destructor Can Contain Ordinary Logic Too

A destructor is not limited to only freeing resources. It can run any ordinary logic that makes sense to happen automatically at the end of an object's life such as writing a final log entry or recording a closing timestamp. The ScopedTimer example earlier in this topic already showed exactly this kind of non resource related logic living inside a destructor.

---

## 14. Destructors Are Not Guaranteed to Run if a Program Exits Abruptly

> **A genuinely important exception to remember**
>
> A normal return from main or a plain return statement anywhere in a function triggers destructors for local objects exactly as this topic describes. Calling std::exit directly however skips destroying local objects that are still on the stack at that point which is one of several reasons std::exit should be used carefully and sparingly rather than as a routine way to end a program.

---

## 15. A Fifth Worked Example: Nested Objects and Their Destruction Order

When a class has another class type as one of its own members a Car holding an Engine for instance destroying the Car first runs the Car's own destructor body and only after that body finishes does the contained Engine member get destroyed automatically. Member objects always get destroyed in the reverse of their declaration order exactly mirroring how they were constructed in the first place.

```cpp
#include <iostream>
class Engine {
public:
    ~Engine() { std::cout << "Engine destroyed" << std::endl; }
};

class Car {
public:
    ~Car() { std::cout << "Car destructor body running" << std::endl; }
    Engine engine; // a member object
};

int main() {
    Car car1;
    return 0;
}
// Output order: Car destructor body running, then Engine destroyed
// the Car's own destructor body always finishes before its members get destroyed
```

---

## 16. A Destructor Being Called Explicitly Is Rarely Correct

C++ does technically allow calling a destructor directly by name such as car1.~Car() but doing so almost never belongs in ordinary code. The object's memory itself is not released by that call and the object's destructor would then run a second time automatically when it truly goes out of scope leading to the exact same cleanup logic running twice on the same object.

```cpp
Car car1;
// car1.~Car(); // technically legal but destroys the object early, leaving car1 in a broken state
// the destructor then runs again automatically later, cleaning up the same thing twice
```

---

## 17. Destructors in a Class Hierarchy Get Revisited Later

Everything in this topic covers a destructor for a single standalone class. Once Module 14 introduces inheritance a Car built on top of a Vehicle base class ends up with two destructors involved in destroying one object and the order they run in becomes its own dedicated topic. Module 15 then adds one further wrinkle on top of that with virtual destructors which matters specifically when deleting a derived object through a base class pointer.

---

## 18. A Sixth Worked Example: Pairing a Counter Reset With Destruction

A Connection class can use its destructor to decrement a shared active connection counter and log a closing message together showing a destructor doing more than one related cleanup task at once which is completely normal.

```cpp
#include <iostream>
class Connection {
public:
    Connection() { activeConnections++; std::cout << "Connection opened" << std::endl; }
    ~Connection() {
        activeConnections--;
        std::cout << "Connection closed. Remaining: " << activeConnections << std::endl;
    }
    static int activeConnections;
};

int Connection::activeConnections = 0;

int main() {
    Connection c1;
    Connection c2;
    return 0;
}
// Connection closed. Remaining: 1   (c2 destroyed first)
// Connection closed. Remaining: 0   (c1 destroyed second)
```

---

## 19. Key Takeaways

- A **destructor** shares its class's name prefixed with a tilde takes no parameters and a class can only ever have exactly one.
- A destructor runs automatically when a local object goes out of scope or explicitly when delete is called on a heap allocated object.
- A local object's destructor runs at the end of whichever specific block it was declared in not necessarily the whole function.
- Multiple local objects are destroyed in the exact reverse order from how they were constructed.
- Destructors are never overloaded unlike constructors since only one can exist per class.
- A destructor is the proper place to release any resource an object was holding such as memory or an open file which is the foundation of the RAII pattern covered fully in Module 21.
