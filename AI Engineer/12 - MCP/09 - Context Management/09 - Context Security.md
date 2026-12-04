# Context Security

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/context-security

The previous lesson covered memory management. This lesson covers context security. It looks at how to keep secrets and personal data out of the context that a model and possibly another user get to see.

![Sensitive data in context needing protection being redacted or restricted](../images/context-security/1785828383786-168908224.png)

*Find sensitive data and protect it before it lands somewhere it should not.*

---

## 1. Introduction

### 1.1 What is it?

Context security is the practice of keeping sensitive information such as passwords, API keys, Aadhaar or PAN numbers and other personal data out of an AI model's context unless it is truly needed. It also covers keeping one user's context away from another user and treating text that arrives in tool results as data and not as instructions.

### 1.2 Why does it exist?

Context is built from many sources: tool results, resources, prompts and conversation history. Any of them can carry sensitive data by accident. Whatever enters the context may be sent to a model provider, written to logs, saved with the session and shown back to a user.

### 1.3 Why should you learn it?

A leaked credential or a customer's KYC details in a model's context can lead to real damage and to legal trouble. In India the Digital Personal Data Protection Act 2023 makes careless handling of personal data a compliance problem as well as a security one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank shreds old cheque books instead of throwing them in the bin. Nothing on them is secret on its own but together they can be misused. Context security applies the same habit to data flowing into a model's context: mask what is not needed before it leaves your control.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A tool returns a sync log that happens to include a database connection string with a password and a customer's PAN. If it is passed to the model unchanged the password ends up with the model provider, in chat logs and possibly in an answer shown on screen.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context flows through many different sources throughout this course tools resources and conversation history and any one of them could inadvertently introduce sensitive data without deliberate safeguards.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sensitive data | Credentials, secrets and personal data such as Aadhaar, PAN, phone numbers and emails |
| Redaction | Removing or masking sensitive data before it enters context |
| Data minimisation | Returning only the fields a task needs instead of whole records |
| Scoped context | Making sure each user's context holds only their own data |
| Indirect prompt injection | Instructions hidden inside a tool result or document that try to steer the model |

### 3.2 Fundamental principles

Sensitive data usually slips in by accident. An API key sits in a log line. A connection string appears in an error message. A full customer record is returned when only the order status was needed. Each of these lands in the model's context unless something stops it.

![An API key in a tool result and a password in log data both ending up in context](../images/context-security/1785828385554-634746953.png)

*Typical accidental leaks that context security must catch.*

### 3.3 Important components

- Redaction which masks known sensitive patterns before data enters context.
- Data minimisation which avoids fetching sensitive fields at all.
- Scoped context which keeps users' data apart.
- Treating tool output as untrusted data so hidden instructions are not followed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A tool, resource or history store produces some data.
> - The server selects only the fields the task needs.
> - It scans the result for sensitive patterns such as keys, passwords and ID numbers and masks them.
> - It records how many items were masked without logging the values.
> - Only the cleaned result is returned and the host keeps it inside the current user's session.

### 4.2 Internal processing

Redact on the server inside the tool or resource handler. That way the secret never crosses the MCP connection and never reaches the host, the model provider or any log on the way. Redaction in the host is a useful second layer but it should not be the only one.

![A raw tool result scanned for sensitive patterns and redacted before entering context](../images/context-security/1785828387051-307051871.png)

*Scan and mask before the result leaves the server.*

### 4.3 Data flow

Scoped context means user A's history and tool results are never placed in user B's prompt. On a shared HTTP server key every store by the authenticated user and never by something the client can choose freely. A shared cache that ignores the user is the classic way one customer's data shows up in another customer's chat.

![User A seeing only their own data and user B seeing only their own data](../images/context-security/1785828388526-320171206.png)

*Each user's context holds only that user's data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A security filter on the server catches sensitive data before it passes through the client to the model. The host adds a second check and keeps each session's context separate. Logs store redaction counts and never the original values.

![A server security filter catching sensitive data with the AI model never seeing redacted data](../images/context-security/1785828390101-701684794.png)

*Context security sits before data reaches the model's context.*

### 5.2 Component interaction

- The next lesson covers long-running sessions keeping things coherent over time closing out this module.
- This connects directly to resource security covered in Module 6 and tool permissions covered in Module 7 both applying similar risk-based thinking to different primitives.
- It also connects to authentication and authorization covered in Module 12 examining access control at a broader system level.

### 5.3 Scalability considerations

Regex based redaction is fast and can run on every tool result. Heavier detectors such as named entity models cost more so many teams run regex on everything and the heavier check only on free text fields.

### 5.4 Where it fits in production

Every production system handling potentially sensitive data needs deliberate context security to prevent accidental leaks into an AI model's context.

---

## 6. Examples

### 6.1 Beginner example

A simple redaction function that masks a payment gateway style API key in a tool result. The pattern is specific to the key prefix so ordinary long strings such as order ids are left alone.

```python
import re

API_KEY = re.compile(r"\bsk_(?:live|test)_[A-Za-z0-9]{16,}\b")


def redact(text: str) -> str:
    return API_KEY.sub("[REDACTED_API_KEY]", text)


if __name__ == "__main__":
    tool_result = "Payment sync ok using key sk_live_51Habcdef1234567890XYZ for order 7741"
    print("Before:", tool_result)
    print("After: ", redact(tool_result))
```

Output:

```text
Before: Payment sync ok using key sk_live_51Habcdef1234567890XYZ for order 7741
After:  Payment sync ok using key [REDACTED_API_KEY] for order 7741
```

### 6.2 Intermediate example

Scoping conversation history by user so two people sharing one server never see each other's messages. In a real server user_id must come from the authenticated identity and not from a tool argument.

```python
from collections import defaultdict


class ScopedHistory:
    def __init__(self):
        self._by_user = defaultdict(list)

    def add(self, user_id: str, role: str, content: str) -> None:
        self._by_user[user_id].append({"role": role, "content": content})

    def context_for(self, user_id: str) -> list[dict]:
        return list(self._by_user[user_id])


if __name__ == "__main__":
    history = ScopedHistory()
    history.add("asha", "user", "My order 7741 is late")
    history.add("ravi", "user", "Change my delivery address to Indore")
    history.add("asha", "assistant", "Order 7741 is out for delivery")

    for user in ["asha", "ravi"]:
        print(user, "->", [m["content"] for m in history.context_for(user)])
```

Output:

```text
asha -> ['My order 7741 is late', 'Order 7741 is out for delivery']
ravi -> ['Change my delivery address to Indore']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support system for an Indian fintech app masks card numbers, PAN, Aadhaar numbers and API keys inside every tool before results reach the model. It returns only the fields an agent needs and logs how many items were masked per call so the security team can spot a tool that suddenly starts leaking.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete MCP server tool that reads a sync log and masks secrets and personal data before returning it. Redaction counts go to stderr so the stdio channel stays clean. The script calls the tool through the SDK's in-process client.

```python
import asyncio
import logging
import re
import sys

from mcp import Client
from mcp.server.mcpserver import MCPServer

PATTERNS = [
    ("API_KEY", re.compile(r"\b(?:sk|rk)_(?:live|test)_[A-Za-z0-9]{16,}\b")),
    ("AWS_KEY", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("DB_PASSWORD", re.compile(r"(?<=://)([^:/\s]+):([^@\s]+)(?=@)")),
    ("PAN", re.compile(r"\b[A-Z]{5}[0-9]{4}[A-Z]\b")),
    ("AADHAAR", re.compile(r"\b[2-9][0-9]{3}\s?[0-9]{4}\s?[0-9]{4}\b")),
    ("EMAIL", re.compile(r"\b[\w.+-]+@[\w-]+\.[\w.]+\b")),
]


def redact(text: str) -> tuple[str, dict[str, int]]:
    counts = {}
    for label, pattern in PATTERNS:
        replacement = r"\1:[REDACTED_PASSWORD]" if label == "DB_PASSWORD" else f"[REDACTED_{label}]"
        text, n = pattern.subn(replacement, text)
        if n:
            counts[label] = n
    return text, counts


LOG = """2026-11-30 10:02 sync started db=postgres://app:Pa55word@db.internal:5432/orders
2026-11-30 10:03 kyc ok for priya@example.in PAN ABCDE1234F aadhaar 2345 6789 0123
2026-11-30 10:04 payment gateway key sk_live_51Habcdef1234567890XYZ"""

logging.basicConfig(stream=sys.stderr, level=logging.WARNING, format="%(message)s")
log = logging.getLogger("redaction")
log.setLevel(logging.INFO)

mcp = MCPServer("ops-server")


@mcp.tool()
def read_sync_log() -> str:
    """Return the latest sync log with secrets and personal data masked."""
    safe, counts = redact(LOG)
    log.info("redacted %s", counts)
    return safe


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("read_sync_log", {})
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output (stderr line first, then the tool result):

```text
redacted {'API_KEY': 1, 'DB_PASSWORD': 1, 'PAN': 1, 'AADHAAR': 1, 'EMAIL': 1}
2026-11-30 10:02 sync started db=postgres://app:[REDACTED_PASSWORD]@db.internal:5432/orders
2026-11-30 10:03 kyc ok for [REDACTED_EMAIL] PAN [REDACTED_PAN] aadhaar [REDACTED_AADHAAR]
2026-11-30 10:04 payment gateway key [REDACTED_API_KEY]
```

### 7.2 Code explanation

- PATTERNS lists specific detectors: payment style API keys, AWS access key ids, the password part of a connection string, PAN, Aadhaar style 12 digit numbers and emails.
- Specific patterns avoid the mistake of masking every long string which would also hide order ids and hashes the model needs.
- The DB_PASSWORD pattern keeps the username and host and masks only the password so the log stays useful.
- redact returns counts per label so you can monitor redaction without ever logging the secret itself.
- The Aadhaar pattern can also match other 12 digit numbers. Real systems add checksum validation (Aadhaar uses the Verhoeff algorithm) to cut false positives.
- MCPServer is the version 2 name of the high level server. In version 1 it was FastMCP in mcp.server.fastmcp.

### 7.3 Best coding practices

- Redact inside the server before data crosses the MCP connection.
- Prefer not fetching sensitive fields over fetching and masking them.
- Use specific, tested patterns or a detection library instead of one broad regex.
- Log counts and labels, never the masked values.
- Treat text inside tool results as data. Never let it change permissions or trigger other tools without a check.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Microsoft Presidio, an open source library that detects and anonymises PII in text and supports custom recognisers such as PAN.
- detect-secrets, gitleaks and TruffleHog which detect API keys and tokens and are useful for scanning logs and saved transcripts.
- Python's re module for small application specific patterns.

### 8.2 Frameworks

Cloud services such as Google Cloud Sensitive Data Protection and Amazon Comprehend PII detection offer managed detection when you do not want to maintain patterns yourself.

### 8.3 Tools

Run a secret scanner over saved transcripts and logs regularly. It catches leaks your runtime filter missed.

### 8.4 When to use each

Use specific regex patterns in the hot path for known formats. Add Presidio or a managed service for free text where names and addresses appear. Keep custom patterns for formats only your business uses.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Context security prevents accidental leaks of sensitive data into an AI model's context.
- Scoped context prevents inappropriate information sharing between different users.

### 9.2 Drawbacks

- Redaction patterns can miss novel or unexpected forms of sensitive data.
- Overly aggressive redaction can remove genuinely useful non-sensitive information by mistake.

### 9.3 Trade-offs

Context security trades some added filtering overhead and occasional false positives for significantly reduced risk of leaking sensitive information.

### 9.4 Common mistakes

- Assuming context is safe without any deliberate scanning or minimisation.
- Redacting too late after the data has already been logged or saved with the session.
- Using one broad pattern that masks everything long and breaks useful ids.
- Following instructions that appear inside a fetched document or tool result.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies redaction as early as possible in the data flow before sensitive information can be logged persisted or included in context.

### 10.2 Optimization techniques

Use well-tested detection patterns for common sensitive data types supplementing with custom patterns only where genuinely needed.

### 10.3 Performance recommendations

Keep redaction scanning efficient since it needs to run on every piece of data flowing into context without adding significant latency.

---

## 11. Real Company Usage

### 11.1 Microsoft Presidio

Presidio is Microsoft's open source framework for detecting and anonymising PII. Teams use it to clean text before sending it to a model, which is exactly the redaction step in this lesson.

### 11.2 GitHub secret scanning

GitHub scans repositories for known token formats and works with providers to revoke leaked keys. Its prefix based detection is the same idea as the specific key patterns used in the code here.

### 11.3 MCP specification guidance

The MCP specification's security guidance says servers must validate inputs and control access, and that clients should treat tool annotations and tool output from untrusted servers with care. Context security is how you apply that guidance to data.

### 11.4 Production architecture

A typical production system applies redaction and scoping consistently across every context source treating this as a mandatory safeguard rather than optional.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context pipeline that redacts sensitive patterns from a tool result before it enters the assembled context.

### 12.2 Step-by-step implementation

1. Build a simple redaction function catching common sensitive patterns.
2. Simulate a tool result containing an accidentally included sensitive value.
3. Apply redaction before this result gets added to the assembled context.
4. Confirm the final context never contains the original sensitive value.

### 12.3 Production-ready approach

A production-ready approach applies redaction and scoping consistently at every context source treating this as a mandatory safeguard rather than an afterthought.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is redaction applied to tool results but not to error messages. A failed database call then returns the full connection string in the exception text and the model sees it.

### 13.2 Debugging techniques

When reviewing a server send a test record full of fake secrets through every tool, resource and error path and check what reaches the client. Anything that comes back unmasked is a gap.

### 13.3 Monitoring

Track redaction trigger rates giving visibility into how often sensitive data is actually being caught and filtered.

### 13.4 Logging

Log redaction events themselves without logging the actual sensitive data they caught preserving useful signal without duplicating the risk.

### 13.5 Security

Apply redaction and scoping consistently across every single context source never assuming one source is inherently safe.

### 13.6 Cost optimization

Preventing a sensitive data leak through proper context security avoids the significant cost of a real security or compliance incident.

---

## 14. Summary

### 14.1 Key takeaways

- Context security identifies and protects sensitive data from entering an AI model's context.
- Redaction removes or masks sensitive patterns before they reach context.
- Scoped context prevents inappropriate information sharing between different users.

### 14.2 Important points to remember

- Apply redaction as early as possible in the data flow before logging or persisting sensitive data.
- Audit every context source consistently since any one could introduce a leak.
- The next lesson covers long-running sessions keeping things coherent over time closing out this module.

### 14.3 Quick revision

Context security identifies and redacts sensitive data before it enters an AI model's context and scopes context appropriately between different users. The next lesson covers long-running sessions keeping things coherent over time closing out this module.

