# Type Conversion

*AI Engineer › FastAPI › Path Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/type-conversion

The previous topic introduced path parameters. This topic covers type conversion which is how FastAPI turns the raw text in a URL into a properly typed Python value. An id becomes a real integer instead of a string that merely looks like one.

Understanding this conversion explains much of what feels like magic in FastAPI. It also shows why type hints matter so much throughout the framework since the same idea later drives query parameters and request bodies.

![A URL containing 42 with a type hint of int converting that string into a real usable integer](../images/type-conversion/1786050371134-279004523.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to FastAPI wrote a path parameter without a type hint and was confused when the check item_id == 42 was always False even though the URL clearly showed slash items slash 42. The value had arrived as the string 42 not the number 42 and in Python a string never equals an integer. Adding an int type hint fixed it immediately because FastAPI now converted the text into an integer before the function ran.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A URL is just text. Without automatic conversion your code has to turn that text into the right type such as a number or a boolean by hand and remember to handle bad input correctly every single time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI converts a path parameter into the type you declared with a type hint and rejects values that cannot be converted. Your function only ever receives a correctly typed value.

---

## 2. Core Concepts

### 2.1 Everything in a URL starts as text

A URL is a string of text. There is no number or boolean inside a URL. Every path parameter arrives as plain text first.

### 2.2 Type hints trigger conversion

Adding a type hint to a path parameter like item_id colon int tells FastAPI to convert that text into an integer before your function runs. Under the hood FastAPI hands the value to Pydantic which does the conversion and validation.

### 2.3 Common supported types

FastAPI can convert path parameters into int float str and bool as well as types like uuid dot UUID and datetime dot date. A date must be written in ISO format like 2026-11-30. Enum types are covered later in this module.

### 2.4 What happens with an invalid value

If a value cannot be converted FastAPI rejects the request with a 422 error before your function runs. For example abc for an int is rejected and so is 4.5 because an int hint does not silently cut off the decimal part. The error body names the parameter and explains what went wrong.

### 2.5 Boolean conversion a bit special

A bool type hint accepts several text forms and ignores letter case. true 1 yes on t and y become True. false 0 no off f and n become False. Anything else such as maybe is rejected with a 422 error.

| URL Text | Type Hint | Converted Value |
|---|---|---|
| 42 | int | 42 as an integer |
| 4.5 | int | Rejected with 422 |
| 3.14 | float | 3.14 as a float |
| yes | bool | True |
| 2026-11-30 | date | A date object for 30 November 2026 |
| abc | int | Rejected with 422 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow type conversion for a path parameter**
> 
> - A request arrives with a value in the URL path.
> - FastAPI reads the type hint you declared for that path parameter.
> - It asks Pydantic to convert the raw text into that type.
> - If it succeeds your function receives the correctly typed value.
> - If it fails FastAPI returns a 422 validation error and your function never runs.

![Every URL genuinely being just text with FastAPI converting it based on your declared type hint](../images/type-conversion/1786050373030-400544954.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

When a value cannot be converted to the declared type like the text abc against an int hint FastAPI rejects that request with a clear 422 error.

![A URL containing abc with an int type hint rejected automatically since abc is genuinely not a valid number](../images/type-conversion/1786050374565-685487456.png)

FastAPI supports converting path parameters into all the common types you will use for ids prices flags and dates.

![Common path parameter types FastAPI supports int float str and bool](../images/type-conversion/1786050376148-696989594.png)

---

## 5. Examples

### 5.1 A simple example

A path parameter declared as int converting slash items slash 42 into the integer 42 so the function can do math with it. The value 4.5 is rejected rather than rounded.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(item_id: int):
    return {"item_id": item_id, "type": type(item_id).__name__, "next_id": item_id + 1}

client = TestClient(app)
print(client.get("/items/42").json())
r = client.get("/items/4.5")
print(r.status_code, r.json()["detail"][0]["msg"])

# {'item_id': 42, 'type': 'int', 'next_id': 43}
# 422 Input should be a valid integer, unable to parse string as an integer
```

### 5.2 A slightly bigger example

Three more conversions in one app. A float price for GST math a bool flag in several text forms and an ISO date that becomes a real date object. A date written as 30-11-2026 is rejected because it is not in ISO format.

```python
from datetime import date
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/products/{price}")
def price_with_gst(price: float):
    return {"price": price, "with_gst": round(price * 1.18, 2)}

@app.get("/flags/{enabled}")
def check_flag(enabled: bool):
    return {"enabled": enabled}

@app.get("/reports/{day}")
def daily_report(day: date):
    return {"day": day, "weekday": day.strftime("%A")}

client = TestClient(app)
print(client.get("/products/19.99").json())
for value in ["true", "0", "yes", "off", "maybe"]:
    r = client.get(f"/flags/{value}")
    print(value, r.status_code, r.json().get("enabled", "rejected"))
print(client.get("/reports/2026-11-30").json())
print(client.get("/reports/30-11-2026").status_code)

# {'price': 19.99, 'with_gst': 23.59}
# true 200 True
# 0 200 False
# yes 200 True
# off 200 False
# maybe 422 rejected
# {'day': '2026-11-30', 'weekday': 'Monday'}
# 422
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A pricing API accepting a discount percentage in the URL like slash discount slash 15 declares that path parameter as a float. The endpoint can then do math on it directly such as working out a discounted price without any manual conversion step in the code.

---

## 6. Code Implementation

Path parameters with different type hints showing automatic conversion. The expected responses are in the comments at the bottom.

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(item_id: int):
    return {"item_id": item_id, "next_id": item_id + 1}

@app.get("/discount/{percent}")
def apply_discount(percent: float):
    price = 100.0
    return {"discounted_price": price * (1 - percent / 100)}

@app.get("/flags/{enabled}")
def check_flag(enabled: bool):
    return {"enabled": enabled}

# GET /items/42      -> {"item_id": 42, "next_id": 43}
# GET /discount/15   -> {"discounted_price": 85.0}
# GET /flags/yes     -> {"enabled": true}
```

---

## 7. Libraries & Ecosystem

- Pydantic providing the conversion and validation logic underneath every FastAPI type hint.
- Python type hints themselves using built in types like int float and bool plus standard library types like uuid dot UUID and datetime dot date.
- The automatically generated docs at slash docs showing the expected type for every path parameter.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Type conversion removes a large amount of repetitive manual parsing code.
- Invalid values are rejected before they reach your business logic.
- It works the same way across every path parameter in your application.

### 8.2 Limitations

- Without a type hint a path parameter arrives as plain text and you lose this automatic conversion entirely.
- Dates must be in ISO format. A custom format like 30-11-2026 needs your own parsing code.
- Boolean conversion accepts several text forms like yes and on which can surprise a developer who expects only true and false.

### 8.3 Alternatives to consider

When a value must also meet extra rules beyond its type such as an id that must be at least 1 path validation gives you that control. It is covered in the next topic.

---

## 9. Best Practices

- Add a type hint to every path parameter to get automatic conversion and validation for free.
- Choose the type that matches the data such as int for an id and float for a price.
- Test your endpoints with invalid values too and confirm they return 422 not 500.

---

## 10. Real Company Usage

Every FastAPI application relies on this automatic conversion for path parameters. It is part of how the framework works.

The FastAPI documentation itself highlights type based conversion and validation of path parameters as one of the first features in its tutorial.

Code reviewers often check that every path parameter has a type hint since a missing hint means the value arrives as a string and bad input may crash the endpoint.

---

## 11. Hands-on Project

Here is the same endpoint from the previous topic now with a type hint added.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

users = {1: "Priya", 2: "Rahul", 3: "Aditi"}

@app.get("/users/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id, "name": users.get(user_id, "Unknown")}

client = TestClient(app)
for path in ["/users/1", "/users/9", "/users/abc"]:
    r = client.get(path)
    print(path, r.status_code, r.json())
```

Run it. Slash users slash 1 now returns user_id as the number 1 and the name Priya. Slash users slash 9 returns Unknown. Slash users slash abc is rejected with 422 and a message saying the input should be a valid integer. In the previous topic the same request crashed with a 500 error. That is the difference one type hint makes.

---

## 12. Production Tips & Debugging

- If a comparison against a path parameter behaves strangely check whether the type hint is missing and the value is still a string.
- Read the 422 error body. Its loc shows path and the parameter name and its msg says which conversion failed.
- Test edge cases like a negative number a decimal for an int or a date in the wrong format not just the typical case.

> **Common mistake**
> 
> Forgetting a type hint on a path parameter and then being confused when a comparison or a math operation does not behave as expected because the value is still plain text.

---

## 13. Summary

FastAPI converts a path parameter into the type you declared with a type hint and turns raw URL text into a properly typed value.

- A value that cannot be converted is rejected with a 422 error before your function runs.
- Common types like int float str bool UUID and date are supported directly.
- The next topic covers path validation which adds rules beyond a simple type conversion.

