# StringBuilder

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/stringbuilder

String is immutable, which is exactly what makes building up a long piece of text through repeated concatenation so wasteful, every single += or + allocates a brand new object and copies everything built so far into it. **StringBuilder** exists specifically to fix this: a genuinely mutable sequence of characters that can be appended to, inserted into, and edited in place, all without throwing away and rebuilding an object on every step.  
This topic covers creating a StringBuilder, its core editing methods, append, insert, delete, and reverse, exactly why it is dramatically faster than String concatenation inside a loop, and how its internal capacity actually works.

---

## 1. Why StringBuilder Exists: The Concatenation Problem

Building a string of length n by concatenating one small piece at a time inside a loop, result = result + piece, has to copy the entire string built so far into a new object on every single iteration, since String can never be edited in place. Across n iterations that adds up to roughly 1 + 2 + 3 and so on up to n characters copied in total, which grows proportionally to n squared as n gets larger, not to n.

StringBuilder solves this by keeping one single mutable buffer behind the scenes. Appending onto it edits that buffer directly, copying only the new characters being added, not everything that came before. Across n appends the total work stays proportional to n, dramatically cheaper once a loop runs more than a handful of times.

![String concatenation in a loop rebuilds and recopies everything built so far on every step, StringBuilder instead appends directly into one mutable buffer](images/stringbuilder/1784225660361-224667883.png)

*The difference is between recopying everything on every step and appending only the new piece.*

| Approach | Work for n Appends | Object Created Per Append |
|---|---|---|
| String concatenation (+= in a loop) | Roughly proportional to n squared | Yes, a brand new String every time |
| StringBuilder.append() | Roughly proportional to n | No, edits the same mutable buffer |

> **A single concatenation outside a loop is completely fine**
>
> name = name + " Jr."; written once is negligible overhead. The cost only becomes real once concatenation happens repeatedly, inside a loop building up a longer piece of text over many steps.

---

## 2. Creating a StringBuilder

The no argument constructor, new StringBuilder(), starts with an empty buffer and a default capacity of 16 characters. Passing an initial String, new StringBuilder("Hi"), starts the buffer with that content already in place, with capacity set to that content's length plus 16 more room to grow into. Passing an int instead, new StringBuilder(50), reserves that much capacity upfront with no content yet.

![A default StringBuilder starts empty with capacity 16, one built from an initial String starts with that content plus extra room to grow](images/stringbuilder/1784225663139-500226993.png)

*The starting capacity, not just the content, is chosen differently depending on the constructor used.*

```java
StringBuilder empty = new StringBuilder();          // "", capacity 16
StringBuilder greeting = new StringBuilder("Hi");    // "Hi", capacity 2 + 16 = 18
StringBuilder reserved = new StringBuilder(100);     // "", capacity 100

System.out.println(empty.length());    // 0
System.out.println(greeting.length()); // 2
```

---

## 3. append(): Adding to the End

append() adds text onto the end of the buffer in place and returns the same StringBuilder, which is what makes chained calls like sb.append("a").append(1).append(true) possible: each call returns this, so the next append can be called directly on the result. append() is overloaded for String, char, int, double, boolean, and most other common types, automatically converting the value to its text form.

![Two chained append calls each add their text directly onto the same buffer, growing it in place](images/stringbuilder/1784225665646-643176450.png)

*Chained append calls build up the buffer step by step, all on one object.*

```java
StringBuilder sb = new StringBuilder();
sb.append("Order ").append("A101").append(" processed");

System.out.println(sb.toString()); // Order A101 processed

StringBuilder mixed = new StringBuilder();
mixed.append("Total: ").append(42).append(", Paid: ").append(true);
System.out.println(mixed); // Total: 42, Paid: true, println calls toString() automatically
```

> **toString() hands the finished result back as an ordinary immutable String**
>
> A StringBuilder is a building tool, not a final result. Once the text is fully assembled, calling toString() converts it to a normal String, ready to be returned, logged, or stored.

---

## 4. insert(): Adding at a Specific Position

insert(offset, value) places new text at a chosen index instead of only at the end, shifting every character already at or after that index further to the right to make room. Like append(), it is overloaded for many value types and returns the same StringBuilder for chaining.

![Inserting a comma at index 5 in Hello World shifts the space and everything after it one position to the right](images/stringbuilder/1784225667778-525174694.png)

*insert makes room by shifting the rest of the buffer, it never overwrites existing characters.*

```java
StringBuilder sb = new StringBuilder("Hello World");
sb.insert(5, ",");
System.out.println(sb); // Hello, World, the comma landed right before the space
```

---

## 5. delete() and deleteCharAt(): Removing Characters

delete(start, end) removes the characters from index start up to, but not including, index end, exactly like the end index rule in String's substring(). deleteCharAt(index) removes exactly one character at that index. Both edit the buffer in place and return the same StringBuilder.

![delete(5, 7) removes the comma and the following space from Hello, World, leaving HelloWorld](images/stringbuilder/1784225670557-182949668.png)

*delete works on an index range, the end index is excluded just like substring.*

```java
StringBuilder sb = new StringBuilder("Hello, World");
sb.delete(5, 7);
System.out.println(sb); // HelloWorld, the comma and the space are both gone

StringBuilder sb2 = new StringBuilder("Hello!!!");
sb2.deleteCharAt(7).deleteCharAt(6).deleteCharAt(5);
System.out.println(sb2); // Hello, all three exclamation marks removed one at a time
```

> **Deleting repeatedly from the end works right to left**
>
> Removing the last character three times in a row has to use the shrinking length each time, deleteCharAt(7) then deleteCharAt(6) then deleteCharAt(5), not the same index three times, since the buffer gets shorter after every call.

---

## 6. reverse(): Reversing In Place

reverse() flips the entire contents of the buffer end to end, in place, and returns the same StringBuilder. It is the standard building block for reversing a String in Java, since String itself has no reverse method of its own.

![Calling reverse on a buffer holding hello flips it in place to olleh](images/stringbuilder/1784225672193-748021495.png)

*reverse edits the same buffer, it does not build a second one.*

```java
String original = "hello";
String reversed = new StringBuilder(original).reverse().toString();
System.out.println(reversed); // olleh
```

---

## 7. Capacity: How the Internal Buffer Actually Grows

length() reports how many characters are currently in the buffer, capacity() reports how much room the internal array actually has reserved, and the two are usually different numbers. A fresh, empty StringBuilder has length 0 but capacity 16, meaning sixteen characters can be appended before the buffer needs to grow at all.

When an append would exceed the current capacity, the internal array is reallocated to a larger size, roughly double the old capacity, and every existing character is copied into it once. This reallocation happens only occasionally, not on every single append, which is exactly why the total cost of building up a long string with StringBuilder stays proportional to its final length rather than to its length squared.

![Appending while there is still room reuses the existing buffer, appending past the current capacity triggers one reallocation and copy into a roughly doubled buffer](images/stringbuilder/1784225674005-649151351.png)

*Growth happens in occasional large jumps, not on every append, which keeps the average cost low.*

```java
StringBuilder sb = new StringBuilder();
System.out.println(sb.capacity()); // 16
System.out.println(sb.length());   // 0

sb.append("this sentence is longer than sixteen characters");
System.out.println(sb.length());   // 49
System.out.println(sb.capacity()); // grown automatically to fit, and then some, no manual resizing needed

sb.ensureCapacity(200); // explicitly reserve room upfront if a large final size is already known
```

> **Pre-sizing with ensureCapacity() or the constructor helps in tight loops**
>
> If the roughly final length is already known ahead of time, for example when building a report of a known number of rows, passing that size to the constructor or calling ensureCapacity() upfront avoids even the occasional reallocation StringBuilder would otherwise perform automatically.

---

## 8. A Real Example: Building a Report in a Loop

A common everyday case is turning a list of records into one formatted block of text, a report, a log summary, an email body, by looping over the records and appending one formatted line per record. This is exactly the scenario where String concatenation gets expensive and StringBuilder is the right tool.

```java
java.util.List<String> orderIds = java.util.List.of("A101", "A102", "A103");

StringBuilder report = new StringBuilder("Order Report:\n");
for (String id : orderIds) {
    report.append("- Order ").append(id).append(" processed\n");
}

String finalReport = report.toString();
System.out.println(finalReport);
// Order Report:
// - Order A101 processed
// - Order A102 processed
// - Order A103 processed
```

> **StringBuilder.equals() compares object identity, not content, a real trap**
>
> Unlike String, StringBuilder does not override equals(), so two different StringBuilder objects holding identical text are not equal by equals(). Compare their finished text with sb1.toString().equals(sb2.toString()), or use someString.contentEquals(sb) to compare a String against a StringBuilder's content directly.

---

## 9. Key Takeaways

- StringBuilder is a mutable sequence of characters, built specifically to avoid the cost of String concatenation inside a loop, where every += would otherwise allocate and copy a brand new object.
- Building an n-character string with repeated String concatenation does roughly n squared work in total, StringBuilder does roughly n, since it edits one buffer in place instead of rebuilding from scratch every step.
- append(), insert(), delete(), deleteCharAt(), and reverse() all edit the same underlying buffer and return the same StringBuilder, which is what enables chaining calls together.
- length() is how many characters are currently stored, capacity() is how much room the internal array has reserved, a fresh StringBuilder starts with capacity 16 and grows automatically, roughly doubling, only when it actually needs to.
- toString() converts the finished buffer into an ordinary, immutable String, the natural last step once building is complete.
- StringBuilder does not override equals() to compare content the way String does, comparing two StringBuilders directly with equals() checks object identity, not text.
