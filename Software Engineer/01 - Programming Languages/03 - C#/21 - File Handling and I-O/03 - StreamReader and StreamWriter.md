# StreamReader and StreamWriter

*C# › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/csharp/module-21-file-handling-and-io/csharp-streamreader-and-streamwriter

Streams work with bytes but most files you meet are text. `StreamWriter` turns strings into bytes and writes them to a stream. `StreamReader` does the reverse and gives you text one line at a time.

![Text lines go through StreamWriter which encodes them to UTF8 bytes on disk and StreamReader decodes the bytes and ReadLine returns one string per line](../images/csharp-streamreader-and-streamwriter/overview.png)

*StreamWriter and StreamReader translate between text and bytes*

This lesson shows how to write and append lines and how to read a file line by line without loading it all. You will learn about buffering and encodings and the lazy `File.ReadLines` method.

---

## 1. The Problem These Classes Solve

Text needs encoding and line handling that raw streams do not give you.

### 1.1 A story from Tuticorin

> 💡 **Step by Step**
> 
> - Jeba keeps the landing log for a fishing harbour cooperative in Tuticorin.
> - Each evening boats report their catch and the log file grows by a few hundred lines.
> - Her old script read the whole year of logs into memory just to total one day.
> - Antony rewrote it with StreamReader so it walks the file line by line and finishes quickly on any machine.

### 1.2 Bytes are not characters

A Tamil letter takes three bytes in UTF8 while an English letter takes one. Splitting bytes into lines by hand is error prone. The reader and writer handle encoding and newlines so you deal only with strings.

> 💡 **Think of It Like This**
> 
> Think of a harbour clerk who speaks to boat owners and writes in a coded ledger. Owners talk in plain words and the clerk converts them into ledger code. Later another clerk reads the code aloud one entry at a time.
> 
> **The spoken words are strings. The ledger code is bytes. The writing clerk is StreamWriter. The reading clerk calling out each entry is ReadLine.**

---

## 2. Writing Text

StreamWriter wraps a stream or opens a file by path.

### 2.1 Main members

| Member | What it does |
|---|---|
| `new StreamWriter(path)` | Creates or overwrites a file in UTF8 |
| `new StreamWriter(path, append: true)` | Adds to the end of an existing file |
| `Write(text)` and `WriteLine(text)` | Writes text with or without a newline |
| `Flush()` | Pushes buffered text to the file now |
| `WriteLineAsync(text)` | Async version for servers and apps |

### 2.2 Buffering

A writer keeps text in a buffer and writes larger blocks for speed.

![WriteLine calls fill the writer buffer which reaches the file when the buffer is full or on Flush or Dispose while a crash without Dispose loses the last lines](../images/csharp-streamreader-and-streamwriter/buffer.png)

*Text waits in a buffer until Flush or Dispose*

Disposing the writer flushes the buffer and closes the file. That is why the demo wraps every writer in a using block.

---

## 3. Reading Text

StreamReader gives you lines or the whole text.

| Member | What it does |
|---|---|
| `ReadLine()` | Returns the next line or null at the end |
| `ReadToEnd()` | Returns everything left as one string |
| `EndOfStream` | True when nothing is left |
| `ReadLineAsync()` | Async version of ReadLine |
| `File.ReadLines(path)` | A lazy sequence of lines built on a reader |

![Open a StreamReader and read the header then loop while ReadLine returns a line by splitting on the comma and adding the kg and stop when it returns null](../images/csharp-streamreader-and-streamwriter/loop.png)

*The standard line by line reading loop*

`File.ReadLines` differs from ReadAllLines because it yields one line at a time. A LINQ query over it reads only as much of the file as it needs.

---

## 4. A Full Demo Program

This program writes a catch log and appends a late boat and then totals the fish landed. Run it with `dotnet run harbour.cs` on .NET 10 or newer.

```csharp
string path = Path.Combine(Path.GetTempPath(), "harbour-log.csv");

using (var writer = new StreamWriter(path))
{
    writer.WriteLine("boat,catch_kg");
    writer.WriteLine("Velankanni,320");
    writer.WriteLine("Sea Star,185");
    writer.WriteLine("Morning Tide,410");
}

using (var writer = new StreamWriter(path, append: true))
{
    writer.WriteLine("Pearl,95");
}

int boats = 0;
int total = 0;
string best = "";
int bestKg = 0;

using (var reader = new StreamReader(path))
{
    Console.WriteLine($"Header: {reader.ReadLine()}");
    string? line;
    while ((line = reader.ReadLine()) is not null)
    {
        string[] parts = line.Split(',');
        int kg = int.Parse(parts[1]);
        boats++;
        total += kg;
        if (kg > bestKg)
        {
            bestKg = kg;
            best = parts[0];
        }
    }
}

Console.WriteLine($"Boats: {boats}");
Console.WriteLine($"Total catch: {total} kg");
Console.WriteLine($"Best boat: {best} with {bestKg} kg");
Console.WriteLine($"Lines in file: {File.ReadLines(path).Count()}");

File.Delete(path);
```

The output is fixed.

```plaintext
Header: boat,catch_kg
Boats: 4
Total catch: 1010 kg
Best boat: Morning Tide with 410 kg
Lines in file: 5
```

1. The first writer creates the file with a header and three boats.
2. The second writer opens it in append mode and adds Pearl.
3. The reader takes the header first so the loop sees only boat lines.
4. 320 and 185 and 410 and 95 add up to 1010 kg from 4 boats.
5. Morning Tide has the largest catch at 410 kg.
6. `File.ReadLines` counts 5 lines because it includes the header.

Try these changes yourself.

- Remove `append: true` and predict the new totals.
- Use `ReadToEnd` and split on newlines instead of the loop.
- Write the file with `WriteLineAsync` inside an async flow.

---

## 5. Encodings

Both classes use UTF8 unless you pass another encoding.

UTF8 covers every script including Tamil and Hindi. Pass `Encoding.Latin1` or another encoding only when an old system demands it. Reading a file with the wrong encoding shows broken characters instead of an error.

---

## 6. Common Mistakes

These cause missing lines and broken text.

- Forgetting to dispose a writer so the last lines never reach the file.
- Opening a writer without append when you meant to add lines.
- Checking for an empty string instead of null to detect the end.
- Reading a huge file with ReadToEnd instead of a ReadLine loop.
- Reading with a different encoding than the one used to write.

> **Golden Rule**
> 
> Wrap readers and writers in using and loop with ReadLine until it returns `null`. Keep UTF8 on both sides.

---

## 7. Interview Questions

These come up in file handling rounds.

| Question | Short answer |
|---|---|
| What does ReadLine return at the end? | null |
| ReadLines versus ReadAllLines? | ReadLines is lazy and ReadAllLines loads every line at once |
| Why might written text be missing? | The writer buffer was never flushed or disposed |
| How do you append to a file? | Pass append true to the StreamWriter constructor |
| Default encoding of StreamWriter? | UTF8 |

---

## 8. Quick Revision

Remember these points.

- StreamWriter turns strings into bytes and StreamReader turns bytes into strings.
- Writers buffer text and flush on Dispose.
- ReadLine returns null at the end of the file.
- File.ReadLines reads lazily one line at a time.
- UTF8 is the default encoding on both sides.

The next lesson **JSON with System.Text.Json** shows how to save and load whole objects as JSON text.

