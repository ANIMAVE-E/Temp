# Static Files

*AI Engineer › FastAPI › File Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/static-files

Writing a separate endpoint for every single file in a directory like a folder of CSS or image assets is impractical. StaticFiles mounts an entire directory serving every file inside it automatically.

This is the standard way to serve assets like stylesheets client-side scripts or user-uploaded images directly from a folder on disk.

![A whole directory mounted through StaticFiles every file inside served automatically](../images/static-files/1786056395865-504236446.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a small internal tool needed to serve a folder of uploaded user avatar images a growing changing set of files with no way to write a dedicated endpoint for each one in advance. Mounting the avatars directory with StaticFiles solved this in one line every file placed into that folder became automatically servable at a predictable URL.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A directory of many often changing files cannot be served through individual hand-written endpoints that approach does not scale as files are added or removed.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> StaticFiles mounts an entire directory in one line automatically serving every file inside it at a predictable URL path.

---

## 2. Core Concepts

### 2.1 Mounting a directory

app.mount with a StaticFiles instance maps a URL path prefix directly to a directory on disk serving every file inside it.

### 2.2 Automatic content type detection

StaticFiles guesses the Content-Type from the file extension using the Python mimetypes module. So style.css goes out as text/css and logo.png as image/png with no manual configuration. It also sends ETag and Last-Modified headers. A browser that already has the file can ask again with If-None-Match and gets a tiny 304 Not Modified reply instead of the whole file.

### 2.3 Directory structure maps to URL structure

A file at static/css/style.css on disk becomes accessible at /static/css/style.css when the static folder is mounted at /static. Everything below the mount prefix mirrors the folder structure exactly. Requests that try to climb out of the folder such as /static/../main.py are refused with a 404 so your source code next to the folder stays private.

### 2.4 Static files versus dynamic endpoints

StaticFiles fits static assets that anyone may download. Anything needing authentication or validation or per-request logic still needs a real dedicated endpoint such as the FileResponse download endpoint from the Download Files topic.

| Content Type | Serving Approach |
|---|---|
| CSS JS images static | StaticFiles mount |
| Content needing auth or logic | A dedicated endpoint |

### 2.5 Startup checks and the name argument

StaticFiles checks that the folder exists when it is created. A missing folder stops the app at startup with RuntimeError Directory 'static' does not exist. This is helpful because you find the mistake immediately instead of on the first 404.

The name argument registers the mount so you can build file URLs from code. app.url_path_for("static", path="css/style.css") returns /static/css/style.css and Jinja2 templates use the same url_for call. If you later move the mount to a different prefix every generated link follows automatically.

StaticFiles also accepts html=True. With that flag a request for a folder serves its index.html file which is handy for hosting a small built frontend from the same service.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow mounting static files**
> 
> - Place static assets in a dedicated directory on disk.
> - Mount that directory with StaticFiles at a chosen URL path prefix.
> - Every file inside becomes automatically accessible at its matching URL.
> - Add new files to the folder they become servable immediately no code changes needed.

![Writing one endpoint per file being tedious and repetitive a StaticFiles mount covering a whole directory in one line](../images/static-files/1786056398296-195854496.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

CSS and JS assets and user avatar images are two common real use cases for a StaticFiles mount.

![StaticFiles used for CSS and JS assets and for user avatar images](../images/static-files/1786056400002-223408525.png)

---

## 5. Examples

### 5.1 A simple example

Mounting a static directory of CSS files and fetching one through the FastAPI TestClient. The last line shows how the name argument lets you build the URL of a file instead of hard coding it.

```python
from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.testclient import TestClient

Path("static/css").mkdir(parents=True, exist_ok=True)
Path("static/css/style.css").write_text("body { color: navy; }")

app = FastAPI()
app.mount("/static", StaticFiles(directory="static"), name="static")

client = TestClient(app)
r = client.get("/static/css/style.css")
print(r.status_code, r.headers["content-type"])
print(r.text)
print(client.get("/static/css/missing.css").status_code)
print(app.url_path_for("static", path="css/style.css"))

# Output:
# 200 text/css; charset=utf-8
# body { color: navy; }
# 404
# /static/css/style.css
```

### 5.2 A slightly bigger example

Mounting a directory of user-uploaded avatar images. The upload endpoint saves each file under a safe generated name and every saved file becomes immediately accessible through the mount.

```python
import uuid
from pathlib import Path

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.staticfiles import StaticFiles
from fastapi.testclient import TestClient

AVATAR_DIR = Path("uploads/avatars")
AVATAR_DIR.mkdir(parents=True, exist_ok=True)

app = FastAPI()
app.mount("/avatars", StaticFiles(directory=AVATAR_DIR), name="avatars")

EXTENSIONS = {"image/png": ".png", "image/jpeg": ".jpg"}


@app.post("/users/{user_id}/avatar")
async def upload_avatar(user_id: int, file: UploadFile = File(...)):
    if file.content_type not in EXTENSIONS:
        raise HTTPException(status_code=400, detail="Only PNG or JPEG allowed")
    name = f"{user_id}-{uuid.uuid4().hex[:8]}{EXTENSIONS[file.content_type]}"
    (AVATAR_DIR / name).write_bytes(await file.read())
    return {"avatar_url": f"/avatars/{name}"}


client = TestClient(app)
r = client.post("/users/7/avatar", files={"file": ("me.png", b"fake png bytes", "image/png")})
url = r.json()["avatar_url"]
print(url.startswith("/avatars/7-"), url.endswith(".png"))
served = client.get(url)
print(served.status_code, served.headers["content-type"])

# Output:
# True True
# 200 image/png
```

The upload endpoint never trusts the original filename. A generated name avoids clashes when two users upload me.png and it stops names like ../../main.py from being written outside the folder.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal admin dashboard built with server-rendered HTML rather than a separate frontend framework mounted its CSS and JavaScript directory with StaticFiles keeping the entire application both API and static assets deployable as one single FastAPI service with no separate static hosting infrastructure needed.

---

## 6. Code Implementation

Mounting a static assets directory and an uploaded avatars directory.

```python
from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

Path("static/css").mkdir(parents=True, exist_ok=True)
Path("uploads/avatars").mkdir(parents=True, exist_ok=True)

app = FastAPI()

app.mount("/static", StaticFiles(directory="static"), name="static")
app.mount("/avatars", StaticFiles(directory="uploads/avatars"), name="avatars")

# A file at static/css/style.css becomes accessible at /static/css/style.css
# A file at uploads/avatars/user123.png becomes accessible at /avatars/user123.png
```

---

## 7. Libraries & Ecosystem

- Starlette providing the StaticFiles class FastAPI uses directly.
- app.mount the FastAPI mechanism for attaching a sub-application or static handler at a URL prefix.
- CDNs commonly used in production to serve static assets even more efficiently than the application server directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Serves an entire changing directory of files with a single line of setup code.
- Automatic content type detection handles common file types correctly with no manual configuration.
- New files added to the directory become servable immediately no redeploy needed.

### 8.2 Limitations

- StaticFiles alone provides no authentication or access control anything mounted this way is public.
- Not suitable for content needing per-request logic or validation.
- At very high traffic scale a dedicated CDN typically outperforms serving static files directly from the application.

### 8.3 Alternatives to consider

For sensitive files needing access control a dedicated endpoint with authentication and FileResponse rather than a public StaticFiles mount is the correct approach.

---

## 9. Best Practices

- Only mount directories containing public content with StaticFiles.
- Use a dedicated authenticated endpoint for any file needing access control.
- Consider a CDN for static assets once traffic grows large enough to matter.

---

## 10. Real Company Usage

Server-rendered applications and internal tools commonly mount their CSS and JavaScript directories directly with StaticFiles.

Smaller platforms serving user-uploaded public images like avatars often use StaticFiles for simplicity before scaling to a CDN.

Larger production systems typically move static asset serving to a dedicated CDN once traffic and asset size justify it.

---

## 11. Hands-on Project

Here is a working example mounting both a static assets directory and an avatars directory.

```python
from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

Path("static").mkdir(exist_ok=True)
Path("uploads/avatars").mkdir(parents=True, exist_ok=True)

app = FastAPI()

app.mount("/static", StaticFiles(directory="static"), name="static")
app.mount("/avatars", StaticFiles(directory="uploads/avatars"), name="avatars")

# Run with: uvicorn main:app --reload
```

Save this as main.py and put a simple style.css file inside the static folder. Run the app and open http://127.0.0.1:8000/static/style.css in a browser. The file loads with no dedicated endpoint written for it. Now open /docs and notice that the mount does not appear there because mounted apps are not part of the OpenAPI schema. Finally drop a second file into the folder while the server is running and confirm it is servable straight away.

---

## 12. Production Tips & Debugging

- If a static file returns a 404 unexpectedly confirm the mount path and directory structure match. The path after the prefix is relative to the mounted folder.
- If the app crashes at startup with RuntimeError Directory does not exist create the folder first or start the app from the folder that contains it. Relative paths are resolved from the current working directory.
- Never mount a directory containing sensitive files with StaticFiles. It provides no access control.
- If you mount a folder at / declare that mount after all your API routes. Routes are matched in the order they were added and a mount at / would otherwise catch every request before your routes see it.
- Move high-traffic static assets to a CDN as the application scales rather than serving them directly indefinitely.

> **Common mistake**
> 
> Mounting a directory with StaticFiles that contains sensitive or private files not realizing every file inside becomes publicly accessible with no authentication at all.

---

## 13. Summary

StaticFiles mounts an entire directory in one line automatically serving every file inside it at a predictable matching URL.

- It fits public static content with no built-in access control.
- New files added to the directory become servable immediately with no code changes.
- This completes Module 13. The next module covers Form Data handling traditional HTML form submissions.

