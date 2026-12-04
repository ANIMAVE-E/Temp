# Multipart Forms

*AI Engineer › FastAPI › Form Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/multipart-forms

The previous topic covered simple URL-encoded forms. This topic covers multipart forms. This is the encoding a form must use as soon as it sends a file. In HTML you ask for it yourself with enctype="multipart/form-data" on the form tag.

It is the same encoding used for file uploads in the earlier File Handling module. A file cannot be represented in plain URL-encoded text so each field travels as its own part of the body instead.

![multipart/form-data handling text and files together the same encoding file uploads use](../images/multipart-forms/1786056536189-767561831.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built a profile edit form with a bio text field and a file input for a profile picture. The bio arrived fine but the endpoint kept rejecting the picture with a 422 error. The form tag had method post but no enctype attribute. So the browser sent URL-encoded data and the picture field contained only its file name as plain text. Adding enctype="multipart/form-data" to the form and reading the picture with UploadFile next to Form for the text fields fixed it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Plain URL-encoded forms cannot carry binary file content. Any form that sends a file needs a different encoding and if the frontend forgets to ask for it the upload silently degrades to a file name.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding multipart encoding explains why file uploads and form text fields can coexist in one request.

---

## 2. Core Concepts

### 2.1 Why multipart exists

URL-encoded forms turn everything into one line of text key=value pairs. They cannot hold binary file content. Multipart solves that by splitting the body into separate parts divided by a boundary string. Each part has its own small header with the field name and for a file also the filename and Content-Type.

### 2.2 Browsers need enctype

A browser does not switch to multipart on its own. An HTML form uses URL encoding unless the form tag says enctype="multipart/form-data" and uses method post. Without it a form with a file input sends only the selected file name as text. In JavaScript the rule is different. Passing a FormData object as the body of fetch always sends multipart and the browser writes the boundary into the Content-Type header for you.

### 2.3 Text and files together

A multipart request holds both plain text fields read with Form and file fields read with UploadFile in the same body. Form parameters work with both encodings so the same text field declaration accepts URL-encoded and multipart requests.

### 2.4 The same underlying parser

FastAPI uses python-multipart to parse both kinds of form body. Plain multipart forms and pure file uploads are the same encoding so one installed package covers this whole module.

| Form Content | Encoding |
|---|---|
| Text fields only (default form tag) | application/x-www-form-urlencoded |
| Text fields plus files with enctype set | multipart/form-data |
| JavaScript fetch with a FormData body | multipart/form-data (boundary added by the browser) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a multipart form**
> 
> - An HTML form includes at least one file input.
> - The form tag sets method="post" and enctype="multipart/form-data".
> - The browser sends each field as a separate part divided by a boundary.
> - Declare text fields as Form parameters and file fields as UploadFile.
> - FastAPI parses both from the same request body.

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

URL-encoded forms handle text fields only while multipart handles both text and file content together in one body.

![URL-encoded handling text fields only multipart handling text fields plus files together](../images/multipart-forms/1786056538182-345459020.png)

---

## 5. Examples

### 5.1 A simple example

Building two requests with httpx and printing their raw bodies. The first has only text so it is URL encoded. The second includes a file so it becomes multipart. A fixed boundary is passed here only to make the output stable. Normally the client generates a random one.

```python
import httpx

form_only = httpx.Request(
    "POST", "http://example.com/profile",
    data={"bio": "Backend dev from Pune"},
)
print(form_only.headers["content-type"])
print(form_only.read().decode())
print()

with_file = httpx.Request(
    "POST", "http://example.com/profile",
    headers={"Content-Type": "multipart/form-data; boundary=XyZ123"},
    data={"bio": "Backend dev from Pune"},
    files={"avatar": ("me.png", b"PNGDATA", "image/png")},
)
print(with_file.headers["content-type"])
print(with_file.read().decode())

# Output:
# application/x-www-form-urlencoded
# bio=Backend+dev+from+Pune
#
# multipart/form-data; boundary=XyZ123
# --XyZ123
# Content-Disposition: form-data; name="bio"
#
# Backend dev from Pune
# --XyZ123
# Content-Disposition: form-data; name="avatar"; filename="me.png"
# Content-Type: image/png
#
# PNGDATA
# --XyZ123--
```

### 5.2 A slightly bigger example

Calling the profile endpoint with a real multipart request and then with a URL-encoded request where avatar is just a file name. The second call is exactly what a browser sends when the form tag is missing enctype.

```python
from fastapi import FastAPI, File, Form, UploadFile
from fastapi.testclient import TestClient

app = FastAPI()


@app.post("/profile")
async def update_profile(
    bio: str = Form(...),
    website: str = Form(default=""),
    avatar: UploadFile = File(...),
):
    contents = await avatar.read()
    return {"bio": bio, "website": website, "avatar": avatar.filename, "avatar_size": len(contents)}


client = TestClient(app)

good = client.post(
    "/profile",
    data={"bio": "Backend dev from Pune"},
    files={"avatar": ("me.png", b"0123456789", "image/png")},
)
print(good.status_code, good.json())

no_enctype = client.post("/profile", data={"bio": "Backend dev from Pune", "avatar": "me.png"})
print(no_enctype.status_code, no_enctype.json()["detail"][0]["loc"], no_enctype.json()["detail"][0]["msg"])

# Output:
# 200 {'bio': 'Backend dev from Pune', 'website': '', 'avatar': 'me.png', 'avatar_size': 10}
# 422 ['body', 'avatar'] Value error, Expected UploadFile, received: <class 'str'>
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support ticket form worked perfectly when the backend team tested it with curl -F but attachments failed from the browser. The HTML form had no enctype so the attachment arrived as its file name. A second bug appeared after they moved to JavaScript. A developer set the Content-Type header to multipart/form-data by hand on a fetch call with a FormData body. That header had no boundary so the server could not split the parts. Adding enctype to the form and removing the hand written header fixed both problems.

---

## 6. Code Implementation

A profile edit endpoint reading both text fields and a file from one multipart request.

```python
from fastapi import FastAPI, Form, UploadFile, File

app = FastAPI()

@app.post("/profile")
async def update_profile(
    bio: str = Form(...),
    website: str = Form(default=""),
    avatar: UploadFile = File(...),
):
    contents = await avatar.read()
    return {"bio": bio, "website": website, "avatar": avatar.filename, "avatar_size": len(contents)}

# The matching HTML form needs enctype or the file never arrives:
# <form method="post" action="/profile" enctype="multipart/form-data">
#   <textarea name="bio"></textarea>
#   <input name="website">
#   <input name="avatar" type="file">
#   <button type="submit">Save</button>
# </form>
```

---

## 7. Libraries & Ecosystem

- python-multipart the shared package parsing both plain multipart forms and file uploads.
- Starlette providing the request.form() parsing that FastAPI Form and File build on.
- The browser FormData API which always sends multipart and sets the boundary itself.
- curl -F and httpx files= which build multipart requests for testing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a single form submission carry both text fields and files together.
- Each part keeps its own filename and Content-Type so the server knows what it received.
- FastAPI reads both kinds of fields from the same request with familiar Form and File syntax.

### 8.2 Limitations

- Slightly more overhead to parse than plain URL-encoded text-only forms.
- Cannot combine multipart form fields with a plain JSON Body in the same endpoint.
- Forgetting enctype on the form or adding a hand written Content-Type in JavaScript breaks uploads in ways that look confusing at first.

### 8.3 Alternatives to consider

For a JavaScript client that does not use an HTML form element you can send JSON for the text data and upload the file in a separate request. For large files many apps upload straight to object storage through a presigned URL and send only the stored file key to the API.

---

## 9. Best Practices

- Always set method="post" and enctype="multipart/form-data" on any HTML form with a file input.
- In JavaScript pass a FormData object to fetch and never set the Content-Type header yourself.
- Combine Form and File parameters on the same endpoint for mixed submissions.
- Test multipart endpoints with both an actual HTML form and a tool sending raw multipart data such as curl -F.

---

## 10. Real Company Usage

Profile and content editing forms combining text and an image upload commonly rely on multipart encoding.

Document submission forms pairing metadata fields with an attached file use this exact pattern.

Support ticket systems letting users attach a file alongside their message description use multipart forms naturally.

---

## 11. Hands-on Project

Here is a working profile update endpoint combining text fields and a file upload in one multipart request.

```python
from fastapi import FastAPI, Form, UploadFile, File

app = FastAPI()

@app.post("/profile")
async def update_profile(
    bio: str = Form(...),
    website: str = Form(default=""),
    avatar: UploadFile = File(...),
):
    contents = await avatar.read()
    return {"bio": bio, "website": website, "avatar": avatar.filename, "avatar_size": len(contents)}

# Run with: uvicorn main:app --reload
# curl -F "bio=Backend dev from Pune" -F "avatar=@photo.png" http://127.0.0.1:8000/profile
#
# The matching HTML form needs enctype or the file never arrives:
# <form method="post" action="/profile" enctype="multipart/form-data">
#   <textarea name="bio"></textarea>
#   <input name="website">
#   <input name="avatar" type="file">
#   <button type="submit">Save</button>
# </form>
```

Run the app and send the curl command with any small image. Both the bio and the avatar size come back. Then build a tiny HTML page with the form shown in the comment. Remove the enctype attribute and submit again. You will see the 422 error because the avatar arrives as text.

---

## 12. Production Tips & Debugging

- If a file field fails with Expected UploadFile received str check the form tag for enctype="multipart/form-data".
- If the server cannot parse a multipart body sent from JavaScript check whether someone set Content-Type by hand without a boundary.
- Remember multipart and JSON Body cannot combine on the same endpoint.
- Keep python-multipart installed and up to date since both Form and File depend on it.

> **Common mistake**
> 
> Adding a file input to an HTML form and assuming the browser will switch to multipart by itself. Without enctype="multipart/form-data" the browser sends only the file name as text and the upload fails.

---

## 13. Summary

Multipart encoding carries text fields and files in one request body as separate parts. An HTML form uses it only when enctype="multipart/form-data" is set while a JavaScript FormData body uses it automatically.

- It is the same encoding underlying pure file uploads from the earlier module.
- Form and File parameters combine naturally to read both kinds of fields.
- The next topic covers Form + File Upload directly building a complete example combining both.

