# Flask Integration

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/flask-integration

The previous topic FastAPI Integration wrapped a graph behind FastAPI's async routes. Flask Integration applies the same pattern for teams already standardised on Flask. Flask is a simpler synchronous framework and is still common in many production codebases.

The graph itself needs no changes. Only the web framework around it differs. The main new work is validating requests yourself because Flask does not do it for you.

![Flask wraps the same compiled graph synchronous by default](../images/flask-integration/1786092212119-665088076.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture an ed-tech company in Noida whose whole product is one Flask application with login and payments and admin pages. They wanted a doubt solving assistant built with LangGraph. Adding a second framework for one feature meant a second deployment and a second auth setup. Instead they added one Flask blueprint with a /chat route. It reused their existing login and logging and deployment pipeline.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A team that already runs Flask should not need a new framework and a new service just to expose one graph over HTTP. Every extra service needs its own auth and monitoring and deployment.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A compiled graph is just a Python object. Any web framework can call it. Knowing how to do it safely in Flask lets you add agent features where your users already are.

---

## 2. Core Concepts

### 2.1 The graph stays unchanged again

The compiled graph from the previous topic works behind Flask without changes. You build it once when the module loads and every request reuses it.

### 2.2 A synchronous route calling invoke

A Flask view reads the JSON body and calls graph.invoke and returns the result with jsonify. Flask handles each request in its own thread or worker so a blocking invoke is fine. Flask 2 and later also accept async def views when installed with flask[async]. Each async view still occupies a worker for the whole request so it does not give FastAPI style concurrency.

### 2.3 Request parsing and validation

Flask has no built-in body validation. request.get_json() raises a 415 or 400 error when the body is not JSON. request.get_json(silent=True) returns None instead so you can answer with your own message. You can check fields by hand for small routes. For anything bigger reuse Pydantic from Module 19 and call Model.model_validate on the data. Catch ValidationError and return 400 with the error list.

### 2.4 Thread IDs still required

The Module 11 thread ID pattern from the previous topic applies unchanged. Each request carries a thread_id or the server issues one with uuid4. The checkpointer uses it to load the right conversation.

### 2.5 Checkpointers without a lifespan

Flask has no lifespan hook like FastAPI. Create the checkpointer at module level using the synchronous savers such as SqliteSaver or PostgresSaver with a psycopg_pool ConnectionPool. A SQLite connection shared across Flask threads needs check_same_thread=False. As in FastAPI an InMemorySaver only works with a single worker process.

| Topic | FastAPI from the previous topic | Flask this topic |
|---|---|---|
| Graph call | await graph.ainvoke in async routes | graph.invoke in normal views |
| Request validation | Automatic from Pydantic models | Manual or Pydantic model_validate |
| Startup setup | lifespan function | Module level code |
| API docs | Automatic at /docs | Needs an extension |
| Best fit | New services with many concurrent calls | Existing Flask codebases |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow exposing a graph over Flask**
> 
> - At module load create the checkpointer and compile the graph once.
> - In the view read the body with request.get_json(silent=True).
> - Validate it by hand or with Pydantic and return 400 on bad input.
> - Use the given thread_id or create one with uuid4.
> - Call graph.invoke with the thread_id in config and return jsonify with the reply and the thread_id.

![Flask synchronous simple widely deployed versus FastAPI async-native with automatic docs](../images/flask-integration/1786092214376-466626520.png)

---

## 4. Architecture & System Design

### 4.1 One compiled graph still shared

As in the previous topic the graph is compiled once and reused across all requests. Each call is isolated by its thread_id so sharing the compiled graph across Flask's threads is safe.

### 4.2 Serving Flask in production

app.run is Flask's development server and debug=True turns on an interactive debugger that can run code. Never use either in production. Serve the app with gunicorn using several workers or threads such as gunicorn -w 4 app:app. With more than one worker the checkpointer must be shared so use PostgresSaver or RedisSaver from the Persistence module.

---

## 5. Examples

### 5.1 A simple example

A single POST route for a stateless graph with a hand written check. Flask's test_client sends requests in process so you can run the file directly.

```python
from typing import TypedDict
from flask import Flask, request, jsonify
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    return {"answer": f"Our refund window is 7 days. You asked: {state['question']}"}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)
graph = builder.compile()

app = Flask(__name__)

@app.post("/ask")
def ask():
    data = request.get_json(silent=True) or {}
    question = data.get("question", "")
    if not isinstance(question, str) or not question.strip():
        return jsonify({"error": "question is required"}), 400
    result = graph.invoke({"question": question})
    return jsonify({"answer": result["answer"]})

client = app.test_client()
print(client.post("/ask", json={"question": "Can I return shoes?"}).get_json())
print(client.post("/ask", json={}).status_code)
```

Output:

```text
{'answer': 'Our refund window is 7 days. You asked: Can I return shoes?'}
400
```

### 5.2 A slightly bigger example

A route that validates the body with a Pydantic model before calling the graph. Bad input gets a clear 400 response listing every problem instead of a KeyError and a 500.

```python
from flask import Flask, request, jsonify
from pydantic import BaseModel, Field, ValidationError
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    thread_id: str = Field(min_length=1, max_length=100)

def respond(state: MessagesState) -> dict:
    return {"messages": [("ai", f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = Flask(__name__)

@app.post("/chat")
def chat():
    try:
        body = ChatRequest.model_validate(request.get_json(silent=True) or {})
    except ValidationError as err:
        problems = [f"{e['loc'][0]}: {e['msg']}" for e in err.errors()]
        return jsonify({"errors": problems}), 400

    config = {"configurable": {"thread_id": body.thread_id}}
    result = graph.invoke({"messages": [("user", body.message)]}, config=config)
    return jsonify({"reply": result["messages"][-1].content})

client = app.test_client()
print(client.post("/chat", json={"message": "hi", "thread_id": "t-9"}).get_json())
print(client.post("/chat", json={"message": ""}).get_json())
```

Output:

```text
{'reply': 'You said: hi'}
{'errors': ['message: String should have at least 1 character', 'thread_id: Field required']}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal tools platform built on Flask adds a LangGraph assistant as one blueprint among dozens of existing ones. The route sits behind the same login decorator and logging and gunicorn deployment as the rest of the app. A PostgresSaver on the company database keeps conversations working across all gunicorn workers.

---

## 6. Code Implementation

A minimal and complete Flask route around a checkpointed graph. Every name it uses is defined in the file and a non JSON body gets a 400 instead of a crash.

```python
from flask import Flask, request, jsonify
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def respond(state: MessagesState) -> dict:
    return {"messages": [("ai", f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = Flask(__name__)

@app.post("/chat")
def chat():
    data = request.get_json(silent=True) or {}
    message = data.get("message")
    thread_id = data.get("thread_id")
    if not isinstance(message, str) or not isinstance(thread_id, str):
        return jsonify({"error": "message and thread_id are required strings"}), 400

    config = {"configurable": {"thread_id": thread_id}}
    result = graph.invoke({"messages": [("user", message)]}, config=config)
    return jsonify({"reply": result["messages"][-1].content})

client = app.test_client()
print(client.post("/chat", json={"message": "hello", "thread_id": "t-1"}).get_json())
bad = client.post("/chat", data="not json")
print(bad.status_code, bad.get_json())
```

Output:

```text
{'reply': 'You said: hello'}
400 {'error': 'message and thread_id are required strings'}
```

---

## 7. Libraries & Ecosystem

- flask for routing and request parsing and JSON responses.
- pydantic from Module 19 for request validation with model_validate.
- gunicorn as the production server for Flask apps.
- langgraph-checkpoint-sqlite and langgraph-checkpoint-postgres for synchronous checkpointers.
- flask-cors when the frontend runs on a different origin and flask-smorest or flask-openapi3 when you want generated API docs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fits straight into an existing Flask codebase with its auth and logging and deployment.
- Simple synchronous code that is easy to follow.
- Mature ecosystem and hosting support built up over many years.

### 8.2 Limitations

- No built-in request validation or automatic API docs.
- Each request ties up a worker thread for the whole graph run so many slow LLM calls need many workers.
- No lifespan hook for async checkpointers so you use the synchronous savers.

### 8.3 Alternatives to consider

For new services or heavy concurrent traffic FastAPI Integration from the previous topic is the stronger default. Its async routes and automatic validation fit LLM workloads well.

---

## 9. Best Practices

- Choose Flask when you are adding to an existing Flask codebase and not by default.
- Read bodies with get_json(silent=True) and validate with Pydantic.
- Compile the graph and create the checkpointer once at module level.
- Issue thread IDs on the server and return them in the response.
- Serve with gunicorn and never with app.run(debug=True) in production.

---

## 10. Real Company Usage

Flask is one of the most widely used Python web frameworks and runs a large number of existing production APIs and internal tools.

Teams with a Flask product usually add agent features as new routes or blueprints inside that app. They reuse its login and logging instead of starting a separate FastAPI service.

For brand new AI services many teams now pick FastAPI because of async support and automatic validation. That is the trade off covered in this topic and the previous one.

---

## 11. Hands-on Project

A Flask support API that mirrors the FastAPI project from the previous topic. It uses a SqliteSaver on a shared connection so conversations survive restarts. It has a validated POST /chat and a GET /threads//history route. The __main__ block exercises it with test_client.

```python
import sqlite3
import uuid
from flask import Flask, request, jsonify
from pydantic import BaseModel, Field, ValidationError
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

conn = sqlite3.connect("flask_checkpoints.db", check_same_thread=False)
conn.execute("PRAGMA journal_mode=WAL")
checkpointer = SqliteSaver(conn)

def respond(state: MessagesState) -> dict:
    turns = sum(1 for m in state["messages"] if m.type == "human")
    return {"messages": [("ai", f"Turn {turns}: you said '{state['messages'][-1].content}'")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=checkpointer)

app = Flask(__name__)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    thread_id: str | None = None

@app.post("/chat")
def chat():
    try:
        body = ChatRequest.model_validate(request.get_json(silent=True) or {})
    except ValidationError as err:
        return jsonify({"errors": [e["msg"] for e in err.errors()]}), 400
    thread_id = body.thread_id or str(uuid.uuid4())
    config = {"configurable": {"thread_id": thread_id}}
    result = graph.invoke({"messages": [("user", body.message)]}, config=config)
    app.logger.info("thread=%s turns=%d", thread_id, len(result["messages"]) // 2)
    return jsonify({"thread_id": thread_id, "reply": result["messages"][-1].content})

@app.get("/threads/<thread_id>/history")
def history(thread_id: str):
    snapshot = graph.get_state({"configurable": {"thread_id": thread_id}})
    if not snapshot.values:
        return jsonify({"error": "thread not found"}), 404
    return jsonify([{"role": m.type, "content": m.content} for m in snapshot.values["messages"]])

if __name__ == "__main__":
    client = app.test_client()
    first = client.post("/chat", json={"message": "Where is my order?"}).get_json()
    tid = first["thread_id"]
    second = client.post("/chat", json={"message": "Order 5531", "thread_id": tid}).get_json()
    print(first["reply"])
    print(second["reply"])
    print(client.get(f"/threads/{tid}/history").get_json()[0])
    print(client.get("/threads/nope/history").status_code)
    print(client.post("/chat", json={"message": ""}).status_code)
```

Output:

```text
Turn 1: you said 'Where is my order?'
Turn 2: you said 'Order 5531'
{'content': 'Where is my order?', 'role': 'human'}
404
400
```

jsonify sorts dictionary keys so content prints before role. To serve the app for real save it as app.py and run flask --app app run during development or gunicorn -w 1 --threads 8 app:app in production. Move to PostgresSaver before you raise the number of workers.

---

## 12. Production Tips & Debugging

- A 415 Unsupported Media Type error means the client did not send Content-Type: application/json. get_json(silent=True) lets you return your own message instead.
- A KeyError and a 500 response means a field was read without validation. Validate first.
- ProgrammingError about SQLite objects created in a thread means the connection was opened without check_same_thread=False.
- If conversations reset between requests check the thread_id and check that you are not running several workers on an InMemorySaver.
- Log the thread_id on every request with app.logger.

> **Common mistake**
> 
> Assuming Flask validates the body the way FastAPI does. data["message"] then raises a KeyError on a request without that field and the client gets an unhelpful 500 error. Validate the body and return a 400 that says what is wrong.

---

## 13. Summary

Flask Integration wraps the same compiled graph behind Flask routes. Teams already on Flask can add agent features without a second framework.

- The graph stays unchanged and is built once at module level.
- Validation is your job. Use get_json(silent=True) and Pydantic model_validate.
- Use synchronous checkpointers and serve with gunicorn.
- The next topic REST APIs covers designing the wider set of endpoints around a graph whichever framework serves it.

