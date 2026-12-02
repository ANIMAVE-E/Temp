# Character Streams

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/character-streams

Byte Streams covered **InputStream** and **OutputStream**, the abstract roots for moving raw, undecoded bytes, exactly right for images, audio, and other binary data. Text files raise a different problem: the bytes on disk have to be decoded into actual characters using some encoding, and getting that decoding wrong silently corrupts the text.  
This topic covers the parallel hierarchy built specifically for that job, **Reader** and **Writer**, why Java maintains two entirely separate stream hierarchies instead of one, and the bridge classes that connect them.

---

## 1. The Character Stream Hierarchy

**Reader** and **Writer** are the abstract root classes of Java's character based I/O, living in java.io alongside InputStream and OutputStream. Reader defines the contract for reading characters in, Writer defines the contract for writing characters out, and every concrete text handling class in Java extends one of these two, mirroring the shape of the byte stream hierarchy exactly.  
Just as InputStream and OutputStream cannot be instantiated directly, Reader and Writer are abstract, a program always works through a concrete subclass such as FileReader or BufferedReader, calling the read() and write() methods those subclasses inherit from their abstract parent.

![Reader is the abstract root with FileReader, InputStreamReader and BufferedReader extending it, and Writer is the abstract root with FileWriter, OutputStreamWriter and BufferedWriter extending it](images/character-streams/1784367620634-200055178.png)

*A second, parallel hierarchy, this one built entirely around characters instead of bytes.*

---

## 2. Why a Separate Hierarchy Exists

It would have been possible to build all of Java's text handling directly on top of InputStream and OutputStream, treating text as just another kind of bytes. Java deliberately did not take that path, because a raw byte stream has no concept of **character encoding**, the rules that map a sequence of bytes to an actual character such as UTF-8, UTF-16, or the older ISO-8859-1.  
Reader and Writer exist specifically to own that decoding and encoding step. Every Reader converts incoming bytes into char values using a specific encoding before handing them to the program, and every Writer does the reverse, converting the program's char values into the correct bytes for that same encoding before they reach the destination.

![Byte streams move raw bytes from zero to two five five with no interpretation, while character streams move decoded characters and are encoding aware](images/character-streams/1784367622954-503764363.png)

*The dividing line from Byte Streams still holds: raw bytes on one side, decoded, encoding aware characters on the other.*

> **A Single Character Can Span Multiple Bytes**
>
> In UTF-8, plain ASCII characters like the letter e take one byte, but many other characters, accented letters, characters from non-Latin scripts, emoji, take two, three, or even four bytes. Reading such text through a raw InputStream one byte at a time risks splitting a multi byte character across two separate read calls, corrupting it. Reader classes handle this correctly because decoding is their entire job.

![A plain letter takes one byte in UTF-8, an accented letter takes two bytes, and reading raw bytes without proper decoding risks splitting a multi byte character in half](images/character-streams/1784367628424-316754412.png)

*This exact bug, a character silently corrupted mid stream, is what Reader was built to prevent.*

---

## 3. FileReader and FileWriter

**FileReader** and **FileWriter** are the character stream equivalents of FileInputStream and FileOutputStream from the previous topic, reading from and writing to a file, but working in terms of characters instead of raw bytes. FileReader's read() method returns the next character as an int, or -1 at end of stream, exactly the same convention InputStream used for bytes.  
FileWriter mirrors this with write(), and like FileOutputStream, its constructor accepts an optional boolean append flag to control whether writing starts fresh or continues after the file's existing content.

```java
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;

public class ReadAndWriteText {
    public static void main(String[] args) throws IOException {
        try (FileWriter writer = new FileWriter("notes.txt")) {
            writer.write("Reader and Writer handle text.\n");
        }

        try (FileReader reader = new FileReader("notes.txt")) {
            int c;
            while ((c = reader.read()) != -1) {
                System.out.print((char) c);
            }
        }
    }
}
```

> **FileReader and FileWriter Use the Platform Default Encoding**
>
> A plain FileReader or FileWriter decodes and encodes text using the JVM's platform default character encoding, whatever that happens to be on the machine running the program. This works fine for quick scripts, but it means the exact same code can behave differently across machines, which is precisely why InputStreamReader and OutputStreamWriter, covered next, let a program specify the encoding explicitly.

---

## 4. InputStreamReader and OutputStreamWriter, the Bridge Classes

**InputStreamReader** and **OutputStreamWriter** sit at the exact seam between the two hierarchies from Byte Streams and this topic. InputStreamReader wraps any InputStream and exposes it as a Reader, decoding the underlying bytes into characters, while OutputStreamWriter wraps any OutputStream and exposes it as a Writer, encoding characters back into bytes.  
Both constructors accept an explicit **Charset** or charset name, which is the reliable way to guarantee a program reads and writes text using a known encoding regardless of the machine it runs on, rather than silently depending on the platform default the way plain FileReader and FileWriter do.

![InputStreamReader bridges a raw byte source into decoded characters for the program, and OutputStreamWriter bridges characters from the program into encoded bytes for a destination](images/character-streams/1784367626631-172502433.png)

*These two classes are the literal bridge between the byte world and the character world.*

```java
import java.io.*;
import java.nio.charset.StandardCharsets;

public class ExplicitEncoding {
    public static void main(String[] args) throws IOException {
        try (InputStreamReader reader = new InputStreamReader(
                new FileInputStream("notes.txt"), StandardCharsets.UTF_8)) {
            int c;
            while ((c = reader.read()) != -1) {
                System.out.print((char) c);
            }
        }
    }
}
```

> **This Is Exactly What System.out and Console Input Use Underneath**
>
> System.out is a PrintStream wrapping an underlying OutputStream, and behind the scenes the JVM uses an OutputStreamWriter to translate the characters a program prints into the correct bytes for the console's encoding. The bridge classes covered here are not a rarely used corner of the API, they quietly sit underneath some of the most commonly used I/O objects in Java.

---

## 5. A Real Example: Copying a Text File Character by Character

Bringing FileReader and FileWriter together produces the character stream equivalent of the byte by byte copy from the previous topic, this time working correctly with text and encoding rather than raw bytes.

```java
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;

public class CopyTextFile {
    public static void main(String[] args) throws IOException {
        try (FileReader reader = new FileReader("source.txt");
             FileWriter writer = new FileWriter("copy.txt")) {

            char[] buffer = new char[4096];
            int charsRead;
            while ((charsRead = reader.read(buffer)) != -1) {
                writer.write(buffer, 0, charsRead);
            }
        }
        System.out.println("Text copy complete");
    }
}
```

![FileReader reads characters from source dot txt into an in memory char buffer, and FileWriter writes that buffer out to copy dot txt](images/character-streams/1784367630313-500527738.png)

*Reading into a char array and writing it back out in one call, the same buffering idea from Byte Streams, applied at the character level.*

---

## 6. Buffering Character Streams and Where BufferedReader Fits

Just as BufferedInputStream and BufferedOutputStream reduce system calls for byte streams, **BufferedReader** and **BufferedWriter** wrap a Reader or Writer with an internal character buffer, reducing the number of underlying read and write operations. BufferedReader was already covered in an earlier module for its convenient readLine() method, which reads an entire line of text at once, a method plain FileReader does not have at all.  
The pattern from that module still applies directly here, BufferedReader typically wraps a FileReader or an InputStreamReader, adding both a performance benefit and a genuinely useful line oriented API on top of it.

| Concern | Byte Streams (InputStream, OutputStream) | Character Streams (Reader, Writer) |
|---|---|---|
| Unit moved | Raw bytes, 0 to 255 | Decoded characters |
| Encoding awareness | None, bytes are bytes | Built in, every Reader and Writer decodes or encodes |
| Right data for | Images, audio, binary formats | Text, source code, JSON, log files |
| File level class | FileInputStream, FileOutputStream | FileReader, FileWriter |
| Bridge class | Not applicable | InputStreamReader, OutputStreamWriter connect back to bytes |

---

## 7. Key Takeaways

- **Reader** and **Writer** are the abstract root classes of Java's character based I/O, a hierarchy that parallels InputStream and OutputStream from Byte Streams but is built specifically around decoded text.
- The separate hierarchy exists because text requires **character encoding** awareness, byte streams have no concept of it and can silently split a multi byte character across reads.
- **FileReader** and **FileWriter** read from and write to files as characters, using the platform default encoding unless an explicit encoding is specified.
- **InputStreamReader** and **OutputStreamWriter** are the bridge classes connecting a byte stream to a character stream, and they are the recommended way to specify an explicit Charset rather than relying on the platform default.
- BufferedReader and BufferedWriter add the same buffering benefit to character streams that BufferedInputStream and BufferedOutputStream add to byte streams, and BufferedReader's readLine() has no byte stream equivalent.
- The next topic, **Socket Programming**, moves both of these hierarchies out of the filesystem entirely and into network communication between two programs.
