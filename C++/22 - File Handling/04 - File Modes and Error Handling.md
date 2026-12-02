# File Modes and Error Handling

*C++ › File Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-22-file-handling/cpp-file-modes-and-error-handling

Every file operation touches something outside the program's own control. A disk can be full. A path can point somewhere the program has no permission to access. A device can disappear mid read. File handling code has to treat failure as a routine possibility rather than an edge case. C++ streams give several distinct tools for doing that carefully.

This topic pulls together the exact meaning of every file open mode flag and every stream state flag. It then covers the less commonly seen option of making a stream throw an exception instead of silently entering a failed state.

---

## 1. What This Topic Means By File Modes And Error Handling

A file mode is the set of flags passed when opening a stream that describes how the file should be treated including its direction and whether existing content is kept and whether it is text or binary. Error handling here means the mechanisms available for detecting and reacting once an operation on an already open stream does not go as planned.

---

## 2. Every File Mode Flag

These flags live in the std::ios namespace and can be combined with the bitwise OR operator when more than one applies at once.

| Flag | Meaning |
|---|---|
| std::ios::in | Open for reading |
| std::ios::out | Open for writing |
| std::ios::app | All writes go to the end of the file regardless of the current position |
| std::ios::ate | Start at the end of the file but allow writes anywhere afterward |
| std::ios::trunc | Erase existing content immediately on open |
| std::ios::binary | Treat the file as raw bytes with no text translation |

---

## 3. Default Modes For Each Stream Type

ifstream automatically includes std::ios::in. ofstream automatically includes std::ios::out combined with std::ios::trunc. fstream includes neither by default which is why its mode always has to be spelled out explicitly.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream in("a.txt");                    // std::ios::in implied
    std::ofstream out("b.txt");                    // std::ios::out | std::ios::trunc implied
    std::fstream both("c.txt", std::ios::in | std::ios::out); // nothing implied, must state both

    std::cout << "Streams declared" << std::endl;
    return 0;
}
```

---

## 4. ate Versus app

These two are easy to mix up since both relate to the end of the file. ate only affects the starting position and still allows writing anywhere afterward through seekp. app forces every single write to the end no matter where the position was last moved to.

```cpp
#include <fstream>
int main() {
    {
        std::ofstream setup("data.txt");
        setup << "0123456789";
    }

    std::fstream ateFile("data.txt", std::ios::in | std::ios::out | std::ios::ate);
    ateFile.seekp(0); // ate allows moving elsewhere after opening
    ateFile << "X";   // overwrites the first character

    std::ofstream appFile("data.txt", std::ios::app);
    appFile.seekp(0);   // has no effect on where the write actually lands
    appFile << "Y";     // still appended at the very end regardless

    return 0;
}
```

> **A frequent source of confusion**
>
> Code that expects seekp to control where an appended write lands will be surprised that app ignores it completely. ate is the flag to reach for when the position genuinely needs to be movable after opening.

![How a stream operation ends up in one of four states](images/cpp-file-modes-and-error-handling/1789231591099-993857751.png)

*The path from an attempted operation to goodbit or failbit or eofbit or badbit*

---

## 5. The Four State Flags In Depth

A stream's condition is tracked through four flags that can each be checked individually. Understanding the difference between them is what makes a recovery decision possible instead of just treating every failure identically.

| Flag Check | Set When | Typical Recovery |
|---|---|---|
| good() | No error flags are set | Nothing needed, everything is fine |
| eof() | A read reached the end of the file | Usually not an error at all, just the normal way a read loop ends |
| fail() | A formatted operation could not do what was asked such as extracting a number from text | clear() can reset this and the offending input can often be skipped and retried |
| bad() | A serious lower level error occurred such as a hardware failure or a lost connection | Treat as unrecoverable, stop using the stream |

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("numbers.txt"); // contains: 10 oops 20
    if (!file) return 1;

    int value;
    file >> value;
    std::cout << "First: " << value << std::endl;

    file >> value; // fails here, "oops" is not a number
    std::cout << std::boolalpha;
    std::cout << "good: " << file.good() << std::endl;
    std::cout << "fail: " << file.fail() << std::endl;
    std::cout << "bad: " << file.bad() << std::endl;
    return 0;
}
```

---

## 6. Making A Stream Throw Instead Of Silently Failing

By default a stream never throws an exception on its own. exceptions() changes that by telling the stream which state flags should trigger a std::ios_base::failure to be thrown the moment they get set.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("does_not_exist.txt");
    file.exceptions(std::ios::failbit | std::ios::badbit);

    try {
        int value;
        file >> value;
    } catch (const std::ios_base::failure& e) {
        std::cout << "Stream threw an exception: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Why this is not the default**
>
> Reaching end of file is an extremely common and completely normal event. Setting eofbit as one of the exception triggers would turn every ordinary end of a read loop into a thrown exception. Most code only enables exceptions for failbit and badbit while leaving eofbit alone.

---

## 7. A Worked Comparison Of Both Styles

The same file reading logic can be written checking flags manually or relying on exceptions. Seeing both side by side clarifies when each style earns its keep.

```cpp
#include <iostream>
#include <string>
#include <fstream>
// manual flag checking style
int readFirstNumberManual(const std::string& path) {
    std::ifstream file(path);
    if (!file) {
        std::cout << "Could not open file" << std::endl;
        return -1;
    }
    int value;
    if (!(file >> value)) {
        std::cout << "Could not read a number" << std::endl;
        return -1;
    }
    return value;
}

int main() {
    std::cout << readFirstNumberManual("numbers.txt") << std::endl;
    return 0;
}
```

```cpp
#include <iostream>
#include <string>
#include <fstream>
// exception based style
int readFirstNumberThrowing(const std::string& path) {
    std::ifstream file(path);
    file.exceptions(std::ios::failbit | std::ios::badbit);
    int value;
    file >> value; // throws std::ios_base::failure on any problem
    return value;
}

int main() {
    try {
        std::cout << readFirstNumberThrowing("numbers.txt") << std::endl;
    } catch (const std::ios_base::failure& e) {
        std::cout << "Failed: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Neither style is universally correct**
>
> Manual flag checking fits code that expects failure often and wants to handle it inline right where it happens. The exception based style fits code where a file error should interrupt a larger operation and be handled much further up. This is the same tradeoff already covered for exceptions generally back in the exception handling module.

---

## 8. Getting The Underlying System Error

A stream's own state flags say that something went wrong but not exactly why at the operating system level. errno combined with strerror can fill in that missing detail right after a failed open.

```cpp
#include <iostream>
#include <fstream>
#include <cerrno>
#include <cstring>

int main() {
    std::ifstream file("/this/path/does/not/exist.txt");
    if (!file) {
        std::cout << "Open failed: " << std::strerror(errno) << std::endl;
    }
    return 0;
}
```

> **errno can be stale**
>
> errno only reflects the most recent operation and can be overwritten by something unrelated running between the failure and checking it. Read it immediately after the failing call rather than after any other code runs in between.

---

## 9. Recovering From A failbit Without Losing The Whole Stream

clear() resets the error flags but leaves the read or write position exactly where it was when the failure happened. Continuing to read useful data after a failure almost always requires manually skipping past whatever caused the problem in the first place.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("numbers.txt"); // contains: 10 oops 20
    if (!file) return 1;

    int value;
    while (true) {
        if (file >> value) {
            std::cout << "Read: " << value << std::endl;
        } else if (file.eof()) {
            break;
        } else if (file.fail()) {
            file.clear();
            std::string skip;
            file >> skip; // consume the token that could not be parsed
        } else {
            break; // bad(), nothing more to do
        }
    }
    return 0;
}
```

---

## 10. ignore() For Skipping Unwanted Input

std::numeric_limits::max combined with ignore() discards everything up to and including the next newline. This is a common cleanup step after a formatted read that might have left a leftover newline character behind.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <limits>

int main() {
    std::ifstream file("mixed.txt"); // contains: 42\nsome text after
    if (!file) return 1;

    int value;
    file >> value;
    file.ignore(std::numeric_limits<std::streamsize>::max(), '\n');

    std::string line;
    std::getline(file, line);
    std::cout << "Value: " << value << " rest of line: " << line << std::endl;
    return 0;
}
```

> **Why the newline needed to be consumed**
>
> Extracting an int with >> stops right after the digits and leaves the trailing newline sitting unread in the stream. Without ignore() the very next getline would immediately return an empty string since it would stop at that leftover newline instead of reading the actual next line.

---

## 11. Checking Available Disk Space Is Not A Stream Feature

Nothing about ifstream or ofstream can tell a program in advance whether enough disk space exists for a write that is about to happen. The only reliable signal is the write actually failing partway through. That is why checking the stream after every write in a program that writes large amounts of data matters.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("large_output.txt");
    if (!file) return 1;

    for (int i = 0; i < 1000; i++) {
        file << i << "\n";
        if (!file) {
            std::cout << "Write failed partway through at record " << i << std::endl;
            break;
        }
    }
    return 0;
}
```

---

## 12. A Second Worked Example A Defensive File Copy Function

Copying a file byte for byte while reporting exactly what went wrong at every step pulls together binary mode and explicit checks and a translated error message all in one function.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
void copyFile(const std::string& source, const std::string& destination) {
    std::ifstream in(source, std::ios::binary);
    if (!in) {
        throw std::runtime_error("could not open source file: " + source);
    }

    std::ofstream out(destination, std::ios::binary);
    if (!out) {
        throw std::runtime_error("could not open destination file: " + destination);
    }

    out << in.rdbuf();

    if (!out) {
        throw std::runtime_error("write failed while copying to: " + destination);
    }
}

int main() {
    try {
        copyFile("source.txt", "destination.txt");
        std::cout << "Copy succeeded" << std::endl;
    } catch (const std::runtime_error& e) {
        std::cout << "Copy failed: " << e.what() << std::endl;
    }
    return 0;
}
```

> **rdbuf() is a fast full file copy idiom**
>
> out << in.rdbuf() transfers the entire remaining content of one stream into another in a single operation without looping through it manually one line or one chunk at a time. It is the standard idiom for a straightforward whole file copy.

---

## 13. Common Mistakes

- Confusing ate and app and expecting seekp to control where an appended write lands
- Enabling eofbit as an exception trigger and having every normal end of a read loop throw
- Checking only if (!file) after every single operation instead of distinguishing fail() from bad() when the difference actually matters
- Assuming clear() also resets the read or write position back to somewhere useful
- Reading errno long after the operation that actually set it and after other code has already overwritten it
- Opening a binary file without std::ios::binary on a platform where that distinction changes how line endings get handled

---

## 14. A Realistic Worked Example

A small configuration loader that needs to give a genuinely useful error message rather than a generic failure combines several pieces from this topic at once.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
struct Config {
    std::string host;
    int port;
};

Config loadConfig(const std::string& path) {
    std::ifstream file(path);
    file.exceptions(std::ios::failbit | std::ios::badbit);

    Config config;
    try {
        file >> config.host >> config.port;
    } catch (const std::ios_base::failure&) {
        if (!file.is_open()) {
            throw std::runtime_error("config file could not be opened: " + path);
        }
        throw std::runtime_error("config file has an unexpected format: " + path);
    }
    return config;
}

int main() {
    try {
        Config c = loadConfig("does_not_exist.conf");
        std::cout << c.host << ":" << c.port << std::endl;
    } catch (const std::runtime_error& e) {
        std::cout << "Startup failed: " << e.what() << std::endl;
    }
    return 0;
}
```

Catching the generic std::ios_base::failure right where it happens and translating it into a specific std::runtime_error with a clear message is what turns a vague stream level failure into something an operator reading the program's output can actually act on.

---

## 15. A Checklist For Robust File Handling Code

Applying a short set of habits consistently across a codebase catches most file related bugs long before they reach production.

- Check the stream immediately after every open call
- Choose ate or app deliberately rather than guessing which one fits
- Open binary data with std::ios::binary every single time without exception
- Decide upfront whether a function will use manual flag checks or exceptions() and stay consistent within that function
- Translate a caught std::ios_base::failure into a message that actually names the file and the operation that failed
- Never assume a write fully succeeded just because the call did not crash

---

## 16. How This Connects To The Rest Of The File Handling Module

Every technique in this topic layers directly on top of the ifstream and ofstream and fstream mechanics already covered earlier in this module. Nothing here is a separate system since it is the same streams with a closer look at exactly how they signal and how they can be told to react to trouble.

---

## 17. Text Mode Versus Binary Mode Across Platforms

On some platforms text mode silently translates line ending characters during reads and writes while binary mode passes every byte through untouched. Code that treats a file as a sequence of exact bytes such as an image or a serialized structure should always open it with std::ios::binary to avoid this translation corrupting the data.

| File Content | Mode To Use |
|---|---|
| Plain text meant to be read as lines or words | Text mode, no std::ios::binary needed |
| An image or audio file | std::ios::binary always |
| A serialized struct written with write() | std::ios::binary always |
| A CSV or JSON file | Text mode is fine, these are still just text |

---

## 18. A Third Worked Example Choosing exceptions Selectively

A function can enable exceptions for the critical parts of its work and disable them again for a section where reaching end of file is expected and totally fine.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("numbers.txt");
    if (!file) return 1;

    file.exceptions(std::ios::badbit); // only truly serious errors throw here
    int value;
    int total = 0;
    while (file >> value) { // ordinary end of file just ends the loop, no exception
        total += value;
    }
    std::cout << "Total: " << total << std::endl;
    return 0;
}
```

> **Scoping the promise narrowly**
>
> Enabling only badbit as an exception trigger keeps the convenience of a loop that ends naturally at end of file while still guaranteeing that a genuinely serious failure cannot be silently ignored.

---

## 19. Why This Level Of Care Matters

File operations sit at the boundary between a program and the outside world where things genuinely go wrong far more often than in ordinary in memory computation. Treating that boundary with real care here pays off every time this course's file handling material gets applied to a real system later on.

> **A boundary worth respecting**
>
> Code that only ever ran against a perfectly cooperative file system during development is exactly the code most likely to surprise its users the first time a disk fills up or a permission changes in production.

This closes out the File Handling module. The next module moves on to Modern C++ Features starting with auto and moving through move semantics and structured bindings and more.

---

## 20. Key Takeaways

- ifstream defaults to in and ofstream defaults to out plus trunc and fstream defaults to neither
- ate only sets the starting position while app forces every write to the end regardless of the current position
- good and eof and fail and bad each mean something distinct and call for different recovery decisions
- exceptions() makes a stream throw std::ios_base::failure instead of silently entering a failed state
- Most code enables exceptions for failbit and badbit while leaving eofbit alone since reaching end of file is routine
- errno and strerror can reveal the underlying operating system reason for a failed open if read immediately
- Binary data should always be opened with std::ios::binary to avoid platform specific text translation
- Translating a low level stream failure into a specific and clear application level error message is worth the extra code
- rdbuf() copies an entire stream's remaining content into another stream in one call without a manual loop
