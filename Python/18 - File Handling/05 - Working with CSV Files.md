# Working with CSV Files

*Python › File Handling*

Source: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-working-with-csv-files

A Chennai wholesale trader genuinely keeps stock records in a real spreadsheet, rows and columns, item name, quantity, price. Manually splitting a plain text line on every comma, exactly what the reading-files topic's example did for sales_log.txt, genuinely breaks the instant an item name itself contains a comma, "Rice, Basmati". Python's built-in csv module genuinely handles this correctly, understanding real rows and columns the way a spreadsheet actually does.

This topic covers csv.reader, csv.writer, and csv.DictReader, the genuine, standard tools for working with tabular data stored as a real .csv file.

![csv module, reads and writes genuine rows and columns, each row becomes a real list or dict](images/python-working-with-csv-files/1786105453436-95008769.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Chennai wholesale trader's stock spreadsheet genuinely has real rows and columns, item name, quantity, price, and one item is genuinely named "Rice, Basmati", a comma sitting right inside the name itself. csv.reader genuinely understands that comma is part of the quoted value, not a real column separator, exactly what manually splitting the reading-files topic's plain text on commas would have gotten wrong.

### 1.2 The business problem

> **The business problem**
>
> Manually splitting a line on commas, exactly line.split(",") from earlier modules, genuinely breaks the moment a real value itself contains a comma, silently producing the genuinely wrong number of columns.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The csv module genuinely understands real spreadsheet-style structure, quoted values, commas inside them, correctly, exactly the Chennai trader's "Rice, Basmati" entry, avoiding the fragile manual splitting from earlier examples.

---

## 2. Core Concepts

### 2.1 csv.reader(file), genuinely rows as lists

csv.reader(file), used inside a with block from the previous topic, genuinely yields each row as a real list of strings, one item per column.

### 2.2 csv.writer(file), genuinely writing rows

csv.writer(file).writerow(["Rice", "50", "45"]) genuinely writes one correctly-formatted row, handling any needed quoting automatically.

### 2.3 csv.DictReader(file), genuinely rows as dictionaries

csv.DictReader(file) genuinely uses the first row as column headers, yielding each following row as a real dictionary, exactly Module 10's dictionaries, keyed by those header names.

### 2.4 newline="", genuinely a real, required detail

Opening a csv file genuinely needs open(filename, newline=""), a small but real, standard detail preventing extra blank rows from appearing on some systems.

| Tool | Genuinely Yields |
|---|---|
| csv.reader(file) | Each row as a real list of strings |
| csv.writer(file) | A writer object, .writerow() writes one row |
| csv.DictReader(file) | Each row as a real dictionary, keyed by header |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, reading the wholesale trader's stock.csv**
>
> with open("stock.csv", newline="") as file: opens it, exactly the previous topic's pattern.reader = csv.reader(file) wraps the open file.for row in reader: genuinely yields each row as a real list.row[0] is genuinely the item name, row[1] the quantity, exactly like accessing a Module 8 list.

![csv dot reader on an open file, each real line splits on commas correctly, even a comma genuinely inside quotes stays intact](images/python-working-with-csv-files/1786105459168-290009848.png)

---

## 4. Architecture & System Design

### 4.1 CSV as a genuine universal exchange format

A .csv file genuinely works as a universal exchange format, a spreadsheet program, a database export, and a Python script can all genuinely read and write the exact same file, exactly the Chennai trader's stock.csv moving between a real spreadsheet and this topic's script.

---

## 5. Examples

### 5.1 A simple example

Writing a small stock.csv with csv.writer, then reading it back with csv.reader.

### 5.2 A slightly bigger example

The exact same stock.csv, now read with csv.DictReader, accessing each row by real column name instead of position.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Chennai wholesale trader's inventory script genuinely writes daily stock counts to stock.csv with csv.writer, and a separate reporting script genuinely reads it back with csv.DictReader, exactly this topic's real-life example, computing real, correct totals even with commas inside item names.

---

## 6. Code Implementation

Here is the wholesale trader's stock tracking from this topic's production example, worked out fully in code.

```python
import csv

stock_items = [
    {"item": "Rice, Basmati", "quantity": 120, "price": 85},
    {"item": "Sugar", "quantity": 200, "price": 42},
    {"item": "Toor Dal", "quantity": 75, "price": 110},
]

with open("stock.csv", "w", newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["item", "quantity", "price"])
    for entry in stock_items:
        writer.writerow([entry["item"], entry["quantity"], entry["price"]])

with open("stock.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    total_value = 0
    for row in reader:
        value = int(row["quantity"]) * int(row["price"])
        total_value += value
        print(f"{row['item']}: {row['quantity']} units, worth Rs {value}")

print(f"Total stock value: Rs {total_value}")
```

---

## 7. Libraries & Ecosystem

- csv, genuinely part of Python's own standard library, no separate installation needed at all.
- Module 17's pip and PyPI topic, pandas, a genuinely powerful third-party alternative for much larger, more complex tabular data.
- Module 18's working with JSON files, the next topic, for real data that is genuinely nested rather than tabular.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correctly genuinely handles a comma sitting inside a quoted value, exactly "Rice, Basmati" in this topic's example.
- csv.DictReader genuinely lets code refer to columns by real, meaningful name rather than fragile position.
- A .csv file genuinely opens correctly in spreadsheet software too, a real, widely shared format.

### 8.2 Limitations

- CSV genuinely represents flat, tabular data only, a real, deeply nested structure needs JSON instead, the next topic.
- Every value read from a CSV genuinely arrives as a string, converting to int or float, exactly this topic's example, is a genuinely necessary extra step.

### 8.3 Alternatives to consider

For data genuinely small and simple enough to fit in one plain variable, exactly most exercises through Module 17, skipping CSV entirely and using a real Module 8 list or Module 10 dictionary remains simpler.

---

## 9. Best Practices

- Always genuinely open a CSV file with newline="", exactly this topic's reading and writing examples.
- Prefer csv.DictReader over csv.reader once a real file has genuinely meaningful column headers.
- Convert numeric columns explicitly after reading, exactly int(row["quantity"]) in this topic's example.

---

## 10. Real Company Usage

Data exports and imports between genuinely real, different systems, exactly this topic's stock.csv moving between a spreadsheet and a script, overwhelmingly rely on the CSV format as a common, universal ground.

Reporting and analytics pipelines at real companies commonly read CSV exports produced by an entirely separate system, exactly this topic's reporting script reading stock.csv.

---

## 11. Hands-on Project

Let us build a small program tracking genuine student marks in a CSV file, then computing each student's real average.

```python
import csv

students = [
    {"name": "Ananya", "maths": 88, "science": 92, "english": 79},
    {"name": "Ravi", "maths": 65, "science": 70, "english": 74},
    {"name": "Meera", "maths": 95, "science": 89, "english": 91},
]

with open("marks.csv", "w", newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["name", "maths", "science", "english"])
    for s in students:
        writer.writerow([s["name"], s["maths"], s["science"], s["english"]])

with open("marks.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        marks = [int(row["maths"]), int(row["science"]), int(row["english"])]
        average = round(sum(marks) / len(marks), 2)
        print(f"{row['name']}: average {average}")
```

Run this program and see genuine student data flow through stock.csv-style rows and columns, csv.DictReader accessing each real value by meaningful column name, exactly this topic's core approach applied to a fresh, real dataset.

---

## 12. Production Tips & Debugging

- Extra blank rows on some systems almost always mean newline="" was genuinely left off when opening the file.
- A KeyError from DictReader genuinely means the header row spelling does not exactly match the key being accessed.
- Remember every value from csv.reader or DictReader genuinely arrives as a string, convert before doing real arithmetic.

> **Common mistake**
>
> Forgetting to genuinely convert a numeric CSV column before adding it, "50" + "30" genuinely concatenates strings into "5030" instead of correctly adding to 80, exactly Module 2's dynamic typing gotcha resurfacing here.

---

## 13. Summary

The csv module genuinely reads and writes real spreadsheet-style data correctly, exactly the Chennai wholesale trader's "Rice, Basmati" entry, handling a comma inside a value the way manual splitting from earlier modules never could.

- csv.reader yields each row as a real list, csv.DictReader yields each row as a real dictionary keyed by header.
- csv.writer.writerow() genuinely writes one correctly-formatted row at a time, handling quoting automatically.
- The final file-handling topic, working with JSON files, covers genuinely nested real data CSV cannot represent at all.
