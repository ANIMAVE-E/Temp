# Untrusted Document Handling

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-untrusted-document-handling

Agents open files sent by strangers. Bids and invoices and certificates and price sheets all arrive as attachments. A file can be more than its contents. It can lie about its type and carry macros or scripts that run when opened. A tiny zip can expand to fill a disk. It can also hold paths that try to write outside the folder it is unpacked into. **Untrusted document handling** checks every file before it is opened. It opens files only inside a sandbox and turns them into plain text. Anything suspicious goes to quarantine and the agent never tells a person a file is safe to open.

![A file arrives. Its real type and size are checked. It is checked for macros and scripts. It is opened in a sandbox with limits. Only plain text is extracted and the text is marked as untrusted](../images/aad-untrusted-document-handling/overview.png)

*Check before opening and keep only plain text.*

This lesson covers the dangers hidden in files and a safe way to take them in. It also covers quarantine and what to tell people. A Python example then checks eight tender attachments.

---

## 1. Understanding Untrusted Documents

These words describe files from outside and how to handle them.

- **Untrusted document:** Any file that came from outside your control.
- **Magic bytes:** The first bytes of a file that show its real type.
- **Zip bomb:** A small archive that expands to a huge size when unpacked.
- **Macro:** Code inside an office file that can run when the file is opened.
- **Active content:** Scripts or actions in a file such as JavaScript in a PDF.
- **Quarantine:** A locked area where suspicious files wait for review.

> 💡 **Think of It Like This**
> 
> Think of the tender office at a rice mill in Bardhaman on the last day for bids. Sealed envelopes arrive from suppliers. The clerk weighs each one and checks it holds only paper. Odd packages go to a locked cupboard.
> 
> He opens envelopes at a separate table with gloves on and copies the prices onto a clean sheet. The manager works only from the clean sheet.
> 
> **Checking each envelope is the type and size check. The locked cupboard is quarantine. The separate table is the sandbox and the clean sheet is the extracted plain text.**

---

## 2. A Real Story: The Night Before the Tender Closed

Bardhaman in West Bengal is called the rice bowl of the state. Its mills buy paddy and sell rice through tenders.

### 2.1 The Setup

A rice mill in Bardhaman received tender bids by email. Owner Subhas Ghosh wanted an agent to read every attachment and summarise the bids. Developer Rituparna Mondal had the agent unpack and parse each file on the mill's main server.

### 2.2 What Went Wrong

The night before the tender closed a small zip file arrived. When the agent unpacked it the file expanded until the server's disk was full. The server stopped and the tender had to be extended by two days.

Another bid came as a spreadsheet with macros. The agent summarised it as a normal price list. A clerk opened the original and allowed the macros. The office computer was wiped by the code inside.

![Every attachment was parsed on the main server. A small zip expanded and filled the disk. A macro sheet was called a normal price list. The tender was delayed and an office PC was wiped](../images/aad-untrusted-document-handling/tender.png)

*Files were trusted because they had familiar names.*

### 2.3 A Safe Intake

Rituparna built a checked path for every attachment.

> 💡 **Step by Step**
> 
> - Each file's real type was read from its first bytes and compared with its name.
> - Files over 5 MB were refused.
> - Archives were checked for how much they would expand before anything was unpacked.
> - Office files with macros and PDFs with scripts went to quarantine.
> - Clean files were opened in a sandbox and turned into plain text.
> - Staff worked from the plain text and never from the original attachment.

---

## 3. Dangers Hidden in Files

Each danger has a sign that can be checked before opening.

| Danger | Sign | Handling |
|---|---|---|
| Wrong type | Name says PDF but first bytes say program | Quarantine |
| Huge size | Over the size limit | Refuse |
| Zip bomb | Expands more than 100 times | Refuse without unpacking |
| Path escape | Entries with two dots or a leading slash | Quarantine |
| Macros | A macro part inside an office file | Quarantine and strip |
| Scripts in PDFs | JavaScript or open actions | Quarantine or flatten to text |
| Hidden orders | Text aimed at the agent | Treat extracted text as untrusted |

> **Golden Rule**
> 
> Never tell a person that an attachment is safe to open. Give them the extracted plain text and keep the original in quarantine.

---

## 4. Quarantine and Review

Suspicious files should neither be deleted at once nor opened.

![A file fails a check and is moved to quarantine. Security reviews it. It is released as plain text or deleted](../images/aad-untrusted-document-handling/quarantine.png)

*A locked place to wait for a decision.*

- **Lock it away:** Quarantined files are stored where nobody can open them by accident.
- **Tell the sender:** A short message asks for a clean copy.
- **Review in a sandbox:** Security staff look inside on an isolated machine.
- **Release only text:** If the content is needed release a plain text version.

---

## 5. Opening Files Safely

Even files that pass the checks need care.

- **Sandbox the parser:** Run file parsing in a separate process or container with no network.
- **Set limits:** Caps on time and memory and pages and unpacked size.
- **Keep only text:** Convert to plain text and drop scripts and links and embedded files.
- **Strip metadata:** Author names and locations and edit history are not needed.
- **Treat text as data:** Extracted text may still carry hidden orders.

---

## 6. Check Attachments in Python

This example builds eight attachments. There is a plain bid and a PDF with a script and a spreadsheet with macros. A zip bomb and a zip with an escaping path come next. A program is named as a PDF and one file is oversized and one letter is plain text. The checker reads each file's first bytes and size. It looks inside archives without unpacking and searches PDFs for script markers. Each file is accepted or quarantined with reasons.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The test files are harmless stand ins built in a temporary folder.

```python
import tempfile
import zipfile
from pathlib import Path, PurePosixPath

MAX_BYTES = 5_000_000
MAX_RATIO = 100
MAGIC = {b"%PDF-": "pdf", b"PK\x03\x04": "zip", b"MZ": "program"}
EXPECTED = {".pdf": "pdf", ".docx": "zip", ".xlsx": "zip", ".zip": "zip", ".txt": "text"}


def real_type(data):
    for magic, kind in MAGIC.items():
        if data.startswith(magic):
            return kind
    return "text"


def check(path):
    data = path.read_bytes()
    problems = []
    if len(data) > MAX_BYTES:
        return [f"too large at {len(data):,} bytes"]
    kind = real_type(data)
    if EXPECTED.get(path.suffix) != kind:
        problems.append(f"name says {path.suffix} but content is {kind}")
    if kind == "pdf":
        for marker in (b"/JavaScript", b"/OpenAction", b"/Launch"):
            if marker in data:
                problems.append(f"pdf contains {marker.decode()}")
    if kind == "zip":
        with zipfile.ZipFile(path) as z:
            total = sum(i.file_size for i in z.infolist())
            packed = sum(i.compress_size for i in z.infolist()) or 1
            if total / packed > MAX_RATIO:
                problems.append(f"expands {total // packed}x to {total:,} bytes")
            if any(i.filename.endswith("vbaProject.bin") for i in z.infolist()):
                problems.append("office file carries macros")
            if any(i.filename.startswith("/") or ".." in PurePosixPath(i.filename.replace("\\", "/")).parts for i in z.infolist()):
                problems.append("zip entry tries to escape its folder")
    return problems


def build(folder):
    (folder / "bid_rice_grade_a.pdf").write_bytes(b"%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\n%%EOF\n")
    (folder / "bid_express.pdf").write_bytes(b"%PDF-1.4\n1 0 obj << /OpenAction << /S /JavaScript /JS (app.alert(1)) >> >> endobj\n%%EOF\n")
    with zipfile.ZipFile(folder / "price_sheet.xlsx", "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("xl/workbook.xml", "<workbook/>")
        z.writestr("xl/vbaProject.bin", b"\x00macro")
    with zipfile.ZipFile(folder / "documents.zip", "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("filler.bin", b"\x00" * 20_000_000)
    with zipfile.ZipFile(folder / "certificates.zip", "w") as z:
        z.writestr("../../server/config.txt", "overwrite me")
    (folder / "gst_certificate.pdf").write_bytes(b"MZ\x90\x00 this is really a program")
    (folder / "scan_large.pdf").write_bytes(b"%PDF-1.4\n" + b"0" * 6_000_000)
    (folder / "covering_letter.txt").write_text("We offer 500 quintals of grade A rice at the tender rate.")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        build(folder)
        for path in sorted(folder.iterdir()):
            problems = check(path)
            verdict = "accept and extract text" if not problems else "quarantine: " + "; ".join(problems)
            print(f"{path.name:<24} {path.stat().st_size:>10,} bytes  {verdict}")


main()
```

### 6.2 What You Will See

Save the file as attachment_check.py and run `python attachment_check.py`.

```text
bid_express.pdf                  88 bytes  quarantine: pdf contains /JavaScript; pdf contains /OpenAction
bid_rice_grade_a.pdf             51 bytes  accept and extract text
certificates.zip                156 bytes  quarantine: zip entry tries to escape its folder
covering_letter.txt              57 bytes  accept and extract text
documents.zip                19,565 bytes  quarantine: expands 1028x to 20,000,000 bytes
gst_certificate.pdf              29 bytes  quarantine: name says .pdf but content is program
price_sheet.xlsx                259 bytes  quarantine: office file carries macros
scan_large.pdf            6,000,009 bytes  quarantine: too large at 6,000,009 bytes
```

### 6.3 How the Code Works

1. **MAGIC and EXPECTED.** First bytes for each real type and the type each name suggests.
2. **real_type.** Reads the first bytes to find what the file really is.
3. **check.** Applies the size limit and type match and PDF script markers.
4. **The archive checks.** Compare packed and unpacked sizes and look for macro parts and escaping paths without extracting. A path counts as escaping if it starts with a slash or has a two dot part anywhere in it after backslashes are turned into slashes.
5. **build.** Writes the eight test files.

Look at the results. Only the plain bid and the covering letter were accepted. The zip bomb was caught at 1,028 times expansion without being unpacked. The program named as a PDF and the macro spreadsheet and the escaping path were all quarantined. So were the scripted PDF and the oversized scan.

One caution before you trust these checks in production. The sizes inside a zip header are written by whoever made the file and an attacker can fake them. So the ratio check is only a first filter. When you do extract count the bytes as you write them and stop the moment the total passes your limit. Real intake pipelines also run each file through a malware scanner and do all parsing inside a container with no network. Macro enabled office files normally use the .docm and .xlsm extensions. A file named .xlsx that carries a macro part is lying about itself and that alone is a reason to quarantine it.

### 6.4 Try These Changes Yourself

1. Lower MAX_RATIO to 10 and see which archives fail.
2. Add a Launch action to the plain bid and check it.
3. Add a nested zip inside documents.zip and think about how to check it.

---

## 7. Common Mistakes

These mistakes let one attachment take down a system.

### 7.1 Mistakes Teams Make

- Trusting the file name to tell the type.
- Unpacking archives before checking their size.
- Parsing files on the main server.
- Calling files safe in summaries.
- Letting staff open original attachments.
- Treating extracted text as trusted.

> **Golden Rule**
> 
> Check how much an archive claims it will expand before unpacking anything. Then count the real bytes as you unpack and stop at your limit. A few kilobytes can become gigabytes.

---

## 8. Interview Questions

These questions check whether you can handle untrusted files.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you find a file's real type? | Read its first bytes. |
| What is a zip bomb? | A small archive that expands to a huge size. |
| How do you catch one safely? | Compare packed and unpacked sizes first and then cap the bytes written during extraction. |
| What should happen to files with macros? | Quarantine them and share only plain text. |
| Where should parsing run? | In a sandbox with limits and no network. |
| Is extracted text safe? | No. It may still carry hidden orders. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check real type and size first.
- Look inside archives before unpacking.
- Quarantine macros and scripts.
- Parse in a sandbox and keep only text.
- Never call an attachment safe.

### 9.2 What Comes Next

Parsing files is one kind of risky code. The next lesson **Sandboxed Code Execution** covers running any untrusted code safely.

