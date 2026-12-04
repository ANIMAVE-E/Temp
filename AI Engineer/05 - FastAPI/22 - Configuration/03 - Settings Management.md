# Settings Management

*AI Engineer › FastAPI › Configuration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/settings-management

Scattered os.getenv calls work but they return plain strings and never complain when a value is missing or wrong. Pydantic Settings is built on the same BaseModel you learned in the Pydantic module and brings typing and validation to configuration.

It turns configuration into one central typed object. Every setting the app needs is listed in one class and checked once when the app starts. That object is easy to reuse and easy to replace in tests just like the models covered earlier in this course.

![A BaseSettings class reading and validating environment variables one typed reusable settings object](../images/settings-management/1786058769396-67145621.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had os.getenv calls spread across a dozen files. One of them misspelled the variable name and silently got None instead of an error. The bug showed up weeks later in production as a confusing failure far from the real cause. After moving every setting into one Pydantic Settings class the same mistake would have stopped the app at startup with a clear message naming the missing field.

### 1.2 The business problem

> 💡 **The business problem**
> 
> os.getenv gives you no type conversion and no validation. A port number arrives as a string and a typo in a variable name returns None. Configuration mistakes slip through quietly until they cause a bug that is hard to trace.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pydantic Settings gathers configuration into one typed and validated object. Mistakes are caught when the app starts instead of somewhere in the middle of a request.

---

## 2. Core Concepts

### 2.1 BaseSettings just like BaseModel

BaseSettings from the pydantic-settings package works like BaseModel but fills its fields from environment variables. A field named database_url is filled from DATABASE_URL. Matching is case insensitive by default and you can add a prefix such as SHOP_ with env_prefix so variables from different services do not clash.

### 2.2 Automatic type conversion

A field typed as int or bool is converted from the string in the environment. For booleans the values true and 1 and yes and on all become True. A value that cannot be converted such as lots for an int field raises a ValidationError that names the field.

### 2.3 Validation at startup

A required field with no default must be present or the Settings object cannot be created. To make the app fail at startup and not on the first request create the settings object during startup such as in the lifespan function. If you only create it lazily inside a dependency the error appears on the first request instead.

### 2.4 Injecting settings as a dependency

A get_settings function decorated with functools.lru_cache returns the same Settings object every time. Wrapping it with Depends from the Dependency Injection module injects that object into any endpoint. In tests you can swap it with app.dependency_overrides.

### 2.5 Reading a .env file and hiding secrets

Setting env_file in model_config makes Pydantic Settings read the .env file from the previous topic by itself. Real environment variables still take priority over values in the file. Typing a field as SecretStr keeps it out of logs and error messages because it prints as stars. Call get_secret_value only where the real value is needed.

| Approach | Behaviour on a Bad Config Value |
|---|---|
| Scattered os.getenv | Returns None or a wrong string with no error |
| Pydantic Settings | Raises a ValidationError naming the field |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Pydantic Settings**
> 
> - Define a class that inherits from BaseSettings with typed fields for every configuration value.
> - Set env_file and any env_prefix in model_config.
> - Create the settings once at startup through a cached get_settings function.
> - Inject it into endpoints with Depends wherever configuration is needed.

![Manual os.getenv calls scattered everywhere with no real validation a Settings class centralized typed and validated](../images/settings-management/1786058771333-361941344.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Environment variables and the .env file feed one Settings class. The class is validated once at startup and the cached object is injected into every endpoint that needs configuration.

![A get_settings function wrapped in Depends injected into any endpoint needing configuration](../images/settings-management/1786058773006-791636292.png)

---

## 5. Examples

### 5.1 A simple example

A Settings class read from environment variables. The int and bool fields are converted from strings and a bad value raises a ValidationError that names the field.

```python
import os
from pydantic import ValidationError
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    database_url: str
    max_connections: int = 10
    debug: bool = False

os.environ["DATABASE_URL"] = "postgresql://localhost/shop"
os.environ["MAX_CONNECTIONS"] = "25"
os.environ["DEBUG"] = "yes"

settings = Settings()
print(settings.max_connections, type(settings.max_connections).__name__)
print(settings.debug, type(settings.debug).__name__)

os.environ["MAX_CONNECTIONS"] = "lots"
try:
    Settings()
except ValidationError as exc:
    print(exc.errors()[0]["loc"], exc.errors()[0]["type"])
```

Output:

```text
25 int
True bool
('max_connections',) int_parsing
```

### 5.2 A slightly bigger example

Settings injected as a dependency and replaced in a test with dependency_overrides. No environment variables need to be changed for the test.

```python
from functools import lru_cache
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    app_name: str = "Orders API"
    debug: bool = False

@lru_cache
def get_settings() -> Settings:
    return Settings()

app = FastAPI()

@app.get("/info")
def info(settings: Settings = Depends(get_settings)):
    return {"app": settings.app_name, "debug": settings.debug}

def get_test_settings() -> Settings:
    return Settings(app_name="Orders API (test)", debug=True)

app.dependency_overrides[get_settings] = get_test_settings
print(TestClient(app).get("/info").json())
```

Output:

```text
{'app': 'Orders API (test)', 'debug': True}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team moved from scattered os.getenv calls to one Pydantic Settings class. On the next deployment the app refused to start in one environment because two required variables were missing. Both had been silently wrong for weeks under the old approach.

---

## 6. Code Implementation

A central typed Settings class using the current pydantic-settings v2 style with SettingsConfigDict. Older tutorials use an inner class Config which is the Pydantic v1 style. The lifespan function creates the settings at startup so a missing value stops the app before it serves any request.

```python
from contextlib import asynccontextmanager
from functools import lru_cache
from fastapi import Depends, FastAPI
from pydantic import SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str
    secret_key: SecretStr
    debug: bool = False

@lru_cache
def get_settings() -> Settings:
    return Settings()

@asynccontextmanager
async def lifespan(app: FastAPI):
    get_settings()
    yield

app = FastAPI(lifespan=lifespan)

@app.get("/config-check")
def config_check(settings: Settings = Depends(get_settings)):
    return {"database_configured": bool(settings.database_url), "debug": settings.debug}
```

---

## 7. Libraries & Ecosystem

- pydantic-settings the separate package that provides BaseSettings and SettingsConfigDict on top of Pydantic v2.
- functools.lru_cache to create the settings object once and reuse it across requests.
- python-dotenv which pydantic-settings uses under the hood to read the env_file.
- SecretStr from Pydantic for values such as keys and passwords that should never be printed.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Centralizes every configuration value in one clear typed discoverable place.
- Catches missing or malformed configuration immediately at startup not silently later.
- Reuses the exact same familiar Pydantic model patterns already covered throughout this course.

### 8.2 Limitations

- Adds a little setup compared to plain os.getenv calls.
- A very large number of settings can make one class hard to read unless you group them into nested models.
- Needs the separate pydantic-settings package which is easy to forget in requirements.

### 8.3 Alternatives to consider

For a tiny script with one or two values plain os.getenv calls are simpler. This pattern earns its place as configuration grows.

---

## 9. Best Practices

- Move every configuration value into one Settings class once an app has more than a handful.
- Cache the settings with lru_cache and create it at startup so errors show up early.
- Keep required fields required with no default so a missing value fails clearly.
- Type secrets as SecretStr so they do not leak into logs.

---

## 10. Real Company Usage

The FastAPI documentation recommends pydantic-settings with a cached get_settings dependency and many production FastAPI apps follow that pattern.

Teams often move from scattered os.getenv calls to a Settings class after a confusing configuration bug in production.

A Settings class also works as up to date documentation because it lists every setting the app needs with its type and default.

---

## 11. Hands-on Project

Here is a self contained version you can run as is. It writes a temp .env file with a missing value to show the startup failure and then a complete one to show the working app. env_prefix means every variable starts with SHOP_. TestClient lets a plain Python script call the app without starting a server. The Testing module covers it in depth later.

```python
import os
import tempfile
from contextlib import asynccontextmanager
from functools import lru_cache
from pathlib import Path
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient
from pydantic import SecretStr, ValidationError
from pydantic_settings import BaseSettings, SettingsConfigDict

ENV_FILE = Path(tempfile.mkdtemp()) / ".env"

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=ENV_FILE, env_prefix="SHOP_", extra="ignore")

    database_url: str
    secret_key: SecretStr
    debug: bool = False
    max_upload_mb: int = 5

@lru_cache
def get_settings() -> Settings:
    return Settings()

@asynccontextmanager
async def lifespan(app: FastAPI):
    get_settings()
    yield

app = FastAPI(lifespan=lifespan)

@app.get("/config-check")
def config_check(settings: Settings = Depends(get_settings)):
    return {
        "database_configured": bool(settings.database_url),
        "debug": settings.debug,
        "max_upload_mb": settings.max_upload_mb,
    }

if __name__ == "__main__":
    ENV_FILE.write_text("SHOP_DEBUG=true\n")
    try:
        with TestClient(app):
            pass
    except ValidationError as exc:
        print("startup failed, missing:", [e["loc"][0] for e in exc.errors()])

    get_settings.cache_clear()
    ENV_FILE.write_text(
        "SHOP_DATABASE_URL=postgresql://localhost/shop\n"
        "SHOP_SECRET_KEY=local-dev-secret\n"
        "SHOP_DEBUG=true\n"
        "SHOP_MAX_UPLOAD_MB=20\n"
    )
    with TestClient(app) as client:
        print(client.get("/config-check").json())
        print(repr(get_settings().secret_key))
```

Run the file. The first start fails and names both missing fields. The second start works and the secret prints only as stars:

```text
startup failed, missing: ['database_url', 'secret_key']
{'database_configured': True, 'debug': True, 'max_upload_mb': 20}
SecretStr('**********')
```

get_settings.cache_clear is needed between the two runs because lru_cache would otherwise keep returning the first object. You will use the same call in tests that change settings.

---

## 12. Production Tips & Debugging

- If startup fails with a ValidationError that is the point. Read the field names in the error and set those variables.
- Create the settings at startup and cache it rather than building it on every request.
- Keep the Settings class as the single source of truth for every configuration value.
- If a value seems ignored check for an env_prefix and check that a real environment variable is not overriding the .env file.

> **Common mistake**
> 
> Keeping old os.getenv calls around after adding a Settings class. Values read that way skip validation and the benefit of having one checked source of configuration is lost.

---

## 13. Summary

Pydantic Settings gathers configuration into one typed and validated object and catches mistakes at startup instead of later.

- It builds on the same BaseModel patterns covered earlier in this course.
- Cache the settings object and inject it with Depends and override it in tests.
- This completes Module 22. The next module covers Database and connects FastAPI to real persistent storage.

