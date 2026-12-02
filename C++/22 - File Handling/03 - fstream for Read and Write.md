# fstream for Read and Write

*C++ › File Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-22-file-handling/cpp-fstream-for-read-and-write

Sometimes a program needs to both read from and write to the same file such as updating a record in place or reading a value and immediately writing a modified version back. std::fstream is the type built for exactly that combined case.

It is not a completely separate mechanism from ifstream and ofstream. It is built from the same underlying stream machinery and simply combines the reading side and the writing side into one object attached to one file.

---

## 1. What This Topic Means By fstream

fstream stands for file stream without a direction baked into the name the way ifstream and ofstream have. A single fstream object can perform both input and output operations against the same open file depending on which mode flags it was opened with.

---

## 2. Opening For Both Reading And Writing

Unlike ifstream and ofstream which default to one direction each fstream needs its mode explicitly specified as a combination of std::ios::in and std::ios::out.

```cpp
#include <iostream>
#include <fstream>

int main() {
    std::fstream file("data.txt", std::ios::in | std::ios::out);
    if (!file) {
        std::cout << "Failed to open file" << std::endl;
        return 1;
    }
    std::cout << "File opened for both reading and writing" << std::endl;
    return 0;
}
```

> **This mode requires the file to already exist**
>
> std::ios::in combined with std::ios::out does not create a missing file the way plain std::ios::out alone does. Add std::ios::trunc if a brand new empty file should be created instead of requiring one to already be there.

---

## 3. Two Independent Position Markers

An fstream tracks a separate position for reading and a separate position for writing even though both operate on the same underlying file. seekg moves the read position and seekp moves the write position which matches the g for get and p for put naming already hinted at by tellg and tellp.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::fstream file("data.txt", std::ios::in | std::ios::out | std::ios::trunc);
    file << "Hello World";

    file.seekg(0); // move read position back to the start
    std::string firstWord;
    file >> firstWord;
    std::cout << "Read back: " << firstWord << std::endl; // Hello
    return 0;
}
```

> **Why seekg was needed here**
>
> Writing already advanced the write position to the end of what was just written. Without moving the read position back to the start with seekg the next read would try to read from the end of the file where there is nothing left.

![Reading and writing through a single fstream](images/cpp-fstream-for-read-and-write/1789196070357-262105238.png)

*How one fstream tracks independent read and write positions against the same underlying file*

---

## 4. Updating A Value In Place

A common use for fstream is overwriting a specific known position in a file without rewriting the entire thing. This is only possible because both directions share the same stream and the same open file handle.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <iterator>

int main() {
    {
        std::ofstream setup("record.txt");
        setup << "ID:0001,STATUS:pending";
    }

    std::fstream file("record.txt", std::ios::in | std::ios::out);
    if (!file) return 1;

    file.seekp(11); // move the write position to right after "STATUS:"
    file << "done   "; // overwrite in place, padded to match the original length

    file.seekg(0);
    std::string contents((std::istreambuf_iterator<char>(file)),
                          std::istreambuf_iterator<char>());
    std::cout << contents << std::endl;
    return 0;
}
```

> **In place text editing is fragile**
>
> Overwriting text in place only works safely when the replacement is exactly the same length as the original. That is why the example pads done with spaces to match pending's length. Genuinely inserting or removing characters in the middle of a text file requires rewriting the whole file since a file on disk cannot be stretched or shrunk in the middle.

---

## 5. Binary Mode With fstream

Combining in and out with binary mode is the standard way to build something like a simple record based file where fixed size chunks get read and rewritten by position.

```cpp
#include <iostream>
#include <fstream>
struct Record {
    int id;
    double balance;
};

int main() {
    {
        std::ofstream setup("accounts.bin", std::ios::binary);
        Record r{1, 100.0};
        setup.write(reinterpret_cast<const char*>(&r), sizeof(r));
    }

    std::fstream file("accounts.bin", std::ios::in | std::ios::out | std::ios::binary);
    if (!file) return 1;

    Record r;
    file.read(reinterpret_cast<char*>(&r), sizeof(r));
    r.balance += 50.0;

    file.seekp(0);
    file.write(reinterpret_cast<const char*>(&r), sizeof(r));
    std::cout << "Updated balance: " << r.balance << std::endl;
    return 0;
}
```

Fixed size binary records are what makes updating a specific record by seeking straight to its byte offset practical. Variable length text does not offer that since a single change can shift the position of everything after it.

---

## 6. Appending While Also Being Able To Read

std::ios::app can combine with std::ios::in so reads can still happen anywhere in the file while every write is forced to the end regardless of where the write position currently sits.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::fstream file("log.txt", std::ios::in | std::ios::out | std::ios::app);
    if (!file) return 1;

    file << "New entry" << std::endl; // always appended regardless of seekp
    file.seekg(0);
    std::string firstLine;
    std::getline(file, firstLine);
    std::cout << "First line: " << firstLine << std::endl;
    return 0;
}
```

---

## 7. When To Prefer Two Separate Streams Instead

Reading from one file and writing an entirely new output file such as filtering or transforming data is usually clearer with one ifstream and one separate ofstream rather than a single fstream juggling two positions on one file. Reach for fstream specifically when the reading and writing genuinely target the same file.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::ifstream input("input.txt");
    std::ofstream output("output.txt");
    if (!input || !output) return 1;

    std::string line;
    while (std::getline(input, line)) {
        output << line << " [processed]" << std::endl;
    }
    return 0;
}
```

> **Simpler mental model wins here**
>
> Two streams each with one clear job and one position marker are easier to reason about than a single stream juggling two positions whenever the source and destination are actually different files.

---

## 8. A Realistic Worked Example

A small inventory counter that reads a stored count and increments it and writes the new value back to the exact same spot shows fstream doing the job it is specifically good at.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
int readAndIncrementCounter(const std::string& path) {
    std::fstream file(path, std::ios::in | std::ios::out);
    if (!file) {
        throw std::runtime_error("could not open counter file");
    }

    int count = 0;
    file >> count;
    count++;

    file.seekp(0);
    file << count;
    return count;
}

int main() {
    {
        std::ofstream setup("counter.txt");
        setup << 41;
    }

    int updated = readAndIncrementCounter("counter.txt");
    std::cout << "Counter is now " << updated << std::endl;
    return 0;
}
```

This pattern reads the current value and computes the new one and writes it back through the same open file handle without ever closing and reopening the file in between. That single open handle is the entire reason fstream exists instead of just always using two separate streams.

---

## 9. Truncating An Existing File Down To Nothing

Sometimes an fstream needs to start completely fresh even though it also needs read access later in the same block of code. Adding std::ios::trunc to the open flags clears the file immediately while still allowing both directions afterward.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::fstream file("scratch.txt", std::ios::in | std::ios::out | std::ios::trunc);
    if (!file) return 1;

    file << "fresh content";
    file.seekg(0);
    std::string firstWord;
    file >> firstWord;
    std::cout << firstWord << std::endl;
    return 0;
}
```

---

## 10. Checking Whether The File Existed Before Opening It

Since std::ios::in combined with std::ios::out fails on a missing file that failure itself can be used as a signal to decide whether to create a fresh file or continue working with an existing one.

```cpp
#include <iostream>
#include <string>
#include <fstream>
std::fstream openOrCreate(const std::string& path) {
    std::fstream file(path, std::ios::in | std::ios::out);
    if (!file) {
        // did not exist, create it fresh instead
        file.clear();
        file.open(path, std::ios::in | std::ios::out | std::ios::trunc);
    }
    return file;
}

int main() {
    std::fstream file = openOrCreate("maybe_new.txt");
    if (file) {
        std::cout << "File is ready either way" << std::endl;
    }
    return 0;
}
```

> **clear() before the second open attempt**
>
> The first failed open call leaves the stream in a failed state. clear() resets that state so the second open() call actually has a chance to succeed instead of being silently ignored by a stream that already thinks it is broken.

---

## 11. Reading And Writing Structured Records In A Loop

Combining fixed size binary records with a loop that seeks to each one in turn is how a simple flat file database style structure gets built without any external library.

```cpp
#include <iostream>
#include <fstream>
struct Score {
    int playerId;
    int points;
};

int main() {
    {
        std::ofstream setup("scores.bin", std::ios::binary);
        Score scores[3] = {{1, 10}, {2, 20}, {3, 30}};
        setup.write(reinterpret_cast<const char*>(scores), sizeof(scores));
    }

    std::fstream file("scores.bin", std::ios::in | std::ios::out | std::ios::binary);
    if (!file) return 1;

    for (int i = 0; i < 3; i++) {
        Score s;
        file.seekg(i * sizeof(Score));
        file.read(reinterpret_cast<char*>(&s), sizeof(s));
        s.points += 5; // every player gets a bonus

        file.seekp(i * sizeof(Score));
        file.write(reinterpret_cast<const char*>(&s), sizeof(s));
    }
    std::cout << "All scores updated" << std::endl;
    return 0;
}
```

Each record's byte offset is simply its index multiplied by the fixed record size. That direct arithmetic is exactly what makes fixed size binary records so convenient for random access updates compared to text where positions are not predictable in advance.

---

## 12. The Cost Of Repeated Seeking

Every seekg or seekp call has a real cost since it may involve the operating system adjusting the file's internal read and write cursor. Code that processes a file sequentially without jumping around should avoid unnecessary seeks rather than calling them out of habit.

> **Sequential access needs none of this**
>
> The ifstream and ofstream topics covered plenty of code that never called seekg or seekp at all. Reach for repositioning specifically when a task genuinely requires jumping to a known location rather than as a default habit.

---

## 13. Common Mistakes

- Forgetting that std::ios::in combined with std::ios::out requires the file to already exist unless std::ios::trunc is also added
- Not moving the read or write position with seekg or seekp before the next operation and reading from or writing to the wrong spot
- Overwriting text in place with a replacement of a different length which corrupts everything after it
- Reaching for a single fstream when two separate streams for two separate files would have been simpler to reason about
- Mixing text and binary operations on the same fstream without opening it in binary mode

---

## 14. A Second Worked Example A Simple Key Value Store

A tiny fixed width key value file shows fstream handling a slightly larger structured update where finding the right record first requires a scan before the seek and rewrite can happen.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
struct Entry {
    char key[16];
    int value;
};

void updateValue(const std::string& path, const std::string& targetKey, int newValue) {
    std::fstream file(path, std::ios::in | std::ios::out | std::ios::binary);
    if (!file) throw std::runtime_error("could not open store");

    Entry entry;
    int index = 0;
    while (file.read(reinterpret_cast<char*>(&entry), sizeof(entry))) {
        if (targetKey == entry.key) {
            entry.value = newValue;
            file.seekp(index * sizeof(Entry));
            file.write(reinterpret_cast<const char*>(&entry), sizeof(entry));
            return;
        }
        index++;
    }
    throw std::runtime_error("key not found: " + targetKey);
}

int main() {
    {
        std::ofstream setup("store.bin", std::ios::binary);
        Entry entries[2] = {{"alpha", 1}, {"beta", 2}};
        setup.write(reinterpret_cast<const char*>(entries), sizeof(entries));
    }

    updateValue("store.bin", "beta", 99);
    std::cout << "Updated beta" << std::endl;
    return 0;
}
```

The scan reads forward using the same file handle that the eventual write uses. Once the matching key is found the code seeks backward by exactly one record width before overwriting and then returns immediately rather than continuing to scan past the record it already fixed.

---

## 15. Interleaving Reads And Writes On Purpose

A few standard library implementations require a call to seekg or seekp between switching from a read to a write or back again even when the position would not otherwise need to change. Calling seekg with an offset of zero relative to the current position is a no op seek that satisfies this requirement without actually moving anything.

```cpp
#include <iostream>
#include <string>
#include <fstream>
int main() {
    std::fstream file("data.txt", std::ios::in | std::ios::out | std::ios::trunc);
    file << "first";
    file.seekg(0, std::ios::cur); // no op seek, satisfies the switch requirement
    std::string text;
    file >> text;
    std::cout << text << std::endl;
    return 0;
}
```

> **A portability detail worth knowing**
>
> This requirement is easy to miss since some implementations behave correctly without it in casual testing. Adding a harmless seek at the switch point avoids relying on behavior the standard does not actually guarantee everywhere.

---

## 16. fstream Compared To Using Two Separate Streams

| Situation | Better Choice |
|---|---|
| Reading one file and writing a different output file | Separate ifstream and ofstream |
| Updating specific bytes or records within one file | A single fstream |
| A log file that is only ever appended to and never read back | A plain ofstream with std::ios::app |
| A counter or small state file read then rewritten in place | A single fstream |

---

## 17. Exception Safety When Updating A File In Place

A function that reads a value and modifies it and writes it back should think about what happens if an exception fires between the read and the write. A partially completed update can leave a file in a state that is neither the old value nor the new one.

```cpp
#include <iostream>
#include <string>
#include <fstream>
#include <stdexcept>
void safeIncrement(const std::string& path) {
    std::fstream file(path, std::ios::in | std::ios::out);
    if (!file) throw std::runtime_error("could not open file");

    int value;
    file >> value;

    int newValue = value + 1; // any exception here happens before the file is touched again

    file.seekp(0);
    file << newValue;
}

int main() {
    {
        std::ofstream setup("count.txt");
        setup << 5;
    }
    safeIncrement("count.txt");
    std::cout << "Incremented safely" << std::endl;
    return 0;
}
```

> **Compute before you write**
>
> Doing the risky computation entirely between the read and the write leaves nothing left to fail once the write itself begins. That keeps the window where a half completed update could happen as small as possible.

---

## 18. fstream And The RAII Pattern

An fstream closes its file automatically in its destructor exactly like ifstream and ofstream. Every worked example in this topic relies on that behavior implicitly since none of them call close() directly.

```cpp
#include <iostream>
#include <fstream>
void demo() {
    std::fstream file("temp.txt", std::ios::in | std::ios::out | std::ios::trunc);
    file << "content";
} // file automatically closed and flushed right here

int main() {
    demo();
    std::cout << "File was closed automatically" << std::endl;
    return 0;
}
```

> **One more reason to prefer it over manual file handles**
>
> A raw C style FILE* would need an explicit fclose call on every possible exit path. fstream needs none of that bookkeeping since its destructor handles it unconditionally.

Every RAII benefit already covered for ifstream and ofstream applies to fstream without any modification since all three share the same underlying stream base classes.

That shared foundation is exactly why moving between these three types when a program's needs change rarely involves rewriting anything beyond the open call itself.

---

## 19. Key Takeaways

- fstream combines reading and writing into a single stream object attached to one file
- Its mode must explicitly combine std::ios::in and std::ios::out since neither is the default alone
- seekg moves the read position and seekp moves the write position independently of each other
- In place text overwrites only work safely when the replacement is the exact same length as the original
- Fixed size binary records make seeking to a specific record by its byte offset practical
- std::ios::app forces writes to the end of the file regardless of the current write position
- Prefer two separate streams when the source and destination are genuinely different files
- fstream earns its place specifically when a program needs to read and rewrite the same file through one open handle
- An fstream closes and flushes its file automatically in its destructor the same way ifstream and ofstream do
- Compute a risky value before writing it back so the window for a half completed update stays as small as possible
