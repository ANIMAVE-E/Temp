# File and Directory Classes

*C# › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/csharp/module-21-file-handling-and-io/csharp-file-and-directory-classes

The `File` and `Directory` classes in `System.IO` let you create and read and copy and delete files and folders with one line each. They are static helpers that call the operating system for you. `FileInfo` and `DirectoryInfo` do the same through objects.

![Your C# code calls the File and Directory and FileInfo helpers in System.IO which make operating system calls on the file system and the disk](../images/csharp-file-and-directory-classes/overview.png)

*System.IO helpers sit between your code and the disk*

This lesson covers the most used members of these classes. You will write and append and read a small file and copy and rename it and clean everything up. You will also learn when the whole file helpers are a bad idea.

---

## 1. The Problem These Classes Solve

Almost every real program saves something to disk.

### 1.1 A story from Tinsukia

> 💡 **Step by Step**
> 
> - Moromi manages records for a tea estate near Tinsukia where three gardens report plucked leaf each day.
> - Supervisors wrote totals in a notebook that sometimes got wet in the monsoon.
> - Her nephew Bhaskar wrote a tool that appends each garden total to a text file and keeps a backup copy.
> - Now the weekly report reads the file and adds up the leaf in a second.

### 1.2 One line per job

Opening a file and reading it and closing it takes several steps in many languages. The File class wraps those steps so one call does the whole job and closes the file even when an error occurs.

> 💡 **Think of It Like This**
> 
> Think of the estate office clerk. You ask for the plucking register and the clerk fetches it and reads it out and puts it back on the shelf. You never touch the cupboard key yourself.
> 
> **The clerk plays the role of File. The cupboard is the disk. Fetching and returning the register is opening and closing the file. The folder labels on the shelves are what Directory manages.**

---

## 2. The File Class

These static methods cover most everyday file work.

### 2.1 Common File methods

| Method | What it does |
|---|---|
| `File.WriteAllText(path, text)` | Creates or overwrites a file with text |
| `File.AppendAllText(path, text)` | Adds text to the end and creates the file if needed |
| `File.ReadAllText(path)` | Returns the whole file as one string |
| `File.ReadAllLines(path)` | Returns a string array with one item per line |
| `File.Exists(path)` | Tells whether the file is there |
| `File.Copy` and `File.Move` and `File.Delete` | Copy or rename or remove a file |

### 2.2 What ReadAllLines does

Each whole file helper opens and reads and closes in one go.

![File.ReadAllLines opens the file and reads every line into memory then closes it and returns a string array while a huge file can run memory out](../images/csharp-file-and-directory-classes/readall.png)

*A whole file helper reads everything into memory*

This is perfect for small files like settings and daily logs. For files of many megabytes use streams which come in the next lessons.

---

## 3. The Directory Class

Directory handles folders in the same static style.

| Method | What it does |
|---|---|
| `Directory.CreateDirectory(path)` | Creates the folder and any missing parents |
| `Directory.Exists(path)` | Tells whether the folder is there |
| `Directory.GetFiles(path, "*.txt")` | Lists matching files |
| `Directory.Delete(path, recursive: true)` | Removes the folder and everything inside |

GetFiles makes no promise about order. Sort the result when you need a stable list.

---

## 4. FileInfo and DirectoryInfo

The Info classes wrap one path in an object with properties.

![The static File class checks the path on every call while a FileInfo object is created once and gives Length and Name from one lookup](../images/csharp-file-and-directory-classes/static.png)

*Static helpers compared with a FileInfo object*

Use FileInfo when you ask several questions about the same file such as its size and its last write time. Use the static File methods for one quick action.

---

## 5. A Full Demo Program

This program writes garden totals to a file and backs it up and cleans up afterwards. It works in the system temp folder. Run it with `dotnet run estate.cs` on .NET 10 or newer.

```csharp
string root = Path.Combine(Path.GetTempPath(), "tea-estate-demo");
if (Directory.Exists(root))
{
    Directory.Delete(root, recursive: true);
}
Directory.CreateDirectory(root);

string pluck = Path.Combine(root, "plucking.txt");
File.WriteAllText(pluck, "Garden A,420\n");
File.AppendAllText(pluck, "Garden B,385\n");
File.AppendAllText(pluck, "Garden C,510\n");

string[] lines = File.ReadAllLines(pluck);
int total = lines.Sum(line => int.Parse(line.Split(',')[1]));
Console.WriteLine($"Lines: {lines.Length}");
Console.WriteLine($"Total leaf: {total} kg");
Console.WriteLine($"Size: {new FileInfo(pluck).Length} bytes");

string backup = Directory.CreateDirectory(Path.Combine(root, "backup")).FullName;
File.Copy(pluck, Path.Combine(backup, "copy.txt"));
File.Move(Path.Combine(backup, "copy.txt"), Path.Combine(backup, "monday.txt"));

var names = Directory.GetFiles(root, "*.txt", SearchOption.AllDirectories)
    .Select(file => Path.GetFileName(file))
    .Order();
Console.WriteLine($"Files: {string.Join(", ", names)}");

File.Delete(pluck);
Console.WriteLine($"Main file exists after delete: {File.Exists(pluck)}");
Directory.Delete(root, recursive: true);
Console.WriteLine($"Folder exists after cleanup: {Directory.Exists(root)}");
```

The output is the same on Windows and Linux and macOS.

```plaintext
Lines: 3
Total leaf: 1315 kg
Size: 39 bytes
Files: monday.txt, plucking.txt
Main file exists after delete: False
Folder exists after cleanup: False
```

1. The demo deletes any old copy of its folder so it can run again safely.
2. WriteAllText creates the file and two AppendAllText calls add more lines.
3. ReadAllLines returns three lines and the numbers after the comma add up to 1315.
4. Each line is 13 characters including the newline so the file is 39 bytes.
5. Copy then Move puts a renamed backup called monday.txt in the backup folder.
6. GetFiles searches all folders and Order sorts the names for a stable line.

Try these changes yourself.

- Add a fourth garden and predict the new size and total.
- Print `new FileInfo(pluck).LastWriteTime` and notice why it is not in the demo.
- Call File.Copy a second time with the same target and read the exception.

---

## 6. Common Mistakes

File code fails in ways that do not show up on your own machine.

- Reading a huge file with ReadAllText and running out of memory.
- Building paths by joining strings with a slash instead of Path.Combine.
- Assuming GetFiles returns names in alphabetical order.
- Checking File.Exists and then opening the file as if nothing could change in between.
- Using Copy without the overwrite flag when the target may already exist.

> **Golden Rule**
> 
> Use the whole file helpers for small files and always sort directory listings. Wrap file access in try and catch because disks and permissions fail.

---

## 7. Interview Questions

File handling questions show up in many C# rounds.

| Question | Short answer |
|---|---|
| WriteAllText versus AppendAllText? | WriteAllText replaces the file while AppendAllText adds to the end |
| File versus FileInfo? | File is static for single calls and FileInfo is an object for one path |
| Does CreateDirectory fail if the folder exists? | No. It simply returns the existing folder |
| How do you delete a folder with files inside? | Directory.Delete with recursive set to true |
| When are ReadAll methods a bad idea? | For very large files since they load everything into memory |

---

## 8. Quick Revision

Remember these points.

- File and Directory are static helpers in System.IO.
- Whole file methods open and read or write and close in one call.
- CreateDirectory also creates missing parent folders.
- FileInfo and DirectoryInfo wrap one path as an object.
- Sort directory listings and keep big files for streams.

The next lesson **Streams** shows how to read and write data in pieces instead of all at once.

