# Encoding Issues

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/encoding-issues

The previous lesson covered date and time cleaning: standardizing dates from mixed formats. This lesson covers encoding issues. It fixes text that got corrupted because it was read using the wrong character encoding.

![Text corrupted by a character encoding mismatch fixed by fixing encoding issues restoring the original correct text resulting in text displaying and comparing correctly again](../images/encoding-issues/1785921040018-376277426.png)

*This is exactly what fixing encoding issues does: restoring text that was corrupted by being read with the wrong character encoding.*

---

## 1. Introduction

### 1.1 What is it?

Fixing encoding issues means identifying the original character encoding a piece of text was written in and re-decoding it correctly restoring garbled characters to their intended form.

### 1.2 Why does it exist?

Encoding issues exist because text is stored as raw bytes and reading those bytes with the wrong encoding assumption turns perfectly valid characters into garbled unreadable symbols.

### 1.3 Why should you learn it?

Indian datasets mix English with Hindi and other Indian scripts and with symbols like ₹. Each Devanagari letter takes three bytes in UTF-8 while each English letter takes one. A file exported from an old Windows tool or from Excel and read with the wrong encoding turns customer names into junk like CafÃ©. Sometimes it crashes the load with UnicodeDecodeError. Plain string cleaning cannot repair this. You have to understand bytes and encodings.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A letter written in one language and read using the wrong alphabet turns into nonsense symbols even though the original message was perfectly readable. Encoding issues do the same thing to text data read with the wrong character encoding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team imported customer names from an international system and found accented letters replaced with strange symbol sequences making names unreadable. Fixing the encoding restored every name to its correct original form.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> String cleaning covered earlier in this module fixes noise like extra symbols. Encoding issues are different: the underlying text itself was misread and cleaning alone can't recover the original characters without fixing the encoding first.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Character encoding | A scheme mapping raw bytes to actual readable characters |
| Mojibake | Garbled text that results from decoding bytes with the wrong encoding |
| UTF-8 | A widely used modern character encoding supporting virtually any character |

### 3.2 Fundamental principles

Text is stored as bytes and an encoding says how to turn those bytes into characters. Decode with the same encoding that was used to write the text and every character comes back exactly. Decode with a different one and special characters turn into garbled symbols or the decode fails with an error.

![Wrong encoding having special characters turn into garbled symbols compared with correct encoding having every character display exactly as intended](../images/encoding-issues/1785921042052-952728220.png)

*This comparison shows exactly what fixing an encoding issue restores: text displaying correctly instead of appearing as broken garbled symbols.*

### 3.3 Important components

- The raw bytes the actual stored data. Bytes have no meaning until an encoding is applied to them.
- The original encoding the scheme the text was really written in such as UTF-8 or cp1252.
- Re-decoding converting the raw bytes using the correct encoding to restore readable text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Notice garbled or unexpected characters in text data.
> - Identify the original encoding the text was actually written in.
> - Re-decode the text using the correct encoding.
> - Text displays every character correctly again.

### 4.2 Internal processing

You notice garbled characters identify the original encoding the text was actually written in re-decode it using that correct encoding and the text then displays every character correctly again.

![Noticing garbled or unexpected characters in text data identifying the original encoding the text was actually written in re-decoding the text using the correct encoding text displaying every character correctly again](../images/encoding-issues/1785921043582-308035000.png)

*This flow is exactly the practical process behind fixing text corrupted by an encoding mismatch.*

### 4.3 Data flow

Examples of encoding problems include accented letters turning into strange symbols currency symbols displaying incorrectly and quote marks turning into odd character sequences.

![Examples of encoding problems including accented letters turning into strange symbols currency symbols displaying incorrectly and quote marks turning into odd character sequences](../images/encoding-issues/1785921045223-400400622.png)

*Recognizing these examples together is exactly what a developer needs to spot an encoding issue when it appears.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset with text imported from a system using a different encoding has its original encoding identified and the text re-decoded correctly. Every special character is restored to its intended form so text displays and compares correctly across the whole dataset.

![A dataset with text imported from a system using a different encoding original encoding identified and text re-decoded correctly every special character restored to its intended form text displaying and comparing correctly across the whole dataset](../images/encoding-issues/1785921046715-783074364.png)

*This end-to-end view is exactly how fixing encoding issues fits into a real dataset with text imported from a differently encoded system.*

### 5.2 Component interaction

- The next lesson covers handling null and NaN values the technical side of missing data.
- This builds directly on string cleaning covered earlier in this module.
- It also connects to fixing inconsistent data covered earlier in this module since a corrupted character can look like just another formatting inconsistency without proper diagnosis.

### 5.3 Scalability considerations

Specifying the correct encoding explicitly when reading a file scales cleanly avoiding the need to fix corrupted text after the fact on a large dataset.

### 5.4 Where it fits in production

Production data pipelines standardize on one encoding typically UTF-8 and explicitly specify it whenever reading data from an external source.

---

## 6. Examples

### 6.1 Beginner example

Re-decoding a small text file that was accidentally read with the wrong encoding restoring its accented letters.

Here the same text is turned into bytes and decoded two ways. Each Devanagari character needs three bytes. Decoding with a wrong single byte encoding like cp1252 or latin-1 usually raises no error because almost every byte maps to some character. That is why a wrong guess silently gives mojibake. Decoding with the right encoding gives back the text. Going the other way is louder: bytes that are not valid UTF-8 raise UnicodeDecodeError.

```python
hindi = "नमस्ते"
print("Characters:", len(hindi), "Bytes:", len(hindi.encode("utf-8")))

raw = "Café ₹499".encode("utf-8")
print("Wrong decode:", raw.decode("cp1252"))
print("Right decode:", raw.decode("utf-8"))

try:
    "Café".encode("latin-1").decode("utf-8")
except UnicodeDecodeError as err:
    print("Error:", err)
```

```text
Characters: 6 Bytes: 18
Wrong decode: CafÃ© â‚¹499
Right decode: Café ₹499
Error: 'utf-8' codec can't decode byte 0xe9 in position 3: unexpected end of data
```

### 6.2 Intermediate example

Detecting and fixing an encoding mismatch across an entire imported CSV file of international customer names.

Two common real cases. Text copied from Word or Excel on Windows often has curly quotes. When their UTF-8 bytes are read as cp1252 you get sequences like â€™. The latin-1 trick from the main code cannot reverse this because € is not a latin-1 character so the fix must use cp1252. The second case is a CSV saved by Excel as CSV UTF-8. It starts with an invisible byte order mark. Python's plain utf-8 codec keeps that mark stuck to the first column name while utf-8-sig removes it. pandas read_csv already drops a UTF-8 byte order mark for you but the csv module and open() do not.

```python
import csv
import io

garbled = "It’s ready".encode("utf-8").decode("cp1252")
print("Garbled:", garbled)
try:
    print(garbled.encode("latin-1").decode("utf-8"))
except UnicodeEncodeError:
    print("latin-1 cannot encode this text")
print("Fixed with cp1252:", garbled.encode("cp1252").decode("utf-8"))

csv_bytes = "name,city\nAsha,Pune\n".encode("utf-8-sig")
for enc in ["utf-8", "utf-8-sig"]:
    reader = csv.reader(io.TextIOWrapper(io.BytesIO(csv_bytes), encoding=enc))
    print(enc, [repr(c) for c in next(reader)])
```

```text
Garbled: Itâ€™s ready
latin-1 cannot encode this text
Fixed with cp1252: It’s ready
utf-8 ["'\\ufeffname'", "'city'"]
utf-8-sig ["'name'", "'city'"]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A global company standardizes every data import to explicitly specify UTF-8 encoding preventing customer names with accented or non-Latin characters from ever appearing garbled in its systems.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of fixing a common encoding mismatch.

```python
# A simplified illustration of fixing an encoding issue

def fix_encoding(text, wrong_encoding="latin-1", correct_encoding="utf-8"):
    try:
        raw_bytes = text.encode(wrong_encoding)
        return raw_bytes.decode(correct_encoding)
    except (UnicodeDecodeError, UnicodeEncodeError):
        return text

if __name__ == "__main__":
    garbled_text = "CafÃ©"
    fixed_text = fix_encoding(garbled_text)
    print(f"Garbled: {garbled_text}")
    print(f"Fixed: {fixed_text}")
```

```text
Garbled: CafÃ©
Fixed: Café
```

### 7.2 Code explanation

- fix_encoding re-encodes the garbled text with the encoding it was wrongly decoded with. That gets back the original bytes. Decoding those bytes as UTF-8 reverses the mistake.
- If the text was not garbled in this way the encode or decode raises an error and the function returns the text unchanged.
- latin-1 only works when the wrong decode was latin-1. Text garbled through cp1252 with characters like € needs wrong_encoding="cp1252" as shown in the intermediate example.
- Running this file prints CafÃ© and then Café as shown in the output.

### 7.3 Best coding practices

- Explicitly pass encoding="utf-8" to open() and read_csv when reading a file. On Windows older Python versions use the system code page like cp1252 by default.
- Standardize on UTF-8 for storage and processing since it can represent every Unicode character.
- Use encoding="utf-8-sig" with open() or the csv module for CSV files saved by Excel so the byte order mark does not end up in the first column name.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's built-in str.encode and bytes.decode giving direct control over character encoding. The errors argument chooses what happens to bad bytes such as "replace" or "strict".
- charset-normalizer and chardet for guessing an unknown source encoding. The requests library uses charset-normalizer for this.
- ftfy which detects and repairs common mojibake like â€™ automatically.

### 8.2 Frameworks

Data pipeline frameworks commonly enforce UTF-8 as a standard encoding across every stage of processing.

### 8.3 Tools

Text editors with encoding detection can help identify what encoding a raw data file was actually written in.

### 8.4 When to use each

Specify the correct encoding explicitly whenever the source is known and use encoding detection tools when the original encoding is genuinely unknown.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fixing encoding issues restores text to its correct readable intended form.
- It prevents garbled characters from silently breaking comparisons or display.

### 9.2 Drawbacks

- Guessing an unknown original encoding can occasionally produce an incorrect fix.
- Some encoding corruption is genuinely unrecoverable if the original bytes were lost.

### 9.3 Trade-offs

Fixing encoding issues trades some risk of an incorrect guess when the original encoding is unknown for genuinely restored readable text in most real cases.

### 9.4 Common mistakes

- Not specifying an encoding explicitly when reading a file letting a system default silently cause corruption.
- Assuming garbled text is unfixable noise rather than recognizing it as a specific fixable encoding mismatch.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice standardizes on UTF-8 throughout a data pipeline and specifies encoding explicitly whenever reading external data.

### 10.2 Optimization techniques

Fix encoding at the earliest point in a pipeline right when data is first read rather than trying to repair it after further processing.

### 10.3 Performance recommendations

Decode once at the edge of the pipeline while reading the file and keep str values in memory after that. Avoid encode and decode round trips inside loops. Run encoding detection on a sample of the file such as the first few hundred KB instead of the whole file since detectors are slow on large inputs.

---

## 11. Real Company Usage

### 11.1 UTF-8 on the web

W3Techs surveys show UTF-8 is used by the vast majority of websites. HTML5 recommends it and JSON text exchanged between systems is required to be UTF-8 by RFC 8259.

### 11.2 Excel CSV UTF-8

Microsoft Excel offers a CSV UTF-8 save option that writes a byte order mark at the start of the file. Excel uses that mark to detect UTF-8 when it opens the file again. That is why utf-8-sig matters when reading such files with open() or the csv module in Python.

### 11.3 Python and the default encoding

Python 3 strings are Unicode but open() without an encoding argument uses a platform dependent default. PEP 686 makes UTF-8 mode the default in newer Python versions. Passing encoding explicitly works the same on every version.

### 11.4 Legacy Hindi fonts

Older Hindi documents and government files were often typed in fonts like Kruti Dev. They store Latin letters that only look like Devanagari in that font. Such text is not real Unicode Hindi and needs a font specific converter rather than an encoding fix.

### 11.5 ftfy

ftfy is an open source Python library created by Robyn Speer. It was built to repair mojibake in large web text collections and is still used in NLP data cleaning.

### 11.6 MySQL utf8mb4

In MySQL the old utf8 character set stores at most three bytes per character so it cannot hold emoji. Applications must use utf8mb4 to store all of Unicode. This is a common source of failed inserts and question marks in data.

### 11.7 Production architecture

A typical production architecture standardizes on UTF-8 throughout specifying encoding explicitly at every point data is read or written.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that detects and fixes a sample piece of garbled mis-encoded text.

### 12.2 Step-by-step implementation

1. Create a sample string deliberately garbled by an encoding mismatch.
2. Write a function attempting to re-encode and decode it using the correct encoding.
3. Verify the fixed text matches the originally intended characters.
4. Discuss how you would specify encoding explicitly when reading a real file.

### 12.3 Production-ready approach

A production-ready approach standardizes on UTF-8 specifies encoding explicitly at every data read and tests against real known-problematic sources.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is customer names or other text displaying as strange symbol sequences because a file was read with the wrong default encoding.

### 13.2 Debugging techniques

When text looks garbled check what encoding was assumed when reading the source file and try the correct one explicitly.

### 13.3 Monitoring

Monitor for a pattern of garbled characters appearing in new data that can reveal an upstream encoding mismatch.

### 13.4 Logging

Log the encoding used when reading each data source supporting debugging when garbled text is later discovered.

### 13.5 Security

Check text for dangerous content only after it has been decoded. If one part of a system decodes bytes differently from another a filter can be bypassed. Reject invalid UTF-8 with errors="strict" instead of silently replacing bytes in security sensitive inputs.

### 13.6 Cost optimization

Fixing encoding correctly at the source avoids the repeated cost of manually correcting garbled text downstream every time it's noticed.

---

## 14. Summary

### 14.1 Key takeaways

- Fixing encoding issues restores text corrupted by being read with the wrong character encoding.
- Identifying the original encoding and re-decoding correctly resolves the corruption.
- Standardizing on UTF-8 throughout a pipeline prevents most encoding issues from occurring in the first place.

### 14.2 Important points to remember

- Specify encoding explicitly when reading external data.
- Standardize on UTF-8 across the whole pipeline.
- The next lesson covers handling null and NaN values the technical side of missing data.

### 14.3 Quick revision

Fixing encoding issues restores text corrupted by a character encoding mismatch identifying the original encoding and re-decoding correctly. The next lesson covers handling null and NaN values the technical side of missing data.

