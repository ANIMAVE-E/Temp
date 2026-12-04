# Custom Validators

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-validators

The Custom Validation topic in the Pydantic module introduced field_validator and model_validator. This topic goes further. It shows how to write a validation rule once and reuse it across many fields and many models.

Writing the same check separately in every model is repetitive and the copies slowly drift apart. One shared function applied the same way everywhere removes that duplication.

![A reusable validator function used on several fields the same rule applied consistently everywhere](../images/custom-validators/1786054920036-830675076.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a team with the same not blank check copied into five models for name title category and two other fields. Each copy had been edited separately over time. One stripped spaces and another did not. Extracting one shared validator function and reusing it everywhere fixed the duplication and the inconsistency in a single change.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Copying the same validation logic into many models leads to drift. Small differences creep in as each copy is changed on its own. Users then see one rule accepted on one endpoint and rejected on another.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A reusable validator keeps a rule in one place. Fix it once and every field that uses it gets the fix.

---

## 2. Core Concepts

### 2.1 Extracting a shared validator function

A plain function holds the validation logic. Each model then calls it from a field_validator. One field_validator can also list several field names at once such as field_validator("name", "category") so the same check covers both fields.

### 2.2 before versus after mode

mode="before" runs the validator before Pydantic converts the input to the field type. It sees the raw input which may be a string a number or anything the client sent. mode="after" is the default. It runs once the value already has the correct type so a str field always hands it a real string. Pydantic also offers wrap and plain modes for rarer cases where you need full control over the conversion step.

### 2.3 Reusable validation via Annotated types

typing.Annotated lets you attach extra metadata to a type. Pydantic reads AfterValidator and BeforeValidator objects inside that metadata. So Annotated[str, AfterValidator(not_blank)] means a str that must also pass not_blank. Give it a name like NonBlankStr and you can use it as a field type in any model.

### 2.4 Keeping validators pure

A good validator stays pure. It has no side effects and reads no outside state such as a database or a global setting. It only checks or transforms the value it receives. It signals failure by raising ValueError. Avoid assert for real rules because Python skips assert statements when run with the -O flag.

| Mode | When It Runs | Typical Use |
|---|---|---|
| before | Before type conversion and sees raw input | Splitting a comma separated string into a list |
| after | After type conversion and sees the typed value | Checking a string is not blank |
| wrap | Around the conversion step | Catching and replacing a conversion error |
| plain | Instead of the conversion step | Fully custom parsing |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a reusable validator**
> 
> - Spot a validation rule repeated across several fields or models.
> - Move it into one small well tested function.
> - Wire it up through a field_validator or attach it to an Annotated type alias.
> - Reuse that function or alias everywhere the rule applies.

![mode before running before type coercion mode after running after type coercion](../images/custom-validators/1786054922099-533000606.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

An Annotated type alias packages a validator once. Every model that uses the alias as a field type runs the same check with no extra code.

![A validator function packaged into an Annotated type alias reused across field one and field two](../images/custom-validators/1786054923676-739082203.png)

---

## 5. Examples

### 5.1 A simple example

A shared not blank function reused through field_validator in two different models. Note how one decorator covers two fields in Product.

```python
from pydantic import BaseModel, ValidationError, field_validator


def not_blank(value: str) -> str:
    if not value.strip():
        raise ValueError("must not be blank")
    return value.strip()


class Product(BaseModel):
    name: str
    category: str

    @field_validator("name", "category")
    @classmethod
    def check_not_blank(cls, value: str) -> str:
        return not_blank(value)


class Seller(BaseModel):
    shop_name: str

    @field_validator("shop_name")
    @classmethod
    def check_not_blank(cls, value: str) -> str:
        return not_blank(value)


print(Product(name="  Kurta ", category="Clothing"))
try:
    Seller(shop_name="   ")
except ValidationError as error:
    print(error.errors()[0]["msg"])
```

Output:

```text
name='Kurta' category='Clothing'
Value error, must not be blank
```

### 5.2 A slightly bigger example

Two Annotated aliases defined once. NonBlankStr uses an after validator. TagList uses a before validator so a client can send either a list or a comma separated string.

```python
from typing import Annotated
from pydantic import BaseModel, BeforeValidator, AfterValidator, ValidationError


def not_blank(value: str) -> str:
    if not value.strip():
        raise ValueError("must not be blank")
    return value.strip()


def split_commas(value):
    if isinstance(value, str):
        return [part.strip() for part in value.split(",") if part.strip()]
    return value


NonBlankStr = Annotated[str, AfterValidator(not_blank)]
TagList = Annotated[list[str], BeforeValidator(split_commas)]


class Course(BaseModel):
    title: NonBlankStr
    tags: TagList


class Mentor(BaseModel):
    full_name: NonBlankStr
    skills: TagList


print(Course(title=" FastAPI Basics ", tags="python, api,  web"))
print(Mentor(full_name="Asha Rao", skills=["pydantic", "sql"]))
try:
    Course(title="  ", tags=42)
except ValidationError as error:
    for item in error.errors():
        print(item["loc"], item["msg"])
```

Output:

```text
title='FastAPI Basics' tags=['python', 'api', 'web']
full_name='Asha Rao' skills=['pydantic', 'sql']
('title',) Value error, must not be blank
('tags',) Input should be a valid list
```

The last line shows why before mode matters. split_commas leaves a number untouched so Pydantic's normal list check still rejects 42.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common pattern in larger codebases is a small shared module of Annotated aliases such as NonBlankStr or IndianPincode imported by every service. Pydantic itself works this way. It ships ready made constrained types like PositiveFloat and the separate pydantic-extra-types package adds types such as PhoneNumber and CountryAlpha2. New engineers import these aliases instead of rewriting the checks.

---

## 6. Code Implementation

A reusable validator packaged as an Annotated type alias and used on two fields of the same model.

```python
from typing import Annotated
from fastapi import FastAPI
from pydantic import BaseModel, AfterValidator

def not_blank(v: str) -> str:
    if not v.strip():
        raise ValueError("must not be blank")
    return v.strip()

NonBlankStr = Annotated[str, AfterValidator(not_blank)]

app = FastAPI()

class Article(BaseModel):
    title: NonBlankStr
    author: NonBlankStr

@app.post("/articles")
def create_article(article: Article):
    return article
```

---

## 7. Libraries & Ecosystem

- Pydantic which provides AfterValidator BeforeValidator WrapValidator and PlainValidator for building reusable Annotated types.
- Python typing.Annotated the mechanism that attaches validation metadata to a type.
- pydantic-extra-types a separate package of ready made reusable types such as PhoneNumber and Color.
- FastAPI which treats these reusable types like any other field type and returns 422 when they fail.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes duplicated validation logic scattered across many models.
- Keeps a rule consistent because every field shares one implementation.
- Reads clearly at the field declaration because the alias name documents the rule.

### 8.2 Limitations

- Overusing shared validators for rules that are only superficially similar can create incorrect coupling.
- A change to a widely reused validator affects every field that uses it so it needs careful testing.
- Annotated type aliases add a small layer of indirection newer developers may need time to get used to.

### 8.3 Alternatives to consider

For a rule used in only one place a plain local field_validator is simpler than building a reusable Annotated type just for that.

---

## 9. Best Practices

- Extract a validator into a reusable form once a rule repeats across two or more fields.
- Name reusable Annotated types after the constraint they enforce such as NonBlankStr.
- Test a widely reused validator thoroughly since a bug there affects every field using it.
- Raise ValueError with a short clear message. FastAPI shows it to the client as "Value error, your message".

---

## 10. Real Company Usage

Pydantic ships many reusable constrained types out of the box such as PositiveInt and PositiveFloat. EmailStr works the same way once the email-validator extra is installed. These follow the same idea as your own NonBlankStr.

The pydantic-extra-types project publishes community maintained reusable types for phone numbers country codes colours and more.

Teams that run many services often keep their own aliases in one shared internal package so every service validates fields like pincode or PAN the same way.

---

## 11. Hands-on Project

This project reuses one validator across two models and two endpoints. It uses FastAPI's TestClient so you can run the file directly with python and see the real responses. TestClient needs the httpx package which you can add with pip install httpx.

```python
from typing import Annotated
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import AfterValidator, BaseModel


def not_blank(value: str) -> str:
    if not value.strip():
        raise ValueError("must not be blank")
    return value.strip()


NonBlankStr = Annotated[str, AfterValidator(not_blank)]

app = FastAPI()


class Article(BaseModel):
    title: NonBlankStr
    author: NonBlankStr


class Comment(BaseModel):
    article_title: NonBlankStr
    text: NonBlankStr


@app.post("/articles")
def create_article(article: Article):
    return article


@app.post("/comments")
def create_comment(comment: Comment):
    return comment


client = TestClient(app)

ok = client.post("/articles", json={"title": "  Intro to APIs ", "author": "Ravi"})
print(ok.status_code, ok.json())

bad_title = client.post("/articles", json={"title": "   ", "author": "Ravi"})
print(bad_title.status_code, bad_title.json()["detail"][0]["loc"], bad_title.json()["detail"][0]["msg"])

bad_text = client.post("/comments", json={"article_title": "Intro to APIs", "text": " "})
print(bad_text.status_code, bad_text.json()["detail"][0]["loc"], bad_text.json()["detail"][0]["msg"])
```

The output shows the title being stripped on success. The same not_blank rule rejects a blank title in Article and a blank text in Comment with the same message:

```text
200 {'title': 'Intro to APIs', 'author': 'Ravi'}
422 ['body', 'title'] Value error, must not be blank
422 ['body', 'text'] Value error, must not be blank
```

---

## 12. Production Tips & Debugging

- If a validation rule is copied into more than two models extract it into a reusable Annotated type.
- Write focused unit tests for any widely reused validator since many fields depend on it.
- Keep a shared validator pure and simple. Resist adding special cases for one model into a shared function.
- Use the loc value in a 422 response to see which field failed. It tells you the exact model field that rejected the input.

> **Common mistake**
> 
> Copying the same validation logic into a third and a fourth model and letting small differences creep in. Extract one shared reusable validator instead.

---

## 13. Summary

Reusable validators are plain functions used through field_validator or packaged into Annotated type aliases. Either way the rule lives in one place.

- before mode sees raw input and after mode sees the already typed value.
- Annotated types let one validator be reused as a field type across many models.
- This completes Module 8. The next module covers Status Codes and how to control the exact HTTP status an endpoint returns.

