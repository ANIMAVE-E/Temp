# Formatting Output with iomanip

*C++ › Input and Output*

Source: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-formatting-output-with-iomanip

Everything so far has printed values in whatever form the stream chose by default. The **<iomanip>** header provides *manipulators*, small objects you insert into a stream to change how the values after them are formatted.  
  
They are what turn a column of ragged numbers into a table someone can actually read, and they are how you control decimal places without doing the rounding yourself.

---

## 1. setw and Field Width

`setw(n)` sets the minimum width of the **next** item written. If the value is shorter than `n`, it is padded to fill the space. If it is longer, nothing is truncated and the width is simply exceeded.

![setw padding the next value to a fixed width and then reverting immediately afterwards](images/cpp-formatting-output-with-iomanip/1785587442470-982509715.png)

*setw affects exactly one insertion, which is the detail that trips people up.*

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main() {
    cout << setw(10) << "Name" << setw(6) << "Age" << endl;
    cout << setw(10) << "Asha" << setw(6) << 24 << endl;
    cout << setw(10) << "Ravindra" << setw(6) << 31 << endl;

    //       Name   Age
    //       Asha    24
    //   Ravindra    31
    return 0;
}
```

> **setw applies once and only once**
>
> Unlike most manipulators, setw is reset after a single insertion. Writing it once and expecting every following column to be padded is a very common mistake, and it has to be repeated for each item.

---

## 2. Controlling Decimal Places

`setprecision(n)` controls how many digits are shown. On its own it means **significant digits**, which is rarely what you want. Combined with `fixed` it means digits **after the decimal point**, which is what most formatting tasks actually need.

![A long floating point value passed through fixed and setprecision to produce a value with two decimal places](images/cpp-formatting-output-with-iomanip/1785587442471-296559756.png)

*fixed changes what setprecision counts, and together they give you decimal places.*

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main() {
    double pi = 3.14159265358979;

    cout << setprecision(4) << pi << endl;            // 3.142, four significant digits
    cout << fixed << setprecision(4) << pi << endl;    // 3.1416, four decimal places
    cout << fixed << setprecision(2) << 1234.5 << endl; // 1234.50

    return 0;
}
```

Note that this changes only the **display**. The `double` itself still holds its full value, and rounding for display is not the same as rounding the number.

---

## 3. Sticky Against One-Shot Manipulators

Manipulators fall into two groups and confusing them causes most formatting bugs. `setw` applies to one insertion and then resets. Almost everything else, including `setprecision`, `fixed`, `left` and `setfill`, is **sticky** and stays in effect until you change it.

![setw resetting after one item while setprecision and fixed remain in effect until changed](images/cpp-formatting-output-with-iomanip/1785587442472-298033832.png)

*One of these resets itself. The rest do not, and they affect everything you print afterwards.*

| Manipulator | Effect | Sticky |
|---|---|---|
| setw(n) | Minimum field width | No, one item only |
| setprecision(n) | Digits shown | Yes |
| fixed | Decimal places rather than significant digits | Yes |
| setfill(c) | Padding character | Yes |
| left / right | Alignment within the field | Yes |
| boolalpha | Print true and false rather than 1 and 0 | Yes |

> **Sticky settings leak**
>
> Setting fixed and setprecision(2) inside a function affects every later use of cout in the whole program, including in code you did not write. If that matters, save and restore the flags, or use a fresh stringstream for the formatted section.

---

## 4. Alignment and Fill

By default values are **right aligned** within the width set by `setw`, which suits numbers. Text usually reads better left aligned, and `left` switches that. `setfill` replaces the space used for padding with any character you like.

![Left alignment putting the padding after the value and right alignment putting it before](images/cpp-formatting-output-with-iomanip/1785587442472-117162955.png)

*Alignment decides which side of the value the padding goes on.*

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main() {
    cout << left  << setw(12) << "Item"  << right << setw(8) << "Price" << endl;
    cout << left  << setw(12) << "Coffee" << right << setw(8) << 3.50 << endl;

    cout << setfill('.') << left << setw(12) << "Tea"
         << setfill(' ') << right << setw(8) << 2.75 << endl;
    // Tea......         2.75
    return 0;
}
```

---

## 5. Putting It Together as a Table

Combining a repeated `setw` per column with `left` for text and `fixed` for currency produces properly aligned output. This is the everyday use of the whole header, and it is worth writing once to see how the pieces interact.

![Column widths, fill characters and fixed precision combining to produce an aligned table of output](images/cpp-formatting-output-with-iomanip/1785587442473-508087853.png)

*Each manipulator does one small job, and together they produce readable columns.*

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

int main() {
    cout << fixed << setprecision(2);

    cout << left << setw(14) << "Item"
         << right << setw(6) << "Qty"
         << right << setw(10) << "Price" << endl;
    cout << string(30, '-') << endl;

    cout << left << setw(14) << "Coffee"
         << right << setw(6) << 2
         << right << setw(10) << 3.50 << endl;

    cout << left << setw(14) << "Sandwich"
         << right << setw(6) << 1
         << right << setw(10) << 4.25 << endl;

    return 0;
}
```

---

## 6. Key Takeaways

- The **<iomanip>** header provides manipulators that change how a stream formats the values written after them.
- **setw(n)** sets a minimum field width and applies to exactly one insertion, so it must be repeated per column.
- **setprecision(n)** alone means significant digits. Combined with **fixed** it means decimal places, which is usually what you want.
- Most manipulators are **sticky**, staying in effect until changed, and those settings leak into every later use of the stream.
- **left**, **right** and **setfill** control alignment and padding, and together with setw they produce aligned tabular output.

---
