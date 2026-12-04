# Environment Variables

*AI Engineer › FastAPI › Configuration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/environment-variables-2

Almost every project in this course has needed a database URL a secret key or an API key somewhere. Environment variables are the standard way to keep that configuration out of the code itself.

This topic shows how to read them in Python. It also covers the traps that catch beginners such as every value being a string and missing values quietly becoming None.

![Configuration set outside the code read at runtime through os.environ](../images/environment-variables-2/1786058663770-232521056.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a developer at a Jaipur startup who pastes the production database password into main.py to test something quickly. A week later they delete the line and commit again. The password is still in git history and anyone with access to the repository can find it in an old commit. The only safe fix is to change the password and then read it from an environment variable so it never enters the code again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Configuration differs between development staging and production. Hardcoding values means editing code for each environment. Hardcoding secrets means they leak to anyone who can read the repository or its history.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Environment variables keep configuration and especially secrets outside the codebase. The same code reads different values in each environment without any change.

---

## 2. Core Concepts

### 2.1 What an environment variable is

An environment variable is a named text value such as DATABASE_URL=postgresql://... set in the operating system or by the deployment platform. Every process started from that environment inherits a copy including your FastAPI server.

### 2.2 Reading them in Python

os.environ behaves like a dictionary. os.environ["NAME"] raises KeyError if the variable is missing. os.getenv("NAME") returns None instead and os.getenv("NAME", "default") returns the default you give.

### 2.3 Different values per environment

The same code reads different values in development and production because the environment differs and not the code. On a laptop you might set DEBUG=true while the production server leaves it unset.

### 2.4 Keeping secrets out of source code

A database password or API key set as an environment variable never appears in source files. It is set on the server by the platform such as Docker Kubernetes AWS Elastic Beanstalk or Render.

| Approach | Risk |
|---|---|
| Hardcoded secret in source code | Leaks through the repository and its git history |
| Secret as an environment variable | Kept outside the codebase |
| os.environ["NAME"] | Crashes with KeyError if missing which is good for required values |
| os.getenv("NAME") | Returns None if missing which can hide a mistake |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using environment variables**
> 
> - List every secret and every value that differs between environments.
> - Remove them from the code and give each one a clear uppercase name.
> - Read each one with os.getenv and a safe default or fail at startup if it is required.
> - Convert strings to int or bool yourself.
> - Set the real values in each environment before starting the app.

![A secret hardcoded in code risking leaking via version control a secret as an env var kept out of the codebase entirely](../images/environment-variables-2/1786058665779-886880234.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The same application code reads different environment variables depending on whether it runs on a laptop or on a production server.

![The same code reading different environment variables in development versus production](../images/environment-variables-2/1786058667520-580182469.png)

---

## 5. Examples

### 5.1 A simple example

Reading values with os.getenv and os.environ. The script sets APP_NAME itself so you can run it anywhere. Notice the different behaviour for a missing value.

```python
import os

os.environ["APP_NAME"] = "ticket-api"

print(os.getenv("APP_NAME"))
print(os.getenv("DATABASE_URL", "sqlite:///./local.db"))
print(os.getenv("MISSING_VALUE"))

try:
    os.environ["MISSING_VALUE"]
except KeyError as error:
    print("KeyError", error)

# ticket-api
# sqlite:///./local.db
# None
# KeyError 'MISSING_VALUE'
```

### 5.2 A slightly bigger example

Every environment variable is a string. Numbers need int() and booleans need an explicit check. bool("false") is True because any non empty string is truthy which is a classic bug. Lists are usually stored as comma separated text and split.

```python
import os

os.environ["PORT"] = "8000"
os.environ["DEBUG"] = "false"
os.environ["ALLOWED_ORIGINS"] = "https://app.example.com,http://localhost:3000"

port = os.getenv("PORT")
print(type(port).__name__, port + "1")
print(int(port) + 1)

print(bool(os.getenv("DEBUG")))
print(os.getenv("DEBUG", "false").lower() in ("1", "true", "yes"))

origins = os.getenv("ALLOWED_ORIGINS", "").split(",")
print(origins)

# str 80001
# 8001
# True
# False
# ['https://app.example.com', 'http://localhost:3000']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The Twelve Factor App guidelines published by Heroku engineers say config should live in the environment and not in code. Docker and Kubernetes follow this idea. The same container image runs in staging and production and only the environment variables injected at deploy time differ. Kubernetes can fill those variables from ConfigMaps for normal settings and from Secrets for passwords and keys.

---

## 6. Code Implementation

Reading several configuration values and failing at startup if a required one is missing.

```python
import os
from fastapi import FastAPI

DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./local.db")
SECRET_KEY = os.getenv("SECRET_KEY")
DEBUG = os.getenv("DEBUG", "false").lower() == "true"

if SECRET_KEY is None:
    raise RuntimeError("SECRET_KEY environment variable is required")

app = FastAPI(debug=DEBUG)

@app.get("/config-check")
def config_check():
    return {"database_configured": bool(DATABASE_URL), "debug": DEBUG}
```

---

## 7. Libraries & Ecosystem

- The os module in the Python standard library with os.environ and os.getenv.
- Shell commands such as export on macOS and Linux and $env: in PowerShell for setting variables locally.
- Docker and Kubernetes which inject environment variables into containers at deploy time.
- Secret managers such as AWS Secrets Manager and HashiCorp Vault which often supply the sensitive values in production.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps sensitive values out of source code and version control.
- The same codebase runs in every environment with different values.
- Supported by virtually every hosting platform and container tool.

### 8.2 Limitations

- Every value is a string so numbers and booleans need manual conversion.
- A missing variable silently becomes None with os.getenv unless you check it.
- Many variables set by hand across environments become error prone without tooling.
- Environment variables can show up in crash reports or process listings so they are not perfect secret storage.

### 8.3 Alternatives to consider

The next two topics in this module build on this. .env Files make local development easier and Settings Management uses Pydantic to convert and validate every value in one typed class.

---

## 9. Best Practices

- Never hardcode a secret in source code. Read it from an environment variable.
- Fail loudly at startup if a required variable is missing.
- Give defaults only for safe non secret values such as a local SQLite URL.
- Never return or log secret values even from a debug endpoint.

---

## 10. Real Company Usage

The Twelve Factor App methodology which many platforms follow lists storing config in the environment as one of its twelve factors.

Kubernetes Docker Compose Heroku and AWS Elastic Beanstalk all let you set environment variables for an app as their main configuration mechanism.

GitHub runs secret scanning on repositories and warns when tokens from many providers are pushed. That is a good reminder that hardcoded secrets are noticed quickly by attackers too.

---

## 11. Hands-on Project

This project moves configuration into its own config.py with a small require helper and converts each value to the right type. The endpoint reports settings but never the secret itself.

```python
# config.py
import os

def require(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"{name} environment variable is required")
    return value

APP_ENV = os.getenv("APP_ENV", "development")
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./local.db")
SECRET_KEY = require("SECRET_KEY")
DEBUG = os.getenv("DEBUG", "false").lower() in ("1", "true", "yes")
MAX_UPLOAD_MB = int(os.getenv("MAX_UPLOAD_MB", "5"))

# main.py
from fastapi import FastAPI

import config

app = FastAPI(debug=config.DEBUG)

@app.get("/config-check")
def config_check():
    return {
        "env": config.APP_ENV,
        "debug": config.DEBUG,
        "max_upload_mb": config.MAX_UPLOAD_MB,
        "database_is_sqlite": config.DATABASE_URL.startswith("sqlite"),
    }
```

```bash
# macOS or Linux terminal
fastapi dev main.py
# RuntimeError: SECRET_KEY environment variable is required

export SECRET_KEY=dev-only-secret
export DEBUG=true
fastapi dev main.py

# in a second terminal
curl http://127.0.0.1:8000/config-check
# {"env":"development","debug":true,"max_upload_mb":5,"database_is_sqlite":true}

# one off value for a single run only
MAX_UPLOAD_MB=20 fastapi dev main.py

# Windows PowerShell equivalent of export
# $env:SECRET_KEY = "dev-only-secret"
```

Run it as shown below. The first start fails with a clear message. After setting the variables the endpoint shows the converted values. Try MAX_UPLOAD_MB=ten and see the ValueError at startup which is far better than a crash during a user upload.

---

## 12. Production Tips & Debugging

- If configuration looks wrong in one environment check the variables actually set there and not just the code.
- Remember that a variable exported in one terminal is not visible in another terminal or in an IDE run button.
- Fail fast on a missing required variable instead of continuing with a broken default.
- If a secret is ever committed change it immediately because deleting the line does not remove it from history.

> **Common mistake**
> 
> Writing DEBUG = bool(os.getenv("DEBUG")). Setting DEBUG=false still gives True because "false" is a non empty string. Compare the lowercased text with values such as "true" or "1" instead.

---

## 13. Summary

Environment variables keep configuration and especially secrets outside the codebase so each environment can use different values with no code change.

- Values are always strings and need conversion for other types.
- os.environ["NAME"] raises KeyError while os.getenv returns None or a default.
- Fail loudly on a missing required variable rather than continuing silently.
- The next topic covers .env Files a convenient way to manage these locally during development.

