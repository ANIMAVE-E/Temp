# Multipart Requests

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-multipart-requests

*A Multipart Request lets a single HTTP request carry a mix of regular form fields and binary file content. This is exactly what is needed whenever a client uploads a file alongside other data.*

![Multipart request as multipart form data mixing files and fields](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222240268-316106664.png)

---

## 1. What is a Multipart Request?

A Multipart Request is an HTTP request with the content type multipart/form-data. The body is split into distinct parts each with its own headers separated by a boundary marker.

Each part can be a plain text field or binary file content. This is what makes multipart the standard format for any request that needs to send a file such as a profile picture or a document.

Spring MVC parses multipart requests automatically once multipart support is enabled. It exposes files as MultipartFile parameters in your controller methods.

> 💡 **Definition**
> 
> A Multipart Request is an HTTP request using multipart/form-data encoding allowing files and regular fields to be sent together in one request body.

---

## 2. Why Multipart Requests Matter

Plain JSON or form urlencoded bodies cannot carry raw binary file content efficiently. Multipart encoding solves that by isolating file content into its own clearly bounded part.

### What Multipart Requests give you

- A standard way to send files over HTTP alongside other form fields
- Support for one or multiple files in a single request
- Clear boundaries between parts avoiding ambiguity in binary content
- Built in support in Spring MVC through MultipartFile
- Compatibility with browser file input elements out of the box

---

## 3. Analogy: The Courier Package

Think of a Multipart Request like a courier package with multiple compartments. Each item a document a small box a note is packed separately inside the same parcel. Every compartment is clearly labeled so it can be unpacked correctly.

> 💡 **Analogy**
> 
> The parcel is the multipart request. Each labeled compartment is one part whether it holds a text field or an actual file.

![Multipart request analogy as a courier package with multiple compartments](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222240914-998939354.png)

---

## 4. Core Concepts

A few pieces make multipart handling work correctly in a Spring Boot application.

- MultipartFile represents one uploaded file's content and metadata
- Boundary separators mark where one part ends and the next begins
- Max file size settings prevent excessively large uploads
- Each part can carry its own headers including its own content type

![Multipart core concepts MultipartFile boundary separators max file size](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222241915-906692300.png)

---

## 5. How It Works

A client sends a request with Content-Type multipart/form-data. Its body contains one part per field or file each separated by a unique boundary string.

Spring's multipart resolver parses that body into individual parts. It binds file parts to MultipartFile parameters and plain text parts to regular request parameters in the controller method.

![Multipart body sent Spring resolves parts bound to file and fields](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222242757-475620321.png)

---

## 6. Architecture & Components

Spring Boot auto configures multipart support when the servlet container's multipart handling is enabled. This is the default in a typical web application.

- StandardServletMultipartResolver parses incoming multipart requests
- MultipartFile parameters receive uploaded file content in the controller
- MultipartProperties configures size limits and temporary storage location
- Regular @RequestParam parameters bind non file fields in the same request

---

## 7. Setup & Configuration

Multipart limits are configured through application.properties.

**properties**

```properties
spring.servlet.multipart.max-file-size=10MB
spring.servlet.multipart.max-request-size=25MB
spring.servlet.multipart.enabled=true
```

---

## 8. Basic Implementation

A controller method accepting a single uploaded file.

**java**

```java
@PostMapping("/upload")
public ResponseEntity<String> uploadFile(@RequestParam("file") MultipartFile file) { if (file.isEmpty()) { return ResponseEntity.badRequest().body("File is empty"); } fileStorageService.store(file); return ResponseEntity.ok("Uploaded: " + file.getOriginalFilename());
}
```

---

## 9. Advanced Concepts

A single request can carry multiple files bound as a List of MultipartFile. This is useful for batch uploads such as attaching several documents in one submission.

Multipart requests can also mix files with structured JSON data in one part though that requires a custom converter. Spring does not bind JSON parts to objects automatically the way it does plain text fields.

![One request carrying multiple files bound as a list of MultipartFile](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222243504-77107729.png)

---

## 10. Practical / Real-World Usage

Updating a user profile is a common real world case combining a plain text name field with an avatar image file in a single multipart request.

![Profile update combining a name field and an avatar file](../images/spring-boot-microservices-a-to-z-multipart-requests/1787222244297-512364973.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| MaxUploadSizeExceededException | File exceeds the configured max-file-size limit | Increase the limit or reject the file with a clear message |
| MultipartFile is always null | Content-Type not set to multipart/form-data by the client | Ensure the client sends a proper multipart form encoded request |
| Some fields missing from a mixed request | Field name in the request does not match the parameter name | Confirm the part name matches the RequestParam name exactly |
| Upload works locally but fails in production | Multipart storage location not writable in the deployed environment | Check temporary storage configuration and file system permissions |

> **Note**
> 
> Always check file.isEmpty() before processing an uploaded file. An empty part can still arrive as a non null MultipartFile with zero bytes.

---

## 12. Testing, Performance & Security

### Testing

Use MockMultipartFile in Spring's test support to simulate file uploads in controller tests without needing a real HTTP client.

### Performance

Large multipart requests can consume significant memory and disk during parsing. Set appropriate max size limits and consider streaming for very large files.

### Security

Always validate file type and size server side. Never trust the client declared content type and scan or restrict file extensions for anything user uploaded.

---

## 13. Best Practices

- Set sensible max-file-size and max-request-size limits explicitly
- Validate file type and size before storing an uploaded file
- Use MultipartFile for single files and List of MultipartFile for batches
- Store uploaded files outside the application's own deployment directory
- Return clear error messages when uploads fail validation

### Key Takeaway

1. Multipart requests carry files and fields together using multipart/form-data
2. MultipartFile represents an uploaded file's content and metadata
3. Spring Boot auto configures multipart support with configurable size limits
4. Always validate uploaded files since they are untrusted client input

