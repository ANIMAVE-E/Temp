# FastAPI vs Flask

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/fastapi-vs-flask

The last two topics covered what FastAPI is and why teams choose it. This topic compares FastAPI directly against Flask. Flask is one of the most widely used Python web frameworks and it is the one FastAPI is compared against most often.

Both are good frameworks. Understanding their real differences helps you choose the right one for a specific project rather than picking based on popularity alone.

![A developer choosing between FastAPI async by default with built in validation and Flask sync by default with validation added separately](../images/fastapi-vs-flask/1786049066263-12105140.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team maintaining an older Flask application needed to add data validation to a growing number of endpoints and had to manually add and configure a separate validation library themselves then write documentation separately too. Starting a brand new unrelated service the same team chose FastAPI instead and found validation and documentation were simply already there built in without needing to add or configure anything extra.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Flask being a minimal framework by design leaves validation and documentation as things you add yourself. That is fine for a small project but becomes real ongoing extra work as an application grows.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing exactly what each framework gives you out of the box and what you would have to add yourself lets you choose deliberately based on your actual project needs.

---

## 2. Core Concepts

### 2.1 Validation built in versus added

FastAPI validates data automatically from your type hints using Pydantic. Flask has no built in validation at all. You would add a separate library yourself if you need it.

### 2.2 Documentation automatic versus manual

FastAPI generates interactive documentation automatically. Flask needs a separate extension configured and maintained by you to get similar documentation.

### 2.3 Async support native versus added

FastAPI was built on ASGI with async support from the very start. Flask is a WSGI framework. Since Flask 2.0 you can write `async def` views if you install `flask[async]` but Flask runs each such view in its own event loop inside a normal worker thread. You get `await` inside the view but not the many requests per worker concurrency that FastAPI gets from ASGI. The next two topics explain ASGI and the server that runs it.

### 2.4 Minimalism as a philosophy

Flask deliberately stays minimal giving you very few built in decisions to work around that some developers prefer for full direct control over every single piece.

### 2.5 Maturity and ecosystem age

Flask was first released in 2010 and FastAPI in late 2018. That extra decade means Flask has a larger collection of older well established extensions and far more answers on forums for unusual problems.

| Aspect | FastAPI | Flask |
|---|---|---|
| Validation | Built in from type hints | Not built in add it yourself |
| Documentation | Automatic at /docs | Needs a separate extension |
| Async support | Native on ASGI from the start | async def views since Flask 2.0 but still WSGI |
| Server | ASGI server like Uvicorn | WSGI server like Gunicorn |
| Philosophy | Batteries included for APIs | Minimal add what you need |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow comparing the same endpoint in both frameworks**
> 
> - Write the endpoint in FastAPI using a type hint for each expected field.
> - Run it and confirm validation and documentation already work with no extra code.
> - Write the same endpoint in Flask and add a separate validation library yourself.
> - Add a separate documentation extension to Flask and configure it to match your endpoints.

![FastAPI validating data automatically Flask needing a separate validation library added by you](../images/fastapi-vs-flask/1786049510918-523214578.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The same difference shows up clearly for documentation. FastAPI generates it directly from your code automatically while Flask needs a separate extension configured and kept in sync by you.

![FastAPI generating documentation automatically Flask needing a separate extension configured by you](../images/fastapi-vs-flask/1786049514788-894544563.png)

Async support follows the same pattern. FastAPI handles it natively from the ground up while Flask async support while usable was added on top of an originally synchronous design.

![Handling concurrent requests FastAPI offering native async built in from the start Flask being sync by default with async added later](../images/fastapi-vs-flask/1786049072139-917687713.png)

---

## 5. Examples

### 5.1 A simple example

A single endpoint returning a greeting looks almost identical in both frameworks. Both return a Python dictionary and both turn it into JSON. This simple case does not show a meaningful difference.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from flask import Flask

fast_app = FastAPI()


@fast_app.get("/hello")
def fast_hello():
    return {"message": "Namaste"}


flask_app = Flask(__name__)


@flask_app.get("/hello")
def flask_hello():
    return {"message": "Namaste"}


print(TestClient(fast_app).get("/hello").json())
print(flask_app.test_client().get("/hello").get_json())
```

```text
{'message': 'Namaste'}
{'message': 'Namaste'}
```

### 5.2 A slightly bigger example

An endpoint accepting a structured request body with several fields shows the real difference. FastAPI validates it from the type hints and sends back a detailed error on its own. In Flask you write that check yourself. When a client sends a price of `"twenty"` to the FastAPI version in section 6 it gets status 422 with this body and you wrote no error handling code at all.

```json
{
  "detail": [
    {
      "type": "float_parsing",
      "loc": ["body", "price"],
      "msg": "Input should be a valid number, unable to parse string as a number",
      "input": "twenty"
    }
  ]
}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company with an existing large stable Flask codebase generally keeps it on Flask since a full migration is real work with real risk but chooses FastAPI specifically for brand new services going forward getting the benefits of both stability where it already exists and speed where they are starting fresh.

---

## 6. Code Implementation

The exact same endpoint written in both frameworks. Save them as `fastapi_app.py` and `flask_app.py` because the hands-on project imports both files.

```python
# fastapi_app.py
# FastAPI: validation and docs already built in.
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()


class Item(BaseModel):
    name: str
    price: float


@app.post("/items")
def create_item(item: Item):
    return {"received": item}
```

```python
# flask_app.py
# Flask: validation written by hand, no automatic docs.
from flask import Flask, request, jsonify

app = Flask(__name__)


@app.route("/items", methods=["POST"])
def create_item():
    data = request.get_json(silent=True) or {}
    name = data.get("name")
    price = data.get("price")
    # bool is a subclass of int in Python so True would pass the number check
    if not isinstance(name, str) or isinstance(price, bool) or not isinstance(price, (int, float)):
        return jsonify({"error": "name must be text and price must be a number"}), 400
    return jsonify({"received": {"name": name, "price": float(price)}})
```

---

## 7. Libraries & Ecosystem

- Pydantic and Starlette are what FastAPI is built on as covered in the first topic.
- Marshmallow or Pydantic itself are commonly added to Flask for request validation.
- flask-smorest and APIFlask add OpenAPI documentation to Flask and Flasgger is an older option. Flask-RESTful still appears in old tutorials but sees little active development now.
- Gunicorn is the usual WSGI server for running Flask in production while FastAPI runs on an ASGI server like Uvicorn.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- FastAPI gives you validation docs and async support without adding anything extra.
- Flask minimalism gives you full direct control useful for a truly custom unusual setup.
- Flask maturity means a huge amount of existing tutorials extensions and community knowledge.

### 8.2 Limitations

- FastAPI being newer has a somewhat smaller pool of very old battle tested extensions compared to Flask.
- Flask needs real extra setup work to match what FastAPI gives you automatically.
- Migrating an existing large Flask application to FastAPI is real effort not something to do casually.

### 8.3 Alternatives to consider

For a tiny script or prototype where validation and documentation truly do not matter Flask minimal setup can still be the simpler faster starting point.

![A small genuinely simple app where Flask minimalism and full control fit well](../images/fastapi-vs-flask/1786049073751-421928820.png)

---

## 9. Best Practices

- Choose FastAPI for a new project needing validation documentation and async performance.
- Keep an existing stable Flask application on Flask rather than migrating purely for the sake of switching.
- Evaluate based on your actual project needs not purely on which framework is currently more popular.

---

## 10. Real Company Usage

Apache Airflow is a well known public example of a move. Airflow 3 replaced its older Flask based REST API with a new API server built on FastAPI.

Netflix open sourced Dispatch its incident management tool and its backend is written with FastAPI. Microsoft and Uber engineers are quoted on the FastAPI website about using it for machine learning services.

Flask is still everywhere in older stable systems and in many internal tools. Teams that run both usually keep the Flask services as they are and use FastAPI for new API work.

---

## 11. Hands-on Project

Instead of copying the same two apps again this project tests them side by side. Both frameworks ship a test client that calls your app in memory without starting a server. The script sends the same good and bad request to each app and also checks for a docs page.

```python
# compare.py
# Put this next to fastapi_app.py and flask_app.py from section 6.
# pip install "fastapi[standard]" flask
from fastapi.testclient import TestClient

import fastapi_app
import flask_app

fast = TestClient(fastapi_app.app)
flask = flask_app.app.test_client()

good = {"name": "Pen", "price": 20}
bad = {"name": "Pen", "price": "twenty"}

r = fast.post("/items", json=good)
print("FastAPI good:", r.status_code, r.json())
r = fast.post("/items", json=bad)
print("FastAPI bad:", r.status_code, r.json()["detail"][0]["msg"], r.json()["detail"][0]["loc"])

r = flask.post("/items", json=good)
print("Flask good:", r.status_code, r.get_json())
r = flask.post("/items", json=bad)
print("Flask bad:", r.status_code, r.get_json())

print("FastAPI docs:", fast.get("/docs").status_code)
print("Flask docs:", flask.get("/docs").status_code)
```

```text
FastAPI good: 200 {'received': {'name': 'Pen', 'price': 20.0}}
FastAPI bad: 422 Input should be a valid number, unable to parse string as a number ['body', 'price']
Flask good: 200 {'received': {'name': 'Pen', 'price': 20.0}}
Flask bad: 400 {'error': 'name must be text and price must be a number'}
FastAPI docs: 200
Flask docs: 404
```

Look at what each line tells you. FastAPI turned the integer 20 into 20.0 because the field is a float. It rejected the text price with status 422 and an error that names the exact field. Flask gave 400 only because you wrote that check and its message is only as good as the one you typed. FastAPI serves interactive docs at `/docs` while Flask returns 404 because it has no docs until you add an extension. Now delete the manual check from `flask_app.py` and run it again to see Flask accept the bad price without complaint.

## 12. Production Tips & Debugging

- When debugging a Flask validation issue check whether the validation library itself not Flask is the actual source of the problem.
- When debugging a FastAPI validation issue the automatic error message usually already points directly at the actual cause.
- Do not assume async automatically makes FastAPI faster in every case. It depends on how the code is written and a blocking call inside an async endpoint can make it slower.

> **Common mistake**
> 
> Assuming FastAPI is unconditionally better than Flask in every situation without considering that an existing stable Flask codebase or a tiny project might not actually benefit from switching.

---

## 13. Summary

FastAPI and Flask are both good Python frameworks differing mainly in how much comes built in versus added yourself validation documentation and async support.

- FastAPI gives you more built in out of the box at the cost of being a somewhat newer framework.
- Flask minimalism still fits smaller projects or teams wanting full direct control.
- The next topic compares FastAPI against Django a very different much larger framework.

