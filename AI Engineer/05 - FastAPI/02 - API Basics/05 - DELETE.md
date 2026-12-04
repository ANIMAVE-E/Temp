# DELETE

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/delete

The last three topics covered POST PUT and PATCH all used to create or change data. This topic covers DELETE the HTTP method used to remove a resource entirely.

DELETE looks simple on the surface but a few decisions are worth making clearly before you use it in a real application. What should the response be. What happens on a repeated call. Should the data be removed for good or only hidden.

![A client sending a DELETE request the record removed and a confirmation returned](../images/delete/1786050056582-492657112.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a task management tool first deleted tasks permanently the moment a user clicked delete. This is a hard delete. Then a support ticket came in from a user who had deleted an important task by mistake and there was no way to get it back. The team switched to a soft delete. A deleted task was now only marked with a deleted_at timestamp and hidden from the task list so support could restore it within a set window.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Permanently removing data the instant a delete request arrives leaves no way to recover from an accidental or malicious deletion.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> DELETE removes a resource. Choosing between a permanent hard delete and a recoverable soft delete is a design decision you should make on purpose for each kind of data.

---

## 2. Core Concepts

### 2.1 What DELETE is for

DELETE is used to remove an existing resource identified by its path like slash items slash 1.

### 2.2 Idempotent by design

DELETE is idempotent. Calling it once removes the resource and calling it again leaves the server in the same final state with the resource gone. The response can differ. The first call returns 204 and a repeat often returns 404. Idempotency is about the state on the server not about getting the same status code every time.

### 2.3 Soft delete versus hard delete

A hard delete permanently removes the data. A soft delete only marks the record as deleted with a flag or a deleted_at timestamp. The data stays in the database and can be restored.

### 2.4 What to return after a delete

A DELETE endpoint commonly returns 204 No Content with an empty body or 200 OK with a small confirmation message. Both are valid. Status codes get their own module later in this course.

### 2.5 Defining a DELETE route in FastAPI

In FastAPI a DELETE route is defined using the app dot delete decorator. The resource is identified through a path parameter like item_id. To return 204 pass status_code=204 to the decorator and return nothing from the function.

| Approach | What Happens | Can Be Undone |
|---|---|---|
| Hard delete | The record is removed from the database | No |
| Soft delete | The record is marked with a flag or deleted_at timestamp and hidden from reads | Yes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a DELETE request in FastAPI**
> 
> - A client sends a DELETE request to a specific resource path like slash items slash 1.
> - FastAPI matches that path to the function decorated with app dot delete for it.
> - The function returns 404 if the resource does not exist. Otherwise it removes the record or marks it as deleted depending on your chosen approach.
> - An empty 204 response or a short confirmation is returned to the client.

![Calling DELETE once removing the record calling DELETE again on an already deleted record still ending in the same gone state](../images/delete/1786050058472-825392286.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A hard delete permanently removes data while a soft delete only marks it as deleted and keeps it recoverable. Choose based on how costly a mistaken delete would be for that data.

![Deleting a record a hard delete genuinely gone forever a soft delete marked as deleted but still recoverable](../images/delete/1786050060083-546988622.png)

A DELETE endpoint can return either 204 No Content with an empty body or 200 with a small confirmation message. Both are common valid choices.

![What to return after DELETE a 204 No Content status or a 200 status with a confirmation message](../images/delete/1786050061746-575636482.png)

---

## 5. Examples

### 5.1 A simple example

A hard DELETE endpoint that returns 204 No Content. The first call removes item 1 and returns an empty body. The second call finds nothing and returns 404 while the server state stays the same.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

items_db = {1: {"name": "Notebook"}, 2: {"name": "Pen"}}

@app.delete("/items/{item_id}", status_code=204)
def delete_item(item_id: int):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    del items_db[item_id]

client = TestClient(app)
r = client.delete("/items/1")
print(r.status_code, repr(r.content))
r = client.delete("/items/1")
print(r.status_code, r.json())
print(items_db)

# 204 b''
# 404 {'detail': 'Item not found'}
# {2: {'name': 'Pen'}}
```

### 5.2 A slightly bigger example

A DELETE endpoint performing a soft delete. It sets a deleted_at timestamp instead of removing the record. The list endpoint filters out deleted tasks so the user no longer sees it yet the record is still stored.

```python
from datetime import datetime, timezone
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

tasks_db = {
    1: {"title": "Pay electricity bill", "deleted_at": None},
    2: {"title": "Book train tickets", "deleted_at": None},
}

@app.delete("/tasks/{task_id}", status_code=204)
def delete_task(task_id: int):
    task = tasks_db.get(task_id)
    if task is None or task["deleted_at"] is not None:
        raise HTTPException(status_code=404, detail="Task not found")
    task["deleted_at"] = datetime.now(timezone.utc).isoformat()

@app.get("/tasks")
def list_tasks():
    return [t["title"] for t in tasks_db.values() if t["deleted_at"] is None]

client = TestClient(app)
print(client.delete("/tasks/1").status_code)
print(client.get("/tasks").json())
print(tasks_db[1]["title"], tasks_db[1]["deleted_at"] is not None)

# 204
# ['Book train tickets']
# Pay electricity bill True
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Gmail is a familiar example of soft delete. A deleted email moves to the Trash folder and stays there for 30 days before it is permanently removed so a user can restore a message deleted by mistake.

---

## 6. Code Implementation

A DELETE endpoint shown with both a hard delete and a soft delete approach. The soft version is shown on its own path here only so you can compare the two. In a real API the single DELETE route usually performs whichever approach you chose.

```python
from fastapi import FastAPI, HTTPException

app = FastAPI()

items_db = {1: {"name": "Notebook", "deleted": False}}

@app.delete("/items/{item_id}")
def delete_item(item_id: int):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    del items_db[item_id]
    return {"message": "Item permanently deleted"}
```

```python
@app.delete("/items/{item_id}/soft")
def soft_delete_item(item_id: int):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    items_db[item_id]["deleted"] = True
    return {"message": "Item marked as deleted"}
```

---

## 7. Libraries & Ecosystem

- SQLAlchemy commonly used to implement soft delete through a deleted flag or deleted_at column on a database model.
- HTTPException FastAPI's own tool for returning a proper error like a 404 when the resource to delete does not exist.
- Database backups and audit log tables often used alongside soft delete for extra recovery options.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- DELETE is idempotent so it is safe to retry without unexpected side effects.
- A soft delete makes mistakes recoverable and protects against accidental data loss.
- It is simple to define in FastAPI using just the app dot delete decorator.

### 8.2 Limitations

- A hard delete offers no recovery at all once it runs.
- A soft delete adds ongoing complexity since every read query now needs to filter out deleted records.
- Soft deleted data still sits in your database so privacy rules that require real erasure need a separate permanent cleanup step.

### 8.3 Alternatives to consider

For sensitive data with compliance requirements some teams move deleted records into a separate archive table instead of using a soft delete flag or a hard delete.

---

## 9. Best Practices

- Decide between hard delete and soft delete based on how important recoverability is for that data.
- Return a 404 when the resource to delete does not exist and 204 or 200 when the delete succeeds.
- If you use soft delete filter deleted records out of every read query including counts and searches.

---

## 10. Real Company Usage

Email and file storage products rely heavily on soft delete. Gmail Trash and Google Drive Trash both keep deleted items for 30 days before removing them for good.

Financial systems usually avoid hard deleting transaction records because they must keep a complete history for audits.

A common pattern is soft delete as the default for user actions plus a scheduled job that hard deletes old soft deleted records after the recovery window ends.

---

## 11. Hands-on Project

Here are a hard delete and a soft delete side by side on the same data. The last call shows that soft deleting an item that was already hard deleted returns 404 instead of crashing.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

items_db = {1: {"name": "Notebook", "deleted": False}, 2: {"name": "Pen", "deleted": False}}

@app.delete("/items/{item_id}")
def delete_item(item_id: int):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    del items_db[item_id]
    return {"message": "Item permanently deleted"}

@app.delete("/items/{item_id}/soft")
def soft_delete_item(item_id: int):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    items_db[item_id]["deleted"] = True
    return {"message": "Item marked as deleted"}

client = TestClient(app)
print(client.delete("/items/1/soft").json())
print(client.delete("/items/2").json())
print(items_db)
print(client.delete("/items/2/soft").status_code)

# {'message': 'Item marked as deleted'}
# {'message': 'Item permanently deleted'}
# {1: {'name': 'Notebook', 'deleted': True}}
# 404
```

Run it and read the printed items_db. The soft deleted Notebook is still there with deleted set to True while the hard deleted Pen is gone. Remove the 404 check from the soft route and run it again. The last call now raises a KeyError which a running server turns into a 500 Internal Server Error. That is why every delete route needs the check.

---

## 12. Production Tips & Debugging

- If deleted data still appears somewhere check whether the soft delete flag is filtered in every query that reads it.
- Always return a clear 404 for a delete request targeting a resource that does not exist.
- Keep a backup or an audit trail for any hard delete on important data.

> **Common mistake**
> 
> Using hard delete by default without thinking about recoverability and only realising the cost after a user deletes something important by mistake with no way to get it back.

---

## 13. Summary

DELETE removes a resource and is idempotent by design. The main design choice is between a permanent hard delete and a recoverable soft delete.

- A soft delete adds ongoing complexity but protects against accidental data loss.
- It is defined in FastAPI using the app dot delete decorator often with status_code=204.
- The next topic covers HEAD a less used but handy HTTP method.

