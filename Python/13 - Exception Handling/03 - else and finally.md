# else and finally

*Python › Exception Handling*

Source: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-else-and-finally

You now know try and except thoroughly. This topic completes the full structure with two more genuinely useful pieces, else, which runs only if the try block genuinely succeeded with no error, and finally, which runs genuinely no matter what happened, success or failure.

finally, in particular, is exactly the tool for genuinely essential cleanup, closing a file or a network connection, that must happen regardless of whether everything went smoothly or something failed along the way.

![else and finally, success-only code and always-run cleanup, completing the try-except structure](images/python-else-and-finally/1786102763271-607524555.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer connecting to a database needed to genuinely guarantee the connection was closed properly, whether the actual query succeeded or failed with an error. Placing connection.close() inside a finally block guaranteed it genuinely ran every single time, success or failure, preventing a real, serious resource leak that could eventually exhaust the database's available connections.

### 1.2 The business problem

> **The business problem**
>
> Some cleanup, closing a file, releasing a connection, genuinely must happen no matter what, and placing it only after the try block risks it being skipped entirely if an error was genuinely raised and never reached that point.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> finally guarantees genuinely essential cleanup code runs no matter what happened, exactly the database connection closing in this topic's real-life example, while else runs code specifically only when nothing went wrong.

---

## 2. Core Concepts

### 2.1 else, runs only on genuine success

An else block, placed after every except block, runs genuinely only if the try block completed with absolutely no error at all, useful for code that should not run if the risky operation genuinely failed.

### 2.2 finally, runs genuinely always

A finally block runs genuinely no matter what happened, whether the try succeeded, an except caught an error, or even if the error was never caught at all, exactly this topic's database cleanup example.

### 2.3 The full structure, try-except-else-finally

All four pieces can genuinely be combined together, try for the risky code, except for handling failure, else for success-only code, and finally for genuinely unconditional cleanup.

### 2.4 finally runs even if you return early

Even if a function genuinely returns from inside a try or except block, from Module 7, the finally block still runs before the function genuinely exits, a real, important guarantee.

| Block | Runs When |
|---|---|
| else | Only if try genuinely succeeded, no error at all |
| finally | Genuinely always, success, failure, or even a return |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using else and finally correctly**
>
> Write your try and except blocks exactly as this module has already covered.Add else for code that should run genuinely only on success.Add finally for genuinely essential cleanup that must always happen.Trust finally to run even if the function returns early from inside try or except.

![The try block succeeding runs else, while try or except finishing either way always runs finally](images/python-else-and-finally/1786102766248-98500242.png)

---

## 4. Architecture & System Design

### 4.1 finally as a genuine resource safety guarantee

finally is exactly the mechanism Python provides for guaranteeing genuinely essential cleanup, closing files, releasing connections, or resetting state, happens reliably regardless of whatever else occurs during the risky operation.

---

## 5. Examples

### 5.1 A simple example

Using else to print a success message only when a conversion genuinely worked.

### 5.2 A slightly bigger example

The database connection cleanup from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A file processing script uses finally to guarantee a genuinely opened file handle is always closed, whether reading its contents succeeded or a genuine error occurred partway through, preventing the file from being left open and potentially locked or corrupted.

---

## 6. Code Implementation

Here is the database connection cleanup example from this topic, worked out fully in code.

```python
class FakeConnection:
    def query(self, value):
        if value < 0:
            raise ValueError("Cannot query a negative value")
        return f"Result for {value}"

    def close(self):
        print("Connection closed")

def run_query(value):
    connection = FakeConnection()
    try:
        result = connection.query(value)
    except ValueError as e:
        print(f"Query failed: {e}")
    else:
        print(f"Query succeeded: {result}")
    finally:
        connection.close()

run_query(10)
run_query(-5)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, else and finally are core built-in Python keywords.
- Context managers, previewed in the final topic of this module, offering an even cleaner alternative to manual finally-based cleanup.
- Module 18's file handling, where finally-based or context-manager-based cleanup is genuinely essential.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees genuinely essential cleanup happens no matter what, exactly this topic's database example.
- else keeps success-only code genuinely separate and clear from the risky try block itself.
- Works reliably even with an early return, from Module 7, inside try or except.

### 8.2 Limitations

- Adds genuine structural complexity to a function, worth using specifically when the guarantee is truly needed.
- A finally block that itself raises an error can genuinely mask the original exception, a subtle, real edge case.

### 8.3 Alternatives to consider

For genuinely common cleanup patterns like file handling, the with statement and context managers, previewed in the final topic of this module, offer a cleaner, less manual alternative to finally.

---

## 9. Best Practices

- Use finally specifically for genuinely essential cleanup that must always happen, regardless of outcome.
- Use else for code that should genuinely only run after a confirmed success, keeping it clearly separate from the risky code.
- Prefer context managers, previewed in the next topic, over manual finally-based cleanup where genuinely available.

---

## 10. Real Company Usage

Database and network client libraries, exactly this topic's core example, rely on finally, or the context manager pattern it underlies, to guarantee connections are genuinely always released properly.

File processing tools, exactly this topic's production example, use finally to guarantee a file handle is genuinely closed regardless of whether reading it succeeded.

Financial transaction systems commonly use finally to guarantee a genuine rollback or cleanup step always executes, even if the transaction itself failed partway through.

---

## 11. Hands-on Project

Let us build a small program simulating a file processing task, using else and finally together to handle success and guarantee cleanup correctly.

```python
def process_file(filename, content):
    print(f"Opening {filename}...")
    try:
        if not content:
            raise ValueError("File is empty")
        word_count = len(content.split())
    except ValueError as e:
        print(f"Cannot process: {e}")
    else:
        print(f"Successfully processed {filename}: {word_count} words")
    finally:
        print(f"Closing {filename}\n")

process_file("report.txt", "This is a genuinely useful report with several words")
process_file("empty.txt", "")
```

Run this program and notice how "Closing" genuinely prints for both files, success and failure alike, while the word count success message only prints for the genuinely valid file, exactly the reliable, guaranteed cleanup and success-specific behavior this topic's else and finally blocks establish together.

---

## 12. Production Tips & Debugging

- Use finally specifically for cleanup that genuinely must happen no matter what the outcome was.
- Keep else for genuinely success-only code, avoiding placing it accidentally inside the try block itself.
- Consider context managers, from the next topic, for the most common cleanup patterns instead of manual finally blocks.

> **Common mistake**
>
> Placing cleanup code directly after the entire try-except structure instead of inside finally, then discovering it never actually runs when an exception is genuinely raised and not caught by any except block, since code after the whole structure is skipped entirely in that specific case.

---

## 13. Summary

finally guarantees genuinely essential cleanup code runs no matter what happened, exactly the database connection closing in this topic's real-life example, while else runs code specifically only when nothing went wrong.

- else runs only on a genuine, error-free success, finally runs genuinely always, regardless of outcome.
- finally even runs correctly through an early return, from Module 7, inside try or except.
- The next topic covers raising exceptions yourself, letting your own code deliberately signal that something has genuinely gone wrong.
