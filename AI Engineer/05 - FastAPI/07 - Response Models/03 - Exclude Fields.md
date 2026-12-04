# Exclude Fields

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/exclude-fields

The previous topic covered listing which fields to keep. This one covers the opposite listing which fields to drop while keeping everything else.

response_model_exclude is often shorter to write when only one or two fields need hiding from an otherwise large model.

![A full model with many fields response_model_exclude removing only the listed ones](../images/exclude-fields/1786054147545-502189625.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had an Employee model with fifteen fields and one specific endpoint needed to hide only salary from the response. Listing the other fourteen fields with response_model_include would have been tedious and fragile against future field additions. response_model_exclude with just salary in the set was far shorter and automatically included any new field added to the model later.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When only a small number of fields need hiding from an otherwise large model listing everything else to keep is more error-prone than listing the few things to drop.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> response_model_exclude removes a specific set of fields keeping everything else that is often the shorter and safer option for a large model.

---

## 2. Core Concepts

### 2.1 Passing a set of fields to drop

response_model_exclude takes a set of field names that should be removed from the response. A name that does not exist in the model is ignored without any error.

### 2.2 Exclude versus include choosing between them

If keeping most fields and dropping a few exclude is shorter. If keeping only a few include is shorter and clearer.

### 2.3 exclude_none for optional fields

response_model_exclude_none drops any field whose value is None which keeps responses compact when many fields are optional. Two related options exist. response_model_exclude_unset drops fields that were never set explicitly and response_model_exclude_defaults drops fields still equal to their default value.

### 2.4 Automatic inclusion of new fields

Unlike include exclude automatically picks up any new field added to the model later since it only names what to drop.

Watch out for list responses. With response_model=list[Employee] a plain set such as {"salary"} is read as list positions not field names so nothing is removed and salary leaks for every item. Write {"__all__": {"salary"}} to drop the field from every item in the list. Nested models use a dict such as {"address": {"pincode"}}.

| Approach | Best For |
|---|---|
| response_model_include | Keeping only a small handful of fields |
| response_model_exclude | Dropping only a small handful of fields |
| response_model_exclude_none | Hiding optional fields left as None |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using response_model_exclude**
> 
> - Identify the small number of fields that need hiding.
> - Pass those field names as a set to response_model_exclude.
> - Keep response_model pointed at the original full model.
> - FastAPI sends back everything except that excluded set.

![Few fields to keep calling for include few fields to drop calling for exclude](../images/exclude-fields/1786054151481-435287422.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

exclude_none is a specialized version of this same idea dropping optional fields based on their actual value rather than their name.

![An optional field left as None exclude_none dropping it entirely from the output](../images/exclude-fields/1786054149756-390019731.png)

---

## 5. Examples

### 5.1 A simple example

An Employee endpoint hiding just salary using response_model_exclude.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Employee(BaseModel):
    id: int
    name: str
    department: str
    salary: float

staff = [
    Employee(id=1, name="Priya", department="Engineering", salary=95000),
    Employee(id=2, name="Arjun", department="Sales", salary=72000),
]

@app.get("/employees/{emp_id}", response_model=Employee, response_model_exclude={"salary"})
def get_employee(emp_id: int):
    return staff[emp_id - 1]

@app.get("/employees", response_model=list[Employee], response_model_exclude={"__all__": {"salary"}})
def list_employees():
    return staff

client = TestClient(app)
print(client.get("/employees/1").json())
print(client.get("/employees").json())
```

Output

```text
{'id': 1, 'name': 'Priya', 'department': 'Engineering'}
[{'id': 1, 'name': 'Priya', 'department': 'Engineering'}, {'id': 2, 'name': 'Arjun', 'department': 'Sales'}]
```

The single item endpoint uses a plain set. The list endpoint must wrap the set in __all__ or every salary in the list would still be sent. TestClient from fastapi.testclient calls the app in process without starting a server so you can see the response at once. The Testing module covers it fully.

### 5.2 A slightly bigger example

A profile endpoint using response_model_exclude_none to hide any optional field the user never filled in.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Profile(BaseModel):
    username: str
    bio: str | None = None
    website: str | None = None
    city: str | None = None

profiles = {"meera": Profile(username="meera", city="Jaipur")}

@app.get("/profiles/{username}", response_model=Profile, response_model_exclude_none=True)
def get_profile(username: str):
    return profiles[username]

@app.get("/profiles/{username}/full", response_model=Profile)
def get_full_profile(username: str):
    return profiles[username]

client = TestClient(app)
print(client.get("/profiles/meera").json())
print(client.get("/profiles/meera/full").json())
```

Output

```text
{'username': 'meera', 'city': 'Jaipur'}
{'username': 'meera', 'bio': None, 'website': None, 'city': 'Jaipur'}
```

With exclude_none the profile shows only what Meera filled in. The full endpoint keeps the same data but sends every optional field as null.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An HR platform used response_model_exclude to hide salary and internal review notes from a general employee directory endpoint while a separate permission-gated endpoint for managers used the full model with no exclusion. This kept sensitive HR data restricted with a minimal clear code difference between the two endpoints.

---

## 6. Code Implementation

An employee directory endpoint hiding salary using response_model_exclude.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Employee(BaseModel):
    id: int
    name: str
    department: str
    salary: float
    manager_notes: str | None = None

employees = {1: Employee(id=1, name="Priya", department="Engineering", salary=95000)}

@app.get("/employees/{emp_id}", response_model=Employee, response_model_exclude={"salary", "manager_notes"})
def get_employee(emp_id: int):
    return employees[emp_id]
```

---

## 7. Libraries & Ecosystem

- FastAPI providing response_model_exclude and response_model_exclude_none as path operation options.
- Pydantic applying the exclusion under the hood the same mechanism model_dump exclude uses directly.
- The automatically generated docs which still show the complete model schema even when response_model_exclude hides fields from the actual response.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Shorter and less error-prone than include when only a few fields need hiding.
- Automatically includes new fields added to the model later without needing an update.
- exclude_none keeps responses compact when a model has many optional fields.

### 8.2 Limitations

- A sensitive field added later could accidentally get exposed if exclude is not updated to catch it.
- exclude_none removes a field based purely on its value that can be surprising if None is a meaningful value not just absence.
- Like include a typo in a field name silently does nothing rather than raising an error.
- The OpenAPI schema still lists the excluded fields so the docs advertise fields that clients never receive.

### 8.3 Alternatives to consider

The FastAPI documentation recommends separate response models over response_model_include and response_model_exclude because only a real model keeps the docs accurate. For sensitive fields that must never leak a dedicated response model such as EmployeePublic is safer than relying on exclude to remember every one.

---

## 9. Best Practices

- Use exclude only for convenience-level hiding not as the sole safeguard for highly sensitive data.
- Prefer a dedicated response model for fields that must never under any circumstance reach a client.
- Review exclude sets whenever new fields are added to the underlying model.

---

## 10. Real Company Usage

HR and internal tooling platforms commonly use response_model_exclude to hide sensitive fields from general-access endpoints.

Public APIs with many optional fields often use exclude_none to keep responses compact and readable.

Admin panels frequently reuse one backend model excluding a small set of internal-only fields for less privileged views.

---

## 11. Hands-on Project

Here is a working employee directory endpoint hiding sensitive fields with response_model_exclude.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Employee(BaseModel):
    id: int
    name: str
    department: str
    salary: float
    manager_notes: str | None = None

employees = {1: Employee(id=1, name="Priya", department="Engineering", salary=95000, manager_notes="Ready for promotion")}

@app.get("/employees/{emp_id}", response_model=Employee, response_model_exclude={"salary", "manager_notes"})
def get_employee(emp_id: int):
    return employees[emp_id]

@app.get("/manager/employees/{emp_id}", response_model=Employee)
def get_employee_for_manager(emp_id: int):
    return employees[emp_id]

client = TestClient(app)
print(client.get("/employees/1").json())
print(client.get("/manager/employees/1").json())
```

Output

```text
{'id': 1, 'name': 'Priya', 'department': 'Engineering'}
{'id': 1, 'name': 'Priya', 'department': 'Engineering', 'salary': 95000.0, 'manager_notes': 'Ready for promotion'}
```

The directory endpoint hides salary and manager_notes while the manager endpoint returns the same stored object in full. In a real app the manager route would also need an auth dependency which comes later in the course. Now add a new field such as bank_account to Employee and call the directory endpoint again. It shows up at once which is the main risk of exclude.

---

## 12. Production Tips & Debugging

- If a sensitive field appears unexpectedly check the exclude set for a missing entry or typo.
- Add new sensitive fields to relevant exclude sets the moment they are added to the model not after the fact.
- Consider a dedicated response model instead of exclude for anything high-risk if leaked.

> **Common mistake**
> 
> Adding a new sensitive field to a model and forgetting to add it to every existing response_model_exclude set that should have hidden it.

---

## 13. Summary

response_model_exclude removes a small named set of fields while keeping everything else often shorter than include for large models.

- response_model_exclude_none drops optional fields left as None keeping responses compact.
- For high-risk fields a dedicated response model is a safer long-term choice than exclude.
- The next topic covers Custom Responses going beyond the default JSON response entirely.

