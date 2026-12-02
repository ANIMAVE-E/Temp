# Variable Arguments (Varargs)

*Java › Methods and Functions*

Source: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/variable-arguments-varargs

Sometimes you genuinely do not know, at the time you write a method, how many values a caller will want to pass in. Maybe it is zero, maybe it is one, maybe it is fifteen. Writing a separate overload for every possible count would be absurd, so Java provides **variable arguments**, commonly called **varargs**, a single parameter that can accept any number of values of the same type.  
This topic covers the syntax, what a varargs parameter actually is once compiled, the strict rules around declaring one, and a real working example.

---

## 1. The ... Syntax

A varargs parameter is declared by writing the parameter's type, followed by three dots, followed by the parameter name: **int... nums**. At the call site, this lets you pass any number of matching values, including zero, separated by commas, with no need to wrap them in an array yourself.

![The same sum method accepts one number, three numbers, or zero numbers, because its parameter is varargs](images/variable-arguments-varargs/1784221571755-580489940.png)

*A single method declaration handles a call with any number of matching arguments. That flexibility is the entire point of varargs.*

```java
public class VarargsDemo {

    public static void printAll(String... words) {
        for (String word : words) {
            System.out.println(word);
        }
    }

    public static void main(String[] args) {
        printAll("one");
        printAll("one", "two", "three");
        printAll(); // zero arguments is perfectly legal
    }
}
```

---

## 2. Under the Hood: It Is Really Just an Array

Varargs is not a new kind of parameter at the bytecode level, it is **syntactic sugar** over an ordinary array. When you declare **int... nums**, the compiler treats nums, inside the method body, exactly as it would treat a parameter declared **int[] nums**. Every argument you pass at the call site gets collected into a single array before the method body ever runs.

![A varargs parameter is compiled down to an ordinary array parameter, and every passed argument is collected into it](images/variable-arguments-varargs/1784221574013-244570523.png)

*Once you are inside the method body, a varargs parameter behaves exactly like any other array. You can use its length, loop over it, and index into it.*

```java
public class VarargsDemo {

    public static void printAll(String... words) {
        // words is a genuine String[] array in here
        System.out.println("Count: " + words.length);
        for (int i = 0; i < words.length; i++) {
            System.out.println(words[i]);
        }
    }
}
```

> **You can even pass an array directly**
>
> Since a varargs parameter really is an array, you are allowed to call a varargs method by passing an actual array you already have, instead of individual values, for example printAll(myWordsArray). Java will use that array as-is rather than wrapping it in another one.

---

## 3. Rules: Only One Varargs Parameter, and It Must Be Last

Varargs comes with two strict, non-negotiable rules the compiler enforces. First, a method can declare **at most one** varargs parameter, since more than one would make it impossible for the compiler to know where one collected array ends and the next begins. Second, a varargs parameter must always be the **last** parameter in the parameter list, so that any ordinary parameters before it can still be matched positionally without ambiguity.

![A varargs parameter placed last compiles fine; the same parameter placed before an ordinary parameter fails to compile](images/variable-arguments-varargs/1784221576333-474693754.png)

*The varargs parameter has to be last precisely so the compiler can unambiguously assign the leading fixed parameters first, then sweep up everything remaining into the array.*

```java
public class Rules {

    // Valid: the varargs parameter is last
    public static void printAll(String label, int... values) {
        System.out.println(label);
    }

    // This does NOT compile: varargs must be the last parameter
    // public static void printAllBroken(int... values, String label) { }
}
```

---

## 4. A Real Example: sum(int... nums)

A classic, genuinely useful varargs method is a flexible sum function, one that can add together any number of integers the caller happens to have, without the caller needing to build an array first or the author needing to write separate overloads for two, three, four, or more numbers.

```java
public class MathTools {

    public static int sum(int... nums) {
        int total = 0;
        for (int n : nums) {
            total += n;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(sum(10, 20, 30)); // prints 60
        System.out.println(sum(5));          // prints 5
        System.out.println(sum());           // prints 0
    }
}
```

![A call to sum with 10, 20, and 30 collects them into an array, then a loop accumulates the total](images/variable-arguments-varargs/1784221577961-640783535.png)

*Inside sum, nums is just an ordinary int array. The loop that adds it up looks identical to any other array-summing loop you would write.*

---

## 5. Three Ways to Call a Varargs Method

Because a varargs parameter is really an array, Java accepts a call to it in any of three equally valid forms, and the method body behaves identically no matter which form the caller used.

![A varargs method can be called with zero arguments, several individual values, or one existing array, and all three work](images/variable-arguments-varargs/1784221579592-469113189.png)

*All three call styles end up producing the exact same kind of array inside the method. The method itself cannot tell which style the caller used.*

| Call Style | Example | What Happens |
|---|---|---|
| Zero arguments | sum() | nums becomes an empty array of length 0. |
| Several individual values | sum(10, 20, 30) | nums becomes a new array holding those values in order. |
| An existing array | sum(new int[]{10, 20, 30}) | That exact array is used directly as nums, with no extra wrapping. |

---

## 6. Varargs and Overload Resolution

When the compiler is choosing between overloaded methods, a varargs overload is always the **last** option it considers, only used once every fixed-arity overload has failed to match. This means if you declare both **sum(int a, int b)** and **sum(int... nums)**, a call like sum(2, 3) will always prefer the fixed two-parameter version, and the varargs version only gets used for call shapes the fixed version cannot handle, like zero, one, or three-plus arguments.

> **This connects directly back to overload resolution**
>
> Varargs being the last resort in overload resolution is the same rule covered in the method overloading topic: exact match first, then widening, then boxing, then varargs. Keeping that order in mind explains why adding a varargs overload never silently steals calls away from a more specific existing method.

---

## 7. Common Mistakes with Varargs

- **Declaring more than one varargs parameter**: never allowed, the compiler rejects it outright.
- **Placing the varargs parameter anywhere but last**: also a compile error, with no exceptions.
- **Forgetting a varargs call can receive zero arguments**: code that assumes the array always has at least one element can throw an exception at runtime if the caller passes none.
- **Overusing varargs where a plain array or a fixed small number of parameters would be clearer**: varargs is best reserved for genuinely variable-count situations, not as a shortcut to avoid declaring two or three explicit parameters.

---

## 8. Key Takeaways

- Varargs, written as type followed by three dots and a name, lets a single method accept any number of arguments of that type, including zero.
- Under the hood, a varargs parameter is compiled as an ordinary array, and every passed argument is collected into it before the method body runs.
- A method can declare at most one varargs parameter, and it must always be the last parameter in the list.
- A classic real use case is a flexible sum(int... nums) method that adds together however many numbers the caller supplies.
- A varargs method can be called with zero arguments, several individual values, or one existing array, all three ways work identically.
- In overload resolution, a varargs overload is always the last resort, tried only after every fixed-parameter overload has failed to match.
