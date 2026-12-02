# BufferedWriter

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/bufferedwriter

Writing Files showed that neither FileWriter nor Files.writeString batches many small writes together, every call to write() is its own trip to the operating system. **java.io.BufferedWriter** closes that gap on the write side, the same way BufferedReader closes it on the read side.  
This topic covers wrapping a Writer with BufferedWriter, the newLine() method, and why batching writes in memory before touching the disk matters for performance.

---

## 1. Why Buffering Writes Matters

A plain FileWriter sends data toward the operating system on every single call to write(), even if that call is just a few characters. Each of those trips has real, fixed overhead, so a loop that calls write() thousands of times pays that overhead thousands of times over.

**BufferedWriter** collects everything passed to write() into an in memory buffer first, and only pushes that buffer out to the underlying Writer once it fills up or is explicitly flushed. The result is far fewer, much larger trips to the operating system instead of many tiny ones.

![Unbuffered writes make one OS trip per call, buffered writes collect data in memory and flush in a handful of larger trips](images/bufferedwriter/1784304804438-748032444.png)

*The total amount of data written is identical either way, only the number of trips to the operating system changes.*

---

## 2. Wrapping a Writer with BufferedWriter

BufferedWriter does not write to a file directly, exactly like BufferedReader it **wraps another Writer** and adds buffering on top of it. In practice that wrapped Writer is almost always a FileWriter, giving a buffered path straight to a file.

![BufferedWriter wraps a FileWriter, filling an internal buffer before that buffer is flushed to the file](images/bufferedwriter/1784304806210-168588882.png)

*This is the same wrapping pattern BufferedReader uses around InputStreamReader, just running in the opposite direction.*

```java
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

public class BufferedWriterSetup {
    public static void main(String[] args) throws IOException {
        BufferedWriter writer = new BufferedWriter(new FileWriter("output.txt"));
        writer.write("Buffered and ready");
        writer.close();
    }
}
```

> **The same wrapping idea as BufferedReader**
>
> BufferedReader wraps an InputStreamReader to buffer reads, BufferedWriter wraps a Writer to buffer writes. Once that read side pattern is familiar, the write side reads almost identically, just flowing in the opposite direction.

---

## 3. write() and newLine()

BufferedWriter's **write()** works like any other Writer's, it accepts a String, a char array, or a single character. On top of that it adds **newLine()**, a method with no equivalent on plain FileWriter, which writes a line separator appropriate for whatever platform the program is running on.

Hardcoding a line feed character into a string works on Linux and macOS, but Windows traditionally expects a carriage return followed by a line feed. newLine() writes whichever one is correct automatically, using the value of **System.lineSeparator()** internally.

![newLine writes the platform correct line separator, a line feed on Linux and macOS, a carriage return plus line feed on Windows](images/bufferedwriter/1784304807708-947808910.png)

*Using newLine instead of a hardcoded escape sequence keeps output files correct across operating systems.*

```java
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

public class WriteLines {
    public static void main(String[] args) throws IOException {
        try (BufferedWriter writer = new BufferedWriter(new FileWriter("output.txt"))) {
            writer.write("First line");
            writer.newLine();
            writer.write("Second line");
            writer.newLine();
        }
    }
}
```

---

## 4. Flushing and Closing

Because BufferedWriter holds data in memory before it reaches disk, that data is not actually saved until the buffer is emptied. **flush()** forces the current buffer contents out to the wrapped Writer immediately, while leaving the stream open for more writes.

**close()** does everything flush() does, and then releases the underlying file resource, which is why try-with-resources, introduced in the previous two topics, remains the safest way to use a BufferedWriter, it guarantees that final flush happens even if an exception is thrown partway through.

![flush pushes the buffer to disk but keeps the stream open, close flushes first and then releases the stream entirely](images/bufferedwriter/1784304809232-724505708.png)

*A BufferedWriter that is never closed or flushed can lose data that was written but never actually reached the disk.*

```java
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

public class ManualFlush {
    public static void main(String[] args) throws IOException {
        try (BufferedWriter writer = new BufferedWriter(new FileWriter("output.txt"))) {
            writer.write("Important data");
            writer.flush();
            writer.write("More data");
        }
    }
}
```

> **A missing close can silently lose data**
>
> If a program crashes or is killed before a BufferedWriter is closed, whatever is still sitting in the buffer may never reach the disk. This is exactly the failure mode try-with-resources is designed to prevent, always prefer it over a bare, manually closed BufferedWriter.

---

## 5. BufferedWriter versus Direct Writes

Just as BufferedReader is the read side answer to Scanner's overhead on large input, BufferedWriter is the write side answer to the per call cost of a plain FileWriter. The two classes are a matched pair, one buffers input, the other buffers output.

![BufferedReader buffers reads and BufferedWriter buffers writes, both wrap a plain stream to reduce trips to the operating system](images/bufferedwriter/1784304810719-995750512.png)

*Recognizing this symmetry makes both classes easier to remember, they solve the same problem on opposite sides of a program.*

| Aspect | FileWriter alone | BufferedWriter wrapping FileWriter |
|---|---|---|
| Buffering | None, every write() reaches the OS | Writes accumulate in memory first |
| newLine() method | Not available | Available, platform correct line separator |
| Best for | A single, small write | Many writes in a loop, especially line by line output |
| Must still be closed | Yes | Yes, closing also flushes the buffer |

---

## 6. A Complete Example

A small program that writes a thousand numbered lines to a file. Doing this with a plain FileWriter would mean a thousand separate trips to the operating system, wrapping it in a BufferedWriter collapses that down to a handful.

```java
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

public class WriteManyLines {
    public static void main(String[] args) throws IOException {
        try (BufferedWriter writer = new BufferedWriter(new FileWriter("numbers.txt"))) {
            for (int i = 1; i <= 1000; i++) {
                writer.write("Line " + i);
                writer.newLine();
            }
        }
        System.out.println("Wrote 1000 lines.");
    }
}
```

---

## 7. Key Takeaways

- **BufferedWriter** wraps another Writer, almost always a FileWriter, and collects writes in an in memory buffer instead of sending each one straight to the OS.
- **newLine()** writes the platform correct line separator, using System.lineSeparator() internally, rather than a hardcoded escape sequence.
- **flush()** pushes the current buffer to disk while keeping the stream open, **close()** flushes and then releases the stream, both matter for making sure data is not lost.
- BufferedWriter is the write side mirror of BufferedReader, both exist to reduce the number of trips to the operating system.
- Buffering matters most when a program performs many small writes in a loop, a single large write sees little benefit from it.
- try-with-resources remains the safest way to use a BufferedWriter, since it guarantees the final flush happens even when an exception interrupts the write loop.
