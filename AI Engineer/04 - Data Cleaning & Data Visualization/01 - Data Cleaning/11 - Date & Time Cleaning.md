# Date & Time Cleaning

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/date-time-cleaning

The previous lesson covered whitespace and formatting: catching hidden spacing issues in text. This lesson covers date and time cleaning. It standardizes dates that were collected from different sources and recorded in different formats.

![Dates recorded in several different formats standardized by date and time cleaning into one format resulting in every date sortable and comparable the same way](../images/date-time-cleaning/1785920937807-63201415.png)

*This is exactly what date and time cleaning does: standardizing dates from different formats into one consistent sortable form.*

---

## 1. Introduction

### 1.1 What is it?

Date and time cleaning standardizes dates recorded in different formats into one consistent datetime type so they can be sorted and compared correctly.

### 1.2 Why does it exist?

Date and time cleaning exists because different systems and people record dates differently and mixed formats can't be reliably sorted or compared until they share one consistent representation.

### 1.3 Why should you learn it?

Dates are everywhere in real datasets: order dates and signup times and log timestamps. Indian data mostly writes dates day first like 05/06/2024 for 5 June while many tools assume the American month first order. A parser that guesses wrongly does not raise an error. It just gives you the wrong date. Time series charts later in this course and every time based feature you build for a model depend on getting this right.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Combining records from two countries that write dates differently one as month-day-year and the other as day-month-year without translating them into one format leads to real confusion about which date actually came first. Date cleaning solves exactly this.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's sales trend chart looked scrambled because dates from two different source systems used different formats and sorting them as text put them in the wrong order entirely. Converting to a real datetime type fixed the chart immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Whitespace and formatting covered in the previous lesson addressed general text noise. Date and time cleaning addresses a more specific high-stakes case: getting dates wrong breaks sorting and any real time-based analysis.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Date format | The specific pattern a date is written in like month-day-year |
| Datetime type | A proper data type representing a date supporting real date math |
| Time zone | The regional offset a date and time is recorded relative to |

### 3.2 Fundamental principles

Dates stored as text in different formats cannot be sorted or compared correctly. Dates as a real datetime type instead support genuine date math with one standard format.

![Dates as text having different formats that cannot be sorted or compared correctly compared with dates as datetime having one standard format that supports real date math](../images/date-time-cleaning/1785920939895-720154652.png)

*This comparison shows exactly what date cleaning fixes: text dates that look right but sort wrong versus a real datetime type that behaves correctly.*

### 3.3 Important components

- Format identification recognizing the different date formats present in the data.
- Parsing converting each format into a standard datetime type.
- Error handling dealing with dates that fail to parse or don't actually exist.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify every different date format present in the data.
> - Parse each format into a standard datetime type.
> - Handle any dates that fail to parse correctly.
> - Every date now uses one consistent sortable format.

### 4.2 Internal processing

You identify every different date format present parse each into a standard datetime type handle any that fail to parse and every date then uses one consistent sortable format.

![Identifying every different date format present in the data parsing each format into a standard datetime type handling any dates that fail to parse correctly every date now using one consistent sortable format](../images/date-time-cleaning/1785920941470-346626632.png)

*This flow is exactly the practical process behind standardizing dates from multiple mixed formats.*

### 4.3 Data flow

Common date cleaning problems include mixed formats like MM DD YYYY and DD MM YYYY together inconsistent time zones across records and invalid dates like February 30th that don't actually exist.

![Common date cleaning problems including mixed formats like MM DD YYYY and DD MM YYYY together inconsistent time zones across records and invalid dates like February 30th that do not actually exist](../images/date-time-cleaning/1785920943148-998728886.png)

*Recognizing these problems together is exactly what a developer needs to properly clean a real messy date field.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset with dates collected from multiple sources in different formats has every format identified and parsed into a standard datetime type. Unparseable or invalid dates are handled explicitly so every date is sortable comparable and ready for time-based analysis.

![A dataset with dates collected from multiple sources in different formats every date format identified and parsed into a standard datetime type unparseable or invalid dates handled explicitly every date sortable comparable and ready for time-based analysis](../images/date-time-cleaning/1785920944651-407433130.png)

*This end-to-end view is exactly how date and time cleaning fits into a real dataset with mixed date formats from multiple sources.*

### 5.2 Component interaction

- The next lesson covers encoding issues fixing text corrupted by character encoding mismatches.
- This connects directly to the Time Series Visualization module later in this course.
- It also builds on data type conversion covered earlier in this module applying that same conversion idea specifically to dates.

### 5.3 Scalability considerations

Explicitly specifying the expected date format during parsing scales more reliably to a large dataset than relying on automatic format guessing.

### 5.4 Where it fits in production

Production data pipelines standardize incoming dates to one format and time zone immediately preventing mixed formats from ever reaching downstream analysis.

---

## 6. Examples

### 6.1 Beginner example

Converting a small list of dates written as text into a proper datetime type.

Dates written day first as text sort by the day number and not by the real date. Converting them to datetime fixes the order and lets you do date math like finding the gap between two dates.

```python
import pandas as pd

dates = pd.Series(["02-11-2024", "15-02-2024", "30-10-2024"])
print("Sorted as text:", sorted(dates))

parsed = pd.to_datetime(dates, format="%d-%m-%Y")
print("Sorted as dates:", parsed.sort_values().dt.strftime("%d %b %Y").tolist())
print("Days from first to last:", (parsed.max() - parsed.min()).days)
```

```text
Sorted as text: ['02-11-2024', '15-02-2024', '30-10-2024']
Sorted as dates: ['15 Feb 2024', '30 Oct 2024', '02 Nov 2024']
Days from first to last: 261
```

The text sort compares the day part first so 2 November lands before 15 February. Full ISO dates like 2024-11-02 do sort correctly as text because the largest unit comes first. That is one reason ISO 8601 is the safest format to store.

### 6.2 Intermediate example

Handling a mix of two different date formats within the same column parsing both correctly.

This example shows why guessing is dangerous. With format="mixed" pandas reads 05/06/2024 as 6 May because it assumes month first. It reads 13/06/2024 as 13 June because 13 cannot be a month. One column ends up with two different rules and no error. Giving the exact format or dayfirst=True fixes it. The second half localizes times recorded in India and converts them to UTC. India uses one time zone Asia/Kolkata at UTC plus 5:30 with no daylight saving.

```python
import pandas as pd

raw = pd.Series(["05/06/2024", "13/06/2024"])
print("mixed guess :", pd.to_datetime(raw, format="mixed").dt.strftime("%d %b %Y").tolist())
print("exact format:", pd.to_datetime(raw, format="%d/%m/%Y").dt.strftime("%d %b %Y").tolist())

ist_times = pd.to_datetime(pd.Series(["2024-06-05 09:30", "2024-06-05 23:45"]))
ist = ist_times.dt.tz_localize("Asia/Kolkata")
print(ist.dt.tz_convert("UTC").tolist())
```

```text
mixed guess : ['06 May 2024', '13 Jun 2024']
exact format: ['05 Jun 2024', '13 Jun 2024']
[Timestamp('2024-06-05 04:00:00+0000', tz='UTC'), Timestamp('2024-06-05 18:15:00+0000', tz='UTC')]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A global sales platform standardizes order timestamps from stores in different countries and time zones into one consistent format ensuring trend charts and reports reflect the true chronological order of events.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of standardizing mixed date formats.

```python
import pandas as pd

# A simplified illustration of date and time cleaning

def clean_dates(series):
    return pd.to_datetime(series, errors="coerce", format="mixed")

if __name__ == "__main__":
    raw_dates = pd.Series(["2024-01-15", "01/16/2024", "not_a_date", "2024-02-30"])
    print("Before cleaning:")
    print(raw_dates.tolist())

    cleaned = clean_dates(raw_dates)
    print("\nAfter cleaning:")
    print(cleaned.tolist())
```

```text
Before cleaning:
['2024-01-15', '01/16/2024', 'not_a_date', '2024-02-30']

After cleaning:
[Timestamp('2024-01-15 00:00:00'), Timestamp('2024-01-16 00:00:00'), NaT, NaT]
```

### 7.2 Code explanation

- to_datetime with format="mixed" guesses the format of each value separately. It reads 01/16/2024 as 16 January because 16 cannot be a month.
- errors="coerce" turns anything unparseable into NaT which is the missing value for dates. That covers both not_a_date and the impossible date 2024-02-30.
- The output shows the two valid dates parsed and the two bad values as NaT.
- The pandas documentation calls format="mixed" risky. Use it only to explore. In a pipeline give the exact format for each source.

### 7.3 Best coding practices

- Specify an exact expected format when possible rather than relying entirely on automatic guessing. For Indian sources use format="%d/%m/%Y" or dayfirst=True.
- Handle time zones explicitly. Store timestamps in UTC and convert to Asia/Kolkata only for display.
- Use unit="s" or unit="ms" for Unix timestamps. Use origin="1899-12-30" with unit="D" for Excel serial date numbers like 45000 which is 15 March 2023.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing to_datetime as the core tool for parsing and standardizing dates.
- The datetime and zoneinfo modules in the standard library. zoneinfo gives real time zones like Asia/Kolkata from the IANA time zone database.
- python-dateutil for flexible parsing of unusual formats. pandas uses it for some of its own guessing.

### 8.2 Frameworks

Data pipeline frameworks commonly standardize date fields to one format and time zone during ingestion.

### 8.3 Tools

Data profiling tools help identify how many different date formats are actually present before choosing a cleaning strategy.

### 8.4 When to use each

Specify an exact format when the data source is known and consistent and use automatic mixed-format parsing when dates genuinely come from varied sources.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Date and time cleaning makes sorting comparison and time-based analysis genuinely correct.
- It catches invalid dates like a nonexistent February 30th that a text-based check would miss.

### 9.2 Drawbacks

- Automatic format guessing can misread an ambiguous date like 01/02/2024. Is it 1 February or 2 January? Nothing in the value tells you.
- Handling time zones correctly adds real complexity to date cleaning especially for countries with daylight saving where some local times happen twice or never.

### 9.3 Trade-offs

Date and time cleaning trades some added parsing complexity for genuinely correct sorting and time-based analysis.

### 9.4 Common mistakes

- Leaving dates as text silently sorting them incorrectly as strings instead of true chronological order.
- Ignoring time zone differences mixing local and UTC times as if they were the same.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice converts every date to a real datetime type immediately standardizing time zones explicitly rather than ignoring them.

### 10.2 Optimization techniques

Specify the exact expected date format when the source is known since it parses faster and more reliably than automatic guessing.

### 10.3 Performance recommendations

Giving an exact format is much faster than format="mixed" because pandas does not need to guess for each value. Convert once while loading with parse_dates in read_csv or right after loading. Do not convert inside loops or apply calls.

---

## 11. Real Company Usage

### 11.1 ISO 8601

ISO 8601 is the international standard for writing dates like 2024-06-05 and times like 2024-06-05T09:30:00+05:30. Most APIs and databases accept it. Dates in this form sort correctly even as text.

### 11.2 IANA time zone database

The IANA tz database is the shared source of time zone rules used by Linux and macOS and Android and Python's zoneinfo. India is listed as Asia/Kolkata.

### 11.3 Unix time

Unix time counts seconds since 1 January 1970 UTC. Logs and many APIs use it. Converting 1767225600 with unit="s" gives 1 January 2026.

### 11.4 Excel serial dates

Excel stores dates as day numbers. Because of an old leap year bug that treats 1900 as a leap year you pass origin 1899-12-30 to pandas for modern Excel dates instead of 1900-01-01.

### 11.5 Stripe and GitHub APIs

The Stripe API returns times as Unix timestamps such as the created field. The GitHub REST API returns ISO 8601 strings in UTC. A pipeline that reads both must convert them to one type.

### 11.6 PostgreSQL timestamptz

PostgreSQL's timestamp with time zone type stores values in UTC internally and converts them using the session time zone on output. The plain timestamp type stores no zone at all and that difference causes many reporting bugs.

### 11.7 Production architecture

A typical production architecture standardizes every incoming date to one datetime type and time zone immediately flagging any date that fails to parse for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that standardizes a sample column containing mixed date formats.

### 12.2 Step-by-step implementation

1. Load a sample column with dates in at least two different formats including one invalid date.
2. Write a function parsing the mixed formats into a standard datetime type.
3. Handle the invalid date gracefully rather than crashing.
4. Verify the cleaned dates now sort in genuine chronological order.

### 12.3 Production-ready approach

A production-ready approach standardizes dates and time zones immediately on ingestion handling unparseable values explicitly rather than silently.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a time-based chart or sort looking scrambled because dates were still stored as text instead of a real datetime type.

### 13.2 Debugging techniques

When a time-based analysis looks wrong check the actual data type of the date column before investigating the analysis logic itself.

### 13.3 Monitoring

Monitor how many dates fail to parse on each ingestion run watching for a spike that could indicate an upstream format change.

### 13.4 Logging

Log every date that failed to parse supporting review and correction of genuine data problems.

### 13.5 Security

Handle timestamp data carefully when it could reveal sensitive information like precise user activity timing.

### 13.6 Cost optimization

Catching date parsing failures early avoids the cost of a misleading time-based report reaching decision-makers.

---

## 14. Summary

### 14.1 Key takeaways

- Date and time cleaning standardizes dates from mixed formats into one consistent datetime type.
- Mixed formats time zone differences and invalid dates are common problems to handle.
- A real datetime type is required for genuinely correct sorting and time-based analysis.

### 14.2 Important points to remember

- Convert dates to a real datetime type never leave them as text.
- Standardize time zones explicitly rather than ignoring them.
- The next lesson covers encoding issues fixing text corrupted by character encoding mismatches.

### 14.3 Quick revision

Date and time cleaning standardizes dates from mixed formats into one consistent datetime type enabling correct sorting and time-based analysis. The next lesson covers encoding issues fixing text corrupted by character encoding mismatches.

