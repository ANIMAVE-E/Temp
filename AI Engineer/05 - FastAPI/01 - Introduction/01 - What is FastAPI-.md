# What is FastAPI?

*AI Engineer › FastAPI › Introduction* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/what-is-fastapi

FastAPI is a modern Python web framework used to build APIs quickly. It comes with automatic data validation and automatic documentation built right in.

It has become one of the most loved Python frameworks for building backend services. Teams pick it for speed in two ways. The framework runs fast and developers can build with it fast too.

This topic introduces what FastAPI actually is. It explains the real problem it solves. It also covers why it has become such a popular choice for building APIs in Python today.

![A client request going into a FastAPI app data validated automatically and a response sent back](../images/what-is-fastapi/1786049446366-288297481.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small startup was building an API using plain Python with no framework built for this. Every endpoint needed manual code to check whether incoming data was valid. It also needed manual code to convert a string from the request into a real integer. On top of that someone wrote documentation separately and it kept going out of date the moment the code changed. When the team switched to FastAPI all three problems disappeared at once. Validation conversion and documentation started happening automatically straight from the type hints they were already writing.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Building an API by hand means writing the same repetitive validation and documentation work for every endpoint. That repeated work is exactly where real mistakes tend to creep in.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI takes the type hints you already write in Python and uses them to validate data convert types and generate documentation automatically. This removes a huge amount of repetitive error prone work.

---

## 2. Core Concepts

### 2.1 What FastAPI actually is

FastAPI is a Python web framework built for creating APIs. An API is a service that other programs like a mobile app or a frontend website talk to over the internet. They send an HTTP request such as GET /users/2 and get back data, usually as JSON. FastAPI was created by Sebastián Ramírez and first released in 2018.

### 2.2 Built on Starlette and Pydantic

FastAPI is not built entirely from scratch. It sits on top of Starlette that handles the web layer like routing and requests. It also uses Pydantic that handles data validation using Python type hints.

### 2.3 Type hints drive everything

The real magic behind FastAPI is that it reads the type hints you already write. Saying a value should be an integer or a string is enough. FastAPI uses that hint directly to validate incoming data.

### 2.4 Automatic interactive documentation

FastAPI automatically generates interactive documentation for your API. It first builds an OpenAPI schema, a standard JSON description of every endpoint, at /openapi.json. Swagger UI at /docs and ReDoc at /redoc turn that schema into pages where anyone can read about your endpoints and try them directly in the browser. You never write a single extra line of documentation code.

### 2.5 Fast in two different senses

FastAPI is fast in two ways. It runs fast because it is built on Starlette and the ASGI standard, which puts it among the quickest Python frameworks in public benchmarks. It also lets developers build fast since so much repetitive validation and documentation work happens automatically.

### 2.6 Async support built in from the start

FastAPI was built with asynchronous Python support from day one. You can write a path operation with async def and it runs on the event loop, or with a plain def and FastAPI runs it in a thread pool so it does not block other requests. Async programming gets its own module later in this course.

| What You Write | What FastAPI Does Automatically |
|---|---|
| A type hint like item_id: int | Validates and converts incoming data and returns a 422 error if it does not fit |
| A path operation function | Adds it to the OpenAPI schema and the interactive documentation |
| An async def or plain def function | Runs async functions on the event loop and plain ones in a thread pool so many requests are served at once |
| A returned dict or list | Converts it to JSON and sends it as the response |

![FastAPI built on top of Starlette for the web layer and Pydantic for data validation](../images/what-is-fastapi/1786048993668-970924457.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a request moving through a FastAPI application**
> 
> - A client sends a request to a specific path like /users/2.
> - FastAPI matches that path and HTTP method to the function you wrote for it.
> - FastAPI validates every parameter against the type hints you declared. If one fails it sends back a 422 error and your function never runs.
> - Your function runs with already validated correctly typed data.
> - FastAPI converts the return value to JSON, validating it first if you declared a response model or return type, and sends the response back.

![A request arriving matched to a function parameters validated the function running and a validated response returned](../images/what-is-fastapi/1786049001862-439149714.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The connection between your type hints and automatic validation is the heart of how FastAPI works. You say a field should be an integer. FastAPI checks and converts every incoming value against that rule automatically.

![A type hint saying age is int read by FastAPI and used to automatically validate and convert incoming data](../images/what-is-fastapi/1786049448277-672394028.png)

That same type information also powers the automatic documentation. FastAPI reads your path operations and type hints and builds a full interactive documentation page. You do not write any extra code for it.

![Path operations and type hints being read by FastAPI to automatically generate interactive documentation](../images/what-is-fastapi/1786049449963-538530281.png)

Because FastAPI is built on ASGI, covered later in this module, it can handle many incoming requests concurrently. One slow request does not block every other one.

![Many requests arriving together handled concurrently by FastAPI built on ASGI without blocking each other](../images/what-is-fastapi/1786049000153-860024217.png)

---

## 5. Examples

### 5.1 A simple example

A single endpoint that returns a greeting. name is a query parameter with a default value so both /hello and /hello?name=Asha work.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/hello")
def say_hello(name: str = "friend"):
    return {"message": f"Namaste, {name}"}
```

Visiting /hello returns {"message": "Namaste, friend"} and /hello?name=Asha returns {"message": "Namaste, Asha"}. You did not write any code to read the query string. FastAPI saw the name parameter in the function and did it for you.

### 5.2 A slightly bigger example

An endpoint that accepts a user id, checks it is a real number and returns that user's details from a small in memory dictionary.

```python
from fastapi import FastAPI, HTTPException

app = FastAPI()

users = {
    1: {"name": "Asha", "city": "Pune"},
    2: {"name": "Ravi", "city": "Indore"},
}


@app.get("/users/{user_id}")
def get_user(user_id: int):
    if user_id not in users:
        raise HTTPException(status_code=404, detail="User not found")
    return users[user_id]
```

/users/2 returns Ravi's details. /users/7 returns a 404 status with {"detail": "User not found"} because of HTTPException. /users/two returns a 422 validation error before get_user even runs. Status codes and exception handling get their own modules later, for now just notice how little code each behaviour needs.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Companies building backend services for mobile apps often choose FastAPI for one specific reason. Automatic validation catches bad data early right at the API boundary before it reaches deeper application logic. The automatic documentation also keeps the mobile team working from an accurate up to date reference.

### 5.4 Comparing manual work against FastAPI

Building the same endpoint without FastAPI means writing manual validation code manual type conversion and manual documentation. Each one becomes its own ongoing responsibility.

![Building an API without FastAPI meaning real repeated manual work compared with FastAPI handling validation docs and parsing automatically](../images/what-is-fastapi/1786048998520-380212778.png)

---

## 6. Code Implementation

A minimal complete FastAPI application. Save it as main.py. It shows exactly how little code you need to get started.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Hello from FastAPI"}


@app.get("/items/{item_id}")
def read_item(item_id: int):
    return {"item_id": item_id}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="127.0.0.1", port=8000)
```

Run python main.py, or uvicorn main:app --reload, and visit http://127.0.0.1:8000/docs in a browser. You will see the full automatically generated interactive documentation without a single extra line written for it. Uvicorn and the fastapi dev command are covered in their own topics later in this module. You can also try the app without starting a server by using TestClient, which needs the httpx package.

```python
from fastapi.testclient import TestClient

from main import app

client = TestClient(app)

print(client.get("/").json())
print(client.get("/items/42").json())

response = client.get("/items/abc")
print(response.status_code)
print(response.json())

# Output
# {'message': 'Hello from FastAPI'}
# {'item_id': 42}
# 422
# {'detail': [{'type': 'int_parsing', 'loc': ['path', 'item_id'], 'msg': 'Input should be a valid integer, unable to parse string as an integer', 'input': 'abc'}]}
```

The last request shows the validation at work. abc cannot become an integer so FastAPI answers with status 422 and a detail list naming the location path and item_id, the reason and the bad input.

---

## 7. Libraries & Ecosystem

- Starlette the underlying web toolkit FastAPI is built on handling routing and the actual request and response cycle.
- Pydantic the data validation library FastAPI uses, covered in depth in a later module.
- Uvicorn the ASGI server that actually runs a FastAPI application, covered later in this module.
- Swagger UI and ReDoc the two documentation interfaces FastAPI generates automatically from the OpenAPI schema.

| Library | Role in FastAPI |
|---|---|
| Starlette | Web layer routing requests responses |
| Pydantic | Data validation using Python type hints |
| Uvicorn | The actual server that runs the application |

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Automatic validation and type conversion straight from the type hints you already write.
- Automatic always accurate interactive documentation generated directly from your actual code.
- Strong performance thanks to being built on modern asynchronous Python.
- A gentle approachable learning curve if you already know basic Python type hints.

### 8.2 Limitations

- It is a focused API framework. Unlike Django it has no built in ORM, admin panel or user accounts, so you choose and wire those pieces yourself.
- Getting the full benefit needs proper type hints written consistently. Skipping them loses much of the automatic validation.
- Async programming adds a new concept, and calling a blocking library inside an async def function can slow down every request.

### 8.3 Alternatives to consider

For a very small script that does not need automatic validation or documentation a minimal framework like Flask can still be a reasonable lighter choice.

---

## 9. Best Practices

- Write proper specific type hints on every path operation to get the full benefit of automatic validation.
- Use the automatically generated docs at slash docs during development to test endpoints directly without a separate tool.
- Structure a growing FastAPI project using routers covered in a later module rather than one giant file.

---

## 10. Real Company Usage

Netflix built Dispatch, its open source crisis management orchestration framework, with FastAPI. The FastAPI documentation quotes the Netflix team announcing it.

Microsoft engineers are quoted on the FastAPI site saying they use it for machine learning services, some of which are integrated into Windows and Office products. Uber's Ludwig team also adopted FastAPI to serve model predictions over a REST API.

Many AI products choose FastAPI as their default API framework since it pairs naturally with Python based machine learning code. Even Gradio from the previous category runs its web server on FastAPI.

---

## 11. Hands-on Project

Here is a small complete FastAPI application built from everything covered in this topic a task list API with two endpoints.

```python
from fastapi import FastAPI, HTTPException

app = FastAPI(title="Task List API")

tasks = [
    {"id": 1, "title": "Learn FastAPI basics", "done": False},
    {"id": 2, "title": "Build a first endpoint", "done": True},
]


@app.get("/tasks")
def list_tasks(done: bool | None = None):
    if done is None:
        return tasks
    return [task for task in tasks if task["done"] == done]


@app.get("/tasks/{task_id}")
def get_task(task_id: int):
    for task in tasks:
        if task["id"] == task_id:
            return task
    raise HTTPException(status_code=404, detail="Task not found")
```

Save it as tasks.py and run uvicorn tasks:app --reload, then open /docs in your browser. You can call both endpoints directly from that page. The script below does the same checks from code with TestClient.

```python
from fastapi.testclient import TestClient

from tasks import app

client = TestClient(app)

print(client.get("/tasks?done=true").json())
print(client.get("/tasks/1").json())

missing = client.get("/tasks/99")
print(missing.status_code, missing.json())

bad = client.get("/tasks/abc")
print(bad.status_code, bad.json()["detail"][0]["msg"])

paths = client.get("/openapi.json").json()["paths"]
print(sorted(paths))

# Output
# [{'id': 2, 'title': 'Build a first endpoint', 'done': True}]
# {'id': 1, 'title': 'Learn FastAPI basics', 'done': False}
# 404 {'detail': 'Task not found'}
# 422 Input should be a valid integer, unable to parse string as an integer
# ['/tasks', '/tasks/{task_id}']
```

Notice three things you never coded by hand. done=true in the URL became the Python value True. A missing task returns a proper 404 instead of a success response with an error message inside. A task id like abc is rejected with 422. The OpenAPI schema already lists both paths, which is what /docs reads.

---

## 12. Production Tips & Debugging

- Use the automatically generated docs as your first debugging tool. Try a request there before reaching for a separate tool.
- Read FastAPI validation error messages carefully. They usually point directly at which field and rule failed.
- Keep type hints specific and accurate. A vague or missing type hint means FastAPI cannot validate that field properly.

> **Common mistake**
> 
> Writing a FastAPI endpoint without proper type hints just to save a little typing. This loses the automatic validation and documentation that are the main reason to use FastAPI in the first place.

---

## 13. Summary

FastAPI is a modern Python framework for building APIs. It uses the type hints you already write to automatically validate data and generate interactive documentation.

- It is built on Starlette for the web layer and Pydantic for data validation.
- It supports async programming from the ground up and runs plain def functions in a thread pool, letting it handle many requests efficiently.
- Invalid input gets an automatic 422 response and the docs at /docs come from the OpenAPI schema at /openapi.json.
- The next topic looks at why FastAPI specifically covering the concrete reasons teams choose it over other options.

