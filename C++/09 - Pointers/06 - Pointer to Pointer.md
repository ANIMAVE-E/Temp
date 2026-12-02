# Pointer to Pointer

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-pointer-to-pointer

A pointer is a variable, so it has an address, so you can have a pointer to it. That is a **pointer to pointer**, written with two asterisks.  
  
It sounds like an abstraction for its own sake and it solves a specific problem: letting a function change which object the caller's pointer points at.

---

## 1. Two Levels of Indirection

`int**` holds the address of an `int*`, which in turn holds the address of an `int`. One dereference gets you the inner pointer, two gets you the value.

![A value, a pointer to it, and a pointer to that pointer, with a double dereference reaching the original](images/cpp-pointer-to-pointer/1785588605768-204491894.png)

*Each asterisk in the type is one hop you have to make to reach the value.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 42;
    int* p = &x;
    int** pp = &p;

    cout << x    << endl;   // 42
    cout << *p   << endl;   // 42
    cout << **pp << endl;   // 42

    cout << (*pp == p)  << endl;   // 1, one dereference gives the pointer
    **pp = 99;
    cout << x << endl;              // 99

    return 0;
}
```

---

## 2. Changing the Caller's Pointer

This is the reason the feature exists. Passing a pointer by value lets a function change the pointed-to object; it does not let the function change which object the caller's pointer refers to. For that you need the pointer's address.

![A function taking a pointer to pointer so it can change which object the caller's pointer refers to](images/cpp-pointer-to-pointer/1785588605768-519168011.png)

*One more level of indirection than you might expect, for the same reason as any output parameter.*

```cpp
#include <iostream>
using namespace std;

void reassignBroken(int* p) {
    static int other = 99;
    p = &other;                 // changes the local copy only
}

void reassignWorks(int** pp) {
    static int other = 99;
    *pp = &other;                // changes the caller's pointer
}

int main() {
    int x = 1;
    int* p = &x;

    reassignBroken(p);
    cout << *p << endl;          // 1

    reassignWorks(&p);
    cout << *p << endl;          // 99
    return 0;
}
```

A `int*&`, a reference to a pointer, does the same thing with cleaner syntax. Both appear in real code and the reference form is preferable in C++.

---

## 3. Command Line Arguments

The most familiar `char**` in C++ is `argv` in `main`. It is an array of pointers to C strings, so it decays to a pointer to pointer when passed in.

![The argv parameter being an array of string pointers, decaying to a pointer to pointer](images/cpp-pointer-to-pointer/1785588605768-493547178.png)

*An array of pointers decays to a pointer to a pointer, exactly as any array decays.*

```cpp
#include <iostream>
using namespace std;

int main(int argc, char** argv) {
    for (int i = 0; i < argc; i++) {
        cout << i << ": " << argv[i] << endl;
    }
    // argv[0] is the program name
    // argv[i] is a char*, one C string
    return 0;
}
```

`char* argv[]` and `char** argv` are the same parameter, following the array decay rule from Module 8.

---

## 4. Dynamic Two Dimensional Arrays

Before `vector`, a runtime sized grid was built as an array of row pointers, each row allocated separately. It works and it has a real cost: the rows are not contiguous with each other, so it loses the cache behaviour a true two dimensional array has.

![An array of row pointers with each row allocated separately, leaving the rows scattered in memory](images/cpp-pointer-to-pointer/1785588605768-449424808.png)

*Each row is contiguous. The rows themselves are anywhere.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int rows = 3, cols = 4;

    int** grid = new int*[rows];
    for (int r = 0; r < rows; r++) grid[r] = new int[cols]();

    grid[1][2] = 7;
    cout << grid[1][2] << endl;

    for (int r = 0; r < rows; r++) delete[] grid[r];   // every row
    delete[] grid;                                       // then the array

    return 0;
}
```

> **Four lines of cleanup that must all happen**
>
> Forget the loop and you leak every row. Forget the final delete[] and you leak the pointer array. An early return or a thrown exception between the allocation and the cleanup leaks everything.

---

## 5. Prefer the Alternatives

Almost every use of `int**` in modern C++ has a clearer replacement. A `vector` of `vector`s handles the grid, a reference to a pointer handles reassignment, and smart pointers handle ownership.

![Multiple levels of raw indirection compared with containers and smart pointers offering the same capability more safely](images/cpp-pointer-to-pointer/1785588605769-265729104.png)

*Same capability, no manual cleanup and no way to leak.*

```cpp
#include <iostream>
#include <vector>
#include <memory>
using namespace std;

void reassign(int*& p) {          // reference to pointer, no **
    static int other = 99;
    p = &other;
}

int main() {
    vector<vector<int>> grid(3, vector<int>(4, 0));   // no manual cleanup
    grid[1][2] = 7;
    cout << grid[1][2] << endl;

    int x = 1;
    int* p = &x;
    reassign(p);
    cout << *p << endl;    // 99

    return 0;
}
```

---

## 6. Key Takeaways

- A **pointer to pointer** holds the address of a pointer, and two dereferences reach the underlying value.
- Its real purpose is letting a function **change which object the caller's pointer refers to**.
- `char** argv` is the most familiar example, being an array of string pointers that has decayed.
- Dynamic two dimensional arrays built from row pointers work and leave the rows **non contiguous** and need careful cleanup.
- Prefer a **reference to a pointer** for reassignment and a **vector of vectors** or smart pointers everywhere else.

---
