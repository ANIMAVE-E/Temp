# Reading Files

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/reading-files

The File topic covered how to represent and locate a path, but a File object never touches the bytes stored there. Actually pulling text out of a file is the job of a different set of classes.  
This topic covers the classic FileReader and FileInputStream classes, the try-with-resources syntax that closes them safely, and the modern, simpler java.nio.file.Files helper methods most Java code reaches for today.

---

## 1. From a Path to Its Contents

A **File** object only describes a location. To actually read what is stored there, Java opens a **stream**, an object connected to the underlying data source that content flows through one piece at a time.  
Two classic stream classes cover file reading: **FileReader**, which reads **characters** and is meant for text, and **FileInputStream**, which reads raw **bytes** and is meant for anything else, images, audio, or arbitrary binary data.

![FileReader reads characters for text files, FileInputStream reads raw bytes for any file type](images/reading-files/1784304601368-100616122.png)

*Text files still ultimately live on disk as bytes, FileReader adds the decoding step from bytes to characters on top.*

---

## 2. FileReader and FileInputStream, the Classic Approach

FileReader's core method is **read()**, which returns the next character as an int, or **-1** once the file is exhausted. Reading one character at a time like this is simple but slow for anything beyond a tiny file, which is exactly the gap BufferedReader, covered in an earlier module, was built to close.

```java
import java.io.FileReader;
import java.io.IOException;

public class ClassicRead {
    public static void main(String[] args) throws IOException {
        FileReader reader = new FileReader("notes.txt");
        int ch;
        while ((ch = reader.read()) != -1) {
            System.out.print((char) ch);
        }
        reader.close();
    }
}
```

FileInputStream works the same way but at the byte level, its read() returns the next byte as an int, or -1 at end of file. It is the right tool whenever the data is not text at all, or when a program needs exact control over raw bytes.

```java
import java.io.FileInputStream;
import java.io.IOException;

public class RawBytes {
    public static void main(String[] args) throws IOException {
        FileInputStream in = new FileInputStream("photo.png");
        byte[] buffer = new byte[1024];
        int bytesRead = in.read(buffer);
        System.out.println("Read " + bytesRead + " bytes");
        in.close();
    }
}
```

> **Both throw FileNotFoundException**
>
> Constructing a FileReader or FileInputStream for a path that does not exist throws FileNotFoundException immediately, before any reading happens. FileNotFoundException is itself a subclass of IOException, so catching IOException still handles it.

---

## 3. try-with-resources, Closing Streams Automatically

Every open stream holds a real operating system resource, a file handle, that must eventually be released with **close()**. Forgetting to close a stream, or skipping it because an exception jumped past the close call, leaks that handle for as long as the program keeps running.

**try-with-resources** solves this by declaring the resource directly inside the try statement's parentheses. Any object implementing **AutoCloseable**, which includes every stream and reader class in this module, gets its close() called automatically when the block ends, whether it finished normally or exited through an exception.

![A resource declared inside try parentheses is closed automatically, whether the block finishes normally or throws](images/reading-files/1784304603253-230067868.png)

*This replaces a manual close() call in a finally block with something the compiler guarantees runs.*

```java
import java.io.FileReader;
import java.io.IOException;

public class SafeRead {
    public static void main(String[] args) throws IOException {
        try (FileReader reader = new FileReader("notes.txt")) {
            int ch;
            while ((ch = reader.read()) != -1) {
                System.out.print((char) ch);
            }
        }
        // reader.close() has already run here, even if read() had thrown
    }
}
```

> **Prefer try-with-resources over a manual close**
>
> A manual close() call placed after the reading code never runs if an exception is thrown first, and a close() call inside a finally block works but is verbose and easy to get wrong. try-with-resources is the accepted default for any stream, reader, or writer from this point in the module onward.

---

## 4. The Modern Way, Files.readAllLines and Files.readString

For most everyday reading tasks, **java.nio.file.Files** offers static helper methods that skip the manual loop entirely. **Files.readString(path)** reads an entire file into one String in a single call, decoding it using **UTF_8**. **Files.readAllLines(path)** reads the whole file into a List of String, one entry per line.

Both methods take a **Path** rather than a filename string or a File, Path is the modern replacement for File covered in full in the NIO topic that closes out this module. For now, **Path.of("notes.txt")** is enough to build one.

![Files.readString returns the whole file as one String, Files.readAllLines returns a List of one String per line](images/reading-files/1784304604966-785460820.png)

*Both calls open the file, read everything, and close it again internally, no manual stream management required.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;

public class ReadWholeFile {
    public static void main(String[] args) throws IOException {
        String content = Files.readString(Path.of("notes.txt"));
        System.out.println(content);
    }
}
```

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.io.IOException;

public class ReadLineByLine {
    public static void main(String[] args) throws IOException {
        List<String> lines = Files.readAllLines(Path.of("notes.txt"));
        for (String line : lines) {
            System.out.println(line);
        }
    }
}
```

| Aspect | FileReader / FileInputStream | Files.readString / readAllLines |
|---|---|---|
| Package | java.io | java.nio.file |
| Manual loop needed | Yes, read one char or byte at a time | No, one call returns everything |
| Encoding | Platform default unless specified | Always UTF_8 for readString |
| Best for | Very large files, streaming line by line | Small to medium files read in one shot |

---

## 5. Reading Large Files Without Loading Everything

Files.readAllLines and Files.readString both load the **entire file into memory** before returning, which is fine for typical text files but wasteful, or outright impossible, for something like a multi gigabyte log file.

For that case, **Files.newBufferedReader(path)** gives back a real, standard BufferedReader, the same class introduced earlier in the course, connected straight to the given Path. Lines can then be read and processed one at a time, keeping memory use flat no matter how large the file is.

![Files.newBufferedReader hands back a standard BufferedReader wired to a Path](images/reading-files/1784304606754-896100055.png)

*It is the same readLine based pattern from the BufferedReader topic, just constructed the modern, Path based way.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.BufferedReader;
import java.io.IOException;

public class StreamLargeFile {
    public static void main(String[] args) throws IOException {
        Path path = Path.of("large-log.txt");
        try (BufferedReader reader = Files.newBufferedReader(path)) {
            String line;
            while ((line = reader.readLine()) != null) {
                if (line.contains("ERROR")) {
                    System.out.println(line);
                }
            }
        }
    }
}
```

> **Files.readAllLines throws NoSuchFileException**
>
> Unlike FileReader's FileNotFoundException, Files methods throw NoSuchFileException when the path does not exist. It is also a subclass of IOException, so the same catch block handles either style of missing file failure.

![A decision guide for picking readString, readAllLines, or newBufferedReader based on what the task actually needs](images/reading-files/1784304608793-542210895.png)

*All three sit on top of the same underlying file access, the right choice depends only on how the result will be used.*

---

## 6. A Complete Example

A small program that reads a text file with Files.readAllLines, then reports the total number of lines and words, the kind of quick text processing task this API handles well.

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.io.IOException;

public class WordCount {
    public static void main(String[] args) throws IOException {
        Path path = Path.of("notes.txt");
        List<String> lines = Files.readAllLines(path);

        int wordCount = 0;
        for (String line : lines) {
            String trimmed = line.trim();
            if (!trimmed.isEmpty()) {
                wordCount += trimmed.split("\\s+").length;
            }
        }

        System.out.println("Lines: " + lines.size());
        System.out.println("Words: " + wordCount);
    }
}
```

---

## 7. Key Takeaways

- **FileReader** reads characters for text and **FileInputStream** reads raw bytes for anything else, both operate one char or byte at a time unless wrapped in a buffer.
- **try-with-resources** closes any AutoCloseable resource automatically when a block ends, even through an exception, and should be the default for every stream, reader, or writer.
- **Files.readString(path)** returns an entire file as one UTF_8 decoded String in a single call.
- **Files.readAllLines(path)** returns a List of String, one per line, both readString and readAllLines load the whole file into memory.
- **Files.newBufferedReader(path)** gives a standard, line by line BufferedReader for files too large to load entirely at once.
- Files methods throw **NoSuchFileException** for a missing path, while the classic FileReader and FileInputStream constructors throw **FileNotFoundException**, both are IOException subclasses.
