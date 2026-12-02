# String Comparison

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/string-comparison

Comparing two Strings looks like it should be the simplest thing in the language, and it is exactly where a huge number of Java beginners get burned. The == operator and the .equals() method answer two genuinely different questions, and the string pool from the previous topic makes == appear to work correctly just often enough to build dangerously false confidence.  
This topic covers all four ways to compare Strings, ==, equals(), equalsIgnoreCase(), and compareTo(), and walks through exactly why == sometimes looks right for literals and then fails the moment a String comes from anywhere else, like user input.

---

## 1. == Compares References, Not Content

For any reference type, including String, the == operator compares whether two variables point at the **exact same object** in memory, not whether the objects hold equal content. Two entirely separate String objects that happen to contain identical characters are, as far as == is concerned, completely different things.

![Two different String objects holding the same text cat are stored at different memory addresses, so == comparing those addresses returns false](images/string-comparison/1784223443917-559937768.png)

*a == b asks are these the same object, never are these the same text.*

```java
String a = "cat";
String b = new String("cat");

System.out.println(a == b); // false, two separate objects, even though the text matches
```

> **== on Strings compiles fine and is almost never what you actually want**
>
> Unlike some languages, Java never rejects a == comparison between two Strings as an error, it silently compiles and runs, comparing object identity. This is exactly what makes the mistake so easy to write and so easy to miss in review.

---

## 2. .equals(): Comparing Actual Content

String overrides the .equals() method (inherited from Object) to compare the actual sequence of characters in both Strings, case-sensitively, character by character. Two different objects with identical content are considered equal by .equals(), regardless of how each object happened to be created.

![Two different String objects with identical content are compared by equals, which looks at the characters themselves and returns true](images/string-comparison/1784223447171-904895146.png)

*a.equals(b) asks do these hold the same text, which is almost always the real question.*

```java
String a = "cat";
String b = new String("cat");

System.out.println(a.equals(b)); // true, same characters, object identity is irrelevant here
System.out.println(a.equals("Cat")); // false, equals() is case sensitive
```

> **.equals() is the correct default choice for comparing String content**
>
> Unless there is a specific reason to check object identity itself, comparing two Strings should almost always be done with .equals(), never ==.

---

## 3. .equalsIgnoreCase(): Content Comparison Without Case Sensitivity

.equalsIgnoreCase() behaves exactly like .equals(), except it treats corresponding uppercase and lowercase letters as matching. It is the natural choice for things like comparing email addresses, usernames, or command keywords, where a user might reasonably type either case and still mean the same value.

```java
String input = "YES";
System.out.println(input.equals("yes"));            // false, case sensitive
System.out.println(input.equalsIgnoreCase("yes"));  // true, case is ignored
```

> **Do not build case insensitive comparisons out of toUpperCase() plus equals()**
>
> input.toUpperCase().equals("YES") works, but it allocates an extra String object and is more to read than input.equalsIgnoreCase("yes"), which does the same comparison directly and more efficiently.

---

## 4. compareTo(): Lexicographic Ordering

.compareTo(other) returns an int describing the relative order of two Strings: a negative number if this String comes before other, zero if the two are equal, and a positive number if this String comes after other. Ordering is **lexicographic**, based directly on the numeric character codes, effectively dictionary order for ordinary text.

The exact magnitude of the returned number is the difference between the character codes at the first position the two Strings disagree, or the difference in length when one String is a prefix of the other. Most code only ever checks the sign, negative, zero, or positive, not the exact number. A case insensitive version, compareToIgnoreCase(), also exists.

![Comparing apple to banana, the first differing letters are a and b, and a comes first, so the comparison is negative](images/string-comparison/1784223453556-570590934.png)

*compareTo walks both strings together and stops at the first character that differs.*

```java
System.out.println("apple".compareTo("banana")); // negative, apple comes first
System.out.println("banana".compareTo("apple"));  // positive, banana comes after
System.out.println("apple".compareTo("apple"));   // 0, equal

String[] names = {"Zoya", "Amit", "Kabir"};
java.util.Arrays.sort(names); // uses compareTo() internally
System.out.println(java.util.Arrays.toString(names)); // [Amit, Kabir, Zoya]
```

---

## 5. The Pool Gotcha: Why == Sometimes Looks Right for Literals

Here is the trap. Two string literals with identical content are, thanks to the string pool covered in the previous topic, usually the exact same object, so == between them returns true, purely as a side effect of pool reuse, not because == is somehow comparing content.

![Two literals with the same content are pooled to a single shared object, so comparing them with double equals happens to return true](images/string-comparison/1784223450644-849155628.png)

*This true result is a coincidence of pooling, not proof that double equals compares content.*

```java
String a = "cat";
String b = "cat";

System.out.println(a == b); // true, but only because both literals share one pooled object
```

> **This "works by accident" is exactly what makes the bug so dangerous**
>
> A developer who tests only with literals during development sees == "work" every single time, builds false confidence in it, ships it, and then watches it silently fail the moment a real String enters the picture through user input, a database read, or file parsing, none of which produce pooled objects.

---

## 6. Compile Time Concatenation Still Pools, Runtime Concatenation Does Not

The pool trap goes one level deeper. Concatenating two string literals with + is evaluated by the compiler itself when both sides are constants, producing one folded literal that is pooled exactly like any other literal. But the moment a variable is involved in the concatenation, the + has to run at execution time instead, building a brand new object that is never added to the pool.

![A concatenation of two literal pieces is folded into one pooled literal at compile time, but concatenating a literal with a variable happens at runtime and never touches the pool](images/string-comparison/1784223455069-999495948.png)

*Only compile time constant concatenation is pooled, runtime concatenation never is.*

```java
String a = "hello";
String b = "hel" + "lo";       // both sides are constants, folded at compile time into "hello"
System.out.println(a == b);    // true, same pooled object

String suffix = "lo";
String c = "hel" + suffix;     // suffix is a variable, this runs at runtime
System.out.println(a == c);    // false, c is a fresh, unpooled object
System.out.println(a.equals(c)); // true, the content is still identical
```

| Expression | Evaluated | Result Pooled? |
|---|---|---|
| "hel" + "lo" | At compile time, folded into one literal | Yes |
| "hel" + someVariable | At runtime, every time the line executes | No |
| new String("hello") | At runtime, explicitly opts out of pooling | No |

---

## 7. A Real Example: A Login Bug Caused by ==

A login form reads a username typed by the user through something like a Scanner or a text field, then compares it against a stored value to decide whether to grant access. Text read at runtime from a keyboard, a network socket, or a file is built character by character as the program runs, it is never a compile time literal, so it is never pooled.

![Comparing a typed username against a stored value with double equals almost always returns false because the typed text is never pooled, while equals correctly compares the content and grants access](images/string-comparison/1784223457186-225553671.png)

*Using == against user input does not just occasionally fail, it fails essentially every single time.*

```java
String storedUsername = "admin";
String typedUsername = new Scanner(System.in).nextLine(); // the user types: admin

// BUGGY: compares object identity, typedUsername is never pooled
if (storedUsername == typedUsername) {
    System.out.println("Access granted");
} else {
    System.out.println("Access denied"); // this branch runs even though the text matches exactly
}

// CORRECT: compares actual content
if (storedUsername.equals(typedUsername)) {
    System.out.println("Access granted"); // this runs correctly
}
```

> **If a String comparison can involve any runtime-built text, always use equals()**
>
> That includes anything read from a Scanner, a file, a network request, a database row, or built with concatenation involving a variable. The only situation where == on Strings is ever intentional is a rare, explicit check for object identity itself, not content.

---

## 8. Key Takeaways

- == on Strings compares object identity, whether two variables point at the exact same object, never the actual text content.
- .equals() compares the real character content, case-sensitively, and is the correct default choice for comparing what two Strings actually say.
- .equalsIgnoreCase() does the same content comparison while treating matching upper and lower case letters as equal.
- .compareTo() returns a negative, zero, or positive int describing lexicographic order, and is what sorting a String array or list relies on internally.
- Two literals with identical content usually pass a == check only because the string pool happens to reuse one shared object for them, that success is a coincidence of pooling, not evidence == compares content.
- Any String built at runtime, from user input, file reads, network data, or concatenation involving a variable, is never pooled, so == against it will essentially always return false even when the content is an exact match.
