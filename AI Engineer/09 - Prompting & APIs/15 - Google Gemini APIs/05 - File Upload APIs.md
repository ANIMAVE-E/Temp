# File Upload APIs

*AI Engineer › Prompting & APIs › Google Gemini APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/file-upload-apis

The previous lesson covered structured outputs getting a reply in a defined format. This lesson covers file upload APIs a practical concern for working with large files: uploading a file once and referencing it in many later requests.

![A large file like a video or document stored by the file upload API which returns a file reference reused across many requests without re-uploading](../images/file-upload-apis/1785912688448-171782944.png)

*This is exactly what file upload APIs provide: uploading a large file once and reusing a reference to it across many requests.*

---

## 1. Introduction

### 1.1 What is it?

The Gemini Files API lets you upload a large file such as a video or a PDF or an audio recording once. It returns a File object with a name and a uri. You then put that file in the contents of as many generate_content calls as you like instead of sending the bytes again each time.

### 1.2 Why does it exist?

The Files API exists because inline data has a request size limit and a long video or a big PDF does not fit. Even for files that fit inline sending the same bytes again with every question wastes bandwidth and time. Videos also need server side processing before Gemini can use them and the Files API does that once.

### 1.3 Why should you learn it?

This connects directly to multimodal inputs covered earlier in this module since the file upload API is often the practical way to include a large image video or document in a multimodal request.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Uploading a document to a shared drive once then linking to it repeatedly is far more efficient than emailing the whole file every time. The file upload API works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to ask Gemini several different questions about the same large video file. Re-sending the video with every request was slow and wasteful. Uploading it once through the file upload API and reusing the reference solved this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Structured outputs covered in the previous lesson shape how a reply is formatted. File upload APIs instead address a different concern: efficiently working with large files across multiple requests.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| client.files.upload | Uploads a local file and returns a File object |
| File name | An id such as files/abc123 used with files.get and files.delete |
| File uri | The address used to reference the file in a request with types.Part.from_uri |
| File state | PROCESSING while Google prepares it and ACTIVE when ready or FAILED on error |
| Expiration | Uploaded files are deleted automatically after 48 hours |
| Inline content | File data sent directly within a request rather than uploaded separately |

### 3.2 Fundamental principles

Inline content sends file data in every request. The Files API uploads the file once and references it afterwards. One point is easy to miss. Reusing a file saves upload time but not tokens. Every request that includes the file is still billed for the file's tokens. When the same large file is used in many requests context caching is the tool that cuts that token cost.

![Inline content sending file data directly in every single request compared with the file upload API uploading a file once and referencing it by ID afterward](../images/file-upload-apis/1785912690710-161435378.png)

*This comparison shows exactly what makes the file upload API efficient: one upload reused across many requests.*

### 3.3 Important components

- The upload call client.files.upload which accepts a path or an open file and an optional UploadFileConfig with display_name and mime_type.
- The File object returned with name and uri and mime_type and size_bytes and state and expiration_time.
- Management calls client.files.get and client.files.list and client.files.delete.
- Requests that include the File object or a Part built from its uri instead of the raw bytes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Upload a large file to the file upload endpoint.
> - Receive a file reference identifying the uploaded file.
> - Include the file reference in later requests.
> - Gemini processes the referenced file without re-uploading it.

### 4.2 Internal processing

When you upload a file the SDK sends it to Google with a resumable upload. Images and PDFs are usually ACTIVE right away. Videos start as PROCESSING while Google extracts frames and audio. If you use a file before it is ACTIVE the request fails so your code must poll client.files.get until the state changes.

Once ACTIVE the file sits in your project's storage for 48 hours. Files are tied to the API key's project. They are not public and other projects cannot use them. Under the Gemini Developer API a single file can be up to 2 GB and a project can hold up to 20 GB. Storage itself is free. You pay only for the tokens when a file is used in a request.

![Uploading a large file to the file upload endpoint receiving a file reference including the reference in later requests Gemini processing the referenced file without re-uploading it](../images/file-upload-apis/1785912692420-879361378.png)

*This flow is exactly the practical process behind efficiently reusing an uploaded file across many requests.*

### 4.3 Data flow

Data flows in two stages. First the file bytes go up once and a File object comes back. Your app stores its name and uri and expiration_time. Then every later request carries only the small reference plus your question. Google loads the stored file and turns it into tokens for that request and the reply comes back as usual.

![Reasons to use the file upload API including avoiding re-sending large files with every request supporting larger files than inline content allows and letting one uploaded file be reused across many requests](../images/file-upload-apis/1785912694127-724115901.png)

*Recognizing these benefits together is exactly what a developer needs to decide when the file upload API is the right choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application working with large or frequently reused files uploads a file once to the file upload endpoint. The provider stores the file and returns a reusable reference and the application includes that reference in every relevant request.

![An application working with large or frequently reused files file uploaded once to the file upload endpoint provider storing the file and returning a reusable reference application including the reference in every relevant request](../images/file-upload-apis/1785912695837-77225839.png)

*This end-to-end view is exactly how the file upload API fits into a real application working with large reusable files.*

### 5.2 Component interaction

- The previous lesson covered structured outputs. A common pattern is to upload a PDF with the Files API and ask for a structured JSON summary of it.
- This connects directly to multimodal inputs covered earlier in this module since an uploaded file is just another part in the contents list.
- It also connects to the batch API covered in the OpenAI APIs module as a related pattern for handling large jobs.
- The next lesson covers embeddings converting text into numeric vectors with Gemini.

### 5.3 Scalability considerations

Uploaded files are deleted after 48 hours. An application that needs a file for longer must keep the original in its own storage such as S3 and upload again when the old copy expires. Track the project storage quota when many users upload large media at the same time.

### 5.4 Where it fits in production

Production applications use the file upload API for tasks like analyzing a large video referencing a shared document across multiple questions or processing large datasets.

---

## 6. Examples

### 6.1 Beginner example

Upload a training video and wait until it is ready. Then ask two questions using the same File object and delete it at the end. This needs the google-genai package and a GEMINI_API_KEY.

```python
import time

from google import genai

client = genai.Client()

video = client.files.upload(file="training_video.mp4")
print(video.name, video.state)

while video.state.name == "PROCESSING":
    time.sleep(5)
    video = client.files.get(name=video.name)

if video.state.name == "FAILED":
    raise RuntimeError(f"Processing failed for {video.name}")

for question in [
    "Summarise this training video in five bullet points.",
    "At what timestamps does the trainer talk about safety gear?",
]:
    response = client.models.generate_content(
        model="gemini-flash-latest",
        contents=[video, question],
    )
    print(response.text)

client.files.delete(name=video.name)

```

### 6.2 Intermediate example

Upload a PDF with a display name and list your stored files. Then reference the file through its uri. This form is useful when you saved only the uri and mime_type in your database.

```python
from google import genai
from google.genai import types

client = genai.Client()

doc = client.files.upload(
    file="policy_handbook.pdf",
    config=types.UploadFileConfig(display_name="HR policy 2026", mime_type="application/pdf"),
)
print(doc.name, doc.uri, doc.expiration_time)

for f in client.files.list():
    print(f.name, f.display_name, f.size_bytes, f.state)

part = types.Part.from_uri(file_uri=doc.uri, mime_type=doc.mime_type)
response = client.models.generate_content(
    model="gemini-flash-latest",
    contents=[part, "How many days of earned leave does an employee get per year?"],
)
print(response.text)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A media review tool uploads a long training video once through the file upload API then lets reviewers ask many different questions about specific moments in the video without re-uploading it each time.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs offline. It keeps a registry of uploaded files keyed by the SHA-256 hash of the content. It reuses a file while it has more than an hour left and uploads again when it is close to expiry. A fake uploader returns real google-genai File objects so you can test the logic without an API key.

```python
import hashlib
from datetime import datetime, timedelta, timezone

from google.genai import types

SAFETY_MARGIN = timedelta(hours=1)


class FileRegistry:
    def __init__(self, uploader):
        self.uploader = uploader
        self.by_hash: dict[str, types.File] = {}

    def get_or_upload(self, data: bytes, mime_type: str, now: datetime) -> types.File:
        digest = hashlib.sha256(data).hexdigest()
        cached = self.by_hash.get(digest)
        if cached and cached.expiration_time - now > SAFETY_MARGIN:
            print(f"reuse  {cached.name} (expires in {cached.expiration_time - now})")
            return cached
        uploaded = self.uploader(data, mime_type, now)
        print(f"upload {uploaded.name}")
        self.by_hash[digest] = uploaded
        return uploaded


counter = 0


def fake_upload(data: bytes, mime_type: str, now: datetime) -> types.File:
    global counter
    counter += 1
    return types.File(
        name=f"files/demo{counter}",
        mime_type=mime_type,
        size_bytes=len(data),
        expiration_time=now + timedelta(hours=48),
        state=types.FileState.ACTIVE,
    )


registry = FileRegistry(fake_upload)
video = b"pretend this is a 300 MB training video"
start = datetime(2026, 12, 1, 9, 0, tzinfo=timezone.utc)

registry.get_or_upload(video, "video/mp4", start)
registry.get_or_upload(video, "video/mp4", start + timedelta(hours=5))
registry.get_or_upload(video, "video/mp4", start + timedelta(hours=47, minutes=30))

```

### 7.2 Code explanation

Running it prints:

```text
upload files/demo1
reuse  files/demo1 (expires in 1 day, 19:00:00)
upload files/demo2
```

- The SHA-256 hash identifies the content so the same video uploaded under two file names is still recognised.
- At 9 AM the video is uploaded. Five hours later it is reused because 43 hours remain.
- At 47 hours 30 minutes less than an hour remains so the registry uploads a fresh copy instead of risking a failed request.
- In production swap fake_upload for a function that calls client.files.upload and store the registry in a database.

### 7.3 Best coding practices

- Store the file name and uri and expiration_time after upload so they can be reused.
- Poll the state until ACTIVE before using a video.
- Delete files you no longer need with client.files.delete instead of waiting 48 hours.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The google-genai Python SDK with client.files.upload and get and list and delete. It replaced the deprecated google-generativeai package.
- Your own storage such as S3 or Google Cloud Storage to keep the original file after the 48 hour copy expires.

### 8.2 Frameworks

Vertex AI works differently. There you usually reference files in Google Cloud Storage with gs:// URIs instead of using the Files API. LangChain and LlamaIndex Gemini integrations can pass uploaded file references into a chain.

### 8.3 Tools

Context caching in the Gemini API is the companion tool. Upload the file once and create a cache that contains it. Later requests that use the cache pay a lower rate for those cached tokens.

### 8.4 When to use each

Use inline bytes for small one off images. Use the Files API for large media or for any file you will ask several questions about. Add context caching on top when the same large file is used in many requests and token cost matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The file upload API avoids repeatedly sending the same large file with every request.
- It supports larger files than sending content directly inline would allow.

### 9.2 Drawbacks

- Uploaded files expire after 48 hours and must be uploaded again after that.
- The upload step adds an extra request and video processing can take some time.
- Each request still pays for the file's tokens even though the file is not uploaded again.

### 9.3 Trade-offs

The file upload API trades an extra upload step for significant efficiency when a file is large or reused across multiple requests.

### 9.4 Common mistakes

- Not tracking file expiration leading to failed requests referencing an expired file.
- Using a video before its state becomes ACTIVE.
- Assuming the Files API cuts token cost. It cuts upload time only.
- Uploading a small file that would have been simpler to send inline.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses the file upload API for large or reused files and tracks file references and their expiration carefully.

### 10.2 Optimization techniques

Reuse a single uploaded file's reference across every request that needs it rather than uploading it again unnecessarily.

### 10.3 Performance recommendations

Upload again before a file expires if your application needs it over a long period. Start uploads as soon as the user selects a file so video processing finishes while they type their question.

---

## 11. Real Company Usage

### 11.1 Google

Google AI Studio uses the same Files API when you attach a large video or PDF to a prompt and the Gemini API documentation recommends it for any request larger than the inline limit.

### 11.2 Video review tools

Training and compliance teams upload long recorded sessions once and ask many questions about specific moments.

### 11.3 Document question answering

Legal and HR assistants upload long PDFs once and answer a series of questions from employees in the same session.

### 11.4 Podcast and meeting tools

Audio products upload hour long recordings once to create a transcript and then a summary and then show notes.

### 11.5 Education platforms

Learning apps upload lecture videos once and generate chapters and quiz questions from the same file.

### 11.6 Data teams

Analysts upload large CSV or PDF reports and run several analysis prompts against the same file.

### 11.7 Production architecture

A typical production architecture keeps the original file in its own storage. It uploads to the Files API once per 48 hour window and tracks name and uri and expiry in a database. It adds context caching when the same file serves many requests.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a PDF question tool. It uploads a PDF once and answers several questions about it. It re-uploads automatically when the stored copy is close to expiry.

### 12.2 Step-by-step implementation

1. Write a registry like the one in section 7 that maps a content hash to the uploaded File object.
2. Upload a PDF with client.files.upload and save its name and uri and expiration_time.
3. Ask three different questions using the same file reference.
4. List your files with client.files.list and then delete the PDF.
5. Discuss how you would handle an expired file reference.

### 12.3 Production-ready approach

A production-ready approach tracks file references and expiration re-uploads proactively when needed and reuses references efficiently across requests.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a request failing because it references a file that has already expired. Another is a failed request because a video was still PROCESSING when it was used.

### 13.2 Debugging techniques

When a file request fails call client.files.get with the file name. Check that the file still exists and that its state is ACTIVE and that its expiration_time is in the future.

### 13.3 Monitoring

Monitor file upload volume and failed requests due to expired references especially for applications working with long-lived files.

### 13.4 Logging

Log file uploads and their references supporting debugging of requests that fail to find a valid file.

### 13.5 Security

Handle uploaded files that may contain sensitive content with the same privacy care applied to other sensitive user data.

### 13.6 Cost optimization

Reuse an uploaded file's reference instead of uploading it again. Remember that the file's tokens are billed in every request that uses it. Use context caching when one large file is used many times. Trim videos to the part that matters before upload.

---

## 14. Summary

### 14.1 Key takeaways

- The Files API uploads a large file once and returns a File object you reuse in many requests.
- Videos must reach the ACTIVE state before use.
- Files are deleted after 48 hours and storage is free but tokens are billed each time a file is used.
- Context caching is the tool for cutting the token cost of a reused file.

### 14.2 Important points to remember

- Reuse file references across every relevant request.
- Track file expiration and re-upload proactively when needed.
- The next lesson covers embeddings converting text into numeric vectors with Gemini.

### 14.3 Quick revision

The file upload API lets you upload a large file once and reuse its reference across many requests avoiding repeated uploads. The next lesson covers embeddings converting text into numeric vectors with Gemini.

