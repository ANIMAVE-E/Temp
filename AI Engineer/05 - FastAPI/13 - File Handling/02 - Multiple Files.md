# Multiple Files

*AI Engineer › FastAPI › File Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/multiple-files

The previous topic covered a single file upload. Some use cases need several files in one request such as a photo gallery or a batch of documents. Typing the parameter as a list of UploadFile handles exactly that.

Each file in the list is available individually with its own filename content_type and content processed however the endpoint needs.

![A list of UploadFile several files in one request each processed individually](../images/multiple-files/1786056229982-144487003.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a property listing feature wanted owners to upload all the photos of a flat at once instead of one request per photo. Typing the parameter as list[UploadFile] let the browser send every photo in one request. Their first version validated and saved each photo inside the same loop. When the fifth photo turned out to be a PDF the first four were already on disk and the listing was left half complete. Moving all validation before any saving fixed it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing a client to make a separate request per file when several belong together as one submission adds friction and extra code on both sides. It also makes it harder to accept or reject the whole set as one unit.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A list of UploadFile lets a client send multiple files in one request each still individually validated and processed.

---

## 2. Core Concepts

### 2.1 Typing the parameter as a list

files: list[UploadFile] = File(...) tells FastAPI to collect every file sent under the form field name files into one list. On the client each file is added with the same field name. In HTML that is an input with type file and the multiple attribute. If no file is sent at all FastAPI returns 422 because the field is required.

### 2.2 Iterating and validating each file

Each item in the list is an independent UploadFile with its own filename content_type size and file stream. Everything from the previous topic applies to each one including generated file names and signature checks.

### 2.3 Partial failure handling

Deciding whether one invalid file should fail the entire batch or just be skipped is a design choice worth making deliberately. Failing the whole batch is simpler and avoids half finished records. Skipping bad files needs a response that tells the client exactly which files were rejected and why.

### 2.4 Combining with other form fields

A multiple file upload can sit alongside regular form fields in the same request such as a caption or category. Those fields use Form() instead of a JSON body because the request is multipart. The Form Data module covers Form in detail.

| Need | Type |
|---|---|
| One file | UploadFile |
| Several files same request | list[UploadFile] |
| Files plus text fields | list[UploadFile] with Form() fields |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling multiple file uploads**
> 
> - Declare the parameter as list[UploadFile] with File as its default.
> - A client sends several files under the same field name.
> - Check the count then validate every file before saving any of them.
> - Save each file under a generated name and return a per file result.

![Each file in the list validated one by one one bad file potentially failing the whole batch](../images/multiple-files/1786056232247-602581949.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A photo gallery upload and a bulk document import are two common use cases for multiple file uploads.

![Multiple file uploads used for a photo gallery upload and a bulk document import](../images/multiple-files/1786056234053-946768796.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint accepting a list of images and saving each one under a random name. TestClient sends several files by passing a list of tuples that all use the field name files. It runs the app in the same Python process and the Testing module covers it in depth.

```python
import shutil
import tempfile
import uuid
from pathlib import Path
from fastapi import FastAPI, File, UploadFile
from fastapi.testclient import TestClient

UPLOAD_DIR = Path(tempfile.mkdtemp())
app = FastAPI()

@app.post("/photos")
def upload_photos(files: list[UploadFile] = File(...)):
    saved = []
    for file in files:
        target = UPLOAD_DIR / f"{uuid.uuid4().hex}{Path(file.filename or '').suffix.lower()}"
        with open(target, "wb") as out:
            shutil.copyfileobj(file.file, out)
        saved.append({"original": file.filename, "size": file.size})
    return {"count": len(saved), "files": saved}

client = TestClient(app)
r = client.post("/photos", files=[
    ("files", ("hall.jpg", b"\xff\xd8\xff" + b"1" * 300, "image/jpeg")),
    ("files", ("kitchen.jpg", b"\xff\xd8\xff" + b"2" * 500, "image/jpeg")),
])
print(r.json())
print(len(list(UPLOAD_DIR.iterdir())))

# {'count': 2, 'files': [{'original': 'hall.jpg', 'size': 303}, {'original': 'kitchen.jpg', 'size': 503}]}
# 2
```

### 5.2 A slightly bigger example

An endpoint validating every file content_type first and rejecting the entire batch with 415 if even one is not an image. The error lists exactly which file was rejected so the user can fix only that one.

```python
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.testclient import TestClient

app = FastAPI()
ALLOWED_TYPES = {"image/jpeg", "image/png"}

@app.post("/photos")
def upload_photos(files: list[UploadFile] = File(...)):
    bad = [f.filename for f in files if f.content_type not in ALLOWED_TYPES]
    if bad:
        raise HTTPException(status_code=415, detail={"rejected": bad, "allowed": sorted(ALLOWED_TYPES)})
    return {"accepted": [f.filename for f in files]}

client = TestClient(app)
ok = client.post("/photos", files=[("files", ("a.png", b"x", "image/png")), ("files", ("b.jpg", b"y", "image/jpeg"))])
print(ok.status_code, ok.json())
mixed = client.post("/photos", files=[("files", ("a.png", b"x", "image/png")), ("files", ("notes.txt", b"z", "text/plain"))])
print(mixed.status_code, mixed.json())

# 200 {'accepted': ['a.png', 'b.jpg']}
# 415 {'detail': {'rejected': ['notes.txt'], 'allowed': ['image/jpeg', 'image/png']}}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Property and marketplace listing forms usually let sellers pick many photos in one go. The upload endpoint caps the number of photos per request checks every photo and only then stores them and links them to the listing. If any photo fails the whole request is rejected with a clear list of the bad files so a listing never ends up with only some of its photos.

---

## 6. Code Implementation

An endpoint that takes a caption form field together with a list of photos. It caps the number of files and the total size before doing anything else. The last call sends no files and gets 422 from FastAPI.

```python
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.testclient import TestClient

app = FastAPI()
MAX_FILES = 5
MAX_TOTAL_BYTES = 5 * 1024 * 1024

@app.post("/listings/{listing_id}/photos")
def add_listing_photos(listing_id: int, caption: str = Form(...), files: list[UploadFile] = File(...)):
    if len(files) > MAX_FILES:
        raise HTTPException(status_code=400, detail=f"At most {MAX_FILES} photos per request")
    total = sum(f.size or 0 for f in files)
    if total > MAX_TOTAL_BYTES:
        raise HTTPException(status_code=413, detail="Photos together are larger than 5 MB")
    return {"listing": listing_id, "caption": caption, "photos": len(files), "total_bytes": total}

client = TestClient(app)
two = [("files", (f"room{i}.jpg", b"\xff\xd8\xff" + b"0" * 1000, "image/jpeg")) for i in range(2)]
print(client.post("/listings/7/photos", data={"caption": "2BHK in Indore"}, files=two).json())
six = [("files", (f"room{i}.jpg", b"\xff\xd8\xff", "image/jpeg")) for i in range(6)]
print(client.post("/listings/7/photos", data={"caption": "Too many"}, files=six).json())
none = client.post("/listings/7/photos", data={"caption": "No photos"})
print(none.status_code, none.json()["detail"][0]["loc"])

# {'listing': 7, 'caption': '2BHK in Indore', 'photos': 2, 'total_bytes': 2006}
# {'detail': 'At most 5 photos per request'}
# 422 ['body', 'files']
```

---

## 7. Libraries & Ecosystem

- Starlette providing native support for multiple files under the same form field.
- python-multipart still the required dependency for parsing multipart form data.
- FastAPI Form for text fields sent in the same multipart request.
- Cloud storage SDKs commonly used to save each file in the batch to its final destination.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a client submit several related files in one request reducing round trips.
- Each file is still individually accessible and validated with no loss of per file control.
- Fits real use cases like galleries and bulk imports.

### 8.2 Limitations

- The whole request is received before your code runs so a large batch of large files strains bandwidth disk and processing time in one request.
- Deciding partial failure behavior needs deliberate thought and the default is not always obviously correct.
- Progress feedback for a large batch upload has to come from the client or from separate requests per file.

### 8.3 Alternatives to consider

For very large batches uploading files individually with client side progress tracking or direct to storage uploads with pre signed URLs can scale better than one large combined request.

---

## 9. Best Practices

- Set a reasonable maximum on the number of files accepted per request.
- Decide and document partial-failure behavior deliberately rather than leaving it as an accident of the code.
- Validate every file before processing any of them to avoid partially completing a batch that should have been rejected.

---

## 10. Real Company Usage

Listing and marketplace sites commonly accept many photo uploads per listing in a single form submission.

Document management and HR tools support bulk import through multiple file upload endpoints for things like employee documents.

The HTML input element with the multiple attribute is the standard browser feature that sends many files under one field name and list[UploadFile] is how FastAPI receives it.

---

## 11. Hands-on Project

This project builds a gallery upload that checks the count then validates the type signature and size of every file before saving anything. It returns a clear map of rejected files when a batch fails.

```python
import shutil
import tempfile
import uuid
from pathlib import Path
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.testclient import TestClient

UPLOAD_DIR = Path(tempfile.mkdtemp())
MAX_FILES = 4
MAX_FILE_BYTES = 1 * 1024 * 1024
SIGNATURES = {"image/png": (b"\x89PNG\r\n\x1a\n", ".png"), "image/jpeg": (b"\xff\xd8\xff", ".jpg")}

app = FastAPI()

def problem_with(file: UploadFile) -> str | None:
    if file.content_type not in SIGNATURES:
        return "type not allowed"
    magic, _ = SIGNATURES[file.content_type]
    head = file.file.read(len(magic))
    file.file.seek(0)
    if not head.startswith(magic):
        return "content does not match type"
    if (file.size or 0) > MAX_FILE_BYTES:
        return "larger than 1 MB"
    return None

@app.post("/gallery")
def upload_gallery(files: list[UploadFile] = File(...)):
    if len(files) > MAX_FILES:
        raise HTTPException(status_code=400, detail=f"At most {MAX_FILES} files per request")

    errors = {f.filename: why for f in files if (why := problem_with(f))}
    if errors:
        raise HTTPException(status_code=400, detail={"rejected": errors})

    saved = []
    for file in files:
        extension = SIGNATURES[file.content_type][1]
        target = UPLOAD_DIR / f"{uuid.uuid4().hex}{extension}"
        with open(target, "wb") as out:
            shutil.copyfileobj(file.file, out)
        saved.append({"original": file.filename, "size": file.size})
    return {"uploaded": saved}

client = TestClient(app)
png = b"\x89PNG\r\n\x1a\n" + b"\x00" * 800
jpg = b"\xff\xd8\xff\xe0" + b"\x00" * 1200

def photo(name, data, ctype):
    return ("files", (name, data, ctype))

good = [photo("front.png", png, "image/png"), photo("garden.jpg", jpg, "image/jpeg"), photo("hall.png", png, "image/png")]
r = client.post("/gallery", files=good)
print(r.status_code, r.json())
print("files on disk:", len(list(UPLOAD_DIR.iterdir())))

r = client.post("/gallery", files=[good[0], photo("plan.pdf", b"%PDF-1.7", "application/pdf"), photo("fake.jpg", b"hello", "image/jpeg")])
print(r.status_code, r.json())
print("files on disk:", len(list(UPLOAD_DIR.iterdir())))

r = client.post("/gallery", files=[photo(f"p{i}.png", png, "image/png") for i in range(5)])
print(r.status_code, r.json())

# 200 {'uploaded': [{'original': 'front.png', 'size': 808}, {'original': 'garden.jpg', 'size': 1204}, {'original': 'hall.png', 'size': 808}]}
# files on disk: 3
# 400 {'detail': {'rejected': {'plan.pdf': 'type not allowed', 'fake.jpg': 'content does not match type'}}}
# files on disk: 3
# 400 {'detail': 'At most 4 files per request'}
```

Three valid photos are saved and the folder holds three files. The next batch has one good photo a PDF and a text file labelled as a JPEG. Both bad files are listed with their reasons and the folder still holds three files because nothing from that batch was saved. The last batch of five files is over the limit and is refused before any file is even inspected.

---

## 12. Production Tips & Debugging

- If a batch upload partially succeeds unexpectedly check whether validation runs fully before any saving begins.
- Set explicit limits on both file count and total combined size for a multi file request.
- Return which specific file caused a batch rejection to help users correct just that one file.
- If the client gets 422 for files check that every file uses the same field name as the parameter.

> **Common mistake**
> 
> Validating and saving files in the same loop so some files are saved to disk before a later file in the batch is found to be invalid. The system is left in an inconsistent half finished state.

---

## 13. Summary

list[UploadFile] accepts several files under one form field in a single request and each one is still individually validated and processed.

- Deciding partial failure behavior deliberately avoids inconsistent half finished uploads.
- Validate all files first then save them all.
- The next topic covers Download Files which is about serving a file back to the client.

