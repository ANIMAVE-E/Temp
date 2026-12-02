# Character Operations

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/character-operations

A single character in Java is represented by the char primitive, and underneath the friendly single-quoted syntax like 'A', a char is really just a 16-bit number, which is exactly what makes it possible to do arithmetic directly on characters. The Character class is char's wrapper, providing a full set of static classification methods, isDigit, isLetter, isUpperCase, and more, plus the object form needed whenever a char has to be treated as an Object.  
This topic covers the Character wrapper class, the standard character testing methods, how char arithmetic and char to int conversions actually work, and a real example of scanning text character by character.

---

## 1. char Is a Primitive, Character Is Its Wrapper Class

char is one of Java's eight primitive types, holding a single 16-bit character code, written with single quotes, like char initial = 'R';. Character (java.lang.Character) is the corresponding wrapper class, an ordinary object that holds one char value inside it, used whenever a char needs to behave like an Object, for example being stored in a List<Character>, since generic collections cannot hold primitives directly.

Java converts automatically between the two through **autoboxing** and **unboxing**: assigning a char where a Character is expected wraps it in a Character object behind the scenes, and reading a Character back out where a char is expected unwraps it again, both without any explicit cast written by the programmer.

![A plain char is stored directly with no object involved, autoboxing it into a Character creates a real object on the heap holding that same value](images/character-operations/1784225728040-204187470.png)

*char is a raw value, Character wraps that value in an object when one is needed.*

```java
char c = 'A';                 // a plain primitive, no object involved
Character boxed = c;          // autoboxed into a Character object automatically

java.util.List<Character> letters = new java.util.ArrayList<>();
letters.add('x'); // autoboxed on the way in
char first = letters.get(0); // unboxed back to a plain char automatically
```

> **Reach for char in ordinary code, Character only when an object is required**
>
> A plain char is lighter weight and avoids unnecessary object creation. Character exists specifically for the cases where the type system requires an actual object, generics, collections, and the static utility methods covered next.

---

## 2. Testing Characters: The Character Static Methods

Character provides a full set of static classification methods that take a char and return a boolean describing what kind of character it is. isDigit(c) checks for a decimal digit, isLetter(c) checks for an alphabetic letter, isUpperCase(c) and isLowerCase(c) check letter case, isWhitespace(c) checks for a space, tab, newline, or similar, and isLetterOrDigit(c) combines the letter and digit checks into one.

![One char value can be run through several independent Character test methods, isDigit, isLetter, isUpperCase, and isWhitespace, each answering one specific question](images/character-operations/1784225730147-156112203.png)

*Each is method answers exactly one narrow question about a single character.*

```java
System.out.println(Character.isDigit('7'));       // true
System.out.println(Character.isLetter('7'));      // false
System.out.println(Character.isLetter('Q'));       // true
System.out.println(Character.isUpperCase('Q'));    // true
System.out.println(Character.isUpperCase('q'));    // false
System.out.println(Character.isWhitespace(' '));   // true
System.out.println(Character.isLetterOrDigit('_')); // false, an underscore is neither
```

| Method | Returns true for |
|---|---|
| Character.isDigit(c) | A decimal digit, 0 through 9 |
| Character.isLetter(c) | An alphabetic letter, in any script Unicode recognizes as a letter |
| Character.isUpperCase(c) | An uppercase letter |
| Character.isWhitespace(c) | A space, tab, newline, or similar spacing character |
| Character.isLetterOrDigit(c) | Either a letter or a digit, never punctuation or symbols |

> **These are the character level equivalent of String's own case and content checks**
>
> String has no direct isDigit or isLetter of its own, checking every character of a String against these rules is exactly what looping over it with charAt() or toCharArray() and calling these Character methods is for.

---

## 3. char Is Secretly a Number: Char Arithmetic

Every char value is really a 16-bit unsigned number underneath, a UTF-16 code unit. 'A' is stored as the number 65, 'B' as 66, and so on. Because of this, Java allows ordinary arithmetic directly on char values: when a char appears in an arithmetic expression, it is automatically promoted to int, the math is performed as plain integer arithmetic, and the result comes back as an int, not a char.

![Adding 1 to the char A promotes it to the int 65, adds 1 to get 66, and an explicit cast back to char turns 66 into the letter B](images/character-operations/1784225732182-956486094.png)

*Char arithmetic runs entirely as int arithmetic underneath, with the char to int conversion happening automatically.*

```java
char a = 'A';
int nextCode = a + 1;       // 66, computed as plain int arithmetic
char next = (char) (a + 1); // B, cast back down to char explicitly

// Compound assignment operators cast back to char implicitly
char letter = 'A';
letter++;
System.out.println(letter); // B
```

> **This is exactly how manual case shifting and Caesar-cipher style logic works**
>
> The uppercase and lowercase letters sit a fixed distance apart in the character set, 'a' minus 'A' is 32, so char shifted = (char) (c + 32); manually shifts an uppercase letter to lowercase. Character.toLowerCase() should still be preferred in real code, this is just what it is doing internally.

---

## 4. Converting Between char and int

Assigning a char to an int is a **widening** conversion, always allowed automatically with no cast needed, since every possible char value fits inside an int with room to spare. Assigning an int to a char is the reverse, a **narrowing** conversion, which requires an explicit cast, because not every int value fits inside char's 16-bit range.

![Converting a char to an int is always automatic since every char value fits, converting an int to a char needs an explicit cast since not every int value fits](images/character-operations/1784225734674-615856446.png)

*Widening from char to int is free, narrowing from int to char needs an explicit cast.*

```java
char letter = 'A';
int code = letter;          // 65, implicit widening, no cast needed

int rawCode = 66;
char fromCode = (char) rawCode; // B, explicit narrowing cast required

char direct = 66; // legal without a cast: 66 is a compile time constant that fits inside char's range
```

> **A compile-time constant is the one exception to the narrowing cast rule**
>
> char direct = 66; compiles without a cast because the compiler can see at compile time that 66 fits inside char's valid range. The same assignment from a variable, char c = someIntVariable;, always requires an explicit cast, even if that variable happens to hold 66 at runtime, because the compiler cannot prove that in general.

---

## 5. Character.toUpperCase() and toLowerCase(): The Static, Single-Character Versions

Character also has its own toUpperCase(char) and toLowerCase(char) static methods, distinct from String's instance methods of the same name covered earlier in this module. Character's versions take one char and return one converted char, rather than operating on an entire String.

![Character.toUpperCase applied to the char a returns the char A, operating on a single character rather than a whole String](images/character-operations/1784225736731-799405771.png)

*The Character versions work one character at a time, not on a whole String at once.*

```java
char lower = 'a';
char upper = Character.toUpperCase(lower);
System.out.println(upper); // A

System.out.println(Character.toLowerCase('Z')); // z
```

---

## 6. A Real Example: Scanning a Password Character by Character

A common real task is validating that a password contains a mix of character types, letters, digits, and other symbols, which requires inspecting the String one character at a time rather than treating it as a single block of text.

![A password string is scanned one character at a time, each character classified as a letter, a digit, or something else, with running counts updated as the loop proceeds](images/character-operations/1784225738807-104582464.png)

*Character by character scanning is the standard technique whenever a rule depends on individual character types.*

```java
String password = "Passw0rd!";
int letters = 0, digits = 0, others = 0;

for (char c : password.toCharArray()) {
    if (Character.isLetter(c)) {
        letters++;
    } else if (Character.isDigit(c)) {
        digits++;
    } else {
        others++;
    }
}

System.out.println("letters=" + letters + " digits=" + digits + " others=" + others);
// letters=7 digits=1 others=1

boolean strongEnough = letters > 0 && digits > 0 && others > 0;
System.out.println(strongEnough); // true, all three character types are present
```

> **toCharArray() is the standard bridge from a String to per-character processing**
>
> It returns a plain char array holding every character in order, ready for an ordinary for-each loop, which is exactly the pattern used whenever logic needs to reason about one character at a time rather than the String as a whole.

---

## 7. Key Takeaways

- char is a primitive holding a single 16-bit character code, Character is its wrapper class, used whenever a char must be treated as an Object, such as inside a generic collection.
- Character provides static classification methods, isDigit, isLetter, isUpperCase, isLowerCase, and isWhitespace among them, each answering one specific question about a single char.
- A char is really a number underneath, so ordinary arithmetic works directly on it, the result of that arithmetic comes back as an int and needs an explicit cast back to char if a char is needed.
- Converting a char to an int is always an automatic widening conversion, converting an int to a char is a narrowing conversion that requires an explicit cast, except for a compile time constant that already fits in char's range.
- Character.toUpperCase(char) and Character.toLowerCase(char) are the single character equivalents of String's own toUpperCase() and toLowerCase() instance methods.
- toCharArray() combined with a for-each loop and the Character test methods is the standard pattern for validating or classifying a String one character at a time.
