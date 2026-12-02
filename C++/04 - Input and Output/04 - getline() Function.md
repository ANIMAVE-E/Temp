# getline() Function

*C++ › Input and Output*

Source: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-getline-function

The previous topic on `cin` ended on a real limitation: `cin >>` stops at the first whitespace, so it can never read a name, an address or a sentence. **getline** is the function that solves that, reading everything up to the end of the line.  
  
It is a free function rather than a stream member, declared in `<string>`, and it takes the stream and the destination string as its two arguments.

---

## 1. Reading a Whole Line

`getline(cin, str)` reads characters into `str` until it meets a newline. The newline itself is consumed and discarded, so it does not appear in the string and it does not sit in the buffer causing trouble later.

![A full line of typed input read into a string, including the spaces, with the newline consumed](images/cpp-getline-function/1785587441380-220550900.png)

*Everything up to the newline goes into the string, spaces included.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string name;
    cout << "Enter your full name: ";
    getline(cin, name);              // user types: Asha Kumar

    cout << "Hello, " << name << endl;   // Hello, Asha Kumar
    return 0;
}
```

Note the `<string>` include. It is often pulled in indirectly by `<iostream>`, which means forgetting it works on some compilers and fails on others.

---

## 2. Against cin With the Extraction Operator

The two are not alternatives to each other so much as tools for different shapes of input. `cin >>` is right when the input is a series of separate items. `getline` is right when the input is a line of free text that may contain spaces.

![The extraction operator stopping at whitespace compared with getline stopping only at the newline](images/cpp-getline-function/1785587441381-211285803.png)

*Where the read stops is the entire difference between the two.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string a, b;

    // input: Asha Kumar
    cin >> a;            // a is Asha, Kumar left behind
    getline(cin, b);     // b is " Kumar", note the leading space

    cout << "[" << a << "] [" << b << "]" << endl;
    return 0;
}
```

---

## 3. The Leftover Newline Problem

This is the most common `getline` bug and every C++ programmer hits it. When `cin >>` reads a value, it stops **before** the newline the user pressed, leaving that newline in the buffer. A following `getline` then immediately finds that newline, reads nothing, and returns an empty string.

![A leftover newline from an earlier extraction being consumed by getline, producing an empty string that looks like a skipped prompt](images/cpp-getline-function/1785587441381-850594979.png)

*The getline did run. It simply found a newline waiting and stopped instantly.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int age;
    string name;

    cout << "Enter age: ";
    cin >> age;                    // newline left in the buffer

    cout << "Enter name: ";
    getline(cin, name);            // reads the leftover newline, returns empty

    cout << "[" << name << "]" << endl;   // []
    return 0;
}
```

> **It looks like the prompt was skipped**
>
> The program appears to jump straight past the name question without waiting. Nothing was skipped, the getline ran and finished instantly because a newline was the very next character in the buffer.

---

## 4. The Fix

Discard the leftover newline before calling `getline`. `cin.ignore()` with a large count and a delimiter of `'\n'` throws away everything up to and including the next newline, which puts the buffer into a clean state.

![An ignore call clearing the leftover newline between an extraction and a getline so the read behaves as expected](images/cpp-getline-function/1785587441382-109334225.png)

*One ignore call between the two reads removes the problem entirely.*

```cpp
#include <iostream>
#include <string>
#include <limits>
using namespace std;

int main() {
    int age;
    string name;

    cout << "Enter age: ";
    cin >> age;
    cin.ignore(numeric_limits<streamsize>::max(), '\n');

    cout << "Enter name: ";
    getline(cin, name);           // now works correctly

    cout << "[" << name << "]" << endl;
    return 0;
}
```

An alternative that avoids the problem completely is to read **every** input with `getline` and convert the numeric ones yourself using `stoi` or `stod`. That is more code and it is consistent, which is why a lot of production input handling works that way.

---

## 5. A Custom Delimiter

`getline` takes an optional third argument, the character to stop at. Passing something other than a newline turns it into a general purpose field reader, which is how you split a comma separated line without writing a parser.

![getline stopping at a newline by default and at a comma when a third argument is supplied](images/cpp-getline-function/1785587441382-233676788.png)

*The third argument changes what counts as the end of a read.*

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    string line = "Asha,24,London";
    stringstream ss(line);
    string field;

    while (getline(ss, field, ',')) {
        cout << "[" << field << "]" << endl;
    }
    // [Asha] [24] [London]
    return 0;
}
```

This pairs `getline` with `stringstream`, covered later in Module 11. Reading a line from the user and then splitting it in memory is the standard way to handle structured input in C++.

---

## 6. Key Takeaways

- **getline(cin, str)** reads an entire line including spaces, and consumes the newline without storing it.
- It is a **free function** declared in `<string>`, not a member of the stream.
- Mixing `cin >>` and `getline` leaves a **newline in the buffer**, causing the next getline to return an empty string and appear to skip the prompt.
- The fix is `cin.ignore(numeric_limits<streamsize>::max(), '\n')` between the two reads.
- An optional **third argument** sets a custom delimiter, which combined with `stringstream` is how you split delimited input.

---
