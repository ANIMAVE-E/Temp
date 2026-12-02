# C-Style Strings

*C++ › Strings*

Source: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-c-style-strings

Before `std::string`, a string in C and early C++ was an array of `char` ending with a special zero byte. That representation is still everywhere, in string literals, in every C library and in a great deal of existing code.  
  
It is worth understanding properly because it explains where `std::string` came from and why every one of its improvements exists.

---

## 1. The Null Terminator

A C-style string has no stored length. Instead the character array ends with `'\0'`, and every function that works with one finds the end by scanning for that byte. A five character string therefore needs six bytes.

![A character array ending with a null terminator so the length can be found by scanning](images/cpp-c-style-strings/1785589169568-977083891.png)

*The terminator is the length. Lose it and nothing knows where the string ends.*

```cpp
#include <iostream>
using namespace std;

int main() {
    char s[6] = {'h','e','l','l','o','\0'};
    char t[] = "hello";        // the compiler adds the \0

    cout << s << endl;          // hello
    cout << sizeof(t) << endl;   // 6, not 5

    char bad[5] = {'h','e','l','l','o'};   // no room for the terminator
    // cout << bad << endl;                 // reads past the end

    return 0;
}
```

---

## 2. Length Is Computed, Not Stored

`strlen` walks the array counting characters until it finds the terminator, which makes it **linear time on every call**. Calling it inside a loop condition turns a linear algorithm into a quadratic one.

![strlen walking the string to the terminator, costing linear time on every call](images/cpp-c-style-strings/1785589169569-3093140.png)

*Every call rescans. Calling it in a loop condition is the classic mistake.*

```cpp
#include <iostream>
#include <cstring>
using namespace std;

int main() {
    const char* s = "hello world";

    cout << strlen(s) << endl;        // 11, computed by scanning

    // quadratic: strlen runs on every iteration
    for (size_t i = 0; i < strlen(s); i++) { }

    // linear: computed once
    for (size_t i = 0, n = strlen(s); i < n; i++) { }

    return 0;
}
```

---

## 3. Nothing Checks the Buffer Size

The C string functions write as many bytes as the source contains and never look at how large the destination is. Writing past the end of a buffer is **the** classic C security bug, and the language offers no protection at all.

![A copy into an undersized buffer writing past its end with no bounds check](images/cpp-c-style-strings/1785589169569-402993514.png)

*The function has no idea how big the destination is, because nothing tells it.*

```cpp
#include <iostream>
#include <cstring>
using namespace std;

int main() {
    char small[5];

    // strcpy(small, "this is much too long");   // buffer overflow

    strncpy(small, "this is too long", sizeof(small) - 1);
    small[sizeof(small) - 1] = '\0';              // strncpy may not terminate
    cout << small << endl;                         // this

    return 0;
}
```

> **Even strncpy is awkward**
>
> It stops at n characters and does not add a terminator if it filled the buffer, so you have to add one yourself. Every safe use of the C string functions has a subtlety like this, which is the entire argument for std::string.

---

## 4. Comparison Needs a Function

Comparing two `char*` values with `==` compares **addresses**, not contents. Two identical strings at different addresses compare as different, and the code compiles without a murmur.

![Comparing character pointers with equals comparing addresses while strcmp compares contents](images/cpp-c-style-strings/1785589169569-897325100.png)

*The comparison is valid C++ and answers a question you did not ask.*

```cpp
#include <iostream>
#include <cstring>
using namespace std;

int main() {
    char a[] = "hello";
    char b[] = "hello";

    cout << (a == b) << endl;            // 0, different addresses
    cout << (strcmp(a, b) == 0) << endl;  // 1, same contents

    // strcmp returns <0, 0 or >0, like a three-way comparison
    cout << strcmp("apple", "banana") << endl;   // negative

    return 0;
}
```

---

## 5. String Literals Are const

A string literal lives in read-only memory. Assigning one to a `char*` and then modifying it is undefined behaviour, which is why literals must be held as `const char*`.

![A string literal living in read only memory and therefore requiring a const pointer](images/cpp-c-style-strings/1785589169569-816211739.png)

*The memory is genuinely read-only, so the const is describing reality.*

```cpp
#include <iostream>
using namespace std;

int main() {
    const char* p = "hello";      // correct
    // p[0] = 'H';                 // error, and the memory is read-only anyway

    char arr[] = "hello";          // a copy, modifiable
    arr[0] = 'H';
    cout << arr << endl;            // Hello

    // char* legacy = "hello";      // illegal since C++11

    return 0;
}
```

The difference between `const char* p = "hello"` and `char arr[] = "hello"` is that the first points at the literal and the second copies it into a local array.

---

## 6. Key Takeaways

- A **C-style string** is a char array ending with `'\0'`, so a five character string needs six bytes.
- The length is **not stored**, and `strlen` scans for the terminator, making it linear on every call.
- The C string functions perform **no bounds checking**, which is the source of buffer overflow vulnerabilities.
- `==` on `char*` compares **addresses**. Use `strcmp` to compare contents.
- **String literals are const** and live in read-only memory, so hold them as `const char*`.

---
