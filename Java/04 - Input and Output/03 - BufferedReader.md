# BufferedReader

*Java › Input and Output*

Source: https://algorithmxlr8.io/languages/java/module-4-input-and-output/bufferedreader

Scanner is easy to use, but it is not the fastest or the only way to read console input in Java. **java.io.BufferedReader** is the alternative most experienced developers reach for when speed or precise line by line control matters.  
This topic covers setting BufferedReader up, reading lines with it, why it forces you to handle a checked exception, and when it genuinely beats Scanner.

---

## 1. Why Scanner Is Not Always Enough

Scanner is convenient because it does two jobs at once: it reads raw text and it parses that text into typed values like int or double. That convenience has a cost, Scanner uses regular expressions internally to recognize tokens, which is noticeably slower than reading plain text.

For everyday programs this cost is irrelevant, but for programs that read a very large number of lines, tens of thousands or more, that per token parsing overhead adds up into a real, measurable slowdown. BufferedReader avoids it by doing exactly one job well: reading text, quickly, one line at a time.

---

## 2. Setting Up BufferedReader

BufferedReader lives in the **java.io** package and does not read directly from System.in on its own, it wraps another Reader. Since System.in is an **InputStream**, a stream of raw bytes, it first has to pass through an **InputStreamReader**, which converts those bytes into characters using the platform's default text encoding.

![System.in is wrapped by InputStreamReader, which is wrapped by BufferedReader](images/bufferedreader/1784216749583-988088705.png)

*Each layer adds one capability: byte to character conversion, then buffering, on top of the raw stream.*

```java
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

public class BufferedReaderSetup {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        System.out.print("Enter your name: ");
        String name = br.readLine();
        System.out.println("Hello, " + name + "!");
    }
}
```

> **What buffering actually does**
>
> Without buffering, each character read could trigger a separate, relatively expensive request to the operating system. BufferedReader reads a large chunk of characters into memory at once, then serves individual reads from that in memory chunk, which is far faster for anything beyond trivial input.

---

## 3. Reading Lines with readLine

BufferedReader's core method is **readLine()**, which reads and returns one full line of text as a String, not including the line terminator. When the input source has no more lines left, readLine returns **null** instead of throwing an exception, which is the standard way to detect end of input.

![Repeatedly calling readLine and checking for null is the standard pattern for consuming all available input](images/bufferedreader/1784216751891-59199059.png)

*This null check replaces the hasNextLine style check that Scanner provides.*

```java
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

public class ReadAllLines {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        String line;
        while ((line = br.readLine()) != null) {
            System.out.println("You typed: " + line);
        }
        br.close();
    }
}
```

---

## 4. Parsing Numbers from a Line

Unlike Scanner, BufferedReader has no nextInt or nextDouble, readLine always returns a plain String. Any conversion to a number is your responsibility, typically done with **Integer.parseInt** or **Double.parseDouble**, often after splitting a line on whitespace first.

![A line of space separated numbers is split into string tokens, then each token is parsed into a real int](images/bufferedreader/1784216753549-222446655.png)

*This same split then parse pattern reappears constantly whenever a line packs more than one value.*

```java
BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
String line = br.readLine();          // e.g. "12 45 78"
String[] parts = line.trim().split("\\s+");
int sum = 0;
for (String part : parts) {
    sum += Integer.parseInt(part);
}
System.out.println("Sum: " + sum);
```

> **trim before you split**
>
> Calling trim() before split() removes stray leading or trailing spaces on the line. Without it, a line with a leading space can produce an empty first token, which Integer.parseInt then rejects with a NumberFormatException.

---

## 5. Handling IOException

readLine() is declared to throw **IOException**, a **checked exception**, meaning the compiler forces you to either catch it or declare that your method also throws it. This is one of the clearest differences from Scanner, whose reading methods do not force any such handling.

![Every call to readLine can fail, so Java requires the failure to be either caught or explicitly declared](images/bufferedreader/1784216755047-785628437.png)

*The compiler will not let this checked exception be silently ignored, unlike Scanner's unchecked exceptions.*

```java
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

public class SafeRead {
    public static void main(String[] args) {
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
            String line = br.readLine();
            System.out.println("Read: " + line);
        } catch (IOException e) {
            System.err.println("Failed to read input: " + e.getMessage());
        }
    }
}
```

> **Why this matters for correctness, not just style**
>
> IOException exists because reading from a stream is inherently something that can go wrong, the source could be closed, disconnected, or the underlying device could fail mid read. Forcing an explicit response to that possibility is a deliberate Java design choice, not boilerplate for its own sake.

---

## 6. BufferedReader versus Scanner

Neither class is universally better, they trade convenience for speed in opposite directions. Scanner gives you typed reads and no forced exception handling, BufferedReader gives you faster raw text reads and full control over parsing.

![On very large input, Scanner's per token parsing overhead becomes a real, measurable slowdown compared to BufferedReader](images/bufferedreader/1784216756683-442219556.png)

*This difference is the main reason BufferedReader is the default choice in competitive programming.*

| Aspect | Scanner | BufferedReader |
|---|---|---|
| Package | java.util | java.io |
| Typed reading methods | Yes, nextInt, nextDouble, and more | No, only readLine returns a String |
| Exception handling | Unchecked exceptions only | Forces handling of checked IOException |
| Speed on large input | Slower, regex based token parsing | Faster, simple buffered character reads |
| Best for | Small programs, quick typed input | Large input, performance sensitive parsing |

![A quick rule of thumb for picking between the two based on input size and convenience needs](images/bufferedreader/1784216758232-14590351.png)

*When in doubt for a short program, Scanner's convenience usually wins, reach for BufferedReader once performance is a concern.*

---

## 7. A Complete Example

Here is a small program in the classic competitive programming shape: the first line gives a count, and each following line holds one record to parse and total up, all read efficiently with BufferedReader.

```java
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

public class ScoreTotal {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));

        int studentCount = Integer.parseInt(br.readLine().trim());
        int grandTotal = 0;

        for (int i = 0; i < studentCount; i++) {
            String[] parts = br.readLine().trim().split("\\s+");
            String studentName = parts[0];
            int score = Integer.parseInt(parts[1]);
            grandTotal += score;
            System.out.println(studentName + " scored " + score);
        }

        System.out.println("Class total: " + grandTotal);
        br.close();
    }
}
```

---

## 8. Key Takeaways

- **BufferedReader**, from java.io, wraps an InputStreamReader around System.in to read buffered, plain text quickly.
- **readLine()** returns one line as a String, or **null** once the input source is exhausted, that null check is how you detect the end.
- BufferedReader has no built in type conversion, numbers must be parsed manually with Integer.parseInt or Double.parseDouble after splitting a line.
- readLine() throws a checked **IOException**, which Java forces you to catch or declare, unlike Scanner's reading methods.
- BufferedReader is generally faster than Scanner on large input, making it the preferred choice for performance sensitive or competitive programming style problems.
