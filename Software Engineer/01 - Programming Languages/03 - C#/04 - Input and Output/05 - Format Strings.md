# Format Strings

*C# › Input and Output*

Source: https://algorithmxlr8.io/languages/csharp/module-4-input-and-output/csharp-format-strings

A number is not the same as the way it looks on screen. One sales figure can be printed with western grouping or Indian grouping or with three decimals and no grouping at all. Format strings let you choose. A short code such as N2 or a pattern such as 0.00 tells C# exactly how to turn a number or a date into text.

![sales of 1234567.25 formatted with N2 prints 1,234,567.25 in the invariant culture and 12,34,567.25 in the en-IN culture](../images/csharp-format-strings/overview.png)

*One value formatted for two cultures*

This lesson covers the standard numeric format letters and custom number patterns and the common date patterns. You will also see how culture changes the result and how to keep output the same on every machine.

---

## 1. Reports People Can Read

Raw numbers are hard to read and easy to misread.

### 1.1 A story from Buldhana

> 💡 **Step by Step**
> 
> - Prashant runs a cotton trading firm in Buldhana and sends a daily sales report to his partners.
> - The report printed sales as 1234567.25 and share figures as 0.4567.
> - One partner read twelve lakh as one lakh and placed a wrong order.
> - His accountant Vaishali formatted the totals with Indian digit grouping and the shares as percentages.

### 1.2 Value versus display

Formatting never changes the stored value. It only changes the text you produce from it. Keep full precision in your variables and format at the last moment when you print.

> 💡 **Think of It Like This**
> 
> Think of a rupee amount written on a cheque. The bank account holds the exact value. On the cheque you write it in figures with commas and in words for the same amount.
> 
> **The account balance is the stored value. The figures and the words are two formats. The style of commas used in India versus abroad is the culture.**

---

## 2. Standard Numeric Formats

A standard format is one letter with an optional precision number.

![N2 gives groups and 2 decimals and F3 gives 3 decimals without groups while P1 multiplies by 100 and adds a percent sign and D5 pads a whole number to 5 digits and X gives hexadecimal](../images/csharp-format-strings/letters.png)

*The common standard format letters*

| Format | Value | Result in invariant culture |
|---|---|---|
| N2 | 1234567.25 | 1,234,567.25 |
| F3 | 1234567.25 | 1234567.250 |
| P1 | 0.4567 | 45.7 % |
| C | 99.5 | Currency with the culture symbol |
| D5 | 42 | 00042 |
| X | 255 | FF |
| E2 | 1234.5 | 1.23E+003 |

D works only on whole number types. The invariant culture puts a space before the percent sign and uses a generic currency symbol so C is best used with a real culture.

---

## 3. Custom Patterns

When no standard letter fits you can write a pattern with special characters.

| Symbol | Meaning | Example |
|---|---|---|
| 0 | A digit that always shows | 7 with 000 gives 007 |
| # | A digit that shows only if needed | 7 with ### gives 7 |
| . | Decimal point | 3.14159 with 0.00 gives 3.14 |
| , | Group separator | 1234 with #,##0 gives 1,234 |

### 3.1 Date patterns

Dates use letters such as dd for day and MM for month and yyyy for year and MMM for a short month name. Capital MM means month while small mm means minutes. The pattern yyyy-MM-dd gives a sortable date that suits file names and logs.

---

## 4. Where Formats Go

The same format text works in three places.

- In ToString such as `sales.ToString("N2")`.
- In an interpolation hole such as `$"{sales:N2}"`.
- In composite formatting such as `string.Format("{0:N2}", sales)`.
- Every place also accepts a culture so the output can be fixed for one region.

---

## 5. A Demo with a Sales Report

This program prints the report values in several formats. It passes cultures explicitly so the output is the same on any machine. It needs .NET 10 or newer to run as a single file.

```csharp
using System.Globalization;

var inv = CultureInfo.InvariantCulture;
var india = new CultureInfo("en-IN");
decimal sales = 1234567.25m;
double share = 0.4567;
int bill = 42;
var day = new DateTime(2026, 3, 9);

Console.WriteLine(sales.ToString("N2", inv));
Console.WriteLine(sales.ToString("N2", india));
Console.WriteLine(sales.ToString("F3", inv));
Console.WriteLine(share.ToString("P1", inv));
Console.WriteLine(bill.ToString("D5"));
Console.WriteLine(255.ToString("X"));
Console.WriteLine(3.14159.ToString("0.00", inv));
Console.WriteLine(7.ToString("000"));
Console.WriteLine(day.ToString("dd MMM yyyy", inv));
Console.WriteLine(day.ToString("yyyy-MM-dd", inv));
Console.WriteLine(string.Format(inv, "{0,8:N1}|", 1234.56));
```

Save it as report.cs and run `dotnet run report.cs`. The output is below.

```plaintext
1,234,567.25
12,34,567.25
1234567.250
45.7 %
00042
FF
3.14
007
09 Mar 2026
2026-03-09
 1,234.6|
```

1. N2 in the invariant culture groups by thousands.
2. N2 in the en-IN culture uses lakh and crore grouping after the first three digits.
3. F3 shows three decimals with no grouping.
4. P1 multiplies 0.4567 by 100 and keeps one decimal to give 45.7 %.
5. D5 pads 42 to 00042 and X shows 255 as FF.
6. The custom patterns give 3.14 and 007.
7. The two date patterns give 09 Mar 2026 and 2026-03-09.
8. `{0,8:N1}` formats to 1,234.6 and right aligns it in 8 characters.

Try these changes yourself.

- Print sales with C in the en-IN culture to see the rupee sign.
- Format the date with dddd to get the full weekday name.
- Change P1 to P0 and predict the result.

---

## 6. Common Mistakes

Format bugs show up as wrong reports.

- Writing mm for months and getting minutes.
- Relying on the machine culture so a server abroad prints different numbers.
- Rounding the stored value to show two decimals when only the display needed it.
- Using D on a double which throws a FormatException.

> **Golden Rule**
> 
> Store full values and format only when printing. Pass a culture whenever the exact text matters.

---

## 7. Interview Questions

Formatting questions test practical knowledge.

| Question | Answer |
|---|---|
| What does N2 do? | Adds group separators and shows two decimals |
| Difference between 0 and # in a pattern? | 0 always shows a digit while # shows one only when needed |
| Why pass a culture when formatting? | Separators and symbols differ between cultures |
| What is MM versus mm in a date pattern? | MM is month and mm is minutes |
| How do you get 007 from 7? | Use the pattern 000 or the format D3 |

---

## 8. Quick Revision

Remember these points.

- Formatting changes the text and never the value.
- N and F and P and D and X are the common standard letters.
- 0 and # and . and the comma build custom patterns.
- Dates use dd and MM and yyyy.
- Pass a culture for output that must not change.

This completes Module 4. The next lesson **If and Else** starts Module 5 on making decisions in code.

