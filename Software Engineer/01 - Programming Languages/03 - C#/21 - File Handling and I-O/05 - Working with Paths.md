# Working with Paths

*C# › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/csharp/module-21-file-handling-and-io/csharp-working-with-paths

A path tells the operating system where a file lives. Windows separates folders with a backslash while Linux and macOS use a forward slash. The static `Path` class in `System.IO` builds and splits paths so the same code works everywhere.

![Path.Combine joins invoices and 2026 and bandhani_order.pdf with the right separator so Linux and macOS get a forward slash and Windows gets a backslash](../images/csharp-working-with-paths/overview.png)

*Path.Combine picks the right separator for each OS*

This lesson covers building paths and taking them apart and changing extensions. You will see the surprising rule about rooted parts in Combine and how Join differs. You will also check file names for invalid characters.

---

## 1. The Problem Paths Cause

Code that glues folder names with a hard coded slash breaks when it moves to another OS.

### 1.1 A story from Vadodara

> 💡 **Step by Step**
> 
> - Riddhi runs a bandhani saree business in Vadodara and keeps invoices in folders by year.
> - Her billing tool built paths by adding a backslash between folder names.
> - When the tool moved to a cheap Linux server it created files named with backslashes inside one folder.
> - Hemant replaced the string joins with Path.Combine and the same code worked on both machines.

### 1.2 Strings are not paths

A path has rules about separators and roots and extensions and invalid characters. Treating it as plain text ignores those rules. The Path class knows them for the OS your program runs on.

> 💡 **Think of It Like This**
> 
> Think of a postal address. In one country the house number comes first and in another it comes last. A good courier app formats the address the right way for each country from the same fields.
> 
> **The address fields are folder and file names. The country is the operating system. The courier app formatting them is Path.**

---

## 2. Building Paths

Use these methods instead of string concatenation.

### 2.1 Main building methods

| Method | What it does |
|---|---|
| `Path.Combine(a, b, c)` | Joins parts with the right separator |
| `Path.Join(a, b)` | Joins parts and never drops one |
| `Path.GetFullPath(p)` | Turns a relative path into an absolute one |
| `Path.GetTempPath()` | Returns the system temp folder |
| `Path.GetRelativePath(from, to)` | Describes one path relative to another |

### 2.2 Rooted parts

A rooted part starts from the top of a drive or file system. Combine and Join treat it very differently.

![Path.Combine with invoices and /backup/old.pdf drops the first part while Path.Join keeps both and gives invoices/backup/old.pdf](../images/csharp-working-with-paths/rooted.png)

*Combine restarts at a rooted part while Join keeps every part*

Combine assumes a rooted part means start again from there. Join simply joins. Use Join when a later part comes from user input so it cannot jump outside your folder by starting with a slash.

---

## 3. Taking Paths Apart

Path helpers split a path without touching the disk.

![The invoice path is split by GetDirectoryName into invoices/2026 and by GetFileName into bandhani_order.pdf and by GetExtension into .pdf](../images/csharp-working-with-paths/parts.png)

*Splitting a path into folder and name and extension*

| Method | Result for the invoice path |
|---|---|
| `GetFileName` | bandhani_order.pdf |
| `GetFileNameWithoutExtension` | bandhani_order |
| `GetExtension` | .pdf with the dot included |
| `GetDirectoryName` | invoices/2026 |
| `ChangeExtension(p, ".json")` | invoices/2026/bandhani_order.json |

None of these check whether the file exists. They work only on the text of the path.

---

## 4. A Full Demo Program

This program builds an invoice path and splits it and compares Combine with Join. Run it with `dotnet run invoices.cs` on .NET 10 or newer.

```csharp
string file = Path.Combine("invoices", "2026", "bandhani_order.pdf");
Console.WriteLine($"Combined: {file}");
Console.WriteLine($"File name: {Path.GetFileName(file)}");
Console.WriteLine($"Without extension: {Path.GetFileNameWithoutExtension(file)}");
Console.WriteLine($"Extension: {Path.GetExtension(file)}");
Console.WriteLine($"Folder: {Path.GetDirectoryName(file)}");
Console.WriteLine($"As JSON: {Path.ChangeExtension(file, ".json")}");

Console.WriteLine($"Combine with rooted part: {Path.Combine("invoices", "/backup/old.pdf")}");
Console.WriteLine($"Join with rooted part: {Path.Join("invoices", "/backup/old.pdf")}");

string relative = Path.GetRelativePath("shop/invoices", "shop/invoices/2026/bandhani_order.pdf");
Console.WriteLine($"Relative: {relative}");

Console.WriteLine($"Rooted /srv/shop: {Path.IsPathRooted("/srv/shop")}");
Console.WriteLine($"Rooted shop: {Path.IsPathRooted("shop")}");

bool bad = "nov/dec.pdf".IndexOfAny(Path.GetInvalidFileNameChars()) >= 0;
Console.WriteLine($"Invalid name nov/dec.pdf: {bad}");
```

This output is from Linux or macOS. Windows shows backslashes in the joined paths.

```plaintext
Combined: invoices/2026/bandhani_order.pdf
File name: bandhani_order.pdf
Without extension: bandhani_order
Extension: .pdf
Folder: invoices/2026
As JSON: invoices/2026/bandhani_order.json
Combine with rooted part: /backup/old.pdf
Join with rooted part: invoices/backup/old.pdf
Relative: 2026/bandhani_order.pdf
Rooted /srv/shop: True
Rooted shop: False
Invalid name nov/dec.pdf: True
```

1. Combine puts the separator between the three parts.
2. The four split helpers return the name and the bare name and the extension and the folder.
3. ChangeExtension swaps .pdf for .json without touching any file.
4. Join keeps invoices in front but Combine starts again from the slash.
5. GetRelativePath shows the path to the invoice as seen from the invoices folder.
6. A slash is never allowed inside a file name so the last check is True.

Try these changes yourself.

- Print `Path.DirectorySeparatorChar` on your machine.
- Call GetExtension on a name with no dot and print the length of the result.
- Pass `file` to GetFullPath and see the absolute path for your folder.

---

## 5. Common Mistakes

Path bugs often show up only on another machine.

- Joining folder names with a hard coded slash or backslash.
- Passing user input to Combine where a leading slash escapes your folder.
- Expecting GetExtension to return pdf without the dot.
- Assuming GetFileName checks that the file exists.
- Writing paths that contain characters from GetInvalidFileNameChars.

> **Golden Rule**
> 
> Build every path with Path.Combine or Path.Join and never with plus signs. Use Join for parts that come from users.

---

## 6. Interview Questions

These checks come up in cross platform questions.

| Question | Short answer |
|---|---|
| Why use Path.Combine? | It inserts the right separator for the current OS |
| Combine versus Join? | Join never drops a part but Combine starts over at a rooted one |
| What does GetExtension return for a.pdf? | .pdf with the dot |
| Does GetFileName touch the disk? | No. It only reads the path text |
| How do you find the temp folder? | Path.GetTempPath |

---

## 7. Quick Revision

Remember these points.

- Windows uses backslash and Linux and macOS use forward slash.
- Path.Combine and Path.Join pick the right separator.
- Combine drops earlier parts when a later part is rooted.
- GetFileName and GetExtension and GetDirectoryName split a path as text.
- Check names against GetInvalidFileNameChars before saving.

This completes Module 21. The next lesson **Stack and Heap in .NET** starts the memory management module and shows where your variables actually live.

