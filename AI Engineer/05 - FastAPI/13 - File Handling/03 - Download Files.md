# Download Files

*AI Engineer › FastAPI › File Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/download-files

The FileResponse topic in the Response Models module covered the class itself. This topic goes deeper into building a well designed download endpoint including the inline versus attachment choice permission checks and generating a file fresh on demand.

Whether a file already exists on disk or gets built right when requested the goal is the same the client should receive it correctly and efficiently.

![A stored file served through a download endpoint the client receiving it correctly](../images/download-files/1786056287238-73821199.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a PDF invoice download returned FileResponse(path) with no filename. Without a filename Starlette sends no Content-Disposition header so the browser opened the PDF in a tab and users who clicked Save got a file named after the URL. Passing filename=f"invoice-{invoice_id}.pdf" made FileResponse send Content-Disposition attachment with a proper name and browsers showed a save prompt.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Whether a file should display directly in the browser or prompt a download depends on the file. Getting it wrong creates a confusing experience. Serving the wrong user a file or crashing on a missing file is worse.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding inline versus attachment and generating files on demand when needed lets you build a download experience matching user expectations.

---

## 2. Core Concepts

### 2.1 Content-Disposition inline versus attachment

The Content-Disposition response header tells the browser what to do. inline lets a browser display the file directly like an image or PDF preview. attachment prompts a save dialog. Both can carry a filename such as attachment; filename="invoice-1001.pdf" which becomes the suggested name.

### 2.2 Serving an existing file

FileResponse from the earlier Response Models module fits a file that already exists on disk. When you pass filename= it sets Content-Disposition to attachment by default. Pass content_disposition_type="inline" to let the browser display it instead. It also guesses the media type from the extension and supports Range requests. If the path does not exist the request fails with a 500 error so check first and return 404.

### 2.3 Generating a file on demand

Some files like a report or export need building fresh at request time from live data. Build the content in memory for example with the csv module and io.StringIO and return it with Response.

### 2.4 Choosing the right approach

A static unchanging file fits FileResponse directly. Content that varies per request is generated first and returned as a Response or for large data as a StreamingResponse which the next topic covers. Either way set media_type and Content-Disposition yourself because only FileResponse fills them in for you.

| Disposition | Browser Behavior |
|---|---|
| inline | Displays the file directly if it can |
| attachment | Prompts a save dialog |
| No header | Treated like inline and the saved name comes from the URL |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a download endpoint**
> 
> - Check that the user is allowed to download this file.
> - Decide whether the file already exists or needs generating fresh.
> - Decide whether it should display inline or prompt a download.
> - Return FileResponse with a filename for existing files or a Response with your own Content-Disposition for generated content.

![inline letting the browser display a file directly attachment prompting a save dialog instead](../images/download-files/1786056289714-66979702.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Content generated per request like a report is built fresh and sent back immediately rather than read from a pre existing file.

![A request arriving a file generated fresh streamed back immediately](../images/download-files/1786056291534-238590866.png)

---

## 5. Examples

### 5.1 A simple example

A static PDF served with a filename so FileResponse sets attachment and the right content type on its own. The sample file is written to a temp folder first so the code runs as it is. TestClient calls the app inside the same Python process and the Testing module covers it in depth.

```python
import tempfile
from pathlib import Path
from fastapi import FastAPI
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

brochure = Path(tempfile.mkdtemp()) / "brochure.pdf"
brochure.write_bytes(b"%PDF-1.4 course brochure")

app = FastAPI()

@app.get("/brochure")
def download_brochure():
    return FileResponse(brochure, filename="course-brochure.pdf")

client = TestClient(app)
r = client.get("/brochure")
print(r.status_code, r.headers["content-type"])
print(r.headers["content-disposition"])

# 200 application/pdf
# attachment; filename="course-brochure.pdf"
```

### 5.2 A slightly bigger example

A CSV export generated fresh from data with the csv module and returned directly with no file written to disk. Because this is a plain Response the code sets media_type and Content-Disposition itself.

```python
import csv
import io
from fastapi import FastAPI
from fastapi.responses import Response
from fastapi.testclient import TestClient

app = FastAPI()

ORDERS = [
    {"id": 1, "customer": "Priya", "total": 499},
    {"id": 2, "customer": "Arjun", "total": 999},
]

@app.get("/reports/orders.csv")
def export_orders():
    buffer = io.StringIO()
    writer = csv.DictWriter(buffer, fieldnames=["id", "customer", "total"])
    writer.writeheader()
    writer.writerows(ORDERS)
    return Response(
        content=buffer.getvalue(),
        media_type="text/csv",
        headers={"Content-Disposition": 'attachment; filename="orders.csv"'},
    )

client = TestClient(app)
r = client.get("/reports/orders.csv")
print(r.headers["content-type"])
print(r.headers["content-disposition"])
print(r.text.splitlines())

# text/csv; charset=utf-8
# attachment; filename="orders.csv"
# ['id,customer,total', '1,Priya,499', '2,Arjun,999']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Bank and payment apps usually offer statements as both a PDF and a CSV built for the date range the user picks. Because the data is different for each user and each range the server generates the file on request instead of keeping copies on disk. A UTF-8 byte order mark at the start of the CSV helps Excel show symbols such as ₹ correctly.

---

## 6. Code Implementation

An invoice endpoint that returns 404 for a missing file instead of a 500 crash. A preview query parameter switches the same file between attachment and inline.

```python
import tempfile
from pathlib import Path
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

INVOICE_DIR = Path(tempfile.mkdtemp())
(INVOICE_DIR / "1001.pdf").write_bytes(b"%PDF-1.4 invoice 1001")

app = FastAPI()

@app.get("/invoices/{invoice_id}")
def get_invoice(invoice_id: int, preview: bool = False):
    path = INVOICE_DIR / f"{invoice_id}.pdf"
    if not path.is_file():
        raise HTTPException(status_code=404, detail="Invoice not found")
    return FileResponse(
        path,
        filename=f"invoice-{invoice_id}.pdf",
        media_type="application/pdf",
        content_disposition_type="inline" if preview else "attachment",
    )

client = TestClient(app)
print(client.get("/invoices/1001").headers["content-disposition"])
print(client.get("/invoices/1001", params={"preview": True}).headers["content-disposition"])
missing = client.get("/invoices/9999")
print(missing.status_code, missing.json())

# attachment; filename="invoice-1001.pdf"
# inline; filename="invoice-1001.pdf"
# 404 {'detail': 'Invoice not found'}
```

---

## 7. Libraries & Ecosystem

- Starlette providing FileResponse for existing files and Response for on demand content.
- Python csv and io modules for building CSV exports in memory.
- Report generation libraries such as reportlab for PDFs or openpyxl for Excel files built at request time.
- RFC 6266 which defines Content-Disposition and its inline and attachment values. FileResponse also encodes non English filenames with filename* for you.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Choosing inline versus attachment deliberately matches the actual user expectation for each file type.
- Generating content on demand keeps downloads fresh and avoids stale cached data.
- FileResponse handles static file streaming Range requests and headers with no extra work.

### 8.2 Limitations

- Generating content on every request adds real computation cost compared to serving a static pre built file.
- inline display depends on the browser supporting that file type which is not guaranteed for every format.
- Building a large export fully in memory uses a lot of RAM. Streaming it in pieces with StreamingResponse helps here.

### 8.3 Alternatives to consider

For content that changes only occasionally generating and caching the file periodically rather than on every request reduces repeated computation. For large private files a short lived pre signed object storage URL lets the browser download directly from storage after your API checks permission.

---

## 9. Best Practices

- Check that the user owns the file before looking it up and return 404 rather than 403 so ids are not revealed.
- Choose inline or attachment deliberately based on how users expect to use that file type.
- Cache expensive to generate files when the underlying data does not change on every request.
- Set a clear descriptive filename because users see it in their downloads folder.

---

## 10. Real Company Usage

Billing and payment apps commonly serve PDF invoices and statements as attachments with descriptive file names.

Reporting and analytics tools frequently generate CSV or Excel exports fresh per request to reflect live data.

Document preview features such as viewing an uploaded PDF in the browser use inline disposition so users can read it without saving it first.

---

## 11. Hands-on Project

This project builds a small billing download API. Invoices are stored files and each one belongs to a user. Statements are CSV files generated on every request. The X-User header stands in for the logged in user until the Authentication module.

```python
import csv
import io
import tempfile
from datetime import date
from pathlib import Path
from fastapi import FastAPI, Header, HTTPException
from fastapi.responses import FileResponse, Response
from fastapi.testclient import TestClient

INVOICE_DIR = Path(tempfile.mkdtemp())
INVOICES = {1001: "priya", 1002: "arjun"}
for invoice_id in INVOICES:
    (INVOICE_DIR / f"{invoice_id}.pdf").write_bytes(b"%PDF-1.4 invoice " + str(invoice_id).encode())

PAYMENTS = [
    {"date": "2026-11-02", "description": "Pro plan", "amount_inr": 199},
    {"date": "2026-11-15", "description": "Mock interview", "amount_inr": 49},
]

app = FastAPI()

@app.get("/invoices/{invoice_id}")
def download_invoice(invoice_id: int, x_user: str = Header(), preview: bool = False):
    if INVOICES.get(invoice_id) != x_user:
        raise HTTPException(status_code=404, detail="Invoice not found")
    return FileResponse(
        INVOICE_DIR / f"{invoice_id}.pdf",
        filename=f"invoice-{invoice_id}.pdf",
        content_disposition_type="inline" if preview else "attachment",
    )

@app.get("/statements/current")
def download_statement(x_user: str = Header()):
    buffer = io.StringIO()
    writer = csv.DictWriter(buffer, fieldnames=["date", "description", "amount_inr"])
    writer.writeheader()
    writer.writerows(PAYMENTS)
    filename = f"statement-{x_user}-{date(2026, 11, 30).isoformat()}.csv"
    return Response(
        content=buffer.getvalue().encode("utf-8-sig"),
        media_type="text/csv; charset=utf-8",
        headers={"Content-Disposition": f'attachment; filename="{filename}"'},
    )

client = TestClient(app)

own = client.get("/invoices/1001", headers={"X-User": "priya"})
print(own.status_code, own.headers["content-disposition"], own.content[:8])

peek = client.get("/invoices/1001", headers={"X-User": "priya"}, params={"preview": True})
print(peek.headers["content-disposition"])

other = client.get("/invoices/1002", headers={"X-User": "priya"})
print(other.status_code, other.json())

statement = client.get("/statements/current", headers={"X-User": "priya"})
print(statement.headers["content-disposition"])
print(statement.content[:3], statement.content.decode("utf-8-sig").splitlines())

# 200 attachment; filename="invoice-1001.pdf" b'%PDF-1.4'
# inline; filename="invoice-1001.pdf"
# 404 {'detail': 'Invoice not found'}
# attachment; filename="statement-priya-2026-11-30.csv"
# b'\xef\xbb\xbf' ['date,description,amount_inr', '2026-11-02,Pro plan,199', '2026-11-15,Mock interview,49']
```

Priya downloads her own invoice as an attachment and can also preview it inline. Asking for Arjun invoice returns 404 so she cannot even learn that it exists. The statement is built fresh with a date in the name. Its first three bytes are the UTF-8 byte order mark that helps Excel read the file correctly.

---

## 12. Production Tips & Debugging

- If a file displays inline when a download was intended check the Content-Disposition header in the browser network tab.
- If downloads fail with 500 check that the file exists before returning FileResponse.
- Headers can only hold plain ASCII. For a non English filename in a manual header use filename* with URL encoding or let FileResponse do it.
- Cache expensive on demand generated files where the underlying data does not change often.

> **Common mistake**
> 
> Returning FileResponse(path) without a filename for a document meant to be saved. No Content-Disposition header is sent so the browser opens it in a tab and the saved name comes from the URL instead of a clean download prompt.

---

## 13. Summary

Well designed download endpoints check permission first choose inline or attachment deliberately and handle both static files and content generated fresh per request.

- FileResponse fits static files and sets attachment by default when given a filename.
- On demand generation keeps downloads fresh at the cost of per request computation.
- The next topic covers Streaming Files for large files that need incremental delivery.

