# Fixing Inconsistent Data

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/fixing-inconsistent-data

The previous lesson covered removing duplicate records: catching entries that appear more than once. This lesson covers fixing inconsistent data. It is a related problem where the same real value is written in several different ways across a dataset.

![The same fact written different ways across a dataset standardized by fixing inconsistent data to one form resulting in every record using the same consistent format](../images/fixing-inconsistent-data/1785920326168-374940663.png)

*This is exactly what fixing inconsistent data does: standardizing every variant of the same value into one consistent form.*

---

## 1. Introduction

### 1.1 What is it?

Fixing inconsistent data means finding cases where the same real value is written in several different ways and standardizing them all into one consistent form.

### 1.2 Why does it exist?

Fixing inconsistent data exists because analysis and grouping treat differently formatted versions of the same value as if they were genuinely different silently splitting what should be one category.

### 1.3 Why should you learn it?

Almost every real dataset you will clean as an AI engineer comes from forms or several source systems. Each one writes the same thing its own way. A model or a groupby sees "Mumbai" and "Bombay" and "mumbai " as three different cities. So counts and averages and one hot encoded features all come out wrong until the values are standardized. Inconsistent formatting is also the usual cause of the near duplicates you met in the previous lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A filing cabinet where the same country is labeled "USA" in some folders and "United States" in others makes it impossible to find everything related to that country at once. Fixing inconsistent data solves this same problem for a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's sales-by-country report showed the United States twice once under "USA" and once under "United States" splitting what should have been one total into two smaller misleading numbers. Standardizing the country field fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Removing duplicate records covered in the previous lesson catches repeated rows. Fixing inconsistent data addresses a related but distinct issue: the same value written differently even within otherwise distinct rows.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inconsistent data | The same real value recorded in more than one different form |
| Standard form | The single chosen representation every variant should map to |
| Value mapping | A lookup connecting each variant to its correct standard form |

### 3.2 Fundamental principles

Inconsistent data has the same real value written several different ways. Consistent data instead has every occurrence of the same value written identically.

![Inconsistent data having the same real value written several different ways compared with consistent data having every occurrence of the same value written identically](../images/fixing-inconsistent-data/1785920328182-942447919.png)

*This comparison shows exactly what fixing inconsistent data achieves: one true standardized form for every value.*

### 3.3 Important components

- Detection finding fields where the same value appears written differently.
- A standard form the single chosen representation for that value.
- A mapping connecting every variant to its correct standard form.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Find fields where the same value appears written differently.
> - Choose one standard form for each value.
> - Map every variant to that standard form.
> - The field now uses one consistent format throughout.

### 4.2 Internal processing

You find fields where the same value appears written differently choose one standard form for each value map every variant to that standard form and the field then uses one consistent format throughout.

![Finding fields where the same value appears written differently choosing one standard form for each value mapping every variant to that standard form field now using one consistent format throughout](../images/fixing-inconsistent-data/1785920329880-289300310.png)

*This flow is exactly the practical process behind fixing inconsistent data reliably.*

### 4.3 Data flow

Examples of inconsistent data include category names written different ways like USA and United States units mixed together like kilograms and pounds and capitalization varying across the same field.

![Examples of inconsistent data including category names written different ways like USA and United States units mixed together like kilograms and pounds and capitalization varying across the same field](../images/fixing-inconsistent-data/1785920331715-653914465.png)

*Recognizing these examples together is exactly what a developer needs to spot inconsistent data in a real dataset.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset where the same real value is recorded multiple different ways has its inconsistent fields identified and a standard form chosen. Every variant is mapped to that standard form leaving the dataset using one consistent format for every value.

![A dataset where the same real value is recorded multiple different ways inconsistent fields identified and a standard form chosen every variant mapped to that standard form dataset using one consistent format for every value](../images/fixing-inconsistent-data/1785920333259-617617661.png)

*This end-to-end view is exactly how fixing inconsistent data fits into a real dataset with the same value recorded multiple ways.*

### 5.2 Component interaction

- The next lesson covers handling invalid values catching values that don't make logical sense.
- This builds directly on removing duplicate records covered in the previous lesson.
- It also connects to string cleaning and whitespace and formatting covered later in this module both closely related techniques for standardizing text.

### 5.3 Scalability considerations

A well-maintained mapping table scales cleanly to a large dataset letting new variants be added as they are discovered without redesigning the whole standardization process.

### 5.4 Where it fits in production

Production data pipelines apply standardization mappings automatically ensuring every new record uses the same consistent format as existing data.

---

## 6. Examples

### 6.1 Beginner example

Standardizing a country field so "USA" "U.S.A." and "United States" all map to one consistent value.

Below the value_counts call shows the problem clearly. Before cleaning one country is split into three counts. After cleaning it is one count.

```python
import pandas as pd

orders = pd.DataFrame({"country": ["India", "india", "IN", "Bharat ", "USA", "U.S.A.", "India"]})
print(orders["country"].value_counts())

country_map = {"india": "India", "in": "India", "bharat": "India",
               "usa": "United States", "u.s.a.": "United States"}
key = orders["country"].str.strip().str.lower()
orders["country_clean"] = key.map(country_map).fillna(orders["country"])
print()
print(orders["country_clean"].value_counts())
```

```text
country
India      2
india      1
IN         1
Bharat     1
USA        1
U.S.A.     1
Name: count, dtype: int64

country_clean
India            5
United States    2
Name: count, dtype: int64
```

### 6.2 Intermediate example

Converting a mixed-unit weight field some in kilograms and some in pounds into one consistent unit.

The trick is to convert every row into one unit using a known factor. One pound is exactly 0.45359237 kilograms. Keep the unit column until the conversion is checked so the step can be audited later.

```python
import pandas as pd

parcels = pd.DataFrame({
    "parcel_id": [101, 102, 103, 104],
    "weight": [2.0, 4.4, 1500.0, 0.5],
    "unit": ["kg", "lb", "g", "KG"],
})

to_kg = {"kg": 1.0, "lb": 0.45359237, "g": 0.001}
factor = parcels["unit"].str.lower().map(to_kg)
parcels["weight_kg"] = (parcels["weight"] * factor).round(3)
print(parcels)
print("Unknown units:", factor.isna().sum())
```

```text
   parcel_id  weight unit  weight_kg
0        101     2.0   kg      2.000
1        102     4.4   lb      1.996
2        103  1500.0    g      1.500
3        104     0.5   KG      0.500
Unknown units: 0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A retail analytics platform standardizes product category names collected from many different store systems catching variants like "Electronics" and "electronics " before they split what should be one category into several.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of standardizing inconsistent category values.

```python
import pandas as pd

# A simplified illustration of fixing inconsistent data

STANDARD_MAP = {
    "usa": "United States",
    "u.s.a.": "United States",
    "united states": "United States",
}

def standardize_country(df):
    df = df.copy()
    df["country"] = df["country"].str.strip().str.lower().map(STANDARD_MAP).fillna(df["country"])
    return df

if __name__ == "__main__":
    data = pd.DataFrame({"country": ["USA", "U.S.A.", "united states", "Canada"]})
    print("Before standardization:")
    print(data)

    standardized = standardize_country(data)
    print("\nAfter standardization:")
    print(standardized)
```

```text
Before standardization:
         country
0            USA
1         U.S.A.
2  united states
3         Canada

After standardization:
         country
0  United States
1  United States
2  United States
3         Canada
```

### 7.2 Code explanation

- STANDARD_MAP defines the standard form for every known variant of a value. Its keys are already lowercase and trimmed.
- standardize_country works on a copy so the raw data stays untouched. It normalizes case and whitespace and then maps each variant to its standard form.
- fillna puts back the original value for anything not in the map. That is why Canada survives instead of turning into a missing value.
- The output below shows three country variants collapsing into United States while Canada is left as it was.

### 7.3 Best coding practices

- Normalize case and whitespace before mapping catching more variants with a smaller mapping table.
- Keep a fallback for unmapped values rather than silently losing data that didn't match any known variant.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for str.strip str.lower map and replace which handle most exact mapping work.
- RapidFuzz for fuzzy string matching when variants are too many to list by hand. Its process.extractOne finds the closest standard value with a similarity score.
- Pint for converting physical units such as pounds and kilograms safely.

### 8.2 Frameworks

Data pipeline frameworks commonly apply standardization mappings as an automated stage during ingestion.

### 8.3 Tools

Data profiling tools help surface which fields have the most inconsistent variants before standardization begins.

### 8.4 When to use each

Use an exact mapping table for a known limited set of variants and fuzzy matching when variants are numerous or unpredictable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fixing inconsistent data prevents the same real value from silently splitting into several categories.
- It makes grouping filtering and counting genuinely accurate.

### 9.2 Drawbacks

- Building and maintaining a mapping table takes ongoing effort as new variants appear.
- An overly aggressive mapping can incorrectly merge two genuinely different values.

### 9.3 Trade-offs

Fixing inconsistent data trades some ongoing mapping maintenance for genuinely accurate grouping and analysis.

### 9.4 Common mistakes

- Not accounting for every real variant leaving some inconsistent values unfixed.
- Mapping two genuinely different values together by mistake losing meaningful distinction.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds and maintains a clear mapping table normalizing case and whitespace before matching to catch more variants.

### 10.2 Optimization techniques

Review unmapped values after standardization adding any newly discovered variants to the mapping table.

### 10.3 Performance recommendations

Use vectorized pandas methods like map and str.lower on the whole column instead of a Python loop or apply. Run fuzzy matching only on the unique values of a column and then map the result back. A column with ten lakh rows often has only a few hundred distinct values.

---

## 11. Real Company Usage

### 11.1 OpenRefine

OpenRefine is a free open source tool once known as Google Refine. Its Cluster and Edit feature groups variants such as "U.S.A." and "USA" using key collision methods like fingerprint and nearest neighbour methods like Levenshtein distance. You then pick the standard form for each cluster.

### 11.2 Salesforce

Salesforce offers State and Country/Territory Picklists. They replace free text address fields with standard picklist values based on ISO codes so users cannot type a new spelling.

### 11.3 ISO 3166 country codes

ISO 3166 gives every country a standard code such as IN for India and US for the United States. Many teams map all country spellings to these codes instead of inventing their own standard form.

### 11.4 GST state codes

In India every GSTIN starts with a two digit state code such as 27 for Maharashtra and 29 for Karnataka. Mapping state names to this code removes spellings like "Maharastra" or "MH" from billing data.

### 11.5 libphonenumber

Google's open source libphonenumber library parses phone numbers written in many styles. It formats them in the international E.164 form such as +919876543210 so that one number is always stored one way.

### 11.6 Unicode CLDR

The Unicode CLDR project publishes standard names and formats for countries and languages and currencies. Libraries such as Babel use it which saves teams from writing their own lookup tables.

### 11.7 Production architecture

A typical production architecture maintains a mapping table for known variants applies it automatically during ingestion and flags unmapped values for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that standardizes an inconsistent category field in a sample dataset.

### 12.2 Step-by-step implementation

1. Load a sample dataset with several written variants of the same category.
2. Build a mapping table covering the known variants.
3. Write a function normalizing and mapping each value to its standard form.
4. Check for any values left unmapped after standardization.

### 12.3 Production-ready approach

A production-ready approach maintains a well-tested mapping table applies it automatically and flags unmapped values for ongoing review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a report undercounting a category because some of its written variants were never added to the mapping table.

### 13.2 Debugging techniques

When a category count seems too low check for unmapped variants of that value still present in the raw data.

### 13.3 Monitoring

Monitor how many values fall through standardization unmapped on each run watching for a growing list of unrecognized variants.

### 13.4 Logging

Log every value that could not be mapped to a standard form supporting ongoing maintenance of the mapping table.

### 13.5 Security

Be careful when an automatic or fuzzy match merges people or companies. Two different customers with similar names merged into one record can expose one person's orders or address to another. Keep merges of identity fields under human review.

### 13.6 Cost optimization

Accurate standardization avoids the cost of investigating and re-running analysis after discovering a misleading split category.

---

## 14. Summary

### 14.1 Key takeaways

- Fixing inconsistent data standardizes every variant of a real value into one consistent form.
- A mapping table connects each known variant to its correct standard form.
- Consistent formatting is essential for accurate grouping filtering and counting.

### 14.2 Important points to remember

- Normalize case and whitespace before mapping.
- Flag unmapped values for ongoing review.
- The next lesson covers handling invalid values catching values that don't make logical sense.

### 14.3 Quick revision

Fixing inconsistent data standardizes every written variant of a real value into one consistent form keeping grouping and analysis accurate. The next lesson covers handling invalid values catching values that don't make logical sense.

