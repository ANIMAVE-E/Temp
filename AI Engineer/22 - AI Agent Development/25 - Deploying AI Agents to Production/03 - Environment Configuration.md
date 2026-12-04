# Environment Configuration

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-environment-configuration

One container image runs in development and staging and production. Each place needs different values. Staging must send messages through a test gateway and production through the real one. Production has a larger budget and a stricter step limit. If these values are written inside the code then every change needs a new build and mistakes slip in. **Environment configuration** keeps such values outside the code. They come from safe defaults and a file per environment and environment variables set where the container runs. The agent reads them once at startup and checks every value. A missing key or a wrong type stops the agent before it serves anyone.

![Safe defaults live in code. A config file per environment overrides them. Environment variables override the file. Types and rules are checked at start. The agent starts or refuses with clear errors](../images/aad-environment-configuration/overview.png)

*Values outside code and checked at startup.*

This lesson covers which values to move out of code and where they come from. It also covers checking values at startup. A Python example then loads config for three startups and stops two of them with clear errors.

---

## 1. Understanding Configuration

These words describe how an agent gets its settings.

- **Configuration:** Values that change between environments but not between builds.
- **Environment variable:** A named value given to a process by the system that starts it.
- **Override order:** Which source wins when a value is set in more than one place.
- **Schema:** The list of settings with their types and rules.
- **Fail fast:** Stopping at startup when config is wrong instead of failing later.
- **Feature switch:** A setting that turns a feature on or off without new code.

> 💡 **Think of It Like This**
> 
> Think of a boat operator at Karwar beach who runs trips to the islands. The boat and engine are the same every day. Each morning the harbour office gives him a slip with that day's route and the number of seats and the weather limit.
> 
> Before leaving he reads the slip. If the slip is missing or the seat count looks wrong he does not start the engine.
> 
> **The boat is the image. The morning slip is the configuration. Refusing to start on a bad slip is failing fast.**

---

## 2. A Real Story: The Wrong Gateway

Karwar is the headquarters of Uttara Kannada district in Karnataka. Its beaches and islands draw visitors from Goa and Bengaluru.

### 2.1 The Setup

A tour operator in Karwar used an agent to book island boat trips and send SMS updates when weather changed. Owner Prakash Harikantra wanted tourists informed without staff calling each one. Developer Sneha Naik kept settings in one file that each environment copied and edited.

### 2.2 What Went Wrong

During a test of bad weather handling the staging agent sent cancellation messages. Staging had copied the production file and still pointed at the live SMS gateway. Forty real tourists were told their trips were cancelled. A week later a typo set the step limit to ten as a word. The agent only crashed when a long booking reached that line.

Staff spent the evening calling tourists and handling refund requests for trips that were never cancelled.

![Staging copied production settings. The live SMS gateway was used in a test run. Real tourists got test cancellations. Staff took calls and refunds all evening](../images/aad-environment-configuration/wrongsms.png)

*One copied file sent real messages.*

### 2.3 Checked Config

Sneha moved settings out of copied files and checked them at startup.

> 💡 **Step by Step**
> 
> - Each setting was listed in a schema with its type and rules.
> - Safe defaults lived in code and only for harmless values.
> - Values per environment came from environment variables.
> - Keys came from a secret store and were never in files.
> - The agent checked every value at startup and listed all errors.
> - Staging refused to start unless it used the SMS sandbox.

---

## 3. What Belongs in Config

Anything that changes between environments goes outside the code.

![Agent config includes model name and limits and service URLs per environment and secrets from a secret store and feature switches](../images/aad-environment-configuration/kinds.png)

*Values that differ by place.*

| Kind | Example | Default Allowed |
|---|---|---|
| Model and limits | MODEL_NAME and MAX_STEPS | Limits yes and model no |
| Service URLs | SMS_BASE_URL | No |
| Secrets | SMS_API_KEY | Never |
| Budgets | DAILY_BUDGET_RS | Yes if small |
| Feature switches | LOG_PROMPTS | Yes and set to the safe side |

> **Golden Rule**
> 
> Only give defaults to values where a wrong guess is harmless. A missing gateway URL should stop the agent and never fall back to some address.

---

## 4. Where Values Come From

Most teams use a simple override order.

1. Safe defaults written in code.
2. A config file for the environment stored in version control.
3. Environment variables set by the platform that runs the container.
4. Secrets injected from a secret store at start.

Later sources win. The agent should print its final config at startup with secrets masked so anyone can see what it is running with.

---

## 5. Checking at Startup

Config errors found at startup are cheap. Those found during a run are costly.

- **Required values:** Stop if any is missing.
- **Types:** Numbers must be numbers and switches must be true or false values.
- **Allowed values:** APP_ENV can only be dev or staging or prod.
- **Cross checks:** Staging must use sandboxes and production must not.
- **All errors at once:** List every problem so one restart fixes them all.

Most Python agents do not write this checking by hand. The `pydantic-settings` package reads environment variables into a typed class and checks them in one step. Field names match variable names without caring about case. `SecretStr` keeps the key hidden when the settings are printed. Fields without a default are required.

```python
from typing import Literal

from pydantic import SecretStr, ValidationError
from pydantic_settings import BaseSettings


class AgentSettings(BaseSettings):
    app_env: Literal["dev", "staging", "prod"]
    model_name: str
    sms_base_url: str
    sms_api_key: SecretStr
    max_steps: int = 12
    daily_budget_rs: int = 500
    log_prompts: bool = False


try:
    settings = AgentSettings()
except ValidationError as exc:
    print(f"agent refuses to start with {exc.error_count()} config errors")
    for err in exc.errors():
        print(" ", err["loc"][0], err["msg"])
```

Started with `APP_ENV=production` and `MAX_STEPS=ten` and no model name or key it prints all four problems and stops.

```text
agent refuses to start with 4 config errors
  app_env Input should be 'dev', 'staging' or 'prod'
  model_name Field required
  sms_api_key Field required
  max_steps Input should be a valid integer, unable to parse string as an integer
```

Cross checks such as staging must use the SMS sandbox still need a few lines of your own. Pydantic lets you add them as a model validator on the same class. The example below writes everything by hand so each step is visible.

---

## 6. Load and Check Config in Python

This example lists seven settings in a schema. Values come from a config file kept in version control and then from environment variables given as a dictionary. Three startups are tried. Staging points at the live gateway. Production has typos and a missing key. The last one is correct and prints its config with the key masked.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. In a real agent the dictionary would be `os.environ`.

```python
from dataclasses import dataclass


@dataclass
class Setting:
    name: str
    kind: type
    required: bool = True
    default: object = None
    secret: bool = False
    choices: tuple = ()


SCHEMA = [
    Setting("APP_ENV", str, choices=("dev", "staging", "prod")),
    Setting("MODEL_NAME", str),
    Setting("SMS_BASE_URL", str),
    Setting("SMS_API_KEY", str, secret=True),
    Setting("MAX_STEPS", int, required=False, default=12),
    Setting("DAILY_BUDGET_RS", int, required=False, default=500),
    Setting("LOG_PROMPTS", bool, required=False, default=False),
]

DEFAULTS_FILE = {"MODEL_NAME": "model-large", "MAX_STEPS": "12"}


def parse(setting, raw):
    if setting.kind is bool:
        if raw.lower() in ("1", "true", "yes"):
            return True
        if raw.lower() in ("0", "false", "no"):
            return False
        raise ValueError("expected true or false")
    if setting.kind is int and not raw.isdigit():
        raise ValueError("expected a whole number")
    value = setting.kind(raw)
    if setting.choices and value not in setting.choices:
        raise ValueError(f"must be one of {', '.join(setting.choices)}")
    return value


def load(env):
    merged = dict(DEFAULTS_FILE)
    merged.update(env)
    config, errors = {}, []
    for s in SCHEMA:
        raw = merged.get(s.name)
        if raw is None:
            if s.required:
                errors.append(f"{s.name} is missing")
            else:
                config[s.name] = s.default
            continue
        try:
            config[s.name] = parse(s, raw)
        except ValueError as exc:
            errors.append(f"{s.name}={raw!r} {exc}")
    if not errors and config["APP_ENV"] == "prod":
        if "sandbox" in config["SMS_BASE_URL"]:
            errors.append("prod must not use the SMS sandbox")
        if config["LOG_PROMPTS"]:
            errors.append("prod must not log prompts")
    if not errors and config["APP_ENV"] != "prod" and "sandbox" not in config["SMS_BASE_URL"]:
        errors.append(f"{config['APP_ENV']} must use the SMS sandbox")
    return config, errors


def masked(config):
    secret_names = {s.name for s in SCHEMA if s.secret}
    return {k: ("****" + v[-4:] if k in secret_names else v) for k, v in config.items()}


CASES = {
    "staging pointed at live SMS": {
        "APP_ENV": "staging",
        "SMS_BASE_URL": "https://sms.example.in/v1",
        "SMS_API_KEY": "live-key-7781",
    },
    "prod with typos": {
        "APP_ENV": "production",
        "SMS_BASE_URL": "https://sms.example.in/v1",
        "MAX_STEPS": "ten",
        "LOG_PROMPTS": "maybe",
    },
    "prod correct": {
        "APP_ENV": "prod",
        "SMS_BASE_URL": "https://sms.example.in/v1",
        "SMS_API_KEY": "live-key-7781",
        "DAILY_BUDGET_RS": "2000",
    },
}


def main():
    for name, env in CASES.items():
        config, errors = load(env)
        print(f"Startup: {name}")
        if errors:
            for e in errors:
                print(f"  ERROR {e}")
            print("  agent refuses to start")
        else:
            for k, v in masked(config).items():
                print(f"  {k:<16} {v}")
            print("  agent starts")
        print()


main()
```

### 6.2 What You Will See

Save the file as config_check.py and run `python config_check.py`.

```text
Startup: staging pointed at live SMS
  ERROR staging must use the SMS sandbox
  agent refuses to start

Startup: prod with typos
  ERROR APP_ENV='production' must be one of dev, staging, prod
  ERROR SMS_API_KEY is missing
  ERROR MAX_STEPS='ten' expected a whole number
  ERROR LOG_PROMPTS='maybe' expected true or false
  agent refuses to start

Startup: prod correct
  APP_ENV          prod
  MODEL_NAME       model-large
  SMS_BASE_URL     https://sms.example.in/v1
  SMS_API_KEY      ****7781
  MAX_STEPS        12
  DAILY_BUDGET_RS  2000
  LOG_PROMPTS      False
  agent starts
```

### 6.3 How the Code Works

1. **Setting.** Holds the name and type and default and secret flag for one value.
2. **parse.** Turns a text value into the right type or raises a clear error.
3. **load.** Merges sources and collects every error and runs cross checks.
4. **masked.** Hides all but the last four characters of secrets.
5. **CASES.** Three sets of environment variables to test.

Look at the staging startup. It stopped because it pointed at the live gateway which is exactly the Karwar mistake. The production case with typos listed four errors in one go. The correct case started and showed the key as four stars and its last four characters.

### 6.4 Try These Changes Yourself

1. Add a FEATURE_WEATHER_ALERTS switch that stays off unless someone turns it on.
2. Refuse a daily budget above 10000 in staging.
3. Read the values from `os.environ` instead of a dictionary.

---

## 7. Common Mistakes

These mistakes let wrong settings reach real users.

### 7.1 Mistakes Teams Make

- Values written inside the code.
- Copying one environment's file to make another.
- Defaults for URLs and keys.
- No type checks so errors appear mid run.
- Stopping at the first error so fixes take many restarts.
- Printing secrets when showing the config.

> **Golden Rule**
> 
> Check every config value when the agent starts. A wrong value found at startup costs one restart while one found mid run can cost a customer.

---

## 8. Interview Questions

These questions check whether you understand environment configuration.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What belongs in config? | Values that change between environments. |
| What is the usual override order? | Defaults then file then environment variables then secrets. |
| What does fail fast mean? | Stop at startup when config is wrong. |
| Which values should never have defaults? | Secrets and service URLs. |
| Why list all errors at once? | So one restart fixes every problem. |
| How do you show config safely? | Print it with secrets masked. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep environment values outside the code.
- Use a clear override order.
- Define a schema with types and rules.
- Check everything at startup.
- Mask secrets when printing.

### 9.2 What Comes Next

Keys need more care than other values. The next lesson **Secret Management** covers storing and passing and rotating them in deployed agents.

