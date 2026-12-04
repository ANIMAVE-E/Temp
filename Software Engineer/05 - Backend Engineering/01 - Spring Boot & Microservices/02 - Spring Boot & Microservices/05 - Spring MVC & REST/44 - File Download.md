# File Download

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-file-download

*File Download is the reverse of File Upload. It streams a stored file back to a client with the correct headers so a browser or client saves it properly.*

![File download loading a resource setting headers and streaming to the client](../images/spring-boot-microservices-a-to-z-file-download/1787222176916-729623264.png)

---

## 1. What is File Download?

File Download is the process of a Spring Boot endpoint reading a stored file whether from disk a database or cloud storage. It then streams the bytes back to the client as the HTTP response body.

Getting the response headers right matters as much as sending the correct bytes. The Content-Type and Content-Disposition headers tell the client how to treat the incoming data.

Spring provides the Resource abstraction and ResponseEntity to make streaming a file back a matter of a few clean lines without manually managing input and output streams.

> 💡 **Definition**
> 
> File Download is the process of streaming a stored file's content back to a client as an HTTP response with headers describing how the client should handle it.

---

## 2. Why File Download Matters

Getting headers wrong turns a download into a broken experience. Files can open inline when they should download show wrong filenames or arrive corrupted for large files.

### What correct File Download support gives you

- Correct browser behavior prompting a save dialog when appropriate
- Accurate filenames preserved for the downloaded file
- Efficient streaming instead of loading entire files into memory
- Support for large files through partial content and range requests
- A consistent way to serve files regardless of where they are stored

---

## 3. Analogy: The Vending Machine

Think of File Download like a vending machine. You select an item the machine locates it internally and dispenses exactly that item to you correctly labeled and ready to use.

> 💡 **Analogy**
> 
> Selecting the item is the download request. Locating it is the storage lookup and dispensing it correctly labeled is setting the right response headers.

![File download analogy as a vending machine dispensing a selected item](../images/spring-boot-microservices-a-to-z-file-download/1787222177666-13962258.png)

---

## 4. Core Concepts

A handful of Spring pieces and HTTP headers make correct file downloads possible.

- Resource is Spring's abstraction over a readable byte source
- Content-Disposition header controls inline display versus download
- Content-Type header tells the client what kind of file this is
- Content-Length header lets the client show accurate progress

![File download core concepts Resource Content-Disposition Content-Type](../images/spring-boot-microservices-a-to-z-file-download/1787222178298-765163717.png)

---

## 5. How It Works

A client sends a GET request for a specific file typically identified by an id or path in the URL.

The server locates the corresponding file wraps it as a Resource and streams it back inside a ResponseEntity with the correct Content-Type and Content-Disposition headers set.

![Client GET request file located streamed as a Resource](../images/spring-boot-microservices-a-to-z-file-download/1787222178951-952453041.png)

---

## 6. Architecture & Components

File download endpoints typically delegate storage lookup to the same storage service used for uploads. This keeps upload and download logic symmetric.

- Controller receives the download request and resolves an identifier
- A storage service loads the actual file content as a Resource
- Response headers are set based on file metadata name and type
- ResponseEntity streams the resource back as the response body

---

## 7. Setup & Configuration

No special dependency is required beyond the standard web starter. Resource and ResponseEntity are part of core Spring.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A download endpoint that loads a file and streams it back with correct headers.

**java**

```java
@GetMapping("/files/{filename}")
public ResponseEntity<Resource> download(@PathVariable String filename) throws IOException { Path path = Paths.get(uploadDir).resolve(filename); Resource resource = new UrlResource(path.toUri()); return ResponseEntity.ok().contentType(MediaType.APPLICATION_OCTET_STREAM).header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"").body(resource);
}
```

---

## 9. Advanced Concepts

Large files especially video benefit from supporting Range requests. This lets clients request partial content and enables features like seeking or resumable downloads returned with a 206 Partial Content status.

For files generated on demand such as a report or invoice the download endpoint can generate the content in memory or as a stream without ever writing it to disk first.

![Large file with a range header returning partial content 206](../images/spring-boot-microservices-a-to-z-file-download/1787222179568-108583709.png)

---

## 10. Practical / Real-World Usage

Downloading a generated invoice PDF is a common real world case. The file is created on the fly and streamed back with a meaningful filename so the client's browser saves it correctly.

![Invoice PDF generated filename set correctly downloaded by the client](../images/spring-boot-microservices-a-to-z-file-download/1787222180230-339198559.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| File opens inline instead of downloading | Content-Disposition set to inline or missing entirely | Set Content-Disposition to attachment with the correct filename |
| Downloaded file is corrupted | File loaded fully into memory incorrectly or stream closed early | Stream the resource directly instead of manual byte handling |
| 404 for a file that exists | Path resolution mismatch between stored path and requested path | Verify the resolved file path matches exactly where it was stored |
| Large video cannot be seeked | Range requests not supported by the endpoint | Implement partial content support returning 206 for range requests |

> **Note**
> 
> Always set Content-Disposition explicitly. Relying on default browser behavior for file handling is inconsistent across browsers and file types.

---

## 12. Testing, Performance & Security

### Testing

Test that the response has the expected Content-Type and Content-Disposition headers. Confirm the returned bytes exactly match the original stored file.

### Performance

Stream file content directly from storage to the response rather than reading a whole file into memory first. This is especially critical for large files.

### Security

Validate that the requested filename or id cannot be manipulated to access files outside the intended storage directory. This is a classic path traversal vulnerability.

---

## 13. Best Practices

- Always set Content-Disposition explicitly for downloadable files
- Stream file content rather than loading it entirely into memory
- Validate file identifiers to prevent path traversal attacks
- Support range requests for large files like video or audio
- Preserve the original meaningful filename in the download

### Key Takeaway

1. File Download streams stored content back with the correct headers
2. Resource and ResponseEntity make streaming clean and efficient
3. Content-Disposition controls whether a file downloads or displays inline
4. Always guard against path traversal when resolving requested files

