# Logging Design

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/logging-design

## 1. Why Logging Deserves Its Own Design

Almost every backend service prints something to a log at some point. It sounds trivial until you try to build it well.

A logging framework is one of those small pieces of infrastructure that quietly touches every other part of a system. Get the design wrong and every team using it pays the cost forever.

This is also a very common low level design interview question. Interviewers like it because it looks simple on the surface but rewards candidates who think about extensibility, decoupling, and consistent formatting.

We will build a small logging framework step by step, reusing the Strategy pattern for output handling and thinking ahead to Observer, since a logger is really a broadcaster of events to interested listeners.

> A logging framework needs to let calling code say what happened and how important it is, without ever needing to know where that message ends up.

> **Scope of this lesson**
> 
> We are designing a logging framework as a class exercise, not wrapping an existing library like Log4j or Winston. The ideas transfer directly to those tools once you understand the shape underneath them.

## 2. Log Levels and Why They Matter

The first design decision in any logger is the notion of a level. Levels let the same codebase stay quiet in production and verbose during debugging, without touching a single log statement.

#### The standard four levels

- debug: fine grained information useful only when actively diagnosing an issue
- info: normal operational events, such as a service starting or a request completing
- warn: something unexpected happened but the system can continue
- error: an operation failed and needs attention

Some frameworks add more levels such as trace below debug or fatal above error. Four is usually enough for a class exercise and covers almost every real use case.

#### A level is really just a threshold

Each level has a numeric rank. When you configure a logger with a minimum level, any message below that rank is dropped before it even reaches a handler.

This threshold check needs to happen as early as possible so that expensive formatting or serialization is skipped for messages nobody will see.

![Flow showing an incoming log level checked against the configured minimum level, with messages below threshold dropped and messages at or above threshold built into a LogRecord and sent to handlers](../images/logging-design/1783512341556-718581476.png)

**java**

```java
public class Main {
    public static void main(String[] args) {
        for (LogLevel level : LogLevel.values()) {
            System.out.println(level + " rank " + level.getRank());
        }
        LogLevel minLevel = LogLevel.INFO;
        System.out.println("Minimum level: " + minLevel);
        for (LogLevel level : LogLevel.values()) {
            String verdict = level.getRank() < minLevel.getRank() ? "dropped" : "kept";
            System.out.println(level + " " + verdict);
        }
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


def main():
    for level in LogLevel:
        print(f"{level.name} rank {level.get_rank()}")
    min_level = LogLevel.INFO
    print(f"Minimum level: {min_level.name}")
    for level in LogLevel:
        verdict = "dropped" if level.get_rank() < min_level.get_rank() else "kept"
        print(f"{level.name} {verdict}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

int main() {
    vector<LogLevel> levels = {LogLevel::DEBUG, LogLevel::INFO, LogLevel::WARN, LogLevel::ERROR};
    for (LogLevel level : levels) {
        cout << logLevelName(level) << " rank " << getRank(level) << endl;
    }
    LogLevel minLevel = LogLevel::INFO;
    cout << "Minimum level: " << logLevelName(minLevel) << endl;
    for (LogLevel level : levels) {
        string verdict = getRank(level) < getRank(minLevel) ? "dropped" : "kept";
        cout << logLevelName(level) << " " << verdict << endl;
    }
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
        LogLevel[] levels = { LogLevel.DEBUG, LogLevel.INFO, LogLevel.WARN, LogLevel.ERROR };
        foreach (LogLevel level in levels)
        {
            Console.WriteLine(level + " rank " + (int)level);
        }
        LogLevel minLevel = LogLevel.INFO;
        Console.WriteLine("Minimum level: " + minLevel);
        foreach (LogLevel level in levels)
        {
            string verdict = (int)level < (int)minLevel ? "dropped" : "kept";
            Console.WriteLine(level + " " + verdict);
        }
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import "fmt"

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

func main() {
	levels := []LogLevel{DEBUG, INFO, WARN, ERROR}
	for _, level := range levels {
		fmt.Printf("%s rank %d\n", level, level.Rank())
	}
	minLevel := INFO
	fmt.Println("Minimum level: " + minLevel.String())
	for _, level := range levels {
		verdict := "kept"
		if level.Rank() < minLevel.Rank() {
			verdict = "dropped"
		}
		fmt.Println(level.String() + " " + verdict)
	}
}
```

Notice that this enum has no knowledge of formatting or output. It answers exactly one question: how severe is this event. Keeping it this narrow makes it reusable everywhere.

## 3. The Appender or Handler Abstraction

The piece that decides where a log line actually goes is usually called an appender or a handler, depending on which framework you have used before.

The core idea is the same. A handler is a small object with one job: take a fully formatted log record and send it somewhere.

#### Why not just call console.log directly

If every part of the codebase calls console.log directly, switching to a file or a remote log service later means editing every call site.

That is exactly the kind of change that a good abstraction should absorb in one place instead of hundreds.

#### Defining the handler interface

A handler interface needs exactly one method most of the time: handle, which accepts a structured log record and does the actual writing.

![Diagram showing the Handler interface implemented by ConsoleHandler and FileHandler, each writing to a different output destination](../images/logging-design/1783512343494-979727408.png)

**java**

```java
import java.io.FileWriter;
import java.io.IOException;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Handler console = new ConsoleHandler();
        Handler file = new FileHandler("app.log");
        List<Handler> handlers = Arrays.asList(console, file);
        System.out.println("Handlers ready: " + handlers.size());
        console.handle(new LogRecord(LogLevel.INFO, "OrderService", "Order placed"));
        console.handle(new LogRecord(LogLevel.ERROR, "OrderService", "Payment declined"));
        System.out.println("FileHandler appends the same lines to app.log");
    }
}

interface Handler {
    void handle(LogRecord record);
}

class ConsoleHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        System.out.println(record.getFormatted());
    }
}

class FileHandler implements Handler {
    private final String filePath;

    public FileHandler(String filePath) {
        this.filePath = filePath;
    }

    @Override
    public void handle(LogRecord record) {
        try (FileWriter fw = new FileWriter(filePath, true)) {
            fw.write(record.getFormatted() + System.lineSeparator());
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class ConsoleHandler(Handler):
    def handle(self, record):
        print(record.get_formatted())


class FileHandler(Handler):
    def __init__(self, file_path):
        self.file_path = file_path

    def handle(self, record):
        with open(self.file_path, "a") as f:
            f.write(record.get_formatted() + "\n")


def main():
    console = ConsoleHandler()
    file = FileHandler("app.log")
    handlers = [console, file]
    print(f"Handlers ready: {len(handlers)}")
    console.handle(LogRecord(LogLevel.INFO, "OrderService", "Order placed"))
    console.handle(LogRecord(LogLevel.ERROR, "OrderService", "Payment declined"))
    print("FileHandler appends the same lines to app.log")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class ConsoleHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        cout << record.getFormatted() << endl;
    }
};

class FileHandler : public Handler {
private:
    string filePath;

public:
    FileHandler(string filePath) : filePath(filePath) {}

    void handle(const LogRecord& record) override {
        ofstream out(filePath, ios::app);
        if (!out) {
            throw runtime_error("Unable to open log file: " + filePath);
        }
        out << record.getFormatted() << "\n";
    }
};

int main() {
    ConsoleHandler console;
    FileHandler file("app.log");
    vector<Handler*> handlers = {&console, &file};
    cout << "Handlers ready: " << handlers.size() << endl;
    console.handle(LogRecord(LogLevel::INFO, "OrderService", "Order placed"));
    console.handle(LogRecord(LogLevel::ERROR, "OrderService", "Payment declined"));
    cout << "FileHandler appends the same lines to app.log" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;

public class Program
{
    public static void Main(string[] args)
    {
        IHandler console = new ConsoleHandler();
        IHandler file = new FileHandler("app.log");
        List<IHandler> handlers = new List<IHandler> { console, file };
        Console.WriteLine("Handlers ready: " + handlers.Count);
        console.Handle(new LogRecord(LogLevel.INFO, "OrderService", "Order placed"));
        console.Handle(new LogRecord(LogLevel.ERROR, "OrderService", "Payment declined"));
        Console.WriteLine("FileHandler appends the same lines to app.log");
    }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class ConsoleHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        Console.WriteLine(record.GetFormatted());
    }
}

class FileHandler : IHandler
{
    private readonly string filePath;

    public FileHandler(string filePath)
    {
        this.filePath = filePath;
    }

    public void Handle(LogRecord record)
    {
        File.AppendAllText(filePath, record.GetFormatted() + Environment.NewLine);
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"os"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type ConsoleHandler struct{}

func (h *ConsoleHandler) Handle(record *LogRecord) {
	fmt.Println(record.GetFormatted())
}

type FileHandler struct {
	filePath string
}

func NewFileHandler(filePath string) *FileHandler {
	return &FileHandler{filePath: filePath}
}

func (h *FileHandler) Handle(record *LogRecord) {
	f, err := os.OpenFile(h.filePath, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0644)
	if err != nil {
		panic(err)
	}
	defer f.Close()
	if _, err := f.WriteString(record.GetFormatted() + "\n"); err != nil {
		panic(err)
	}
}

func main() {
	var console Handler = &ConsoleHandler{}
	var file Handler = NewFileHandler("app.log")
	handlers := []Handler{console, file}
	fmt.Printf("Handlers ready: %d\n", len(handlers))
	console.Handle(NewLogRecord(INFO, "OrderService", "Order placed"))
	console.Handle(NewLogRecord(ERROR, "OrderService", "Payment declined"))
	fmt.Println("FileHandler appends the same lines to app.log")
}
```

This is the Strategy pattern again, applied to output. The logger holds a reference to one or more Handler objects and never cares which concrete class they are.

## 4. A Pluggable Design Using Multiple Handlers

A single logger often needs to send the same message to more than one place at once. A production service might log to the console for local debugging and to a remote service for aggregation.

#### The logger holds a list, not a single handler

Instead of a single handler reference, the logger keeps a list of handlers and loops over them for every record.

#### Registering and removing handlers at runtime

A good design lets handlers be added or removed after the logger is constructed. This matters for tests, where you might attach a capturing handler temporarily and remove it afterward.

![A Logger routing formatted records through a Formatter to multiple pluggable handlers: console, file, and remote](../images/logging-design/1783495527797-826771466.png)

The diagram above shows the shape we are building toward. The logger never imports ConsoleHandler or FileHandler directly. It only knows about the Handler interface.

**java**

```java
import java.io.FileWriter;
import java.io.IOException;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Logger logger = new Logger("OrderService", LogLevel.INFO);
        Handler console = new ConsoleHandler();
        Handler file = new FileHandler("app.log");
        logger.addHandler(console);
        logger.addHandler(file);
        System.out.println("Handlers after adding: " + logger.getHandlerCount());
        logger.removeHandler(file);
        System.out.println("Handlers after removing FileHandler: " + logger.getHandlerCount());
    }
}

class Logger {
    private final String name;
    private final LogLevel minLevel;
    private final List<Handler> handlers = new ArrayList<>();

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void addHandler(Handler handler) {
        handlers.add(handler);
    }

    public void removeHandler(Handler handler) {
        handlers.remove(handler);
    }

    public int getHandlerCount() {
        return handlers.size();
    }
}

interface Handler {
    void handle(LogRecord record);
}

class ConsoleHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        System.out.println(record.getFormatted());
    }
}

class FileHandler implements Handler {
    private final String filePath;

    public FileHandler(String filePath) {
        this.filePath = filePath;
    }

    @Override
    public void handle(LogRecord record) {
        try (FileWriter fw = new FileWriter(filePath, true)) {
            fw.write(record.getFormatted() + System.lineSeparator());
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class ConsoleHandler(Handler):
    def handle(self, record):
        print(record.get_formatted())


class FileHandler(Handler):
    def __init__(self, file_path):
        self.file_path = file_path

    def handle(self, record):
        with open(self.file_path, "a") as f:
            f.write(record.get_formatted() + "\n")


class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def remove_handler(self, handler):
        self.handlers = [h for h in self.handlers if h is not handler]

    def get_handler_count(self):
        return len(self.handlers)


def main():
    logger = Logger("OrderService", LogLevel.INFO)
    console = ConsoleHandler()
    file = FileHandler("app.log")
    logger.add_handler(console)
    logger.add_handler(file)
    print(f"Handlers after adding: {logger.get_handler_count()}")
    logger.remove_handler(file)
    print(f"Handlers after removing FileHandler: {logger.get_handler_count()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <algorithm>
#include <ctime>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class ConsoleHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        cout << record.getFormatted() << endl;
    }
};

class FileHandler : public Handler {
private:
    string filePath;

public:
    FileHandler(string filePath) : filePath(filePath) {}

    void handle(const LogRecord& record) override {
        ofstream out(filePath, ios::app);
        if (!out) {
            throw runtime_error("Unable to open log file: " + filePath);
        }
        out << record.getFormatted() << "\n";
    }
};

class Logger {
private:
    string name;
    LogLevel minLevel;
    vector<Handler*> handlers;

public:
    Logger(string name, LogLevel minLevel) : name(name), minLevel(minLevel) {}

    void addHandler(Handler* handler) {
        handlers.push_back(handler);
    }

    void removeHandler(Handler* handler) {
        handlers.erase(remove(handlers.begin(), handlers.end(), handler), handlers.end());
    }

    int getHandlerCount() const {
        return static_cast<int>(handlers.size());
    }
};

int main() {
    Logger logger("OrderService", LogLevel::INFO);
    ConsoleHandler console;
    FileHandler file("app.log");
    logger.addHandler(&console);
    logger.addHandler(&file);
    cout << "Handlers after adding: " << logger.getHandlerCount() << endl;
    logger.removeHandler(&file);
    cout << "Handlers after removing FileHandler: " << logger.getHandlerCount() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new Logger("OrderService", LogLevel.INFO);
        IHandler console = new ConsoleHandler();
        IHandler file = new FileHandler("app.log");
        logger.AddHandler(console);
        logger.AddHandler(file);
        Console.WriteLine("Handlers after adding: " + logger.GetHandlerCount());
        logger.RemoveHandler(file);
        Console.WriteLine("Handlers after removing FileHandler: " + logger.GetHandlerCount());
    }
}

class Logger
{
    private readonly string name;
    private readonly LogLevel minLevel;
    private readonly List<IHandler> handlers = new List<IHandler>();

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void AddHandler(IHandler handler)
    {
        handlers.Add(handler);
    }

    public void RemoveHandler(IHandler handler)
    {
        handlers.Remove(handler);
    }

    public int GetHandlerCount()
    {
        return handlers.Count;
    }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class ConsoleHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        Console.WriteLine(record.GetFormatted());
    }
}

class FileHandler : IHandler
{
    private readonly string filePath;

    public FileHandler(string filePath)
    {
        this.filePath = filePath;
    }

    public void Handle(LogRecord record)
    {
        File.AppendAllText(filePath, record.GetFormatted() + Environment.NewLine);
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"os"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type ConsoleHandler struct{}

func (h *ConsoleHandler) Handle(record *LogRecord) {
	fmt.Println(record.GetFormatted())
}

type FileHandler struct {
	filePath string
}

func NewFileHandler(filePath string) *FileHandler {
	return &FileHandler{filePath: filePath}
}

func (h *FileHandler) Handle(record *LogRecord) {
	f, err := os.OpenFile(h.filePath, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0644)
	if err != nil {
		panic(err)
	}
	defer f.Close()
	if _, err := f.WriteString(record.GetFormatted() + "\n"); err != nil {
		panic(err)
	}
}

type Logger struct {
	name     string
	minLevel LogLevel
	handlers []Handler
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) AddHandler(handler Handler) {
	l.handlers = append(l.handlers, handler)
}

func (l *Logger) RemoveHandler(handler Handler) {
	for i, h := range l.handlers {
		if h == handler {
			l.handlers = append(l.handlers[:i], l.handlers[i+1:]...)
			return
		}
	}
}

func (l *Logger) GetHandlerCount() int {
	return len(l.handlers)
}

func main() {
	logger := NewLogger("OrderService", INFO)
	console := &ConsoleHandler{}
	file := NewFileHandler("app.log")
	logger.AddHandler(console)
	logger.AddHandler(file)
	fmt.Printf("Handlers after adding: %d\n", logger.GetHandlerCount())
	logger.RemoveHandler(file)
	fmt.Printf("Handlers after removing FileHandler: %d\n", logger.GetHandlerCount())
}
```

> **Fan out, not fallback**
> 
> Multiple handlers on one logger is fan out. Every handler receives every record independently. It is not a fallback chain where the next handler only runs if the previous one fails.

## 5. Formatting Messages With Useful Context

A raw message string like "user not found" is nearly useless in a production log stream with thousands of lines per minute.

A well designed logger attaches context automatically so every line is self describing, without the caller having to remember to add it.

#### What belongs in every log line

- timestamp: when the event happened, in a sortable format such as ISO 8601
- level: DEBUG, INFO, WARN, or ERROR so lines can be filtered
- source: the module, class, or logger name that produced the line
- message: the human readable description of what happened

#### Separating the record from the formatter

It helps to build a plain LogRecord object first, then hand it to a separate Formatter that turns it into a string. This keeps formatting swappable, just like handlers.

![Pipeline showing a raw level and message turned into a LogRecord and then into a formatted string by a separate Formatter](../images/logging-design/1783512346110-188314615.png)

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;

public class Main {
    public static void main(String[] args) {
        LogRecord record = new LogRecord(LogLevel.WARN, "InventoryService", "Stock running low for item 42");
        System.out.println(record.getFormatted());
        System.out.println("Level: " + record.getLevel());
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


def main():
    record = LogRecord(LogLevel.WARN, "InventoryService", "Stock running low for item 42")
    print(record.get_formatted())
    print(f"Level: {record.get_level().name}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <iostream>
#include <string>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

int main() {
    LogRecord record(LogLevel::WARN, "InventoryService", "Stock running low for item 42");
    cout << record.getFormatted() << endl;
    cout << "Level: " << logLevelName(record.getLevel()) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        LogRecord record = new LogRecord(LogLevel.WARN, "InventoryService", "Stock running low for item 42");
        Console.WriteLine(record.GetFormatted());
        Console.WriteLine("Level: " + record.Level);
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

func main() {
	record := NewLogRecord(WARN, "InventoryService", "Stock running low for item 42")
	fmt.Println(record.GetFormatted())
	fmt.Println("Level: " + record.GetLevel().String())
}
```

With this split, a team that wants JSON formatted logs for a log aggregation tool can write one new Formatter class and swap it in without touching Logger or any Handler.

## 6. Wiring It Together: A Full Worked Example

Now we connect Logger, Handler, and Formatter into one small working framework, matching the pluggable diagram from earlier.

#### Step 1: the logger builds a record and hands it to each handler

#### Step 2: each handler formats and writes independently

Note that in this version each handler owns its own formatter, so a remote handler could emit JSON while a console handler emits plain text, from the exact same log call.

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        RemoteClient remoteClient = new RemoteClient();

        Logger logger = new Logger("PaymentService", LogLevel.DEBUG);
        logger.addHandler(new ConsoleHandler());
        logger.addHandler(new FileHandler("./payment.log"));
        logger.addHandler(new RemoteHandler(remoteClient));

        logger.info("Payment processed successfully");
        logger.error("Payment gateway timed out");
    }
}

class Logger {
    private final String name;
    private final LogLevel minLevel;
    private final List<Handler> handlers = new ArrayList<>();

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void addHandler(Handler handler) {
        handlers.add(handler);
    }

    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return;
        LogRecord record = new LogRecord(level, name, message);
        for (Handler handler : handlers) {
            handler.handle(record);
        }
    }

    public void debug(String message) { log(LogLevel.DEBUG, message); }
    public void info(String message) { log(LogLevel.INFO, message); }
    public void warn(String message) { log(LogLevel.WARN, message); }
    public void error(String message) { log(LogLevel.ERROR, message); }
}

class RemoteHandler implements Handler {
    private final RemoteClient client;

    public RemoteHandler(RemoteClient client) {
        this.client = client;
    }

    @Override
    public void handle(LogRecord record) {
        client.send(record);
    }
}

class RemoteClient {
    public void send(LogRecord record) {
        System.out.println("[remote] " + record.getFormatted());
    }
}

interface Handler {
    void handle(LogRecord record);
}

class ConsoleHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        System.out.println(record.getFormatted());
    }
}

class FileHandler implements Handler {
    private final String filePath;

    public FileHandler(String filePath) {
        this.filePath = filePath;
    }

    @Override
    public void handle(LogRecord record) {
        System.out.println("[file " + filePath + "] " + record.getFormatted());
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class ConsoleHandler(Handler):
    def handle(self, record):
        print(record.get_formatted())


class FileHandler(Handler):
    def __init__(self, file_path):
        self.file_path = file_path

    def handle(self, record):
        print(f"[file {self.file_path}] {record.get_formatted()}")


class RemoteClient:
    def send(self, record):
        print(f"[remote] {record.get_formatted()}")


class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def log(self, level, message):
        if level.get_rank() < self.min_level.get_rank():
            return
        record = LogRecord(level, self.name, message)
        for handler in self.handlers:
            handler.handle(record)

    def debug(self, message): self.log(LogLevel.DEBUG, message)
    def info(self, message): self.log(LogLevel.INFO, message)
    def warn(self, message): self.log(LogLevel.WARN, message)
    def error(self, message): self.log(LogLevel.ERROR, message)


class RemoteHandler(Handler):
    def __init__(self, client):
        self.client = client

    def handle(self, record):
        self.client.send(record)


def main():
    remote_client = RemoteClient()

    logger = Logger("PaymentService", LogLevel.DEBUG)
    logger.add_handler(ConsoleHandler())
    logger.add_handler(FileHandler("./payment.log"))
    logger.add_handler(RemoteHandler(remote_client))

    logger.info("Payment processed successfully")
    logger.error("Payment gateway timed out")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class ConsoleHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        cout << record.getFormatted() << endl;
    }
};

class FileHandler : public Handler {
private:
    string filePath;

public:
    FileHandler(string filePath) : filePath(filePath) {}

    void handle(const LogRecord& record) override {
        cout << "[file " << filePath << "] " << record.getFormatted() << endl;
    }
};

class RemoteClient {
public:
    void send(const LogRecord& record) {
        cout << "[remote] " << record.getFormatted() << endl;
    }
};

class Logger {
private:
    string name;
    LogLevel minLevel;
    vector<Handler*> handlers;

public:
    Logger(string name, LogLevel minLevel) : name(name), minLevel(minLevel) {}

    void addHandler(Handler* handler) {
        handlers.push_back(handler);
    }

    void log(LogLevel level, string message) {
        if (getRank(level) < getRank(minLevel)) return;
        LogRecord record(level, name, message);
        for (Handler* handler : handlers) {
            handler->handle(record);
        }
    }

    void debug(string message) { log(LogLevel::DEBUG, message); }
    void info(string message)  { log(LogLevel::INFO, message); }
    void warn(string message)  { log(LogLevel::WARN, message); }
    void error(string message) { log(LogLevel::ERROR, message); }
};

class RemoteHandler : public Handler {
private:
    RemoteClient* client;

public:
    RemoteHandler(RemoteClient* client) : client(client) {}

    void handle(const LogRecord& record) override {
        client->send(record);
    }
};

int main() {
    RemoteClient client;
    RemoteClient* remoteClient = &client;

    Logger logger("PaymentService", LogLevel::DEBUG);
    logger.addHandler(new ConsoleHandler());
    logger.addHandler(new FileHandler("./payment.log"));
    logger.addHandler(new RemoteHandler(remoteClient));

    logger.info("Payment processed successfully");
    logger.error("Payment gateway timed out");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        RemoteClient remoteClient = new RemoteClient();

        Logger logger = new Logger("PaymentService", LogLevel.DEBUG);
        logger.AddHandler(new ConsoleHandler());
        logger.AddHandler(new FileHandler("./payment.log"));
        logger.AddHandler(new RemoteHandler(remoteClient));

        logger.Info("Payment processed successfully");
        logger.Error("Payment gateway timed out");
    }
}

class Logger
{
    private readonly string name;
    private readonly LogLevel minLevel;
    private readonly List<IHandler> handlers = new List<IHandler>();

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void AddHandler(IHandler handler)
    {
        handlers.Add(handler);
    }

    public void Log(LogLevel level, string message)
    {
        if ((int)level < (int)minLevel) return;
        LogRecord record = new LogRecord(level, name, message);
        foreach (IHandler handler in handlers)
        {
            handler.Handle(record);
        }
    }

    public void Debug(string message) { Log(LogLevel.DEBUG, message); }
    public void Info(string message) { Log(LogLevel.INFO, message); }
    public void Warn(string message) { Log(LogLevel.WARN, message); }
    public void Error(string message) { Log(LogLevel.ERROR, message); }
}

class RemoteHandler : IHandler
{
    private readonly RemoteClient client;

    public RemoteHandler(RemoteClient client)
    {
        this.client = client;
    }

    public void Handle(LogRecord record)
    {
        client.Send(record);
    }
}

class RemoteClient
{
    public void Send(LogRecord record)
    {
        Console.WriteLine("[remote] " + record.GetFormatted());
    }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class ConsoleHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        Console.WriteLine(record.GetFormatted());
    }
}

class FileHandler : IHandler
{
    private readonly string filePath;

    public FileHandler(string filePath)
    {
        this.filePath = filePath;
    }

    public void Handle(LogRecord record)
    {
        Console.WriteLine("[file " + filePath + "] " + record.GetFormatted());
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type ConsoleHandler struct{}

func (h *ConsoleHandler) Handle(record *LogRecord) {
	fmt.Println(record.GetFormatted())
}

type FileHandler struct {
	filePath string
}

func NewFileHandler(filePath string) *FileHandler {
	return &FileHandler{filePath: filePath}
}

func (h *FileHandler) Handle(record *LogRecord) {
	fmt.Println("[file " + h.filePath + "] " + record.GetFormatted())
}

type RemoteClient struct{}

func (c *RemoteClient) Send(record *LogRecord) {
	fmt.Println("[remote] " + record.GetFormatted())
}

type Logger struct {
	name     string
	minLevel LogLevel
	handlers []Handler
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) AddHandler(handler Handler) {
	l.handlers = append(l.handlers, handler)
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.Rank() < l.minLevel.Rank() {
		return
	}
	record := NewLogRecord(level, l.name, message)
	for _, handler := range l.handlers {
		handler.Handle(record)
	}
}

func (l *Logger) Debug(message string) { l.Log(DEBUG, message) }
func (l *Logger) Info(message string)  { l.Log(INFO, message) }
func (l *Logger) Warn(message string)  { l.Log(WARN, message) }
func (l *Logger) Error(message string) { l.Log(ERROR, message) }

type RemoteHandler struct {
	client *RemoteClient
}

func NewRemoteHandler(client *RemoteClient) *RemoteHandler {
	return &RemoteHandler{client: client}
}

func (h *RemoteHandler) Handle(record *LogRecord) {
	h.client.Send(record)
}

func main() {
	remoteClient := &RemoteClient{}

	logger := NewLogger("PaymentService", DEBUG)
	logger.AddHandler(&ConsoleHandler{})
	logger.AddHandler(NewFileHandler("./payment.log"))
	logger.AddHandler(NewRemoteHandler(remoteClient))

	logger.Info("Payment processed successfully")
	logger.Error("Payment gateway timed out")
}
```

> 🧪 **Reading the wiring above**
> 
> PaymentService creates one Logger and attaches three handlers at startup. Every call to info or error fans out to console, file, and remote automatically. No call site anywhere in the payment code needs to know how many handlers exist or what they do.

## 7. Adding a New Output Without Touching Existing Code

Suppose product asks for a Slack alert on every error level log, without changing anything about the console or file behavior.

#### Step 1: write a new handler

Create a SlackHandler class that implements the same Handler interface, filtering internally for error level records if needed.

#### Step 2: register it

Call logger.addHandler(new SlackHandler(webhookUrl)) once, wherever the logger is constructed.

#### Step 3: nothing else changes

Logger, ConsoleHandler, FileHandler, and every call site that does logger.info or logger.error remain completely untouched.

![Diagram showing Logger, ConsoleHandler and FileHandler left unchanged while a new SlackHandler is added and sends an alert for error level records](../images/logging-design/1783512347716-308058800.png)

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Logger logger = new Logger("PaymentService", LogLevel.DEBUG);
        logger.addHandler(new ConsoleHandler());
        logger.addHandler(new SlackHandler("https://hooks.example.com/abc", LogLevel.ERROR));

        logger.info("Payment processed successfully");
        logger.error("Payment gateway timed out");
    }
}

class SlackHandler implements Handler {
    private final String webhookUrl;
    private final LogLevel minLevel;

    public SlackHandler(String webhookUrl, LogLevel minLevel) {
        this.webhookUrl = webhookUrl;
        this.minLevel = minLevel;
    }

    @Override
    public void handle(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return;
        WebhookClient.post(webhookUrl, record.getFormatted());
    }
}

class WebhookClient {
    public static void post(String url, String text) {
        System.out.println("[webhook " + url + "] " + text);
    }
}

class Logger {
    private final String name;
    private final LogLevel minLevel;
    private final List<Handler> handlers = new ArrayList<>();

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void addHandler(Handler handler) {
        handlers.add(handler);
    }

    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return;
        LogRecord record = new LogRecord(level, name, message);
        for (Handler handler : handlers) {
            handler.handle(record);
        }
    }

    public void debug(String message) { log(LogLevel.DEBUG, message); }
    public void info(String message) { log(LogLevel.INFO, message); }
    public void warn(String message) { log(LogLevel.WARN, message); }
    public void error(String message) { log(LogLevel.ERROR, message); }
}

interface Handler {
    void handle(LogRecord record);
}

class ConsoleHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        System.out.println(record.getFormatted());
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class ConsoleHandler(Handler):
    def handle(self, record):
        print(record.get_formatted())


class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def log(self, level, message):
        if level.get_rank() < self.min_level.get_rank():
            return
        record = LogRecord(level, self.name, message)
        for handler in self.handlers:
            handler.handle(record)

    def debug(self, message): self.log(LogLevel.DEBUG, message)
    def info(self, message): self.log(LogLevel.INFO, message)
    def warn(self, message): self.log(LogLevel.WARN, message)
    def error(self, message): self.log(LogLevel.ERROR, message)


class WebhookClient:
    @staticmethod
    def post(url, text):
        print(f"[webhook {url}] {text}")


class SlackHandler(Handler):
    def __init__(self, webhook_url, min_level):
        self.webhook_url = webhook_url
        self.min_level = min_level

    def handle(self, record):
        if record.get_level().get_rank() < self.min_level.get_rank():
            return
        WebhookClient.post(self.webhook_url, record.get_formatted())


def main():
    logger = Logger("PaymentService", LogLevel.DEBUG)
    logger.add_handler(ConsoleHandler())
    logger.add_handler(SlackHandler("https://hooks.example.com/abc", LogLevel.ERROR))

    logger.info("Payment processed successfully")
    logger.error("Payment gateway timed out")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class ConsoleHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        cout << record.getFormatted() << endl;
    }
};

class Logger {
private:
    string name;
    LogLevel minLevel;
    vector<Handler*> handlers;

public:
    Logger(string name, LogLevel minLevel) : name(name), minLevel(minLevel) {}

    void addHandler(Handler* handler) {
        handlers.push_back(handler);
    }

    void log(LogLevel level, string message) {
        if (getRank(level) < getRank(minLevel)) return;
        LogRecord record(level, name, message);
        for (Handler* handler : handlers) {
            handler->handle(record);
        }
    }

    void debug(string message) { log(LogLevel::DEBUG, message); }
    void info(string message)  { log(LogLevel::INFO, message); }
    void warn(string message)  { log(LogLevel::WARN, message); }
    void error(string message) { log(LogLevel::ERROR, message); }
};

class WebhookClient {
public:
    static void post(const string& url, const string& text) {
        cout << "[webhook " << url << "] " << text << endl;
    }
};

class SlackHandler : public Handler {
private:
    string webhookUrl;
    LogLevel minLevel;

public:
    SlackHandler(string webhookUrl, LogLevel minLevel)
        : webhookUrl(webhookUrl), minLevel(minLevel) {}

    void handle(const LogRecord& record) override {
        if (getRank(record.getLevel()) < getRank(minLevel)) return;
        WebhookClient::post(webhookUrl, record.getFormatted());
    }
};

int main() {
    Logger logger("PaymentService", LogLevel::DEBUG);
    logger.addHandler(new ConsoleHandler());
    logger.addHandler(new SlackHandler("https://hooks.example.com/abc", LogLevel::ERROR));

    logger.info("Payment processed successfully");
    logger.error("Payment gateway timed out");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new Logger("PaymentService", LogLevel.DEBUG);
        logger.AddHandler(new ConsoleHandler());
        logger.AddHandler(new SlackHandler("https://hooks.example.com/abc", LogLevel.ERROR));

        logger.Info("Payment processed successfully");
        logger.Error("Payment gateway timed out");
    }
}

class SlackHandler : IHandler
{
    private readonly string webhookUrl;
    private readonly LogLevel minLevel;

    public SlackHandler(string webhookUrl, LogLevel minLevel)
    {
        this.webhookUrl = webhookUrl;
        this.minLevel = minLevel;
    }

    public void Handle(LogRecord record)
    {
        if ((int)record.Level < (int)minLevel) return;
        WebhookClient.Post(webhookUrl, record.GetFormatted());
    }
}

static class WebhookClient
{
    public static void Post(string url, string text)
    {
        Console.WriteLine("[webhook " + url + "] " + text);
    }
}

class Logger
{
    private readonly string name;
    private readonly LogLevel minLevel;
    private readonly List<IHandler> handlers = new List<IHandler>();

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void AddHandler(IHandler handler)
    {
        handlers.Add(handler);
    }

    public void Log(LogLevel level, string message)
    {
        if ((int)level < (int)minLevel) return;
        LogRecord record = new LogRecord(level, name, message);
        foreach (IHandler handler in handlers)
        {
            handler.Handle(record);
        }
    }

    public void Debug(string message) { Log(LogLevel.DEBUG, message); }
    public void Info(string message) { Log(LogLevel.INFO, message); }
    public void Warn(string message) { Log(LogLevel.WARN, message); }
    public void Error(string message) { Log(LogLevel.ERROR, message); }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class ConsoleHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        Console.WriteLine(record.GetFormatted());
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type ConsoleHandler struct{}

func (h *ConsoleHandler) Handle(record *LogRecord) {
	fmt.Println(record.GetFormatted())
}

type Logger struct {
	name     string
	minLevel LogLevel
	handlers []Handler
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) AddHandler(handler Handler) {
	l.handlers = append(l.handlers, handler)
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.Rank() < l.minLevel.Rank() {
		return
	}
	record := NewLogRecord(level, l.name, message)
	for _, handler := range l.handlers {
		handler.Handle(record)
	}
}

func (l *Logger) Debug(message string) { l.Log(DEBUG, message) }
func (l *Logger) Info(message string)  { l.Log(INFO, message) }
func (l *Logger) Warn(message string)  { l.Log(WARN, message) }
func (l *Logger) Error(message string) { l.Log(ERROR, message) }

func PostWebhook(url, text string) {
	fmt.Println("[webhook " + url + "] " + text)
}

type SlackHandler struct {
	webhookURL string
	minLevel   LogLevel
}

func NewSlackHandler(webhookURL string, minLevel LogLevel) *SlackHandler {
	return &SlackHandler{webhookURL: webhookURL, minLevel: minLevel}
}

func (h *SlackHandler) Handle(record *LogRecord) {
	if record.GetLevel().Rank() < h.minLevel.Rank() {
		return
	}
	PostWebhook(h.webhookURL, record.GetFormatted())
}

func main() {
	logger := NewLogger("PaymentService", DEBUG)
	logger.AddHandler(&ConsoleHandler{})
	logger.AddHandler(NewSlackHandler("https://hooks.example.com/abc", ERROR))

	logger.Info("Payment processed successfully")
	logger.Error("Payment gateway timed out")
}
```

This is the entire point of the Strategy based handler design. New behavior is added by writing a new class, not by editing an existing one.

## 8. Per Handler Filtering and Independent Thresholds

So far the minimum level lived only on the Logger. In practice each handler often needs its own threshold too.

A console handler during development might show everything from debug upward, while the remote handler only forwards warn and above to avoid flooding a paid log aggregation service.

#### Letting handlers opt out independently

The simplest way is to give each handler its own minLevel field and check it inside handle, before doing any actual writing.

| Handler | Typical minimum level | Reason |
|---|---|---|
| ConsoleHandler | debug | Cheap, useful for local development |
| FileHandler | info | Keeps disk usage reasonable in production |
| RemoteHandler | warn | Remote ingestion is often billed per event |

> **Two layers of filtering**
> 
> The logger level is a first coarse filter. Each handler level is a second, finer filter. A message must pass both to actually reach an output.

## 9. A Few Practical Considerations

A class exercise version of this framework can stop at the design above, but real systems add a handful of practical concerns worth knowing.

#### Buffering and async writes

Writing to a file or a remote service synchronously on every log call can slow down request handling. Many production loggers queue records and flush them on a background thread or timer.

#### Structured versus plain text output

A remote log aggregation service usually wants structured JSON, not a formatted string meant for a terminal. This is another reason to keep the Formatter separate from the Handler.

#### Failure isolation between handlers

If the remote handler throws because the network is down, that should never prevent the console or file handler from writing. Wrap each handler call in its own try or catch inside the loop.

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Logger logger = new Logger("PaymentService", LogLevel.INFO);
        logger.addHandler(new FailingRemoteHandler());
        logger.addHandler(new ConsoleHandler());

        logger.error("Payment gateway timed out");
        logger.debug("Retrying gateway call");
        System.out.println("Console handler still received the error");
    }
}

class Logger {
    private final String name;
    private final LogLevel minLevel;
    private final List<Handler> handlers = new ArrayList<>();

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void addHandler(Handler handler) {
        handlers.add(handler);
    }

    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return;
        LogRecord record = new LogRecord(level, name, message);
        for (Handler handler : handlers) {
            try {
                handler.handle(record);
            } catch (Exception err) {
                System.err.println("Handler failed: " + err.getMessage());
            }
        }
    }

    public void debug(String message) { log(LogLevel.DEBUG, message); }
    public void info(String message) { log(LogLevel.INFO, message); }
    public void warn(String message) { log(LogLevel.WARN, message); }
    public void error(String message) { log(LogLevel.ERROR, message); }
}

class FailingRemoteHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        throw new RuntimeException("remote log service unreachable");
    }
}

interface Handler {
    void handle(LogRecord record);
}

class ConsoleHandler implements Handler {
    @Override
    public void handle(LogRecord record) {
        System.out.println(record.getFormatted());
    }
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
import sys
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class ConsoleHandler(Handler):
    def handle(self, record):
        print(record.get_formatted())


class FailingRemoteHandler(Handler):
    def handle(self, record):
        raise RuntimeError("remote log service unreachable")


class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def log(self, level, message):
        if level.get_rank() < self.min_level.get_rank():
            return
        record = LogRecord(level, self.name, message)
        for handler in self.handlers:
            try:
                handler.handle(record)
            except Exception as err:
                print(f"Handler failed: {err}", file=sys.stderr)

    def debug(self, message): self.log(LogLevel.DEBUG, message)
    def info(self, message): self.log(LogLevel.INFO, message)
    def warn(self, message): self.log(LogLevel.WARN, message)
    def error(self, message): self.log(LogLevel.ERROR, message)


def main():
    logger = Logger("PaymentService", LogLevel.INFO)
    logger.add_handler(FailingRemoteHandler())
    logger.add_handler(ConsoleHandler())

    logger.error("Payment gateway timed out")
    logger.debug("Retrying gateway call")
    print("Console handler still received the error")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class ConsoleHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        cout << record.getFormatted() << endl;
    }
};

class FailingRemoteHandler : public Handler {
public:
    void handle(const LogRecord& record) override {
        throw runtime_error("remote log service unreachable");
    }
};

class Logger {
private:
    string name;
    LogLevel minLevel;
    vector<Handler*> handlers;

public:
    Logger(string name, LogLevel minLevel) : name(name), minLevel(minLevel) {}

    void addHandler(Handler* handler) {
        handlers.push_back(handler);
    }

    void log(LogLevel level, string message) {
        if (getRank(level) < getRank(minLevel)) return;
        LogRecord record(level, name, message);
        for (Handler* handler : handlers) {
            try {
                handler->handle(record);
            } catch (const exception& err) {
                cerr << "Handler failed: " << err.what() << endl;
            }
        }
    }

    void debug(string message) { log(LogLevel::DEBUG, message); }
    void info(string message)  { log(LogLevel::INFO, message); }
    void warn(string message)  { log(LogLevel::WARN, message); }
    void error(string message) { log(LogLevel::ERROR, message); }
};

int main() {
    Logger logger("PaymentService", LogLevel::INFO);
    FailingRemoteHandler remote;
    ConsoleHandler console;
    logger.addHandler(&remote);
    logger.addHandler(&console);

    logger.error("Payment gateway timed out");
    logger.debug("Retrying gateway call");
    cout << "Console handler still received the error" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger = new Logger("PaymentService", LogLevel.INFO);
        logger.AddHandler(new FailingRemoteHandler());
        logger.AddHandler(new ConsoleHandler());

        logger.Error("Payment gateway timed out");
        logger.Debug("Retrying gateway call");
        Console.WriteLine("Console handler still received the error");
    }
}

class Logger
{
    private readonly string name;
    private readonly LogLevel minLevel;
    private readonly List<IHandler> handlers = new List<IHandler>();

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void AddHandler(IHandler handler)
    {
        handlers.Add(handler);
    }

    public void Log(LogLevel level, string message)
    {
        if ((int)level < (int)minLevel) return;
        LogRecord record = new LogRecord(level, name, message);
        foreach (IHandler handler in handlers)
        {
            try
            {
                handler.Handle(record);
            }
            catch (Exception err)
            {
                Console.Error.WriteLine("Handler failed: " + err.Message);
            }
        }
    }

    public void Debug(string message) { Log(LogLevel.DEBUG, message); }
    public void Info(string message) { Log(LogLevel.INFO, message); }
    public void Warn(string message) { Log(LogLevel.WARN, message); }
    public void Error(string message) { Log(LogLevel.ERROR, message); }
}

class FailingRemoteHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        throw new InvalidOperationException("remote log service unreachable");
    }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class ConsoleHandler : IHandler
{
    public void Handle(LogRecord record)
    {
        Console.WriteLine(record.GetFormatted());
    }
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"os"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type ConsoleHandler struct{}

func (h *ConsoleHandler) Handle(record *LogRecord) {
	fmt.Println(record.GetFormatted())
}

type FailingRemoteHandler struct{}

func (h *FailingRemoteHandler) Handle(record *LogRecord) {
	panic(errors.New("remote log service unreachable"))
}

type Logger struct {
	name     string
	minLevel LogLevel
	handlers []Handler
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) AddHandler(handler Handler) {
	l.handlers = append(l.handlers, handler)
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.Rank() < l.minLevel.Rank() {
		return
	}
	record := NewLogRecord(level, l.name, message)
	for _, handler := range l.handlers {
		l.safeHandle(handler, record)
	}
}

func (l *Logger) safeHandle(handler Handler, record *LogRecord) {
	defer func() {
		if err := recover(); err != nil {
			fmt.Fprintln(os.Stderr, "Handler failed:", err)
		}
	}()
	handler.Handle(record)
}

func (l *Logger) Debug(message string) { l.Log(DEBUG, message) }
func (l *Logger) Info(message string)  { l.Log(INFO, message) }
func (l *Logger) Warn(message string)  { l.Log(WARN, message) }
func (l *Logger) Error(message string) { l.Log(ERROR, message) }

func main() {
	logger := NewLogger("PaymentService", INFO)
	logger.AddHandler(&FailingRemoteHandler{})
	logger.AddHandler(&ConsoleHandler{})

	logger.Error("Payment gateway timed out")
	logger.Debug("Retrying gateway call")
	fmt.Println("Console handler still received the error")
}
```

## 10. Trade Offs of the Pluggable Handler Design

No design is free. Adding this much flexibility has a real cost that is worth naming honestly.

**✅ Pros**

- New output destinations can be added without editing Logger or existing handlers
- Each handler can have its own threshold and formatter, matching its cost and purpose
- Handlers can be unit tested in isolation from the logger that uses them
- Failure in one handler does not take down logging for the rest of the system

**❌ Cons**

- More classes and indirection than a single hardcoded console.log call
- Misconfigured handler ordering or duplicate handlers can cause duplicate log lines
- Async or buffered handlers add complexity around flushing on shutdown

## 11. Connecting Back to Strategy and Observer

If the Handler interface with swappable ConsoleHandler, FileHandler, and RemoteHandler implementations looks familiar, that is because it is Strategy applied to output.

The logger is the context. Each handler is an interchangeable strategy for the one thing that varies: where a formatted record actually goes.

There is also a strong Observer flavor here if you squint. A logger with multiple handlers is a subject broadcasting an event, in this case a log record, to every handler that has subscribed by being added.

The difference from a textbook Observer is mostly naming. addHandler behaves exactly like subscribe, and log behaves exactly like notify. The two patterns solve overlapping problems and it is common for real logging frameworks to blend them.

![Diagram mapping Logger and Handler roles onto the Strategy and Observer patterns, showing Handler as both an interchangeable strategy and a subscribed observer](../images/logging-design/1783512349170-746602149.png)

Once you can see a logging framework as Strategy for output plus Observer for broadcasting, most production logging libraries stop looking like magic and start looking like a small, sensible design you could have written yourself.

## 12. Testing a Logger Built This Way

A pluggable handler design pays off immediately when it is time to write tests, since a test can attach a handler that simply records everything in memory.

#### A capturing handler for assertions

Instead of asserting against console output or a real file, tests attach a small InMemoryHandler and inspect its captured records afterward.

#### Isolating the logger under test

Because Logger only depends on the Handler interface, no mocking framework is needed. A plain class that implements handle is enough.

**java**

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Logger testLogger = new Logger("test", LogLevel.DEBUG);
        InMemoryHandler captured = new InMemoryHandler();
        testLogger.addHandler(captured);

        testLogger.warn("disk usage above 80 percent");

        assert captured.records.size() == 1;
        assert captured.records.get(0).getLevel() == LogLevel.WARN;

        System.out.println("Captured records: " + captured.records.size());
        System.out.println("First record level: " + captured.records.get(0).getLevel());
        System.out.println("First record: " + captured.records.get(0).getFormatted());
    }
}

class InMemoryHandler implements Handler {
    final List<LogRecord> records = new ArrayList<>();

    @Override
    public void handle(LogRecord record) {
        records.add(record);
    }
}

class Logger {
    private final String name;
    private final LogLevel minLevel;
    private final List<Handler> handlers = new ArrayList<>();

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void addHandler(Handler handler) {
        handlers.add(handler);
    }

    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return;
        LogRecord record = new LogRecord(level, name, message);
        for (Handler handler : handlers) {
            handler.handle(record);
        }
    }

    public void debug(String message) { log(LogLevel.DEBUG, message); }
    public void info(String message) { log(LogLevel.INFO, message); }
    public void warn(String message) { log(LogLevel.WARN, message); }
    public void error(String message) { log(LogLevel.ERROR, message); }
}

interface Handler {
    void handle(LogRecord record);
}

class LogRecord {
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-01-15T10:30:00Z"), ZoneOffset.UTC);

    private final Instant timestamp;
    private final LogLevel level;
    private final String source;
    private final String message;

    public LogRecord(LogLevel level, String source, String message) {
        this.timestamp = Instant.now(CLOCK);
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel getLevel() {
        return level;
    }

    public String getFormatted() {
        return String.format("[%s] %s %s: %s", timestamp, level, source, message);
    }
}

enum LogLevel {
    DEBUG(10), INFO(20), WARN(30), ERROR(40);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() {
        return rank;
    }
}
```

**python**

```python
from datetime import datetime, timezone
from enum import Enum


class LogLevel(Enum):
    DEBUG = 10
    INFO = 20
    WARN = 30
    ERROR = 40

    def get_rank(self):
        return self.value


class LogRecord:
    CLOCK = datetime(2026, 1, 15, 10, 30, 0, tzinfo=timezone.utc)

    def __init__(self, level, source, message):
        self.timestamp = LogRecord.CLOCK
        self.level = level
        self.source = source
        self.message = message

    def get_level(self):
        return self.level

    def get_formatted(self):
        stamp = self.timestamp.strftime("%Y-%m-%dT%H:%M:%SZ")
        return f"[{stamp}] {self.level.name} {self.source}: {self.message}"


class Handler:
    def handle(self, record):
        raise NotImplementedError("handle() must be implemented by a concrete handler")


class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def log(self, level, message):
        if level.get_rank() < self.min_level.get_rank():
            return
        record = LogRecord(level, self.name, message)
        for handler in self.handlers:
            handler.handle(record)

    def debug(self, message): self.log(LogLevel.DEBUG, message)
    def info(self, message): self.log(LogLevel.INFO, message)
    def warn(self, message): self.log(LogLevel.WARN, message)
    def error(self, message): self.log(LogLevel.ERROR, message)


class InMemoryHandler(Handler):
    def __init__(self):
        self.records = []

    def handle(self, record):
        self.records.append(record)


def main():
    test_logger = Logger("test", LogLevel.DEBUG)
    captured = InMemoryHandler()
    test_logger.add_handler(captured)

    test_logger.warn("disk usage above 80 percent")

    assert len(captured.records) == 1
    assert captured.records[0].get_level() == LogLevel.WARN

    print(f"Captured records: {len(captured.records)}")
    print(f"First record level: {captured.records[0].get_level().name}")
    print(f"First record: {captured.records[0].get_formatted()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cassert>
#include <ctime>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

enum class LogLevel { DEBUG = 10, INFO = 20, WARN = 30, ERROR = 40 };

int getRank(LogLevel level) {
    return static_cast<int>(level);
}

string logLevelName(LogLevel level) {
    switch (level) {
        case LogLevel::DEBUG: return "DEBUG";
        case LogLevel::INFO:  return "INFO";
        case LogLevel::WARN:  return "WARN";
        case LogLevel::ERROR: return "ERROR";
    }
    return "UNKNOWN";
}

class LogRecord {
private:
    time_t timestamp;
    LogLevel level;
    string source;
    string message;

    static time_t fixedClock() {
        return 1768473000;
    }

public:
    LogRecord(LogLevel level, string source, string message)
        : timestamp(fixedClock()), level(level), source(source), message(message) {}

    LogLevel getLevel() const {
        return level;
    }

    string getFormatted() const {
        char stamp[32];
        tm parts = *gmtime(&timestamp);
        strftime(stamp, sizeof(stamp), "%Y-%m-%dT%H:%M:%SZ", &parts);
        return "[" + string(stamp) + "] " + logLevelName(level) + " " + source + ": " + message;
    }
};

class Handler {
public:
    virtual void handle(const LogRecord& record) = 0;
    virtual ~Handler() = default;
};

class Logger {
private:
    string name;
    LogLevel minLevel;
    vector<Handler*> handlers;

public:
    Logger(string name, LogLevel minLevel) : name(name), minLevel(minLevel) {}

    void addHandler(Handler* handler) {
        handlers.push_back(handler);
    }

    void log(LogLevel level, string message) {
        if (getRank(level) < getRank(minLevel)) return;
        LogRecord record(level, name, message);
        for (Handler* handler : handlers) {
            handler->handle(record);
        }
    }

    void debug(string message) { log(LogLevel::DEBUG, message); }
    void info(string message)  { log(LogLevel::INFO, message); }
    void warn(string message)  { log(LogLevel::WARN, message); }
    void error(string message) { log(LogLevel::ERROR, message); }
};

class InMemoryHandler : public Handler {
public:
    vector<LogRecord> records;

    void handle(const LogRecord& record) override {
        records.push_back(record);
    }
};

int main() {
    Logger testLogger("test", LogLevel::DEBUG);
    InMemoryHandler captured;
    testLogger.addHandler(&captured);

    testLogger.warn("disk usage above 80 percent");

    assert(captured.records.size() == 1);
    assert(captured.records[0].getLevel() == LogLevel::WARN);

    cout << "Captured records: " << captured.records.size() << endl;
    cout << "First record level: " << logLevelName(captured.records[0].getLevel()) << endl;
    cout << "First record: " << captured.records[0].getFormatted() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Logger testLogger = new Logger("test", LogLevel.DEBUG);
        InMemoryHandler captured = new InMemoryHandler();
        testLogger.AddHandler(captured);

        testLogger.Warn("disk usage above 80 percent");

        if (captured.Records.Count != 1)
        {
            throw new Exception("expected exactly one captured record");
        }
        if (captured.Records[0].Level != LogLevel.WARN)
        {
            throw new Exception("expected a WARN record");
        }

        Console.WriteLine("Captured records: " + captured.Records.Count);
        Console.WriteLine("First record level: " + captured.Records[0].Level);
        Console.WriteLine("First record: " + captured.Records[0].GetFormatted());
    }
}

class InMemoryHandler : IHandler
{
    public readonly List<LogRecord> Records = new List<LogRecord>();

    public void Handle(LogRecord record)
    {
        Records.Add(record);
    }
}

class Logger
{
    private readonly string name;
    private readonly LogLevel minLevel;
    private readonly List<IHandler> handlers = new List<IHandler>();

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public void AddHandler(IHandler handler)
    {
        handlers.Add(handler);
    }

    public void Log(LogLevel level, string message)
    {
        if ((int)level < (int)minLevel) return;
        LogRecord record = new LogRecord(level, name, message);
        foreach (IHandler handler in handlers)
        {
            handler.Handle(record);
        }
    }

    public void Debug(string message) { Log(LogLevel.DEBUG, message); }
    public void Info(string message) { Log(LogLevel.INFO, message); }
    public void Warn(string message) { Log(LogLevel.WARN, message); }
    public void Error(string message) { Log(LogLevel.ERROR, message); }
}

interface IHandler
{
    void Handle(LogRecord record);
}

class LogRecord
{
    private static readonly DateTime FixedClock = new DateTime(2026, 1, 15, 10, 30, 0, DateTimeKind.Utc);

    private readonly DateTime timestamp;
    private readonly LogLevel level;
    private readonly string source;
    private readonly string message;

    public LogRecord(LogLevel level, string source, string message)
    {
        this.timestamp = FixedClock;
        this.level = level;
        this.source = source;
        this.message = message;
    }

    public LogLevel Level
    {
        get { return level; }
    }

    public string GetFormatted()
    {
        string stamp = timestamp.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
        return string.Format("[{0}] {1} {2}: {3}", stamp, level, source, message);
    }
}

enum LogLevel
{
    DEBUG = 10,
    INFO = 20,
    WARN = 30,
    ERROR = 40
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type LogLevel int

const (
	DEBUG LogLevel = 10
	INFO  LogLevel = 20
	WARN  LogLevel = 30
	ERROR LogLevel = 40
)

func (l LogLevel) Rank() int {
	return int(l)
}

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	case ERROR:
		return "ERROR"
	}
	return "UNKNOWN"
}

var clock = func() time.Time {
	return time.Date(2026, time.January, 15, 10, 30, 0, 0, time.UTC)
}

type LogRecord struct {
	timestamp time.Time
	level     LogLevel
	source    string
	message   string
}

func NewLogRecord(level LogLevel, source, message string) *LogRecord {
	return &LogRecord{timestamp: clock(), level: level, source: source, message: message}
}

func (r *LogRecord) GetLevel() LogLevel {
	return r.level
}

func (r *LogRecord) GetFormatted() string {
	return fmt.Sprintf("[%s] %s %s: %s", r.timestamp.Format(time.RFC3339), r.level, r.source, r.message)
}

type Handler interface {
	Handle(record *LogRecord)
}

type Logger struct {
	name     string
	minLevel LogLevel
	handlers []Handler
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) AddHandler(handler Handler) {
	l.handlers = append(l.handlers, handler)
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.Rank() < l.minLevel.Rank() {
		return
	}
	record := NewLogRecord(level, l.name, message)
	for _, handler := range l.handlers {
		handler.Handle(record)
	}
}

func (l *Logger) Debug(message string) { l.Log(DEBUG, message) }
func (l *Logger) Info(message string)  { l.Log(INFO, message) }
func (l *Logger) Warn(message string)  { l.Log(WARN, message) }
func (l *Logger) Error(message string) { l.Log(ERROR, message) }

type InMemoryHandler struct {
	records []*LogRecord
}

func (h *InMemoryHandler) Handle(record *LogRecord) {
	h.records = append(h.records, record)
}

func main() {
	testLogger := NewLogger("test", DEBUG)
	captured := &InMemoryHandler{}
	testLogger.AddHandler(captured)

	testLogger.Warn("disk usage above 80 percent")

	if len(captured.records) != 1 {
		panic("expected exactly one captured record")
	}
	if captured.records[0].GetLevel() != WARN {
		panic("expected a WARN record")
	}

	fmt.Printf("Captured records: %d\n", len(captured.records))
	fmt.Println("First record level: " + captured.records[0].GetLevel().String())
	fmt.Println("First record: " + captured.records[0].GetFormatted())
}
```

- attach an in memory handler instead of mocking Logger itself
- assert on level, source, and message separately rather than on a formatted string
- reset or recreate the handler between test cases to avoid leaking state

> **Why this matters for interviews**
> 
> Being able to explain how your design makes testing easier, without any extra mocking machinery, is often what separates a good answer from a great one in an LLD interview.

A well designed logger is one of those small systems that quietly pays for itself the first time production breaks and you actually need the trail it left behind.

Start simple, a level check and one or two handlers cover most real needs, and only add complexity once a concrete requirement demands it.

Keep the interface between your logger and its handlers narrow, that narrow seam is exactly what makes swapping or adding an output painless later.
