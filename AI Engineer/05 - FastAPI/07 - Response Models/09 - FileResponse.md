# FileResponse

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/fileresponse

Some endpoints need to send back an actual file such as a PDF report an image or a CSV export. JSON or HTML will not do. FileResponse sends a file from disk to the client in chunks so the whole file never has to sit in memory.

It also fills in the headers for you. Content-Type comes from the file extension. Content-Length comes from the file size. And when you pass filename it adds a Content-Disposition header that makes the browser download the file instead of opening it inline.

![A file on disk sent through FileResponse the client downloading it](../images/fileresponse/1786054452387-893595059.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a reporting feature generated PDF reports on the server and needed an endpoint letting users download them directly. Reading the whole file into memory and returning it as raw bytes worked for small files but struggled with larger reports. Switching to FileResponse let the file stream directly from disk handling large reports efficiently without loading the entire thing into memory first.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sending files efficiently with correct headers for downloading needs more careful handling than reading a file into memory and returning it as a regular response.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FileResponse streams a file efficiently from disk setting the correct content type and download headers automatically.

---

## 2. Core Concepts

### 2.1 Streaming instead of loading fully

FileResponse reads the file in chunks of 64 KB and sends each chunk as it is read. A 500 MB report therefore uses about the same server memory as a 5 KB one. Compare that with open(path).read() which loads every byte into memory before the response even starts.

### 2.2 Content-Disposition for downloads

Passing filename adds a Content-Disposition header. By default it is attachment so the browser shows a download prompt with that name. Pass content_disposition_type="inline" when a PDF or image should open in the browser tab and still carry a sensible name if the user saves it.

### 2.3 Automatic content type detection

If you do not pass media_type FileResponse guesses it from the file name using Python mimetypes. A .pdf becomes application/pdf and a .csv becomes text/csv. Set media_type yourself when the file has no extension or when you want to be explicit.

### 2.4 The path must exist and stay inside your folder

FileResponse does not check whether the path is safe. If the path comes from user input a value like ../secret can walk out of your reports folder. This attack is called path traversal. Resolve the final path and confirm it is still inside the allowed folder before you return it.

| Parameter | Purpose |
|---|---|
| path | Location of the file on disk as a str or pathlib.Path |
| filename | Name shown to the user and placed in Content-Disposition |
| media_type | Overrides the type guessed from the extension |
| content_disposition_type | attachment by default or inline to open in the browser |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using FileResponse**
> 
> - Check that the user is allowed to see this file.
> - Build the path and confirm after resolving it that it is still inside the allowed folder.
> - Return 404 if the file does not exist.
> - Return FileResponse with the path a filename and the media type.
> - The client receives the file in chunks with a download prompt or an inline view.

![FileResponse setting Content-Disposition for downloading and Content-Type based on the file](../images/fileresponse/1786054455474-359299260.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Generated reports and previously uploaded documents are the two most common sources for a FileResponse endpoint. In both cases the endpoint sits between the user and the folder and decides which file the user may get.

![A generated report and an uploaded document both served through FileResponse](../images/fileresponse/1786054457178-956808006.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint serving one fixed PDF report for download. The sample file is written first so the code runs on its own. Notice the headers FileResponse sets without being asked.

```python
from pathlib import Path
from fastapi import FastAPI
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

report = Path("annual_report.pdf")
report.write_bytes(b"%PDF-1.4 sample report")

app = FastAPI()

@app.get("/annual-report")
def annual_report():
    return FileResponse(report, filename="annual_report.pdf")

client = TestClient(app)
response = client.get("/annual-report")
print(response.status_code)
print(response.headers["content-type"])
print(response.headers["content-disposition"])
print(response.headers["content-length"])

# 200
# application/pdf
# attachment; filename="annual_report.pdf"
# 22
```

### 5.2 A slightly bigger example

The client sends a document id and the server looks it up in an allow list. The client never sends a file path at all so path traversal is impossible here. The terms PDF opens inline and the price list downloads as an attachment.

```python
from pathlib import Path
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

docs_dir = Path("docs")
docs_dir.mkdir(exist_ok=True)
(docs_dir / "terms_v3.pdf").write_bytes(b"%PDF-1.4 terms")
(docs_dir / "price_list.csv").write_text("item,price\npen,10\n")

DOCUMENTS = {
    "terms": ("terms_v3.pdf", "inline"),
    "prices": ("price_list.csv", "attachment"),
}

app = FastAPI()

@app.get("/documents/{doc_id}")
def get_document(doc_id: str):
    if doc_id not in DOCUMENTS:
        raise HTTPException(status_code=404, detail="Document not found")
    file_name, disposition = DOCUMENTS[doc_id]
    return FileResponse(
        docs_dir / file_name,
        filename=file_name,
        content_disposition_type=disposition,
    )

client = TestClient(app)
for doc_id in ["terms", "prices", "passwords"]:
    response = client.get(f"/documents/{doc_id}")
    print(doc_id, response.status_code, response.headers.get("content-disposition"))

# terms 200 inline; filename="terms_v3.pdf"
# prices 200 attachment; filename="price_list.csv"
# passwords 404 None
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An invoicing system generated one PDF invoice per order. The download endpoint first checked that the order belonged to the logged in user. Only then did it build the path and return a FileResponse. If the check came after the file lookup a stranger could tell which invoice numbers existed just by watching 403 and 404 answers.

---

## 6. Code Implementation

A report download endpoint that takes the report name from a query parameter. It resolves the path and rejects anything that lands outside REPORTS_DIR before checking that the file exists.

```python
from pathlib import Path
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse

app = FastAPI()

REPORTS_DIR = Path("/app/reports").resolve()

@app.get("/reports/download")
def download_report(name: str):
    file_path = (REPORTS_DIR / f"{name}.pdf").resolve()
    if not file_path.is_relative_to(REPORTS_DIR):
        raise HTTPException(status_code=400, detail="Invalid report name")
    if not file_path.is_file():
        raise HTTPException(status_code=404, detail="Report not found")
    return FileResponse(file_path, filename=file_path.name, media_type="application/pdf")
```

---

## 7. Libraries & Ecosystem

- Starlette provides the FileResponse class that FastAPI re-exports. It also handles Range requests so a client can ask for part of a file and get 206 Partial Content.
- fastapi.responses is the module you import FileResponse from.
- pathlib from the Python standard library resolves paths and checks that they stay inside a folder.
- aiofiles or anyio are not needed here because FileResponse already reads the file without blocking the event loop.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Streams files efficiently handling large files without loading them entirely into memory.
- Sets download-friendly headers automatically with a specified filename.
- Detects content type automatically in most cases reducing manual configuration.

### 8.2 Limitations

- FileResponse does no path safety checks. Serving a path built from user input without validation opens a path traversal hole.
- It needs a file that already exists on disk. Data generated on the fly fits StreamingResponse from the next topic.
- Every download keeps a connection and a file handle open for its whole duration. Many large downloads at once still use real bandwidth and server capacity.

### 8.3 Alternatives to consider

For large scale file serving put the files in object storage such as Amazon S3 and return a short lived pre signed URL. The browser then downloads directly from S3 and your API only does the permission check. For public static files FastAPI StaticFiles mounted on a folder is simpler than one route per file.

---

## 9. Best Practices

- Validate any file path built from user input. Resolve it and confirm it stays inside the allowed folder.
- Prefer an allow list of ids mapped to files over accepting file names from the client.
- Run the authorization check before looking up the file.
- Use pre signed object storage URLs for high volume downloads.

---

## 10. Real Company Usage

Reporting and billing screens commonly serve generated PDF invoices and statements through a download endpoint that checks ownership first.

Many teams keep FastAPI for the permission check and hand the actual bytes to S3 with a pre signed URL once files grow large. AWS documents this pattern for sharing private objects for a limited time.

Admin tools often export CSV or Excel files that are written to a temp folder and then sent with FileResponse.

---

## 11. Hands-on Project

This project builds a small reports folder in a temp directory along with a secret file outside it. It then checks a normal download a missing report a path traversal attempt and a Range request.

```python
import tempfile
from pathlib import Path
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

base = Path(tempfile.mkdtemp())
REPORTS_DIR = (base / "reports").resolve()
REPORTS_DIR.mkdir()
(REPORTS_DIR / "sales-2026-q3.pdf").write_bytes(b"%PDF-1.4 " + b"x" * 991)
(base / "secret.pdf").write_bytes(b"%PDF-1.4 do not share")

app = FastAPI()

@app.get("/reports/download")
def download_report(name: str):
    file_path = (REPORTS_DIR / f"{name}.pdf").resolve()
    if not file_path.is_relative_to(REPORTS_DIR):
        raise HTTPException(status_code=400, detail="Invalid report name")
    if not file_path.is_file():
        raise HTTPException(status_code=404, detail="Report not found")
    return FileResponse(file_path, filename=file_path.name, media_type="application/pdf")

client = TestClient(app)

ok = client.get("/reports/download", params={"name": "sales-2026-q3"})
print(ok.status_code, ok.headers["content-disposition"], len(ok.content))

missing = client.get("/reports/download", params={"name": "sales-2025-q1"})
print(missing.status_code, missing.json())

attack = client.get("/reports/download", params={"name": "../secret"})
print(attack.status_code, attack.json())

part = client.get("/reports/download", params={"name": "sales-2026-q3"}, headers={"Range": "bytes=0-99"})
print(part.status_code, part.headers["content-range"], len(part.content))

# 200 attachment; filename="sales-2026-q3.pdf" 1000
# 404 {'detail': 'Report not found'}
# 400 {'detail': 'Invalid report name'}
# 206 bytes 0-99/1000 100
```

Read the four lines of output one by one. The traversal attempt never reaches the secret file because the resolved path is outside REPORTS_DIR. The last request asks only for the first 100 bytes and gets 206 Partial Content. Video players and download managers that resume a broken download use exactly this.

---

## 12. Production Tips & Debugging

- If a download exposes a file it should not check how the path was built and add the resolve and is_relative_to check.
- Run authorization before the file existence check so unauthorised users cannot learn which files exist.
- If browsers show the wrong file name or open the file instead of downloading it check the Content-Disposition header.
- If downloads get slow under load move the files to object storage and return pre signed URLs.

> **Common mistake**
> 
> Building a file path directly from unsanitised user input. This creates a path traversal hole where a crafted value like ../secret reaches files outside the intended folder.

---

## 13. Summary

FileResponse sends a file from disk in chunks and sets Content-Type Content-Length and Content-Disposition for you.

- Validate every path built from user input so it cannot leave the allowed folder.
- Check authorization first and prefer allow lists of ids over raw file names.
- The next topic covers StreamingResponse for data that is produced on the fly and never exists as a file.

