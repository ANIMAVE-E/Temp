# Working with JSON Files

*Python › File Handling*

Source: https://algorithmxlr8.io/languages/python/module-18-file-handling/python-working-with-json-files

The previous topic's CSV files handled the Chennai trader's flat, tabular stock data perfectly, but what about a genuinely nested customer record, an order with a real list of items, each item itself a real dictionary? A CSV row genuinely cannot represent that at all. A Coimbatore courier company's real parcel record, containing a sender, a receiver, and a real list of package contents all nested together, is exactly this kind of genuinely nested data, and JSON is the standard real format for it.

This topic covers json.dump, json.load, json.dumps, and json.loads, the genuine tools for converting Python's own dictionaries and lists to and from real, nested JSON text.

![json module, converts real Python objects to text and back, nested dicts and lists survive intact](images/python-working-with-json-files/1786105511483-871404415.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company's real parcel record genuinely nests a sender, a receiver, and a real list of package contents all together, something a flat CSV row from the previous topic genuinely cannot represent at all. json.dump(parcel_record, file), where parcel_record is a genuine nested Python dictionary, exactly Module 10's nested dictionaries, writes that entire real structure to disk intact, ready to be genuinely read back exactly as it was.

### 1.2 The business problem

> **The business problem**
>
> A genuinely nested Python structure, a dictionary containing a real list of dictionaries, exactly Module 10's nested dictionaries, has no real way to be written as a flat CSV row at all.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> JSON genuinely preserves real nested structure, exactly the Coimbatore courier company's sender-receiver-contents record, converting a Python dictionary to text and back without losing any of that real structure at all.

---

## 2. Core Concepts

### 2.1 json.dump(data, file), genuinely writing to a file

json.dump(parcel_record, file), inside a with block from an earlier topic, genuinely writes a real Python dictionary or list directly to an open file as JSON text.

### 2.2 json.load(file), genuinely reading from a file

json.load(file) genuinely reads JSON text from an open file and rebuilds the exact same real Python dictionary or list it came from.

### 2.3 json.dumps and json.loads, genuinely working with strings

json.dumps(data) genuinely converts to a real JSON string in memory, without touching a file at all, json.loads(text) genuinely converts that string back, both useful outside file handling too, exactly APIs seen in later modules.

### 2.4 A genuinely direct mapping between types

A Python dict genuinely becomes a JSON object, a Module 8 list genuinely becomes a JSON array, strings, numbers, booleans, and None all genuinely map directly too.

| Python Type | Genuine JSON Equivalent |
|---|---|
| dict | object, curly braces |
| list | array, square brackets |
| str, int, float, bool, None | string, number, boolean, null |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, saving the courier company's parcel record**
>
> Build parcel_record as a genuine nested Python dictionary, exactly Module 10's nested dictionaries.with open("parcel.json", "w") as file: opens it, exactly the with statement topic's pattern.json.dump(parcel_record, file) writes it as real JSON text.json.load(file), in a fresh with block, genuinely rebuilds the exact same nested dictionary later.

![json dot dump on a real dict, written as genuine JSON text, json dot load rebuilds the exact same dict](images/python-working-with-json-files/1786105513851-404461.png)

---

## 4. Architecture & System Design

### 4.1 JSON as a genuine universal data-exchange format

JSON genuinely works as a universal data-exchange format across nearly every real programming language and web API, exactly the Coimbatore courier company's parcel.json readable by a completely different real system too.

---

## 5. Examples

### 5.1 A simple example

A small, flat dictionary written with json.dump and read back with json.load.

### 5.2 A slightly bigger example

A genuinely nested dictionary, containing a real list of dictionaries inside it, written and read back intact.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore courier company's booking system genuinely saves each parcel record, sender, receiver, and a real list of package contents, as its own parcel.json file, exactly this topic's real-life example, later reading it back to print a full, correctly nested dispatch slip.

---

## 6. Code Implementation

Here is the courier company's parcel record from this topic's production example, worked out fully in code.

```python
import json

parcel_record = {
    "sender": {"name": "Arjun", "city": "Coimbatore"},
    "receiver": {"name": "Divya", "city": "Madurai"},
    "contents": [
        {"item": "Textbooks", "weight_kg": 2.0},
        {"item": "Clothes", "weight_kg": 1.5},
    ],
    "insured": True,
}

with open("parcel.json", "w") as file:
    json.dump(parcel_record, file, indent=2)

with open("parcel.json", "r") as file:
    loaded_record = json.load(file)

print(f"Sender: {loaded_record['sender']['name']} from {loaded_record['sender']['city']}")
print(f"Receiver: {loaded_record['receiver']['name']} from {loaded_record['receiver']['city']}")
print("Contents:")
for item in loaded_record["contents"]:
    print(f"  {item['item']} - {item['weight_kg']}kg")
print(f"Insured: {loaded_record['insured']}")
```

---

## 7. Libraries & Ecosystem

- json, genuinely part of Python's own standard library, no separate installation needed at all.
- The previous topic's pip and PyPI, the requests library, genuinely returns real API responses as JSON, using this exact same module underneath.
- Module 10's nested dictionaries, the genuine Python structure JSON most naturally maps onto.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correctly preserves genuinely nested structure, exactly the courier company's sender-receiver-contents record, unlike flat CSV.
- A genuinely universal format, readable by nearly every other real programming language and web service too.
- json.dump(data, file, indent=2) genuinely produces real, human-readable output, easy to inspect directly.

### 8.2 Limitations

- JSON genuinely has no real way to represent a Python tuple or set directly, both are converted to a plain array, losing their original real type.
- A genuinely large, deeply nested file can become harder to skim visually than a flat CSV table.

### 8.3 Alternatives to consider

For genuinely flat, tabular data, exactly the previous topic's stock.csv, CSV remains simpler and more directly compatible with spreadsheet software.

---

## 9. Best Practices

- Use indent=2 in json.dump() for a genuinely readable file, exactly this topic's parcel.json example.
- Prefer JSON over CSV the moment a real structure genuinely needs nesting, exactly the courier company's contents list.
- Use json.dumps() and json.loads() specifically when working with a string directly, no real file involved at all.

---

## 10. Real Company Usage

Nearly every genuinely real web API response, exactly the previous topic's requests library, arrives formatted as JSON, this exact module is what parses it into a usable real Python dictionary.

Configuration files and structured data exports across genuinely real companies overwhelmingly use JSON once the data has any real nesting at all.

---

## 11. Hands-on Project

Let us build a small program saving a genuine student's full academic record, nested subjects and marks, as a JSON file, then reading it back.

```python
import json

student_record = {
    "name": "Kiran",
    "class": "10th",
    "subjects": [
        {"name": "Maths", "marks": 88},
        {"name": "Science", "marks": 91},
        {"name": "English", "marks": 76},
    ],
    "passed": True,
}

with open("student_record.json", "w") as file:
    json.dump(student_record, file, indent=2)

with open("student_record.json", "r") as file:
    loaded = json.load(file)

total = sum(subject["marks"] for subject in loaded["subjects"])
average = round(total / len(loaded["subjects"]), 2)

print(f"{loaded['name']}, Class {loaded['class']}")
for subject in loaded["subjects"]:
    print(f"  {subject['name']}: {subject['marks']}")
print(f"Average: {average}")
```

Run this program and see the genuinely nested student record, subjects as a real list of dictionaries inside one outer dictionary, survive being written to disk and read back exactly intact, exactly this topic's core guarantee proven live.

---

## 12. Production Tips & Debugging

- A json.decoder.JSONDecodeError genuinely means the file content is not valid JSON, check for a missing comma or bracket.
- A TypeError from json.dump() genuinely means the data includes something JSON cannot represent, like a raw Module 16 object without conversion.
- Use indent=2 while genuinely debugging, then remove it for a smaller file size once a real project goes to production.

> **Common mistake**
>
> Genuinely passing a Python set to json.dump(), sets are not valid JSON at all, raising a TypeError, converting it to a real Module 8 list first fixes this.

---

## 13. Summary

JSON genuinely preserves real nested structure, exactly the Coimbatore courier company's sender-receiver-contents parcel record, that a flat CSV row from the previous topic could never represent at all.

- json.dump() and json.load() genuinely work directly with an open file, json.dumps() and json.loads() genuinely work with a plain string instead.
- A Python dict genuinely maps to a JSON object, a list genuinely maps to a JSON array, both directions round-trip correctly.
- The final topic in this module, pathlib for file paths, covers a genuinely cleaner, modern way to work with file locations themselves.
