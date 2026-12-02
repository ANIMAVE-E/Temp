# cerr and clog

*C++ › Input and Output*

Source: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-cerr-and-clog

`cout` is not the only output stream C++ provides. **cerr** and **clog** are two more, both declared in `<iostream>`, and both exist for the same reason: error messages and diagnostics should be kept separate from a program's actual results.  
  
This separation is not a C++ invention. It comes from the operating system, where every process has a standard output and a standard error, and honouring it is what makes a program usable in a pipeline.

---

## 1. Three Streams, Two Destinations

`cout` writes to standard output. `cerr` and `clog` both write to standard error. On a terminal all three look identical, because the terminal shows both destinations in the same window, which is exactly why the distinction is so easy to miss.

![cout writing to standard output while cerr and clog both write to standard error](images/cpp-cerr-and-clog/1785587441375-53789500.png)

*Two destinations, three streams, and on a plain terminal they all look the same.*

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "Result: 42" << endl;          // standard output
    cerr << "Error: file not found" << endl;  // standard error
    clog << "Info: cache warmed" << endl;     // standard error
    return 0;
}
```

---

## 2. The Difference Between cerr and clog

Both go to standard error and they differ in buffering. `cerr` is **unbuffered**, so every character is written the instant you insert it. `clog` is buffered like `cout`, so its output is collected and written in batches.

![cerr writing immediately and surviving a crash, compared with clog buffering and potentially losing output](images/cpp-cerr-and-clog/1785587441377-463755206.png)

*Unbuffered means slower and reliable. Buffered means faster and losable.*

| Stream | Destination | Buffered | Use for |
|---|---|---|---|
| cout | stdout | Yes | The program's actual results |
| cerr | stderr | No | Errors that must not be lost |
| clog | stderr | Yes | Diagnostic logging |

> **Why cerr is unbuffered**
>
> If a program crashes, anything still in a buffer is gone. An error message that never appears is worse than useless, so cerr trades speed for the guarantee that the message reaches the screen before anything else can go wrong.

---

## 3. Why the Separation Matters

The whole point becomes visible the moment output is redirected. A shell can send standard output to one file and standard error to another, which means a program's results can be captured cleanly while its error messages still reach the person running it.

![A shell redirecting standard output to one file and standard error to another, separating results from errors](images/cpp-cerr-and-clog/1785587441378-798449125.png)

*Redirection is where the separation stops being theoretical.*

```cpp
#include <iostream>
using namespace std;

int main() {
    cerr << "Processing started" << endl;

    for (int i = 1; i <= 3; i++) {
        cout << i * i << endl;      // the actual result
    }

    cerr << "Processing finished" << endl;
    return 0;
}
```

Running that program and redirecting only standard output gives a file containing exactly `1`, `4` and `9`, with the progress messages still on screen. If the messages had gone to `cout`, the file would be polluted and unusable as input to anything else.

---

## 4. Choosing the Right Stream

The rule is about the nature of what you are printing rather than how important it feels. Anything another program might want to consume is a result and belongs on `cout`. Anything only a human should see is a diagnostic and belongs on `cerr` or `clog`.

![A decision splitting output into results on cout, errors on cerr and diagnostics on clog](images/cpp-cerr-and-clog/1785587441379-980625422.png)

*Ask who the output is for, not how urgent it is.*

```cpp
#include <iostream>
using namespace std;

int divide(int a, int b) {
    if (b == 0) {
        cerr << "Error: division by zero" << endl;
        return 0;
    }
    clog << "Dividing " << a << " by " << b << endl;
    return a / b;
}

int main() {
    cout << divide(10, 2) << endl;   // 5, the result
    cout << divide(10, 0) << endl;   // 0, with an error on stderr
    return 0;
}
```

---

## 5. Interleaving Can Look Wrong

Because `cout` is buffered and `cerr` is not, messages written to the two streams can appear on screen in an order that does not match the order they were written. This confuses a lot of people the first time they see it.

![Buffered cout output and immediate cerr output mixing on screen in an order that does not match the program](images/cpp-cerr-and-clog/1785587441379-783518195.png)

*The apparent order is a buffering artefact, not a bug in your logic.*

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "one";           // sits in the buffer
    cerr << "two" << endl;   // appears immediately
    cout << "three" << endl; // now the buffer flushes

    // may appear as: two\none three
    return 0;
}
```

If the ordering genuinely matters, flushing `cout` before writing to `cerr` fixes it. In practice it is another reason to keep the two streams for genuinely different kinds of message.

---

## 6. Key Takeaways

- **cerr** and **clog** both write to standard error, while `cout` writes to standard output. On a terminal they look identical, and to a shell they are completely separate.
- **cerr is unbuffered**, so its output survives a crash. **clog is buffered**, so it is faster and can be lost.
- The separation matters for **redirection**, letting results be captured to a file while errors still reach the user.
- Put **results on cout**, **errors on cerr** and **diagnostics on clog**, based on who the output is for.
- Mixed output can appear **out of order** because one stream is buffered and the other is not.

---
