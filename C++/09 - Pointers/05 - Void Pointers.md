# Void Pointers

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-void-pointers

A `void*` can hold the address of *any* object, regardless of type. It is the closest thing C++ has to a completely generic pointer, and the price is that it carries no type information at all.  
  
It comes from C, where it was the only way to write generic code. In C++ templates do that job better, and `void*` survives mainly at the boundary with C libraries.

---

## 1. An Address With No Type

Any object pointer converts to `void*` without a cast. What you cannot do is dereference it, because the compiler has no idea how many bytes to read or how to interpret them.

![A void pointer holding any address while carrying no type information and being undereferenceable](images/cpp-void-pointers/1785588605767-100478239.png)

*It knows where. It does not know what.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 42;
    double dd = 3.14;

    void* p = &i;      // no cast needed
    p = &dd;            // any type

    // cout << *p;      // error: cannot dereference a void*
    cout << p << endl;  // printing the address is fine

    return 0;
}
```

---

## 2. Casting Back

To use the value you must cast back to the correct type. Nothing checks that the type you name is the one that was stored, so casting to the wrong type is undefined behaviour and compiles without complaint.

![A void pointer cast back to its real type becoming usable, with the wrong type producing undefined behaviour](images/cpp-void-pointers/1785588605767-870387070.png)

*The cast is an assertion you are making. The compiler simply believes you.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 42;
    void* p = &i;

    int* ip = static_cast<int*>(p);
    cout << *ip << endl;                    // 42

    double* wrong = static_cast<double*>(p); // compiles
    // cout << *wrong;                        // undefined behaviour

    return 0;
}
```

> **This is why void* is unsafe**
>
> Every ordinary pointer lets the compiler check that you use the value correctly. A void* removes that check entirely and puts the responsibility on whoever wrote the cast.

---

## 3. Where You Actually Meet It

Almost always at a C boundary. `malloc` returns `void*`, `memcpy` takes them, and older callback interfaces pass user data as a `void*` because C has no other way to be generic.

![C library functions using void pointers because C predates templates](images/cpp-void-pointers/1785588605767-256178323.png)

*It is the C answer to genericity, and you meet it when calling C.*

```cpp
#include <vector>
#include <iostream>
#include <cstdlib>
#include <cstring>
using namespace std;

int main() {
    // malloc returns void*, C++ requires an explicit cast
    int* arr = static_cast<int*>(malloc(5 * sizeof(int)));
    if (arr) {
        memset(arr, 0, 5 * sizeof(int));    // void* parameters
        arr[0] = 42;
        cout << arr[0] << endl;
        free(arr);
    }

    // in C++ prefer:
    // int* better = new int[5]();
    // or better still: std::vector<int> v(5);

    return 0;
}
```

---

## 4. No Arithmetic

Pointer arithmetic is scaled by the element size, and a `void*` has no element size. Standard C++ therefore forbids it, although GCC and Clang permit it as an extension treating the size as one.

![Arithmetic on a void pointer being disallowed because the element size is unknown](images/cpp-void-pointers/1785588605768-247041181.png)

*No type means no size, and no size means no arithmetic.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[3] = {1,2,3};
    void* p = arr;

    // p = p + 1;                         // not standard C++

    int* ip = static_cast<int*>(p);
    ip = ip + 1;                           // fine, scaled by sizeof(int)
    cout << *ip << endl;                    // 2

    char* cp = static_cast<char*>(p);
    cp = cp + 4;                            // byte arithmetic, deliberate
    cout << *static_cast<int*>(static_cast<void*>(cp)) << endl;   // 2

    return 0;
}
```

---

## 5. What to Use Instead

Everything `void*` was used for in C has a type safe equivalent in C++. Templates give generic code with full checking, and `std::variant` and `std::any` hold a value whose type is decided at runtime while still tracking what it is.

![Templates and standard library types providing generic behaviour with full type safety](images/cpp-void-pointers/1785588605768-365036147.png)

*Genericity without giving up type information, which is the whole improvement over C.*

```cpp
#include <iostream>
#include <any>
#include <variant>
#include <string>
using namespace std;

template <typename T>
void show(const T& value) { cout << value << endl; }   // generic, checked

int main() {
    show(42);
    show(3.14);
    show(string("hello"));

    any a = 42;
    cout << any_cast<int>(a) << endl;      // throws if the type is wrong

    variant<int, string> v = "text";
    cout << get<string>(v) << endl;

    return 0;
}
```

Note that `any_cast` throws on a type mismatch where a `static_cast` from `void*` silently produces garbage. That difference is the entire argument.

---

## 6. Key Takeaways

- A **void*** holds any object's address and carries **no type information**, so it cannot be dereferenced.
- Using the value requires **casting back** to the correct type, and nothing verifies that you chose the right one.
- You mainly meet it at a **C boundary**, with functions like `malloc`, `memcpy` and older callback interfaces.
- **Pointer arithmetic is not allowed**, because there is no element size to scale by.
- Prefer **templates** for generic code, and `std::any` or `std::variant` when the type is decided at runtime.

---
