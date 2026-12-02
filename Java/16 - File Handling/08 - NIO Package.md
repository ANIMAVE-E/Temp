# NIO Package

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/nio-package

This module opened with java.io.File, representing a path and performing basic filesystem operations on it. **java.nio.file**, commonly called NIO.2, is the modern replacement for that same job, built around an immutable Path type and a separate Files utility class with a far richer set of operations.  
This closing topic covers Path, the common Files static methods, how NIO.2 compares to the original File class, and why it is generally the preferred choice for new Java code today.

---

## 1. From File to Path, Why NIO.2 Exists

java.io.File dates back to Java's very first release and shows its age in a few real ways. Operations like delete() and mkdir() report failure as a plain **boolean**, with no information about what actually went wrong, was the path missing, was permission denied, was the directory not empty. File also has only limited support for symbolic links and offers no built in way to recursively walk a directory tree.

**java.nio.file**, introduced in Java 7 under the name NIO.2, was designed specifically to fix these gaps. It splits the old File class's two jobs, representing a path and acting on that path, into two separate types, and it reports failures as specific, named exceptions instead of a bare false.

![File reports failure as a plain boolean with no explanation, NIO.2 throws specific exceptions that name what went wrong](images/nio-package/1784305158271-832338518.png)

*This single difference makes NIO.2 code far easier to debug when a filesystem operation does not succeed.*

---

## 2. Path, the Modern Replacement for File

**Path** represents a location, exactly the role File played, but as an **immutable** value type with no filesystem operations of its own. The most common way to build one is **Path.of(...)**, which accepts one or more path segments and joins them using the correct platform separator automatically.

Path.of() was added in Java 11 as a shorter convenience form, the older **Paths.get(...)** from the original Java 7 NIO.2 release does exactly the same thing and still appears constantly in existing code.

![Path.of joins multiple segments into one immutable Path, with methods to pull out its file name or parent](images/nio-package/1784305160078-701248595.png)

*A Path never changes after creation, any transformation like resolving a child path returns a brand new Path instead.*

```java
import java.nio.file.Path;

public class PathBasics {
    public static void main(String[] args) {
        Path path = Path.of("reports", "2026", "summary.txt");
        System.out.println(path);
        System.out.println("File name: " + path.getFileName());
        System.out.println("Parent: " + path.getParent());
    }
}
```

> **Path.of and Paths.get are equivalent**
>
> Path.of(...) is simply a newer, shorter way to call the same functionality Paths.get(...) has provided since Java 7. Either is correct, Path.of is generally preferred in code written for Java 11 or later.

---

## 3. Path versus File

The biggest structural difference between the two APIs is where responsibility lives. **File** bundles path representation and disk operations into one class, delete(), mkdir(), and exists() are all instance methods on File itself. **Path** only represents a location, actually touching the disk is the job of a separate class, **Files**, whose methods take a Path as an argument.

![File combines representing a path and acting on it in one class, NIO.2 separates that into Path plus a stateless Files utility class](images/nio-package/1784305161501-930394356.png)

*This separation keeps Path a simple, immutable value while Files can grow a much larger set of operations without bloating Path itself.*

| Aspect | java.io.File | java.nio.file.Path |
|---|---|---|
| Introduced | Java 1.0 | Java 7, as part of NIO.2 |
| Role | Represents a path and performs operations on it | Represents a path only, immutable value type |
| Filesystem operations | Instance methods, like delete() and mkdir() | Static methods on the separate Files class |
| Failure reporting | Boolean return values, often silent | Specific checked exceptions naming the failure |
| Recursive directory traversal | Not built in | Files.walk() provides it directly |

---

## 4. Common Files Static Methods

Files packs the operations that used to live on File, plus several new ones, into a single utility class. **Files.exists(path)** and **Files.isDirectory(path)** mirror the checks from the File Class topic, while **Files.copy**, **Files.move**, and **Files.delete** cover operations File never had in one clean, consistent form.

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.io.IOException;

public class FilesOperations {
    public static void main(String[] args) throws IOException {
        Path source = Path.of("draft.txt");
        Path backup = Path.of("backup/draft.txt");

        if (Files.exists(source)) {
            Files.copy(source, backup, StandardCopyOption.REPLACE_EXISTING);
            Files.move(source, Path.of("final.txt"), StandardCopyOption.REPLACE_EXISTING);
        }
    }
}
```

| Method | What it does |
|---|---|
| Files.exists(path) | Reports whether something currently exists at the path |
| Files.copy(source, target, options) | Copies a file to a new location |
| Files.move(source, target, options) | Moves, or renames, a file to a new location |
| Files.delete(path) | Deletes a file, throws an exception if it does not exist |
| Files.deleteIfExists(path) | Deletes a file if present, otherwise does nothing |
| Files.walk(start) | Returns a Stream of every Path in the entire subtree |

> **copy and move require REPLACE_EXISTING to overwrite**
>
> By default, Files.copy and Files.move throw FileAlreadyExistsException if the target already exists. Passing StandardCopyOption.REPLACE_EXISTING opts into overwriting it, without that option the operation is deliberately conservative.

---

## 5. Copying, Moving, and Deleting

Copy leaves the original file untouched and creates a new one at the target, move relocates the original file to the target and nothing remains at the old path, delete removes the source entirely. All three throw a checked IOException, or a more specific subclass of it, describing exactly what went wrong when something fails.

![copy creates a new file and keeps the source, move relocates the file entirely, delete removes it outright](images/nio-package/1784305162985-922036015.png)

*Each operation reports a specific exception on failure instead of File style silent booleans.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;

public class DeleteWithReason {
    public static void main(String[] args) {
        try {
            Files.delete(Path.of("temp.log"));
        } catch (IOException e) {
            System.err.println("Could not delete: " + e.getMessage());
        }
    }
}
```

---

## 6. Walking a Directory Tree

File's listFiles(), covered in the File Class topic, only reveals a directory's immediate, one level deep contents, nested folders have to be listed separately in a manually written recursive loop. **Files.walk(start)** replaces that entire loop with one call, returning a **Stream of Path** covering every file and folder in the whole subtree.

![listFiles only shows one directory level, Files.walk returns every Path across the entire subtree in a single call](images/nio-package/1784305164480-917093981.png)

*What used to require a hand written recursive helper method is now a single line with Files.walk.*

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;
import java.util.stream.Stream;

public class WalkTree {
    public static void main(String[] args) throws IOException {
        try (Stream<Path> paths = Files.walk(Path.of("workspace"))) {
            paths.filter(Files::isRegularFile)
                 .forEach(System.out::println);
        }
    }
}
```

> **Files.walk returns a Stream that must be closed**
>
> Files.walk keeps an open directory stream behind the scenes to read entries lazily, so the returned Stream implements AutoCloseable and must be used inside try-with-resources, the same discipline every other resource in this module has followed.

---

## 7. A Complete Example

Bringing the whole topic together, this program walks a project folder, counts how many regular files it contains, and totals their combined size using Files.size, all through the modern NIO.2 API.

```java
import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;
import java.util.List;
import java.util.stream.Stream;

public class ProjectReport {
    public static void main(String[] args) throws IOException {
        Path project = Path.of("workspace");

        if (!Files.exists(project)) {
            System.out.println("Nothing to report on.");
            return;
        }

        List<Path> files;
        try (Stream<Path> paths = Files.walk(project)) {
            files = paths.filter(Files::isRegularFile).toList();
        }

        long totalBytes = 0;
        for (Path file : files) {
            totalBytes += Files.size(file);
        }

        System.out.println("Files found: " + files.size());
        System.out.println("Total size: " + totalBytes + " bytes");
    }
}
```

---

## 8. Key Takeaways

- **java.nio.file**, NIO.2, splits File's two responsibilities into an immutable **Path** type and a separate **Files** utility class of static methods.
- **Path.of(...)** builds a Path from one or more segments, joined with the correct platform separator, Paths.get(...) does the same thing and predates it.
- Files methods throw specific, named exceptions on failure instead of File's often silent boolean returns, making problems far easier to diagnose.
- **Files.copy**, **Files.move**, and **Files.delete** cover the core operations, with StandardCopyOption.REPLACE_EXISTING needed to overwrite an existing target.
- **Files.walk(start)** recursively traverses an entire directory subtree as a Stream of Path, replacing what File's one level deep listFiles() would need a hand written recursive helper to achieve.
- This closes out the File Handling module, from representing a path with File, through reading, writing, buffering, and serializing data, to doing all of it through the modern, exception driven NIO.2 API covered here.
