# ifstream and Reading Files

*C++ › File Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-22-file-handling/cpp-ifstream-and-reading-files

Reading data from a file is one of the most common things a real program needs to do whether that file holds configuration settings or user data or the output of some earlier step in a pipeline. std::ifstream is the standard library type built specifically for reading from files on disk.

It reuses the exact same stream interface already familiar from std::cin so most of what already works for reading from the keyboard works the same way for reading from a file.

---

## 1. What This Topic Means By ifstream

ifstream stands for input file stream. It is a class from the fstream header that opens a file for reading and then lets code pull data out of it using the same operators and functions used for any other input stream.

---

## 2. Opening A File

A file can be opened either by passing its path directly to the constructor or by default constructing the stream first and calling open() afterward.

```cpp
#include <iostream>
#include <fstream>

int main() {
    std::ifstream file("data.txt"); // opened immediately by the constructor
    if (!file) {
        std::cout << "Failed to open file" << std::endl;
        return 1;
    }
    std::cout << "File opened successfully" << std::endl;
    return 0;
}
```

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file;
    file.open("data.txt"); // opened later, useful when the path is not known yet
    if (!file.is_open()) {
        std::cout << "Failed to open file" << std::endl;
        return 1;
    }
    std::cout << "File opened successfully" << std::endl;
    return 0;
}
```

---

## 3. Always Check That The Open Succeeded

A missing file or a permissions problem does not throw by default. The stream simply enters a failed state and every read attempted after that quietly does nothing useful. Checking the stream right after opening it is what catches this early.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("does_not_exist.txt");
    if (!file) {
        std::cout << "Could not open the file, stopping here" << std::endl;
        return 1;
    }
    // safe to read from file past this point
    return 0;
}
```

> **The if (!file) check explained**
>
> ifstream defines a conversion that lets it be used directly in a boolean context. It evaluates to false when the stream has entered a failed state such as a file that could not be opened. This is the standard way to check success right after opening.

![Lifecycle of reading a file with ifstream](images/cpp-ifstream-and-reading-files/1789195474324-409329113.png)

*From opening through reading to the file closing automatically when the stream goes out of scope*

---

## 4. Reading Whitespace Separated Values With >>

The extraction operator already familiar from std::cin works the same way on a file stream. It reads one whitespace separated token at a time and automatically converts it to whatever type the target variable is.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("numbers.txt"); // contains: 10 20 30
    if (!file) return 1;

    int a, b, c;
    file >> a >> b >> c;
    std::cout << a + b + c << std::endl; // 60
    return 0;
}
```

---

## 5. Reading An Entire Line With getline

std::getline reads everything up to the next newline character including spaces which >> would otherwise stop at. This is the right tool whenever a line can legitimately contain more than one word.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("names.txt"); // contains lines like: Asha Verma
    if (!file) return 1;

    std::string line;
    std::getline(file, line);
    std::cout << "First line: " << line << std::endl;
    return 0;
}
```

---

## 6. Reading Every Line In A Loop

Placing getline directly inside a while condition is the standard idiom for processing a file one line at a time until it runs out. getline returns the stream itself and a stream converts to false once it fails which happens naturally at end of file.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("names.txt");
    if (!file) return 1;

    std::string line;
    while (std::getline(file, line)) {
        std::cout << "Line: " << line << std::endl;
    }
    return 0;
}
```

> **Why this loop terminates correctly**
>
> getline returns a reference to the stream. That reference converts to false the moment the stream cannot successfully extract another line which happens right when the last line has been consumed. No manual end of file check is needed.

---

## 7. Checking For End Of File Directly

eof() reports whether the stream has hit the end of the file. It is worth understanding but it is rarely the right condition to loop on directly since it only becomes true after a read has already failed trying to go past the end.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("numbers.txt");
    if (!file) return 1;

    int value;
    while (file >> value) { // preferred, checks success of the read itself
        std::cout << value << std::endl;
    }
    if (file.eof()) {
        std::cout << "Reached the end of the file cleanly" << std::endl;
    }
    return 0;
}
```

> **A common bug this avoids**
>
> Writing while (!file.eof()) and reading inside the loop body often processes one extra leftover iteration after the last real value since eof() only becomes true after a read has already failed. Checking the read operation itself as the loop condition avoids that off by one problem entirely.

---

## 8. Reading Raw Bytes With read()

read() pulls a fixed number of raw bytes into a buffer with no parsing or conversion involved. It is the right tool for binary files rather than text files meant to be read as words or lines.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("data.bin", std::ios::binary);
    if (!file) return 1;

    char buffer[4];
    file.read(buffer, sizeof(buffer));
    std::cout << "Bytes actually read: " << file.gcount() << std::endl;
    return 0;
}
```

> **gcount tells you the truth**
>
> read() does not throw if fewer bytes were available than requested. It simply reads as many as it can and puts the stream into a failed state. gcount() reports exactly how many bytes the last unformatted read operation actually managed to read.

---

## 9. Reading The Whole File Into One String

Combining iterators from the stream with a string constructor is the common idiom for slurping a small file entirely into memory in one step. It is often simpler than looping when the whole file needs to be available at once anyway.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <iterator>

int main() {
    std::ifstream file("data.txt");
    if (!file) return 1;

    std::string contents((std::istreambuf_iterator<char>(file)),
                          std::istreambuf_iterator<char>());
    std::cout << "File size: " << contents.size() << " bytes" << std::endl;
    return 0;
}
```

> **Fine for small files only**
>
> Reading an entire file into memory at once is not appropriate for files large enough that they would not comfortably fit in RAM. Line by line or chunk by chunk reading stays the right approach for genuinely large files.

---

## 10. Closing A File Explicitly

An ifstream closes its file automatically in its destructor which is the RAII pattern already covered earlier in this module. Calling close() manually is only needed when a program wants to release the file before the stream variable actually goes out of scope such as right before reopening the same stream for a different file.

```cpp
#include <fstream>
int main() {
    std::ifstream file("first.txt");
    // ... use file ...
    file.close();

    file.open("second.txt"); // same stream object, reused for a different file
    // ... use file again ...
    return 0;
}
```

---

## 11. A Realistic Worked Example

Consider a small program that reads a file of student scores one per line and computes an average while skipping any line that does not parse as a number.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
int main() {
    std::ifstream file("scores.txt"); // one number per line, possibly with bad lines mixed in
    if (!file) {
        std::cout << "Could not open scores.txt" << std::endl;
        return 1;
    }

    std::string line;
    double total = 0;
    int count = 0;
    while (std::getline(file, line)) {
        try {
            double score = std::stod(line);
            total += score;
            count++;
        } catch (const std::invalid_argument&) {
            std::cout << "Skipping bad line: " << line << std::endl;
        }
    }

    if (count > 0) {
        std::cout << "Average: " << (total / count) << std::endl;
    }
    return 0;
}
```

This example combines file reading with the exception handling covered earlier in this module. std::stod throws std::invalid_argument on text that cannot be parsed as a number and the catch block lets the rest of the file keep processing instead of the whole program stopping on one bad line.

---

## 12. Moving The Read Position With seekg

Every ifstream keeps an internal position marker that tracks where the next read will happen. seekg moves that marker directly which is useful for jumping around a file instead of always reading straight through from the beginning.

```cpp
#include <iostream>
#include <fstream>
int main() {
    std::ifstream file("data.txt");
    if (!file) return 1;

    file.seekg(5); // jump to byte offset 5 from the start
    char c;
    file.get(c);
    std::cout << "Character at offset 5: " << c << std::endl;

    file.seekg(0, std::ios::end); // jump to the very end
    std::cout << "File size: " << file.tellg() << std::endl;
    return 0;
}
```

> **tellg reports the current position**
>
> tellg returns the current read position as a number of bytes from the start. Combining seekg to the end with tellg is a common trick for finding a file's total size before reading any of its actual content.

---

## 13. Reading Formatted Numbers Mixed With Text

A line that mixes labels and numbers can still be parsed with >> as long as the exact expected format is read piece by piece in the same order it appears in the file.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("record.txt"); // contains: age: 30
    if (!file) return 1;

    std::string label;
    int age;
    file >> label >> age;
    std::cout << label << " " << age << std::endl;
    return 0;
}
```

---

## 14. Handling A File That Fails Partway Through

Once a formatted read like >> fails on unexpected input the stream enters a failed state and every read after that returns immediately without touching the target variable. clear() resets that failed state so reading can continue past the bad spot.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("mixed.txt"); // contains: 10 oops 20
    if (!file) return 1;

    int value;
    while (file >> value) {
        std::cout << "Read: " << value << std::endl;
    }
    if (file.fail() && !file.eof()) {
        std::cout << "Hit bad input, skipping it" << std::endl;
        file.clear(); // reset the failed state
        std::string skip;
        file >> skip; // consume the bad token
        while (file >> value) {
            std::cout << "Read after recovery: " << value << std::endl;
        }
    }
    return 0;
}
```

> **clear() does not move the position**
>
> clear() only resets the error flags. The read position stays exactly where the failed read left it which is why the example above still has to manually consume the bad token before resuming normal reads.

---

## 15. Reading Comma Or Delimiter Separated Values

std::getline accepts an optional third argument specifying which character marks the end of each field instead of always using a newline. This makes it useful for simple delimiter separated data.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream file("row.csv"); // contains: Asha:30:Engineer
    if (!file) return 1;

    std::string name, ageText, role;
    std::getline(file, name, ':');
    std::getline(file, ageText, ':');
    std::getline(file, role);
    std::cout << name << " is " << ageText << " years old and works as a " << role << std::endl;
    return 0;
}
```

> **Fine for simple cases only**
>
> This approach breaks down quickly for real CSV data that might contain quoted fields with the delimiter character inside them. A dedicated parsing library is worth reaching for once the data gets that complicated.

---

## 16. Opening Multiple Files At Once

Nothing stops a program from having several ifstream objects open at the same time. Each one manages its own independent position and state regardless of how many other files are open alongside it.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream first("a.txt");
    std::ifstream second("b.txt");

    if (!first || !second) {
        std::cout << "One of the files failed to open" << std::endl;
        return 1;
    }

    std::string lineA, lineB;
    std::getline(first, lineA);
    std::getline(second, lineB);
    std::cout << lineA << " | " << lineB << std::endl;
    return 0;
}
```

---

## 17. Why Streams Cannot Be Copied

std::ifstream deletes its copy constructor since a file handle cannot meaningfully be duplicated. A stream can still be moved which transfers ownership of the open file to a new variable using the same move semantics idea covered for other RAII types earlier in this course.

```cpp
#include <iostream>
#include <string>
#include <fstream>
std::ifstream openFile(const std::string& path) {
    std::ifstream file(path);
    return file; // moved out, not copied, this compiles fine
}

int main() {
    std::ifstream f = openFile("data.txt");
    if (f) {
        std::cout << "File is open after being returned from a function" << std::endl;
    }
    return 0;
}
```

---

## 18. Common Mistakes

- Forgetting to check whether the file actually opened before reading from it
- Looping on while (!file.eof()) instead of on the read operation itself which can process one extra leftover iteration
- Using >> to read a line that might contain spaces when getline was needed instead
- Opening a binary file without std::ios::binary on platforms where that distinction matters
- Assuming read() always fills the entire buffer requested instead of checking gcount()
- Reading an enormous file entirely into memory when line by line processing would have been safer

---

## 19. File Stream State Flags

A stream tracks its condition through a small set of flags that can be inspected individually when if (!file) alone is not specific enough.

| Flag Check | Meaning |
|---|---|
| good() | No error flags are set at all, the stream is fully usable |
| eof() | The stream has reached the end of the file |
| fail() | The last operation failed, such as trying to read a number from text that was not numeric |
| bad() | A serious error occurred at a lower level such as a hardware failure or lost connection |

---

## 20. Key Takeaways

- std::ifstream opens a file for reading and reuses the same stream interface as std::cin
- Always check the stream right after opening since a missing file does not throw by default
- The extraction operator reads one whitespace separated token at a time
- getline reads an entire line including spaces and is the right tool whenever a line can contain more than one word
- Loop on the read operation itself rather than on eof() to avoid processing a leftover final iteration
- read() pulls raw bytes for binary data and gcount() reports how many bytes it actually got
- An ifstream closes its file automatically in its destructor thanks to RAII
- close() followed by open() lets the same stream object be reused for a different file
- Combine file reading with try catch when individual lines might fail to parse
