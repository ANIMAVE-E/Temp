# MongoDB

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/mongodb-2

Every database so far in this module has been relational with fixed tables and columns. MongoDB is different. It is a document database that stores flexible JSON-like records called documents and groups them in collections instead of tables.

Pydantic models from earlier in this course are the bridge between flexible MongoDB documents and validated Python objects. MongoDB does not use SQLAlchemy so this topic uses PyMongo the official MongoDB driver for Python and its built-in async client.

![A FastAPI app connecting through Motor an async driver to a MongoDB document store](../images/mongodb-2/1786059123203-781162314.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product catalogue found that product attributes varied a lot by category. Phones needed storage and battery fields while shirts needed size and fabric and books needed author and ISBN. In a relational schema this meant either many mostly empty columns or a complicated set of extra tables. MongoDB let each product store only the fields it actually needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some data does not fit neatly into one fixed schema. Its shape varies by type or changes often or is deeply nested. Forcing it into tables leads to sparse columns or many joins that make simple reads slow and code complicated.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> MongoDB stores flexible documents that fit varying and nested data shapes well. Pydantic adds back the validation that a fixed schema would otherwise give you.

---

## 2. Core Concepts

### 2.1 Documents instead of rows

MongoDB stores each record as a document which looks like a JSON object and is stored in a binary format called BSON. Documents in the same collection can have different fields. Every document has an _id field and by default MongoDB fills it with an ObjectId a 12 byte unique value.

### 2.2 The async PyMongo client

PyMongo now includes an async API through AsyncMongoClient which fits async FastAPI endpoints directly. Older tutorials use Motor which was the separate async driver for years. MongoDB has deprecated Motor in favour of the async API in PyMongo so new projects should use AsyncMongoClient. The method names such as insert_one and find_one and find are the same.

### 2.3 Pydantic as the validation bridge

A Pydantic model validates a document before it is inserted and shapes it on the way out. MongoDB's ObjectId is not JSON so the usual pattern is to convert _id to a string field called id in the response model.

### 2.4 When MongoDB fits

Data with a variable structure or deep nesting that is mostly read as a whole fits MongoDB well. Data with many relationships and a need for joins and multi table transactions usually fits a SQL database better.

### 2.5 Indexes and schema validation

Without an index MongoDB scans every document in the collection to answer a query. Create indexes on fields you filter by often such as category with create_index. MongoDB can also enforce rules on the server with JSON Schema validation on a collection which is a good second line of defence after Pydantic.

| Data Shape | Fitting Database |
|---|---|
| Fixed schema with many relationships | A relational database like PostgreSQL |
| Flexible or varying or deeply nested | MongoDB |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using MongoDB with FastAPI**
> 
> - Create one AsyncMongoClient when the app starts and close it on shutdown.
> - Define Pydantic models for the documents you accept and return.
> - Validate incoming data with the model before inserting it.
> - Query documents and convert _id to a string id in the response model.

![A relational fixed schema with tables fitting SQLAlchemy well a flexible schema document approach fitting MongoDB well](../images/mongodb-2/1786059125347-904605006.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A raw MongoDB document is essentially a Python dict. Pydantic turns incoming JSON into a validated model before it is stored and turns stored documents into a clean response with a string id on the way out.

![A raw Mongo document as a dict validated through a Pydantic model into a real validated Python object](../images/mongodb-2/1786059127052-426195062.png)

---

## 5. Examples

### 5.1 A simple example

Connecting with AsyncMongoClient and inserting and reading back one document. Run it with a local MongoDB server such as the Docker container from section 11. It prints Steel Bottle 499.

```python
import asyncio
from pymongo import AsyncMongoClient

async def main():
    client = AsyncMongoClient("mongodb://localhost:27017")
    products = client["shop"]["products"]
    result = await products.insert_one({"name": "Steel Bottle", "price": 499, "category": "kitchen"})
    doc = await products.find_one({"_id": result.inserted_id})
    print(doc["name"], doc["price"])
    await client.close()

asyncio.run(main())
```

### 5.2 A slightly bigger example

Products with different shapes validated by Pydantic using a discriminated union on the category field. This runs without a database and shows how flexible documents can still be strictly checked before they are stored.

```python
from typing import Annotated, Literal, Union
from pydantic import BaseModel, Field, TypeAdapter, ValidationError

class Phone(BaseModel):
    category: Literal["phone"]
    name: str
    price: float
    storage_gb: int
    battery_mah: int

class Shirt(BaseModel):
    category: Literal["shirt"]
    name: str
    price: float
    size: Literal["S", "M", "L", "XL"]
    fabric: str

Product = TypeAdapter(Annotated[Union[Phone, Shirt], Field(discriminator="category")])

docs = [
    {"category": "phone", "name": "Redmi 13", "price": 11999, "storage_gb": 128, "battery_mah": 5030},
    {"category": "shirt", "name": "Linen Shirt", "price": 1299, "size": "M", "fabric": "linen"},
    {"category": "shirt", "name": "Polo", "price": 799, "size": "XXL", "fabric": "cotton"},
]

for doc in docs:
    try:
        item = Product.validate_python(doc)
        print("ok", type(item).__name__, item.name)
    except ValidationError as exc:
        err = exc.errors()[0]
        print("rejected", doc["name"], err["loc"], err["type"])
```

Output:

```text
ok Phone Redmi 13
ok Shirt Linen Shirt
rejected Polo ('shirt', 'size') literal_error
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content platform stored articles in MongoDB because each content type had different metadata. A video article needed duration and thumbnail fields that a text article never used. Pydantic models validated each article type on the way in so the flexible storage stayed type safe at the application boundary.

---

## 6. Code Implementation

A FastAPI app using AsyncMongoClient created in the lifespan function with an index on category. The response model returns a string id and the get endpoint rejects invalid ids with 400 and missing ones with 404.

```python
import os
from contextlib import asynccontextmanager
from bson import ObjectId
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from pymongo import AsyncMongoClient

MONGO_URL = os.getenv("MONGO_URL", "mongodb://localhost:27017")

class ProductIn(BaseModel):
    name: str
    price: float
    category: str
    attributes: dict[str, str | int | float] = {}

class ProductOut(ProductIn):
    id: str

def to_out(doc: dict) -> ProductOut:
    return ProductOut(id=str(doc.pop("_id")), **doc)

@asynccontextmanager
async def lifespan(app: FastAPI):
    client = AsyncMongoClient(MONGO_URL)
    app.state.products = client["shop"]["products"]
    await app.state.products.create_index("category")
    yield
    await client.close()

app = FastAPI(lifespan=lifespan)

@app.post("/products", response_model=ProductOut, status_code=201)
async def create_product(product: ProductIn):
    doc = product.model_dump()
    result = await app.state.products.insert_one(doc)
    return ProductOut(id=str(result.inserted_id), **product.model_dump())

@app.get("/products", response_model=list[ProductOut])
async def list_products(category: str | None = None, limit: int = 50):
    query = {"category": category} if category else {}
    docs = await app.state.products.find(query).limit(limit).to_list()
    return [to_out(doc) for doc in docs]

@app.get("/products/{product_id}", response_model=ProductOut)
async def get_product(product_id: str):
    if not ObjectId.is_valid(product_id):
        raise HTTPException(status_code=400, detail="Invalid product id")
    doc = await app.state.products.find_one({"_id": ObjectId(product_id)})
    if doc is None:
        raise HTTPException(status_code=404, detail="Product not found")
    return to_out(doc)
```

---

## 7. Libraries & Ecosystem

- PyMongo the official MongoDB driver which includes both the sync MongoClient and the async AsyncMongoClient.
- Motor the older async driver now deprecated in favour of the PyMongo async API.
- Beanie an async ODM that maps documents to Pydantic models if you want more structure.
- Pydantic for validating documents on the way in and shaping them on the way out.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles varying and evolving data shapes without a schema migration for every change.
- Fits deeply nested data that is read as a whole without joins.
- The async PyMongo client fits directly with async FastAPI endpoints.

### 8.2 Limitations

- Does not enforce foreign keys between collections the way a SQL database does.
- Queries that combine many related entities are more awkward than SQL joins.
- Without validation in the application document shapes drift over time and become inconsistent.

### 8.3 Alternatives to consider

For relational data with many well defined connections between entities a SQL database like PostgreSQL from the earlier topics is usually the better fit. PostgreSQL's JSONB column is also an option when only part of your data is flexible.

---

## 9. Best Practices

- Validate every document through a Pydantic model even though MongoDB itself does not require a fixed schema.
- Choose MongoDB for flexible or nested data and not as a default for every app.
- Create one client per app and reuse it because it manages its own connection pool.
- Add indexes for the fields you filter and sort by.

---

## 10. Real Company Usage

MongoDB publishes customer stories for catalogue and content platforms where the data shape varies a lot by item type.

Event and logging data with varying structure is often stored in MongoDB or a similar document store.

Some applications run PostgreSQL and MongoDB together with each one handling the data shape it fits best.

---

## 11. Hands-on Project

Start a local MongoDB server with Docker and run the section 6 app:

```bash
docker run -d --name shop-mongo -p 27017:27017 mongo:8

pip install fastapi uvicorn pymongo
uvicorn main:app --reload
```

Save the section 6 code as main.py first. Then create two products with different attributes and query them:

```python
curl -X POST localhost:8000/products -H "Content-Type: application/json" \
  -d '{"name": "Redmi 13", "price": 11999, "category": "phone", "attributes": {"storage_gb": 128}}'

curl -X POST localhost:8000/products -H "Content-Type: application/json" \
  -d '{"name": "Linen Shirt", "price": 1299, "category": "shirt", "attributes": {"size": "M"}}'

curl "localhost:8000/products?category=shirt"
curl localhost:8000/products/not-an-id
curl -X POST localhost:8000/products -H "Content-Type: application/json" \
  -d '{"name": "Mug", "price": "cheap", "category": "kitchen"}'
```

The category filter returns only the shirt with its own attributes and a string id that will differ on your machine. The invalid id returns 400 with Invalid product id. The last call returns 422 because Pydantic rejects the price before anything reaches MongoDB.

---

## 12. Production Tips & Debugging

- If document shapes drift over time confirm every write goes through Pydantic validation first.
- Use AsyncMongoClient and not the sync MongoClient inside async endpoints so the event loop is not blocked.
- If a query is slow check it with explain and add an index on the filtered field.
- Convert ObjectId to a string before returning it or FastAPI cannot serialise the response.

> **Common mistake**
> 
> Inserting raw request dictionaries straight into MongoDB without Pydantic validation. Document shapes then drift with typos and wrong types and nothing in the app catches it.

---

## 13. Summary

MongoDB stores flexible JSON-like documents that suit varying or deeply nested data which a fixed relational schema handles awkwardly.

- Pydantic models turn flexible documents into validated Python objects.
- AsyncMongoClient from PyMongo is the current async driver and replaces Motor.
- The next topic covers CRUD Operations which ties together everything from this module into complete patterns.

