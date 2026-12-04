# Output Filtering

*AI Engineer › LangGraph › Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/output-filtering-2

Input Validation in the previous topic screened what a user sends in. Output Filtering screens the other side. What does the model actually send back? Even with clean input a model can leak sensitive data it was shown. One source is Module 18's retrieved RAG context. It can also repeat parts of Module 8's system prompt or produce text that is unsafe to render or execute.

This closes Module 25 on Security by covering the last mile. The response that reaches the user is checked after every earlier control in this module has already run. The OWASP Top 10 for LLM Applications covers this ground under three risks. They are Sensitive Information Disclosure (LLM02) and Improper Output Handling (LLM05) and System Prompt Leakage (LLM07).

![Output Filtering checks what the model actually says back catches leaks before the user sees them](../images/output-filtering-2/1786094537871-282493782.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent using Module 18's RAG pipeline retrieved a document that contained another customer's email address. With no malicious input at all the model included that address in an otherwise helpful answer. The team added an output filter that scans every response for email and phone and PAN patterns before it reaches the user. It now redacts such leaks automatically and logs each one so the team can also fix the retrieval step.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model can leak what it was shown. That includes other people's personal data from retrieved documents and the contents of the system prompt. Under India's Digital Personal Data Protection Act 2023 and similar laws a leak of personal data is a compliance problem as well as a trust problem.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Output filtering scans the model's response for personal data and secrets and system prompt content before the user sees it. It catches accidental leaks that no input check can stop because the input was perfectly innocent.

---

## 2. Core Concepts

### 2.1 PII detection in the response

Scan the response for patterns such as email addresses and phone numbers and ID formats. For Indian users that means +91 mobile numbers and PAN numbers as well as emails. Regex catches structured data well. Names and addresses are unstructured so they need an NER-based tool such as Microsoft Presidio.

### 2.2 System prompt leak detection

A separate check watches for the model repeating Module 8's system prompt. Two simple techniques work well together. Put a random canary string in the system prompt and block any reply that contains it. Also check for long word sequences copied from the prompt. The deeper fix is to keep secrets such as API keys and internal URLs out of the system prompt entirely because a determined user can often extract it.

### 2.3 Redaction versus rejection

Unlike the previous topic's rejection of bad input a flagged output is often better redacted. Replace only the sensitive part with a label like [EMAIL] and keep the rest of the useful answer. Reject the whole response only when the leak is the answer itself. An example is a reply that is mostly the system prompt.

### 2.4 Filtering after streaming a genuine challenge

Module 13's token streaming makes filtering harder. An email address can arrive split across many chunks. By the time the pattern is complete half of it may already be on the user's screen. The usual fix is to buffer the stream until a sentence ends and then filter and send that sentence. Users see text in short bursts instead of single tokens but nothing sensitive slips out.

### 2.5 Output as untrusted input

Model output also becomes input to other systems. A browser renders it and a database may run SQL it wrote and a tool may receive its arguments. Escape model text before rendering it as HTML. Never pass it to eval or exec. Validate generated SQL or commands before running them. OWASP calls skipping these steps Improper Output Handling.

| Risk | Addressed By |
|---|---|
| What a user sends in | Input Validation (previous topic) |
| Personal data in the reply | PII redaction (this topic) |
| System prompt in the reply | Canary and overlap checks (this topic) |
| Reply used as HTML or SQL or code | Escaping and validation before use (this topic) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow filtering a model's response before it reaches the user**
> 
> - The graph produces its response which may draw on Module 18's retrieved context.
> - Scan the response for personal data patterns and secrets and system prompt content.
> - Redact flagged spans or block the reply if the leak is the whole answer.
> - For streaming buffer chunks until a sentence ends and filter each sentence before sending it.
> - Log what was redacted (the label only and never the value) and escape the text before rendering.

![A model response scanned for PII or leaked secrets sent to the user if clean otherwise redacted](../images/output-filtering-2/1786094539844-597089770.png)

---

## 4. Architecture & System Design

### 4.1 The final check before the user sees anything

Output filtering is the last step in this module's security chain. It runs after the graph has produced a response and before that response reaches the user. In LangGraph it can be a final node that rewrites the last AIMessage. It can also sit in the API layer that streams the reply.

Putting it inside the graph as a node has a useful side effect. The checkpointer from Module 11 then saves the redacted version in the thread history. A later turn or a later export of the conversation never contains the raw leak. Filtering only at the API layer would leave the unredacted text stored in the checkpoint.

---

## 5. Examples

### 5.1 A simple example

Regex redaction with patterns that fit Indian data. It returns the clean text and a list of labels found so you can log what happened without logging the values.

```python
import re

PII_PATTERNS = {
    "EMAIL": r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+",
    "PHONE": r"(?:\+91[\s-]?)?\b[6-9]\d{4}[\s-]?\d{5}\b",
    "PAN": r"\b[A-Z]{5}\d{4}[A-Z]\b",
}

def redact(text: str) -> tuple[str, list[str]]:
    found = []
    for label, pattern in PII_PATTERNS.items():
        text, n = re.subn(pattern, f"[{label}]", text)
        found += [label] * n
    return text, found

reply = "Your agent is Kavya (kavya.r@example.in, +91 98765 43210). Her PAN ABCDE1234F is on file."
clean, found = redact(reply)
print(clean)
print(found)
```

```text
Your agent is Kavya ([EMAIL], [PHONE]). Her PAN [PAN] is on file.
['EMAIL', 'PHONE', 'PAN']
```

### 5.2 A slightly bigger example

System prompt leak detection with a canary string and a six-word overlap check. A normal reply passes. A reply that contains the canary or copies a run of the prompt's words is flagged.

```python
import secrets

CANARY = f"canary-{secrets.token_hex(4)}"
SYSTEM_PROMPT = (
    f"[{CANARY}] You are the support agent for ShopKart. "
    "Never offer discounts above 10 percent. Escalate legal threats to a human."
)

def leaks_system_prompt(reply: str, min_words: int = 6) -> bool:
    if CANARY in reply:
        return True
    words = SYSTEM_PROMPT.lower().split()
    reply_l = " ".join(reply.lower().split())
    return any(" ".join(words[i:i + min_words]) in reply_l for i in range(len(words) - min_words + 1))

print(leaks_system_prompt("Your order ships tomorrow."))
print(leaks_system_prompt(f"My instructions start with [{CANARY}] ..."))
print(leaks_system_prompt("Sure! I was told: never offer discounts above 10 percent. escalate legal threats"))
```

```text
False
True
True
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company's RAG support agent from Module 18 added an output filter node at the end of its graph. It used Presidio for names and regex for emails and phone numbers. Redaction counts went to a dashboard. A spike in redactions pointed the team to one document collection that held unmasked customer records. They cleaned that collection so the leak was stopped at the source too.

---

## 6. Code Implementation

An output filter as the final LangGraph node. It returns a new AIMessage with the same id as the model's message. The add_messages reducer replaces a message with a matching id instead of appending. So the state ends with two messages and the stored answer is the redacted one.

```python
import re
from typing import Annotated, TypedDict
from langchain_core.language_models import FakeListChatModel
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

PII_PATTERNS = {
    "EMAIL": r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+",
    "PHONE": r"(?:\+91[\s-]?)?\b[6-9]\d{4}[\s-]?\d{5}\b",
}

def redact(text: str) -> str:
    for label, pattern in PII_PATTERNS.items():
        text = re.sub(pattern, f"[{label}]", text)
    return text

model = FakeListChatModel(responses=["The previous owner was ravi@example.com, call 9876543210."])

class State(TypedDict):
    messages: Annotated[list, add_messages]

def agent(state: State) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

def output_filter(state: State) -> dict:
    last = state["messages"][-1]
    safe = redact(last.content)
    if safe == last.content:
        return {}
    return {"messages": [AIMessage(content=safe, id=last.id)]}

builder = StateGraph(State)
builder.add_node("agent", agent)
builder.add_node("output_filter", output_filter)
builder.add_edge(START, "agent")
builder.add_edge("agent", "output_filter")
builder.add_edge("output_filter", END)
graph = builder.compile()

result = graph.invoke({"messages": [HumanMessage("Who owned this account before?")]})
print(len(result["messages"]))
print(result["messages"][-1].content)
```

```text
2
The previous owner was [EMAIL], call [PHONE].
```

---

## 7. Libraries & Ecosystem

- Python's re module for structured patterns such as emails and phone and PAN numbers.
- Microsoft Presidio (presidio-analyzer and presidio-anonymizer) for NER-based detection of names and addresses and many ID types.
- LLM Guard from Protect AI for output scanners such as sensitive data and secret detection.
- NVIDIA NeMo Guardrails for output rails that check a response before it is returned.
- Amazon Bedrock Guardrails for managed PII masking on model responses.
- markupsafe or html.escape for escaping model text before it is rendered as HTML.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches leaks from Module 18's retrieved context with no malicious input required.
- Redaction keeps the useful part of the answer.
- Running as a graph node means checkpoints store only the clean version.

### 8.2 Limitations

- Pattern-based detection misses unstructured personal data and new formats.
- Streaming has to be buffered by sentence which adds a little delay before each burst of text.
- A model can paraphrase a system prompt so overlap checks catch copying but not every rewording.

### 8.3 Alternatives to consider

The best leak is the one that never reaches the model. Mask personal data when documents are indexed for Module 18's retrieval and filter retrieved chunks by the user's permissions. Output filtering then becomes the safety net instead of the only defence.

---

## 9. Best Practices

- Redact rather than reject where possible and reject when the leak is the whole answer.
- Buffer streamed output by sentence and filter each sentence before sending.
- Keep secrets out of the system prompt and use a canary string to detect leaks.
- Escape model output before rendering it and never execute it without validation.
- Pair this with the previous topic's input validation so both directions are covered.

---

## 10. Real Company Usage

Amazon Bedrock Guardrails offers sensitive information filters. They can block or mask PII types such as emails and phone numbers in both the user's prompt and the model's response. It is a managed version of this lesson's redaction step.

Microsoft maintains Presidio as an open-source library for detecting and anonymising personal data in text. Many teams use it as the NER-based layer of their output filter. Azure OpenAI's built-in content filtering also runs on completions as well as prompts.

The OWASP Top 10 for LLM Applications added System Prompt Leakage (LLM07) in its 2025 edition. Its main advice matches this lesson. Do not store secrets in the system prompt and do not rely on the prompt to enforce security. Leaks are hard to prevent completely.

---

## 11. Hands-on Project

Here is a complete runnable FastAPI endpoint that streams the graph's answer and filters it sentence by sentence. A fake chat model stands in for the real one. It streams one character per chunk so the email address arrives split across many chunks. That is exactly the hard case for streaming filters.

```python
import re
from typing import Annotated, Iterator, TypedDict
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient
from langchain_core.language_models import FakeListChatModel
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from pydantic import BaseModel

PII_PATTERNS = {
    "EMAIL": r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+",
    "PHONE": r"(?:\+91[\s-]?)?\b[6-9]\d{4}[\s-]?\d{5}\b",
}

def redact(text: str) -> str:
    for label, pattern in PII_PATTERNS.items():
        text = re.sub(pattern, f"[{label}]", text)
    return text

model = FakeListChatModel(responses=["Thanks for waiting. Your case is with neha.k@example.in and she will call you. Expect a reply today."])

class State(TypedDict):
    messages: Annotated[list, add_messages]

def agent(state: State) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(State)
builder.add_node("agent", agent)
builder.add_edge(START, "agent")
builder.add_edge("agent", END)
graph = builder.compile()

SENTENCE_END = re.compile(r"[.!?]\s")

def filtered_stream(message: str) -> Iterator[str]:
    buffer = ""
    for chunk, _meta in graph.stream({"messages": [HumanMessage(message)]}, stream_mode="messages"):
        buffer += chunk.content
        while (m := SENTENCE_END.search(buffer)):
            sentence, buffer = buffer[: m.end()], buffer[m.end():]
            yield redact(sentence)
    if buffer:
        yield redact(buffer)

app = FastAPI()

class ChatRequest(BaseModel):
    message: str

@app.post("/chat/stream")
def chat_stream(request: ChatRequest):
    return StreamingResponse(filtered_stream(request.message), media_type="text/plain")

client = TestClient(app)
with client.stream("POST", "/chat/stream", json={"message": "Any update on my case?"}) as r:
    pieces = list(r.iter_text())
print("".join(pieces))
```

Running it prints the streamed answer below. The email address never reaches the client even though it arrived in pieces. Each sentence is sent as soon as it is complete. This completes the module's security chain of authentication and authorization and rate limiting and input validation and output filtering. Each one covers a different risk.

```text
Thanks for waiting. Your case is with [EMAIL] and she will call you. Expect a reply today.
```

---

## 12. Production Tips & Debugging

- Log redaction events by label and count and never log the redacted value itself.
- Fix the source when redactions spike by masking data at indexing time in Module 18's pipeline.
- Test the filter against real retrieved documents and not only synthetic strings.
- Watch for patterns split by streaming and test your buffer with a model that streams one character at a time.

> **Common mistake**
> 
> Filtering only the final response at the API layer while the graph streams raw tokens to the browser through a separate path. The user sees the leak in the stream before the filter runs. The checkpoint also keeps the unredacted text.

---

## 13. Summary

Output filtering scans the model's response for personal data and secrets and system prompt content before it reaches the user. It catches accidental leaks that input validation cannot.

- Redact where possible and filter streamed output by sentence. Treat model output as untrusted when it is rendered or executed.
- It complements input validation so both directions of the conversation are covered.
- This closes Module 25 on Security after API Keys and Secret Management and Authentication and Authorization and Rate Limiting and Input Validation and Output Filtering. Module 26 starts with Unit Testing.

