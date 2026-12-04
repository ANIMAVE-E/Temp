# Handling Null & NaN Values

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/handling-null-nan-values

The previous lesson covered encoding issues fixing text corrupted by character encoding mismatches. This lesson covers handling null and NaN values specifically the more technical side of the missing data problem introduced earlier in this module.

![Different technical markers all representing missing data unified by handling null and NaN values into one standard marker resulting in every missing value recognized and handled consistently](../images/handling-null-nan-values/1785921149656-795746520.png)

*This is exactly what handling null and NaN values does: unifying different technical markers for missing data into one consistently recognized form.*

---

## 1. Introduction

### 1.1 What is it?

Handling null and NaN values means finding every marker that stands for missing data in a dataset and converting all of them into the one marker your tools understand. In pandas that marker is NaN for most columns. The markers you meet in practice are None from Python code. NaN from numeric calculations. NaT for missing dates. pd.NA in the newer nullable columns. And plain text placeholders such as an empty string or N/A or unknown typed by people or written by other systems.

### 1.2 Why does it exist?

This exists because every system writes "nothing here" in its own way. A database sends NULL. Excel leaves a blank cell or shows #N/A. A web form sends an empty string. A sensor writes -999. Code that only looks for one of these markers silently counts the others as real values. Your missing value report then looks better than the data really is.

### 1.3 Why should you learn it?

This builds on handling missing values covered earlier. That lesson decided what to do with a gap. This lesson makes sure you find every gap in the first place. If a gap is hidden behind a placeholder no imputation or dropping strategy will ever see it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form that accepts "N/A" a blank line or the word "unknown" as ways of saying the same thing missing information needs all of them treated the same way when processed. Handling null and NaN values does exactly this for a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's missing value count looked artificially low because their check only recognized one specific missing marker while the data actually used several different ones including an empty string and the text "N/A." Unifying them revealed the true much higher count.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Handling missing values covered earlier in this module addresses the concept broadly. This lesson addresses the technical reality that missing data shows up in several different specific forms that all need to be recognized.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| None | Python's own object for no value. pandas turns it into NaN in numeric columns |
| NaN | Not a Number. A special float value from the IEEE 754 standard that pandas uses as its default missing marker |
| NaT | Not a Time. The missing marker for datetime columns |
| pd.NA | The missing marker used by the nullable pandas types such as Int64 and boolean |
| Sentinel value | A normal looking value used to mean missing. Examples are an empty string or N/A or -1 or 9999 |

### 3.2 Fundamental principles

A conceptual missing value is the idea that data is not present. None and NaN and NaT and pd.NA are the technical markers that carry this idea in code. They do not behave the same way. NaN is a float so a column of whole numbers with one NaN becomes a float column. NaN is also never equal to anything. Even NaN == NaN is False. So a check written as value == np.nan never finds a single missing value. Always use isna or notna instead.

```python
import numpy as np
import pandas as pd

print(np.nan == np.nan)
print(pd.isna(np.nan), pd.isna(None))

ages = pd.Series([25, None, 31])
print(ages.dtype)
print((ages == np.nan).sum())
print(ages.isna().sum())

nullable_ages = pd.Series([25, None, 31], dtype="Int64")
print(nullable_ages.tolist())

```

Output:

```text
False
True True
float64
0
1
[25, <NA>, 31]
```

The first line proves NaN is not equal to itself. The comparison with == finds 0 missing values while isna finds the real 1. The plain Series also turned into float64 because NaN is a float. The nullable Int64 type keeps whole numbers and stores the gap as pd.NA.

![Conceptual missing value being the general idea that data is not present compared with null versus NaN being the specific technical markers different systems use to represent that](../images/handling-null-nan-values/1785921152127-250847449.png)

*This comparison shows exactly why this lesson matters: the same concept missing data has several different technical faces to recognize.*

### 3.3 Important components

- Marker identification finding every specific way missing data is represented in the data.
- Unification converting all of those markers into one standard recognized form.
- Consistency ensuring later tools and code recognize missing data reliably.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Data arrives with missing values represented different ways.
> - Identify every technical marker used for missing data.
> - Convert all of them into one standard missing marker.
> - Every missing value is recognized consistently by later code and tools.

### 4.2 Internal processing

Data arrives with missing values represented different ways you identify every marker used convert all of them into one standard form and every missing value is then recognized consistently by later code.

![Data arriving with missing values represented different ways identifying every technical marker used for missing data converting all of them into one standard missing marker every missing value recognized consistently by later code and tools](../images/handling-null-nan-values/1785921154791-195698705.png)

*This flow is exactly the practical process behind unifying different technical missing-data markers.*

### 4.3 Data flow

Common missing data markers fall into two groups. The first group is the real markers that pandas already understands. These are None and NaN and NaT and pd.NA. The second group is placeholders that look like normal data. These are empty strings and text such as N/A or unknown or a dash. Numeric sentinels such as -1 for age or 9999 for a year also belong here. The first group is handled for you. The second group is your job.

![Common missing data markers including None Python native representation of nothing present NaN a special numeric marker for missing numeric data and empty strings or placeholder text like N A used as missing](../images/handling-null-nan-values/1785921156882-869665345.png)

*Recognizing these markers together is exactly what a developer needs to catch every form missing data actually takes.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset combining sources that each represent missing data differently has every missing marker identified across the combined data. All markers are converted into one standard recognized missing value so missing value tools and later steps work correctly and consistently.

![A dataset combining sources that each represent missing data differently every missing marker identified across the combined data all markers converted into one standard recognized missing value missing value tools and later steps working correctly and consistently](../images/handling-null-nan-values/1785921158647-667596015.png)

*This end-to-end view is exactly how handling null and NaN values fits into a real dataset combining sources with different missing markers.*

### 5.2 Component interaction

- The next lesson covers feature standardization putting numeric features on a comparable scale.
- This builds directly on handling missing values covered earlier in this module.
- It also connects to data integrity checks covered later in this module that relies on missing markers being recognized consistently.

### 5.3 Scalability considerations

The cheapest place to catch placeholders is the moment you load the file. pandas.read_csv already treats a fixed list of strings as missing. That list includes the empty string and NA and N/A and n/a and NULL and null and NaN and nan and None and #N/A. You add your own markers with na_values. You can even pass a dictionary so each column gets its own markers. If NA is a real value in your data you can turn the default list off with keep_default_na=False.

```python
import io
import pandas as pd

raw_csv = """name,country,age
Asha,IN,29
Ravi,NA,-1
Meera,,unknown
"""

default_read = pd.read_csv(io.StringIO(raw_csv))
print(default_read)
print()

careful_read = pd.read_csv(
    io.StringIO(raw_csv),
    keep_default_na=False,
    na_values={"country": [""], "age": ["-1", "unknown"]},
)
print(careful_read)
print(careful_read.isna().sum().to_dict())

```

Output:

```text
    name country      age
0   Asha      IN       29
1   Ravi     NaN       -1
2  Meera     NaN  unknown

    name country   age
0   Asha      IN  29.0
1   Ravi      NA   NaN
2  Meera     NaN   NaN
{'name': 0, 'country': 1, 'age': 2}
```

In the default read pandas wrongly turns NA into a missing country even though NA here could be the real code for Namibia. It also keeps -1 and unknown as real ages so the whole age column becomes text. In the careful read we switch off the default list and name the markers for each column. Now the country stays NA and the age column becomes a clean float column with two gaps.

### 5.4 Where it fits in production

Production pipelines keep the list of missing markers for each source in one config file. Every loader reads from that file. When a new source arrives the team adds its markers once and every job picks them up.

---

## 6. Examples

### 6.1 Beginner example

Recognizing that an empty string in a column actually represents a missing value not a genuinely blank answer.

```python
import numpy as np
import pandas as pd

answers = pd.Series(["Yes", "", "No", "  "])
print("isna before:", answers.isna().sum())

cleaned = answers.str.strip().replace("", np.nan)
print("isna after:", cleaned.isna().sum())

```

Output:

```text
isna before: 0
isna after: 2
```

An empty string and a string of only spaces are not missing to pandas. Stripping spaces first and then replacing the empty string with NaN makes both of them count.

### 6.2 Intermediate example

Unifying several different missing markers like "N/A" "unknown" and an empty string into one standard missing value.

```python
import numpy as np
import pandas as pd

city = pd.Series(["Pune", "N/A", "unknown", "Not Available", "-", "Delhi"])
markers = {"n/a", "unknown", "not available", "-", ""}

is_marker = city.str.strip().str.lower().isin(markers)
city = city.mask(is_marker, np.nan)
print(city.tolist())
print("missing:", city.isna().sum())

```

Output:

```text
['Pune', nan, nan, nan, nan, 'Delhi']
missing: 4
```

Comparing in lower case after stripping spaces means N/A and n/a and " N/A " all match one entry in the marker set. mask replaces every matching row with NaN in one vectorised step.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data warehouse that combines feeds from five source systems keeps a small config file with the missing markers for each system. The billing system sends NULL. The old CRM sends the text NONE. A partner file uses -999 for an unknown amount. The loader applies the right list for each feed so the same gap looks the same in every table.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that unifies text placeholders and a numeric sentinel and then compares the missing count before and after.

```python
import numpy as np
import pandas as pd

TEXT_MARKERS = {"", "n/a", "na", "unknown", "null", "none", "-"}
NUMERIC_SENTINELS = {"age": [-1, 999]}


def unify_missing_values(df):
    df = df.copy()
    for column in df.columns:
        if df[column].dtype == "str" or df[column].dtype == object:
            text = df[column].astype("str").str.strip().str.lower()
            df[column] = df[column].mask(text.isin(TEXT_MARKERS), np.nan)
    for column, sentinels in NUMERIC_SENTINELS.items():
        df[column] = df[column].mask(df[column].isin(sentinels), np.nan)
    return df


if __name__ == "__main__":
    data = pd.DataFrame({
        "status": ["active", "", "N/A", "unknown", "active"],
        "age": [34, -1, 28, 999, 41],
    })
    print("Missing before:", data.isna().sum().to_dict())

    unified = unify_missing_values(data)
    print(unified)
    print("Missing after:", unified.isna().sum().to_dict())
```

Output:

```text
Missing before: {'status': 0, 'age': 0}
   status   age
0  active  34.0
1     NaN   NaN
2     NaN  28.0
3     NaN   NaN
4  active  41.0
Missing after: {'status': 3, 'age': 2}

```

### 7.2 Code explanation

- TEXT_MARKERS holds every placeholder seen in this dataset in lower case. Comparing against a lower case and stripped copy catches N/A and n/a and " na " with one entry.
- NUMERIC_SENTINELS lists the fake numbers for each column. -1 and 999 are impossible ages so they are treated as missing.
- mask keeps a value where the condition is False and puts NaN where it is True. It works on the whole column at once.
- Before the fix pandas reports zero missing values. After the fix it finds three in status and two in age. That gap is exactly the hidden missing data this lesson is about.

### 7.3 Best coding practices

- Run value_counts on every text column and look at the rare values before you decide what counts as missing.
- Keep the marker list in one place and pass it to read_csv with na_values so every load uses the same rules.
- Never test for missing values with == np.nan. Use isna or notna.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing isna and notna and read_csv na_values and mask and replace as the core tools for finding and unifying markers.
- NumPy providing the NaN float value that pandas builds on for numeric data.
- PyArrow which stores missing values in a separate validity bitmap so a null is kept apart from a real NaN float.

### 8.2 Frameworks

Spark and Polars both separate null from NaN. In Spark isNull finds nulls and isnan finds NaN floats. In Polars is_null and is_nan do the same. When you move data between pandas and these tools check which of the two your gaps became.

### 8.3 Tools

A quick profile with value_counts or a profiling report such as ydata-profiling shows the most common and the rarest values of each column. Placeholders usually stand out there.

### 8.4 When to use each

Use the default read_csv list for clean exports. Add na_values when a source uses its own placeholders. Use keep_default_na=False when a default marker such as NA is a real value in your data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handling null and NaN values ensures missing data is recognized consistently regardless of its original technical form.
- It prevents an undercounted or inconsistent missing value assessment.

### 9.2 Drawbacks

- A placeholder can be a real answer. In a survey unknown may be a valid choice and NA may be a country code. Treating it as missing throws away information.
- Finding every non standard marker in a messy dataset needs real inspection of the raw values.

### 9.3 Trade-offs

You trade a small risk of wrongly blanking a real value for an honest count of what is missing. Keep the risk small by setting markers for each column instead of for the whole file.

### 9.4 Common mistakes

- Checking only for NaN and missing placeholder text that means the same thing.
- Writing df[col] == np.nan which never matches anything because NaN is not equal to itself.
- Treating a real value such as NA for Namibia as missing because of the default read_csv list.

---

## 10. Best Practices

### 10.1 Industry standards

Look at the raw unique values of each column before you trust a simple isna check. Then write the markers you find into the loader.

### 10.2 Optimization techniques

Declare markers in read_csv with na_values instead of cleaning them later with many replace calls. The parser handles them in the same pass that reads the file.

### 10.3 Performance recommendations

Print df.isna().sum() before and after unification. A jump in the count is expected. It is the hidden missing data you just found.

---

## 11. Real Company Usage

### 11.1 pandas read_csv defaults

The pandas parser treats a built in list of strings as missing. It includes the empty string and NA and N/A and NULL and NaN and None and #N/A. This list is why an Excel export with #N/A cells usually loads as NaN without any extra work.

### 11.2 Microsoft Excel

Excel shows #N/A when a lookup finds no match. Teams often paste these sheets into reports. When such a sheet is saved as CSV the #N/A text travels with it. pandas catches it by default but many other tools read it as a normal string.

### 11.3 PostgreSQL

In PostgreSQL NULL means no value. NaN is a separate value that a float column can hold. PostgreSQL even treats NaN as equal to NaN when it sorts and compares. So a database column can hold both NULL and NaN and they need separate checks.

### 11.4 Apache Spark

Spark keeps null and NaN apart. isNull and isnan are different functions. The CSV reader has a nullValue option that names the string to read as null. This is the Spark version of na_values.

### 11.5 JSON APIs

Standard JSON has null but no NaN. Python json.dumps writes NaN by default which many JavaScript and Java parsers reject. Convert NaN to None before you send data from pandas to an API.

### 11.6 Apache Arrow and Parquet

Arrow and Parquet store a separate flag for each value that says whether it is null. This is why a Parquet file can keep a real NaN float and a null in the same column without mixing them up.

### 11.7 Production architecture

A typical production setup keeps the marker list for each source in config. Loaders read it at ingestion. A check after loading compares the missing count with the previous run and alerts on a sudden change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that loads a messy CSV and reports how many values are really missing in each column.

### 12.2 Step-by-step implementation

1. Create a sample CSV that uses at least four different placeholders such as an empty cell and N/A and unknown and -1.
2. Load it once with the defaults and print df.isna().sum().
3. Print value_counts for each column and list every placeholder you can see.
4. Load it again with na_values set for each column and compare the two missing counts.

### 12.3 Production-ready approach

A production-ready approach defines missing markers explicitly per source unifies them consistently and re-verifies the missing value count afterward.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing value report that looks almost clean because it only counted NaN. Another is a filter written with == np.nan that silently returns no rows.

### 13.2 Debugging techniques

When a missing count looks too low run df[col].value_counts(dropna=False).tail(20). The rare values at the bottom are where placeholders hide.

### 13.3 Monitoring

Monitor for new unrecognized placeholder text appearing in incoming data that could indicate a new missing data convention from an upstream system.

### 13.4 Logging

Log which specific markers were unified into missing values supporting review and refinement of the marker list.

### 13.5 Security

Do not print or log full raw values while hunting for placeholders. Columns such as names and phone numbers carry personal data. Log the marker and the count instead.

### 13.6 Cost optimization

An accurate unified missing value picture avoids the cost of a wrong downstream decision based on an undercounted gap.

---

## 14. Summary

### 14.1 Key takeaways

- Missing data appears as None and NaN and NaT and pd.NA and as placeholder text or fake numbers.
- NaN is never equal to itself so always use isna and notna.
- Unify every marker into NaN so later steps count and fill gaps correctly.

### 14.2 Important points to remember

- Inspect raw values before you trust a simple isna check.
- Declare markers for each column with na_values and use keep_default_na=False when NA is a real value.
- The next lesson covers feature standardization putting numeric features on a comparable scale.

### 14.3 Quick revision

Handling null and NaN values unifies the different technical markers that represent missing data into one consistently recognized form. The next lesson covers feature standardization putting numeric features on a comparable scale.

