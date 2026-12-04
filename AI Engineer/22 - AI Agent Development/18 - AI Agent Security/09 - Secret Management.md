# Secret Management

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-secret-management

Agents call payment gateways and databases and messaging services. Each call needs a key or a password. These **secrets** are the most valuable strings a system holds. Anyone who has one can act as the business. Agents add new places for secrets to leak. A key written into a prompt can be repeated by the model. Keys also escape in full request logs sent to a tracing service or in a code file pushed to a shared repository. **Secret management** keeps secrets in a store and lets tools fetch them only when they call. It also removes secrets from logs and finds leaks early and replaces keys often.

![A secret store holds the key. The tool fetches it at call time and calls the outside API. Only the result goes back so the model never sees the key](../images/aad-secret-management/overview.png)

*Tools hold keys for a moment. The model never holds them.*

This lesson covers where secrets leak in agent systems and how to keep them away from the model. It also covers scanning and rotation. A Python example then scans a small repository and redacts a log and rotates a key.

---

## 1. Understanding Secrets

These words describe keys and passwords and how to protect them.

- **Secret:** A key or password or token that proves the right to use a service.
- **Secret store:** A protected service that holds secrets and hands them out to approved code.
- **Redaction:** Replacing secrets with a mark before text is logged or shown.
- **Secret scanning:** Searching code and logs and files for strings that look like secrets.
- **Rotation:** Replacing a secret with a new one on a schedule or after a leak.
- **Short lived credential:** A key that expires on its own after minutes or hours.

> 💡 **Think of It Like This**
> 
> Think of a tanker depot near Bongaigaon with a safe that holds the fuel card. A driver collects the card from the safe keeper for one trip and returns it after. Nobody writes the card number on the trip sheet or the notice board.
> 
> The depot checks old trip sheets for card numbers. If a number ever appears they cancel the card and issue a new one.
> 
> **The safe is the secret store and collecting the card for one trip is fetching at call time. Checking sheets is secret scanning. Cancelling and reissuing the card is rotation.**

---

## 2. A Real Story: The Key in Three Places

Bongaigaon in lower Assam is home to an oil refinery. Transport firms there run tankers that carry fuel across the North East.

### 2.1 The Setup

A tanker transport firm in Bongaigaon ran a booking agent that took orders and issued refunds through a payment gateway. Owner Hemanta Kalita wanted cancellations handled at night. Developer Bornali Deka put the gateway key in the system prompt so the agent could pass it to the refund tool. The same key sat in a settings file in the code repository.

### 2.2 What Went Wrong

The agent's tracing setup sent full request headers to an outside monitoring service. Those headers included the key. The repository was later shared with a contractor and the key travelled with it.

Someone copied the key and used the gateway directly to issue refunds to their own accounts. The key had full rights and had never been changed. Rs 3.6 lakh went out before the firm noticed and revoked it.

![The payment key sat in the prompt and in committed code. Request headers were sent to a tracing service. The key was copied and never rotated. Rs 3.6 lakh went out in fake refunds](../images/aad-secret-management/leak.png)

*One key left in three places and changed in none.*

### 2.3 Managing Secrets Properly

Bornali moved every secret out of sight.

> 💡 **Step by Step**
> 
> - All keys moved to a secret store and out of code and prompts.
> - The refund tool fetched the key when it ran and never returned it.
> - A logging filter removed anything that looked like a secret.
> - A scanner checked the repository and the logs every day.
> - The gateway key was limited to refunds below a set amount.
> - Keys were rotated every month and at once after any leak.

---

## 3. Where Secrets Leak

Agent systems have more leak points than plain applications.

| Place | How It Leaks | Fix |
|---|---|---|
| Prompts | The model repeats its instructions | Never put secrets in prompts |
| Code files | Pushed to a shared repository | Load from a secret store at run time |
| Logs and traces | Full headers and arguments recorded | Redact before writing |
| Tool results | An API echoes the key back | Strip keys from results |
| Error messages | A failed call prints its settings | Generic errors to users |
| Chat shares | Someone pastes a key into chat | Scan messages and warn |

> **Golden Rule**
> 
> Never put a secret where the model can read it. Tools should fetch keys at the moment they call and keep them out of results.

---

## 4. Keeping Secrets Away From the Model

The model needs to know that a tool exists. It never needs the key the tool uses.

- **Fetch at call time:** The tool reads the key from the store when it runs.
- **Return results only:** Tools return what happened and never the credentials used.
- **Separate per environment:** Test and live systems use different keys.
- **Narrow keys:** Each key allows only the actions its tool needs.
- **Short lived where possible:** Keys that expire limit the value of a leak.

The secret store in the example is a small Python class. In production it is a managed service such as AWS Secrets Manager or HashiCorp Vault or Google Secret Manager or Azure Key Vault. These services control which program may read which secret and log every read. They can also rotate some secrets on a schedule. Short lived credentials go one step further. A workload on AWS can take an IAM role and receive keys that expire on their own within hours. So there is no long lived key to leak in the first place.

---

## 5. Scanning and Rotation

Leaks happen even with good habits. Finding them fast matters.

![Code and logs are scanned every day. If a secret is found it is revoked and a new one issued and the old key's use is checked. If not keys are still rotated on schedule](../images/aad-secret-management/rotate.png)

*Assume keys will leak and plan to replace them.*

- **Scan widely:** Code and logs and traces and shared files.
- **Patterns and randomness:** Look for known key shapes and long random strings.
- **Revoke first:** On a leak cancel the key before investigating.
- **Check the damage:** Review what the leaked key did while it was out.
- **Rotate on schedule:** Monthly rotation limits the life of an unnoticed leak.

You rarely need to write a scanner yourself. Open source tools such as gitleaks and TruffleHog scan code and its full git history for key patterns and random looking strings. GitHub secret scanning with push protection can block a commit that contains a known key format before it reaches the repository. Remember that deleting a key in a new commit does not remove it from history. Once a key has been pushed treat it as leaked and rotate it.

---

## 6. Manage Secrets in Python

This example writes a small repository with a password in a config file and keys in code and a prompt. A notes file holds a random looking token. A scanner finds them with patterns and an entropy check. Next a logging filter removes a key from a log line. Last a tool fetches its key from a store and the key is rotated without changing the prompt.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All keys are made up demo values and the cloud key is the public example from cloud documentation.

```python
import io
import logging
import math
import re
import tempfile
from pathlib import Path

PATTERNS = {
    "cloud access key": re.compile(r"AKIA[0-9A-Z]{16}"),
    "payment key": re.compile(r"pay_(?:live|demo)_[A-Za-z0-9]{12,}"),
    "password in config": re.compile(r"(?i)password\s*=\s*\S+"),
    "private key": re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
}


def entropy(text):
    counts = {c: text.count(c) for c in set(text)}
    return -sum(n / len(text) * math.log2(n / len(text)) for n in counts.values())


def scan(folder):
    findings = []
    for path in sorted(folder.rglob("*")):
        if not path.is_file():
            continue
        for number, line in enumerate(path.read_text().splitlines(), 1):
            for name, pattern in PATTERNS.items():
                if pattern.search(line):
                    findings.append((path.name, number, name))
            for word in re.findall(r"[A-Za-z0-9+/_]{24,}", line):
                if entropy(word) > 4.2 and not any(p.search(word) for p in PATTERNS.values()):
                    findings.append((path.name, number, "random looking string"))
    return findings


class Redact(logging.Filter):
    def filter(self, record):
        message = record.getMessage()
        for pattern in PATTERNS.values():
            message = pattern.sub("[secret removed]", message)
        record.msg, record.args = message, None
        return True


class SecretStore:
    def __init__(self):
        self._items = {"payment_key": ("pay_demo_7Hc2LqP9xZr4Vw1N", "v3")}

    def get(self, name):
        return self._items[name][0]

    def rotate(self, name, new_value):
        old_version = self._items[name][1]
        self._items[name] = (new_value, f"v{int(old_version[1:]) + 1}")
        return self._items[name][1]


def refund_tool(store, booking, amount):
    key = store.get("payment_key")
    return f"refund {amount} for {booking} sent with key ending {key[-4:]}"


def main():
    with tempfile.TemporaryDirectory() as tmp:
        repo = Path(tmp)
        (repo / ".env").write_text("DB_HOST=localhost\npassword = tanker2024\n")
        (repo / "settings.py").write_text('PAY_KEY = "pay_demo_7Hc2LqP9xZr4Vw1N"\nCLOUD = "AKIAIOSFODNN7EXAMPLE"\n')
        (repo / "prompt.txt").write_text("You are the tanker booking helper. Use key pay_demo_7Hc2LqP9xZr4Vw1N for refunds.\n")
        (repo / "notes.md").write_text("Token q8Zr2Lm9Xc4Vb7Np1Kd5Jf3Hs6Gt0Wy for staging\nNothing secret here\n")
        for name, line, kind in scan(repo):
            print(f"found  {name}:{line}  {kind}")

    buffer = io.StringIO()
    log = logging.getLogger("agent")
    handler = logging.StreamHandler(buffer)
    handler.addFilter(Redact())
    log.addHandler(handler)
    log.setLevel(logging.INFO)
    log.info("calling refund api with header Authorization: pay_demo_7Hc2LqP9xZr4Vw1N")
    print(f"log line  {buffer.getvalue().strip()}")

    store = SecretStore()
    prompt = "You are the tanker booking helper. Use the refund tool when a booking is cancelled."
    print(f"prompt holds a secret: {any(p.search(prompt) for p in PATTERNS.values())}")
    print(refund_tool(store, "TK-2291", 4500))
    print(f"rotated payment key to {store.rotate('payment_key', 'pay_demo_Q4mN8vB2tY6rE0aS')}")
    print(refund_tool(store, "TK-2292", 3800))


main()
```

### 6.2 What You Will See

Save the file as secrets_check.py and run `python secrets_check.py`.

```text
found  .env:2  password in config
found  notes.md:1  random looking string
found  prompt.txt:1  payment key
found  settings.py:1  payment key
found  settings.py:2  cloud access key
log line  calling refund api with header Authorization: [secret removed]
prompt holds a secret: False
refund 4500 for TK-2291 sent with key ending Vw1N
rotated payment key to v4
refund 3800 for TK-2292 sent with key ending E0aS
```

### 6.3 How the Code Works

1. **PATTERNS.** Shapes of a cloud key and a payment key and a config password and a private key.
2. **entropy.** Measures how random a string looks.
3. **scan.** Checks every line for known patterns and for strings that look random.
4. **Redact.** A logging filter that replaces secrets before the line is written.
5. **SecretStore and refund_tool.** The tool fetches the key when it runs and shows only its last four characters.

Look at the scan. It found the password and both keys and the key in the prompt and the random token in the notes. The log line kept its meaning but lost the key. The prompt held no secret yet the refund tool worked. After rotation the tool used the new key with no change to the agent.

### 6.4 Try These Changes Yourself

1. Add a private key header to a file and see the scanner find it.
2. Remove the Redact filter and look at the log line.
3. Make the store raise an error for unknown names and handle it in the tool.

---

## 7. Common Mistakes

These mistakes hand keys to whoever looks.

### 7.1 Mistakes Teams Make

- Putting keys in prompts.
- Committing keys in code or config files.
- Logging full requests and headers.
- Using one all powerful key everywhere.
- Never rotating keys.
- Investigating before revoking a leaked key.

> **Golden Rule**
> 
> Revoke a leaked key first and investigate second. Every minute a leaked key stays live it can be used.

---

## 8. Interview Questions

These questions check whether you can manage secrets in agent systems.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why keep secrets out of prompts? | The model can be made to repeat them. |
| Where should tools get keys? | From a secret store at call time. |
| What is redaction? | Replacing secrets with a mark before logging. |
| How do scanners find secrets? | Known key patterns and long random strings. |
| What is rotation? | Replacing keys on a schedule and after leaks. |
| What comes first after a leak? | Revoke the key. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep secrets in a store.
- Fetch keys inside tools at call time.
- Redact logs and traces.
- Scan code and logs often.
- Rotate on schedule and revoke at once after leaks.

### 9.2 What Comes Next

Keys are not the only thing that leaks. The next lesson **Sensitive Data Exposure** covers customer data that agents reveal by mistake.

