# End-to-End Testing

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/end-to-end-testing

Every earlier topic in this module tested one layer in isolation nodes the compiled graph mocked models and tools reducers. End-to-End Testing closes out Module 26 by testing the entire deployed system together sending a genuine HTTP request to Module 23's real API and verifying the real response exercising authentication from Module 25 the actual graph and everything in between.

This is the final most realistic layer of testing deliberately slow and used sparingly confirming that every piece this course has built actually works together as a real deployed system not just in isolated pieces.

![End-to-End Testing calls the real deployed API every layer genuinely exercised together](../images/end-to-end-testing/1786094901822-245036512.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a fully passing suite of unit integration and mocked tests from earlier in this module yet a real deployment broke because Module 25's authentication middleware and Module 23's API routing had a genuine configuration mismatch that no isolated test could have caught since each layer was tested independently and looked correct on its own. A single end-to-end test sending a real request through the actual deployed service caught the exact misconfiguration immediately.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Every earlier testing layer in this module can pass individually while the real deployed system with all its pieces wired together still fails.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> End-to-end testing sends a genuine request through the real deployed API verifying every layer from Module 25's authentication through the actual graph works together as one system.

---

## 2. Core Concepts

### 2.1 Testing the real deployed service

Unlike every earlier topic in this module an end-to-end test calls the actual running service Module 23's deployed API not a function mock or locally compiled graph.

### 2.2 Fewer tests deliberately

End-to-end tests are slower and more expensive to run than the earlier layers a small number covering only the most critical user flows is the deliberate correct scope.

### 2.3 The testing pyramid

Many fast unit tests from earlier in this module fewer integration tests and only a handful of end-to-end tests forms the shape a healthy test suite takes.

### 2.4 Running against a genuine staging environment

End-to-end tests typically run against a real staging deployment from Module 24 rather than production catching the kind of real deployment issue from this topic's real-life example before it reaches actual users.

| Test Layer | Typical Count |
|---|---|
| Unit tests earliest topic in this module | Many one per node or reducer |
| Integration tests on the compiled graph | Fewer one per important path through the graph |
| End-to-end tests this topic | Few one per critical user flow |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow an end-to-end test of the deployed system**
> 
> - Deploy the service to a genuine staging environment exactly Module 24's deployment options.
> - Send a real HTTP request authenticated exactly as Module 25 requires.
> - Let it flow through the real deployed graph with no mocks at all.
> - Assert on the actual response the deployed system returns.

![Many fast unit tests forming a base fewer integration tests above and a small number of slower end-to-end tests at the top](../images/end-to-end-testing/1786094903693-553595310.png)

---

## 4. Architecture & System Design

### 4.1 Testing across every layer built in this course

An end-to-end test is the only layer that exercises Module 23's API Module 25's security and the actual graph together exactly as a real user's request would.

---

## 5. Examples

### 5.1 A simple example

Before pointing tests at staging you can run the same kind of test locally. This script serves a tiny LangGraph graph behind a FastAPI endpoint with an API key check using uvicorn and then sends real HTTP requests to it. It checks two things every chat API needs: a request without a key is rejected and a request with a key gets an answer.

```python
import threading
import time
import requests
import uvicorn
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel
from langgraph.graph import StateGraph, MessagesState, START, END

def reply(state: MessagesState) -> dict:
    question = state["messages"][-1].content
    return {"messages": [("assistant", f"You asked: {question}")]}

builder = StateGraph(MessagesState)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)
graph = builder.compile()

app = FastAPI()

class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
def chat(body: ChatRequest, x_api_key: str | None = Header(default=None)):
    if x_api_key != "local-test-key":
        raise HTTPException(status_code=401, detail="invalid API key")
    result = graph.invoke({"messages": [("user", body.message)]})
    return {"reply": result["messages"][-1].content}

server = uvicorn.Server(uvicorn.Config(app, host="127.0.0.1", port=8811, log_level="warning"))
threading.Thread(target=server.run, daemon=True).start()
while not server.started:
    time.sleep(0.05)

BASE_URL = "http://127.0.0.1:8811"

def test_chat_rejects_missing_key():
    response = requests.post(f"{BASE_URL}/chat", json={"message": "hi"}, timeout=10)
    assert response.status_code == 401

def test_chat_answers_with_valid_key():
    response = requests.post(
        f"{BASE_URL}/chat",
        headers={"X-API-Key": "local-test-key"},
        json={"message": "What is your refund policy?"},
        timeout=10,
    )
    assert response.status_code == 200
    print(response.json())

test_chat_rejects_missing_key()
test_chat_answers_with_valid_key()
print("both end-to-end checks passed")
server.should_exit = True
```

Output:

```text
{'reply': 'You asked: What is your refund policy?'}
both end-to-end checks passed
```

The graph here just echoes the question so the test runs offline. Against staging the same requests reach the real model so the test should assert on status codes and response shape rather than exact wording.

### 5.2 A slightly bigger example

Testing a full conversation flow: create a conversation through Module 23's REST design send two messages and check that the second answer remembers the first and that the history endpoint returns every message. The complete test is the hands-on project in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team ran a small suite of five end-to-end tests against their staging deployment before every production release covering their most critical user flows catching the exact authentication misconfiguration from this topic's real-life example before it ever reached real customers.

---

## 6. Code Implementation

An end-to-end test against a deployed staging service. The URL and API key come from environment variables so no secret sits in the test file and every request has a timeout because a real LLM call can take many seconds.

```python
import os
import requests

STAGING_URL = os.environ["STAGING_URL"]
API_KEY = os.environ["STAGING_API_KEY"]

def test_chat_endpoint_end_to_end():
    response = requests.post(
        f"{STAGING_URL}/chat",
        headers={"X-API-Key": API_KEY},
        json={"message": "What is your refund policy?"},
        timeout=60,
    )

    assert response.status_code == 200
    body = response.json()
    assert "reply" in body
    assert len(body["reply"]) > 0
```

---

## 7. Libraries & Ecosystem

- requests or httpx for sending real HTTP requests to a deployed staging service. Always pass a timeout because requests waits forever by default.
- pytest from earlier in this module with a custom marker such as @pytest.mark.e2e so the slow suite runs only when asked with pytest -m e2e. Register the marker in pytest.ini or pyproject.toml to avoid warnings.
- FastAPI and uvicorn for running the real app locally so the same end-to-end checks can run before a staging deploy.
- A staging environment from Module 24's deployment options mirroring production closely enough to be meaningful.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches genuine integration issues between layers exactly this topic's real-life example that isolated tests structurally cannot see.
- Confirms the real deployed system behaves correctly not just its individual pieces in isolation.
- Provides the highest confidence of any testing layer that a release is safe to ship.

### 8.2 Limitations

- Slow and expensive to run compared to every earlier layer in this module unsuited to running on every single commit.
- Depends on a real staging deployment being available and reasonably production-like.

### 8.3 Alternatives to consider

For fast frequent feedback during development the earlier topics in this module Unit Testing through State Testing remain the right primary tools reserving this topic's slower approach for pre-release verification.

---

## 9. Best Practices

- Keep the end-to-end suite small and focused on critical user flows exactly the testing pyramid's shape.
- Run end-to-end tests against a real staging environment from Module 24 before every production release.
- Layer this topic on top of never instead of the faster unit and integration tests earlier in this module.

---

## 10. Real Company Usage

Production teams commonly run a small deliberately focused suite of end-to-end tests before every release exactly this topic's real-life example catching integration issues no isolated test layer could see.

Teams follow the testing pyramid shape many fast unit tests and few slow end-to-end tests keeping overall test suite time reasonable while still gaining this topic's deployment-level confidence.

Running end-to-end tests against a genuine staging deployment mirroring Module 24's production setup before releasing to real users is considered standard responsible release practice.

---

## 11. Hands-on Project

Here is an end-to-end test suite covering a full conversation flow against a deployed staging service building on Module 23's REST API design Module 25's authentication and Module 11's checkpointing. Set STAGING_URL and STAGING_API_KEY then run pytest -m e2e.

```python
import os
import pytest
import requests

STAGING_URL = os.environ["STAGING_URL"]
HEADERS = {"X-API-Key": os.environ["STAGING_API_KEY"]}
TIMEOUT = 60

@pytest.mark.e2e
def test_full_conversation_flow_end_to_end():
    create_response = requests.post(f"{STAGING_URL}/conversations", headers=HEADERS, timeout=TIMEOUT)
    assert create_response.status_code in (200, 201)
    thread_id = create_response.json()["thread_id"]

    msg1_response = requests.post(
        f"{STAGING_URL}/conversations/{thread_id}/messages",
        headers=HEADERS,
        json={"message": "My order number is 12345"},
        timeout=TIMEOUT,
    )
    assert msg1_response.status_code == 200

    msg2_response = requests.post(
        f"{STAGING_URL}/conversations/{thread_id}/messages",
        headers=HEADERS,
        json={"message": "What was the order number I just gave you?"},
        timeout=TIMEOUT,
    )
    assert msg2_response.status_code == 200
    assert "12345" in msg2_response.json()["reply"]

    history_response = requests.get(f"{STAGING_URL}/conversations/{thread_id}", headers=HEADERS, timeout=TIMEOUT)
    assert history_response.status_code == 200
    messages = history_response.json()["messages"]
    assert len(messages) >= 4
    assert any(m["content"] == "My order number is 12345" for m in messages)

@pytest.mark.e2e
def test_conversation_needs_api_key():
    response = requests.post(f"{STAGING_URL}/conversations", timeout=TIMEOUT)
    assert response.status_code == 401
```

Running this suite against staging confirms that conversation creation memory across turns through Module 11's checkpointing history retrieval and the API key check all work together as one deployed system. The history check uses at least four messages rather than exactly four because a real service may also store system or tool messages.

---

## 12. Production Tips & Debugging

- Run the end-to-end suite before every production release not on every commit because it is slow and calls the real model.
- Keep staging as close to production as reasonably possible from Module 24 so a passing end-to-end test predicts production behavior.
- Assert on status codes response shape and key facts such as an order number never on the exact wording of an LLM reply which changes from run to run.
- Read the URL and keys from environment variables or your CI secret store and give every request a timeout.
- Investigate an end-to-end failure by checking whether an earlier faster test layer in this module should have caught it first and add that test for next time.

> **Common mistake**
> 
> Running the same exhaustive test coverage at the end-to-end layer that the much faster unit and integration tests earlier in this module already provide making the overall suite unnecessarily slow without adding proportional new confidence.

---

## 13. Summary

End-to-end testing sends a genuine request through the real deployed API verifying every layer from Module 25's authentication through the actual graph works together as one system.

- It is deliberately slow and kept small covering only the most critical user flows the top of the testing pyramid.
- It catches genuine integration issues between layers that no earlier isolated testing topic in this module can see.
- This closes out Module 26 on Testing having covered Unit Testing Integration Testing Mock LLMs Mock Tools State Testing and now End-to-End Testing each layer catching a different class of bug.

