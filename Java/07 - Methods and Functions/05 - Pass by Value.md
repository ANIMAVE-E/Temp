# Pass by Value

*Java › Methods and Functions*

Source: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/pass-by-value

This is one of the single most common sources of confusion for people learning Java, including many who already know another language: is Java **pass-by-value** or **pass-by-reference**? The precise, unqualified answer is that Java is **always** pass-by-value, with no exceptions, for every type, every single time a method is called.  
The confusion comes from what exactly gets copied when the value being passed is an object. This topic works through that carefully, with real code, so the distinction stops being confusing.

---

## 1. Java Is Always Pass-by-Value

When you call a method, Java copies the value of each argument into the method's corresponding parameter. The parameter is a completely separate variable from whatever was passed in, it just happens to start out holding a copy of the same value. This is true whether the argument is a primitive like an int, or a reference to an object like a String or a class instance you wrote yourself. There is no mechanism in Java by which a method can receive the caller's actual variable and modify what that variable points to.

> **Why this confuses people coming from other languages**
>
> Some languages genuinely do support true pass-by-reference, where a method can be given the caller's actual variable and reassign it directly. Java never does this. What makes Java look like it sometimes has reference-like behavior is that for objects, the value being copied is itself a reference, and that distinction is exactly what the rest of this topic untangles.

---

## 2. What Gets Copied for Primitives

For a primitive type, int, double, boolean, char, and the rest, the actual value itself is copied into the parameter. The parameter is a brand new, fully independent variable. Any change made to it inside the method has zero effect on the variable the caller passed in.

![Calling a method with a primitive copies the value; the parameter is an independent variable from that point on](images/pass-by-value/1784221481279-158491879.png)

*The parameter and the caller's variable are two separate memory locations holding the same starting value. They diverge the moment either one changes.*

```java
public class PrimitiveDemo {

    public static void tryToDouble(int n) {
        n = n * 2;
        System.out.println("Inside method: " + n);
    }

    public static void main(String[] args) {
        int x = 5;
        tryToDouble(x);
        System.out.println("After call: " + x);
    }
}
```

Running this prints **Inside method: 10**, then **After call: 5**. The parameter n was reassigned to 10, but x back in main never changed, because n was always its own independent copy.

---

## 3. What Gets Copied for Object References

For an object type, what Java stores in a variable is not the object itself, it is a **reference**, essentially the object's address in memory. When you pass an object to a method, Java copies that reference, the address, into the parameter. Both the caller's variable and the method's parameter now hold two separate copies of the same address, both pointing at the exact same single object sitting on the heap.

![The caller's variable and the method's parameter hold two independent copies of the same reference, both pointing at one shared object](images/pass-by-value/1784221483064-568239671.png)

*Two separate reference variables, one shared object. This is the setup that makes the rest of this topic possible.*

![The caller's variable and the parameter each live in their own stack frame, but both reference values point at the same object on the heap](images/pass-by-value/1784221488692-198502774.png)

*This is the actual memory picture: two independent reference variables in two different stack frames, one shared object living on the heap.*

| What Is Passed | What Gets Copied | What the Parameter Actually Is |
|---|---|---|
| A primitive, like int or double | The value itself | A brand new, fully independent variable holding that value |
| An object, like a String or a custom class | The reference, address, to the object | A new variable holding a copy of that same reference, pointing at the same shared object |

---

## 4. Mutating an Object's Fields Through a Parameter

Because the parameter and the caller's variable point at the exact same object, any change the method makes **to that object's own fields** is visible to the caller too, since there is genuinely only one object, being looked at through two separate reference variables.

```java
public class MutateDemo {

    static class Book {
        String title;
        Book(String title) { this.title = title; }
    }

    public static void renameBook(Book myBook) {
        myBook.title = "Refactoring"; // mutates the shared object's field
    }

    public static void main(String[] args) {
        Book book = new Book("Clean Code");
        renameBook(book);
        System.out.println(book.title); // prints Refactoring
    }
}
```

![Changing a field through the parameter changes the one shared object, so the caller sees the change too](images/pass-by-value/1784221484941-352683173.png)

*The parameter and the caller's variable were always looking at the same object. Changing a field through either one is visible through both.*

> **This is object mutation, not reference reassignment**
>
> It is critical to see exactly what happened here: myBook.title = ... reached **through** the reference to change the object's own data. The reference itself, what myBook points at, was never touched. That distinction is exactly what the next section is about.

---

## 5. Why You Cannot Reassign the Caller's Reference

Reassigning the **parameter itself** to point at a different object entirely is a completely different action from mutating a field, and it behaves completely differently. Since the parameter is its own independent copy of the reference, pointing it somewhere new only changes what that one copy points at. The caller's original variable, its own separate copy of the reference, still points at the original object, entirely unaffected.

```java
public class ReassignDemo {

    static class Book {
        String title;
        Book(String title) { this.title = title; }
    }

    public static void replaceBook(Book myBook) {
        myBook = new Book("A Brand New Book"); // only reassigns the parameter
    }

    public static void main(String[] args) {
        Book book = new Book("Clean Code");
        replaceBook(book);
        System.out.println(book.title); // still prints Clean Code
    }
}
```

![Reassigning the parameter only changes what that one local copy of the reference points at; the caller's variable is untouched](images/pass-by-value/1784221486611-620007316.png)

*This is the proof that Java is pass-by-value even for objects: the method could not make the caller's own variable point at a different object.*

> **The rule that resolves all confusion**
>
> You can change the object a reference points to (mutate its fields), because both variables share that one object. You can never make the caller's variable point at a different object entirely, because the method only ever had its own private copy of that reference to begin with, never the caller's actual variable.

---

## 6. Common Misconceptions

- **"Java passes objects by reference"**: inaccurate. Java passes a copy of a reference by value. The distinction is small in wording but enormous in consequence.
- **"If I can mutate a field, it must be pass-by-reference"**: mutation works because two variables share one object, not because the caller's variable itself was handed to the method.
- **"Reassigning a parameter should update the caller's variable"**: it never does, in Java, for any type, primitive or object.
- **Confusing this with wrapper types**: even immutable wrapper objects like Integer or String follow the exact same rule. You cannot reassign the caller's reference through a method, and String's own immutability means you cannot mutate it through a reference either.

---

## 7. Key Takeaways

- Java is always pass-by-value, for every type, with no exceptions. There is no pass-by-reference in Java.
- For primitives, the actual value is copied into the parameter, which becomes a fully independent variable.
- For objects, the reference, the address, is copied into the parameter, so the caller's variable and the parameter both point at the same shared object.
- Mutating a field through a parameter is visible to the caller, because both variables share the same underlying object.
- Reassigning the parameter to a new object is never visible to the caller, because the parameter only ever held its own independent copy of the reference.
