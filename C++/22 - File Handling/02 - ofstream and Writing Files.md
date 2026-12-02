# ofstream and Writing Files

*C++ › File Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-22-file-handling/cpp-ofstream-and-writing-files

Writing output to a file rather than the screen is what turns a program's results into something that survives after the program exits. std::ofstream is the standard library type built for exactly that job of writing data out to a file on disk.

It mirrors std::ifstream closely and reuses the same stream style already familiar from std::cout so writing to a file feels almost identical to printing to the console.

---

## 1. What This Topic Means By ofstream

ofstream stands for output file stream. It is a class from the fstream header that opens a file for writing and then accepts data through the same insertion operator already used with std::cout.

---

## 2. Opening A File For Writing

Just like ifstream a file can be opened directly through the constructor or later through an explicit call to open().

```cpp
#include <iostream>
#include <fstream>

int main() {
    std::ofstream file("output.txt");
    if (!file) {
        std::cout << "Failed to open file for writing" << std::endl;
        return 1;
    }
    std::cout << "File ready for writing" << std::endl;
    return 0;
}
```

> **Opening for writing usually succeeds even for a missing file**
>
> Unlike ifstream ofstream typically creates the file if it does not already exist. Failure here more often means an invalid path or a permissions problem than a simple missing file.

---

## 3. Writing With The Insertion Operator

<< works on an ofstream exactly the way it works on std::cout. Any type that already knows how to print to std::cout already knows how to write to a file stream with zero extra code.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("output.txt");
    if (!file) return 1;

    file << "Score: " << 95 << std::endl;
    file << "Passed: " << true << std::endl;
    return 0;
}
```

![Lifecycle of writing a file with ofstream](images/cpp-ofstream-and-writing-files/1789195710714-890583663.png)

*How the file mode affects existing content and how the file closes automatically when the stream goes out of scope*

---

## 4. Truncate Versus Append

By default opening an existing file for writing erases whatever was already in it. std::ios::app changes that behavior so new writes are added to the end of the existing content instead.

```cpp
#include <iostream>
#include <fstream>
int main() {
    {
        std::ofstream file("log.txt");
        file << "First run" << std::endl;
    } // file closed here, log.txt now contains only "First run"

    {
        std::ofstream file("log.txt", std::ios::app);
        file << "Second run" << std::endl;
    } // log.txt now contains both lines

    return 0;
}
```

> **A very common source of surprise**
>
> Reopening a log file without std::ios::app silently erases everything written to it in a previous run. Deciding between truncate and append upfront avoids losing data that was meant to accumulate over time.

---

## 5. Writing Raw Bytes With write()

write() sends a fixed number of raw bytes to the file with no formatting or conversion. It is the output counterpart to read() from the previous topic and is the right tool for binary data.

```cpp
#include <fstream>
int main() {
    std::ofstream file("data.bin", std::ios::binary);
    if (!file) return 1;

    int value = 12345;
    file.write(reinterpret_cast<const char*>(&value), sizeof(value));
    return 0;
}
```

> **reinterpret_cast here is a narrow exception**
>
> Treating an int's raw memory as a sequence of bytes for a binary write is one of the few places reinterpret_cast is the accepted idiom rather than a warning sign. It is limited entirely to this exact pattern of serializing a value's bytes.

---

## 6. Formatting Numbers While Writing

The same stream manipulators used with std::cout such as std::fixed and std::setprecision work identically on an ofstream since they operate on the stream interface rather than on the console specifically.

```cpp
#include <iostream>
#include <fstream>
#include <iomanip>

int main() {
    std::ofstream file("report.txt");
    if (!file) return 1;

    double average = 87.6666;
    file << std::fixed << std::setprecision(2);
    file << "Average: " << average << std::endl; // Average: 87.67
    return 0;
}
```

---

## 7. Flushing Output Before The Stream Closes

Writes to a file are usually buffered rather than hitting the disk immediately for performance reasons. flush() or std::endl forces any buffered data out right away which matters if another process might read the file before the writing program finishes.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("status.txt");
    if (!file) return 1;

    file << "Processing started";
    file.flush(); // guarantees this is on disk right now, not just buffered

    // ... a long running operation could go here ...

    file << "\nProcessing finished" << std::endl;
    return 0;
}
```

> **std::endl already flushes**
>
> std::endl writes a newline and then flushes the stream in one step. Plain \n is faster when flushing is not needed on every single line since it skips that extra flush.

---

## 8. Closing A File And Reopening For A Different One

Exactly like ifstream calling close() releases the current file so the same stream variable can be reused for a different one without creating a brand new object.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("first.txt");
    file << "content for the first file" << std::endl;
    file.close();

    file.open("second.txt");
    file << "content for the second file" << std::endl;
    return 0;
}
```

---

## 9. Writing A Vector Of Data To A File

A common real world need is dumping the contents of a container out to a file one entry per line. It is a direct combination of a loop and the insertion operator already shown.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <fstream>
int main() {
    std::vector<std::string> names = {"Asha", "Ravi", "Meera"};
    std::ofstream file("names.txt");
    if (!file) return 1;

    for (const auto& name : names) {
        file << name << std::endl;
    }
    return 0;
}
```

---

## 10. A Realistic Worked Example

A small program that appends a timestamped entry to a log file every time it runs shows several pieces from this topic working together. It opens in append mode and writes formatted text and lets RAII close the file automatically.

```cpp
#include <iostream>
#include <string>
#include <fstream>
void logEvent(const std::string& message) {
    std::ofstream file("events.log", std::ios::app);
    if (!file) {
        std::cout << "Could not open log file" << std::endl;
        return;
    }
    file << "[EVENT] " << message << std::endl;
} // file closes automatically here

int main() {
    logEvent("Application started");
    logEvent("User logged in");
    logEvent("Application shutting down");
    std::cout << "Logged three events" << std::endl;
    return 0;
}
```

Each call to logEvent opens the file fresh and writes one line and lets its ofstream go out of scope at the end of the function which closes and flushes the file automatically. Opening in append mode each time means every call adds to the file rather than erasing what earlier calls already wrote.

---

## 11. Writing A Custom Type

Overloading operator<< for a custom class the same way covered under operator overloading earlier in this course means an ofstream can write that type directly with the exact same syntax used for built in types.

```cpp
#include <iostream>
#include <fstream>
struct Point {
    int x, y;
};

std::ostream& operator<<(std::ostream& out, const Point& p) {
    out << "(" << p.x << " " << p.y << ")";
    return out;
}

int main() {
    Point p{3, 4};
    std::ofstream file("point.txt");
    if (!file) return 1;
    file << p << std::endl;
    return 0;
}
```

> **Works for cout too for free**
>
> The overload takes a generic std::ostream& rather than specifically an ofstream. So the exact same operator<< also works for printing a Point to std::cout with no extra code needed.

---

## 12. Checking How Many Bytes Were Actually Written

Unlike read() write() does not offer a direct count of bytes written since it either fully succeeds or puts the stream into a failed state. Checking the stream immediately after a write is how a program confirms it actually went through.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("output.txt");
    if (!file) return 1;

    file << "some data";
    if (!file) {
        std::cout << "Write may have failed" << std::endl;
    } else {
        std::cout << "Write succeeded" << std::endl;
    }
    return 0;
}
```

---

## 13. Writing To Standard Error Style Destinations

ofstream is specifically for files. Writing to the console for errors instead uses std::cerr which is a separate predefined stream that is not buffered the same way std::cout is. That makes it a better fit for messages that need to appear immediately even if the program crashes right after.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("output.txt");
    if (!file) {
        std::cerr << "Fatal: could not open output file" << std::endl;
        return 1;
    }
    return 0;
}
```

> **Not the same job as ofstream**
>
> std::cerr and std::ofstream both write text but they target completely different destinations. This section exists only to draw a clear line between writing diagnostic messages and writing data files.

---

## 14. File Streams And RAII Together

Wrapping a block that uses an ofstream in its own set of braces the way the truncate versus append example did earlier is a deliberate technique for controlling exactly when the file closes rather than waiting until the end of a larger function.

```cpp
#include <iostream>
#include <fstream>
int main() {
    {
        std::ofstream file("early.txt");
        file << "written and closed quickly" << std::endl;
    } // file is definitely closed by this point

    std::cout << "The file has already been closed and flushed" << std::endl;
    return 0;
}
```

---

## 15. A Second Worked Example Serializing A Simple Record

Writing several related fields for a record out to a file in a fixed order sets up naturally for reading them back later with the matching ifstream operations from the previous topic.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
struct Employee {
    std::string name;
    int id;
    double salary;
};

void saveEmployee(const Employee& e, const std::string& path) {
    std::ofstream file(path);
    if (!file) {
        throw std::runtime_error("could not open file for writing employee record");
    }
    file << e.name << "\n" << e.id << "\n" << e.salary << "\n";
}

int main() {
    Employee e{"Asha Verma", 1042, 78500.50};
    saveEmployee(e, "employee.txt");
    std::cout << "Employee record saved" << std::endl;
    return 0;
}
```

Each field is written on its own line in a fixed and known order. An ifstream reading this same file back later can rely on that exact order to reconstruct the record using getline and stream extraction the same way covered in the reading topic.

---

## 16. Common Mistakes

- Forgetting std::ios::app and unintentionally erasing an existing file's content
- Not checking whether the file actually opened before writing to it
- Mixing text writes with binary writes on the same stream without opening it in binary mode
- Assuming data is safely on disk immediately after a write without understanding that streams are buffered
- Using reinterpret_cast casually elsewhere in a codebase after seeing it used for a binary write here
- Writing extremely large amounts of data one small piece at a time instead of batching writes for better performance

---

## 17. Writing To A Path That Includes Directories

ofstream does not create missing parent directories on its own. If the directory portion of a path does not already exist the open will fail even though the filename part looks completely valid.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ofstream file("reports/2026/summary.txt");
    if (!file) {
        std::cout << "Failed, the reports/2026 directory probably does not exist yet" << std::endl;
        return 1;
    }
    return 0;
}
```

> **std::filesystem handles directory creation**
>
> Creating missing directories is the job of std::filesystem::create_directories from a separate header rather than anything ofstream itself provides. That function should run before opening the file if the directory structure cannot be assumed to already exist.

---

## 18. Choosing The Right File Mode

Several file mode flags can be combined to describe exactly how a file should be opened.

| Flag | Effect |
|---|---|
| std::ios::out | Open for writing, this is the default for ofstream |
| std::ios::app | Append to the end instead of truncating existing content |
| std::ios::trunc | Explicitly erase existing content, this is the default without app |
| std::ios::binary | Treat the file as raw bytes rather than text |
| std::ios::ate | Open normally but immediately move the position to the end |

---

## 19. Writing To The Same File From Two Streams

Two separate ofstream objects opened on the same path at the same time will interfere with each other since neither one knows about the other's writes or position. A single stream owned by one part of the program at a time is the safe pattern for a given file.

> **This gets more complicated with multiple threads**
>
> The multithreading module later in this course covers protecting shared resources like a single log file with a mutex when more than one thread might want to write to it at the same time.

Keeping file ownership clear with one stream per file at a time avoids an entire category of bugs that only show up as garbled output under specific timing conditions.

---

## 20. Key Takeaways

- std::ofstream opens a file for writing and reuses the same stream interface as std::cout
- By default writing to an existing file truncates its previous content
- std::ios::app changes that behavior so new writes are appended instead
- write() sends raw bytes for binary data the same way read() receives them
- Stream manipulators like std::fixed and std::setprecision work identically on file streams and on std::cout
- Writes are buffered so flush() or std::endl may be needed before another process reads the file
- An ofstream closes and flushes its file automatically in its destructor thanks to RAII
- close() followed by open() lets the same stream object be reused for a different file
- Combining several file mode flags describes exactly how a file should be opened
- ofstream does not create missing parent directories on its own so the directory structure must already exist
