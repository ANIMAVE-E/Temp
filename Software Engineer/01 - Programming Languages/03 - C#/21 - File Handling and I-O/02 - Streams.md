# Streams

*C# › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/csharp/module-21-file-handling-and-io/csharp-streams

A stream is a sequence of bytes that you read or write a piece at a time. The abstract `Stream` class in `System.IO` defines Read and Write and Seek. Files and memory buffers and network sockets all expose their bytes through a stream so the same code can work with any of them.

![The Stream base class with Read and Write and Seek has FileStream and MemoryStream and NetworkStream under it and one method can read them all](../images/csharp-streams/overview.png)

*One Stream API covers files and memory and sockets*

This lesson explains what a stream is and how its position moves. You will use MemoryStream and FileStream and read a file in small chunks. You will also see why streams must be disposed.

---

## 1. The Problem Streams Solve

Loading a whole file into memory does not scale.

### 1.1 A story from Tonk

> 💡 **Step by Step**
> 
> - Nazia runs a namda rug workshop in Tonk that exports to buyers abroad.
> - Her catalogue tool read every high resolution photo fully into memory before uploading it.
> - Large catalogues made the old office laptop freeze halfway through.
> - Imran rewrote the upload to copy each photo through a stream in small pieces and memory use stayed flat.

### 1.2 Pieces instead of the whole

A stream lets you handle a 4 GB file with a 4 KB buffer. You read a chunk and process it and reuse the buffer for the next chunk. The same idea works for data still arriving over the network.

> 💡 **Think of It Like This**
> 
> Think of filling a water tank from a well with a bucket. You never need a bucket as big as the tank. You draw one bucket at a time and pour it in until the well gives nothing more.
> 
> **The well is the stream. The bucket is your byte buffer. Each draw is one Read call. The well running dry is Read returning zero.**

---

## 2. The Stream API

Every stream shares a small set of members.

### 2.1 Main members

| Member | Meaning |
|---|---|
| `Read(buffer, offset, count)` | Fills part of a byte array and returns how many bytes it read |
| `Write(buffer, offset, count)` | Writes bytes from an array |
| `Position` | Where the next read or write happens |
| `Seek(offset, origin)` | Moves the position from the start or the current spot or the end |
| `CanRead` and `CanWrite` and `CanSeek` | What this stream supports |
| `CopyTo(other)` | Copies everything left into another stream |

### 2.2 Common stream types

| Type | Where the bytes live |
|---|---|
| `FileStream` | A file on disk |
| `MemoryStream` | A byte array in memory |
| `NetworkStream` | A TCP socket |
| `GZipStream` | Wraps another stream and compresses it |

---

## 3. How Position Moves

Every Read and Write moves the position forward by the number of bytes handled.

![After writing 14 bytes the position is 14 so it is set back to 0 then reading 5 gives Namda and seeking 3 from the end gives x12 with only 3 bytes read](../images/csharp-streams/position.png)

*Position moves with every read and seek*

1. After a write the position sits at the end so a read right away gets nothing.
2. Set Position to 0 or call Seek to go back before reading.
3. Read may return fewer bytes than you asked for near the end.
4. Always use the returned count rather than the buffer size.

---

## 4. Reading in Chunks

The classic loop reads until Read returns zero.

![A 14 byte file is read into a 4 byte buffer in a loop that counts bytes while Read returns more than zero and ends with 14 bytes in 4 chunks](../images/csharp-streams/chunks.png)

*Reading a file in fixed size chunks*

Zero is the only signal for the end of a stream. A smaller count does not mean the end on network streams because more bytes may still arrive.

---

## 5. A Full Demo Program

This program writes an order into a MemoryStream and reads parts of it and then copies it into a file and reads that file back in chunks. Run it with `dotnet run rugs.cs` on .NET 10 or newer.

```csharp
using System.Text;

byte[] order = Encoding.UTF8.GetBytes("Namda rugs x12");
using var memory = new MemoryStream();
memory.Write(order, 0, order.Length);
Console.WriteLine($"Length: {memory.Length} Position: {memory.Position}");

memory.Position = 0;
byte[] buffer = new byte[5];
int read = memory.Read(buffer, 0, buffer.Length);
Console.WriteLine($"First {read} bytes: {Encoding.UTF8.GetString(buffer, 0, read)}");

memory.Seek(-3, SeekOrigin.End);
read = memory.Read(buffer, 0, buffer.Length);
Console.WriteLine($"Last {read} bytes: {Encoding.UTF8.GetString(buffer, 0, read)}");

string path = Path.Combine(Path.GetTempPath(), "tonk-order.bin");
using (var output = new FileStream(path, FileMode.Create, FileAccess.Write))
{
    memory.Position = 0;
    memory.CopyTo(output);
}

using (var input = File.OpenRead(path))
{
    Console.WriteLine($"File length: {input.Length} CanSeek: {input.CanSeek} CanWrite: {input.CanWrite}");
    byte[] chunk = new byte[4];
    int total = 0;
    int chunks = 0;
    int n;
    while ((n = input.Read(chunk, 0, chunk.Length)) > 0)
    {
        total += n;
        chunks++;
    }
    Console.WriteLine($"Read {total} bytes in {chunks} chunks");
}

File.Delete(path);
```

The output is fixed.

```plaintext
Length: 14 Position: 14
First 5 bytes: Namda
Last 3 bytes: x12
File length: 14 CanSeek: True CanWrite: False
Read 14 bytes in 4 chunks
```

1. Namda rugs x12 is 14 bytes in UTF8 so length and position are both 14 after the write.
2. After resetting the position a 5 byte read returns Namda.
3. Seeking 3 bytes back from the end leaves only x12 to read.
4. CopyTo writes the whole memory stream to a file and the using block closes it.
5. `File.OpenRead` gives a seekable stream that cannot write.
6. A 4 byte buffer reads 4 and 4 and 4 and 2 bytes which is 14 bytes in 4 chunks.

Try these changes yourself.

- Change the chunk size to 5 and predict the number of chunks.
- Remove the line that sets Position to 0 and see what the first read prints.
- Wrap the file stream in a `GZipStream` and compare the file length.

---

## 6. Disposing Streams

A stream holds an operating system handle that must be released.

Wrap every stream in a `using` statement or declaration. Disposing flushes any buffered bytes and closes the file so other programs can open it. A file stream that is never disposed can leave the file locked until the garbage collector runs.

---

## 7. Common Mistakes

These bugs often appear in first stream code.

- Ignoring the count returned by Read and using the whole buffer.
- Reading right after writing without moving the position back.
- Treating a short read as the end of the stream.
- Forgetting using and leaving files locked.
- Calling Seek on a network stream that does not support seeking.

> **Golden Rule**
> 
> Wrap every stream in using and trust the count that Read returns. Only a return of zero means the stream has ended.

---

## 8. Interview Questions

These test your understanding of byte level I/O.

| Question | Short answer |
|---|---|
| What is a Stream? | An abstract sequence of bytes with Read and Write and Seek |
| How do you know a stream has ended? | Read returns zero |
| MemoryStream versus FileStream? | One keeps bytes in RAM and the other on disk |
| Why dispose a FileStream? | To flush buffers and release the file handle |
| Can every stream seek? | No. Check CanSeek since network streams cannot |

---

## 9. Quick Revision

Remember these points.

- Stream is the shared base for files and memory and sockets.
- Read and Write move the position forward.
- Read returns how many bytes it filled and zero at the end.
- Read large data in chunks with a reused buffer.
- Dispose streams with using.

The next lesson **StreamReader and StreamWriter** adds text reading and writing on top of streams.

