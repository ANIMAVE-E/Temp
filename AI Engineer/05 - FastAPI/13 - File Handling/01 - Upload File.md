# Upload File

*AI Engineer › FastAPI › File Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/upload-file

This module covers handling actual files starting with accepting a file upload from a client. FastAPI UploadFile type is built for this. You need the python-multipart package installed because uploads arrive as multipart form data. pip install "fastapi[standard]" already includes it.

A parameter typed as bytes loads the whole file into memory. UploadFile keeps the upload in a spooled temporary file which stays in memory while it is small and moves to disk once it grows past about 1 MB. Your code then reads it in pieces so memory stays flat even for large files.

![A client sending a file an UploadFile parameter streaming it to disk efficiently](../images/upload-file/1786056176169-780790538.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team accepting profile picture uploads typed the parameter as bytes. That worked for small images but memory jumped whenever users uploaded large phone photos at the same time. Switching to UploadFile and copying the file to storage in 64 KB chunks fixed it. They also found that one test upload was saved as ../../app/config.py because the code used the client filename directly. After that they always generated their own file names.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Accepting file uploads by loading the entire file into memory does not scale as file sizes grow and risks memory exhaustion under real load. Trusting the filename and type that the client sends also opens security holes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> UploadFile streams file content efficiently and carries useful metadata like filename and content type alongside the actual data.

---

## 2. Core Concepts

### 2.1 UploadFile versus bytes

A parameter typed as bytes loads the entire file into memory immediately. UploadFile gives you a file like object backed by a spooled temporary file. Calling await file.read() with no size still loads everything into memory so read in chunks with await file.read(65536) or copy file.file with shutil.copyfileobj.

### 2.2 File() marks it as multipart

File(...) as the default value tells FastAPI this parameter comes from multipart form data which is the standard way browsers send file uploads. The ... means the file is required. A plain UploadFile annotation without File() also works because FastAPI treats UploadFile as a file by type.

### 2.3 Useful metadata on UploadFile

file.filename and file.content_type come from the client. file.size is the size in bytes once the upload is received. file.file is the underlying Python file object. The async methods read write seek and close work on it without blocking the event loop.

### 2.4 Reading and saving the content

For small files await file.read() is fine. For anything that can be large read fixed size chunks in a loop and write each one to disk or a storage service. Count the bytes while copying so you can stop and return 413 when a file is too large. In a plain def endpoint shutil.copyfileobj(file.file out) does the chunked copy for you and FastAPI runs it in a thread pool.

| Type | Behavior |
|---|---|
| bytes | Entire file loaded into memory at once |
| UploadFile | Spooled to disk past about 1 MB and read in chunks by your code |
| UploadFile with await file.read() | Still loads the whole file into memory |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow accepting a file upload**
> 
> - Declare a parameter typed as UploadFile with File as its default.
> - A client sends the file as multipart form data.
> - Check content_type and the first bytes of the content.
> - Copy the content in chunks to disk or a storage service under a name you generate.

![bytes loading the whole file into memory UploadFile streaming it memory efficient](../images/upload-file/1786056178433-667973671.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

filename content_type and the actual file stream are the three most commonly used pieces of an UploadFile. The first two come from the client and must be treated as untrusted input.

![UploadFile carrying filename content_type and file the actual data stream](../images/upload-file/1786056180495-401053314.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint accepting a single file and saving it under a random name in a temporary folder. It is a plain def function so shutil.copyfileobj copies the file in chunks inside a worker thread. TestClient sends the upload with files= in the same Python process and the Testing module covers it in depth.

```python
import shutil
import tempfile
import uuid
from pathlib import Path
from fastapi import FastAPI, File, UploadFile
from fastapi.testclient import TestClient

UPLOAD_DIR = Path(tempfile.mkdtemp())
app = FastAPI()

@app.post("/upload")
def upload(file: UploadFile = File(...)):
    suffix = Path(file.filename or "").suffix.lower()
    saved_name = f"{uuid.uuid4().hex}{suffix}"
    with open(UPLOAD_DIR / saved_name, "wb") as out:
        shutil.copyfileobj(file.file, out)
    return {"original": file.filename, "type": file.content_type, "size": file.size, "saved_as_suffix": suffix}

client = TestClient(app)
r = client.post("/upload", files={"file": ("notes.txt", b"FastAPI file upload", "text/plain")})
print(r.json())
print(len(list(UPLOAD_DIR.iterdir())))

# {'original': 'notes.txt', 'type': 'text/plain', 'size': 19, 'saved_as_suffix': '.txt'}
# 1
```

### 5.2 A slightly bigger example

An endpoint validating content_type and then checking the first bytes of the file. Every PNG starts with the same 8 byte signature and every JPEG with FF D8 FF. A text file renamed and labelled image/png passes the first check but fails the second. After reading the header the code seeks back to 0 so later reads see the whole file.

```python
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.testclient import TestClient

app = FastAPI()

ALLOWED_TYPES = {"image/jpeg", "image/png"}
SIGNATURES = {"image/png": b"\x89PNG\r\n\x1a\n", "image/jpeg": b"\xff\xd8\xff"}

@app.post("/avatar")
async def upload_avatar(file: UploadFile = File(...)):
    if file.content_type not in ALLOWED_TYPES:
        raise HTTPException(status_code=415, detail="Only JPEG and PNG images allowed")
    head = await file.read(8)
    if not head.startswith(SIGNATURES[file.content_type]):
        raise HTTPException(status_code=400, detail="File content does not match its type")
    await file.seek(0)
    return {"filename": file.filename, "type": file.content_type}

client = TestClient(app)
png = b"\x89PNG\r\n\x1a\n" + b"\x00" * 100
print(client.post("/avatar", files={"file": ("me.png", png, "image/png")}).json())
print(client.post("/avatar", files={"file": ("cv.pdf", b"%PDF-1.7", "application/pdf")}).status_code)
fake = client.post("/avatar", files={"file": ("virus.png", b"MZ not really a png", "image/png")})
print(fake.status_code, fake.json())

# {'filename': 'me.png', 'type': 'image/png'}
# 415
# 400 {'detail': 'File content does not match its type'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large platforms rarely push big uploads through their API servers. Amazon S3 supports pre signed upload URLs where the API checks permissions and returns a short lived URL and the browser uploads straight to storage. The API then records the object key in the database. This keeps API memory and bandwidth flat no matter how large the files are.

---

## 6. Code Implementation

An upload endpoint that copies the file in 64 KB chunks and stops with 413 Content Too Large once it crosses 2 MB. The partly written file is deleted so nothing half saved is left behind.

```python
import tempfile
import uuid
from pathlib import Path
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.testclient import TestClient

UPLOAD_DIR = Path(tempfile.mkdtemp())
MAX_BYTES = 2 * 1024 * 1024
CHUNK = 64 * 1024

app = FastAPI()

@app.post("/upload")
async def upload_file(file: UploadFile = File(...)):
    target = UPLOAD_DIR / f"{uuid.uuid4().hex}{Path(file.filename or '').suffix.lower()}"
    written = 0
    with open(target, "wb") as out:
        while chunk := await file.read(CHUNK):
            written += len(chunk)
            if written > MAX_BYTES:
                out.close()
                target.unlink()
                raise HTTPException(status_code=413, detail="File larger than 2 MB")
            out.write(chunk)
    return {"filename": file.filename, "size": written}

client = TestClient(app)
print(client.post("/upload", files={"file": ("report.csv", b"a,b\n" * 1000, "text/csv")}).json())
big = client.post("/upload", files={"file": ("movie.mp4", b"0" * (3 * 1024 * 1024), "video/mp4")})
print(big.status_code, big.json(), len(list(UPLOAD_DIR.iterdir())))

# {'filename': 'report.csv', 'size': 4000}
# 413 {'detail': 'File larger than 2 MB'} 1
```

---

## 7. Libraries & Ecosystem

- Starlette providing the underlying UploadFile implementation that FastAPI re-exports.
- python-multipart a required dependency for parsing multipart form data uploads.
- Python shutil and pathlib for chunked copying and safe path handling.
- Cloud storage SDKs such as boto3 for Amazon S3 used to forward uploaded content or create pre signed upload URLs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps memory usage predictable regardless of file size when you read in chunks.
- Carries useful metadata filename content_type and size alongside the actual data.
- Its async read write and seek methods fit async endpoints without blocking the event loop.

### 8.2 Limitations

- content_type and filename are client supplied and can be faked so neither is a security check on its own.
- UploadFile does not cap size. The whole request is received before your function runs so set a limit at the proxy too such as client_max_body_size in Nginx.
- Requires the python-multipart package installed which is easy to forget in a slim deployment.

### 8.3 Alternatives to consider

For large file uploads at scale direct upload to object storage using a pre signed URL often scales better than routing every byte through your own server. The API only checks permissions and hands out the URL.

---

## 9. Best Practices

- Validate content_type and also check the first bytes of the file. Use a library such as python-magic or Pillow for stricter checks.
- Never use the client filename as a path. Generate your own name such as a uuid and keep the original only as data.
- Set explicit size limits both in code and at the reverse proxy.
- Read and write in chunks and stream to the final destination where possible.

---

## 10. Real Company Usage

Amazon S3 and Google Cloud Storage both document signed upload URLs so browsers can upload files directly while the API only authorises the upload.

The OWASP File Upload Cheat Sheet recommends allow lists of extensions checking file signatures size limits and generated file names which is exactly what this lesson builds.

Web servers such as Nginx reject oversized request bodies with client_max_body_size before they reach the app which is the usual first line of defence.

---

## 11. Hands-on Project

This project builds a profile photo endpoint with every check from this lesson. It allows only JPEG and PNG checks the file signature saves under a random name with the right extension and stops at 1 MB. The test sends a valid photo a traversal filename a PDF a fake PNG and an oversized PNG.

```python
import tempfile
import uuid
from pathlib import Path
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.testclient import TestClient

UPLOAD_DIR = Path(tempfile.mkdtemp())
MAX_BYTES = 1 * 1024 * 1024
CHUNK = 64 * 1024
SIGNATURES = {"image/png": (b"\x89PNG\r\n\x1a\n", ".png"), "image/jpeg": (b"\xff\xd8\xff", ".jpg")}

app = FastAPI()

@app.post("/profile-photo")
async def upload_profile_photo(file: UploadFile = File(...)):
    if file.content_type not in SIGNATURES:
        raise HTTPException(status_code=415, detail="Only JPEG and PNG images allowed")
    magic, extension = SIGNATURES[file.content_type]
    if not (await file.read(len(magic))).startswith(magic):
        raise HTTPException(status_code=400, detail="File content does not match its type")
    await file.seek(0)

    target = UPLOAD_DIR / f"{uuid.uuid4().hex}{extension}"
    written = 0
    with open(target, "wb") as out:
        while chunk := await file.read(CHUNK):
            written += len(chunk)
            if written > MAX_BYTES:
                out.close()
                target.unlink()
                raise HTTPException(status_code=413, detail="Photo larger than 1 MB")
            out.write(chunk)
    return {"original_name": file.filename, "stored_as": target.suffix, "size": written}

client = TestClient(app)
png = b"\x89PNG\r\n\x1a\n" + b"\x00" * 5000
jpg = b"\xff\xd8\xff\xe0" + b"\x00" * 2000

def send(name, data, ctype):
    r = client.post("/profile-photo", files={"file": (name, data, ctype)})
    print(r.status_code, r.json())

send("priya.png", png, "image/png")
send("../../etc/passwd.jpg", jpg, "image/jpeg")
send("resume.pdf", b"%PDF-1.7", "application/pdf")
send("trick.png", b"<?php echo 1; ?>", "image/png")
send("huge.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024), "image/png")
print(sorted(p.suffix for p in UPLOAD_DIR.iterdir()))

# 200 {'original_name': 'priya.png', 'stored_as': '.png', 'size': 5008}
# 200 {'original_name': '../../etc/passwd.jpg', 'stored_as': '.jpg', 'size': 2004}
# 415 {'detail': 'Only JPEG and PNG images allowed'}
# 400 {'detail': 'File content does not match its type'}
# 413 {'detail': 'Photo larger than 1 MB'}
# ['.jpg', '.png']
```

The traversal name ../../etc/passwd.jpg is accepted as a normal photo but stored under a random name inside the upload folder so it cannot escape. The PDF fails the type check and the PHP text labelled image/png fails the signature check. The 2 MB PNG is stopped at 413 and its partial file is deleted. The last line confirms only the two good photos were kept.

---

## 12. Production Tips & Debugging

- If uploads fail with an error about python-multipart confirm it is actually installed in the environment.
- If memory still grows check for await file.read() with no size and replace it with chunked reads.
- Never rely on content_type alone for security sensitive validation since it is client supplied.
- Writing to disk with open() inside async def blocks the event loop briefly. For heavy uploads use a def endpoint or a library such as aiofiles.

> **Common mistake**
> 
> Saving an upload with open(f"/uploads/{file.filename}") using the name sent by the client. A filename such as ../../app/main.py can write outside the folder and two users uploading photo.jpg overwrite each other.

---

## 13. Summary

UploadFile lets you accept files without holding them fully in memory as long as you read them in chunks. Its filename and content_type are useful hints but never trusted facts.

- It scales much better than a bytes parameter as file sizes grow.
- Check type signature and size and always generate your own stored file name.
- The next topic covers Multiple Files which is about accepting more than one upload in a single request.

