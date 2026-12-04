# Document and PDF Processing

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-document-and-pdf-processing

Businesses run on documents. Invoices and bank statements and forms and reports arrive as PDF files or as photos of paper. **Document processing** in an agent means turning those files into checked facts. Some PDFs carry a text layer that can be read directly. Others are scans that hold only pictures of pages and need text recognition. Tables often run across pages. Numbers can be read wrongly or typed wrongly by the sender. A careful agent reads every page and pulls fields into a fixed format. It then checks that the numbers agree before anything goes into the books.

![A PDF or scanned page is checked for a text layer. If it has one the text is read page by page. If not the page images go to OCR. Either way fields are pulled into a format and checked for totals and formats and pages](../images/aad-document-and-pdf-processing/overview.png)

*Read every page and check before you trust.*

This lesson covers text layers and scans and tables across pages. It also covers the checks that catch bad numbers. A Python example then builds three real invoice PDFs and processes each one.

---

## 1. Understanding Document Processing

These words describe how agents read documents.

- **Text layer:** Real characters stored inside a PDF that can be copied and read.
- **Scanned PDF:** A PDF that holds only pictures of its pages.
- **OCR:** Optical character recognition. It turns a picture of text into characters.
- **Field extraction:** Pulling named values such as invoice number and total into a fixed format.
- **Cross check:** Confirming that values agree with each other such as rows adding to the total.
- **Page reference:** The page each value came from so a person can check it quickly.

> 💡 **Think of It Like This**
> 
> Think of the accountant at a raisin trading firm in Vijayapura going through buyer invoices. He turns every page and does not stop at the first. When an invoice is a faded carbon copy he holds it to the light and reads it slowly.
> 
> He copies each line into his ledger columns. Before he signs he adds the lines himself and checks the buyer's tax number. He writes the page number next to anything odd.
> 
> **Turning every page is reading all pages and the carbon copy is a scan that needs OCR. The ledger columns are field extraction. Adding the lines is the cross check.**

---

## 2. A Real Story: The Second Page Nobody Read

Vijayapura in northern Karnataka is known for the Gol Gumbaz. Its farms around Tikota grow grapes that are dried into raisins and sold across India.

### 2.1 The Setup

A raisin trading firm in Vijayapura received hundreds of buyer invoices each month as PDF files. Owner Mallappa Biradar wanted them entered into the books without a clerk typing each one. Developer Shilpa Patted asked a model to read each invoice and return the total.

### 2.2 What Went Wrong

The code passed just page one of each PDF to the model. Rows and totals on page two were never seen. Some buyers sent scanned invoices that held only pictures. The code passed an empty string and the model made up a plausible total.

Nothing checked whether the rows added up to the stated total. One buyer's invoice even had a row that did not multiply out. Over the season the ledgers drifted by Rs 6.8 lakh before an audit found it.

![Only page one was read. Scans were passed as empty text. Totals never added up. The ledgers were off by Rs 6.8 lakh](../images/aad-document-and-pdf-processing/first-page.png)

*Missing pages and empty scans looked like normal input.*

### 2.3 Reading Documents Properly

Shilpa rebuilt the invoice step.

> 💡 **Step by Step**
> 
> - Every page of every PDF was read in order.
> - Scanned pages went to OCR instead of the model getting empty text.
> - Fields went into a fixed format with a page number for each one.
> - Each row was checked as quantity times rate.
> - The rows had to add up to the stated total.
> - The buyer's GSTIN had to match the official pattern.
> - Any failed check sent the invoice to a person with the reasons.

---

## 3. Text Layers and Scans

The first question for any page is whether it holds real text.

| Kind | How to Tell | How to Read |
|---|---|---|
| Born digital PDF | Text can be selected and copied | Read the text layer directly |
| Scanned PDF | Pages are images and no text comes out | Run OCR or a vision model on each page |
| Mixed PDF | Some pages have text and some do not | Decide page by page |
| Photo of paper | An image file such as JPEG | Straighten and then run OCR |
| Locked PDF | Opening needs a password | Ask the sender and never guess |

> **Golden Rule**
> 
> Never pass empty text to a model as if it were a document. Check for a text layer on every page and send scans to OCR.

Many current model APIs from OpenAI and Anthropic and Google also accept a PDF file directly. They read the text layer and also look at an image of each page so scans and charts are covered. That is handy for a few documents. For hundreds of invoices a month your own page loop is still worth it. It gives you page numbers and cheap checks and control over cost because every page sent as an image costs tokens.

---

## 4. Tables and Long Documents

Most mistakes happen where documents get long or tabular.

- **Tables across pages:** Join rows from every page before adding them up.
- **Repeated headers:** Remove the header row that appears again on each page.
- **Long reports:** Find the pages that matter first and send only those to the model.
- **Keep page numbers:** Store the page with each value for review and citations.
- **Layout matters:** Columns and boxes can scramble reading order so keep positions when you can.

---

## 5. Checks That Catch Bad Numbers

Documents can be wrong even when they are read perfectly.

![Each row must equal quantity times rate. The rows must add up to the total. The tax number must have the right shape. Every page must have been read](../images/aad-document-and-pdf-processing/checks.png)

*Simple arithmetic catches most problems.*

- **Row arithmetic:** Quantity times rate must equal the amount.
- **Totals:** Rows plus tax must equal the stated total.
- **Formats:** GSTIN and dates and account numbers must match their patterns. The last character of a GSTIN is a check character so a full check also recomputes it.
- **Duplicates:** The same invoice number from the same buyer should appear once.
- **Send to a person:** Failed checks go for review with the reasons and pages.

---

## 6. Process Invoice PDFs in Python

This example writes three real PDF files by hand. The first invoice has its table split across two pages. Next comes one with a row that does not multiply out. The third holds only an image like a scan. A small reader pulls text from each page and then pulls fields into a fixed format. It checks the rows and totals and GSTIN and sends the scan to OCR.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real projects use a PDF library such as pypdf or pdfplumber and an OCR engine such as Tesseract. The steps stay the same. The sample invoices show only the taxable value so the total check here has no tax line.

```python
import re
import tempfile
from pathlib import Path

GSTIN = re.compile(r"\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]")
ROW = re.compile(r"(.+?) (\d+) kg x (\d+) = (\d+)")


def write_pdf(path, pages):
    objects = ["<< /Type /Catalog /Pages 2 0 R >>", None, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"]
    kids = []
    for lines in pages:
        if lines is None:
            stream = "q 500 0 0 700 50 50 cm /Im1 Do Q"
        else:
            stream = "BT /F1 11 Tf 60 760 Td 14 TL " + " ".join(f"({line}) Tj T*" for line in lines) + " ET"
        objects.append(f"<< /Length {len(stream)} >>\nstream\n{stream}\nendstream")
        content = len(objects)
        objects.append(f"<< /Type /Page /Parent 2 0 R /Contents {content} 0 R /Resources << /Font << /F1 3 0 R >> >> >>")
        kids.append(f"{len(objects)} 0 R")
    objects[1] = f"<< /Type /Pages /Kids [{' '.join(kids)}] /Count {len(kids)} >>"
    out, offsets = "%PDF-1.4\n", []
    for number, body in enumerate(objects, 1):
        offsets.append(len(out))
        out += f"{number} 0 obj\n{body}\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n" + "".join(f"{o:010d} 00000 n \n" for o in offsets)
    out += f"trailer << /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n"
    path.write_text(out)


def page_texts(path):
    data = path.read_text()
    streams = re.findall(r"stream\n(.*?)\nendstream", data, re.S)
    return [re.findall(r"\((.*?)\) Tj", s) for s in streams]


def fields(pages):
    lines = [(n, line) for n, page in enumerate(pages, 1) for line in page]
    found = {"rows": [], "pages": set()}
    for n, line in lines:
        if line.startswith("Invoice No"):
            found["invoice"] = line.split()[-1]
        elif m := GSTIN.search(line):
            found["gstin"] = m.group(0)
        elif line.startswith("Total"):
            found["total"] = int(line.split()[-1])
            found["total_page"] = n
        elif m := ROW.fullmatch(line):
            item, kg, rate, amount = m.groups()
            found["rows"].append((item, int(kg), int(rate), int(amount)))
            found["pages"].add(n)
    return found


def problems(f):
    out = []
    if "gstin" not in f:
        out.append("no valid GSTIN")
    for item, kg, rate, amount in f["rows"]:
        if kg * rate != amount:
            out.append(f"{item} row says {amount} but {kg} x {rate} is {kg * rate}")
    if sum(r[3] for r in f["rows"]) != f.get("total"):
        out.append(f"rows add to {sum(r[3] for r in f['rows'])} but total says {f.get('total')}")
    return out


def main():
    invoices = {
        "inv_2291.pdf": [["Invoice No INV-2291", "Buyer GSTIN 29ABCDE1234F1Z5", "Thompson seedless 40 kg x 180 = 7200",
                          "Manik chaman 30 kg x 160 = 4800"],
                         ["Sonaka 20 kg x 170 = 3400", "Total 15400"]],
        "inv_2292.pdf": [["Invoice No INV-2292", "Buyer GSTIN 29PQRSX5678K1Z2", "Thompson seedless 50 kg x 180 = 9000",
                          "Sonaka 30 kg x 170 = 5400", "Total 15400"]],
        "inv_2293.pdf": [None],
    }
    with tempfile.TemporaryDirectory() as tmp:
        for name, pages in invoices.items():
            path = Path(tmp) / name
            write_pdf(path, pages)
            texts = page_texts(path)
            print(f"{name}  {len(texts)} page(s)  {path.stat().st_size} bytes")
            if not any(texts):
                print("  no text layer so this is a scan -> send the page images to OCR")
                continue
            f = fields(texts)
            print(f"  invoice {f['invoice']}  gstin {f.get('gstin')}  rows {len(f['rows'])} from pages {sorted(f['pages'])}"
                  f"  total {f['total']} on page {f['total_page']}")
            issues = problems(f)
            print("  checks passed" if not issues else "  needs review: " + "; ".join(issues))


main()
```

### 6.2 What You Will See

Save the file as invoice_pdfs.py and run `python invoice_pdfs.py`.

```text
inv_2291.pdf  2 page(s)  984 bytes
  invoice INV-2291  gstin 29ABCDE1234F1Z5  rows 3 from pages [1, 2]  total 15400 on page 2
  checks passed
inv_2292.pdf  1 page(s)  715 bytes
  invoice INV-2292  gstin 29PQRSX5678K1Z2  rows 2 from pages [1]  total 15400 on page 1
  needs review: Sonaka row says 5400 but 30 x 170 is 5100; rows add to 14400 but total says 15400
inv_2293.pdf  1 page(s)  552 bytes
  no text layer so this is a scan -> send the page images to OCR
```

### 6.3 How the Code Works

1. **write_pdf.** Writes a valid PDF with pages and text streams and a cross reference table. A page of None draws only an image.
2. **page_texts.** Reads each page stream and collects the text shown on it.
3. **fields.** Finds the invoice number and GSTIN and rows and total and records the pages they came from.
4. **problems.** Checks each row and the sum of rows and the GSTIN.
5. **main.** Sends pages with no text to OCR and prints the checks for the rest.

Look at the first invoice. Its rows came from pages 1 and 2 and added up to the total on page 2. The second invoice was flagged because 30 times 170 is 5100 and not 5400. That made the rows 1000 short of the total. The third had no text layer and was sent to OCR instead of to the model.

### 6.4 Try These Changes Yourself

1. Change the GSTIN of the first invoice to a short one and see the check fail.
2. Read just page one of the first invoice and see the total check fail.
3. Add the same invoice twice and write a duplicate check.

---

## 7. Common Mistakes

These mistakes put wrong numbers into the books.

### 7.1 Mistakes Teams Make

- Reading only the first page.
- Passing scans to a model as empty text.
- Asking only for the total and not the rows.
- Skipping row and total arithmetic.
- Losing the page each value came from.
- Posting failed invoices without review.

> **Golden Rule**
> 
> Add the rows yourself and compare with the stated total. A model reading a document is not the same as the document being right.

---

## 8. Interview Questions

These questions check whether you can process documents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a text layer? | Real characters stored inside a PDF. |
| How do you handle a scanned PDF? | Run OCR or a vision model on each page image. |
| Why keep page numbers? | So people can check values and the agent can cite them. |
| How do you handle tables across pages? | Join rows from every page before adding them. |
| Which checks catch bad invoices? | Row arithmetic and totals and formats and duplicates. |
| What happens when a check fails? | The document goes to a person with the reasons. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read every page and check each for a text layer.
- Send scans to OCR.
- Pull fields into a fixed format with pages.
- Check rows and totals and formats.
- Send failures to a person.

### 9.2 What Comes Next

Video is a stream of images over time. The next lesson **Video and Frame Analysis** covers reading it without watching every frame.

