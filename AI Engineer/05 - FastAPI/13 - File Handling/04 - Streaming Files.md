# Streaming Files

*AI Engineer › FastAPI › File Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/streaming-files

The StreamingResponse topic in the Response Models module showed how to send data that is generated piece by piece. The previous topic Download Files built proper download endpoints with FileResponse. This topic joins the two ideas. It shows how to send a large file that already sits on disk by reading it in small chunks instead of loading the whole file into memory first.

This matters for really large files such as videos and dataset exports. A 2 GB file read in one go needs about 2 GB of RAM for that one request. Ten people downloading it at the same time would need about 20 GB. Chunked reading keeps each download down to the size of one chunk.

![A large file on disk read in chunks streamed rather than loaded whole into memory](../images/streaming-files/1786056342066-176668121.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small ed tech team in Pune served recorded lecture videos from a FastAPI app. Each video was around 1.5 GB. Their first version called `f.read()` on the whole file and returned the bytes. On exam week many students opened videos at once and the server ran out of memory and restarted. Switching to chunked reading kept memory flat at a few megabytes per download. Adding range support also let students skip to any minute of a lecture without downloading everything before it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Loading a whole large file into memory before sending it does not scale. Memory use grows with file size multiplied by the number of people downloading. One busy hour can crash the server and every user sees errors including those not downloading anything.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Reading a file in fixed size chunks keeps memory use small and predictable no matter how big the file is. Range requests then let clients fetch only the part they need which makes video seeking and resumable downloads possible.

---

## 2. Core Concepts

### 2.1 Chunked reading

Chunked reading means opening the file in binary mode and calling `f.read(CHUNK_SIZE)` in a loop. Each call returns at most CHUNK_SIZE bytes. A generator yields each chunk and then forgets it so only one chunk lives in memory at a time. When `read` returns an empty bytes object the file is finished and the loop stops.

### 2.2 Wrapping it in StreamingResponse

StreamingResponse accepts any iterator of bytes. It pulls the next chunk only when the previous one has been sent to the client. When you pass a normal (sync) generator Starlette runs it in a thread pool so the blocking file reads do not freeze the event loop for other requests.

### 2.3 Range requests for resumable downloads

A client can ask for only part of a file by sending a header such as `Range: bytes=1000-1999`. The server answers with status 206 Partial Content and a `Content-Range` header like `bytes 1000-1999/1024000`. If the range starts beyond the end of the file the correct answer is 416 Range Not Satisfiable. Browsers use this for video seeking and download managers use it to resume an interrupted download. The server advertises support with `Accept-Ranges: bytes`.

### 2.4 When FileResponse is enough

For a file on disk FileResponse is usually the best choice. It already reads the file in 64 KB chunks and current Starlette versions handle Range headers for you. It returns 206 with the right Content-Range and 416 for an impossible range. It also sets Content-Length and Last-Modified and ETag headers. Manual chunked reading with StreamingResponse is for cases FileResponse cannot cover. Examples are files you must transform on the way out or decrypt chunk by chunk or read from somewhere that is not a plain local path.

| Approach | Fits |
|---|---|
| FileResponse | Any file that sits on local disk. Chunking and Range requests and caching headers are built in |
| StreamingResponse with a chunk generator | Data you transform or decrypt while sending or data read from a source that is not a local file |
| Manual Range handling | Learning how ranges work or custom sources where FileResponse is not an option |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow streaming a large file**
> 
> - Check that the requested name points to a real file inside the allowed folder.
> - Open the file in binary mode inside a generator.
> - Read and yield fixed size chunks in a loop until `read` returns empty bytes.
> - Wrap the generator in StreamingResponse with the media type and Content-Disposition and Content-Length headers.
> - The client receives the chunks one after another while server memory stays at about one chunk per download.

![Loading a whole file into memory being risky for large files chunked reading keeping constant low memory use](../images/streaming-files/1786056344463-201736113.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Range requests let a client ask for only part of a file. The server seeks to the start byte and streams just that portion back with a 206 status. A video player sends a new range request every time the viewer jumps to another point in the video.

![A client requesting a specific byte range a 206 Partial Content response streaming only that range](../images/streaming-files/1786056346331-629708260.png)

In a larger system the FastAPI app often does not send big files itself. It checks permissions and then redirects the client to a CDN or a pre signed object storage URL. Amazon S3 and Google Cloud Storage both accept Range requests so the heavy byte transfer happens outside your Python process.

---

## 5. Examples

### 5.1 A simple example

This example writes a 6 MB log file and reads it back with the chunk generator. It prints how many chunks came out and their sizes. No chunk is bigger than 1 MB so memory never holds the whole file.

```python
CHUNK_SIZE = 1024 * 1024

with open("app.log", "wb") as f:
    f.write(b"INFO request served\n" * 300_000)


def read_file_in_chunks(path: str):
    with open(path, "rb") as f:
        while chunk := f.read(CHUNK_SIZE):
            yield chunk


sizes = [len(chunk) for chunk in read_file_in_chunks("app.log")]
print(len(sizes), sizes[0], sizes[-1], sum(sizes))

```

Output:

```text
6 1048576 757120 6000000
```

Five full 1 MB chunks and one smaller last chunk add up to the full 6000000 bytes.

### 5.2 A slightly bigger example

A video endpoint built on FileResponse. The test client first asks for the whole file and then for one byte range and then for a range past the end of the file. FileResponse handles all three cases without any extra code.

```python
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.testclient import TestClient

app = FastAPI()

VIDEO_DIR = Path("videos").resolve()


@app.get("/videos/{name}")
def get_video(name: str):
    path = (VIDEO_DIR / name).resolve()
    if not path.is_relative_to(VIDEO_DIR) or not path.is_file():
        raise HTTPException(status_code=404, detail="Video not found")
    return FileResponse(path, media_type="video/mp4")


VIDEO_DIR.mkdir(exist_ok=True)
(VIDEO_DIR / "demo.mp4").write_bytes(bytes(range(256)) * 4000)

client = TestClient(app)
full = client.get("/videos/demo.mp4")
print(full.status_code, full.headers["accept-ranges"], len(full.content))

part = client.get("/videos/demo.mp4", headers={"Range": "bytes=1000-1999"})
print(part.status_code, part.headers["content-range"], len(part.content))

bad = client.get("/videos/demo.mp4", headers={"Range": "bytes=5000000-"})
print(bad.status_code, bad.headers["content-range"])

```

Output:

```text
200 bytes 1024000
206 bytes 1000-1999/1024000 1000
416 bytes */1024000
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Video platforms depend on range requests. When you drag the seek bar in an HTML5 video player the browser sends a new request such as `Range: bytes=52428800-` and the server returns only the bytes from that point. Download managers and tools like `curl -C -` use the same header to continue a broken download from the last byte they received instead of starting from zero.

---

## 6. Code Implementation

A large file streamed in 1 MB chunks. The path is resolved and checked so a request like `../../etc/passwd` cannot escape the files folder. Content-Disposition tells the browser to save the file and Content-Length lets it show a progress bar.

```python
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse

app = FastAPI()

FILES_DIR = Path("files").resolve()
CHUNK_SIZE = 1024 * 1024


def read_file_in_chunks(path: Path):
    with open(path, "rb") as f:
        while chunk := f.read(CHUNK_SIZE):
            yield chunk


@app.get("/large-files/{filename}")
def stream_large_file(filename: str):
    file_path = (FILES_DIR / filename).resolve()
    if not file_path.is_relative_to(FILES_DIR) or not file_path.is_file():
        raise HTTPException(status_code=404, detail="File not found")
    return StreamingResponse(
        read_file_in_chunks(file_path),
        media_type="application/octet-stream",
        headers={
            "Content-Disposition": f'attachment; filename="{file_path.name}"',
            "Content-Length": str(file_path.stat().st_size),
        },
    )

```

Without the `is_relative_to` check anyone could read any file the server process can open. Never build a file path from user input without this kind of check.

---

## 7. Libraries & Ecosystem

- Starlette provides StreamingResponse and FileResponse. FileResponse reads in 64 KB chunks and supports Range requests out of the box.
- Python file objects support `read(n)` and `seek(offset)` which is all you need for chunks and ranges.
- aiofiles or anyio can read files asynchronously if you prefer an async generator.
- CDNs and object storage services such as Amazon S3 handle range requests natively for very large media files.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps memory use constant regardless of file size which matters under many parallel downloads.
- Range support enables resumable downloads and video seeking.
- Works for files far too large to load into memory at once.

### 8.2 Limitations

- Manual range handling adds real complexity compared to FileResponse which already does it.
- Each download still keeps one worker thread and one connection busy until the transfer ends.
- Serving very large files at scale is usually better offloaded to a CDN or object storage than routed through the application server.

### 8.3 Alternatives to consider

For massive scale file or video serving put the files in object storage behind a CDN. Your API only checks who is allowed to download and returns a short lived signed URL. For protected files on your own servers Nginx can serve the bytes through its X-Accel-Redirect feature after FastAPI approves the request.

---

## 9. Best Practices

- Use FileResponse for files on disk. It already streams and handles Range requests.
- Use StreamingResponse with a chunk generator only when you transform data on the fly or read from a non file source.
- Always resolve the requested path and confirm it stays inside the allowed folder.
- Set Content-Length when you know the size so clients can show progress.
- A chunk size between 64 KB and 1 MB is a sensible range. Bigger chunks mean fewer reads but more memory per download.

---

## 10. Real Company Usage

Video platforms and browsers rely on HTTP range requests for seeking. The HTML5 video element sends Range headers on its own.

Object storage services such as Amazon S3 and Google Cloud Storage support Range GET requests and their SDKs use them for parallel and resumable downloads of large objects.

Many production systems keep large file transfer out of the application server. The API checks access and then hands the client a CDN or signed storage URL.

---

## 11. Hands-on Project

Build a resumable download endpoint by hand so you see exactly what FileResponse does for you. It supports a full download and single byte ranges and it returns 416 for an impossible range. The test at the bottom downloads a 1 MB file in two halves and checks that joining them gives the original file.

```python
import re
from pathlib import Path

from fastapi import FastAPI, Header, HTTPException
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

FILES_DIR = Path("files").resolve()
CHUNK_SIZE = 64 * 1024


def read_range(path: Path, start: int, end: int):
    with open(path, "rb") as f:
        f.seek(start)
        remaining = end - start + 1
        while remaining > 0:
            chunk = f.read(min(CHUNK_SIZE, remaining))
            if not chunk:
                break
            remaining -= len(chunk)
            yield chunk


@app.get("/downloads/{filename}")
def download(filename: str, range_header: str | None = Header(default=None, alias="Range")):
    path = (FILES_DIR / filename).resolve()
    if not path.is_relative_to(FILES_DIR) or not path.is_file():
        raise HTTPException(status_code=404, detail="File not found")
    size = path.stat().st_size

    if range_header is None:
        return StreamingResponse(
            read_range(path, 0, size - 1),
            media_type="application/octet-stream",
            headers={"Accept-Ranges": "bytes", "Content-Length": str(size)},
        )

    match = re.fullmatch(r"bytes=(\d+)-(\d*)", range_header)
    if not match:
        raise HTTPException(status_code=416, headers={"Content-Range": f"bytes */{size}"})
    start = int(match.group(1))
    end = int(match.group(2)) if match.group(2) else size - 1
    end = min(end, size - 1)
    if start > end:
        raise HTTPException(status_code=416, headers={"Content-Range": f"bytes */{size}"})

    return StreamingResponse(
        read_range(path, start, end),
        status_code=206,
        media_type="application/octet-stream",
        headers={
            "Accept-Ranges": "bytes",
            "Content-Range": f"bytes {start}-{end}/{size}",
            "Content-Length": str(end - start + 1),
        },
    )


FILES_DIR.mkdir(exist_ok=True)
(FILES_DIR / "dataset.csv").write_bytes(b"0123456789" * 100_000)

client = TestClient(app)
full = client.get("/downloads/dataset.csv")
print(full.status_code, len(full.content))

first_part = client.get("/downloads/dataset.csv", headers={"Range": "bytes=0-499999"})
rest = client.get("/downloads/dataset.csv", headers={"Range": "bytes=500000-"})
print(first_part.status_code, first_part.headers["content-range"])
print(rest.status_code, rest.headers["content-range"])
print(first_part.content + rest.content == full.content)

print(client.get("/downloads/dataset.csv", headers={"Range": "bytes=2000000-"}).status_code)

```

Output:

```text
200 1000000
206 bytes 0-499999/1000000
206 bytes 500000-999999/1000000
True
416
```

Next run it with uvicorn and place a file of a few hundred megabytes in the files folder. Download it with `curl -o out.bin` and stop it halfway. Then resume with `curl -C - -o out.bin` and watch the server memory stay flat in Activity Monitor or `htop`.

---

## 12. Production Tips & Debugging

- If memory spikes during large downloads check whether something calls `f.read()` with no size and loads the whole file.
- If video seeking does not work check the response for `Accept-Ranges: bytes` and confirm range requests return 206 and not 200.
- If downloads finish but the file is corrupt make sure the file was opened in binary mode with `rb`.
- Consider a CDN for high traffic large file serving instead of routing every byte through the application.

> **Common mistake**
> 
> Reading an entire large file with a single `read()` call and then passing it to StreamingResponse. The response streams but the memory problem is still there because the whole file was already loaded.

---

## 13. Summary

Chunked reading keeps memory use constant when streaming large files and range requests enable resumable downloads and video seeking.

- FileResponse already streams in chunks and handles Range requests for files on disk.
- StreamingResponse with a chunk generator fits data you transform on the way out or read from a non file source.
- Always validate the requested path so users cannot read files outside the allowed folder.
- The next topic covers Static Files which serves a whole folder of assets directly.

