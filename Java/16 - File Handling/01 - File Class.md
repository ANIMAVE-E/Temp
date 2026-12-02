# File Class

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/file-class

Before a program can read or write actual data, it needs a way to represent a location on disk. **java.io.File** is that representation, an abstraction over a pathname and filename, not the bytes stored at that path.  
This topic covers what a File object actually is, how to create one, how to check what it points at, and how to list, create, and delete files and directories with it, the groundwork every other topic in this module builds on.

---

## 1. File Represents a Path, Not Content

A **File** object is an abstraction over a pathname, whether or not anything currently exists at that path. Creating a File does not create, open, or read anything on disk, it purely represents the idea of a location.  
The actual bytes at that location are handled by separate classes covered later in this module, like FileReader, FileWriter, and the java.nio.file API.

Because File is decoupled from the filesystem, you can construct a File object for a path that does not exist yet, check whether it exists, and only then decide what to do next. That decoupling is the whole point of the class.

![A File object holds a path string, separate from whether anything actually exists on disk at that path](images/file-class/1784304443929-941281023.png)

*File only links to the disk through method calls like exists, it is not itself a connection to the file.*

```java
import java.io.File;

public class FileBasics {
    public static void main(String[] args) {
        File file = new File("reports/summary.txt");
        System.out.println("Represents path: " + file.getPath());
        System.out.println("Does it exist yet? " + file.exists());
    }
}
```

> **A File object can be entirely imaginary**
>
> Nothing stops you from creating a File for a path that will never exist. File itself never throws an exception for that, only operations that actually touch the disk, like createNewFile or the stream classes covered in the next two topics, can fail if the path turns out to be wrong.

---

## 2. Creating a File Object

File has several constructors, each a different way to describe a location. The most common form takes a single pathname string, relative or absolute, another form takes a parent directory and a child name as two separate arguments.

Relative paths are resolved against the JVM's **current working directory**, usually wherever the program was launched from. Absolute paths start from the filesystem root and always mean the same location regardless of where the program runs.

![A relative path resolves against the current working directory, an absolute path always means the same disk location](images/file-class/1784304447868-986447112.png)

*The two argument constructor lets you build a path from a parent directory and a child name without manual string concatenation.*

```java
import java.io.File;

public class FileConstructors {
    public static void main(String[] args) {
        File relative = new File("data.txt");
        File absolute = new File("/Users/algo/data.txt");
        File combined = new File("/Users/algo", "data.txt");

        System.out.println(relative.getAbsolutePath());
        System.out.println(absolute.getAbsolutePath());
        System.out.println(combined.getAbsolutePath());
    }
}
```

> **File.separator keeps paths portable**
>
> Hardcoding a forward slash or backslash in a path string breaks on the other operating system. File.separator, or simply the two argument constructor, lets Java pick the correct separator for whichever platform the code actually runs on.

---

## 3. Checking Existence and Type

Before touching a path, sensible code usually asks File a few questions first. **exists()** reports whether anything is currently at that path, **isFile()** and **isDirectory()** report which kind of thing it is, since a single path can only ever point at one or the other.

These checks are cheap and worth making a habit of. Attempting to open a path that turns out to be a directory, or read from a path that does not exist, otherwise surfaces later as an exception from the stream classes instead of a clear, early check.

![A decision flow that checks existence first, then narrows down to file or directory](images/file-class/1784304451674-677417949.png)

*Checking exists before isFile or isDirectory avoids acting on a path that is not there at all.*

```java
import java.io.File;

public class FileChecks {
    public static void main(String[] args) {
        File target = new File("notes.txt");

        if (!target.exists()) {
            System.out.println("Nothing at this path yet.");
        } else if (target.isDirectory()) {
            System.out.println("This path is a directory.");
        } else if (target.isFile()) {
            System.out.println("This path is a regular file.");
        }
    }
}
```

| Method | Returns true when |
|---|---|
| exists() | Something is currently present at the path |
| isFile() | The path points at a regular file |
| isDirectory() | The path points at a directory |
| canRead() | The current process has permission to read it |
| canWrite() | The current process has permission to modify it |

---

## 4. Listing Directory Contents

When a File represents a directory, **list()** and **listFiles()** reveal what is inside it. list() returns a String array of names, listFiles() returns a File array, one object per entry, ready for further checks like isFile or length without building new paths by hand.

Both methods return **null**, not an empty array, when the File does not actually represent an accessible directory. Real code should always guard against a null result before looping over it.

![listFiles returns one File object per entry in the directory, or null if the directory cannot be read](images/file-class/1784304453013-799623563.png)

*A null result usually means the path is not a directory at all, or the process lacks read permission.*

```java
import java.io.File;

public class ListDirectory {
    public static void main(String[] args) {
        File folder = new File(".");
        File[] entries = folder.listFiles();

        if (entries != null) {
            for (File entry : entries) {
                String kind = entry.isDirectory() ? "DIR " : "FILE";
                System.out.println(kind + "  " + entry.getName());
            }
        }
    }
}
```

> **listFiles() can return null**
>
> A null result usually means the File is not a directory at all, or the process does not have permission to read it. Code that skips the null check throws a NullPointerException on the very next loop iteration.

---

## 5. Creating Files and Directories

File can also create things on disk, not just describe them. **createNewFile()** creates an empty file at the represented path, returning true only if it did not already exist. **mkdir()** creates a single directory, and **mkdirs()** creates every missing directory along the whole path in one call.

![mkdir fails when a parent directory in the path is missing, mkdirs creates the entire missing chain](images/file-class/1784304454288-835284913.png)

*mkdirs is the safer default whenever any part of the parent path might not exist yet.*

```java
import java.io.File;
import java.io.IOException;

public class CreatePaths {
    public static void main(String[] args) throws IOException {
        File folder = new File("reports/2026");
        boolean folderMade = folder.mkdirs();
        System.out.println("Folder chain created: " + folderMade);

        File file = new File(folder, "summary.txt");
        boolean fileMade = file.createNewFile();
        System.out.println("File created: " + fileMade);
    }
}
```

> **createNewFile throws IOException**
>
> Unlike the boolean returning exists and isFile checks, createNewFile can fail for reasons beyond the file already existing, such as a missing parent directory or a permissions problem. That is why it declares a checked IOException that calling code must handle.

---

## 6. Deleting Files and Directories

**delete()** removes the file or empty directory the File object represents, returning true on success and false on failure. It does not throw an exception for a failed delete, a detail worth remembering since a silent false result is easy to miss.

delete() only removes an **empty** directory. Deleting a directory that still has files inside requires deleting every entry first, there is no built in recursive delete on File itself, though the newer NIO API covered later in this module offers a cleaner walk based approach.

```java
import java.io.File;

public class DeletePath {
    public static void main(String[] args) {
        File file = new File("reports/2026/summary.txt");
        boolean removed = file.delete();
        System.out.println("File removed: " + removed);
    }
}
```

> **delete() fails quietly**
>
> A false return from delete() almost always means the path did not exist, the directory was not empty, or the process lacked permission. Always check the boolean result rather than assuming success.

---

## 7. A Complete Example

Putting the whole class together, here is a small program that ensures a folder exists, creates a file inside it if one is not already there, then reports on everything the directory currently holds.

```java
import java.io.File;
import java.io.IOException;

public class FileClassDemo {
    public static void main(String[] args) throws IOException {
        File folder = new File("workspace/notes");

        if (!folder.exists()) {
            folder.mkdirs();
            System.out.println("Created folder: " + folder.getAbsolutePath());
        }

        File readme = new File(folder, "readme.txt");
        if (!readme.exists()) {
            readme.createNewFile();
            System.out.println("Created file: " + readme.getName());
        }

        System.out.println("Folder now contains:");
        for (File entry : folder.listFiles()) {
            System.out.println("  " + entry.getName() + " (" + entry.length() + " bytes)");
        }
    }
}
```

---

## 8. Key Takeaways

- **java.io.File** is an abstraction over a pathname, it represents a location, not the bytes stored there.
- Relative paths resolve against the current working directory, absolute paths always mean the same location.
- Always check **exists()** before assuming a path is usable, and check isFile versus isDirectory before acting on it.
- listFiles() returns null, not an empty array, when the File is not a readable directory, that null must be guarded against.
- mkdir() creates one directory and fails if its parent is missing, mkdirs() creates the whole missing chain in one call.
- delete() fails silently, returning false rather than throwing, and only removes empty directories.
