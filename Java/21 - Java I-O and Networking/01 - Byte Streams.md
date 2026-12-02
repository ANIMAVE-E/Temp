# Byte Streams

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/byte-streams

Every file on disk, whether it holds text, an image, or a compiled program, is ultimately just a sequence of bytes. Module 16 covered **File** and **Path** for locating and describing that file, but neither one ever touches the bytes stored inside it.  
This topic opens Module 21 by covering the classes built specifically to move raw bytes between a program and the outside world, starting with the two abstract root classes that define the entire byte based I/O hierarchy: **InputStream** and **OutputStream**.

---

## 1. The Byte Stream Hierarchy

**InputStream** and **OutputStream** are abstract classes living in java.io, and together they form the root of every byte oriented I/O class in Java. InputStream defines the contract for reading bytes in, OutputStream defines the contract for writing bytes out, and every concrete class that actually talks to a file, a network socket, or an in memory buffer extends one of these two.  
Neither class can be instantiated directly. A program always works with a concrete subclass, **FileInputStream** for reading from a file, **FileOutputStream** for writing to one, but the methods it calls, read(), write(), close(), are the ones declared on the abstract parent, which is exactly why any byte stream can be swapped for another without changing the code that uses it.

![InputStream and OutputStream sit at the root, with FileInputStream, ByteArrayInputStream and BufferedInputStream extending InputStream, and the matching output classes extending OutputStream](images/byte-streams/1784367520579-605165620.png)

*Two parallel hierarchies, one for reading bytes in, one for writing bytes out.*

> **Streams Model a Flow, Not a Fixed Buffer**
>
> The word stream is deliberate. A byte stream does not hold the whole file in memory at once, it represents a moving flow of bytes from a source to a destination, read a piece, process it, read the next piece. This is exactly why a program can copy a multi gigabyte file using only a small, fixed size buffer in memory.

---

## 2. Reading and Writing Raw Bytes

InputStream's most fundamental method is **read()**, which returns the next byte from the stream as an **int** between 0 and 255, or **-1** once the stream is exhausted. Returning an int rather than a byte is deliberate, it leaves room for -1 as a distinct end of stream signal that no real byte value could ever collide with.  
OutputStream mirrors this with **write(int b)**, which writes a single byte. Both classes also offer array based overloads, read(byte[] buffer) and write(byte[] buffer), which move many bytes in one call instead of one byte at a time, and every stream class exposes **close()** to release the underlying resource once the program is done with it.

```java
import java.io.FileInputStream;
import java.io.IOException;

public class ReadOneByte {
    public static void main(String[] args) throws IOException {
        try (FileInputStream in = new FileInputStream("data.bin")) {
            int b;
            while ((b = in.read()) != -1) {
                // b is 0 to 255, the next raw byte from the file
                System.out.print(b + " ");
            }
        }
    }
}
```

![A loop calls read repeatedly, checking whether the return value is negative one to detect end of stream, otherwise processing the byte and looping again](images/byte-streams/1784367523993-51324616.png)

*The read, check for negative one, loop pattern shows up in almost every byte stream program.*

---

## 3. Byte Streams Are for Binary Data, Not Text

Byte streams have no idea what the bytes they move actually mean. A JPEG image, an MP3 file, a compiled .class file, and a serialized object all look identical to InputStream, an undifferentiated sequence of numbers from 0 to 255. This is precisely the right behavior for **binary data**, where a program needs the exact bytes preserved with nothing added or reinterpreted.  
Text is different. A text file's bytes are meant to be decoded into **characters** using some encoding like UTF-8, where a single character can span more than one byte. Reading text through a raw byte stream works, but it hands the program undecoded bytes it then has to interpret itself, which is exactly the gap the next topic, Character Streams, exists to close.

> **Choosing Byte Streams Versus Character Streams**
>
> Reach for a byte stream, InputStream or OutputStream, when the data is images, audio, video, compiled binaries, or anything where the exact bytes matter and there is no meaningful text encoding to speak of. Reach for a character stream when the data is genuinely text and correct encoding and decoding is part of the job, that distinction is the whole subject of the next topic.

---

## 4. FileInputStream and FileOutputStream

**FileInputStream** and **FileOutputStream** are the concrete classes a program actually instantiates to read from or write to a file at the byte level. Both take a file path, either as a String or a File object, and both throw **FileNotFoundException**, a subclass of IOException, if the file cannot be opened, the input file is missing, or the output location is not writable.  
FileOutputStream has one detail worth calling out directly, its constructor accepts an optional boolean append flag. Passing true opens the file in append mode, writing new bytes after whatever is already there, while the default, false, truncates the file to zero length first.

```java
import java.io.FileOutputStream;
import java.io.IOException;

public class WriteBytes {
    public static void main(String[] args) throws IOException {
        byte[] data = { 72, 101, 108, 108, 111 }; // "Hello" as raw bytes

        try (FileOutputStream out = new FileOutputStream("greeting.bin")) {
            out.write(data);
        }

        // Append more bytes to the same file instead of overwriting it
        try (FileOutputStream out = new FileOutputStream("greeting.bin", true)) {
            out.write(33); // '!' as a single byte
        }
    }
}
```

---

## 5. A Real Example: Copying a Binary File Byte by Byte

The clearest way to see FileInputStream and FileOutputStream working together is a small program that copies one file to another, one byte at a time, using nothing but the primitives covered so far.

```java
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;

public class CopyByteByByte {
    public static void main(String[] args) throws IOException {
        try (FileInputStream in = new FileInputStream("source.jpg");
             FileOutputStream out = new FileOutputStream("copy.jpg")) {

            int b;
            while ((b = in.read()) != -1) {
                out.write(b);
            }
        }
        System.out.println("Copy complete");
    }
}
```

![A try with resources block opens both FileInputStream and FileOutputStream, runs the copy loop, and closes both streams automatically whether the block finishes normally or an exception is thrown](images/byte-streams/1784367528990-394393328.png)

*try-with-resources, covered in Reading Files, applies to every stream in this module the same way.*

---

## 6. Why Byte by Byte Copying Is Slow

Reading a single byte at a time works correctly, but it is genuinely slow for anything beyond a tiny file. Each call to read() on an unbuffered FileInputStream typically triggers a real operating system call to fetch that one byte from disk, and system calls carry meaningful overhead compared to plain in memory work.  
Copying a file byte by byte this way means one system call per byte, so a ten megabyte file costs roughly ten million system calls, an enormous amount of overhead for moving data the OS could have handed over in a handful of large chunks.

![Each unbuffered read triggers its own OS system call, one byte in, one system call, repeated for every single byte](images/byte-streams/1784367525561-746696376.png)

*One system call per byte is the exact cost buffering exists to eliminate.*

---

## 7. Buffering the Copy with BufferedInputStream and BufferedOutputStream

**BufferedInputStream** and **BufferedOutputStream** wrap an existing stream and add an internal in memory byte array. Instead of asking the OS for one byte at a time, BufferedInputStream reads a large chunk into its internal buffer in a single system call, then serves individual read() calls out of that buffer in memory until it runs dry and needs to refill.  
Both classes implement the exact same InputStream and OutputStream methods as their unbuffered counterparts, read() and write() are called identically, the buffering happens transparently underneath. This is the decorator style Java's I/O classes are built around, wrapping one stream in another to add behavior without changing its interface.

```java
import java.io.*;

public class CopyBuffered {
    public static void main(String[] args) throws IOException {
        try (BufferedInputStream in = new BufferedInputStream(new FileInputStream("source.jpg"));
             BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream("copy.jpg"))) {

            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
        System.out.println("Buffered copy complete");
    }
}
```

![BufferedInputStream fills its internal byte array in one large read, and the program reads from that in memory buffer, resulting in far fewer OS system calls overall](images/byte-streams/1784367527318-867604902.png)

*Wrapping a stream in a buffered version is one of the highest value one line changes in Java I/O.*

> **Always Prefer the Array Overload with a Buffered Stream**
>
> Calling read(buffer) to fill an entire array in one call, as in CopyBuffered above, combines two separate speedups: BufferedInputStream reduces system calls, and reading many bytes per call reduces the number of method calls the JVM has to make. Using single byte read() on a buffered stream still works but leaves most of the performance benefit unused.

---

## 8. Key Takeaways

- **InputStream** and **OutputStream** are the abstract root classes of Java's byte based I/O hierarchy, defining read, write, and close for every concrete byte stream that extends them.
- Byte streams move raw, undifferentiated bytes and are the right tool for binary data, images, audio, compiled files, anything where the exact bytes matter and there is no text encoding involved.
- **FileInputStream** and **FileOutputStream** are the concrete classes for reading from and writing to files at the byte level, with FileOutputStream's append flag controlling whether writes overwrite or extend the existing file.
- Copying a file one byte at a time works but is slow, each unbuffered read can cost a real OS system call, one per byte.
- **BufferedInputStream** and **BufferedOutputStream** wrap an existing stream with an internal byte array, cutting system calls dramatically while exposing the exact same read and write methods.
- The next topic, **Character Streams**, covers the parallel hierarchy built specifically for text, Reader and Writer, and how it differs from the byte streams covered here.
