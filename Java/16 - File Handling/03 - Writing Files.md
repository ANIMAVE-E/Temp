# Writing Files

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/writing-files

Reading Files covered pulling content out of a file, this topic covers the other direction, putting content into one. The same split applies here too, a classic stream based approach and a modern, simpler java.nio.file.Files approach.  
It also covers a choice that reading never had to make, whether a write should erase what was already there or add onto the end of it.

---

## 1. FileWriter and FileOutputStream, the Classic Approach

**FileWriter** writes characters and is meant for text, its counterpart **FileOutputStream** writes raw bytes and is meant for anything else. Both live in java.io and mirror FileReader and FileInputStream from the previous topic exactly, just moving data in the opposite direction.

Calling **write()** sends data toward the file, but a stream still needs to be closed before the program can be confident everything actually landed on disk, closing is covered in its own section below.

![FileWriter sends characters to disk, FileOutputStream sends raw bytes, both eventually land in the same underlying file](images/writing-files/1784304710278-518486177.png)

*The split between character based and byte based writing exactly matches the read side from the previous topic.*

```java
import java.io.FileWriter;
import java.io.IOException;

public class ClassicWrite {
    public static void main(String[] args) throws IOException {
        FileWriter writer = new FileWriter("output.txt");
        writer.write("First line\n");
        writer.write("Second line\n");
        writer.close();
    }
}
```

```java
import java.io.FileOutputStream;
import java.io.IOException;

public class RawBytesWrite {
    public static void main(String[] args) throws IOException {
        FileOutputStream out = new FileOutputStream("data.bin");
        byte[] data = { 72, 101, 108, 108, 111 };
        out.write(data);
        out.close();
    }
}
```

---

## 2. Append versus Overwrite Mode

By default, opening a file for writing **erases whatever was already there**. FileWriter and FileOutputStream both accept a second boolean constructor argument, when set to true the file is opened in **append mode** instead, and new writes are added after the existing content rather than replacing it.

![The default constructor overwrites existing content, passing true as a second argument switches to append mode](images/writing-files/1784304712170-697039127.png)

*This one boolean is the single most consequential decision when opening a file for writing.*

```java
import java.io.FileWriter;
import java.io.IOException;

public class AppendLog {
    public static void main(String[] args) throws IOException {
        FileWriter writer = new FileWriter("log.txt", true);
        writer.write("New event recorded\n");
        writer.close();
    }
}
```

> **Overwrite mode is the default for a reason**
>
> Most programs that write a file are producing a fresh result, a report, an export, a save file, so overwriting is the sensible default. Append mode is the exception, reached for deliberately for things like log files where every past entry needs to survive.

---

## 3. try-with-resources for Writers

The same **try-with-resources** pattern introduced in Reading Files applies here, and matters even more on the write side. A stream that is never closed can leave data sitting unflushed, meaning it was handed to the writer but never actually pushed out to the disk.

![Declaring the writer in the try parentheses guarantees close is called, which flushes pending data before releasing the file](images/writing-files/1784304713887-324979591.png)

*close() implicitly calls flush() first, so try-with-resources protects against both a leaked handle and lost, unflushed data.*

```java
import java.io.FileWriter;
import java.io.IOException;

public class SafeWrite {
    public static void main(String[] args) throws IOException {
        try (FileWriter writer = new FileWriter("output.txt")) {
            writer.write("Saved safely\n");
        }
        // writer.close() has already run here, even if write() had thrown
    }
}
```

> **Every write() call reaches the operating system individually**
>
> Neither FileWriter nor FileOutputStream batches writes in memory on its own, each call to write() is its own trip to the OS. The next topic, BufferedWriter, wraps a Writer to batch those calls together, which matters a lot once a program is writing many small pieces of text in a loop.

---

## 4. The Modern Way, Files.write and Files.writeString

Just as Files.readString and Files.readAllLines simplified reading, **Files.writeString(path, text)** and **Files.write(path, byteArray)** write an entire file in a single call, no explicit stream, no manual close.

By default these methods behave like the overwrite mode above, if the file exists its content is replaced, if it does not exist it is created. Both open, write, and close the file internally as part of the one call.

![Files.writeString and Files.write each create or overwrite a file in one call, no manual stream setup required](images/writing-files/1784304715524-668879663.png)

*This is the version most new code reaches for first, falling back to FileWriter or a buffered writer only when there is a specific reason to.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;

public class ModernWrite {
    public static void main(String[] args) throws IOException {
        Path path = Path.of("output.txt");
        Files.writeString(path, "Hello, file!\n");
    }
}
```

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;

public class WriteBytes {
    public static void main(String[] args) throws IOException {
        byte[] data = "raw content".getBytes();
        Files.write(Path.of("data.bin"), data);
    }
}
```

---

## 5. Controlling Append with StandardOpenOption

Files.writeString and Files.write both accept optional **StandardOpenOption** values as trailing arguments, which control exactly how the file is opened. Passing **StandardOpenOption.APPEND** switches from the default overwrite behavior to append mode, the NIO equivalent of the boolean flag on FileWriter's constructor.

![Without options Files.writeString overwrites the file, StandardOpenOption.APPEND switches it to append mode](images/writing-files/1784304717179-49825902.png)

*The default combination is effectively CREATE plus TRUNCATE_EXISTING, matching what most callers expect without having to think about it.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.io.IOException;

public class AppendModern {
    public static void main(String[] args) throws IOException {
        Path path = Path.of("output.txt");
        Files.writeString(path, "Appended by NIO\n", StandardOpenOption.APPEND);
    }
}
```

| Aspect | FileWriter / FileOutputStream | Files.write / writeString |
|---|---|---|
| Package | java.io | java.nio.file |
| Setup needed | Construct, write, then close manually or via try-with-resources | One static call handles everything |
| Append control | Second boolean constructor argument | StandardOpenOption.APPEND argument |
| Best for | Writing incrementally across many calls | Writing a complete, already built piece of content at once |

---

## 6. A Complete Example

A small program that appends a timestamped entry to a log file each time it runs, using the modern Files API with append mode explicitly requested.

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.time.LocalDateTime;
import java.io.IOException;

public class AppendLogEntry {
    public static void main(String[] args) throws IOException {
        Path logPath = Path.of("activity.log");

        if (!Files.exists(logPath)) {
            Files.writeString(logPath, "Log started\n");
        }

        String entry = LocalDateTime.now() + " - user logged in\n";
        Files.writeString(logPath, entry, StandardOpenOption.APPEND);

        System.out.println("Log entry saved.");
    }
}
```

---

## 7. Key Takeaways

- **FileWriter** writes characters and **FileOutputStream** writes raw bytes, both mirror the reading classes from the previous topic in reverse.
- Writing to a file **overwrites** existing content by default, a second boolean constructor argument, true, switches FileWriter and FileOutputStream to append mode.
- **try-with-resources** matters even more for writers since close() flushes pending, unwritten data before releasing the file.
- **Files.writeString(path, text)** and **Files.write(path, bytes)** write a whole file in one call, overwriting by default.
- Passing **StandardOpenOption.APPEND** to a Files write method is the NIO equivalent of FileWriter's boolean append flag.
- Neither FileWriter nor Files.writeString batches many small writes in memory, that is exactly what BufferedWriter, covered next, is built for.
