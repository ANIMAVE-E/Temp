# Data Type Conversion

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/data-type-conversion

The previous lesson covered handling outliers: dealing with extreme values. This lesson covers data type conversion. It makes sure every column is stored as the data type it should be. For example a number should be stored as a real number and not as text.

![A column stored as the wrong type like a number stored as text fixed by data type conversion changing it to the correct type resulting in a column ready for correct reliable calculations](../images/data-type-conversion/1785920629830-988770743.png)

*This is exactly what data type conversion does: making sure a column's stored type actually matches what its data really is.*

---

## 1. Introduction

### 1.1 What is it?

Data type conversion changes a column's stored data type to match what its values actually represent like converting a number stored as text into a genuine numeric type.

### 1.2 Why does it exist?

Data type conversion exists because a column stored in the wrong type behaves wrongly. Numbers stored as text cannot be added and they sort in alphabetical order so "100" comes before "9". Dates stored as text cannot be subtracted to get the number of days between them.

### 1.3 Why should you learn it?

CSV files and Excel sheets and JSON APIs often hand you every value as text. Prices with ₹ signs or commas and IDs with leading zeros and dates in DD-MM-YYYY form all need deliberate conversion. Every chart and calculation and model later in this course depends on columns having the correct type.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Trying to add two prices together when they're written as words on a receipt instead of as actual numbers doesn't work the way real math would. Data type conversion fixes a dataset's columns the same way so real calculations actually work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's revenue total came out as a string concatenation instead of a sum because the revenue column was stored as text. Converting it to a proper numeric type fixed the calculation immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Handling outliers covered in the previous lesson relies on numeric comparison working correctly. Data type conversion is what makes that comparison and every other calculation actually possible in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data type | The kind of value a column holds like numeric text or date |
| Type coercion | Converting a value from one data type into another |
| Type inference | Automatically guessing a column's intended type from its values |

### 3.2 Fundamental principles

A number stored as text cannot be added and sorts alphabetically. The correct type like a number stored numerically supports real math and sorts by value.

![Wrong type having a number stored as text unable to be added or compared compared with correct type having a number stored numerically supporting real math and sorting](../images/data-type-conversion/1785920632131-896467033.png)

*This comparison shows exactly why the stored type matters: it determines what operations actually work correctly.*

### 3.3 Important components

- The current type what a column is actually stored as right now.
- The correct type what the column's real data genuinely represents.
- A conversion step changing a mismatched column to its correct type.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check what data type each column is currently stored as.
> - Determine the correct type each column should actually be.
> - Convert mismatched columns to their correct type.
> - Every column now supports the operations its data genuinely needs.

### 4.2 Internal processing

You check what type each column is currently stored as determine the correct type it should actually be convert mismatched columns and every column then supports the operations its data genuinely needs.

![Checking what data type each column is currently stored as determining the correct type each column should actually be converting mismatched columns to their correct type every column now supporting the operations its data genuinely needs](../images/data-type-conversion/1785920633921-586106247.png)

*This flow is exactly the practical process behind making sure every column has the type its data actually needs.*

### 4.3 Data flow

Common data types include numeric supporting math and comparison datetime supporting date arithmetic and sorting and categorical representing a fixed set of possible values.

![Common data types including numeric supporting math and comparison datetime supporting date arithmetic and sorting and categorical representing a fixed set of possible values](../images/data-type-conversion/1785920635829-198478133.png)

*Recognizing these types together is exactly what a developer needs to choose the correct type for each column.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset where a column's stored type doesn't match what its data really is has every column's current type checked against what it should actually be. Mismatched columns are converted to their correct type so every column supports the correct reliable operations for its real data.

![A dataset where a column stored type does not match what its data really is every column current type checked against what it should actually be mismatched columns converted to their correct type every column supporting the correct reliable operations for its real data](../images/data-type-conversion/1785920637552-717486271.png)

*This end-to-end view is exactly how data type conversion fits into a real dataset with type mismatches.*

### 5.2 Component interaction

- The next lesson covers string cleaning fixing messy text values inside a column.
- This connects directly to every chart type covered later in this course since correct types are required for accurate visualization.
- It also connects to feature standardization covered later in this module that builds on having correctly typed numeric columns.

### 5.3 Scalability considerations

Explicitly defining column types during data loading rather than relying on automatic inference scales more reliably for large or frequently changing datasets.

### 5.4 Where it fits in production

Production data pipelines enforce correct types during ingestion catching a type mismatch before it ever reaches downstream analysis.

---

## 6. Examples

### 6.1 Beginner example

Converting a price column stored as text into a proper numeric type.

Indian price text often carries a ₹ sign and commas like ₹1,299. Calling sum on that text column joins the strings together. Remove the symbols first and then convert.

```python
import pandas as pd

prices = pd.Series(["₹1,299", "₹499", "₹12,000"])
print("Sum of text:", prices.sum())

clean = pd.to_numeric(prices.str.replace(r"[₹,]", "", regex=True))
print("Sum of numbers:", clean.sum())
print(clean.dtype)
```

```text
Sum of text: ₹1,299₹499₹12,000
Sum of numbers: 13798
int64
```

### 6.2 Intermediate example

Converting a date column stored as text into a proper datetime type enabling date-based sorting and filtering.

Give the exact format when you know it. Here dates are written day first as in India. This example also shows two more useful conversions. The nullable Int64 type keeps whole numbers whole even when one is missing. The category type stores a repeated text value once and uses small codes for each row.

```python
import pandas as pd

df = pd.DataFrame({
    "order_date": ["05-01-2026", "17-01-2026", "02-02-2026"],
    "quantity": ["3", "", "7"],
    "city": ["Pune", "Delhi", "Pune"],
})

df["order_date"] = pd.to_datetime(df["order_date"], format="%d-%m-%Y")
df["quantity"] = pd.to_numeric(df["quantity"], errors="coerce").astype("Int64")
df["city"] = df["city"].astype("category")

print(df.dtypes)
print(df)
print("Days between first and last order:", (df["order_date"].max() - df["order_date"].min()).days)

cities = pd.Series(["Pune", "Delhi", "Mumbai"] * 100_000)
print("Text column bytes:", cities.memory_usage(deep=True))
print("Category column bytes:", cities.astype("category").memory_usage(deep=True))
```

```text
order_date    datetime64[us]
quantity               Int64
city                category
dtype: object
  order_date  quantity   city
0 2026-01-05         3   Pune
1 2026-01-17      <NA>  Delhi
2 2026-02-02         7   Pune
Days between first and last order: 28
Text column bytes: 3900132
Category column bytes: 300172
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A financial reporting system converts every incoming amount field to a proper numeric type immediately on ingestion preventing a silent incorrect text-based sum from ever reaching a report.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of converting columns to their correct data types.

```python
import pandas as pd

# A simplified illustration of data type conversion

def convert_types(df):
    df["price"] = pd.to_numeric(df["price"], errors="coerce")
    df["order_date"] = pd.to_datetime(df["order_date"], errors="coerce")
    return df

if __name__ == "__main__":
    data = pd.DataFrame({
        "price": ["19.99", "24.50", "not_a_price"],
        "order_date": ["2024-01-01", "2024-01-02", "2024-01-03"],
    })
    print("Before conversion:")
    print(data.dtypes)

    converted = convert_types(data)
    print("\nAfter conversion:")
    print(converted.dtypes)
    print(converted)
```

```text
Before conversion:
price         str
order_date    str
dtype: object

After conversion:
price                float64
order_date    datetime64[us]
dtype: object
   price order_date
0  19.99 2024-01-01
1  24.50 2024-01-02
2    NaN 2024-01-03
```

### 7.2 Code explanation

- to_numeric converts a text based price column into a real numeric type. errors="coerce" turns anything unparseable like not_a_price into NaN.
- to_datetime similarly converts a text based date column into a real datetime type.
- In pandas 3 text columns show the dtype str. Older pandas versions showed object for the same columns.
- The output below shows price becoming float64 and order_date becoming datetime64. The bad price is now NaN.

### 7.3 Best coding practices

- Use errors="coerce" or an equivalent turning unparseable values into missing rather than crashing the whole conversion.
- Check column types explicitly after loading a dataset rather than assuming they were inferred correctly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing to_numeric to_datetime and astype for converting column types. read_csv also takes dtype and parse_dates so types can be set while loading.
- NumPy providing the underlying numeric types like int64 and float64 that pandas columns are built on.
- PyArrow providing the Arrow types behind pandas string and nullable types and the Parquet file format which stores column types with the data.

### 8.2 Frameworks

Data pipeline frameworks commonly enforce explicit column types during ingestion rather than relying on automatic inference.

### 8.3 Tools

Schema validation tools help catch a type mismatch automatically as data flows through a pipeline.

### 8.4 When to use each

Use automatic type inference for quick exploratory work and explicit type definitions for reliable production data pipelines.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Data type conversion makes math sorting and comparison work correctly on the data that actually needs them.
- It catches type mismatches early before they silently break downstream calculations.

### 9.2 Drawbacks

- Forcing a conversion on genuinely unparseable data can turn valid-looking values into missing ones.
- Automatic type inference can occasionally guess the wrong type for an ambiguous column.

### 9.3 Trade-offs

Data type conversion trades some risk of losing unparseable values for reliably correct math and comparison across the dataset.

### 9.4 Common mistakes

- Assuming a column's automatically inferred type is correct without actually checking it.
- Converting a column without handling unparseable values gracefully causing an unexpected crash.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks and explicitly defines column types rather than trusting automatic inference blindly.

### 10.2 Optimization techniques

Define expected types upfront as part of a data schema catching mismatches immediately during ingestion.

### 10.3 Performance recommendations

Use the most efficient appropriate type for a column like a categorical type for a field with a small fixed set of possible values.

---

## 11. Real Company Usage

### 11.1 Excel and gene names

Spreadsheet software auto converts text that looks like a date. Gene names like SEPT1 and MARCH1 were turned into dates in many published research files. In 2020 the HUGO Gene Nomenclature Committee renamed such genes for example SEPT1 to SEPTIN1 partly to avoid this problem.

### 11.2 Stripe and Razorpay amounts

Payment APIs such as Stripe and Razorpay take amounts as whole numbers in the smallest currency unit. So ₹499.00 is sent as 49900 paise. Storing money as an integer avoids the rounding errors of floating point numbers.

### 11.3 Large IDs in JSON

JavaScript stores every number as a 64 bit float and loses precision above 2 to the power 53. The Twitter API returned tweet IDs both as a number and as an id_str text field for this reason. Store long IDs as text.

### 11.4 Apache Parquet

CSV files carry no type information so every reader has to guess. Apache Parquet files store a schema with each column type. That is why many data teams prefer Parquet for data passed between pipeline stages.

### 11.5 pandas nullable types

pandas offers nullable types like Int64 and boolean and string. They hold missing values without turning whole numbers into floats. DataFrame.convert_dtypes picks them for you.

### 11.6 Leading zeros

Indian PIN codes and phone numbers and bank account numbers must stay as text. Converting a code like 012345 to a number silently drops the leading zero. Pass dtype=str for such columns in read_csv.

### 11.7 Production architecture

A typical production architecture defines expected column types as part of a schema converts and validates types during ingestion and rejects data that fails conversion.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that checks and converts columns to their correct types in a sample dataset.

### 12.2 Step-by-step implementation

1. Load a sample dataset with a numeric and a date column both stored as text.
2. Check the current type of each column.
3. Write a function converting each column to its correct type.
4. Verify the conversion worked by checking the resulting types.

### 12.3 Production-ready approach

A production-ready approach defines expected types as a schema converts and validates during ingestion and handles unparseable values gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a numeric calculation silently producing the wrong result because the underlying column was actually stored as text.

### 13.2 Debugging techniques

When a calculation looks wrong check the actual data type of the columns involved before investigating the calculation logic itself.

### 13.3 Monitoring

Monitor for unexpected type mismatches in incoming data especially after an upstream system change.

### 13.4 Logging

Log any values that failed type conversion supporting debugging of unexpected missing values afterward.

### 13.5 Security

Never use eval or similar tricks to convert text into numbers or Python objects. A value like __import__('os') in a column would run as code. Use pd.to_numeric or json.loads or ast.literal_eval which only parse data.

### 13.6 Cost optimization

Catching type mismatches early avoids the cost of debugging a wrong calculation much further downstream.

---

## 14. Summary

### 14.1 Key takeaways

- Data type conversion makes sure a column's stored type matches what its data actually represents.
- Numeric datetime and categorical are among the most common correct types to convert toward.
- Correct types are required for reliable math sorting and comparison.

### 14.2 Important points to remember

- Check column types explicitly rather than trusting automatic inference.
- Handle unparseable values gracefully during conversion.
- The next lesson covers string cleaning fixing messy text values inside a column.

### 14.3 Quick revision

Data type conversion makes sure every column is stored as the correct type enabling reliable math sorting and comparison. The next lesson covers string cleaning fixing messy text values inside a column.

