# sizeof Operator

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-sizeof-operator

Every earlier topic in this module, Fundamental Data Types and Type Modifiers especially, has repeatedly described sizes like 4 bytes for int or 8 bytes for double as **typical** rather than fixed, and has promised that this topic would show how to check the real answer. That promise is what the **sizeof** operator delivers.  
  
sizeof answers a simple, precise question directly for the exact compiler and platform your code is actually built on: how many bytes does this type, or this variable, occupy in memory. It is one of the oldest operators in C++, and it remains genuinely useful in everyday code, not just for satisfying curiosity.

---

## 1. What the sizeof Operator Does

**sizeof** is a built-in operator that returns the size, in bytes, of a type or a variable. It is written as sizeof followed by the type or variable in parentheses, and it produces an unsigned integer result.

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "Size of int: " << sizeof(int) << " bytes" << endl;
    cout << "Size of double: " << sizeof(double) << " bytes" << endl;
    cout << "Size of char: " << sizeof(char) << " bytes" << endl;
    return 0;
}
```

![sizeof applied to a type or a variable, producing its size in bytes as the answer](images/cpp-sizeof-operator/1784626960450-218723648.png)

*sizeof always answers the same question, exactly how many bytes does this occupy, whether you give it a type name or an actual variable.*

---

## 2. sizeof on a Type vs on a Variable

sizeof accepts either a **type name** directly, like sizeof(int), or an actual **variable**, like sizeof(age). Both forms answer the same underlying question, since a variable's size is entirely determined by its declared type, sizeof(age) and sizeof(int) return the same number whenever age was declared as an int.

```cpp
int age = 25;
double price = 19.99;

cout << "sizeof(int): " << sizeof(int) << endl;   // size of the type itself
cout << "sizeof(age): " << sizeof(age) << endl;   // same answer, age is an int
cout << "sizeof(price): " << sizeof(price) << endl; // size of price's type, double
```

![sizeof of the type int and sizeof of a variable of type int both returning 4](images/cpp-sizeof-operator/1784626969500-886103545.png)

*Whether you ask sizeof about the type directly or about a variable that happens to hold that type, the answer comes from the type either way.*

> **No parentheses needed for a single variable**
>
> Technically, sizeof age without parentheses is also valid when applied directly to a single variable name, sizeof behaves like a keyword operator, not a function. Most real code still writes the parentheses, sizeof(age), purely for readability and consistency with the type form.

---

## 3. sizeof Is Evaluated at Compile Time

For fundamental types like the ones covered in this module, sizeof is resolved entirely during **compilation**, not while the program is running. By the time your program actually executes, every sizeof(...) expression in it has already been replaced with a plain constant number, there is zero runtime cost to calling it, no matter how many times it appears in your code.

![sizeof resolved during compilation into a plain constant, with no work happening for it while the program runs](images/cpp-sizeof-operator/1784626982037-715959476.png)

*Because the compiler already knows the size of every fundamental type, it can substitute the final number in during compilation, sizeof costs nothing at run time.*

---

## 4. Confirming What Type Modifiers Actually Do

The previous topic, Type Modifiers, described short, int, long, and long long as having typical sizes of 2, 4, 4 or 8, and 8 bytes. sizeof is exactly the tool that turns those typical values from a claim in this course into a verified fact on your own machine and compiler.

```cpp
cout << "sizeof(short int): " << sizeof(short int) << endl;
cout << "sizeof(int): " << sizeof(int) << endl;
cout << "sizeof(long int): " << sizeof(long int) << endl;
cout << "sizeof(long long int): " << sizeof(long long int) << endl;
```

![sizeof confirming the typical byte sizes of short int, int, and long long int](images/cpp-sizeof-operator/1784626987073-69610313.png)

*Running sizeof on each modified type is the reliable way to confirm the exact sizes discussed in the Type Modifiers topic, rather than trusting typical values alone.*

| Expression | Typical result on a modern 64 bit system |
|---|---|
| sizeof(short int) | 2 |
| sizeof(int) | 4 |
| sizeof(long int) | 8 on Linux and macOS, 4 on Windows |
| sizeof(long long int) | 8 |

---

## 5. Why Sizes Vary by Platform

As earlier topics have noted honestly, the C++ standard does not fix an exact byte count for most fundamental types, it only guarantees minimums and relative ordering between them. The actual number sizeof reports depends on the **compiler** and **target platform** the code is built for, which is precisely why sizeof exists as a runtime-free, compile-time query rather than something this course could simply hand you as a fixed universal table.

![The same source code producing possibly different sizeof results on two different platforms](images/cpp-sizeof-operator/1784626990638-644551480.png)

*Identical source code can legitimately report different sizes on different compilers or platforms, sizeof is what lets code discover the true answer wherever it happens to run.*

> **A practical, honest takeaway**
>
> In everyday application development targeting mainstream desktop and server platforms, the typical values shown throughout this module hold reliably. Code that must be perfectly portable across unusual platforms, such as certain embedded systems, should query sizeof directly rather than hardcode an assumed size anywhere.

---

## 6. A Real Practical Use: Calculating Array Length

Beyond curiosity, sizeof has a genuinely common real world use: calculating how many elements a fixed size array holds. Dividing the array's total size by the size of a single element gives the element count, a pattern used constantly in real C++ code, especially before the Arrays module later in this course introduces safer alternatives like std::array.

```cpp
#include <iostream>
using namespace std;

int main() {
    int scores[5] = {90, 85, 76, 88, 95};

    int totalBytes = sizeof(scores);         // size of the whole array
    int elementBytes = sizeof(scores[0]);    // size of a single element
    int elementCount = totalBytes / elementBytes;

    cout << "Number of scores: " << elementCount << endl; // prints 5
    return 0;
}
```

![The total byte size of an array divided by the byte size of one element, giving the element count](images/cpp-sizeof-operator/1784626993647-440843554.png)

*This division pattern is the classic, real use of sizeof for arrays, dividing the whole array's size by one element's size recovers exactly how many elements it holds.*

> **Only works for a true fixed size array**
>
> This division trick only works correctly on a real, fixed size array declared like the scores example above, not on a pointer to an array or an array passed into a function, where sizeof only reports the pointer's own size. The Arrays and Pointers-related modules later in this course cover exactly why that distinction matters.

---

## 7. Key Takeaways

- **sizeof** returns the size, in bytes, of a type or a variable, and can be written either as sizeof(TypeName) or sizeof(variableName).
- For fundamental types, sizeof is resolved entirely at **compile time**, it costs nothing while the program actually runs.
- sizeof is the reliable way to confirm the real, exact sizes behind the typical values discussed throughout this module, since those sizes are ultimately platform and compiler dependent.
- A genuine, practical use of sizeof is dividing an array's total size by one element's size to recover its element count.
- The next topic, Scope of Variables, shifts focus from how large a variable is to where in a program it is actually visible and usable.
