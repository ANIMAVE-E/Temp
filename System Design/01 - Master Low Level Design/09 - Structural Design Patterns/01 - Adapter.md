# Adapter

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/adapter

Have you ever tried to plug a US charger into a European socket?

> Both work perfectly. They just don't fit each other. You need an **adapter** something that sits between them and makes them compatible without changing either side.

This is exactly what the **Adapter Pattern** does in code.

Your system expects one `interface`. The third-party library or legacy code you want to use has a completely different `interface`. You cannot change the library. You do not want to rewrite your system.

So you write an adapter a wrapper that translates calls from your interface into calls the other side understands.

It is useful when:

- You are integrating a legacy system or third-party library.
- You want to reuse existing code without modifying it.
- You need to bridge the gap between two incompatible interfaces.

No rewrites. No messy `if-else` checks. Just a clean wrapper that makes incompatible things work together.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Incompatible Logging Interfaces

Imagine you are building an application that needs a consistent logging system. Your application is designed to work with a `Logger` interface for handling all log messages.

---

**The Expected Interface**

Here is the contract your application expects any logger to follow:

**javascript**

```javascript
interface Logger {
    void logInfo(String message);
    void logError(String message);
    void logWarning(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


class Logger(ABC):
    @abstractmethod
    def log_info(self, message):
        pass

    @abstractmethod
    def log_error(self, message):
        pass

    @abstractmethod
    def log_warning(self, message):
        pass


if __name__ == "__main__":
    print("Logger interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Logger interface defined.");
    }
}

interface Logger {
    void logInfo(String message);
    void logError(String message);
    void logWarning(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Logger {
public:
    virtual void logInfo(const string& message) = 0;
    virtual void logError(const string& message) = 0;
    virtual void logWarning(const string& message) = 0;
    virtual ~Logger() = default;
};

int main() {
    cout << "Logger interface defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine("Logger interface defined.");
    }
}

public interface Logger
{
    void LogInfo(string message);
    void LogError(string message);
    void LogWarning(string message);
}
```

**go**

```go
package main

import "fmt"

type Logger interface {
	LogInfo(message string)
	LogError(message string)
	LogWarning(message string)
}

func main() {
	fmt.Println("Logger interface defined.")
}
```

This abstraction makes it easy to swap logging providers without changing any core business logic.

---

**Your In-House Implementation**

Your team already has an internal logger that fits this interface perfectly:

**javascript**

```javascript
    @Override
    public void logInfo(String message) {
        System.out.println("[INFO] " + message);
    }

    @Override
    public void logError(String message) {
        System.out.println("[ERROR] " + message);
    }

    @Override
    public void logWarning(String message) {
        System.out.println("[WARNING] " + message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Logger(ABC):
    @abstractmethod
    def log_info(self, message):
        pass

    @abstractmethod
    def log_error(self, message):
        pass

    @abstractmethod
    def log_warning(self, message):
        pass


class InHouseLogger(Logger):
    def log_info(self, message):
        print(f"[INFO] {message}")

    def log_error(self, message):
        print(f"[ERROR] {message}")

    def log_warning(self, message):
        print(f"[WARNING] {message}")


if __name__ == "__main__":
    logger = InHouseLogger()
    logger.log_info("Application started")
    logger.log_warning("Low disk space")
    logger.log_error("Failed to connect to database")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Logger logger = new InHouseLogger();
        logger.logInfo("Application started");
        logger.logWarning("Low disk space");
        logger.logError("Failed to connect to database");
    }
}

interface Logger {
    void logInfo(String message);
    void logError(String message);
    void logWarning(String message);
}

class InHouseLogger implements Logger {
    @Override
    public void logInfo(String message) {
        System.out.println("[INFO] " + message);
    }

    @Override
    public void logError(String message) {
        System.out.println("[ERROR] " + message);
    }

    @Override
    public void logWarning(String message) {
        System.out.println("[WARNING] " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Logger {
public:
    virtual void logInfo(const string& message) = 0;
    virtual void logError(const string& message) = 0;
    virtual void logWarning(const string& message) = 0;
    virtual ~Logger() = default;
};

class InHouseLogger : public Logger {
public:
    void logInfo(const string& message) override {
        cout << "[INFO] " << message << endl;
    }

    void logError(const string& message) override {
        cout << "[ERROR] " << message << endl;
    }

    void logWarning(const string& message) override {
        cout << "[WARNING] " << message << endl;
    }
};

int main() {
    unique_ptr<Logger> logger = make_unique<InHouseLogger>();
    logger->logInfo("Application started");
    logger->logWarning("Low disk space");
    logger->logError("Failed to connect to database");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new InHouseLogger();
        logger.LogInfo("Application started");
        logger.LogWarning("Low disk space");
        logger.LogError("Failed to connect to database");
    }
}

public interface Logger
{
    void LogInfo(string message);
    void LogError(string message);
    void LogWarning(string message);
}

public class InHouseLogger : Logger
{
    public void LogInfo(string message)
    {
        Console.WriteLine("[INFO] " + message);
    }

    public void LogError(string message)
    {
        Console.WriteLine("[ERROR] " + message);
    }

    public void LogWarning(string message)
    {
        Console.WriteLine("[WARNING] " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Logger interface {
	LogInfo(message string)
	LogError(message string)
	LogWarning(message string)
}

type InHouseLogger struct{}

func (l InHouseLogger) LogInfo(message string) {
	fmt.Println("[INFO] " + message)
}

func (l InHouseLogger) LogError(message string) {
	fmt.Println("[ERROR] " + message)
}

func (l InHouseLogger) LogWarning(message string) {
	fmt.Println("[WARNING] " + message)
}

func main() {
	var logger Logger = InHouseLogger{}
	logger.LogInfo("Application started")
	logger.LogWarning("Low disk space")
	logger.LogError("Failed to connect to database")
}
```

Your`ApplicationService`uses this interface and works beautifully:

**javascript**

```javascript
class ApplicationService {
    private final Logger logger;

    public ApplicationService(Logger logger) {
        this.logger = logger;
    }

    public void processOrder(String orderId) {
        logger.logInfo("Processing order: " + orderId);
        // business logic
        logger.logInfo("Order processed successfully: " + orderId);
    }

    public void cancelOrder(String orderId) {
        logger.logWarning("Cancelling order: " + orderId);
        // business logic
        logger.logError("Order cancelled: " + orderId);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Logger(ABC):
    @abstractmethod
    def log_info(self, message):
        pass

    @abstractmethod
    def log_error(self, message):
        pass

    @abstractmethod
    def log_warning(self, message):
        pass


class InHouseLogger(Logger):
    def log_info(self, message):
        print(f"[INFO] {message}")

    def log_error(self, message):
        print(f"[ERROR] {message}")

    def log_warning(self, message):
        print(f"[WARNING] {message}")


class ApplicationService:
    def __init__(self, logger):
        self.logger = logger

    def process_order(self, order_id):
        self.logger.log_info(f"Processing order: {order_id}")
        # business logic
        self.logger.log_info(f"Order processed successfully: {order_id}")

    def cancel_order(self, order_id):
        self.logger.log_warning(f"Cancelling order: {order_id}")
        # business logic
        self.logger.log_error(f"Order cancelled: {order_id}")


if __name__ == "__main__":
    logger = InHouseLogger()
    service = ApplicationService(logger)
    service.process_order("ORD-001")
    service.cancel_order("ORD-002")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Logger logger = new InHouseLogger();
        ApplicationService service = new ApplicationService(logger);
        service.processOrder("ORD-001");
        service.cancelOrder("ORD-002");
    }
}

interface Logger {
    void logInfo(String message);
    void logError(String message);
    void logWarning(String message);
}

class InHouseLogger implements Logger {
    @Override
    public void logInfo(String message) {
        System.out.println("[INFO] " + message);
    }

    @Override
    public void logError(String message) {
        System.out.println("[ERROR] " + message);
    }

    @Override
    public void logWarning(String message) {
        System.out.println("[WARNING] " + message);
    }
}

class ApplicationService {
    private final Logger logger;

    public ApplicationService(Logger logger) {
        this.logger = logger;
    }

    public void processOrder(String orderId) {
        logger.logInfo("Processing order: " + orderId);
        // business logic
        logger.logInfo("Order processed successfully: " + orderId);
    }

    public void cancelOrder(String orderId) {
        logger.logWarning("Cancelling order: " + orderId);
        // business logic
        logger.logError("Order cancelled: " + orderId);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Logger {
public:
    virtual void logInfo(const string& message) = 0;
    virtual void logError(const string& message) = 0;
    virtual void logWarning(const string& message) = 0;
    virtual ~Logger() = default;
};

class InHouseLogger : public Logger {
public:
    void logInfo(const string& message) override {
        cout << "[INFO] " << message << endl;
    }

    void logError(const string& message) override {
        cout << "[ERROR] " << message << endl;
    }

    void logWarning(const string& message) override {
        cout << "[WARNING] " << message << endl;
    }
};

class ApplicationService {
public:
    ApplicationService(Logger& logger) : logger(logger) {}

    void processOrder(const string& orderId) {
        logger.logInfo("Processing order: " + orderId);
        // business logic
        logger.logInfo("Order processed successfully: " + orderId);
    }

    void cancelOrder(const string& orderId) {
        logger.logWarning("Cancelling order: " + orderId);
        // business logic
        logger.logError("Order cancelled: " + orderId);
    }

private:
    Logger& logger;
};

int main() {
    InHouseLogger logger;
    ApplicationService service(logger);
    service.processOrder("ORD-001");
    service.cancelOrder("ORD-002");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new InHouseLogger();
        ApplicationService service = new ApplicationService(logger);
        service.ProcessOrder("ORD-001");
        service.CancelOrder("ORD-002");
    }
}

public interface Logger
{
    void LogInfo(string message);
    void LogError(string message);
    void LogWarning(string message);
}

public class InHouseLogger : Logger
{
    public void LogInfo(string message)
    {
        Console.WriteLine("[INFO] " + message);
    }

    public void LogError(string message)
    {
        Console.WriteLine("[ERROR] " + message);
    }

    public void LogWarning(string message)
    {
        Console.WriteLine("[WARNING] " + message);
    }
}

public class ApplicationService
{
    private readonly Logger logger;

    public ApplicationService(Logger logger)
    {
        this.logger = logger;
    }

    public void ProcessOrder(string orderId)
    {
        logger.LogInfo("Processing order: " + orderId);
        // business logic
        logger.LogInfo("Order processed successfully: " + orderId);
    }

    public void CancelOrder(string orderId)
    {
        logger.LogWarning("Cancelling order: " + orderId);
        // business logic
        logger.LogError("Order cancelled: " + orderId);
    }
}
```

**go**

```go
package main

import "fmt"

type Logger interface {
	LogInfo(message string)
	LogError(message string)
	LogWarning(message string)
}

type InHouseLogger struct{}

func (l InHouseLogger) LogInfo(message string) {
	fmt.Println("[INFO] " + message)
}

func (l InHouseLogger) LogError(message string) {
	fmt.Println("[ERROR] " + message)
}

func (l InHouseLogger) LogWarning(message string) {
	fmt.Println("[WARNING] " + message)
}

type ApplicationService struct {
	logger Logger
}

func NewApplicationService(logger Logger) *ApplicationService {
	return &ApplicationService{logger: logger}
}

func (s *ApplicationService) ProcessOrder(orderId string) {
	s.logger.LogInfo("Processing order: " + orderId)
	// business logic
	s.logger.LogInfo("Order processed successfully: " + orderId)
}

func (s *ApplicationService) CancelOrder(orderId string) {
	s.logger.LogWarning("Cancelling order: " + orderId)
	// business logic
	s.logger.LogError("Order cancelled: " + orderId)
}

func main() {
	var logger Logger = InHouseLogger{}
	service := NewApplicationService(logger)
	service.ProcessOrder("ORD-001")
	service.CancelOrder("ORD-002")
}
```

Here is how it gets called:

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        Logger logger = new InHouseLogger();
        ApplicationService service = new ApplicationService(logger);
        service.processOrder("ORD-001");
        service.cancelOrder("ORD-002");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Logger(ABC):
    @abstractmethod
    def log_info(self, message):
        pass

    @abstractmethod
    def log_error(self, message):
        pass

    @abstractmethod
    def log_warning(self, message):
        pass


class InHouseLogger(Logger):
    def log_info(self, message):
        print(f"[INFO] {message}")

    def log_error(self, message):
        print(f"[ERROR] {message}")

    def log_warning(self, message):
        print(f"[WARNING] {message}")


class ApplicationService:
    def __init__(self, logger):
        self.logger = logger

    def process_order(self, order_id):
        self.logger.log_info(f"Processing order: {order_id}")
        # business logic
        self.logger.log_info(f"Order processed successfully: {order_id}")

    def cancel_order(self, order_id):
        self.logger.log_warning(f"Cancelling order: {order_id}")
        # business logic
        self.logger.log_error(f"Order cancelled: {order_id}")


if __name__ == "__main__":
    logger = InHouseLogger()
    service = ApplicationService(logger)
    service.process_order("ORD-001")
    service.cancel_order("ORD-002")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Logger logger = new InHouseLogger();
        ApplicationService service = new ApplicationService(logger);
        service.processOrder("ORD-001");
        service.cancelOrder("ORD-002");
    }
}

interface Logger {
    void logInfo(String message);
    void logError(String message);
    void logWarning(String message);
}

class InHouseLogger implements Logger {
    @Override
    public void logInfo(String message) {
        System.out.println("[INFO] " + message);
    }

    @Override
    public void logError(String message) {
        System.out.println("[ERROR] " + message);
    }

    @Override
    public void logWarning(String message) {
        System.out.println("[WARNING] " + message);
    }
}

class ApplicationService {
    private final Logger logger;

    public ApplicationService(Logger logger) {
        this.logger = logger;
    }

    public void processOrder(String orderId) {
        logger.logInfo("Processing order: " + orderId);
        // business logic
        logger.logInfo("Order processed successfully: " + orderId);
    }

    public void cancelOrder(String orderId) {
        logger.logWarning("Cancelling order: " + orderId);
        // business logic
        logger.logError("Order cancelled: " + orderId);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Logger {
public:
    virtual void logInfo(const string& message) = 0;
    virtual void logError(const string& message) = 0;
    virtual void logWarning(const string& message) = 0;
    virtual ~Logger() = default;
};

class InHouseLogger : public Logger {
public:
    void logInfo(const string& message) override {
        cout << "[INFO] " << message << endl;
    }

    void logError(const string& message) override {
        cout << "[ERROR] " << message << endl;
    }

    void logWarning(const string& message) override {
        cout << "[WARNING] " << message << endl;
    }
};

class ApplicationService {
public:
    ApplicationService(Logger& logger) : logger(logger) {}

    void processOrder(const string& orderId) {
        logger.logInfo("Processing order: " + orderId);
        // business logic
        logger.logInfo("Order processed successfully: " + orderId);
    }

    void cancelOrder(const string& orderId) {
        logger.logWarning("Cancelling order: " + orderId);
        // business logic
        logger.logError("Order cancelled: " + orderId);
    }

private:
    Logger& logger;
};

int main() {
    InHouseLogger logger;
    ApplicationService service(logger);
    service.processOrder("ORD-001");
    service.cancelOrder("ORD-002");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new InHouseLogger();
        ApplicationService service = new ApplicationService(logger);
        service.ProcessOrder("ORD-001");
        service.CancelOrder("ORD-002");
    }
}

public interface Logger
{
    void LogInfo(string message);
    void LogError(string message);
    void LogWarning(string message);
}

public class InHouseLogger : Logger
{
    public void LogInfo(string message)
    {
        Console.WriteLine("[INFO] " + message);
    }

    public void LogError(string message)
    {
        Console.WriteLine("[ERROR] " + message);
    }

    public void LogWarning(string message)
    {
        Console.WriteLine("[WARNING] " + message);
    }
}

public class ApplicationService
{
    private readonly Logger logger;

    public ApplicationService(Logger logger)
    {
        this.logger = logger;
    }

    public void ProcessOrder(string orderId)
    {
        logger.LogInfo("Processing order: " + orderId);
        // business logic
        logger.LogInfo("Order processed successfully: " + orderId);
    }

    public void CancelOrder(string orderId)
    {
        logger.LogWarning("Cancelling order: " + orderId);
        // business logic
        logger.LogError("Order cancelled: " + orderId);
    }
}
```

**go**

```go
package main

import "fmt"

type Logger interface {
	LogInfo(message string)
	LogError(message string)
	LogWarning(message string)
}

type InHouseLogger struct{}

func (l InHouseLogger) LogInfo(message string) {
	fmt.Println("[INFO] " + message)
}

func (l InHouseLogger) LogError(message string) {
	fmt.Println("[ERROR] " + message)
}

func (l InHouseLogger) LogWarning(message string) {
	fmt.Println("[WARNING] " + message)
}

type ApplicationService struct {
	logger Logger
}

func NewApplicationService(logger Logger) *ApplicationService {
	return &ApplicationService{logger: logger}
}

func (s *ApplicationService) ProcessOrder(orderId string) {
	s.logger.LogInfo("Processing order: " + orderId)
	// business logic
	s.logger.LogInfo("Order processed successfully: " + orderId)
}

func (s *ApplicationService) CancelOrder(orderId string) {
	s.logger.LogWarning("Cancelling order: " + orderId)
	// business logic
	s.logger.LogError("Order cancelled: " + orderId)
}

func main() {
	var logger Logger = InHouseLogger{}
	service := NewApplicationService(logger)
	service.ProcessOrder("ORD-001")
	service.CancelOrder("ORD-002")
}
```

#### The Incompatible Third-Party Logger

Here is what that external logging class looks like:

**javascript**

```javascript
class ThirdPartyLogger {
    private String logLevel;

    public void writeLog(String level, String message) {
        this.logLevel = level;
        System.out.println("[" + level.toUpperCase() + "] " + 
                           "[ThirdParty] " + message);
    }

    public void sendAlert(String message, int severity) {
        System.out.println("[ALERT] Severity-" + severity + 
                           ": " + message);
    }

    public String getLastLogLevel() {
        return logLevel;
    }
}
```

**python**

```python
class ThirdPartyLogger:
    def __init__(self):
        self.log_level = None

    def write_log(self, level, message):
        self.log_level = level
        print(f"[{level.upper()}] [ThirdParty] {message}")

    def send_alert(self, message, severity):
        print(f"[ALERT] Severity-{severity}: {message}")

    def get_last_log_level(self):
        return self.log_level


if __name__ == "__main__":
    third_party = ThirdPartyLogger()
    third_party.write_log("info", "Application started")
    third_party.send_alert("Disk usage critical", 3)
    print(f"Last log level: {third_party.get_last_log_level()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ThirdPartyLogger thirdParty = new ThirdPartyLogger();
        thirdParty.writeLog("info", "Application started");
        thirdParty.sendAlert("Disk usage critical", 3);
        System.out.println("Last log level: " + thirdParty.getLastLogLevel());
    }
}

class ThirdPartyLogger {
    private String logLevel;

    public void writeLog(String level, String message) {
        this.logLevel = level;
        System.out.println("[" + level.toUpperCase() + "] " +
                           "[ThirdParty] " + message);
    }

    public void sendAlert(String message, int severity) {
        System.out.println("[ALERT] Severity-" + severity +
                           ": " + message);
    }

    public String getLastLogLevel() {
        return logLevel;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <algorithm>
#include <cctype>
using namespace std;

class ThirdPartyLogger {
    string logLevel;
public:
    void writeLog(const string& level, const string& message) {
        logLevel = level;
        string upperLevel = level;
        transform(upperLevel.begin(), upperLevel.end(), upperLevel.begin(), ::toupper);
        cout << "[" << upperLevel << "] [ThirdParty] " << message << endl;
    }

    void sendAlert(const string& message, int severity) {
        cout << "[ALERT] Severity-" << severity << ": " << message << endl;
    }

    string getLastLogLevel() const {
        return logLevel;
    }
};

int main() {
    ThirdPartyLogger thirdParty;
    thirdParty.writeLog("info", "Application started");
    thirdParty.sendAlert("Disk usage critical", 3);
    cout << "Last log level: " << thirdParty.getLastLogLevel() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ThirdPartyLogger thirdParty = new ThirdPartyLogger();
        thirdParty.WriteLog("info", "Application started");
        thirdParty.SendAlert("Disk usage critical", 3);
        Console.WriteLine("Last log level: " + thirdParty.GetLastLogLevel());
    }
}

public class ThirdPartyLogger
{
    private string logLevel;

    public void WriteLog(string level, string message)
    {
        this.logLevel = level;
        Console.WriteLine("[" + level.ToUpper() + "] " +
                          "[ThirdParty] " + message);
    }

    public void SendAlert(string message, int severity)
    {
        Console.WriteLine("[ALERT] Severity-" + severity +
                          ": " + message);
    }

    public string GetLastLogLevel()
    {
        return logLevel;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type ThirdPartyLogger struct {
	logLevel string
}

func (t *ThirdPartyLogger) WriteLog(level string, message string) {
	t.logLevel = level
	fmt.Println("[" + strings.ToUpper(level) + "] " +
		"[ThirdParty] " + message)
}

func (t *ThirdPartyLogger) SendAlert(message string, severity int) {
	fmt.Printf("[ALERT] Severity-%d: %s\n", severity, message)
}

func (t *ThirdPartyLogger) GetLastLogLevel() string {
	return t.logLevel
}

func main() {
	thirdParty := &ThirdPartyLogger{}
	thirdParty.WriteLog("info", "Application started")
	thirdParty.SendAlert("Disk usage critical", 3)
	fmt.Println("Last log level: " + thirdParty.GetLastLogLevel())
}
```

You now have two interfaces that do the same thing but speak completely different languages:

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245778856-a3b79a1a.jpg

And here is the constraint:

- You **cannot change** `ApplicationService` it is used system-wide and depends on `Logger`
- You **cannot modify** `ThirdPartyLogger` it is from an external vendor
- But you **must make them work together**

What you need is a translator a class that sits between `ApplicationService` and `ThirdPartyLogger`, adapting the incompatible interface into one your system already understands.

This is exactly what the **Adapter Pattern** does.

---

## 2. What is the Adapter Pattern?

The Adapter Pattern acts as a bridge between two incompatible interfaces. It wraps an existing class and exposes a different interface the one the client already knows and expects.

Two things make this pattern work:

**1. Translation without touching either side** the adapter sits in the middle and converts calls from the client's language into the adaptee's language. Method names change. Parameters get transformed. Return types get converted. All of this happens invisibly inside the adapter.

**2. Both sides stay untouched** the client keeps using the interface it was built against. The adaptee keeps working exactly as it always has. The adapter is the only new piece added to the system.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245779091-d57fcfc7.png

#### Real-World Analogy

Think of a language interpreter at a business meeting. One person speaks English. The other speaks Japanese. Neither is willing to learn the other's language overnight.

The interpreter sits between them listening to English, translating to Japanese, and sending responses back. Both sides communicate effectively without changing how they speak.

The Adapter Pattern is that interpreter sitting between two systems that speak different languages and making sure they understand each other.

---

## Two Ways to Build an Adapter

**1. Object Adapter: Composition (Recommended)** The adapter holds an instance of the adaptee inside it. When a client call comes in, the adapter delegates to that instance with the necessary translation. Works in any language. Flexible and easy to maintain.

**2. Class Adapter: Inheritance** The adapter extends the adaptee directly and also implements the target `interface`. Requires multiple inheritance something Java does not support for classes. More common in C++.

In most real-world Java code, the Object Adapter is what you will use.

#### The Four Participants

**Target Interface `Logger`** The contract the client was built against. `ApplicationService` only ever calls `logInfo()`, `logError()`, and `logWarning()`. It has no idea what runs underneath.

**Adaptee `ThirdPartyLogger`** A perfectly capable logging library but one that speaks a completely different language. It has `writeLog()` and `sendAlert()` instead of the methods the application expects.

**Adapter `ThirdPartyLoggerAdapter`** The translator between the two worlds. It looks like a `Logger` to the client and acts like a `ThirdPartyLogger` on the inside. Every incoming call gets converted and forwarded correctly.

**Client `ApplicationService`** Calls log methods and never once suspects that a third-party library is doing the actual work. Its code has not changed by a single line.

## 3. How It Works

Here is the Adapter workflow step by step:

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245779562-8650f0b4.png

Step 1: Client calls the Target interface** `ApplicationService` calls `logInfo()`, `logError()`, or `logWarning()` on whatever `Logger` it was given. It has no idea what is running behind the `interface`.

**Step 2: Adapter receives the call** `ThirdPartyLoggerAdapter` implements `Logger` so it intercepts every call. It now needs to translate it into something `ThirdPartyLogger` understands.

**Step 3: Adapter translates and delegates** Each method gets mapped to the correct third-party call. Method names change. Parameters get adjusted. All of this happens invisibly inside the adapter.

**Step 4: Adaptee executes** `ThirdPartyLogger` runs its own logic completely unaware it was called through an adapter. It just sees its own methods being called normally.

**Step 5: Result flows back** The response travels back through the adapter to the client. `ApplicationService` receives the result through the `Logger` interface it has always known.

---

## 4. Practical Example: Payment Gateway Adapter

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245779987-3c18ab5d.png

**javascript**

```javascript
// Target interface
interface PaymentProcessor {
    void processPayment(double amount, String currency);
}

// Native implementation
class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void processPayment(double amount, String currency) {
        System.out.println("CreditCard: Processing " + currency + " " + amount);
    }
}

// External payment libraries (Adaptees)
class PayPalAPI {
    public void makePayment(double amount, String currency) {
        System.out.println("PayPal API: Making payment of " 
                           + currency + " " + amount);
    }
}

class StripeAPI {
    public void chargeCustomer(double amount, String currency) {
        System.out.println("Stripe API: Charging customer " 
                           + currency + " " + amount);
    }
}

// Adapters
class PayPalAdapter implements PaymentProcessor {
    private final PayPalAPI api;

    public PayPalAdapter(PayPalAPI api) {
        this.api = api;
    }

    @Override
    public void processPayment(double amount, String currency) {
        api.makePayment(amount, currency);
    }
}

class StripeAdapter implements PaymentProcessor {
    private final StripeAPI api;

    public StripeAdapter(StripeAPI api) {
        this.api = api;
    }

    @Override
    public void processPayment(double amount, String currency) {
        api.chargeCustomer(amount, currency);
    }
}

// Client
class CheckoutService {
    public void checkout(double amount, String currency, String method) {
        PaymentProcessor processor;

        switch (method.toLowerCase()) {
            case "creditcard":
                processor = new CreditCardProcessor();
                break;
            case "paypal":
                processor = new PayPalAdapter(new PayPalAPI());
                break;
            case "stripe":
                processor = new StripeAdapter(new StripeAPI());
                break;
            default:
                System.out.println("Unsupported payment method: " + method);
                return;
        }

        processor.processPayment(amount, currency);
    }
}

// Main
public class Main {
    public static void main(String[] args) {
        CheckoutService checkout = new CheckoutService();
        checkout.checkout(99.99,  "USD", "creditcard");
        checkout.checkout(149.99, "USD", "paypal");
        checkout.checkout(199.99, "USD", "stripe");
        checkout.checkout(49.99,  "USD", "bitcoin");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


# Target interface
class PaymentProcessor(ABC):
    @abstractmethod
    def process_payment(self, amount, currency):
        pass


# Native implementation
class CreditCardProcessor(PaymentProcessor):
    def process_payment(self, amount, currency):
        print(f"CreditCard: Processing {currency} {amount}")


# External payment libraries (Adaptees)
class PayPalAPI:
    def make_payment(self, amount, currency):
        print(f"PayPal API: Making payment of {currency} {amount}")


class StripeAPI:
    def charge_customer(self, amount, currency):
        print(f"Stripe API: Charging customer {currency} {amount}")


# Adapters
class PayPalAdapter(PaymentProcessor):
    def __init__(self, api):
        self.api = api

    def process_payment(self, amount, currency):
        self.api.make_payment(amount, currency)


class StripeAdapter(PaymentProcessor):
    def __init__(self, api):
        self.api = api

    def process_payment(self, amount, currency):
        self.api.charge_customer(amount, currency)


# Client
class CheckoutService:
    def checkout(self, amount, currency, method):
        method = method.lower()

        if method == "creditcard":
            processor = CreditCardProcessor()
        elif method == "paypal":
            processor = PayPalAdapter(PayPalAPI())
        elif method == "stripe":
            processor = StripeAdapter(StripeAPI())
        else:
            print(f"Unsupported payment method: {method}")
            return

        processor.process_payment(amount, currency)


# Main
if __name__ == "__main__":
    checkout = CheckoutService()
    checkout.checkout(99.99, "USD", "creditcard")
    checkout.checkout(149.99, "USD", "paypal")
    checkout.checkout(199.99, "USD", "stripe")
    checkout.checkout(49.99, "USD", "bitcoin")
```

**java**

```java
// Main
public class Main {
    public static void main(String[] args) {
        CheckoutService checkout = new CheckoutService();
        checkout.checkout(99.99,  "USD", "creditcard");
        checkout.checkout(149.99, "USD", "paypal");
        checkout.checkout(199.99, "USD", "stripe");
        checkout.checkout(49.99,  "USD", "bitcoin");
    }
}

// Target interface
interface PaymentProcessor {
    void processPayment(double amount, String currency);
}

// Native implementation
class CreditCardProcessor implements PaymentProcessor {
    @Override
    public void processPayment(double amount, String currency) {
        System.out.println("CreditCard: Processing " + currency + " " + amount);
    }
}

// External payment libraries (Adaptees)
class PayPalAPI {
    public void makePayment(double amount, String currency) {
        System.out.println("PayPal API: Making payment of " 
                           + currency + " " + amount);
    }
}

class StripeAPI {
    public void chargeCustomer(double amount, String currency) {
        System.out.println("Stripe API: Charging customer " 
                           + currency + " " + amount);
    }
}

// Adapters
class PayPalAdapter implements PaymentProcessor {
    private final PayPalAPI api;

    public PayPalAdapter(PayPalAPI api) {
        this.api = api;
    }

    @Override
    public void processPayment(double amount, String currency) {
        api.makePayment(amount, currency);
    }
}

class StripeAdapter implements PaymentProcessor {
    private final StripeAPI api;

    public StripeAdapter(StripeAPI api) {
        this.api = api;
    }

    @Override
    public void processPayment(double amount, String currency) {
        api.chargeCustomer(amount, currency);
    }
}

// Client
class CheckoutService {
    public void checkout(double amount, String currency, String method) {
        PaymentProcessor processor;

        switch (method.toLowerCase()) {
            case "creditcard":
                processor = new CreditCardProcessor();
                break;
            case "paypal":
                processor = new PayPalAdapter(new PayPalAPI());
                break;
            case "stripe":
                processor = new StripeAdapter(new StripeAPI());
                break;
            default:
                System.out.println("Unsupported payment method: " + method);
                return;
        }

        processor.processPayment(amount, currency);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <algorithm>
#include <cctype>
using namespace std;

// Target interface
class PaymentProcessor {
public:
    virtual void processPayment(double amount, const string& currency) = 0;
    virtual ~PaymentProcessor() = default;
};

// Native implementation
class CreditCardProcessor : public PaymentProcessor {
public:
    void processPayment(double amount, const string& currency) override {
        cout << "CreditCard: Processing " << currency << " " << amount << endl;
    }
};

// External payment libraries (Adaptees)
class PayPalAPI {
public:
    void makePayment(double amount, const string& currency) {
        cout << "PayPal API: Making payment of " << currency << " " << amount << endl;
    }
};

class StripeAPI {
public:
    void chargeCustomer(double amount, const string& currency) {
        cout << "Stripe API: Charging customer " << currency << " " << amount << endl;
    }
};

// Adapters
class PayPalAdapter : public PaymentProcessor {
    PayPalAPI api;
public:
    PayPalAdapter(PayPalAPI api) : api(api) {}

    void processPayment(double amount, const string& currency) override {
        api.makePayment(amount, currency);
    }
};

class StripeAdapter : public PaymentProcessor {
    StripeAPI api;
public:
    StripeAdapter(StripeAPI api) : api(api) {}

    void processPayment(double amount, const string& currency) override {
        api.chargeCustomer(amount, currency);
    }
};

// Client
class CheckoutService {
public:
    void checkout(double amount, const string& currency, string method) {
        transform(method.begin(), method.end(), method.begin(), ::tolower);

        unique_ptr<PaymentProcessor> processor;

        if (method == "creditcard") {
            processor = make_unique<CreditCardProcessor>();
        } else if (method == "paypal") {
            processor = make_unique<PayPalAdapter>(PayPalAPI());
        } else if (method == "stripe") {
            processor = make_unique<StripeAdapter>(StripeAPI());
        } else {
            cout << "Unsupported payment method: " << method << endl;
            return;
        }

        processor->processPayment(amount, currency);
    }
};

// Main
int main() {
    CheckoutService checkout;
    checkout.checkout(99.99, "USD", "creditcard");
    checkout.checkout(149.99, "USD", "paypal");
    checkout.checkout(199.99, "USD", "stripe");
    checkout.checkout(49.99, "USD", "bitcoin");
    return 0;
}
```

**csharp**

```csharp
using System;

// Main
public class Program
{
    public static void Main(string[] args)
    {
        CheckoutService checkout = new CheckoutService();
        checkout.Checkout(99.99, "USD", "creditcard");
        checkout.Checkout(149.99, "USD", "paypal");
        checkout.Checkout(199.99, "USD", "stripe");
        checkout.Checkout(49.99, "USD", "bitcoin");
    }
}

// Target interface
public interface PaymentProcessor
{
    void ProcessPayment(double amount, string currency);
}

// Native implementation
public class CreditCardProcessor : PaymentProcessor
{
    public void ProcessPayment(double amount, string currency)
    {
        Console.WriteLine("CreditCard: Processing " + currency + " " + amount);
    }
}

// External payment libraries (Adaptees)
public class PayPalAPI
{
    public void MakePayment(double amount, string currency)
    {
        Console.WriteLine("PayPal API: Making payment of "
                          + currency + " " + amount);
    }
}

public class StripeAPI
{
    public void ChargeCustomer(double amount, string currency)
    {
        Console.WriteLine("Stripe API: Charging customer "
                          + currency + " " + amount);
    }
}

// Adapters
public class PayPalAdapter : PaymentProcessor
{
    private readonly PayPalAPI api;

    public PayPalAdapter(PayPalAPI api)
    {
        this.api = api;
    }

    public void ProcessPayment(double amount, string currency)
    {
        api.MakePayment(amount, currency);
    }
}

public class StripeAdapter : PaymentProcessor
{
    private readonly StripeAPI api;

    public StripeAdapter(StripeAPI api)
    {
        this.api = api;
    }

    public void ProcessPayment(double amount, string currency)
    {
        api.ChargeCustomer(amount, currency);
    }
}

// Client
public class CheckoutService
{
    public void Checkout(double amount, string currency, string method)
    {
        PaymentProcessor processor;

        switch (method.ToLower())
        {
            case "creditcard":
                processor = new CreditCardProcessor();
                break;
            case "paypal":
                processor = new PayPalAdapter(new PayPalAPI());
                break;
            case "stripe":
                processor = new StripeAdapter(new StripeAPI());
                break;
            default:
                Console.WriteLine("Unsupported payment method: " + method);
                return;
        }

        processor.ProcessPayment(amount, currency);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

// Target interface
type PaymentProcessor interface {
	ProcessPayment(amount float64, currency string)
}

// Native implementation
type CreditCardProcessor struct{}

func (c CreditCardProcessor) ProcessPayment(amount float64, currency string) {
	fmt.Println("CreditCard: Processing", currency, amount)
}

// External payment libraries (Adaptees)
type PayPalAPI struct{}

func (p *PayPalAPI) MakePayment(amount float64, currency string) {
	fmt.Println("PayPal API: Making payment of", currency, amount)
}

type StripeAPI struct{}

func (s *StripeAPI) ChargeCustomer(amount float64, currency string) {
	fmt.Println("Stripe API: Charging customer", currency, amount)
}

// Adapters
type PayPalAdapter struct {
	api *PayPalAPI
}

func NewPayPalAdapter(api *PayPalAPI) *PayPalAdapter {
	return &PayPalAdapter{api: api}
}

func (a *PayPalAdapter) ProcessPayment(amount float64, currency string) {
	a.api.MakePayment(amount, currency)
}

type StripeAdapter struct {
	api *StripeAPI
}

func NewStripeAdapter(api *StripeAPI) *StripeAdapter {
	return &StripeAdapter{api: api}
}

func (a *StripeAdapter) ProcessPayment(amount float64, currency string) {
	a.api.ChargeCustomer(amount, currency)
}

// Client
type CheckoutService struct{}

func (c *CheckoutService) Checkout(amount float64, currency string, method string) {
	var processor PaymentProcessor

	switch strings.ToLower(method) {
	case "creditcard":
		processor = CreditCardProcessor{}
	case "paypal":
		processor = NewPayPalAdapter(&PayPalAPI{})
	case "stripe":
		processor = NewStripeAdapter(&StripeAPI{})
	default:
		fmt.Println("Unsupported payment method: " + method)
		return
	}

	processor.ProcessPayment(amount, currency)
}

// Main
func main() {
	checkout := &CheckoutService{}
	checkout.Checkout(99.99, "USD", "creditcard")
	checkout.Checkout(149.99, "USD", "paypal")
	checkout.Checkout(199.99, "USD", "stripe")
	checkout.Checkout(49.99, "USD", "bitcoin")
}
```

**java**

```java
CreditCard: Processing USD 99.99
PayPal API: Making payment of USD 149.99
Stripe API: Charging customer USD 199.99
Unsupported payment method: bitcoin
```

The`CheckoutService`works exclusively with the`PaymentProcessor`interface.

Credit Card payments process natively. PayPal and Stripe payments go through adapters that translate`processPayment()`into the library-specific method.

Adding a new payment method like Bitcoin means writing one new adapter not modifying`CheckoutService`.
