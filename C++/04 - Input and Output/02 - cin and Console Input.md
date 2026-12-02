# cin and Console Input

*C++ › Input and Output*

Source: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-cin-and-console-input

`cout` sends values out of the program. **cin** is its counterpart, the object representing the standard input stream, and it uses the `>>` operator to extract values from whatever the user types.  
  
The arrows again point in the direction the data travels, which is why input uses `>>` and output uses `<<`.

Reading input is where beginner C++ programs most often behave strangely, and almost every one of those problems comes from a single fact covered in section two: `cin >>` stops at whitespace and leaves the rest behind.

---

## 1. Extracting a Value

`cin >> variable` reads characters from the input, converts them to the type of the variable, and stores the result. The program pauses at that line until the user types something and presses Enter.

![Keystrokes collecting in an input buffer and being extracted into a variable by the extraction operator](images/cpp-cin-and-console-input/1785587439662-212613695.png)

*Typed characters wait in a buffer until an extraction pulls them out and converts them.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int age;
    cout << "Enter your age: ";
    cin >> age;

    cout << "You are " << age << " years old" << endl;
    return 0;
}
```

Just as with `cout`, you do not state the type anywhere. The type of `age` determines how the characters are interpreted.

---

## 2. It Stops at Whitespace

This is the single most important thing to know about `cin >>`. It skips any leading whitespace, reads characters until it meets the **next** whitespace, and stops there, leaving everything after that point sitting in the buffer.

![A full name typed at the prompt, with only the first word extracted and the rest left waiting in the buffer](images/cpp-cin-and-console-input/1785587439662-478494661.png)

*Anything after the first space is not consumed, and it will be picked up by the next read.*

```cpp
#include <iostream>
using namespace std;

int main() {
    string name;
    cout << "Enter your full name: ";
    cin >> name;                       // user types: Asha Kumar

    cout << "Hello, " << name << endl; // Hello, Asha
    return 0;
}
```

The program does not wait for a second word and it does not report a problem. It simply took the first one, and `Kumar` is still in the buffer waiting for whatever reads next. Reading a whole line needs `getline`, covered later in this module.

---

## 3. Reading Several Values at Once

Because `>>` returns the stream, extractions chain exactly like insertions do. Each one skips whitespace and reads the next item, which means the user can separate the values with spaces or with newlines and it works either way.

![A single chained extraction reading three values separated by whitespace or newlines](images/cpp-cin-and-console-input/1785587439663-853208541.png)

*Chained extractions consume items in order, treating spaces and newlines identically.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a, b, c;
    cout << "Enter three numbers: ";
    cin >> a >> b >> c;

    cout << "Sum: " << (a + b + c) << endl;
    return 0;
}
```

Typing `3 7 12` on one line and typing each number on its own line produce exactly the same result, because `>>` treats every kind of whitespace the same way.

---

## 4. What Happens When the Input Is Wrong

If the characters cannot be converted to the target type, the extraction **fails**. The variable is left unchanged, the stream's `failbit` is set, and the offending characters stay in the buffer. Crucially, once a stream is in a failed state, every later extraction on it fails immediately without reading anything.

![A non numeric input failing the extraction, setting the fail state and causing every later read to fail](images/cpp-cin-and-console-input/1785587439662-953833070.png)

*One bad input poisons the stream, and the symptom is a loop that spins without waiting.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int age;
    cout << "Enter your age: ";
    cin >> age;                 // user types: hello

    if (cin.fail()) {
        cout << "That was not a number" << endl;
    }

    cout << "age is " << age << endl;   // 0 since C++11
    return 0;
}
```

> **The infinite loop everyone hits once**
>
> A loop that keeps asking for a number will spin forever after one bad input, because the stream is in a fail state and the bad characters are still in the buffer. Nothing is being read, so nothing changes, and the loop never ends.

---

## 5. Recovering From a Failed Read

Getting a stream back into a usable state takes two steps. `cin.clear()` resets the error flags, and `cin.ignore()` throws away the characters that caused the problem. Doing only the first leaves the bad input in place and it fails again immediately.

![A failed stream cleared of its error flags and then emptied of the offending characters before reading again](images/cpp-cin-and-console-input/1785587439663-814440890.png)

*Clear the flags, discard the bad input, then read again. Both steps are required.*

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main() {
    int age;

    while (true) {
        cout << "Enter your age: ";
        if (cin >> age) break;

        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
        cout << "Please enter a number" << endl;
    }

    cout << "You are " << age << endl;
    return 0;
}
```

Note that `if (cin >> age)` works directly as a condition. The stream converts to `true` when it is in a good state, which makes this the idiomatic way to test whether a read succeeded.

---

## 6. Key Takeaways

- **cin** is the standard input stream object and `>>` extracts values from it, converting them to the type of the target variable.
- `cin >>` **skips leading whitespace and stops at the next whitespace**, so it reads one word rather than one line.
- Extractions **chain**, and spaces and newlines are treated identically as separators.
- A conversion failure sets the **fail state**, leaves the variable unchanged and causes every later read to fail without waiting, which is the classic infinite loop.
- Recovering needs both `cin.clear()` to reset the flags and `cin.ignore(...)` to discard the bad characters.

---
