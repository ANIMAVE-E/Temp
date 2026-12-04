# Python Logging

*AI Engineer › FastAPI › Logging* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/python-logging

This module is about knowing what your application is doing once it runs on a server where you cannot watch it. It starts with the foundation. Python's built in logging module replaces scattered print statements with messages that have a severity, a source, a timestamp and a destination you can control.

Earlier code in this course used print to show results. That is fine for a quick script. A FastAPI service needs more. You want detailed messages on your laptop, only important ones in production and all of them going to a place your team can search. The next two topics build on this one by logging every HTTP request and every error.

![The logging module with levels from DEBUG to CRITICAL producing structured filterable output](../images/python-logging/1786060008730-239011193.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team ran a food delivery API on three servers. When orders started failing on a Saturday night the only clues were print statements. They had no timestamps, no severity and no module name, and they were mixed with thousands of other lines. The team could not switch them off or send them anywhere else. After moving to the logging module each line showed the time, the level and the module. On the next incident they filtered for ERROR from the payments module and found the failing gateway call within minutes.

### 1.2 The business problem

> 💡 **Think**
> 
> print writes plain text to standard output and nothing more. You cannot mark one message as more important than another. You cannot hide debug noise in production without editing code. You cannot send the same message to the console and to a file or a log service. During an outage that missing information costs time and money.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> The logging module gives every message a level and a logger name. Configuration decides which levels are kept and where they go. The code that writes the messages never changes between development and production. Only the configuration does.

---

## 2. Core Concepts

### 2.1 Log levels

There are five standard levels in order of severity. DEBUG is 10, INFO is 20, WARNING is 30, ERROR is 40 and CRITICAL is 50. A logger set to INFO keeps INFO and everything above it and drops DEBUG. If you configure nothing the root logger is at WARNING so your info messages do not appear. That surprises almost every beginner.

### 2.2 Getting a logger

Call logging.getLogger(__name__) at the top of each module. __name__ is the module path such as app.orders so every message shows where it came from. Loggers form a tree by dots. app.orders is a child of app which is a child of the root logger. A child with no level of its own uses the nearest parent's level, and by default its messages travel up to the parent's handlers. This is called propagation.

### 2.3 Handlers and formatters

A logger decides whether a message is important enough. A handler decides where it goes. StreamHandler writes to the console, FileHandler and RotatingFileHandler write to files, and other handlers send to syslog or over the network. A formatter decides how a line looks using fields such as %(asctime)s, %(levelname)s, %(name)s and %(message)s. Each handler can also have its own level so the console can show INFO while a file keeps only WARNING and above.

### 2.4 Configuring once at startup

logging.basicConfig(level=..., format=...) is the quick setup. It adds one handler to the root logger. It only works the first time. If the root logger already has handlers it does nothing unless you pass force=True. Larger apps use logging.config.dictConfig with a dictionary that lists formatters, handlers and loggers in one place. Uvicorn has its own loggers named uvicorn, uvicorn.error and uvicorn.access and its own log_config option.

### 2.5 Writing good log calls

Pass values as arguments like logger.info("Order %s placed", order_id) rather than an f-string. The string is then only built if the message is actually emitted and log tools can group lines by the same template. Inside an except block use logger.exception(...). It logs at ERROR and adds the full traceback automatically. It is the same as logger.error(..., exc_info=True).

| Level | Value | Typical use |
|---|---|---|
| DEBUG | 10 | Detailed values for diagnosing a problem on your machine |
| INFO | 20 | Normal events such as order placed or server started |
| WARNING | 30 | Something unexpected that the app handled such as a retry or low stock |
| ERROR | 40 | An operation failed and someone may need to look at it |
| CRITICAL | 50 | The app itself cannot continue such as no database connection at startup |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - In each module create logger = logging.getLogger(__name__).
> - At startup configure logging once with basicConfig or dictConfig.
> - Read the level from an environment variable such as LOG_LEVEL.
> - Call logger.debug, info, warning, error or exception with % style arguments.
> - The logger checks the level, then each handler checks its own level and writes the formatted line.
> - Change the level per environment without touching the code.

![print statements offering no levels or real control the logging module offering levels formatting and output control](../images/python-logging/1786060010616-277249799.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the levels as a ladder of severity from DEBUG up to CRITICAL. Setting a threshold cuts the ladder. Everything at or above the threshold is kept and everything below it is dropped before any formatting work is done.

In a deployed FastAPI service the usual design is simple. The app writes to standard output. The platform such as Docker, Kubernetes or a cloud service collects that output and ships it to a log store such as CloudWatch, Loki or Elasticsearch. The app does not need to know where the logs end up. That is why most configs in containers use a StreamHandler rather than files.

![The log level hierarchy DEBUG INFO WARNING then ERROR and CRITICAL](../images/python-logging/1786060012367-951519553.png)

---

## 5. Examples

### 5.1 A simple example

This script configures logging at INFO and writes one message at each level. The last call shows logger.exception inside an except block.

```python
import logging
import sys

logging.basicConfig(
    level=logging.INFO,
    format="%(levelname)s %(name)s: %(message)s",
    stream=sys.stdout,
)
logger = logging.getLogger("shop.orders")

logger.debug("Cart contents: %s", ["kurta", "bottle"])
logger.info("Order %s placed by user %s", 101, 7)
logger.warning("Stock for %s is low: %d left", "bottle", 2)
logger.error("Payment gateway timed out for order %s", 101)

try:
    total = 499 / 0
except ZeroDivisionError:
    logger.exception("Could not calculate discount for order %s", 101)
```

Output:

```text
INFO shop.orders: Order 101 placed by user 7
WARNING shop.orders: Stock for bottle is low: 2 left
ERROR shop.orders: Payment gateway timed out for order 101
ERROR shop.orders: Could not calculate discount for order 101
Traceback (most recent call last):
  File "/app/orders.py", line 17, in <module>
    total = 499 / 0
            ~~~~^~~
ZeroDivisionError: division by zero
```

The DEBUG line is missing because the threshold is INFO. Every line shows the level and the logger name shop.orders. logger.exception added the full traceback without any extra code. Your file path in the traceback will be different.

### 5.2 A slightly bigger example

This example reads the level from an environment variable like the Configuration module taught. It also shows the logger tree. One child logger is turned up to DEBUG and a noisy third party logger is turned down to ERROR.

```python
import logging
import os
import sys

os.environ["LOG_LEVEL"] = "warning"

level_name = os.getenv("LOG_LEVEL", "INFO").upper()
level = logging.getLevelNamesMapping().get(level_name, logging.INFO)

logging.basicConfig(level=level, format="%(levelname)-8s %(name)s: %(message)s", stream=sys.stdout)

orders = logging.getLogger("shop.orders")
payments = logging.getLogger("shop.payments")
payments.setLevel(logging.DEBUG)
logging.getLogger("noisy_sdk").setLevel(logging.ERROR)

print("root level:", logging.getLevelName(logging.getLogger().level))
print("shop.orders effective:", logging.getLevelName(orders.getEffectiveLevel()))
print("shop.payments effective:", logging.getLevelName(payments.getEffectiveLevel()))

orders.info("Order 101 placed")
orders.warning("Order 101 has no delivery slot")
payments.debug("Calling gateway with order 101")
logging.getLogger("noisy_sdk").warning("Retrying connection")
logging.getLogger("noisy_sdk").error("Connection failed")
```

Output:

```text
root level: WARNING
shop.orders effective: WARNING
shop.payments effective: DEBUG
WARNING  shop.orders: Order 101 has no delivery slot
DEBUG    shop.payments: Calling gateway with order 101
ERROR    noisy_sdk: Connection failed
```

LOG_LEVEL was set in lower case so the code calls upper() and looks it up with getLevelNamesMapping(). basicConfig itself would raise ValueError for an unknown name like info. shop.orders has no level so it inherits WARNING from the root and its info line is dropped. shop.payments is set to DEBUG so its debug line appears. The noisy_sdk warning is hidden but its error still shows.

### 5.3 A real-world production example

> 💡 **Think**
> 
> A common setup is LOG_LEVEL=DEBUG in a developer's .env file and LOG_LEVEL=INFO in production. When a bug only shows up in production the team raises one logger such as app.payments to DEBUG for an hour through config, collects the details and then lowers it again. The rest of the app stays quiet the whole time.

---

## 6. Code Implementation

Here is a runnable FastAPI app that configures logging with dictConfig. The level comes from LOG_LEVEL. The endpoint logs at three levels and the test client calls it twice.

```python
import logging
import logging.config
import os

from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()

LOGGING_CONFIG = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "standard": {
            "format": "%(asctime)s %(levelname)s %(name)s: %(message)s",
            "datefmt": "%Y-%m-%d %H:%M:%S",
        },
    },
    "handlers": {
        "console": {
            "class": "logging.StreamHandler",
            "formatter": "standard",
            "stream": "ext://sys.stdout",
        },
    },
    "loggers": {
        "app": {"level": LOG_LEVEL, "handlers": ["console"], "propagate": False},
    },
    "root": {"level": "WARNING", "handlers": ["console"]},
}

logging.config.dictConfig(LOGGING_CONFIG)
logger = logging.getLogger("app.orders")

ORDERS = {101: {"item": "Pressure cooker", "status": "shipped"}}

app = FastAPI()


@app.get("/orders/{order_id}")
def get_order(order_id: int):
    logger.debug("Looking up order %s", order_id)
    order = ORDERS.get(order_id)
    if order is None:
        logger.warning("Order %s not found", order_id)
        raise HTTPException(status_code=404, detail="Order not found")
    logger.info("Returned order %s with status %s", order_id, order["status"])
    return order


client = TestClient(app)
print(client.get("/orders/101").status_code)
print(client.get("/orders/999").status_code)
```

Output with the default LOG_LEVEL of INFO:

```text
2026-11-30 12:40:52 INFO app.orders: Returned order 101 with status shipped
200
2026-11-30 12:40:52 WARNING app.orders: Order 999 not found
404
```

Your timestamps will differ. Run it with LOG_LEVEL=debug and the two Looking up order lines appear as well. disable_existing_loggers is False so loggers created by libraries before this config still work. The app logger has propagate set to False so its lines are not printed twice by the root handler.

---

## 7. Libraries & Ecosystem

- logging from the standard library with logging.handlers for RotatingFileHandler, TimedRotatingFileHandler and QueueHandler.
- logging.config.dictConfig for one central configuration that can also be loaded from a YAML or JSON file.
- Uvicorn's log_config and --log-level options which control the uvicorn.error and uvicorn.access loggers.
- python-json-logger and structlog for JSON output that log tools can search by field.
- Loguru as a popular third party alternative with a simpler API.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Levels let you change how much is recorded per environment without changing code.
- Logger names show which module wrote each line.
- Handlers can send the same message to the console, files and remote services.
- It is in the standard library and every major Python library already uses it.

### 8.2 Limitations

- The configuration API is verbose and the propagation rules confuse beginners.
- Plain text lines are hard to query by field. JSON formatting fixes that.
- DEBUG left on in production can flood log storage and raise costs.
- It is easy to log sensitive data such as phone numbers or tokens by accident.

### 8.3 Alternatives to consider

For production systems with a log aggregation tool use JSON output through python-json-logger or structlog so each line has fields such as level, logger, request_id and user_id. For small projects Loguru gives nicer defaults with less setup. Whatever you choose it should still integrate with the standard logging module because your libraries log through it.

---

## 9. Best Practices

- Use logging.getLogger(__name__) in every module and never log through print.
- Configure logging once at startup and read the level from an environment variable.
- Use % style arguments in log calls instead of f-strings.
- Use logger.exception inside except blocks so the traceback is kept.
- Never log passwords, tokens, OTPs or full card numbers. Add a redaction filter as a safety net.
- In containers write to standard output and let the platform collect the logs.

---

## 10. Real Company Usage

Python's own Logging HOWTO in the official documentation recommends the module level logging.getLogger(__name__) pattern and warns libraries not to add handlers other than NullHandler. Popular libraries such as requests, urllib3, SQLAlchemy and httpx follow this. That is why you can turn their logs up or down by name.

The Twelve Factor App methodology which many teams follow for cloud services says an app should write its logs as an event stream to standard output and leave routing to the environment. Docker and Kubernetes collect container output this way.

---

## 11. Hands-on Project

Build a checkout logger with two handlers. The console shows INFO and above. A rotating file keeps WARNING and above. A filter masks card numbers and mobile numbers before any line is written.

```python
import logging
import re
import sys
import tempfile
from logging.handlers import RotatingFileHandler
from pathlib import Path


class RedactFilter(logging.Filter):
    CARD = re.compile(r"\b\d{12}(\d{4})\b")
    PHONE = re.compile(r"\b[6-9]\d{5}(\d{4})\b")

    def filter(self, record: logging.LogRecord) -> bool:
        message = record.getMessage()
        message = self.CARD.sub(r"************\1", message)
        message = self.PHONE.sub(r"******\1", message)
        record.msg = message
        record.args = None
        return True


def setup_logging(log_file: Path) -> None:
    formatter = logging.Formatter("%(levelname)s %(name)s: %(message)s")

    console = logging.StreamHandler(sys.stdout)
    console.setLevel(logging.INFO)
    console.setFormatter(formatter)

    file_handler = RotatingFileHandler(log_file, maxBytes=1_000_000, backupCount=3)
    file_handler.setLevel(logging.WARNING)
    file_handler.setFormatter(formatter)

    root = logging.getLogger()
    root.setLevel(logging.DEBUG)
    for handler in (console, file_handler):
        handler.addFilter(RedactFilter())
        root.addHandler(handler)


logger = logging.getLogger("shop.checkout")


def checkout(order_id: int, phone: str, card: str, amount: float) -> None:
    logger.debug("Raw checkout input %s %s", phone, card)
    logger.info("Checkout started for order %s phone %s", order_id, phone)
    try:
        if amount <= 0:
            raise ValueError(f"amount must be positive, got {amount}")
        logger.info("Charging card %s for Rs %.2f", card, amount)
    except ValueError:
        logger.exception("Checkout failed for order %s", order_id)


log_file = Path(tempfile.mkdtemp()) / "app.log"
setup_logging(log_file)

checkout(101, "9876543210", "4111111111111111", 1899.0)
checkout(102, "9123456780", "5500000000000004", 0)

print("--- app.log (WARNING and above) ---")
print(log_file.read_text().splitlines()[0])
```

Output:

```text
INFO shop.checkout: Checkout started for order 101 phone ******3210
INFO shop.checkout: Charging card ************1111 for Rs 1899.00
INFO shop.checkout: Checkout started for order 102 phone ******6780
ERROR shop.checkout: Checkout failed for order 102
Traceback (most recent call last):
  File "/app/checkout.py", line 48, in checkout
    raise ValueError(f"amount must be positive, got {amount}")
ValueError: amount must be positive, got 0
--- app.log (WARNING and above) ---
ERROR shop.checkout: Checkout failed for order 102
```

The debug line with raw data is dropped because neither handler accepts DEBUG. The phone and card numbers are masked in every line. The failed checkout shows the full traceback on the console and the error line is also saved in app.log. RotatingFileHandler starts a new file after about 1 MB and keeps three old ones. Now try this yourself. Add a filter that masks email addresses. Change the console level to WARNING and see which lines remain. Use logging.handlers.TimedRotatingFileHandler to rotate every midnight instead.

---

## 12. Production Tips & Debugging

- If your info messages never appear check the effective level with logger.getEffectiveLevel(). The root default is WARNING.
- If basicConfig seems to do nothing something configured logging earlier. Use force=True or move to dictConfig.
- If every line appears twice a child logger has its own handler and also propagates to the root. Set propagate to False or remove one handler.
- Keep third party loggers such as httpx or sqlalchemy.engine at WARNING unless you are debugging them.
- Raise DEBUG only for the module you are investigating and only for a short time in production.

> **Note**
> 
> Writing logger.error(f"Failed: {e}") inside an except block. The message keeps only the error text and the traceback is lost, so nobody can see which line failed. Use logger.exception("Failed to process order %s", order_id) instead.

---

## 13. Summary

Python's logging module gives each message a level and a logger name. Handlers decide where messages go and formatters decide how they look. One configuration at startup controls it all.

- Use getLogger(__name__) in each module and configure logging once.
- Set the level per environment through LOG_LEVEL.
- Use % style arguments and logger.exception for errors.
- Never log sensitive data and mask it with a filter as a safety net.
- The next topic covers Request Logging which records every incoming HTTP request with its method, path, status and time taken.

