# Logging Framework

*Low Level Design Interview Practice › Infrastructure & Design Patterns*

Difficulty: **N/A** · Asked: **Medium** · Companies: Google, Amazon, Datadog · Full Access

Source: https://algorithmxlr8.io/lld-problems/logging-framework

## Content

## 1. Problem Statement

Design the core engine behind a **logging framework** (the kind that powers Log4j or SLF4J style logging). The distinguishing challenge is **two-tier, independent level filtering**: a logger has its own overall threshold that can drop a message before anyone else even sees it, and every destination the message could go to, an appender, has its own separate threshold on top of that, letting one appender capture everything while another shows only the important parts.- **Actors:** Application code (calls the logger), LoggerFactory (creates and caches named loggers).
- **Scope:** log levels, two-tier threshold filtering, pluggable formatting and output destinations, and name-based logger caching.

The distinguishing mechanic is a real two-gate filtering pipeline: the logger's own threshold decides whether a message is even worth producing at all, and each appender's own threshold independently decides whether that specific destination cares about it, combined with a factory that always returns the identical logger instance for a given name.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Get a named logger:** repeated lookups for the same name must return the identical logger instance.
- **Log a message at a level:** DEBUG, INFO, WARN, or ERROR, filtered first by the logger's own threshold.
- **Register multiple appenders:** each with its own independent minimum level and its own output format.
- **Format log output:** support at least plain text and JSON formatting, chosen per appender.
- **Reject invalid configuration:** a blank logger name, a duplicate appender registration, or removing an appender that was never added.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/logging-framework/1784926004194-893268415.png)

- **Scalability:** a large codebase with many named loggers must not require touching existing logging logic.
- **Extensibility:** a new appender destination or a new output format should plug in without rewriting the logger.
- **Maintainability:** formatting, output, and instance lookup are isolated in their own classes.
- **Performance:** a message dropped below the logger's own threshold costs a single comparison, never touching any appender.
- **Thread safety:** concurrent logging from many threads, and concurrent lookups of the same new logger name, must both behave correctly.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should a logger's threshold be configurable at runtime, or fixed at creation time?
- Should child loggers inherit configuration from a parent logger by name hierarchy, as many real frameworks do?
- Is asynchronous, buffered writing required, or is synchronous, immediate writing acceptable?
- Should log records include structured contextual fields beyond the message string?
- Is log rotation or retention in scope, or purely the logging call path itself?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Logger thresholds are set at creation time and can be reconfigured directly on the instance, but there is no parent-child hierarchy in this design.
- Logging is synchronous, a log call blocks until every registered appender has processed the message.
- The file appender simulates file output by accumulating formatted lines in memory, representing what would otherwise be written to disk.
- A log record carries only a sequence number, logger name, level, and message, no structured contextual fields.
- Log rotation and retention policies are out of scope, noted as a follow-up.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/logging-framework/1784926005763-153470962.png)

- **Logger:** a named source of log events with its own threshold and a set of registered appenders.
- **LogAppender:** one output destination, with its own threshold and its own formatter.
- **LogFormatter:** converts a log record into an output string.
- **LogRecord:** one logged event, capturing its level, source logger, and message.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/logging-framework/1784926007359-479360309.png)

- **Logger to LogAppender** is one-to-many.
- **LogAppender to LogFormatter** is one-to-one, each appender owns its own formatting strategy.
- **Logger to LogRecord** is a production relationship: every log call that passes the logger's threshold produces one record.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/logging-framework/1784926020598-584161492.png)

---

## 9. Design Patterns Used

Three patterns keep formatting, output, and instance lookup **decoupled from the core logger**.

### 9.1 Strategy Pattern (Formatting)

**Why needed:** plain text and JSON formatting fundamentally disagree on how a log record becomes a string, and different appenders legitimately want different formats for the same underlying record.

![](../images/logging-framework/1784926008795-650319813.png)

**Why it is the best fit:** a new output format (XML, a custom structured format) is a new strategy implementation, with zero changes to Logger or any appender's filtering logic. **What it solves:** it isolates formatting rules from the shared, stable filtering and delivery algorithm.

### 9.2 Observer Pattern (Appenders)

**Why needed:** a single log event often needs to reach several independent destinations at once, each deciding for itself whether the event matters to it.

![](../images/logging-framework/1784926010445-634386002.png)

**Why it is the best fit:** Logger does not need to know what an appender does with a record, only that it should be notified. **What it solves:** it decouples the core filtering workflow from output side effects.

### 9.3 Factory Pattern (Named Instance Caching)

**Why needed:** every part of a codebase that logs under the same name should share configuration and behavior, which only works if they all share the exact same Logger instance.

![](../images/logging-framework/1784926012051-459860735.png)

**Why it is the best fit:** callers never construct a Logger directly, so the factory is the single place identity and configuration are controlled. **What it solves:** this is a common real-world variant of the Factory pattern, one that additionally caches and returns existing instances rather than always constructing a fresh one.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Logger:** attributes name, minLevel, appenders; responsibility: gate log calls against its own threshold and notify appenders.
- **LogAppender implementations:** attributes minLevel, formatter; responsibility: independently gate and write a record to one destination.
- **LogFormatter implementations:** responsibility: render one record into an output string.
- **LoggerFactory:** attributes a name-to-instance cache; responsibility: create and reuse named logger instances.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/logging-framework/1784926013833-735501578.png)

- **LogFormatter:** format(record): abstracts away exactly how a record becomes an output string.
- **LogAppender:** onLog(record): abstracts away which destinations exist and how each independently decides to act.

---

## 12. Sequence Diagrams

Three flows below cover **named logger caching**, the **two-tier filtering pipeline**, and a **rejected duplicate appender registration**.

### 12.1 Named Logger Caching

![](../images/logging-framework/1784926026493-204053934.png)

### 12.2 Two-Tier Filtering

![](../images/logging-framework/1784926029124-386986108.png)

### 12.3 Duplicate Appender Rejected

![](../images/logging-framework/1784926030814-80736788.png)

---

## 13. Important Workflows

The **two-tier filtering workflow**, alongside its rejection branch, looks like this:

![](../images/logging-framework/1784926015546-923488277.png)

- **Happy path, dropped early:** log a message below the logger's own threshold → dropped immediately, no appender is ever notified.
- **Happy path, delivered selectively:** log a message that passes the logger's threshold → every appender is notified → each writes it only if it also passes that appender's own, independent threshold.
- **Rejection path:** register the same appender instance twice on one logger → rejected, since duplicate registration would produce duplicate output lines for every future message.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **LoggerFactory.getLogger(name):** returns the cached logger for this name, creating one on first use.
- **Logger.log(level, message):** gates against the logger's own threshold, then notifies every registered appender.
- **Logger.addAppender(appender):** registers a new output destination, rejecting an already-registered instance.
- **Logger.removeAppender(appender):** unregisters a destination, rejecting one that was never added.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/logging-framework/1784926017176-508552053.png)

- **InvalidLoggerNameException:** getLogger is called with a blank or empty name.
- **DuplicateAppenderException:** the same appender instance is registered on a logger a second time.
- **AppenderNotRegisteredException:** removeAppender is called with an appender that was never added to that logger.

---

## 16. Concurrency Considerations

The **critical race** is two threads requesting the same brand-new logger name at nearly the same moment.

![](../images/logging-framework/1784926018797-829190818.png)

Synchronizing the check-then-create step in the factory's cache ensures two concurrent lookups for a brand-new name can never both construct and cache a separate Logger, which would silently break the identity guarantee the whole design depends on.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new output format (XML, a custom structured format) is a new LogFormatter implementation.
- A new destination (a network log shipper, a database sink) is a new LogAppender implementation.
- Parent-child logger hierarchies can be layered on by having a logger consult a parent's appenders when its own threshold passes.
- Asynchronous, buffered writing can be added by wrapping any LogAppender in a queue-backed decorator without changing Logger at all.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Logger gates and delivers, LogFormatter renders, LogAppender writes, each for one reason to change.
- **Open/Closed:** new formats or destinations extend via new classes, not edits to Logger.
- **Liskov Substitution:** any LogFormatter or LogAppender implementation can replace another without breaking the logger.
- **Interface Segregation:** LogAppender exposes only the single callback a destination actually needs.
- **Dependency Inversion:** Logger depends on the LogAppender interface, and each appender depends on the LogFormatter interface, never on concrete classes.

---

## 19. Edge Cases

- A message exactly at the logger's threshold level is accepted, using an inclusive comparison, not just messages strictly above it.
- An appender configured with a stricter threshold than the logger it is attached to simply never sees the messages the logger already lets through below that stricter line.
- A logger with zero registered appenders still accepts and processes log calls that pass its own threshold, it simply has nobody to notify.
- Two different logger names that happen to share a prefix are still entirely independent instances with independent thresholds and appenders.

---

## 20. Complexity Analysis

- **log:** O(1) if dropped by the logger's own threshold, otherwise O(a) where a is the number of registered appenders.
- **getLogger:** O(1) amortized, a single cache lookup and, on a cache miss, a single insertion.
- **Space:** O(loggers + appenders) held in memory.

---

## 21. Database Design

A relational schema shows how logs and appender configuration **could be persisted** for a database-backed log store:

![](../images/logging-framework/1784926032457-855347476.png)

- LOG_RECORD stores every accepted record, keyed by a monotonically increasing sequence number for stable ordering.
- APPENDER_CONFIG lets a deployment's appender wiring be reconstructed from configuration rather than hardcoded at startup.

---

## 22. Improvements & Follow-Up Questions

- Add parent-child logger hierarchies with configuration inheritance.
- Support asynchronous, buffered appenders for high-throughput logging.
- Add structured contextual fields to LogRecord beyond a single message string.
- In a distributed deployment, ship log records to a centralized aggregation service instead of, or alongside, local appenders.

---

## Complete Code Implementation

LogLevel, LogRecord, and the exceptions:

**java**

```java
public class Main {
    public static void main(String[] args) {
        LogRecord record = new LogRecord(1, "com.app.Service", LogLevel.WARN, "disk almost full");
        System.out.println("Record: [" + record.getLevel() + "] " + record.getLoggerName() + ": " + record.getMessage());

        for (LogLevel level : LogLevel.values()) {
            boolean passes = level.getRank() >= LogLevel.INFO.getRank();
            System.out.println(level + " rank " + level.getRank() + " passes INFO threshold: " + passes);
        }

        try {
            throw new InvalidLoggerNameException("Logger name must not be blank");
        } catch (InvalidLoggerNameException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            throw new DuplicateAppenderException("Appender is already registered on logger com.app.Service");
        } catch (DuplicateAppenderException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            throw new AppenderNotRegisteredException("Appender is not registered on logger com.app.Service");
        } catch (AppenderNotRegisteredException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// Severity of a single log record, ordered from least to most severe.
enum LogLevel {
    DEBUG(0), INFO(1), WARN(2), ERROR(3); // each level carries a numeric rank for comparison

    private final int rank; // numeric severity rank

    LogLevel(int rank) {
        this.rank = rank; // store the rank
    }

    public int getRank() { return rank; } // rank getter, used to compare two levels
}

// One logged event, capturing its origin, level, and message.
class LogRecord {
    private final int sequenceNumber;   // monotonically increasing order marker
    private final String loggerName;      // which logger produced this record
    private final LogLevel level;           // severity of this record
    private final String message;             // the logged text

    public LogRecord(int sequenceNumber, String loggerName, LogLevel level, String message) {
        this.sequenceNumber = sequenceNumber; // store sequence number
        this.loggerName = loggerName;           // store logger name
        this.level = level;                       // store level
        this.message = message;                     // store message
    }

    public String getLoggerName() { return loggerName; } // logger name getter
    public LogLevel getLevel() { return level; }             // level getter
    public String getMessage() { return message; }             // message getter
}

// Custom exceptions for the realistic failure modes.
class InvalidLoggerNameException extends RuntimeException {
    public InvalidLoggerNameException(String msg) { super(msg); }
}
class DuplicateAppenderException extends RuntimeException {
    public DuplicateAppenderException(String msg) { super(msg); }
}
class AppenderNotRegisteredException extends RuntimeException {
    public AppenderNotRegisteredException(String msg) { super(msg); }
}
```

**python**

```python
from enum import Enum

# Severity of a single log record, ordered from least to most severe.
class LogLevel(Enum):
    DEBUG = 0
    INFO = 1
    WARN = 2
    ERROR = 3

# One logged event, capturing its origin, level, and message.
class LogRecord:
    def __init__(self, sequence_number, logger_name, level, message):
        self.sequence_number = sequence_number  # monotonically increasing order marker
        self.logger_name = logger_name            # which logger produced this record
        self.level = level                          # severity of this record
        self.message = message                        # the logged text

# Custom exceptions for the realistic failure modes.
class InvalidLoggerNameException(Exception): pass
class DuplicateAppenderException(Exception): pass
class AppenderNotRegisteredException(Exception): pass


def main():
    record = LogRecord(1, "com.app.Service", LogLevel.WARN, "disk almost full")
    print(f"Record: [{record.level.name}] {record.logger_name}: {record.message}")

    for level in LogLevel:
        passes = "true" if level.value >= LogLevel.INFO.value else "false"
        print(f"{level.name} rank {level.value} passes INFO threshold: {passes}")

    try:
        raise InvalidLoggerNameException("Logger name must not be blank")
    except InvalidLoggerNameException as e:
        print(f"Caught expected: {e}")
    try:
        raise DuplicateAppenderException("Appender is already registered on logger com.app.Service")
    except DuplicateAppenderException as e:
        print(f"Caught expected: {e}")
    try:
        raise AppenderNotRegisteredException("Appender is not registered on logger com.app.Service")
    except AppenderNotRegisteredException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
using namespace std;

// Severity of a single log record, ordered from least to most severe.
enum class LogLevel { DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3 };

// One logged event, capturing its origin, level, and message.
class LogRecord {
public:
    int sequenceNumber;       // monotonically increasing order marker
    string loggerName;           // which logger produced this record
    LogLevel level;                 // severity of this record
    string message;                    // the logged text

    LogRecord() : sequenceNumber(0), level(LogLevel::DEBUG) {}
    LogRecord(int seq, string logger, LogLevel lvl, string msg)
        : sequenceNumber(seq), loggerName(logger), level(lvl), message(msg) {}
    // constructor stores sequence number, logger name, level, and message
};

// Custom exceptions for the realistic failure modes.
class InvalidLoggerNameException : public runtime_error {
public: InvalidLoggerNameException(const string& msg) : runtime_error(msg) {}
};
class DuplicateAppenderException : public runtime_error {
public: DuplicateAppenderException(const string& msg) : runtime_error(msg) {}
};
class AppenderNotRegisteredException : public runtime_error {
public: AppenderNotRegisteredException(const string& msg) : runtime_error(msg) {}
};

string levelName(LogLevel level) {
    if (level == LogLevel::DEBUG) return "DEBUG";
    if (level == LogLevel::INFO) return "INFO";
    if (level == LogLevel::WARN) return "WARN";
    return "ERROR";
}

int main() {
    LogRecord record(1, "com.app.Service", LogLevel::WARN, "disk almost full");
    cout << "Record: [" << levelName(record.level) << "] " << record.loggerName << ": " << record.message << endl;

    LogLevel levels[] = {LogLevel::DEBUG, LogLevel::INFO, LogLevel::WARN, LogLevel::ERROR};
    for (LogLevel level : levels) {
        bool passes = (int)level >= (int)LogLevel::INFO;
        cout << levelName(level) << " rank " << (int)level << " passes INFO threshold: " << (passes ? "true" : "false") << endl;
    }

    try {
        throw InvalidLoggerNameException("Logger name must not be blank");
    } catch (const InvalidLoggerNameException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        throw DuplicateAppenderException("Appender is already registered on logger com.app.Service");
    } catch (const DuplicateAppenderException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        throw AppenderNotRegisteredException("Appender is not registered on logger com.app.Service");
    } catch (const AppenderNotRegisteredException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;

enum LogLevel
{
    DEBUG = 0,
    INFO = 1,
    WARN = 2,
    ERROR = 3
}

static class LogLevelExtensions
{
    public static int GetRank(this LogLevel level)
    {
        return (int)level;
    }
}

class LogRecord
{
    private readonly int sequenceNumber;
    private readonly string loggerName;
    private readonly LogLevel level;
    private readonly string message;

    public LogRecord(int sequenceNumber, string loggerName, LogLevel level, string message)
    {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public string GetLoggerName() { return loggerName; }
    public LogLevel GetLevel() { return level; }
    public string GetMessage() { return message; }
}

class InvalidLoggerNameException : Exception
{
    public InvalidLoggerNameException(string msg) : base(msg) { }
}

class DuplicateAppenderException : Exception
{
    public DuplicateAppenderException(string msg) : base(msg) { }
}

class AppenderNotRegisteredException : Exception
{
    public AppenderNotRegisteredException(string msg) : base(msg) { }
}

public class Program
{
    public static void Main(string[] args)
    {
        LogRecord record = new LogRecord(1, "com.app.Service", LogLevel.WARN, "disk almost full");
        Console.WriteLine("Record: [" + record.GetLevel() + "] " + record.GetLoggerName() + ": " + record.GetMessage());

        LogLevel[] levels = { LogLevel.DEBUG, LogLevel.INFO, LogLevel.WARN, LogLevel.ERROR };
        foreach (LogLevel level in levels)
        {
            bool passes = level.GetRank() >= LogLevel.INFO.GetRank();
            Console.WriteLine(level + " rank " + level.GetRank() + " passes INFO threshold: " + (passes ? "true" : "false"));
        }

        try
        {
            throw new InvalidLoggerNameException("Logger name must not be blank");
        }
        catch (InvalidLoggerNameException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            throw new DuplicateAppenderException("Appender is already registered on logger com.app.Service");
        }
        catch (DuplicateAppenderException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            throw new AppenderNotRegisteredException("Appender is " + "not registered on logger com.app.Service");
        }
        catch (AppenderNotRegisteredException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
)

type LogLevel int

const (
	DEBUG LogLevel = iota
	INFO
	WARN
	ERROR
)

func (l LogLevel) GetRank() int { return int(l) }

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	default:
		return "ERROR"
	}
}

type LogRecord struct {
	sequenceNumber int
	loggerName     string
	level          LogLevel
	message        string
}

func NewLogRecord(sequenceNumber int, loggerName string, level LogLevel, message string) *LogRecord {
	return &LogRecord{sequenceNumber: sequenceNumber, loggerName: loggerName, level: level, message: message}
}

func (r *LogRecord) LoggerName() string { return r.loggerName }
func (r *LogRecord) Level() LogLevel    { return r.level }
func (r *LogRecord) Message() string    { return r.message }

type InvalidLoggerNameException struct{ message string }

func (e *InvalidLoggerNameException) Error() string { return e.message }

type DuplicateAppenderException struct{ message string }

func (e *DuplicateAppenderException) Error() string { return e.message }

type AppenderNotRegisteredException struct{ message string }

func (e *AppenderNotRegisteredException) Error() string { return e.message }

func main() {
	record := NewLogRecord(1, "com.app.Service", WARN, "disk almost full")
	fmt.Println("Record: [" + record.Level().String() + "] " + record.LoggerName() + ": " + record.Message())

	for _, level := range []LogLevel{DEBUG, INFO, WARN, ERROR} {
		passes := level.GetRank() >= INFO.GetRank()
		fmt.Printf("%s rank %d passes INFO threshold: %t\n", level, level.GetRank(), passes)
	}

	var errs []error
	errs = append(errs, &InvalidLoggerNameException{"Logger name must not be blank"})
	errs = append(errs, &DuplicateAppenderException{"Appender is already registered on logger com.app.Service"})
	errs = append(errs, &AppenderNotRegisteredException{"Appender is not registered on logger com.app.Service"})
	for _, err := range errs {
		fmt.Println("Caught expected: " + err.Error())
	}
}

```

LogFormatter, PlainTextLogFormatter, JsonLogFormatter, LogAppender, ConsoleLogAppender and FileLogAppender:

**java**

```java
public class Main {
    public static void main(String[] args) {
        LogRecord debug = new LogRecord(1, "com.app.Service", LogLevel.DEBUG, "cache warmed");
        LogRecord info = new LogRecord(2, "com.app.Service", LogLevel.INFO, "service started");
        LogRecord error = new LogRecord(3, "com.app.Service", LogLevel.ERROR, "something failed");

        System.out.println("Plain: " + new PlainTextLogFormatter().format(info));
        System.out.println("Json: " + new JsonLogFormatter().format(info));

        ConsoleLogAppender consoleAppender = new ConsoleLogAppender(LogLevel.WARN, new PlainTextLogFormatter());
        FileLogAppender fileAppender = new FileLogAppender(LogLevel.DEBUG, new JsonLogFormatter());
        LogRecord[] records = {debug, info, error};
        for (LogRecord record : records) {
            consoleAppender.onLog(record);
            fileAppender.onLog(record);
        }

        System.out.println("Captured file lines: " + fileAppender.getCapturedLines().size());
        for (String line : fileAppender.getCapturedLines()) {
            System.out.println(line);
        }
    }
}

// Strategy interface: how a log record becomes an output string.
interface LogFormatter {
    String format(LogRecord record); // renders the record into a single output string
}

// Renders a record as a bracketed level, logger name, and message.
class PlainTextLogFormatter implements LogFormatter {
    @Override
    public String format(LogRecord record) {
        return "[" + record.getLevel() + "] " + record.getLoggerName() + ": " + record.getMessage(); // simple readable line
    }
}

// Renders a record as a single line JSON object.
class JsonLogFormatter implements LogFormatter {
    @Override
    public String format(LogRecord record) {
        return "{\"level\":\"" + record.getLevel() + "\",\"logger\":\"" + record.getLoggerName() + "\",\"message\":\"" + record.getMessage() + "\"}"; // machine readable line
    }
}

// Observer interface: one output destination for log records.
interface LogAppender {
    void onLog(LogRecord record); // decides independently whether and how to write this record
}

// Writes matching records to the console, using its own threshold and formatter.
class ConsoleLogAppender implements LogAppender {
    private final LogLevel minLevel;      // this appender's own threshold
    private final LogFormatter formatter;   // this appender's own formatting strategy

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter) {
        this.minLevel = minLevel;     // store threshold
        this.formatter = formatter;     // store formatter
    }

    @Override
    public void onLog(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return; // below this appender's own threshold, ignore
        System.out.println(formatter.format(record)); // format and print
    }
}

// Simulates writing matching records to a file by accumulating formatted lines in memory.
class FileLogAppender implements LogAppender {
    private final LogLevel minLevel;                                     // this appender's own threshold
    private final LogFormatter formatter;                                  // this appender's own formatting strategy
    private final java.util.List<String> capturedLines = new java.util.ArrayList<>(); // simulated file contents

    public FileLogAppender(LogLevel minLevel, LogFormatter formatter) {
        this.minLevel = minLevel;     // store threshold
        this.formatter = formatter;     // store formatter
    }

    @Override
    public void onLog(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return; // below this appender's own threshold, ignore
        capturedLines.add(formatter.format(record)); // format and append to the simulated file
    }

    public java.util.List<String> getCapturedLines() { return capturedLines; } // exposes the simulated file's final contents
}

enum LogLevel {
    DEBUG(0), INFO(1), WARN(2), ERROR(3);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() { return rank; }
}

class LogRecord {
    private final int sequenceNumber;
    private final String loggerName;
    private final LogLevel level;
    private final String message;

    public LogRecord(int sequenceNumber, String loggerName, LogLevel level, String message) {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public String getLoggerName() { return loggerName; }
    public LogLevel getLevel() { return level; }
    public String getMessage() { return message; }
}

```

**python**

```python
from enum import Enum

class LogLevel(Enum):
    DEBUG = 0
    INFO = 1
    WARN = 2
    ERROR = 3

class LogRecord:
    def __init__(self, sequence_number, logger_name, level, message):
        self.sequence_number = sequence_number
        self.logger_name = logger_name
        self.level = level
        self.message = message

# Strategy interface: how a log record becomes an output string.
class LogFormatter:
    def format(self, record): raise NotImplementedError

# Renders a record as a bracketed level, logger name, and message.
class PlainTextLogFormatter(LogFormatter):
    def format(self, record):
        return f"[{record.level.name}] {record.logger_name}: {record.message}"  # simple readable line

# Renders a record as a single line JSON object.
class JsonLogFormatter(LogFormatter):
    def format(self, record):
        return f'{{"level":"{record.level.name}","logger":"{record.logger_name}","message":"{record.message}"}}'  # machine readable line

# Observer interface: one output destination for log records.
class LogAppender:
    def on_log(self, record): raise NotImplementedError

# Writes matching records to the console, using its own threshold and formatter.
class ConsoleLogAppender(LogAppender):
    def __init__(self, min_level, formatter):
        self.min_level = min_level      # this appender's own threshold
        self.formatter = formatter        # this appender's own formatting strategy

    def on_log(self, record):
        if record.level.value < self.min_level.value:
            return  # below this appender's own threshold, ignore
        print(self.formatter.format(record))  # format and print

# Simulates writing matching records to a file by accumulating formatted lines in memory.
class FileLogAppender(LogAppender):
    def __init__(self, min_level, formatter):
        self.min_level = min_level      # this appender's own threshold
        self.formatter = formatter        # this appender's own formatting strategy
        self.captured_lines = []            # simulated file contents

    def on_log(self, record):
        if record.level.value < self.min_level.value:
            return  # below this appender's own threshold, ignore
        self.captured_lines.append(self.formatter.format(record))  # format and append to the simulated file


def main():
    debug = LogRecord(1, "com.app.Service", LogLevel.DEBUG, "cache warmed")
    info = LogRecord(2, "com.app.Service", LogLevel.INFO, "service started")
    error = LogRecord(3, "com.app.Service", LogLevel.ERROR, "something failed")

    print(f"Plain: {PlainTextLogFormatter().format(info)}")
    print(f"Json: {JsonLogFormatter().format(info)}")

    console_appender = ConsoleLogAppender(LogLevel.WARN, PlainTextLogFormatter())
    file_appender = FileLogAppender(LogLevel.DEBUG, JsonLogFormatter())
    for record in [debug, info, error]:
        console_appender.on_log(record)
        file_appender.on_log(record)

    print(f"Captured file lines: {len(file_appender.captured_lines)}")
    for line in file_appender.captured_lines:
        print(line)

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <memory>
#include <iostream>
using namespace std;

enum class LogLevel { DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3 };

class LogRecord {
public:
    int sequenceNumber;
    string loggerName;
    LogLevel level;
    string message;

    LogRecord() : sequenceNumber(0), level(LogLevel::DEBUG) {}
    LogRecord(int seq, string logger, LogLevel lvl, string msg)
        : sequenceNumber(seq), loggerName(logger), level(lvl), message(msg) {}
};

// Reusable level name lookup, since C++ enum class has no built in name() like Java or Python.
string levelName(LogLevel level) {
    if (level == LogLevel::DEBUG) return "DEBUG";     // DEBUG name
    if (level == LogLevel::INFO) return "INFO";          // INFO name
    if (level == LogLevel::WARN) return "WARN";             // WARN name
    return "ERROR";                                            // ERROR name
}

// Strategy interface: how a log record becomes an output string.
class LogFormatter {
public:
    virtual string format(const LogRecord& record) = 0;
    virtual ~LogFormatter() {}
};

// Renders a record as a bracketed level, logger name, and message.
class PlainTextLogFormatter : public LogFormatter {
public:
    string format(const LogRecord& record) override {
        return "[" + levelName(record.level) + "] " + record.loggerName + ": " + record.message; // simple readable line
    }
};

// Renders a record as a single line JSON object.
class JsonLogFormatter : public LogFormatter {
public:
    string format(const LogRecord& record) override {
        return "{\"level\":\"" + levelName(record.level) + "\",\"logger\":\"" + record.loggerName + "\",\"message\":\"" + record.message + "\"}"; // machine readable line
    }
};

// Observer interface: one output destination for log records.
class LogAppender {
public:
    virtual void onLog(const LogRecord& record) = 0;
    virtual ~LogAppender() {}
};

// Writes matching records to the console, using its own threshold and formatter.
class ConsoleLogAppender : public LogAppender {
    LogLevel minLevel;                    // this appender's own threshold
    shared_ptr<LogFormatter> formatter;      // this appender's own formatting strategy

public:
    ConsoleLogAppender(LogLevel level, shared_ptr<LogFormatter> fmt) : minLevel(level), formatter(fmt) {} // store threshold and formatter

    void onLog(const LogRecord& record) override {
        if ((int)record.level < (int)minLevel) return; // below this appender's own threshold, ignore
        cout << formatter->format(record) << endl;         // format and print
    }
};

// Simulates writing matching records to a file by accumulating formatted lines in memory.
class FileLogAppender : public LogAppender {
    LogLevel minLevel;                    // this appender's own threshold
    shared_ptr<LogFormatter> formatter;      // this appender's own formatting strategy
    vector<string> capturedLines;               // simulated file contents

public:
    FileLogAppender(LogLevel level, shared_ptr<LogFormatter> fmt) : minLevel(level), formatter(fmt) {} // store threshold and formatter

    void onLog(const LogRecord& record) override {
        if ((int)record.level < (int)minLevel) return;      // below this appender's own threshold, ignore
        capturedLines.push_back(formatter->format(record));    // format and append to the simulated file
    }

    vector<string> getCapturedLines() { return capturedLines; } // exposes the simulated file's final contents
};

int main() {
    LogRecord debug(1, "com.app.Service", LogLevel::DEBUG, "cache warmed");
    LogRecord info(2, "com.app.Service", LogLevel::INFO, "service started");
    LogRecord error(3, "com.app.Service", LogLevel::ERROR, "something failed");

    cout << "Plain: " << PlainTextLogFormatter().format(info) << endl;
    cout << "Json: " << JsonLogFormatter().format(info) << endl;

    ConsoleLogAppender consoleAppender(LogLevel::WARN, make_shared<PlainTextLogFormatter>());
    FileLogAppender fileAppender(LogLevel::DEBUG, make_shared<JsonLogFormatter>());
    vector<LogRecord> records = {debug, info, error};
    for (const LogRecord& record : records) {
        consoleAppender.onLog(record);
        fileAppender.onLog(record);
    }

    cout << "Captured file lines: " << fileAppender.getCapturedLines().size() << endl;
    for (auto& line : fileAppender.getCapturedLines()) {
        cout << line << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum LogLevel
{
    DEBUG = 0,
    INFO = 1,
    WARN = 2,
    ERROR = 3
}

static class LogLevelExtensions
{
    public static int GetRank(this LogLevel level)
    {
        return (int)level;
    }
}

class LogRecord
{
    private readonly int sequenceNumber;
    private readonly string loggerName;
    private readonly LogLevel level;
    private readonly string message;

    public LogRecord(int sequenceNumber, string loggerName, LogLevel level, string message)
    {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public string GetLoggerName() { return loggerName; }
    public LogLevel GetLevel() { return level; }
    public string GetMessage() { return message; }
}

class InvalidLoggerNameException : Exception
{
    public InvalidLoggerNameException(string msg) : base(msg) { }
}

class DuplicateAppenderException : Exception
{
    public DuplicateAppenderException(string msg) : base(msg) { }
}

class AppenderNotRegisteredException : Exception
{
    public AppenderNotRegisteredException(string msg) : base(msg) { }
}

interface LogFormatter
{
    string Format(LogRecord record);
}

class PlainTextLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "[" + record.GetLevel() + "] " + record.GetLoggerName() + ": " + record.GetMessage();
    }
}

class JsonLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "{\"level\":\"" + record.GetLevel() + "\",\"logger\":\"" + record.GetLoggerName() + "\",\"message\":\"" + record.GetMessage() + "\"}";
    }
}

interface LogAppender
{
    void OnLog(LogRecord record);
}

class ConsoleLogAppender : LogAppender
{
    private readonly LogLevel minLevel;
    private readonly LogFormatter formatter;

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter)
    {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    public void OnLog(LogRecord record)
    {
        if (record.GetLevel().GetRank() < minLevel.GetRank()) return;
        Console.WriteLine(formatter.Format(record));
    }
}

class FileLogAppender : LogAppender
{
    private readonly LogLevel minLevel;
    private readonly LogFormatter formatter;
    private readonly List<string> capturedLines = new List<string>();

    public FileLogAppender(LogLevel minLevel, LogFormatter formatter)
    {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    public void OnLog(LogRecord record)
    {
        if (record.GetLevel().GetRank() < minLevel.GetRank()) return;
        capturedLines.Add(formatter.Format(record));
    }

    public List<string> GetCapturedLines() { return capturedLines; }
}

public class Program
{
    public static void Main(string[] args)
    {
        LogRecord debug = new LogRecord(1, "com.app.Service", LogLevel.DEBUG, "cache warmed");
        LogRecord info = new LogRecord(2, "com.app.Service", LogLevel.INFO, "service started");
        LogRecord error = new LogRecord(3, "com.app.Service", LogLevel.ERROR, "something failed");

        Console.WriteLine("Plain: " + new PlainTextLogFormatter().Format(info));
        Console.WriteLine("Json: " + new JsonLogFormatter().Format(info));

        ConsoleLogAppender consoleAppender = new ConsoleLogAppender(LogLevel.WARN, new PlainTextLogFormatter());
        FileLogAppender fileAppender = new FileLogAppender(LogLevel.DEBUG, new JsonLogFormatter());
        LogRecord[] records = { debug, info, error };
        foreach (LogRecord record in records)
        {
            consoleAppender.OnLog(record);
            fileAppender.OnLog(record);
        }

        Console.WriteLine("Captured file lines: " + fileAppender.GetCapturedLines().Count);
        foreach (string line in fileAppender.GetCapturedLines())
        {
            Console.WriteLine(line);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
)

type LogLevel int

const (
	DEBUG LogLevel = iota
	INFO
	WARN
	ERROR
)

func (l LogLevel) GetRank() int { return int(l) }

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	default:
		return "ERROR"
	}
}

type LogRecord struct {
	sequenceNumber int
	loggerName     string
	level          LogLevel
	message        string
}

func NewLogRecord(sequenceNumber int, loggerName string, level LogLevel, message string) *LogRecord {
	return &LogRecord{sequenceNumber: sequenceNumber, loggerName: loggerName, level: level, message: message}
}

func (r *LogRecord) LoggerName() string { return r.loggerName }
func (r *LogRecord) Level() LogLevel    { return r.level }
func (r *LogRecord) Message() string    { return r.message }

type InvalidLoggerNameException struct{ message string }

func (e *InvalidLoggerNameException) Error() string { return e.message }

type DuplicateAppenderException struct{ message string }

func (e *DuplicateAppenderException) Error() string { return e.message }

type AppenderNotRegisteredException struct{ message string }

func (e *AppenderNotRegisteredException) Error() string { return e.message }

type LogFormatter interface {
	Format(record *LogRecord) string
}

type PlainTextLogFormatter struct{}

func (f *PlainTextLogFormatter) Format(record *LogRecord) string {
	return "[" + record.Level().String() + "] " + record.LoggerName() + ": " + record.Message()
}

type JsonLogFormatter struct{}

func (f *JsonLogFormatter) Format(record *LogRecord) string {
	return `{"level":"` + record.Level().String() + `","logger":"` + record.LoggerName() + `","message":"` + record.Message() + `"}`
}

type LogAppender interface {
	OnLog(record *LogRecord)
}

type ConsoleLogAppender struct {
	minLevel  LogLevel
	formatter LogFormatter
}

func NewConsoleLogAppender(minLevel LogLevel, formatter LogFormatter) *ConsoleLogAppender {
	return &ConsoleLogAppender{minLevel: minLevel, formatter: formatter}
}

func (a *ConsoleLogAppender) OnLog(record *LogRecord) {
	if record.Level().GetRank() < a.minLevel.GetRank() {
		return
	}
	fmt.Println(a.formatter.Format(record))
}

type FileLogAppender struct {
	minLevel      LogLevel
	formatter     LogFormatter
	capturedLines []string
}

func NewFileLogAppender(minLevel LogLevel, formatter LogFormatter) *FileLogAppender {
	return &FileLogAppender{minLevel: minLevel, formatter: formatter}
}

func (a *FileLogAppender) OnLog(record *LogRecord) {
	if record.Level().GetRank() < a.minLevel.GetRank() {
		return
	}
	a.capturedLines = append(a.capturedLines, a.formatter.Format(record))
}

func (a *FileLogAppender) GetCapturedLines() []string { return a.capturedLines }

func main() {
	debug := NewLogRecord(1, "com.app.Service", DEBUG, "cache warmed")
	info := NewLogRecord(2, "com.app.Service", INFO, "service started")
	errorRecord := NewLogRecord(3, "com.app.Service", ERROR, "something failed")

	fmt.Println("Plain: " + (&PlainTextLogFormatter{}).Format(info))
	fmt.Println("Json: " + (&JsonLogFormatter{}).Format(info))

	consoleAppender := NewConsoleLogAppender(WARN, &PlainTextLogFormatter{})
	fileAppender := NewFileLogAppender(DEBUG, &JsonLogFormatter{})
	for _, record := range []*LogRecord{debug, info, errorRecord} {
		consoleAppender.OnLog(record)
		fileAppender.OnLog(record)
	}

	fmt.Printf("Captured file lines: %d\n", len(fileAppender.GetCapturedLines()))
	for _, line := range fileAppender.GetCapturedLines() {
		fmt.Println(line)
	}
}

```

Logger and LoggerFactory, including the two-tier filtering and name-based caching logic:

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoggerFactory factory = new LoggerFactory();

        Logger first = factory.getLogger("com.app.Payments");
        Logger second = factory.getLogger("com.app.Payments");
        Logger other = factory.getLogger("com.app.PaymentsAudit");
        System.out.println("Same name, same instance: " + (first == second));
        System.out.println("Shared prefix, same instance: " + (first == other));

        LogAppender consoleAppender = new ConsoleLogAppender(LogLevel.DEBUG, new PlainTextLogFormatter());
        first.addAppender(consoleAppender);

        first.log(LogLevel.DEBUG, "dropped by the logger threshold");
        first.log(LogLevel.INFO, "payment accepted");
        first.log(LogLevel.ERROR, "payment gateway timeout");

        try {
            first.addAppender(consoleAppender);
        } catch (DuplicateAppenderException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        first.removeAppender(consoleAppender);
        first.log(LogLevel.ERROR, "no appender left to print this");
        System.out.println("Appender removed from " + first.getName());

        try {
            first.removeAppender(consoleAppender);
        } catch (AppenderNotRegisteredException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            factory.getLogger("   ");
        } catch (InvalidLoggerNameException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// A named source of log events, gating calls against its own threshold before notifying appenders.
class Logger {
    private final String name;                                              // this logger's name
    private LogLevel minLevel;                                                 // this logger's own threshold
    private final java.util.List<LogAppender> appenders = new java.util.ArrayList<>(); // registered destinations
    private int sequenceCounter = 0;                                                // running sequence number

    public Logger(String name, LogLevel minLevel) {
        this.name = name;         // store name
        this.minLevel = minLevel;   // store threshold
    }

    public String getName() { return name; } // name getter

    // Registers a new appender, rejecting an already-registered instance.
    public void addAppender(LogAppender appender) {
        if (appenders.contains(appender)) { // this exact instance is already registered
            throw new DuplicateAppenderException("Appender is already registered on logger " + name);
        }
        appenders.add(appender); // register it
    }

    // Unregisters an appender, rejecting one that was never added.
    public void removeAppender(LogAppender appender) {
        if (!appenders.remove(appender)) { // remove returns false if it was never present
            throw new AppenderNotRegisteredException("Appender is not registered on logger " + name);
        }
    }

    // Gates the call against this logger's own threshold, then notifies every appender.
    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return; // below this logger's own threshold, drop entirely
        sequenceCounter++;                                    // bump the sequence counter
        LogRecord record = new LogRecord(sequenceCounter, name, level, message); // build the record
        for (LogAppender appender : appenders) appender.onLog(record);             // notify every registered appender
    }
}

// Creates and caches Logger instances by name, guaranteeing the same name always returns the same instance.
class LoggerFactory {
    private final java.util.Map<String, Logger> cache = new java.util.HashMap<>(); // name -> Logger

    // Returns the cached logger for this name, creating and caching one on first use.
    public synchronized Logger getLogger(String name) {
        if (name == null || name.trim().isEmpty()) { // blank names are not allowed
            throw new InvalidLoggerNameException("Logger name must not be blank");
        }
        if (cache.containsKey(name)) return cache.get(name); // already cached, return the same instance
        Logger logger = new Logger(name, LogLevel.INFO);        // default threshold is INFO
        cache.put(name, logger);                                  // cache it for future lookups
        return logger; // hand back the newly created logger
    }
}

enum LogLevel {
    DEBUG(0), INFO(1), WARN(2), ERROR(3);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() { return rank; }
}

class LogRecord {
    private final int sequenceNumber;
    private final String loggerName;
    private final LogLevel level;
    private final String message;

    public LogRecord(int sequenceNumber, String loggerName, LogLevel level, String message) {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public String getLoggerName() { return loggerName; }
    public LogLevel getLevel() { return level; }
    public String getMessage() { return message; }
}

class InvalidLoggerNameException extends RuntimeException {
    public InvalidLoggerNameException(String msg) { super(msg); }
}
class DuplicateAppenderException extends RuntimeException {
    public DuplicateAppenderException(String msg) { super(msg); }
}
class AppenderNotRegisteredException extends RuntimeException {
    public AppenderNotRegisteredException(String msg) { super(msg); }
}

interface LogFormatter {
    String format(LogRecord record);
}

class PlainTextLogFormatter implements LogFormatter {
    @Override
    public String format(LogRecord record) {
        return "[" + record.getLevel() + "] " + record.getLoggerName() + ": " + record.getMessage();
    }
}

interface LogAppender {
    void onLog(LogRecord record);
}

class ConsoleLogAppender implements LogAppender {
    private final LogLevel minLevel;
    private final LogFormatter formatter;

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter) {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    @Override
    public void onLog(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return;
        System.out.println(formatter.format(record));
    }
}

```

**python**

```python
import threading
from enum import Enum

class LogLevel(Enum):
    DEBUG = 0
    INFO = 1
    WARN = 2
    ERROR = 3

class LogRecord:
    def __init__(self, sequence_number, logger_name, level, message):
        self.sequence_number = sequence_number
        self.logger_name = logger_name
        self.level = level
        self.message = message

class InvalidLoggerNameException(Exception): pass
class DuplicateAppenderException(Exception): pass
class AppenderNotRegisteredException(Exception): pass

class LogFormatter:
    def format(self, record): raise NotImplementedError

class PlainTextLogFormatter(LogFormatter):
    def format(self, record):
        return f"[{record.level.name}] {record.logger_name}: {record.message}"

class LogAppender:
    def on_log(self, record): raise NotImplementedError

class ConsoleLogAppender(LogAppender):
    def __init__(self, min_level, formatter):
        self.min_level = min_level
        self.formatter = formatter

    def on_log(self, record):
        if record.level.value < self.min_level.value:
            return
        print(self.formatter.format(record))

# A named source of log events, gating calls against its own threshold before notifying appenders.
class Logger:
    def __init__(self, name, min_level):
        self.name = name              # this logger's name
        self.min_level = min_level      # this logger's own threshold
        self.appenders = []                # registered destinations
        self.sequence_counter = 0             # running sequence number

    def add_appender(self, appender):
        if appender in self.appenders:  # this exact instance is already registered
            raise DuplicateAppenderException(f"Appender is already registered on logger {self.name}")
        self.appenders.append(appender)  # register it

    def remove_appender(self, appender):
        if appender not in self.appenders:  # it was never present
            raise AppenderNotRegisteredException(f"Appender is not registered on logger {self.name}")
        self.appenders.remove(appender)  # unregister it

    def log(self, level, message):
        if level.value < self.min_level.value:
            return  # below this logger's own threshold, drop entirely
        self.sequence_counter += 1  # bump the sequence counter
        record = LogRecord(self.sequence_counter, self.name, level, message)  # build the record
        for appender in self.appenders:
            appender.on_log(record)  # notify every registered appender

# Creates and caches Logger instances by name, guaranteeing the same name always returns the same instance.
class LoggerFactory:
    def __init__(self):
        self.cache = {}  # name -> Logger
        self.lock = threading.Lock()

    def get_logger(self, name):
        with self.lock:
            if name is None or name.strip() == "":  # blank names are not allowed
                raise InvalidLoggerNameException("Logger name must not be blank")
            if name in self.cache:
                return self.cache[name]  # already cached, return the same instance
            logger = Logger(name, LogLevel.INFO)  # default threshold is INFO
            self.cache[name] = logger  # cache it for future lookups
            return logger  # hand back the newly created logger


def main():
    factory = LoggerFactory()

    first = factory.get_logger("com.app.Payments")
    second = factory.get_logger("com.app.Payments")
    other = factory.get_logger("com.app.PaymentsAudit")
    print(f"Same name, same instance: {'true' if first is second else 'false'}")
    print(f"Shared prefix, same instance: {'true' if first is other else 'false'}")

    console_appender = ConsoleLogAppender(LogLevel.DEBUG, PlainTextLogFormatter())
    first.add_appender(console_appender)

    first.log(LogLevel.DEBUG, "dropped by the logger threshold")
    first.log(LogLevel.INFO, "payment accepted")
    first.log(LogLevel.ERROR, "payment gateway timeout")

    try:
        first.add_appender(console_appender)
    except DuplicateAppenderException as e:
        print(f"Caught expected: {e}")

    first.remove_appender(console_appender)
    first.log(LogLevel.ERROR, "no appender left to print this")
    print(f"Appender removed from {first.name}")

    try:
        first.remove_appender(console_appender)
    except AppenderNotRegisteredException as e:
        print(f"Caught expected: {e}")

    try:
        factory.get_logger("   ")
    except InvalidLoggerNameException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
#include <mutex>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
using namespace std;

enum class LogLevel { DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3 };

class LogRecord {
public:
    int sequenceNumber;
    string loggerName;
    LogLevel level;
    string message;

    LogRecord() : sequenceNumber(0), level(LogLevel::DEBUG) {}
    LogRecord(int seq, string logger, LogLevel lvl, string msg)
        : sequenceNumber(seq), loggerName(logger), level(lvl), message(msg) {}
};

class InvalidLoggerNameException : public runtime_error {
public: InvalidLoggerNameException(const string& msg) : runtime_error(msg) {}
};
class DuplicateAppenderException : public runtime_error {
public: DuplicateAppenderException(const string& msg) : runtime_error(msg) {}
};
class AppenderNotRegisteredException : public runtime_error {
public: AppenderNotRegisteredException(const string& msg) : runtime_error(msg) {}
};

string levelName(LogLevel level) {
    if (level == LogLevel::DEBUG) return "DEBUG";
    if (level == LogLevel::INFO) return "INFO";
    if (level == LogLevel::WARN) return "WARN";
    return "ERROR";
}

class LogFormatter {
public:
    virtual string format(const LogRecord& record) = 0;
    virtual ~LogFormatter() {}
};

class PlainTextLogFormatter : public LogFormatter {
public:
    string format(const LogRecord& record) override {
        return "[" + levelName(record.level) + "] " + record.loggerName + ": " + record.message;
    }
};

class LogAppender {
public:
    virtual void onLog(const LogRecord& record) = 0;
    virtual ~LogAppender() {}
};

class ConsoleLogAppender : public LogAppender {
    LogLevel minLevel;
    shared_ptr<LogFormatter> formatter;

public:
    ConsoleLogAppender(LogLevel level, shared_ptr<LogFormatter> fmt) : minLevel(level), formatter(fmt) {}

    void onLog(const LogRecord& record) override {
        if ((int)record.level < (int)minLevel) return;
        cout << formatter->format(record) << endl;
    }
};

// A named source of log events, gating calls against its own threshold before notifying appenders.
class Logger {
    string name;                               // this logger's name
    LogLevel minLevel;                            // this logger's own threshold
    vector<shared_ptr<LogAppender>> appenders;       // registered destinations
    int sequenceCounter = 0;                            // running sequence number

public:
    Logger() : minLevel(LogLevel::INFO) {}
    Logger(string n, LogLevel level) : name(n), minLevel(level) {} // constructor stores name and threshold

    string getName() { return name; } // name getter

    void addAppender(shared_ptr<LogAppender> appender) {
        for (auto& existing : appenders) {                                     // scan every already-registered appender
            if (existing == appender) throw DuplicateAppenderException("Appender is already registered on logger " + name); // same instance found
        }
        appenders.push_back(appender); // register it
    }

    void removeAppender(shared_ptr<LogAppender> appender) {
        auto it = find(appenders.begin(), appenders.end(), appender); // look for this exact instance
        if (it == appenders.end()) throw AppenderNotRegisteredException("Appender is not registered on logger " + name); // it was never present
        appenders.erase(it); // unregister it
    }

    void log(LogLevel level, string message) {
        if ((int)level < (int)minLevel) return;                     // below this logger's own threshold, drop entirely
        sequenceCounter++;                                              // bump the sequence counter
        LogRecord record(sequenceCounter, name, level, message);          // build the record
        for (auto& appender : appenders) appender->onLog(record);            // notify every registered appender
    }
};

// Creates and caches Logger instances by name, guaranteeing the same name always returns the same instance.
class LoggerFactory {
    map<string, shared_ptr<Logger>> cache; // name -> Logger
    mutex cacheMutex;

public:
    shared_ptr<Logger> getLogger(string name) {
        lock_guard<mutex> guard(cacheMutex);
        if (name.find_first_not_of(" \t\r\n") == string::npos) throw InvalidLoggerNameException("Logger name must not be blank"); // blank names are not allowed
        if (cache.find(name) != cache.end()) return cache.at(name);   // already cached, return the same instance
        auto logger = make_shared<Logger>(name, LogLevel::INFO);         // default threshold is INFO
        cache[name] = logger;                                               // cache it for future lookups
        return logger; // hand back the newly created logger
    }
};

int main() {
    LoggerFactory factory;

    shared_ptr<Logger> first = factory.getLogger("com.app.Payments");
    shared_ptr<Logger> second = factory.getLogger("com.app.Payments");
    shared_ptr<Logger> other = factory.getLogger("com.app.PaymentsAudit");
    cout << "Same name, same instance: " << (first == second ? "true" : "false") << endl;
    cout << "Shared prefix, same instance: " << (first == other ? "true" : "false") << endl;

    shared_ptr<LogAppender> consoleAppender = make_shared<ConsoleLogAppender>(LogLevel::DEBUG, make_shared<PlainTextLogFormatter>());
    first->addAppender(consoleAppender);

    first->log(LogLevel::DEBUG, "dropped by the logger threshold");
    first->log(LogLevel::INFO, "payment accepted");
    first->log(LogLevel::ERROR, "payment gateway timeout");

    try {
        first->addAppender(consoleAppender);
    } catch (const DuplicateAppenderException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    first->removeAppender(consoleAppender);
    first->log(LogLevel::ERROR, "no appender left to print this");
    cout << "Appender removed from " << first->getName() << endl;

    try {
        first->removeAppender(consoleAppender);
    } catch (const AppenderNotRegisteredException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        factory.getLogger("   ");
    } catch (const InvalidLoggerNameException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum LogLevel
{
    DEBUG = 0,
    INFO = 1,
    WARN = 2,
    ERROR = 3
}

static class LogLevelExtensions
{
    public static int GetRank(this LogLevel level)
    {
        return (int)level;
    }
}

class LogRecord
{
    private readonly int sequenceNumber;
    private readonly string loggerName;
    private readonly LogLevel level;
    private readonly string message;

    public LogRecord(int sequenceNumber, string loggerName, LogLevel level, string message)
    {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public string GetLoggerName() { return loggerName; }
    public LogLevel GetLevel() { return level; }
    public string GetMessage() { return message; }
}

class InvalidLoggerNameException : Exception
{
    public InvalidLoggerNameException(string msg) : base(msg) { }
}

class DuplicateAppenderException : Exception
{
    public DuplicateAppenderException(string msg) : base(msg) { }
}

class AppenderNotRegisteredException : Exception
{
    public AppenderNotRegisteredException(string msg) : base(msg) { }
}

interface LogFormatter
{
    string Format(LogRecord record);
}

class PlainTextLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "[" + record.GetLevel() + "] " + record.GetLoggerName() + ": " + record.GetMessage();
    }
}

class JsonLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "{\"level\":\"" + record.GetLevel() + "\",\"logger\":\"" + record.GetLoggerName() + "\",\"message\":\"" + record.GetMessage() + "\"}";
    }
}

interface LogAppender
{
    void OnLog(LogRecord record);
}

class ConsoleLogAppender : LogAppender
{
    private readonly LogLevel minLevel;
    private readonly LogFormatter formatter;

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter)
    {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    public void OnLog(LogRecord record)
    {
        if (record.GetLevel().GetRank() < minLevel.GetRank()) return;
        Console.WriteLine(formatter.Format(record));
    }
}

class Logger
{
    private readonly string name;
    private LogLevel minLevel;
    private readonly List<LogAppender> appenders = new List<LogAppender>();
    private int sequenceCounter = 0;

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public string GetName() { return name; }

    public void AddAppender(LogAppender appender)
    {
        if (appenders.Contains(appender))
        {
            throw new DuplicateAppenderException("Appender is already registered on logger " + name);
        }
        appenders.Add(appender);
    }

    public void RemoveAppender(LogAppender appender)
    {
        if (!appenders.Remove(appender))
        {
            throw new AppenderNotRegisteredException("Appender is " + "not registered on logger " + name);
        }
    }

    public void Log(LogLevel level, string message)
    {
        if (level.GetRank() < minLevel.GetRank()) return;
        sequenceCounter++;
        LogRecord record = new LogRecord(sequenceCounter, name, level, message);
        foreach (LogAppender appender in appenders) appender.OnLog(record);
    }
}

class LoggerFactory
{
    private readonly Dictionary<string, Logger> cache = new Dictionary<string, Logger>();
    private readonly object cacheLock = new object();

    public Logger GetLogger(string name)
    {
        lock (cacheLock)
        {
            if (string.IsNullOrWhiteSpace(name))
            {
                throw new InvalidLoggerNameException("Logger name must not be blank");
            }
            Logger existing;
            if (cache.TryGetValue(name, out existing)) return existing;
            Logger logger = new Logger(name, LogLevel.INFO);
            cache[name] = logger;
            return logger;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        LoggerFactory factory = new LoggerFactory();

        Logger first = factory.GetLogger("com.app.Payments");
        Logger second = factory.GetLogger("com.app.Payments");
        Logger other = factory.GetLogger("com.app.PaymentsAudit");
        Console.WriteLine("Same name, same instance: " + (first == second ? "true" : "false"));
        Console.WriteLine("Shared prefix, same instance: " + (first == other ? "true" : "false"));

        LogAppender consoleAppender = new ConsoleLogAppender(LogLevel.DEBUG, new PlainTextLogFormatter());
        first.AddAppender(consoleAppender);

        first.Log(LogLevel.DEBUG, "dropped by the logger threshold");
        first.Log(LogLevel.INFO, "payment accepted");
        first.Log(LogLevel.ERROR, "payment gateway timeout");

        try
        {
            first.AddAppender(consoleAppender);
        }
        catch (DuplicateAppenderException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        first.RemoveAppender(consoleAppender);
        first.Log(LogLevel.ERROR, "no appender left to print this");
        Console.WriteLine("Appender removed from " + first.GetName());

        try
        {
            first.RemoveAppender(consoleAppender);
        }
        catch (AppenderNotRegisteredException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            factory.GetLogger("   ");
        }
        catch (InvalidLoggerNameException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
)

type LogLevel int

const (
	DEBUG LogLevel = iota
	INFO
	WARN
	ERROR
)

func (l LogLevel) GetRank() int { return int(l) }

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	default:
		return "ERROR"
	}
}

type LogRecord struct {
	sequenceNumber int
	loggerName     string
	level          LogLevel
	message        string
}

func NewLogRecord(sequenceNumber int, loggerName string, level LogLevel, message string) *LogRecord {
	return &LogRecord{sequenceNumber: sequenceNumber, loggerName: loggerName, level: level, message: message}
}

func (r *LogRecord) LoggerName() string { return r.loggerName }
func (r *LogRecord) Level() LogLevel    { return r.level }
func (r *LogRecord) Message() string    { return r.message }

type InvalidLoggerNameException struct{ message string }

func (e *InvalidLoggerNameException) Error() string { return e.message }

type DuplicateAppenderException struct{ message string }

func (e *DuplicateAppenderException) Error() string { return e.message }

type AppenderNotRegisteredException struct{ message string }

func (e *AppenderNotRegisteredException) Error() string { return e.message }

type LogFormatter interface {
	Format(record *LogRecord) string
}

type PlainTextLogFormatter struct{}

func (f *PlainTextLogFormatter) Format(record *LogRecord) string {
	return "[" + record.Level().String() + "] " + record.LoggerName() + ": " + record.Message()
}

type JsonLogFormatter struct{}

func (f *JsonLogFormatter) Format(record *LogRecord) string {
	return `{"level":"` + record.Level().String() + `","logger":"` + record.LoggerName() + `","message":"` + record.Message() + `"}`
}

type LogAppender interface {
	OnLog(record *LogRecord)
}

type ConsoleLogAppender struct {
	minLevel  LogLevel
	formatter LogFormatter
}

func NewConsoleLogAppender(minLevel LogLevel, formatter LogFormatter) *ConsoleLogAppender {
	return &ConsoleLogAppender{minLevel: minLevel, formatter: formatter}
}

func (a *ConsoleLogAppender) OnLog(record *LogRecord) {
	if record.Level().GetRank() < a.minLevel.GetRank() {
		return
	}
	fmt.Println(a.formatter.Format(record))
}

type Logger struct {
	name            string
	minLevel        LogLevel
	appenders       []LogAppender
	sequenceCounter int
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) GetName() string { return l.name }

func (l *Logger) AddAppender(appender LogAppender) error {
	for _, existing := range l.appenders {
		if existing == appender {
			return &DuplicateAppenderException{"Appender is already registered on logger " + l.name}
		}
	}
	l.appenders = append(l.appenders, appender)
	return nil
}

func (l *Logger) RemoveAppender(appender LogAppender) error {
	for i, existing := range l.appenders {
		if existing == appender {
			l.appenders = append(l.appenders[:i], l.appenders[i+1:]...)
			return nil
		}
	}
	return &AppenderNotRegisteredException{"Appender is not registered on logger " + l.name}
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.GetRank() < l.minLevel.GetRank() {
		return
	}
	l.sequenceCounter++
	record := NewLogRecord(l.sequenceCounter, l.name, level, message)
	for _, appender := range l.appenders {
		appender.OnLog(record)
	}
}

type LoggerFactory struct {
	mu    sync.Mutex
	cache map[string]*Logger
}

func NewLoggerFactory() *LoggerFactory {
	return &LoggerFactory{cache: make(map[string]*Logger)}
}

func (f *LoggerFactory) GetLogger(name string) (*Logger, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if strings.TrimSpace(name) == "" {
		return nil, &InvalidLoggerNameException{"Logger name must not be blank"}
	}
	if logger, ok := f.cache[name]; ok {
		return logger, nil
	}
	logger := NewLogger(name, INFO)
	f.cache[name] = logger
	return logger, nil
}

func main() {
	factory := NewLoggerFactory()

	first, _ := factory.GetLogger("com.app.Payments")
	second, _ := factory.GetLogger("com.app.Payments")
	other, _ := factory.GetLogger("com.app.PaymentsAudit")
	fmt.Printf("Same name, same instance: %t\n", first == second)
	fmt.Printf("Shared prefix, same instance: %t\n", first == other)

	var consoleAppender LogAppender = NewConsoleLogAppender(DEBUG, &PlainTextLogFormatter{})
	first.AddAppender(consoleAppender)

	first.Log(DEBUG, "dropped by the logger threshold")
	first.Log(INFO, "payment accepted")
	first.Log(ERROR, "payment gateway timeout")

	if err := first.AddAppender(consoleAppender); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	first.RemoveAppender(consoleAppender)
	first.Log(ERROR, "no appender left to print this")
	fmt.Println("Appender removed from " + first.GetName())

	if err := first.RemoveAppender(consoleAppender); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	if _, err := factory.GetLogger("   "); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating name-based logger caching, the two-tier filtering pipeline, a duplicate appender rejection, and an unregistered appender removal rejection:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LoggerFactory factory = new LoggerFactory();

        Logger logger1 = factory.getLogger("com.app.Service");
        Logger logger2 = factory.getLogger("com.app.Service");
        System.out.println("Same instance: " + (logger1 == logger2));

        ConsoleLogAppender consoleAppender = new ConsoleLogAppender(LogLevel.WARN, new PlainTextLogFormatter());
        FileLogAppender fileAppender = new FileLogAppender(LogLevel.DEBUG, new JsonLogFormatter());
        logger1.addAppender(consoleAppender);
        logger1.addAppender(fileAppender);

        logger1.log(LogLevel.DEBUG, "starting up");
        logger1.log(LogLevel.INFO, "service started");
        logger1.log(LogLevel.ERROR, "something failed");

        try {
            logger1.addAppender(consoleAppender);
        } catch (DuplicateAppenderException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        LogAppender neverAdded = new ConsoleLogAppender(LogLevel.ERROR, new PlainTextLogFormatter());
        try {
            logger1.removeAppender(neverAdded);
        } catch (AppenderNotRegisteredException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            factory.getLogger("");
        } catch (InvalidLoggerNameException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Captured file lines: " + fileAppender.getCapturedLines().size());
        for (String line : fileAppender.getCapturedLines()) {
            System.out.println(line);
        }
    }
}

enum LogLevel {
    DEBUG(0), INFO(1), WARN(2), ERROR(3);

    private final int rank;

    LogLevel(int rank) {
        this.rank = rank;
    }

    public int getRank() { return rank; }
}

class LogRecord {
    private final int sequenceNumber;
    private final String loggerName;
    private final LogLevel level;
    private final String message;

    public LogRecord(int sequenceNumber, String loggerName, LogLevel level, String message) {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public String getLoggerName() { return loggerName; }
    public LogLevel getLevel() { return level; }
    public String getMessage() { return message; }
}

class InvalidLoggerNameException extends RuntimeException {
    public InvalidLoggerNameException(String msg) { super(msg); }
}
class DuplicateAppenderException extends RuntimeException {
    public DuplicateAppenderException(String msg) { super(msg); }
}
class AppenderNotRegisteredException extends RuntimeException {
    public AppenderNotRegisteredException(String msg) { super(msg); }
}

interface LogFormatter {
    String format(LogRecord record);
}

class PlainTextLogFormatter implements LogFormatter {
    @Override
    public String format(LogRecord record) {
        return "[" + record.getLevel() + "] " + record.getLoggerName() + ": " + record.getMessage();
    }
}

class JsonLogFormatter implements LogFormatter {
    @Override
    public String format(LogRecord record) {
        return "{\"level\":\"" + record.getLevel() + "\",\"logger\":\"" + record.getLoggerName() + "\",\"message\":\"" + record.getMessage() + "\"}";
    }
}

interface LogAppender {
    void onLog(LogRecord record);
}

class ConsoleLogAppender implements LogAppender {
    private final LogLevel minLevel;
    private final LogFormatter formatter;

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter) {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    @Override
    public void onLog(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return;
        System.out.println(formatter.format(record));
    }
}

class FileLogAppender implements LogAppender {
    private final LogLevel minLevel;
    private final LogFormatter formatter;
    private final List<String> capturedLines = new ArrayList<>();

    public FileLogAppender(LogLevel minLevel, LogFormatter formatter) {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    @Override
    public void onLog(LogRecord record) {
        if (record.getLevel().getRank() < minLevel.getRank()) return;
        capturedLines.add(formatter.format(record));
    }

    public List<String> getCapturedLines() { return capturedLines; }
}

class Logger {
    private final String name;
    private LogLevel minLevel;
    private final List<LogAppender> appenders = new ArrayList<>();
    private int sequenceCounter = 0;

    public Logger(String name, LogLevel minLevel) {
        this.name = name;
        this.minLevel = minLevel;
    }

    public String getName() { return name; }

    public void addAppender(LogAppender appender) {
        if (appenders.contains(appender)) {
            throw new DuplicateAppenderException("Appender is already registered on logger " + name);
        }
        appenders.add(appender);
    }

    public void removeAppender(LogAppender appender) {
        if (!appenders.remove(appender)) {
            throw new AppenderNotRegisteredException("Appender is not registered on logger " + name);
        }
    }

    public void log(LogLevel level, String message) {
        if (level.getRank() < minLevel.getRank()) return;
        sequenceCounter++;
        LogRecord record = new LogRecord(sequenceCounter, name, level, message);
        for (LogAppender appender : appenders) appender.onLog(record);
    }
}

class LoggerFactory {
    private final Map<String, Logger> cache = new HashMap<>();

    public synchronized Logger getLogger(String name) {
        if (name == null || name.trim().isEmpty()) {
            throw new InvalidLoggerNameException("Logger name must not be blank");
        }
        if (cache.containsKey(name)) return cache.get(name);
        Logger logger = new Logger(name, LogLevel.INFO);
        cache.put(name, logger);
        return logger;
    }
}
```

**python**

```python
import threading

class LogLevelValue:
    def __init__(self, name, value):
        self.name = name
        self.value = value

class LogLevel:
    DEBUG = LogLevelValue("DEBUG", 0)
    INFO = LogLevelValue("INFO", 1)
    WARN = LogLevelValue("WARN", 2)
    ERROR = LogLevelValue("ERROR", 3)

class LogRecord:
    def __init__(self, sequence_number, logger_name, level, message):
        self.sequence_number = sequence_number
        self.logger_name = logger_name
        self.level = level
        self.message = message

class InvalidLoggerNameException(Exception): pass
class DuplicateAppenderException(Exception): pass
class AppenderNotRegisteredException(Exception): pass

class LogFormatter:
    def format(self, record): raise NotImplementedError

class PlainTextLogFormatter(LogFormatter):
    def format(self, record):
        return f"[{record.level.name}] {record.logger_name}: {record.message}"

class JsonLogFormatter(LogFormatter):
    def format(self, record):
        return f'{{"level":"{record.level.name}","logger":"{record.logger_name}","message":"{record.message}"}}'

class LogAppender:
    def on_log(self, record): raise NotImplementedError

class ConsoleLogAppender(LogAppender):
    def __init__(self, min_level, formatter):
        self.min_level = min_level
        self.formatter = formatter

    def on_log(self, record):
        if record.level.value < self.min_level.value:
            return
        print(self.formatter.format(record))

class FileLogAppender(LogAppender):
    def __init__(self, min_level, formatter):
        self.min_level = min_level
        self.formatter = formatter
        self.captured_lines = []

    def on_log(self, record):
        if record.level.value < self.min_level.value:
            return
        self.captured_lines.append(self.formatter.format(record))

class Logger:
    def __init__(self, name, min_level):
        self.name = name
        self.min_level = min_level
        self.appenders = []
        self.sequence_counter = 0

    def add_appender(self, appender):
        if appender in self.appenders:
            raise DuplicateAppenderException(f"Appender is already registered on logger {self.name}")
        self.appenders.append(appender)

    def remove_appender(self, appender):
        if appender not in self.appenders:
            raise AppenderNotRegisteredException(f"Appender is not registered on logger {self.name}")
        self.appenders.remove(appender)

    def log(self, level, message):
        if level.value < self.min_level.value:
            return
        self.sequence_counter += 1
        record = LogRecord(self.sequence_counter, self.name, level, message)
        for appender in self.appenders:
            appender.on_log(record)

class LoggerFactory:
    def __init__(self):
        self.cache = {}
        self.lock = threading.Lock()

    def get_logger(self, name):
        with self.lock:
            if name is None or name.strip() == "":
                raise InvalidLoggerNameException("Logger name must not be blank")
            if name in self.cache:
                return self.cache[name]
            logger = Logger(name, LogLevel.INFO)
            self.cache[name] = logger
            return logger

def main():
    factory = LoggerFactory()

    logger1 = factory.get_logger("com.app.Service")
    logger2 = factory.get_logger("com.app.Service")
    print(f"Same instance: {'true' if logger1 is logger2 else 'false'}")

    console_appender = ConsoleLogAppender(LogLevel.WARN, PlainTextLogFormatter())
    file_appender = FileLogAppender(LogLevel.DEBUG, JsonLogFormatter())
    logger1.add_appender(console_appender)
    logger1.add_appender(file_appender)

    logger1.log(LogLevel.DEBUG, "starting up")
    logger1.log(LogLevel.INFO, "service started")
    logger1.log(LogLevel.ERROR, "something failed")

    try:
        logger1.add_appender(console_appender)
    except DuplicateAppenderException as e:
        print(f"Caught expected: {e}")

    never_added = ConsoleLogAppender(LogLevel.ERROR, PlainTextLogFormatter())
    try:
        logger1.remove_appender(never_added)
    except AppenderNotRegisteredException as e:
        print(f"Caught expected: {e}")

    try:
        factory.get_logger("")
    except InvalidLoggerNameException as e:
        print(f"Caught expected: {e}")

    print(f"Captured file lines: {len(file_appender.captured_lines)}")
    for line in file_appender.captured_lines:
        print(line)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
#include <mutex>
using namespace std;

enum class LogLevel { DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3 };

string levelName(LogLevel level) {
    if (level == LogLevel::DEBUG) return "DEBUG";
    if (level == LogLevel::INFO) return "INFO";
    if (level == LogLevel::WARN) return "WARN";
    return "ERROR";
}

class LogRecord {
public:
    int sequenceNumber;
    string loggerName;
    LogLevel level;
    string message;

    LogRecord() : sequenceNumber(0), level(LogLevel::DEBUG) {}
    LogRecord(int seq, string logger, LogLevel lvl, string msg)
        : sequenceNumber(seq), loggerName(logger), level(lvl), message(msg) {}
};

class InvalidLoggerNameException : public runtime_error {
public: InvalidLoggerNameException(const string& msg) : runtime_error(msg) {}
};
class DuplicateAppenderException : public runtime_error {
public: DuplicateAppenderException(const string& msg) : runtime_error(msg) {}
};
class AppenderNotRegisteredException : public runtime_error {
public: AppenderNotRegisteredException(const string& msg) : runtime_error(msg) {}
};

class LogFormatter {
public:
    virtual string format(const LogRecord& record) = 0;
    virtual ~LogFormatter() {}
};

class PlainTextLogFormatter : public LogFormatter {
public:
    string format(const LogRecord& record) override {
        return "[" + levelName(record.level) + "] " + record.loggerName + ": " + record.message;
    }
};

class JsonLogFormatter : public LogFormatter {
public:
    string format(const LogRecord& record) override {
        return "{\"level\":\"" + levelName(record.level) + "\",\"logger\":\"" + record.loggerName + "\",\"message\":\"" + record.message + "\"}";
    }
};

class LogAppender {
public:
    virtual void onLog(const LogRecord& record) = 0;
    virtual ~LogAppender() {}
};

class ConsoleLogAppender : public LogAppender {
    LogLevel minLevel;
    shared_ptr<LogFormatter> formatter;

public:
    ConsoleLogAppender(LogLevel level, shared_ptr<LogFormatter> fmt) : minLevel(level), formatter(fmt) {}

    void onLog(const LogRecord& record) override {
        if ((int)record.level < (int)minLevel) return;
        cout << formatter->format(record) << endl;
    }
};

class FileLogAppender : public LogAppender {
    LogLevel minLevel;
    shared_ptr<LogFormatter> formatter;
    vector<string> capturedLines;

public:
    FileLogAppender(LogLevel level, shared_ptr<LogFormatter> fmt) : minLevel(level), formatter(fmt) {}

    void onLog(const LogRecord& record) override {
        if ((int)record.level < (int)minLevel) return;
        capturedLines.push_back(formatter->format(record));
    }

    vector<string> getCapturedLines() { return capturedLines; }
};

class Logger {
    string name;
    LogLevel minLevel;
    vector<shared_ptr<LogAppender>> appenders;
    int sequenceCounter = 0;

public:
    Logger() : minLevel(LogLevel::INFO) {}
    Logger(string n, LogLevel level) : name(n), minLevel(level) {}

    string getName() { return name; }

    void addAppender(shared_ptr<LogAppender> appender) {
        for (auto& existing : appenders) {
            if (existing == appender) throw DuplicateAppenderException("Appender is already registered on logger " + name);
        }
        appenders.push_back(appender);
    }

    void removeAppender(shared_ptr<LogAppender> appender) {
        auto it = find(appenders.begin(), appenders.end(), appender);
        if (it == appenders.end()) throw AppenderNotRegisteredException("Appender is not registered on logger " + name);
        appenders.erase(it);
    }

    void log(LogLevel level, string message) {
        if ((int)level < (int)minLevel) return;
        sequenceCounter++;
        LogRecord record(sequenceCounter, name, level, message);
        for (auto& appender : appenders) appender->onLog(record);
    }
};

class LoggerFactory {
    map<string, shared_ptr<Logger>> cache;
    mutex cacheMutex;

public:
    shared_ptr<Logger> getLogger(string name) {
        lock_guard<mutex> guard(cacheMutex);
        if (name.find_first_not_of(" \t\r\n") == string::npos) throw InvalidLoggerNameException("Logger name must not be blank");
        if (cache.find(name) != cache.end()) return cache.at(name);
        auto logger = make_shared<Logger>(name, LogLevel::INFO);
        cache[name] = logger;
        return logger;
    }
};

int main() {
    LoggerFactory factory;

    shared_ptr<Logger> logger1 = factory.getLogger("com.app.Service");
    shared_ptr<Logger> logger2 = factory.getLogger("com.app.Service");
    cout << "Same instance: " << (logger1 == logger2 ? "true" : "false") << endl;

    auto consoleAppender = make_shared<ConsoleLogAppender>(LogLevel::WARN, make_shared<PlainTextLogFormatter>());
    auto fileAppender = make_shared<FileLogAppender>(LogLevel::DEBUG, make_shared<JsonLogFormatter>());
    logger1->addAppender(consoleAppender);
    logger1->addAppender(fileAppender);

    logger1->log(LogLevel::DEBUG, "starting up");
    logger1->log(LogLevel::INFO, "service started");
    logger1->log(LogLevel::ERROR, "something failed");

    try {
        logger1->addAppender(consoleAppender);
    } catch (DuplicateAppenderException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    shared_ptr<LogAppender> neverAdded = make_shared<ConsoleLogAppender>(LogLevel::ERROR, make_shared<PlainTextLogFormatter>());
    try {
        logger1->removeAppender(neverAdded);
    } catch (AppenderNotRegisteredException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        factory.getLogger("");
    } catch (InvalidLoggerNameException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Captured file lines: " << fileAppender->getCapturedLines().size() << endl;
    for (auto& line : fileAppender->getCapturedLines()) {
        cout << line << endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum LogLevel
{
    DEBUG = 0,
    INFO = 1,
    WARN = 2,
    ERROR = 3
}

static class LogLevelExtensions
{
    public static int GetRank(this LogLevel level)
    {
        return (int)level;
    }
}

class LogRecord
{
    private readonly int sequenceNumber;
    private readonly string loggerName;
    private readonly LogLevel level;
    private readonly string message;

    public LogRecord(int sequenceNumber, string loggerName, LogLevel level, string message)
    {
        this.sequenceNumber = sequenceNumber;
        this.loggerName = loggerName;
        this.level = level;
        this.message = message;
    }

    public string GetLoggerName() { return loggerName; }
    public LogLevel GetLevel() { return level; }
    public string GetMessage() { return message; }
}

class InvalidLoggerNameException : Exception
{
    public InvalidLoggerNameException(string msg) : base(msg) { }
}

class DuplicateAppenderException : Exception
{
    public DuplicateAppenderException(string msg) : base(msg) { }
}

class AppenderNotRegisteredException : Exception
{
    public AppenderNotRegisteredException(string msg) : base(msg) { }
}

interface LogFormatter
{
    string Format(LogRecord record);
}

class PlainTextLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "[" + record.GetLevel() + "] " + record.GetLoggerName() + ": " + record.GetMessage();
    }
}

class JsonLogFormatter : LogFormatter
{
    public string Format(LogRecord record)
    {
        return "{\"level\":\"" + record.GetLevel() + "\",\"logger\":\"" + record.GetLoggerName() + "\",\"message\":\"" + record.GetMessage() + "\"}";
    }
}

interface LogAppender
{
    void OnLog(LogRecord record);
}

class ConsoleLogAppender : LogAppender
{
    private readonly LogLevel minLevel;
    private readonly LogFormatter formatter;

    public ConsoleLogAppender(LogLevel minLevel, LogFormatter formatter)
    {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    public void OnLog(LogRecord record)
    {
        if (record.GetLevel().GetRank() < minLevel.GetRank()) return;
        Console.WriteLine(formatter.Format(record));
    }
}

class FileLogAppender : LogAppender
{
    private readonly LogLevel minLevel;
    private readonly LogFormatter formatter;
    private readonly List<string> capturedLines = new List<string>();

    public FileLogAppender(LogLevel minLevel, LogFormatter formatter)
    {
        this.minLevel = minLevel;
        this.formatter = formatter;
    }

    public void OnLog(LogRecord record)
    {
        if (record.GetLevel().GetRank() < minLevel.GetRank()) return;
        capturedLines.Add(formatter.Format(record));
    }

    public List<string> GetCapturedLines() { return capturedLines; }
}

class Logger
{
    private readonly string name;
    private LogLevel minLevel;
    private readonly List<LogAppender> appenders = new List<LogAppender>();
    private int sequenceCounter = 0;

    public Logger(string name, LogLevel minLevel)
    {
        this.name = name;
        this.minLevel = minLevel;
    }

    public string GetName() { return name; }

    public void AddAppender(LogAppender appender)
    {
        if (appenders.Contains(appender))
        {
            throw new DuplicateAppenderException("Appender is already registered on logger " + name);
        }
        appenders.Add(appender);
    }

    public void RemoveAppender(LogAppender appender)
    {
        if (!appenders.Remove(appender))
        {
            throw new AppenderNotRegisteredException("Appender is " + "not registered on logger " + name);
        }
    }

    public void Log(LogLevel level, string message)
    {
        if (level.GetRank() < minLevel.GetRank()) return;
        sequenceCounter++;
        LogRecord record = new LogRecord(sequenceCounter, name, level, message);
        foreach (LogAppender appender in appenders) appender.OnLog(record);
    }
}

class LoggerFactory
{
    private readonly Dictionary<string, Logger> cache = new Dictionary<string, Logger>();
    private readonly object cacheLock = new object();

    public Logger GetLogger(string name)
    {
        lock (cacheLock)
        {
            if (string.IsNullOrWhiteSpace(name))
            {
                throw new InvalidLoggerNameException("Logger name must not be blank");
            }
            Logger existing;
            if (cache.TryGetValue(name, out existing)) return existing;
            Logger logger = new Logger(name, LogLevel.INFO);
            cache[name] = logger;
            return logger;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        LoggerFactory factory = new LoggerFactory();

        Logger logger1 = factory.GetLogger("com.app.Service");
        Logger logger2 = factory.GetLogger("com.app.Service");
        Console.WriteLine("Same instance: " + (logger1 == logger2 ? "true" : "false"));

        ConsoleLogAppender consoleAppender = new ConsoleLogAppender(LogLevel.WARN, new PlainTextLogFormatter());
        FileLogAppender fileAppender = new FileLogAppender(LogLevel.DEBUG, new JsonLogFormatter());
        logger1.AddAppender(consoleAppender);
        logger1.AddAppender(fileAppender);

        logger1.Log(LogLevel.DEBUG, "starting up");
        logger1.Log(LogLevel.INFO, "service started");
        logger1.Log(LogLevel.ERROR, "something failed");

        try
        {
            logger1.AddAppender(consoleAppender);
        }
        catch (DuplicateAppenderException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        LogAppender neverAdded = new ConsoleLogAppender(LogLevel.ERROR, new PlainTextLogFormatter());
        try
        {
            logger1.RemoveAppender(neverAdded);
        }
        catch (AppenderNotRegisteredException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            factory.GetLogger("");
        }
        catch (InvalidLoggerNameException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Captured file lines: " + fileAppender.GetCapturedLines().Count);
        foreach (string line in fileAppender.GetCapturedLines())
        {
            Console.WriteLine(line);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
)

type LogLevel int

const (
	DEBUG LogLevel = iota
	INFO
	WARN
	ERROR
)

func (l LogLevel) GetRank() int { return int(l) }

func (l LogLevel) String() string {
	switch l {
	case DEBUG:
		return "DEBUG"
	case INFO:
		return "INFO"
	case WARN:
		return "WARN"
	default:
		return "ERROR"
	}
}

type LogRecord struct {
	sequenceNumber int
	loggerName     string
	level          LogLevel
	message        string
}

func NewLogRecord(sequenceNumber int, loggerName string, level LogLevel, message string) *LogRecord {
	return &LogRecord{sequenceNumber: sequenceNumber, loggerName: loggerName, level: level, message: message}
}

func (r *LogRecord) LoggerName() string { return r.loggerName }
func (r *LogRecord) Level() LogLevel    { return r.level }
func (r *LogRecord) Message() string    { return r.message }

type InvalidLoggerNameException struct{ message string }

func (e *InvalidLoggerNameException) Error() string { return e.message }

type DuplicateAppenderException struct{ message string }

func (e *DuplicateAppenderException) Error() string { return e.message }

type AppenderNotRegisteredException struct{ message string }

func (e *AppenderNotRegisteredException) Error() string { return e.message }

type LogFormatter interface {
	Format(record *LogRecord) string
}

type PlainTextLogFormatter struct{}

func (f *PlainTextLogFormatter) Format(record *LogRecord) string {
	return "[" + record.Level().String() + "] " + record.LoggerName() + ": " + record.Message()
}

type JsonLogFormatter struct{}

func (f *JsonLogFormatter) Format(record *LogRecord) string {
	return `{"level":"` + record.Level().String() + `","logger":"` + record.LoggerName() + `","message":"` + record.Message() + `"}`
}

type LogAppender interface {
	OnLog(record *LogRecord)
}

type ConsoleLogAppender struct {
	minLevel  LogLevel
	formatter LogFormatter
}

func NewConsoleLogAppender(minLevel LogLevel, formatter LogFormatter) *ConsoleLogAppender {
	return &ConsoleLogAppender{minLevel: minLevel, formatter: formatter}
}

func (a *ConsoleLogAppender) OnLog(record *LogRecord) {
	if record.Level().GetRank() < a.minLevel.GetRank() {
		return
	}
	fmt.Println(a.formatter.Format(record))
}

type FileLogAppender struct {
	minLevel      LogLevel
	formatter     LogFormatter
	capturedLines []string
}

func NewFileLogAppender(minLevel LogLevel, formatter LogFormatter) *FileLogAppender {
	return &FileLogAppender{minLevel: minLevel, formatter: formatter}
}

func (a *FileLogAppender) OnLog(record *LogRecord) {
	if record.Level().GetRank() < a.minLevel.GetRank() {
		return
	}
	a.capturedLines = append(a.capturedLines, a.formatter.Format(record))
}

func (a *FileLogAppender) GetCapturedLines() []string { return a.capturedLines }

type Logger struct {
	name            string
	minLevel        LogLevel
	appenders       []LogAppender
	sequenceCounter int
}

func NewLogger(name string, minLevel LogLevel) *Logger {
	return &Logger{name: name, minLevel: minLevel}
}

func (l *Logger) GetName() string { return l.name }

func (l *Logger) AddAppender(appender LogAppender) error {
	for _, existing := range l.appenders {
		if existing == appender {
			return &DuplicateAppenderException{"Appender is already registered on logger " + l.name}
		}
	}
	l.appenders = append(l.appenders, appender)
	return nil
}

func (l *Logger) RemoveAppender(appender LogAppender) error {
	for i, existing := range l.appenders {
		if existing == appender {
			l.appenders = append(l.appenders[:i], l.appenders[i+1:]...)
			return nil
		}
	}
	return &AppenderNotRegisteredException{"Appender is not registered on logger " + l.name}
}

func (l *Logger) Log(level LogLevel, message string) {
	if level.GetRank() < l.minLevel.GetRank() {
		return
	}
	l.sequenceCounter++
	record := NewLogRecord(l.sequenceCounter, l.name, level, message)
	for _, appender := range l.appenders {
		appender.OnLog(record)
	}
}

type LoggerFactory struct {
	mu    sync.Mutex
	cache map[string]*Logger
}

func NewLoggerFactory() *LoggerFactory {
	return &LoggerFactory{cache: make(map[string]*Logger)}
}

func (f *LoggerFactory) GetLogger(name string) (*Logger, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if strings.TrimSpace(name) == "" {
		return nil, &InvalidLoggerNameException{"Logger name must not be blank"}
	}
	if logger, ok := f.cache[name]; ok {
		return logger, nil
	}
	logger := NewLogger(name, INFO)
	f.cache[name] = logger
	return logger, nil
}

func main() {
	factory := NewLoggerFactory()

	logger1, _ := factory.GetLogger("com.app.Service")
	logger2, _ := factory.GetLogger("com.app.Service")
	fmt.Printf("Same instance: %t\n", logger1 == logger2)

	consoleAppender := NewConsoleLogAppender(WARN, &PlainTextLogFormatter{})
	fileAppender := NewFileLogAppender(DEBUG, &JsonLogFormatter{})
	logger1.AddAppender(consoleAppender)
	logger1.AddAppender(fileAppender)

	logger1.Log(DEBUG, "starting up")
	logger1.Log(INFO, "service started")
	logger1.Log(ERROR, "something failed")

	if err := logger1.AddAppender(consoleAppender); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	var neverAdded LogAppender = NewConsoleLogAppender(ERROR, &PlainTextLogFormatter{})
	if err := logger1.RemoveAppender(neverAdded); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	if _, err := factory.GetLogger(""); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	fmt.Printf("Captured file lines: %d\n", len(fileAppender.GetCapturedLines()))
	for _, line := range fileAppender.GetCapturedLines() {
		fmt.Println(line)
	}
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/logging/
  LogLevel.java
  LogRecord.java
  LogFormatter.java
  PlainTextLogFormatter.java
  JsonLogFormatter.java
  LogAppender.java
  ConsoleLogAppender.java
  FileLogAppender.java
  Logger.java
  LoggerFactory.java
  exceptions/
    InvalidLoggerNameException.java
    DuplicateAppenderException.java
    AppenderNotRegisteredException.java
  Main.java
```

**python**

```python
logging_framework/
  __init__.py
  log_level.py
  log_record.py
  log_formatter.py
  log_appender.py
  exceptions.py
  logger.py
  logger_factory.py
  main.py
```

**cpp**

```cpp
logging_framework/
  include/
    LogRecord.h
    LogFormatter.h
    LogAppender.h
    Exceptions.h
    Logger.h
    LoggerFactory.h
  src/
    JsonLogFormatter.cpp
    ConsoleLogAppender.cpp
    FileLogAppender.cpp
    Logger.cpp
    LoggerFactory.cpp
    main.cpp
```

**csharp**

```csharp
logging_framework/
  LogLevel.cs
  LogRecord.cs
  LogFormatter.cs
  LogAppender.cs
  Exceptions.cs
  Logger.cs
  LoggerFactory.cs
  Program.cs
```

**go**

```go
logging_framework/
  log_level.go
  log_record.go
  log_formatter.go
  log_appender.go
  exceptions.go
  logger.go
  logger_factory.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/logging/",
            "  LogLevel.java",
            "  LogRecord.java",
            "  LogFormatter.java",
            "  PlainTextLogFormatter.java",
            "  JsonLogFormatter.java",
            "  LogAppender.java",
            "  ConsoleLogAppender.java",
            "  FileLogAppender.java",
            "  Logger.java",
            "  LoggerFactory.java",
            "  exceptions/",
            "    InvalidLoggerNameException.java",
            "    DuplicateAppenderException.java",
            "    AppenderNotRegisteredException.java",
            "  Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why filter at both the logger level and the appender level instead of just one? Because they solve different problems: the logger threshold controls how much work the application even bothers producing, while each appender's threshold controls how much of that production actually reaches a given destination, letting one appender capture everything for debugging while another shows only what operators need to see.
- Why does LoggerFactory cache instances by name rather than construct a fresh Logger every time? Because two different parts of a codebase logging under the same name need to share configuration and see each other's appender wiring, which is only possible if they are working with the exact same object.
- How would you extend this to support parent-child logger hierarchies? Give each Logger an optional parent reference, and have log delivery also walk up to parent loggers' appenders after the current logger's own, the same design real frameworks like Log4j use.

---

## Trade-offs & Alternative Designs

- **Two-tier filtering vs a single global threshold:** two-tier filtering gives fine-grained control per destination, at the cost of slightly more configuration to reason about; a single global threshold is simpler but forces every destination to see exactly the same set of messages.
- **Synchronous logging vs asynchronous, buffered logging:** synchronous logging is simple and guarantees a message is fully processed before the call returns, at the cost of coupling application latency to however slow the slowest appender is; asynchronous logging decouples that latency at the cost of added complexity and the risk of losing buffered messages on a crash.
- **Name-based caching vs constructing a Logger by hand each time:** caching guarantees shared configuration and identity for a given name, at the cost of a small amount of synchronization overhead on lookup; manual construction avoids that overhead but risks two parts of a codebase silently drifting out of sync on the same logical logger.

---

## Production Considerations & Best Practices

- Persist critical log configuration (which appenders exist, their thresholds) externally so it can be adjusted without redeploying, using the schema in the Database Design section as a starting point.
- Replace the in-memory FileLogAppender simulation with real, rotated file output or a network log shipper in production.
- Add asynchronous, buffered appenders for high-throughput services where synchronous logging would otherwise become a bottleneck.
- Monitor dropped-message counts per logger to catch a threshold misconfiguration that is silently hiding important log output.
