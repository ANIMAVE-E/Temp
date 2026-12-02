# String Streams (stringstream)

*C++ › Strings*

Source: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-string-streams-stringstream

A `stringstream` is a stream whose source and destination is a string in memory rather than the console or a file. Everything you know about `cout` and `cin` applies to it.  
  
That makes it the standard C++ tool for two jobs: **parsing** a string into typed values, and **building** a formatted string from values.

---

## 1. A Stream Over a String

It is declared in `<sstream>`. Insert with `<<` to build up content, extract with `>>` to read it back, and call `str()` to get or set the underlying string.

![A stringstream accepting values in and producing a string, or accepting a string and producing values](images/cpp-string-streams-stringstream/1785589170034-101834812.png)

*One object, both directions, using the operators you already know.*

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    stringstream ss;

    ss << "Asha" << ' ' << 24;      // build
    cout << ss.str() << endl;         // Asha 24

    string name; int age;
    ss >> name >> age;                 // read back
    cout << name << " is " << age << endl;

    return 0;
}
```

---

## 2. Parsing a Line Into Typed Values

Constructing a `stringstream` from a string and extracting with `>>` converts each whitespace separated token to the target type. It is the readable alternative to `sscanf`.

![A line of mixed values extracted into variables of the appropriate types](images/cpp-string-streams-stringstream/1785589170034-206529085.png)

*Each extraction consumes one token and converts it, exactly as cin does.*

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    string line = "42 hello 3.14";
    istringstream ss(line);

    int i; string s; double dd;
    if (ss >> i >> s >> dd) {
        cout << i << " | " << s << " | " << dd << endl;
    }

    // reading word by word
    istringstream words("one two three");
    string w;
    while (words >> w) cout << "[" << w << "]";
    cout << endl;
    return 0;
}
```

Use `istringstream` for reading and `ostringstream` for writing when only one direction is needed. They make the intent clear and are slightly cheaper.

---

## 3. Splitting on a Delimiter

Combining `getline` with a `stringstream` and a delimiter character is the standard way to split a string. C++ has no built-in split function, and this is what everyone uses instead.

![A getline call with a delimiter pulling one field at a time out of a stringstream](images/cpp-string-streams-stringstream/1785589170034-586980906.png)

*The delimiter version of getline from Module 4, applied to a string in memory.*

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

vector<string> split(const string& text, char delim) {
    vector<string> parts;
    istringstream ss(text);
    string item;
    while (getline(ss, item, delim)) parts.push_back(item);
    return parts;
}

int main() {
    for (const auto& s : split("Asha,24,London", ','))
        cout << "[" << s << "]";
    cout << endl;      // [Asha][24][London]
    return 0;
}
```

---

## 4. Building a Formatted String

Because it accepts everything `cout` does, including the manipulators from Module 4, an `ostringstream` is how you format a string without printing it.

![Values and separators inserted into a stringstream and the finished string retrieved with str](images/cpp-string-streams-stringstream/1785589170035-831429656.png)

*All the formatting of cout, with the result as a string rather than on screen.*

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <string>
using namespace std;

string formatPrice(const string& item, double price) {
    ostringstream ss;
    ss << left << setw(12) << item
       << right << fixed << setprecision(2) << price;
    return ss.str();
}

int main() {
    cout << formatPrice("Coffee", 3.5) << endl;
    cout << formatPrice("Sandwich", 4.25) << endl;
    return 0;
}
```

Since C++20, `std::format` does this more directly and more efficiently. `stringstream` remains the portable option and is what you meet in most existing code.

---

## 5. Reusing One Stream

Reusing a `stringstream` requires clearing **two** separate things: the content, with `str("")`, and the error flags, with `clear()`. Doing only one is a common and confusing bug.

![Resetting a stringstream requiring both the content to be cleared and the error flags reset](images/cpp-string-streams-stringstream/1785589170035-878657655.png)

*Two independent pieces of state, and forgetting either one breaks the next use.*

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    istringstream ss("42");
    int n;
    ss >> n;
    ss >> n;                 // fails, sets the fail bit

    ss.clear();               // reset the flags
    ss.str("99");             // replace the content
    ss >> n;
    cout << n << endl;         // 99

    // often simpler: just make a new one
    istringstream fresh("7");
    fresh >> n;
    cout << n << endl;
    return 0;
}
```

> **Creating a fresh stream is usually clearer**
>
> Unless you are in a tight loop, constructing a new stringstream per use avoids the whole reset problem and reads better.

---

## 6. Key Takeaways

- A **stringstream** is a stream over a string in memory, using the same `<<` and `>>` operators as the console streams.
- Extracting with `>>` **parses and converts** whitespace separated tokens into typed variables.
- Combining it with `getline` and a delimiter is the standard way to **split a string**, since C++ has no built-in split.
- An `ostringstream` **builds formatted strings** using the same manipulators as `cout`.
- Reusing one requires both `clear()` for the flags and `str("")` for the content, and making a fresh one is usually clearer.

---
