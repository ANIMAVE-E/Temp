# Secure File Uploads

*AI Engineer › Security › API Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/secure-file-uploads

API Authorization covered in the previous lesson decided which actions and records a verified caller may touch. This final lesson of the API Security module covers Secure File Uploads. Accepting a file means accepting bytes that an attacker fully controls. That makes uploads one of the riskiest things an API can do.

![A user uploading a file through an API of unknown type and content secure file uploads verifying and containing that file before it can cause real harm only genuinely safe expected files ever get accepted and stored](../images/secure-file-uploads/1785976993086-845006079.png)

*This is exactly what secure file uploads provide: verifying and containing an uploaded file before it can cause real harm.*

---

## 1. Introduction

### 1.1 What is it?

Secure File Uploads are the set of checks and storage rules that let an API accept user files without letting those files harm the server or other users. A secure upload flow limits the size. It checks the real file type from the bytes and not from the name. It gives the file a new random name. It stores the file away from application code and serves it in a way that a browser cannot run it as a script.

For AI engineers this matters every day. RAG apps accept PDFs and Word files to index. Vision features accept images. Fine tuning tools accept JSONL datasets. Each of these is an upload endpoint.

### 1.2 Why does it exist?

Authorization answers whether this user may upload at all. It says nothing about what is inside the file. A user with every right permission can still send a script named photo.jpg or a 10 GB file or a PDF built to crash the parser. Uploads need their own layer of checks because the danger is in the content.

### 1.3 Why should you learn it?

Upload bugs lead to some of the worst outcomes in web security. Unrestricted file upload can lead to remote code execution when a server stores an uploaded script where the web server will run it. A filename like `../../app/config.py` can overwrite files through path traversal. An uploaded HTML or SVG file served from your main domain can run JavaScript in other users' browsers. Very large files or decompression bombs can take the service down.

This lesson combines Sanitization from Module 2 and Command Injection from Module 3 into one concrete feature you will build many times.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mail room that inspects every incoming package before letting it into the building rather than trusting the label alone protects against a genuinely dangerous item slipping through. Secure file uploads give a server that same careful inspection before accepting any uploaded file.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's resume upload checked only that the filename ended in `.pdf`. An attacker uploaded `shell.php.pdf` and also a file named `shell.php` sent with a `Content-Type: application/pdf` header. The files were saved inside the web root under their original names and the web server executed the PHP file. Both checks the team relied on came from the client. Checking the real bytes and renaming files and storing them outside the web root would have stopped it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The filename and the Content-Type header are both chosen by the client. Neither can be trusted. Only the bytes on the server tell you what a file really is. Even a real image can carry hidden data in its metadata. Secure uploads treat every file as hostile until it has been checked and stored safely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Magic bytes | The fixed bytes at the start of a file that identify its format. PNG files start with 89 50 4E 47 and PDF files start with %PDF- |
| Allowlist | A short list of accepted formats. Anything not on the list is rejected |
| Path traversal | Using ../ in a filename to write outside the intended folder |
| Re-encoding | Decoding a file and writing a fresh copy so that hidden or malformed parts are dropped |
| Decompression bomb | A small file such as a zip or image that expands to a huge size when opened |
| Presigned URL | A short lived signed link that lets a client upload straight to object storage such as S3 |
| Content-Disposition attachment | A response header that tells the browser to download a file instead of showing it |

### 3.2 Fundamental principles

- Never trust the name or the Content-Type header. Check the real bytes.
- Allow only the formats you need. Rejecting a short allowlist is safer than chasing a long blocklist.
- Limit size before you process anything.
- Never reuse the user's filename for storage. Generate a random key.
- Store files outside the web root and serve them in a way that cannot execute.

![API Authorization covered in the previous lesson deciding what actions a program can perform generally compared with Secure File Uploads addressing a specific high-risk kind of action needing its own dedicated safeguards](../images/secure-file-uploads/1785976995043-189271826.png)

*This comparison shows exactly how secure file uploads deserve their own dedicated attention beyond general API authorization.*

### 3.3 Important components

- Size limit at the proxy and in the app.
- Type check using magic bytes and a strict allowlist.
- Content processing such as re-encoding images or scanning with an antivirus engine.
- Safe storage with random names in a separate bucket or folder.
- Safe serving with download headers or a separate domain for user content.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The authenticated user sends a file to the upload endpoint or asks for a presigned upload URL.
> - The server enforces a maximum size and reads the first bytes to find the real type.
> - Files that are not on the allowlist are rejected with a clear error.
> - Allowed files are processed. Images are re-encoded and documents can be scanned for malware.
> - The file is stored under a random key outside the web root and the database records the owner and original name.

### 4.2 Internal processing

Inside the server each check is cheap and runs in order of cost. The size check comes first because it needs no parsing. The magic byte check reads only a few bytes. Re-encoding and malware scanning are slower so they run last and only on files that passed the cheap checks. Heavy work such as virus scanning is often done by a background worker so the upload request stays fast.

![A user submits a file through an upload endpoint the system checking the file's type size and content against strict defined rules checking if the file passes every required safety check completely the file getting accepted and stored safely isolated from executable code if yes the file getting rejected before it can ever reach storage or execution if no](../images/secure-file-uploads/1785976996736-609681184.png)

*This flow is exactly the practical process behind verifying and safely handling an uploaded file.*

### 4.3 Data flow

The original filename travels only as data. It is saved in the database next to the random storage key so you can show it to the user later. The bytes flow from the client to temporary storage and then to the final bucket only after checks pass. When the file is served back the response sets the correct Content-Type plus `X-Content-Type-Options: nosniff` and usually `Content-Disposition: attachment` so the browser does not guess and run it.

![Why secure file uploads matter as a distinctly high-risk API action including an unchecked file upload introducing malicious code directly onto a server combining several earlier concepts Sanitization and Input Validation into one specific high-stakes context and completing this module's coverage of API Security from access control through content safety](../images/secure-file-uploads/1785976998405-769763280.png)

*Recognizing these benefits together is exactly why secure file uploads fittingly close this module combining several earlier concepts into one high-stakes context.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A common production design uses direct uploads to object storage. The API checks authorization and returns a presigned URL with a size limit. The client uploads straight to a quarantine bucket. A storage event triggers a worker that checks magic bytes and re-encodes or scans the file. Clean files move to the main bucket. User files are served from a separate domain or through a CDN with download headers so they can never run as part of your main site.

![A file arriving through an authenticated authorized upload endpoint strict checks verifying file type size and content before anything gets stored accepted files getting stored in an isolated location never directly executable rejected files never reaching storage closing the risk before it can ever materialize](../images/secure-file-uploads/1785976999990-210419229.png)

*This end-to-end view is exactly how secure file uploads verify and contain a submitted file before it can cause real harm.*

### 5.2 Component interaction

- API Authorization from the previous lesson decides who may upload and who may read each file. Every file needs an owner.
- Sanitization from Module 2 applies to filenames and metadata shown back to users.
- Command Injection from Module 3 matters when a file name is passed to a shell tool such as a converter.
- Container Security in Module 7 limits the damage if a parser bug in a file processor is exploited.
- The next module covers AI and LLM Security where uploaded documents become a path for prompt injection in RAG systems.

### 5.3 Scalability considerations

Large files should not pass through your API servers. Presigned URLs let the storage service handle the bytes while your API only signs requests. Processing runs in a queue so a burst of uploads does not block other requests. Set per user quotas so one account cannot fill your storage.

### 5.4 Where it fits in production

Upload checks sit at the edge of your system. The proxy limits body size. The API or the storage policy enforces type and owner. A worker does deep checks. Only after that is the file used by the rest of the product such as a RAG indexer.

---

## 6. Examples

### 6.1 Beginner example

Detect the real type from magic bytes. The file name says .png but the bytes say otherwise. MZ is the start of a Windows program and the last sample is a PHP script.

```python
SIGNATURES = {
    b"\x89PNG\r\n\x1a\n": "image/png",
    b"\xff\xd8\xff": "image/jpeg",
    b"%PDF-": "application/pdf",
}
ALLOWED = {"image/png", "image/jpeg", "application/pdf"}


def sniff_type(data: bytes) -> str | None:
    for magic, mime in SIGNATURES.items():
        if data.startswith(magic):
            return mime
    return None


samples = {
    "photo.png": b"\x89PNG\r\n\x1a\n" + b"\x00" * 20,
    "invoice.pdf": b"%PDF-1.7\n...",
    "cat.png": b"MZ\x90\x00 this is really a Windows program",
    "resume.pdf": b"<?php system($_GET['c']); ?>",
}
for name, data in samples.items():
    real = sniff_type(data)
    verdict = "accept" if real in ALLOWED else "reject"
    print(f"{name:<12} real type {real} -> {verdict}")
```

```text
photo.png    real type image/png -> accept
invoice.pdf  real type application/pdf -> accept
cat.png      real type None -> reject
resume.pdf   real type None -> reject
```

### 6.2 Intermediate example

Re-encode images and ignore the user's filename. Pillow decodes the image and writes a clean JPEG so hidden payloads in metadata or trailing bytes are dropped. Setting `Image.MAX_IMAGE_PIXELS` makes Pillow warn above that size and raise DecompressionBombError above twice that size.

```python
import io
import uuid
from pathlib import Path

from PIL import Image, UnidentifiedImageError

MAX_PIXELS = 25_000_000
Image.MAX_IMAGE_PIXELS = MAX_PIXELS


def reencode_image(data: bytes) -> bytes:
    with Image.open(io.BytesIO(data)) as img:
        img.verify()
    with Image.open(io.BytesIO(data)) as img:
        if img.format not in {"PNG", "JPEG"}:
            raise ValueError(f"format {img.format} not allowed")
        clean = img.convert("RGB")
        out = io.BytesIO()
        clean.save(out, format="JPEG", quality=90)
        return out.getvalue()


def storage_name(original_name: str) -> str:
    return f"{uuid.uuid4().hex}.jpg"


buf = io.BytesIO()
Image.new("RGB", (64, 64), "orange").save(buf, format="PNG")
good = buf.getvalue()
evil_name = "../../app/config.py"

clean = reencode_image(good)
key = storage_name(evil_name)
print("re-encoded bytes start with JPEG marker:", clean[:3] == b"\xff\xd8\xff")
print("stored key has no path parts:", Path(key).name == key, len(key))
try:
    reencode_image(b"\x89PNG\r\n\x1a\n not really an image")
except (UnidentifiedImageError, ValueError, OSError) as e:
    print("fake png rejected:", type(e).__name__)
```

```text
re-encoded bytes start with JPEG marker: True
stored key has no path parts: True 36
fake png rejected: UnidentifiedImageError
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A RAG product lets companies upload policy PDFs. The frontend asks the API for a presigned S3 URL limited to 20 MB. The file lands in a quarantine bucket. A worker checks that it starts with %PDF and scans it with ClamAV. It then extracts text in a sandboxed container with no network access and a memory limit. Only the extracted text goes to the embedding pipeline. The original PDF is kept under a random key and is served only through the API with a download header.

---

## 7. Code Implementation

### 7.1 Complete implementation

A FastAPI avatar endpoint that combines the checks. It reads the upload in chunks and stops past 2 MB. It checks magic bytes. It decodes and re-encodes with Pillow and stores the result under a random key. FastAPI needs the python-multipart package for UploadFile.

```python
import io
import uuid

from fastapi import FastAPI, HTTPException, UploadFile
from fastapi.testclient import TestClient
from PIL import Image

MAX_BYTES = 2 * 1024 * 1024
CHUNK = 64 * 1024
SIGNATURES = {b"\x89PNG\r\n\x1a\n": "png", b"\xff\xd8\xff": "jpeg"}
STORE: dict[str, bytes] = {}

app = FastAPI()


async def read_limited(file: UploadFile) -> bytes:
    data = bytearray()
    while chunk := await file.read(CHUNK):
        data += chunk
        if len(data) > MAX_BYTES:
            raise HTTPException(413, "file too large")
    return bytes(data)


@app.post("/avatar")
async def upload_avatar(file: UploadFile):
    data = await read_limited(file)
    if not any(data.startswith(sig) for sig in SIGNATURES):
        raise HTTPException(415, "only PNG or JPEG allowed")
    try:
        with Image.open(io.BytesIO(data)) as img:
            img.verify()
        with Image.open(io.BytesIO(data)) as img:
            out = io.BytesIO()
            img.convert("RGB").save(out, format="JPEG", quality=90)
    except Exception:
        raise HTTPException(422, "image could not be decoded")
    key = f"avatars/{uuid.uuid4().hex}.jpg"
    STORE[key] = out.getvalue()
    return {"key": key, "bytes": len(STORE[key])}


client = TestClient(app)
png = io.BytesIO()
Image.new("RGB", (32, 32), "teal").save(png, format="PNG")

cases = {
    "real png": ("me.png", png.getvalue(), "image/png"),
    "exe as png": ("me.png", b"MZ\x90\x00" + b"\x00" * 100, "image/png"),
    "broken png": ("me.png", b"\x89PNG\r\n\x1a\n" + b"junk" * 10, "image/png"),
    "too large": ("big.jpg", b"\xff\xd8\xff" + b"\x00" * (3 * 1024 * 1024), "image/jpeg"),
}
for label, (name, data, ctype) in cases.items():
    r = client.post("/avatar", files={"file": (name, data, ctype)})
    body = r.json()
    shown = "avatars/<random>.jpg" if "key" in body else body["detail"]
    print(f"{label:<11} {r.status_code} {shown}")
```

```text
real png    200 avatars/<random>.jpg
exe as png  415 only PNG or JPEG allowed
broken png  422 image could not be decoded
too large   413 file too large
```

### 7.2 Code explanation

- read_limited stops reading once the file passes MAX_BYTES and returns 413. Starlette has already received the body by this point so also set a body limit in your reverse proxy such as client_max_body_size in Nginx.
- The magic byte check rejects the Windows program that claimed to be a PNG with 415 Unsupported Media Type.
- verify() catches a file that has a valid PNG header but broken content. The second open is needed because verify() leaves the image unusable.
- Re-encoding to JPEG drops metadata and anything hidden after the image data.
- The storage key is a random UUID. The user's filename never touches the file system.

### 7.3 Best coding practices

- Use an allowlist of formats and check magic bytes or decode the file.
- Limit size in the proxy and in the app and per user.
- Generate storage names yourself and never build paths from user input.
- Store uploads outside the web root and never with execute permission.
- Serve user files with nosniff and attachment headers or from a separate domain.
- Run parsers for complex formats like PDF and Office files in an isolated worker.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pillow decodes and re-encodes images and has built in decompression bomb protection.
- python-magic wraps libmagic to detect file types from content. filetype is a small pure Python alternative.
- python-multipart is what FastAPI and Starlette use to parse uploads.
- defusedxml parses XML safely when you accept SVG or Office files that contain XML.

### 8.2 Frameworks

FastAPI and Django both provide upload handling. Django validates image fields with Pillow when you use ImageField. In both cases the framework gives you the bytes and you still have to apply the checks.

### 8.3 Tools

ClamAV is an open source antivirus engine often run as a scanning service. Object stores such as Amazon S3 support presigned URLs and policies with a content length range. Nginx client_max_body_size limits request size before your app sees it.

### 8.4 When to use each

For images re-encode with Pillow. For documents check magic bytes and scan with ClamAV and parse in a sandbox. For large files use presigned uploads to object storage. For any format you do not need do not accept it at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops script uploads and remote code execution through disguised files.
- Stops path traversal because user names never become paths.
- Stops stored XSS through HTML and SVG uploads served from your domain.
- Protects storage and CPU from huge files and decompression bombs.

### 9.2 Drawbacks

- Re-encoding and scanning add CPU time and some delay before a file is usable.
- Strict allowlists can reject unusual but harmless formats users want to share.
- Quarantine flows add moving parts such as buckets and queues and workers.

### 9.3 Trade-offs

Secure uploads trade some latency and infrastructure for a large drop in risk. Small apps can do all checks inline. Larger apps move heavy checks to background workers so users get a fast response and see the file once it is cleared.

### 9.4 Common mistakes

- Checking only the extension or the Content-Type header.
- Saving files under the user's filename or inside the web root.
- Serving uploaded HTML or SVG inline from the main domain.
- Passing a filename straight into a shell command for conversion.
- Forgetting size limits so one upload fills the disk.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP File Upload Cheat Sheet recommends an allowlist of extensions and validated content types and random file names and storage outside the web root and size limits and authorization on every upload. Unrestricted Upload of File with Dangerous Type is listed as CWE-434.

### 10.2 Optimization techniques

Use presigned URLs so large files skip your API servers. Check cheap things first and expensive things last. Cache scan results by file hash so the same file is not scanned twice.

### 10.3 Performance recommendations

Stream uploads to disk or storage instead of holding them in memory. Run re-encoding and scanning in a worker pool sized for your peak upload rate. Set timeouts on parsers so one bad file cannot block a worker forever.

---

## 11. Real Company Usage

### 11.1 OWASP guidance

The OWASP File Upload Cheat Sheet is the standard checklist most teams follow. It lists the same layers covered here. Validate type and size and rename files and store them safely and restrict who can upload.

### 11.2 Amazon S3 presigned uploads

Amazon S3 lets a backend create presigned POST policies with a content-length-range condition. Clients upload directly to the bucket and S3 rejects files outside the allowed size.

### 11.3 GitHub user content domain

GitHub serves raw user files from githubusercontent.com instead of github.com. Content on that separate domain cannot read cookies or call APIs on the main site even if it contains script.

### 11.4 Google user content domains

Google serves user uploaded content from separate domains such as googleusercontent.com for the same reason. The separation is a well known defence against stored XSS through uploads.

### 11.5 ClamAV scanning services

Many companies run ClamAV as an internal scanning service or use cloud features such as malware scanning in Microsoft Defender for Storage to check uploads before they are used.

### 11.6 Pillow decompression protection

Pillow guards against decompression bombs with Image.MAX_IMAGE_PIXELS. Images above the limit raise a warning and images above twice the limit raise an error before they exhaust memory.

### 11.7 Production architecture

A typical architecture uses presigned uploads to a quarantine bucket and a worker that checks and scans and re-encodes. Clean files move to a private bucket with random keys. They are served through signed URLs or a separate content domain with download headers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a document upload endpoint for a small RAG app that accepts only PDF and PNG and JPEG files up to 10 MB.

### 12.2 Step-by-step implementation

1. Create a FastAPI route that reads the upload in chunks with a 10 MB cap.
2. Detect the type from magic bytes and reject anything else with 415.
3. Re-encode images with Pillow and store PDFs unchanged.
4. Save every file under a random UUID key and record owner and original name in a dictionary or database.
5. Add a download route that checks ownership and sets nosniff and attachment headers.
6. Test with a renamed text file and a broken PNG and a file over the limit and another user's file ID.

### 12.3 Production-ready approach

For production switch to presigned S3 uploads and a quarantine bucket. Add ClamAV scanning in a worker. Parse PDFs in a sandboxed container with no network. Add per user quotas and alerts on rejection spikes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include using `os.path.join(folder, filename)` with the user's name. Another is trusting `UploadFile.content_type` which simply echoes the client header. A third is letting a converter tool receive a filename that starts with a dash so the tool reads it as an option.

### 13.2 Debugging techniques

Test with crafted files. Rename a text file to .png. Send a valid header with junk after it. Use a filename with ../ and with spaces and quotes. Send a body just above the size limit. Check what is stored on disk and how the file is served back.

### 13.3 Monitoring

Track upload counts and rejection reasons and scan results per user. A spike of 415 errors from one account often means someone is probing for a format that slips through.

### 13.4 Logging

Log the user and the storage key and the detected type and the size and the decision and the reason. Log the original filename only after escaping it. Never log file contents.

### 13.5 Security

Run file parsers with the least privilege possible. Keep libraries such as Pillow and PDF parsers updated because many upload attacks target parser bugs. Uploaded documents in AI apps can also contain hidden text meant for the model. The next module covers that risk as prompt injection.

### 13.6 Cost optimization

Rejecting bad files early saves storage and processing costs. Lifecycle rules can delete quarantine files that never pass checks. Presigned uploads cut bandwidth costs on your API servers.

---

## 14. Summary

### 14.1 Key takeaways

- The filename and Content-Type header come from the client and cannot be trusted.
- Check size first and then the real type from the bytes against an allowlist.
- Rename files and store them outside the web root and serve them safely.

### 14.2 Important points to remember

- Re-encode images and scan or sandbox complex documents.
- Every file needs an owner and an authorization check on read.
- The next module covers AI and LLM Security starting with jailbreak prevention.

### 14.3 Quick revision

Secure File Uploads limit size and check real file types and rename and isolate stored files. They close off code execution and path traversal and XSS through uploads. The next module covers AI and LLM Security.

