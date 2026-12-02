# Copying Arrays

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/copying-arrays

int[] backup = original; reads like it should make a safe backup copy of an array. It does not copy anything at all, it creates a second name pointing at the exact same array object. Mutating through either name changes the one array both names are looking at.  
This single misunderstanding is behind a huge share of "my array changed on its own" bugs. This topic covers the real ways to actually copy an array, clone(), Arrays.copyOf, and System.arraycopy, plus the deeper trap waiting once that array holds objects instead of plain numbers: the difference between a shallow copy and a genuine deep copy.

---

## 1. Why Assignment Does Not Copy an Array

An array variable holds a reference to the array object on the heap, not the array's data itself, exactly as covered earlier in this module. Writing int[] alias = original; copies that reference, not the underlying array, so alias and original end up pointing at the one, same array object.  
There is no independent second array anywhere after this line runs, just two names for the same thing.

![Both original and alias point at the exact same single array object on the heap after a plain assignment](images/copying-arrays/1784222914593-434407540.png)

*Assignment copies the reference, never the array itself, both names still point at one shared object.*

```java
int[] original = {1, 2, 3};
int[] alias = original; // NOT a copy, just a second name for the same array

alias[0] = 99;
System.out.println(original[0]); // 99, the "original" array changed too
```

> **This is the most common source of "my array changed itself" bugs**
>
> If you ever need a version of an array you can safely modify without affecting the one someone else is holding onto, plain assignment will never give you that. You must reach for one of the actual copying techniques covered below.

---

## 2. clone(): The Quickest Way to Copy

Every array in Java has a built-in clone() method that returns a brand new array object of the same length and element type, with every value copied over individually.

![Calling clone on an original array produces a brand new array object with the same values but its own separate memory](images/copying-arrays/1784222916692-955334463.png)

*clone hands back a genuinely separate array, not another name for the same one.*

```java
int[] original = {1, 2, 3};
int[] copy = original.clone();

copy[0] = 99;
System.out.println(original[0]); // 1, unaffected, this really is a separate array
System.out.println(copy[0]);     // 99
```

> **Array clone is friendlier than Object clone**
>
> Calling clone() on an ordinary class usually needs a cast back to the original type and can throw a checked exception. Arrays are special cased: clone() on an array never needs a cast and never throws, it simply works.

---

## 3. Arrays.copyOf and Arrays.copyOfRange Revisited

Arrays.copyOf and Arrays.copyOfRange, covered in full in the previous topic, are also genuine copying tools, and they can do something clone() cannot: change the size of the result while copying, growing, shrinking, or slicing in the same step that creates the independent new array.

```java
int[] original = {1, 2, 3};
int[] exactCopy = Arrays.copyOf(original, original.length); // an exact-size independent copy

exactCopy[0] = 99;
System.out.println(original[0]); // 1, unaffected
```

> **Reach for copyOf when the size needs to change**
>
> Use clone() when you want an identical-size copy with the least ceremony. Reach for Arrays.copyOf or Arrays.copyOfRange instead the moment you also need the result to be a different length than the original.

---

## 4. System.arraycopy: The Fastest, Most Flexible Option

System.arraycopy is the lowest-level copying tool, and the most flexible: instead of always building a brand new array, it copies a chosen number of elements from a source array into an existing destination array, starting at whatever positions you specify in each. It is also what clone() and Arrays.copyOf actually use internally, which typically makes it the fastest option for large arrays.

![System.arraycopy copies a chosen range from a source array into an existing destination array at a chosen offset](images/copying-arrays/1784222918174-76719109.png)

*Unlike clone or copyOf, arraycopy writes into an array that already exists.*

```java
int[] source = {1, 2, 3, 4, 5};
int[] destination = new int[5];

System.arraycopy(source, 0, destination, 0, source.length);
System.out.println(Arrays.toString(destination)); // [1, 2, 3, 4, 5]

// Copy just a middle slice into an existing array, at a specific offset
int[] merged = new int[10];
System.arraycopy(source, 1, merged, 3, 3);
System.out.println(Arrays.toString(merged)); // [0, 0, 0, 2, 3, 4, 0, 0, 0, 0]
```

> **Five parameters are easy to mix up**
>
> The order is source array, source start index, destination array, destination start index, then number of elements to copy. Swapping any two of these compiles perfectly fine and silently copies the wrong data instead of raising an error.

---

## 5. Comparing the Four Copying Techniques

Each technique is genuinely useful, the right one just depends on whether you need to resize while copying, and whether you already have a destination array you want to copy into.

![Choosing a copy technique: clone for an exact size copy, copyOf or copyOfRange to resize while copying, arraycopy to copy into an existing array](images/copying-arrays/1784222919884-800194403.png)

*Three simple questions about size and destination point straight at the right tool.*

| Technique | Can Resize | Copies Into an Existing Array | Typical Use |
|---|---|---|---|
| array.clone() | No, always the same length | No, always builds a new array | The simplest exact copy of a whole array |
| Arrays.copyOf(array, newLength) | Yes, grows or shrinks | No, always builds a new array | An exact or resized copy in one line |
| Arrays.copyOfRange(array, from, to) | Yes, by choosing the slice | No, always builds a new array | Copying just one slice of an array |
| System.arraycopy(...) | Destination size is fixed by you | Yes, at any offset you choose | Merging, shifting, or filling a pre-built array |

---

## 6. Shallow Copy vs Deep Copy for Object Arrays

Every technique above works cleanly for an array of primitives, because copying the value is copying the actual data. An array of objects, like Employee[], is different: clone(), copyOf, and arraycopy all only copy the **references** stored in the array, never the objects those references point to.  
That is a **shallow copy**. The two arrays genuinely are independent, but every element inside them still points at the exact same underlying objects as before.

![A shallow copy produces a new array whose elements still point at the same shared objects, a deep copy also creates a brand new object per element](images/copying-arrays/1784222921619-636556326.png)

*Only a deep copy actually separates the objects themselves, not just the array holding them.*

```java
public class Employee {
    String name;
    double salary;

    Employee(String name, double salary) {
        this.name = name;
        this.salary = salary;
    }
}

Employee[] originalStaff = {new Employee("Riya", 72000)};
Employee[] shallowCopy = originalStaff.clone();

shallowCopy[0].salary = 90000; // mutates the one shared Employee object
System.out.println(originalStaff[0].salary); // 90000.0, changed too
```

```java
Employee[] deepCopy = new Employee[originalStaff.length];
for (int i = 0; i < originalStaff.length; i++) {
    deepCopy[i] = new Employee(originalStaff[i].name, originalStaff[i].salary); // a brand new object
}

deepCopy[0].salary = 50000;
System.out.println(originalStaff[0].salary); // 90000.0, unaffected this time
```

| Array Element Type | What Copying an Element Actually Means |
|---|---|
| Primitive, like int or double | Copying the value itself, immediately and fully independent |
| Object reference, like a custom class | Copying the reference, both arrays initially point at the exact same object |

> **Shallow is harmless when the objects are immutable**
>
> If every element is an immutable type, like String, a shallow copy behaves just like a deep copy in practice, since nothing about a shared object can ever be changed out from under you. Mutability is exactly what makes the shallow versus deep distinction matter.

---

## 7. A Real Example: Copying a Roster Without Breaking It

A teacher keeps a roster of students and wants to apply a grading curve, but first wants a backup of the original scores in case the curve needs to be undone. Cloning the roster array looks like it should be a safe backup, and that assumption is exactly the trap.

![A backup array made with clone still shows the curve change, because it was only ever a shallow copy of the same Student objects](images/copying-arrays/1784222923180-432424665.png)

*The backup was never actually independent, it shared every Student object with the live roster the whole time.*

```java
public class Student {
    String name;
    int score;

    Student(String name, int score) {
        this.name = name;
        this.score = score;
    }
}

Student[] roster = {
    new Student("Zoya", 78),
    new Student("Kabir", 85)
};

Student[] backup = roster.clone(); // looks safe, but this is only a shallow copy

for (Student s : roster) {
    s.score += 5; // applying a curve to every student
}

System.out.println(backup[0].score); // 83, the backup changed too, it was never independent
```

```java
Student[] realBackup = new Student[roster.length];
for (int i = 0; i < roster.length; i++) {
    realBackup[i] = new Student(roster[i].name, roster[i].score); // a genuinely separate object
}

for (Student s : roster) {
    s.score += 5;
}

System.out.println(realBackup[0].score); // unchanged, this backup is truly independent
```

The fix is always the same shape: build a brand new object for every element instead of trusting any array copying method to do it automatically. No array copying technique in Java, not clone, not copyOf, not arraycopy, ever creates new objects on your behalf, they only ever copy references.

---

## 8. Key Takeaways

- Assigning one array variable to another, like int[] b = a;, does not copy anything, it creates a second name pointing at the exact same array object, mutating through either name affects both.
- array.clone() is the simplest way to get a genuinely separate array of the same length and type, with its element values copied over individually.
- Arrays.copyOf and Arrays.copyOfRange can also resize while copying, producing a new, independent array that is bigger, smaller, or just one chosen slice of the original.
- System.arraycopy is the most flexible and typically fastest option, since it can copy into an existing destination array at any position, and is what several other methods use internally.
- All four of these techniques only perform a shallow copy on an array of objects, the array itself becomes independent, but its elements still reference the exact same underlying objects as before.
- A true deep copy of an object array requires building a brand new object for every element individually, there is no single built-in method that does this automatically for an arbitrary class.
