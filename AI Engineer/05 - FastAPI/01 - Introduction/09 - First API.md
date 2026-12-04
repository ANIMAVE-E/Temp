# First API

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/first-api

This module has covered what FastAPI is and why teams choose it. It compared FastAPI with Flask and Django explained ASGI and Uvicorn and showed how to install and structure a project. This final topic pulls it all together by building and running your first complete API.

Nothing cements a new concept better than running it yourself. This topic walks through creating a working FastAPI application from an empty file and then poking at it to see validation and docs in action.

![You writing a path operation running it with Uvicorn and ending up with your first working API](../images/first-api/1786049692054-312944652.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer completely new to FastAPI had read about type hints automatic validation and automatic documentation across the earlier topics in this module but did not feel confident until they actually wrote a few lines of code ran it and saw a real working endpoint respond in their browser. That single small hands-on moment made everything covered so far click into place far more solidly than reading alone ever could.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Reading about a framework concept without writing and running any code leaves real practical gaps in understanding gaps that only show up once you actually try to build something yourself.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Building your first real working API even a small one turns everything covered so far in this module from abstract ideas into something you have actually seen work with your own eyes.

---

## 2. Core Concepts

### 2.1 The app instance

Every FastAPI application starts by creating a single app instance with `app = FastAPI()`. This object is the ASGI application Uvicorn runs and every route gets attached to it. The variable name `app` is what the `main:app` part of the Uvicorn command refers to.

### 2.2 Path operation decorators

A decorator like `@app.get("/")` marks the function right below it as the handler for one HTTP method and one path. Here that is a GET request to `/`. Other methods use `@app.post` `@app.put` and so on and the next module covers each of them.

### 2.3 Returning a response

A path operation function simply returns Python data like a dictionary or a list. FastAPI converts it to JSON and sends it with status 200 and a `content-type: application/json` header. You never call `json.dumps` yourself.

### 2.4 Multiple routes in one application

A real application has several routes each handling a different path and all attached to the same app instance. A path can contain a variable part in curly braces like `/hello/{name}`. FastAPI passes that part to the function argument with the same name and checks it against the type hint. The Path Parameters module covers this in depth.

### 2.5 Testing your API immediately

Once the server is running you can test your API in a browser or through the interactive documentation at `/docs` (Swagger UI). A second documentation style lives at `/redoc`. Both are generated from your code so a new route appears there the moment you save.

| Piece | Purpose |
|---|---|
| app = FastAPI() | Creates the application instance |
| @app.get("/path") | A decorator marking a function as a path operation |
| {name} in the path | A path parameter passed into the function |
| return a value | Automatically converted into a JSON response |
| /docs and /redoc | Interactive documentation generated from your code |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building your first API**
> 
> - Create a new Python file called `main.py` and import FastAPI.
> - Create an app instance with `app = FastAPI()`.
> - Write a function and place a path operation decorator like `@app.get("/")` right above it.
> - Have that function return simple data like a dictionary.
> - Run the file with `uvicorn main:app --reload` or `fastapi dev main.py` and visit the address it prints in your browser.

![A decorator marking the function right below it as a path operation for that specific route](../images/first-api/1786049693969-512763900.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A single FastAPI app instance can hold several different routes each one a separate path operation all working together as one application.

![A FastAPI app with several routes attached a GET at the root a GET at slash hello and a POST at slash items](../images/first-api/1786049695580-948595778.png)

Once your application is running visiting `/docs` shows every route you have defined and lets you try each one directly in the browser.

![Visiting slash docs seeing every route listed and trying one directly in the browser](../images/first-api/1786049697262-449713470.png)

---

## 5. Examples

### 5.1 A simple example

A single route returning a greeting is the smallest complete FastAPI application. Five lines of real code give you a JSON endpoint and its documentation.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Namaste from FastAPI"}
```

### 5.2 A slightly bigger example

An application with two routes. One returns a fixed message and the other takes a name from the path and returns a personal greeting. This is the app in section 6. With the server running you can call both from a terminal.

```bash
curl http://127.0.0.1:8000/
# {"message":"This is my first FastAPI application"}

curl http://127.0.0.1:8000/hello/Priya
# {"greeting":"Hello, Priya!"}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large FastAPI codebases still use the same building blocks you see here. A single app instance decorated functions and returned data. Netflix Dispatch for example has hundreds of endpoints but each one is still a function under a decorator like `@router.get`. What changes as a project grows is how the files are organized (as the previous topic showed) not the basic pattern.

---

## 6. Code Implementation

Your actual complete first FastAPI application from a completely empty file.

```python
# main.py
from fastapi import FastAPI

# Create the application instance.
app = FastAPI()

# A simple route at the root path.
@app.get("/")
def read_root():
    return {"message": "This is my first FastAPI application"}

# A second route, accepting a name in the path.
@app.get("/hello/{name}")
def greet(name: str):
    return {"greeting": f"Hello, {name}!"}
```

```bash
# Run it from the terminal:
uvicorn main:app --reload

# Then visit these in your browser:
# http://localhost:8000              -> your first route
# http://localhost:8000/hello/Priya  -> your second route
# http://localhost:8000/docs         -> interactive documentation
```

---

## 7. Libraries & Ecosystem

- Uvicorn is the ASGI server running your application as covered in an earlier topic.
- Your web browser together with the generated `/docs` page is enough to test every route.
- curl Postman or HTTPie let you call an API from the command line or a dedicated app.
- `fastapi.testclient.TestClient` calls your app from a Python script without starting a server and the hands-on project uses it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A first working API needs very little code to get running.
- Testing is immediate directly through the automatically generated documentation.
- Validation and docs from earlier in this module already work in this small example as the 422 error in the hands-on project shows.

### 8.2 Limitations

- A real application will need request bodies query parameters and more validation which later modules cover.
- This first example has no database no authentication and no real business logic yet.
- Running locally with reload is fine for learning but it is not how a real application gets deployed. The Deployment module covers that.

### 8.3 Alternatives to consider

Instead of clicking around in a browser you can call your routes from a small Python script with `TestClient`. It needs no running server and it is the same tool you will use in the Testing module. The hands-on project below shows it.

---

## 9. Best Practices

- Start small with one or two routes before adding real complexity.
- Test every new route immediately through the automatically generated docs as you build it.
- Keep experimenting freely at this stage. A small local project is the safest place to try new things.

---

## 10. Real Company Usage

The official FastAPI tutorial starts with this exact pattern of an app instance and a decorated function returning a dictionary. Every production FastAPI service is built from the same pieces.

Teams onboarding engineers to FastAPI often begin with a small exercise like this one before the new person touches the real codebase.

Experienced developers still prototype new endpoints this way in a scratch file and check them in `/docs` before moving them into the main project.

---

## 11. Hands-on Project

Take the app from section 6 and add a third route that adds two whole numbers. Then call all the routes from a script including a few wrong ones to see what FastAPI does for free.

```python
# main.py
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "This is my first FastAPI application"}


@app.get("/hello/{name}")
def greet(name: str):
    return {"greeting": f"Hello, {name}!"}


@app.get("/add/{a}/{b}")
def add(a: int, b: int):
    return {"a": a, "b": b, "sum": a + b}
```

```python
# try_it.py   (save next to main.py)
from fastapi.testclient import TestClient

from main import app

client = TestClient(app)

for url in ["/", "/hello/Priya", "/add/2/3", "/add/2/three", "/nothing-here"]:
    r = client.get(url)
    print(url, r.status_code, r.json())

print(sorted(app.openapi()["paths"]))
```

```text
/ 200 {'message': 'This is my first FastAPI application'}
/hello/Priya 200 {'greeting': 'Hello, Priya!'}
/add/2/3 200 {'a': 2, 'b': 3, 'sum': 5}
/add/2/three 422 {'detail': [{'type': 'int_parsing', 'loc': ['path', 'b'], 'msg': 'Input should be a valid integer, unable to parse string as an integer', 'input': 'three'}]}
/nothing-here 404 {'detail': 'Not Found'}
['/', '/add/{a}/{b}', '/hello/{name}']
```

Read the output line by line. The path text `"3"` arrived in your function as the integer 3 because of the `int` type hint. `three` was rejected with status 422 and an error naming the exact parameter and you wrote no validation code. An unknown path gets 404. The last line lists the paths that `/docs` shows. Now run `uvicorn main:app --reload` open `/docs` and try the add route there with your own numbers.

## 12. Production Tips & Debugging

- If a route does not appear in `/docs` check that the decorator sits directly above the function and that you saved the file the server is watching.
- If the server will not start read the first error line. `Could not import module "main"` means you are in the wrong folder and `Attribute "app" not found` means the variable name after the colon is wrong.
- Keep the terminal running Uvicorn visible while testing. Every request and every traceback is printed there.

> **Common mistake**
> 
> Running `python main.py` and expecting a server. Python just defines the app and exits without listening on any port. Start it with `uvicorn main:app --reload` or `fastapi dev main.py` or add the `uvicorn.run` block from the Uvicorn topic.

---

## 13. Summary

Building your first FastAPI application needs very little code. You need an app instance a decorated function and a simple return value run with Uvicorn.

- Testing is immediate directly through the automatically generated interactive documentation.
- This same simple pattern is exactly what every larger real FastAPI application grows from.
- This closes out the Introduction module. The next module covers API basics in more depth building on this first working example.

