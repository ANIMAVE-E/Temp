# Inversion of Control (IoC)

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/inversion-of-control

Most beginner code puts one class fully in charge, it creates whatever it needs, calls whatever it needs, and decides the whole flow by itself.

Inversion of Control flips that arrangement. Something outside the class takes over deciding what gets created and when things run.

This lesson looks at what that flip actually buys you, how it relates to Dependency Injection, and where else the same idea shows up.

> Inversion of Control means the class no longer decides who it depends on or when it runs, something outside it does.

## 1. Who Is Normally In Control

In ordinary code, a class is the one deciding everything about its own dependencies.

It picks which concrete class to instantiate, when to create it, and how to configure it, all from inside its own constructor or methods.

This feels natural at first, a class needing something just goes and gets it, the same way you might grab a tool off a shelf without asking anyone.

![A class deciding, creating, and configuring its own concrete dependency entirely by itself, step by step](../images/inversion-of-control/1783512251297-633269414.png)

#### A simple everyday analogy

Imagine a chef who insists on growing their own vegetables, milling their own flour, and raising their own chickens before cooking a single meal.

Nothing about that is wrong exactly, but it ties the chef to doing every single part of the supply chain personally, forever.

#### Why this is limiting

- The class cannot be tested without its real dependency also being constructed
- Swapping an implementation means editing the class itself
- The class knows more concrete detail than its actual job requires

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportGenerator generator = new ReportGenerator();
        generator.send(new Report("ops@example.com", "Daily sales: 42 orders"));
    }
}

class Report {
    private final String recipient;
    private final String body;

    Report(String recipient, String body) {
        this.recipient = recipient;
        this.body = body;
    }

    public String getRecipient() {
        return recipient;
    }

    public String getBody() {
        return body;
    }
}

class SmtpEmailer {
    public void send(String to, String body) {
        System.out.println("SMTP email to " + to + ": " + body);
    }
}

class ReportGenerator {
    private final SmtpEmailer emailer = new SmtpEmailer(); // created internally

    public void send(Report report) {
        emailer.send(report.getRecipient(), report.getBody());
    }
}
```

**python**

```python
class Report:
    def __init__(self, recipient, body):
        self.recipient = recipient
        self.body = body


class SmtpEmailer:
    def send(self, to, body):
        print(f"SMTP email to {to}: {body}")


class ReportGenerator:
    def __init__(self):
        self.emailer = SmtpEmailer()  # hardcoded, concrete, created internally

    def send(self, report):
        self.emailer.send(report.recipient, report.body)


def main():
    generator = ReportGenerator()
    generator.send(Report("ops@example.com", "Daily sales: 42 orders"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Report {
private:
    string recipient;
    string body;

public:
    Report(string recipient, string body) : recipient(recipient), body(body) {}
    string getRecipient() const { return recipient; }
    string getBody() const { return body; }
};

class SmtpEmailer {
public:
    void send(string to, string body) {
        cout << "SMTP email to " << to << ": " << body << endl;
    }
};

// The class is in control: it creates its own dependency
class ReportGenerator {
private:
    SmtpEmailer emailer; // hardcoded, concrete, created internally

public:
    void send(Report report) {
        emailer.send(report.getRecipient(), report.getBody());
    }
};

int main() {
    ReportGenerator generator;
    generator.send(Report("ops@example.com", "Daily sales: 42 orders"));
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
        ReportGenerator generator = new ReportGenerator();
        generator.Send(new Report("ops@example.com", "Daily sales: 42 orders"));
    }
}

class Report
{
    public string Recipient { get; private set; }
    public string Body { get; private set; }

    public Report(string recipient, string body)
    {
        Recipient = recipient;
        Body = body;
    }
}

class SmtpEmailer
{
    public void Send(string to, string body)
    {
        Console.WriteLine("SMTP email to " + to + ": " + body);
    }
}

class ReportGenerator
{
    private readonly SmtpEmailer emailer = new SmtpEmailer();

    public void Send(Report report)
    {
        emailer.Send(report.Recipient, report.Body);
    }
}
```

**go**

```go
package main

import "fmt"

type Report struct {
	recipient string
	body      string
}

func (r Report) getRecipient() string { return r.recipient }

func (r Report) getBody() string { return r.body }

type SmtpEmailer struct{}

func (e *SmtpEmailer) send(to string, body string) {
	fmt.Println("SMTP email to " + to + ": " + body)
}

type ReportGenerator struct {
	emailer *SmtpEmailer
}

func newReportGenerator() *ReportGenerator {
	return &ReportGenerator{emailer: &SmtpEmailer{}}
}

func (g *ReportGenerator) send(report Report) {
	g.emailer.send(report.getRecipient(), report.getBody())
}

func main() {
	generator := newReportGenerator()
	generator.send(Report{recipient: "ops@example.com", body: "Daily sales: 42 orders"})
}
```

ReportGenerator now knows about SmtpEmailer specifically. Testing it means either sending a real email or reaching for a mocking library to intercept the constructor.

Worse, if the team later switches email providers, every class that hardcoded SmtpEmailer needs to be found and edited by hand.

> **A quiet cost**
> 
> None of this shows up as a compile error or even a slow test on day one. It shows up months later, as a mysterious wall of edits needed for what should have been a one line change.

## 2. Flipping Who Is In Control

Inversion of Control means the class stops creating its own dependency and instead receives it from outside.

The class still uses the dependency, it just no longer decides which concrete version to use or how it gets built.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Report report = new Report("ops@example.com", "Daily sales: 42 orders");

        ReportGenerator generator = new ReportGenerator(new SmtpEmailer());
        generator.send(report);

        ReportGenerator testGenerator = new ReportGenerator(new ConsoleEmailer());
        testGenerator.send(report);
    }
}

class Report {
    private final String recipient;
    private final String body;

    Report(String recipient, String body) {
        this.recipient = recipient;
        this.body = body;
    }

    public String getRecipient() {
        return recipient;
    }

    public String getBody() {
        return body;
    }
}

interface Emailer {
    void send(String to, String body);
}

class SmtpEmailer implements Emailer {
    public void send(String to, String body) {
        System.out.println("SMTP email to " + to + ": " + body);
    }
}

class ConsoleEmailer implements Emailer {
    public void send(String to, String body) {
        System.out.println("Test log, would email " + to + ": " + body);
    }
}

class ReportGenerator {
    private final Emailer emailer;

    public ReportGenerator(Emailer emailer) { // handed in from outside
        this.emailer = emailer;
    }

    public void send(Report report) {
        emailer.send(report.getRecipient(), report.getBody());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Report:
    def __init__(self, recipient, body):
        self.recipient = recipient
        self.body = body


class Emailer(ABC):
    @abstractmethod
    def send(self, to, body):
        pass


class SmtpEmailer(Emailer):
    def send(self, to, body):
        print(f"SMTP email to {to}: {body}")


class ConsoleEmailer(Emailer):
    def send(self, to, body):
        print(f"Test log, would email {to}: {body}")


class ReportGenerator:
    def __init__(self, emailer):
        self.emailer = emailer  # handed in from outside

    def send(self, report):
        self.emailer.send(report.recipient, report.body)


def main():
    report = Report("ops@example.com", "Daily sales: 42 orders")

    generator = ReportGenerator(SmtpEmailer())
    generator.send(report)

    test_generator = ReportGenerator(ConsoleEmailer())
    test_generator.send(report)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Report {
private:
    string recipient;
    string body;

public:
    Report(string recipient, string body) : recipient(recipient), body(body) {}
    string getRecipient() const { return recipient; }
    string getBody() const { return body; }
};

class Emailer {
public:
    virtual ~Emailer() = default;
    virtual void send(string to, string body) = 0;
};

class SmtpEmailer : public Emailer {
public:
    void send(string to, string body) override {
        cout << "SMTP email to " << to << ": " << body << endl;
    }
};

class ConsoleEmailer : public Emailer {
public:
    void send(string to, string body) override {
        cout << "Test log, would email " << to << ": " << body << endl;
    }
};

// Control is inverted: something external decides and hands it in
class ReportGenerator {
private:
    Emailer* emailer;

public:
    ReportGenerator(Emailer* emailer) : emailer(emailer) {} // handed in, class does not know or care how it was built

    void send(Report report) {
        emailer->send(report.getRecipient(), report.getBody());
    }
};

int main() {
    Report report("ops@example.com", "Daily sales: 42 orders");

    SmtpEmailer smtpEmailer;
    ReportGenerator generator(&smtpEmailer);
    generator.send(report);

    ConsoleEmailer consoleEmailer;
    ReportGenerator testGenerator(&consoleEmailer);
    testGenerator.send(report);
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
        Report report = new Report("ops@example.com", "Daily sales: 42 orders");

        ReportGenerator generator = new ReportGenerator(new SmtpEmailer());
        generator.Send(report);

        ReportGenerator testGenerator = new ReportGenerator(new ConsoleEmailer());
        testGenerator.Send(report);
    }
}

class Report
{
    public string Recipient { get; private set; }
    public string Body { get; private set; }

    public Report(string recipient, string body)
    {
        Recipient = recipient;
        Body = body;
    }
}

interface Emailer
{
    void Send(string to, string body);
}

class SmtpEmailer : Emailer
{
    public void Send(string to, string body)
    {
        Console.WriteLine("SMTP email to " + to + ": " + body);
    }
}

class ConsoleEmailer : Emailer
{
    public void Send(string to, string body)
    {
        Console.WriteLine("Test log, would email " + to + ": " + body);
    }
}

class ReportGenerator
{
    private readonly Emailer emailer;

    public ReportGenerator(Emailer emailer)
    {
        this.emailer = emailer;
    }

    public void Send(Report report)
    {
        emailer.Send(report.Recipient, report.Body);
    }
}
```

**go**

```go
package main

import "fmt"

type Report struct {
	recipient string
	body      string
}

func (r Report) getRecipient() string { return r.recipient }

func (r Report) getBody() string { return r.body }

type Emailer interface {
	send(to string, body string)
}

type SmtpEmailer struct{}

func (e *SmtpEmailer) send(to string, body string) {
	fmt.Println("SMTP email to " + to + ": " + body)
}

type ConsoleEmailer struct{}

func (e *ConsoleEmailer) send(to string, body string) {
	fmt.Println("Test log, would email " + to + ": " + body)
}

type ReportGenerator struct {
	emailer Emailer
}

func newReportGenerator(emailer Emailer) *ReportGenerator {
	return &ReportGenerator{emailer: emailer}
}

func (g *ReportGenerator) send(report Report) {
	g.emailer.send(report.getRecipient(), report.getBody())
}

func main() {
	report := Report{recipient: "ops@example.com", body: "Daily sales: 42 orders"}

	generator := newReportGenerator(&SmtpEmailer{})
	generator.send(report)

	testGenerator := newReportGenerator(&ConsoleEmailer{})
	testGenerator.send(report)
}
```

> **The control that moved**
> 
> Nothing about what ReportGenerator does changed. What changed is who decides which Emailer it gets, and that decision now lives outside the class.

#### What ReportGenerator actually needs

Looking closely, ReportGenerator never actually needed SmtpEmailer specifically. It only ever called one method, send, with a recipient and a body.

Once that becomes clear, any object offering a send method works just as well, whether it emails, texts, or logs to a console for a test.

#### Someone still has to decide

Inverting control does not make the decision disappear, it just moves the decision to a more sensible place, usually the code that assembles the application at startup.

## 3. IoC Versus Dependency Injection

Dependency Injection is the specific technique used in the example above, passing a dependency into a constructor.

Inversion of Control is the broader principle behind it, control over some decision moves outside the class. DI is one common way to achieve IoC, not the only way.

| Term | What it means |
|---|---|
| Inversion of Control | The general principle that control over a decision moves outside the class that used to make it |
| Dependency Injection | A specific technique for IoC, passing a needed dependency in from outside, usually through a constructor |

Every DI setup is an example of IoC. Not every example of IoC involves injecting a dependency.

#### A common source of confusion

Many engineers use the two terms interchangeably in casual conversation, and that is usually harmless.

The distinction matters more in an interview setting, where naming the broader principle correctly shows you understand what is actually happening under the technique.

- Constructor injection, passing dependencies through the constructor
- Setter injection, passing dependencies through a setter method after construction
- Interface injection, the dependency itself provides a method that injects it into the consumer

All three are still Dependency Injection, and all three are still specific cases of the broader Inversion of Control principle.

![Inversion of Control shown as the broader principle with Dependency Injection as one technique under it, having three specific forms, constructor, setter, and interface injection](../images/inversion-of-control/1783512253747-967837939.png)

## 4. Other Forms of IoC: Callbacks

A framework that calls into your code at the right moment is also inverting control, just over the flow of execution rather than over an object reference.

#### Who calls whom

In ordinary code, your code calls a library function and waits for it to return. With a callback based framework, the framework calls your function whenever it decides the moment is right.

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.reflect.Method;
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) throws Exception {
        MiniFramework framework = new MiniFramework();
        framework.register(new ReportController(new ReportService()));
        framework.handleRequest("/report", "R-7");
        framework.handleRequest("/report", "R-8");
    }
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
@interface GetMapping {
    String value();
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.PARAMETER)
@interface RequestParam {
}

class Report {
    private final String id;

    Report(String id) {
        this.id = id;
    }

    @Override
    public String toString() {
        return "report " + id;
    }
}

class ReportService {
    public Report generate(String id) {
        System.out.println("Generating report " + id);
        return new Report(id);
    }
}

class ReportController {
    private final ReportService reportService;

    ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    // The framework calls this method, your code never calls it directly
    @GetMapping("/report")
    public Report handleReport(@RequestParam String id) {
        return reportService.generate(id); // control over WHEN belongs to the framework
    }
}

class MiniFramework {
    private final Map<String, Method> routes = new LinkedHashMap<>();
    private Object controller;

    public void register(Object controller) {
        this.controller = controller;
        for (Method method : controller.getClass().getDeclaredMethods()) {
            GetMapping mapping = method.getAnnotation(GetMapping.class);
            if (mapping != null) {
                routes.put(mapping.value(), method);
                System.out.println("Framework registered GET " + mapping.value());
            }
        }
    }

    public void handleRequest(String path, String id) throws Exception {
        System.out.println("Framework received GET " + path + "?id=" + id);
        Object result = routes.get(path).invoke(controller, id);
        System.out.println("Framework sends back " + result);
    }
}
```

**python**

```python
class Report:
    def __init__(self, report_id):
        self.report_id = report_id

    def __str__(self):
        return f"report {self.report_id}"


class MiniFramework:
    def __init__(self):
        self.routes = {}

    def get(self, path):
        def decorator(handler):
            self.routes[path] = handler
            print(f"Framework registered GET {path}")
            return handler
        return decorator

    def handle_request(self, path, report_id):
        print(f"Framework received GET {path}?id={report_id}")
        result = self.routes[path](report_id)
        print(f"Framework sends back {result}")


app = MiniFramework()


def generate_report(report_id):
    print(f"Generating report {report_id}")
    return Report(report_id)


# You do not call this function directly, the framework calls it for you
@app.get("/report")
def handle_report(report_id: str):
    return generate_report(report_id)  # control over WHEN belongs to the framework


def main():
    app.handle_request("/report", "R-7")
    app.handle_request("/report", "R-8")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <map>
#include <string>
using namespace std;

struct Report {
    string id;
};

class Request {
private:
    map<string, string> params;

public:
    Request(map<string, string> params) : params(params) {}
    string param(const string& name) const { return params.at(name); }
};

class ReportService {
public:
    Report generate(const string& id) {
        cout << "Generating report " << id << endl;
        return Report{id};
    }
};

class MiniFramework {
private:
    map<string, function<Report(Request)>> routes;

public:
    void route(const string& path, function<Report(Request)> handler) {
        routes[path] = handler;
        cout << "Framework registered GET " << path << endl;
    }

    void handleRequest(const string& path, const string& id) {
        cout << "Framework received GET " << path << "?id=" << id << endl;
        Report result = routes[path](Request({{"id", id}}));
        cout << "Framework sends back report " << result.id << endl;
    }
};

ReportService reportService;
MiniFramework app;

int main() {
    // You do not call this handler, the framework calls it for you
    app.route("/report", [](Request req) {
        return reportService.generate(req.param("id"));
    }); // control over WHEN this runs belongs to the framework, not your code

    app.handleRequest("/report", "R-7");
    app.handleRequest("/report", "R-8");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Reflection;

public class Program
{
    public static void Main(string[] args)
    {
        MiniFramework framework = new MiniFramework();
        framework.Register(new ReportController(new ReportService()));
        framework.HandleRequest("/report", "R-7");
        framework.HandleRequest("/report", "R-8");
    }
}

[AttributeUsage(AttributeTargets.Method)]
class GetMappingAttribute : Attribute
{
    public string Value { get; private set; }

    public GetMappingAttribute(string value)
    {
        Value = value;
    }
}

[AttributeUsage(AttributeTargets.Parameter)]
class RequestParamAttribute : Attribute
{
}

class Report
{
    private readonly string id;

    public Report(string id)
    {
        this.id = id;
    }

    public override string ToString()
    {
        return "report " + id;
    }
}

class ReportService
{
    public Report Generate(string id)
    {
        Console.WriteLine("Generating report " + id);
        return new Report(id);
    }
}

class ReportController
{
    private readonly ReportService reportService;

    public ReportController(ReportService reportService)
    {
        this.reportService = reportService;
    }

    [GetMapping("/report")]
    public Report HandleReport([RequestParam] string id)
    {
        return reportService.Generate(id);
    }
}

class MiniFramework
{
    private readonly Dictionary<string, MethodInfo> routes = new Dictionary<string, MethodInfo>();
    private object controller;

    public void Register(object controller)
    {
        this.controller = controller;
        foreach (MethodInfo method in controller.GetType().GetMethods())
        {
            GetMappingAttribute mapping = (GetMappingAttribute)Attribute.GetCustomAttribute(method, typeof(GetMappingAttribute));
            if (mapping != null)
            {
                routes[mapping.Value] = method;
                Console.WriteLine("Framework registered GET " + mapping.Value);
            }
        }
    }

    public void HandleRequest(string path, string id)
    {
        Console.WriteLine("Framework received GET " + path + "?id=" + id);
        object result = routes[path].Invoke(controller, new object[] { id });
        Console.WriteLine("Framework sends back " + result);
    }
}
```

**go**

```go
package main

import "fmt"

type Report struct {
	id string
}

func (r *Report) String() string {
	return "report " + r.id
}

type ReportService struct{}

func (s *ReportService) generate(id string) *Report {
	fmt.Println("Generating report " + id)
	return &Report{id: id}
}

type MiniFramework struct {
	routes map[string]func(id string) *Report
}

func newMiniFramework() *MiniFramework {
	return &MiniFramework{routes: map[string]func(id string) *Report{}}
}

func (f *MiniFramework) getMapping(path string, handler func(id string) *Report) {
	f.routes[path] = handler
	fmt.Println("Framework registered GET " + path)
}

func (f *MiniFramework) handleRequest(path string, id string) {
	fmt.Println("Framework received GET " + path + "?id=" + id)
	result := f.routes[path](id)
	fmt.Println("Framework sends back " + result.String())
}

type ReportController struct {
	reportService *ReportService
}

func (c *ReportController) handleReport(id string) *Report {
	return c.reportService.generate(id)
}

func main() {
	framework := newMiniFramework()
	controller := &ReportController{reportService: &ReportService{}}
	framework.getMapping("/report", controller.handleReport)
	framework.handleRequest("/report", "R-7")
	framework.handleRequest("/report", "R-8")
}
```

This is sometimes called the Hollywood Principle, do not call us, we will call you.

![The Hollywood Principle, a framework registers your handler function and later calls it once a request arrives, instead of your code calling itself](../images/inversion-of-control/1783512255584-787013842.png)

#### Why this still counts as IoC

Your handler function never decides when it runs, the framework does, based on incoming requests.

Control over timing and invocation has moved from your code to the framework, exactly the same shift seen with dependency injection, just applied to execution instead of object construction.

> 🧪 **Spotting the pattern everywhere**
> 
> Once you notice this shape, you start seeing it in test frameworks calling your test functions, UI frameworks calling your render functions, and job schedulers calling your task functions. All of them took away your control over when your own code runs.

## 5. Other Forms of IoC: Template Method

The Template Method pattern is another familiar example. A base class defines the overall algorithm, and subclasses fill in specific steps.

The base class is in control of the sequence, the subclass only supplies pieces, control over the overall flow has been inverted away from the subclass.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ReportPipeline pipeline = new SalesReportPipeline();
        pipeline.run();
    }
}

abstract class ReportPipeline {
    public final void run() {
        Object data = fetchData();     // subclass decides how
        Object shaped = transform(data); // subclass decides how
        deliver(shaped);               // subclass decides how
        // order is controlled by this base class, not the subclass
    }

    protected abstract Object fetchData();

    protected abstract Object transform(Object data);

    protected abstract void deliver(Object shaped);
}

class SalesReportPipeline extends ReportPipeline {
    @Override
    protected Object fetchData() {
        System.out.println("Step 1: fetching 3 sales rows");
        return Arrays.asList(100, 200, 300);
    }

    @Override
    @SuppressWarnings("unchecked")
    protected Object transform(Object data) {
        int total = 0;
        for (int amount : (List<Integer>) data) {
            total += amount;
        }
        System.out.println("Step 2: adding the rows up");
        return "Total sales: " + total;
    }

    @Override
    protected void deliver(Object shaped) {
        System.out.println("Step 3: delivering \"" + shaped + "\"");
    }
}
```

**python**

```python
class ReportPipeline:
    def run(self):
        data = self.fetch_data()      # subclass decides how
        shaped = self.transform(data) # subclass decides how
        self.deliver(shaped)          # subclass decides how
        # but the ORDER is controlled by the base class, not the subclass

    def fetch_data(self):
        raise NotImplementedError

    def transform(self, data):
        raise NotImplementedError

    def deliver(self, shaped):
        raise NotImplementedError


class SalesReportPipeline(ReportPipeline):
    def fetch_data(self):
        print("Step 1: fetching 3 sales rows")
        return [100, 200, 300]

    def transform(self, data):
        total = sum(data)
        print("Step 2: adding the rows up")
        return f"Total sales: {total}"

    def deliver(self, shaped):
        print(f"Step 3: delivering \"{shaped}\"")


def main():
    pipeline = SalesReportPipeline()
    pipeline.run()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class ReportPipeline {
public:
    virtual ~ReportPipeline() = default;

    void run() {                        // order is controlled by this base class, not the subclass
        auto data = fetchData();        // subclass decides how
        auto shaped = transform(data);  // subclass decides how
        deliver(shaped);                // subclass decides how
    }

protected:
    virtual vector<int> fetchData() = 0;
    virtual string transform(const vector<int>& data) = 0;
    virtual void deliver(const string& shaped) = 0;
};

class SalesReportPipeline : public ReportPipeline {
protected:
    vector<int> fetchData() override {
        cout << "Step 1: fetching 3 sales rows" << endl;
        return {100, 200, 300};
    }

    string transform(const vector<int>& data) override {
        int total = 0;
        for (int amount : data) {
            total += amount;
        }
        cout << "Step 2: adding the rows up" << endl;
        return "Total sales: " + to_string(total);
    }

    void deliver(const string& shaped) override {
        cout << "Step 3: delivering \"" << shaped << "\"" << endl;
    }
};

int main() {
    SalesReportPipeline salesPipeline;
    ReportPipeline& pipeline = salesPipeline;
    pipeline.run();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        ReportPipeline pipeline = new SalesReportPipeline();
        pipeline.Run();
    }
}

abstract class ReportPipeline
{
    public void Run()
    {
        object data = FetchData();
        object shaped = Transform(data);
        Deliver(shaped);
    }

    protected abstract object FetchData();

    protected abstract object Transform(object data);

    protected abstract void Deliver(object shaped);
}

class SalesReportPipeline : ReportPipeline
{
    protected override object FetchData()
    {
        Console.WriteLine("Step 1: fetching 3 sales rows");
        return new List<int> { 100, 200, 300 };
    }

    protected override object Transform(object data)
    {
        int total = 0;
        foreach (int amount in (List<int>)data)
        {
            total += amount;
        }
        Console.WriteLine("Step 2: adding the rows up");
        return "Total sales: " + total;
    }

    protected override void Deliver(object shaped)
    {
        Console.WriteLine("Step 3: delivering \"" + shaped + "\"");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type pipelineSteps interface {
	fetchData() interface{}
	transform(data interface{}) interface{}
	deliver(shaped interface{})
}

type ReportPipeline struct {
	steps pipelineSteps
}

func (p *ReportPipeline) run() {
	data := p.steps.fetchData()
	shaped := p.steps.transform(data)
	p.steps.deliver(shaped)
}

type SalesReportPipeline struct{}

func (s *SalesReportPipeline) fetchData() interface{} {
	fmt.Println("Step 1: fetching 3 sales rows")
	return []int{100, 200, 300}
}

func (s *SalesReportPipeline) transform(data interface{}) interface{} {
	total := 0
	for _, amount := range data.([]int) {
		total += amount
	}
	fmt.Println("Step 2: adding the rows up")
	return "Total sales: " + strconv.Itoa(total)
}

func (s *SalesReportPipeline) deliver(shaped interface{}) {
	fmt.Printf("Step 3: delivering \"%v\"\n", shaped)
}

func main() {
	pipeline := &ReportPipeline{steps: &SalesReportPipeline{}}
	pipeline.run()
}
```

The base class in Template Method is, in effect, a tiny framework, and the same Hollywood Principle applies, the subclass supplies pieces but never controls the sequence.

## 6. A Worked Before and After

![A class creating its own dependency internally on the left, versus the same class receiving that dependency handed in from outside on the right](../images/inversion-of-control/1783496146923-446323702.png)

Picture a notification service that used to build its own SmsClient internally.

Before the change, adding a second channel meant editing the class to add a second hardcoded client. After the change, the class accepts any object matching a simple send interface.

> 🧪 **The moment it paid off**
> 
> Six months in, the team needed to swap SMS for push notifications for a subset of users. Because the class received its sender from outside, this took one line at the call site. Nothing inside the class changed.

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationService service = new NotificationService();
        service.notify(new User("Asha", "+91 98765 43210"), "Your order has shipped");
    }
}

class User {
    private final String name;
    private final String phone;

    User(String name, String phone) {
        this.name = name;
        this.phone = phone;
    }

    public String getName() {
        return name;
    }

    public String getPhone() {
        return phone;
    }
}

class SmsClient {
    public void send(String phone, String message) {
        System.out.println("SMS to " + phone + ": " + message);
    }
}

// Before: control lives inside the class
class NotificationService {
    private final SmsClient sender = new SmsClient(); // hardcoded

    public void notify(User user, String message) {
        sender.send(user.getPhone(), message);
    }
}
```

**python**

```python
class User:
    def __init__(self, name, phone):
        self.name = name
        self.phone = phone


class SmsClient:
    def send(self, phone, message):
        print(f"SMS to {phone}: {message}")


# Before: control lives inside the class
class NotificationService:
    def __init__(self):
        self.sender = SmsClient()  # hardcoded

    def notify(self, user, message):
        self.sender.send(user.phone, message)


def main():
    service = NotificationService()
    service.notify(User("Asha", "+91 98765 43210"), "Your order has shipped")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class User {
private:
    string name;
    string phone;

public:
    User(string name, string phone) : name(name), phone(phone) {}
    string getName() const { return name; }
    string getPhone() const { return phone; }
};

class SmsClient {
public:
    void send(string phone, string message) {
        cout << "SMS to " << phone << ": " << message << endl;
    }
};

// Before: control lives inside the class
class NotificationService {
private:
    SmsClient sender; // hardcoded

public:
    void notify(User user, string message) {
        sender.send(user.getPhone(), message);
    }
};

int main() {
    NotificationService service;
    service.notify(User("Asha", "+91 98765 43210"), "Your order has shipped");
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
        NotificationService service = new NotificationService();
        service.Notify(new User("Asha", "+91 98765 43210"), "Your order has shipped");
    }
}

class User
{
    public string Name { get; private set; }
    public string Phone { get; private set; }

    public User(string name, string phone)
    {
        Name = name;
        Phone = phone;
    }
}

class SmsClient
{
    public void Send(string phone, string message)
    {
        Console.WriteLine("SMS to " + phone + ": " + message);
    }
}

class NotificationService
{
    private readonly SmsClient sender = new SmsClient();

    public void Notify(User user, string message)
    {
        sender.Send(user.Phone, message);
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	name  string
	phone string
}

func (u User) getName() string { return u.name }

func (u User) getPhone() string { return u.phone }

type SmsClient struct{}

func (c *SmsClient) send(phone string, message string) {
	fmt.Println("SMS to " + phone + ": " + message)
}

type NotificationService struct {
	sender *SmsClient
}

func newNotificationService() *NotificationService {
	return &NotificationService{sender: &SmsClient{}}
}

func (s *NotificationService) notify(user User, message string) {
	s.sender.send(user.getPhone(), message)
}

func main() {
	service := newNotificationService()
	service.notify(User{name: "Asha", phone: "+91 98765 43210"}, "Your order has shipped")
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User user = new User("Asha", "+91 98765 43210");

        NotificationService smsService = new NotificationService(new SmsClient());
        NotificationService pushService = new NotificationService(new PushClient());

        smsService.notify(user, "Your order has shipped");
        pushService.notify(user, "Your order has shipped");
    }
}

class User {
    private final String name;
    private final String phone;

    User(String name, String phone) {
        this.name = name;
        this.phone = phone;
    }

    public String getName() {
        return name;
    }

    public String getPhone() {
        return phone;
    }
}

interface Sender {
    void send(User user, String message);
}

class SmsClient implements Sender {
    public void send(User user, String message) {
        System.out.println("SMS to " + user.getPhone() + ": " + message);
    }
}

class PushClient implements Sender {
    public void send(User user, String message) {
        System.out.println("Push to " + user.getName() + "'s app: " + message);
    }
}

// After: control lives outside the class
class NotificationService {
    private final Sender sender;

    public NotificationService(Sender sender) { // handed in
        this.sender = sender;
    }

    public void notify(User user, String message) {
        sender.send(user, message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class User:
    def __init__(self, name, phone):
        self.name = name
        self.phone = phone


class Sender(ABC):
    @abstractmethod
    def send(self, user, message):
        pass


class SmsClient(Sender):
    def send(self, user, message):
        print(f"SMS to {user.phone}: {message}")


class PushClient(Sender):
    def send(self, user, message):
        print(f"Push to {user.name}'s app: {message}")


# After: control lives outside the class
class NotificationService:
    def __init__(self, sender):
        self.sender = sender  # handed in

    def notify(self, user, message):
        self.sender.send(user, message)


def main():
    user = User("Asha", "+91 98765 43210")

    sms_service = NotificationService(SmsClient())
    push_service = NotificationService(PushClient())

    sms_service.notify(user, "Your order has shipped")
    push_service.notify(user, "Your order has shipped")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class User {
private:
    string name;
    string phone;

public:
    User(string name, string phone) : name(name), phone(phone) {}
    string getName() const { return name; }
    string getPhone() const { return phone; }
};

class Sender {
public:
    virtual ~Sender() = default;
    virtual void send(User user, string message) = 0;
};

class SmsClient : public Sender {
public:
    void send(User user, string message) override {
        cout << "SMS to " << user.getPhone() << ": " << message << endl;
    }
};

class PushClient : public Sender {
public:
    void send(User user, string message) override {
        cout << "Push to " << user.getName() << "'s app: " << message << endl;
    }
};

// After: control lives outside the class
class NotificationService {
private:
    Sender* sender;

public:
    NotificationService(Sender* sender) : sender(sender) {} // handed in

    void notify(User user, string message) {
        sender->send(user, message);
    }
};

int main() {
    User user("Asha", "+91 98765 43210");

    SmsClient smsClient;
    PushClient pushClient;
    NotificationService smsService(&smsClient);
    NotificationService pushService(&pushClient);

    smsService.notify(user, "Your order has shipped");
    pushService.notify(user, "Your order has shipped");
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
        User user = new User("Asha", "+91 98765 43210");

        NotificationService smsService = new NotificationService(new SmsClient());
        NotificationService pushService = new NotificationService(new PushClient());

        smsService.Notify(user, "Your order has shipped");
        pushService.Notify(user, "Your order has shipped");
    }
}

class User
{
    public string Name { get; private set; }
    public string Phone { get; private set; }

    public User(string name, string phone)
    {
        Name = name;
        Phone = phone;
    }
}

interface Sender
{
    void Send(User user, string message);
}

class SmsClient : Sender
{
    public void Send(User user, string message)
    {
        Console.WriteLine("SMS to " + user.Phone + ": " + message);
    }
}

class PushClient : Sender
{
    public void Send(User user, string message)
    {
        Console.WriteLine("Push to " + user.Name + "'s app: " + message);
    }
}

class NotificationService
{
    private readonly Sender sender;

    public NotificationService(Sender sender)
    {
        this.sender = sender;
    }

    public void Notify(User user, string message)
    {
        sender.Send(user, message);
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	name  string
	phone string
}

func (u User) getName() string { return u.name }

func (u User) getPhone() string { return u.phone }

type Sender interface {
	send(user User, message string)
}

type SmsClient struct{}

func (c *SmsClient) send(user User, message string) {
	fmt.Println("SMS to " + user.getPhone() + ": " + message)
}

type PushClient struct{}

func (c *PushClient) send(user User, message string) {
	fmt.Println("Push to " + user.getName() + "'s app: " + message)
}

type NotificationService struct {
	sender Sender
}

func newNotificationService(sender Sender) *NotificationService {
	return &NotificationService{sender: sender}
}

func (s *NotificationService) notify(user User, message string) {
	s.sender.send(user, message)
}

func main() {
	user := User{name: "Asha", phone: "+91 98765 43210"}

	smsService := newNotificationService(&SmsClient{})
	pushService := newNotificationService(&PushClient{})

	smsService.notify(user, "Your order has shipped")
	pushService.notify(user, "Your order has shipped")
}
```

Same class, two completely different behaviors, chosen entirely at the call site rather than inside the class.

## 7. Benefits for Testing and Flexibility

**✅ Pros**

- A test can hand in a fake dependency instead of the real one
- Swapping an implementation never requires touching the class using it
- The class only depends on the shape of what it needs, not a specific concrete type

**❌ Cons**

- Something else now has to be responsible for constructing and wiring dependencies
- Tracing which concrete implementation actually gets used can take an extra step
- Overusing IoC for classes with only ever one dependency adds ceremony for no real benefit

That last point matters, IoC is a tool for managing real variation, not something to apply reflexively everywhere.

#### The wiring problem

As an application grows, someone has to decide, in one place, which concrete implementation gets handed to which class.

Small applications often do this by hand at startup. Larger applications reach for a dependency injection container or framework to automate the wiring.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Config config = new Config("smtp.example.com", "app-key-7");

        // Manual wiring at application startup, no framework needed
        Emailer emailer = new SmtpEmailer(config.getSmtp());
        ReportGenerator generator = new ReportGenerator(emailer);
        NotificationService notifier = new NotificationService(new PushClient(config.getPush()));

        generator.send(new Report("ops@example.com", "Daily sales: 42 orders"));
        notifier.notify(new User("Asha", "+91 98765 43210"), "Your order has shipped");
    }
}

class Config {
    private final String smtp;
    private final String push;

    Config(String smtp, String push) {
        this.smtp = smtp;
        this.push = push;
    }

    public String getSmtp() {
        return smtp;
    }

    public String getPush() {
        return push;
    }
}

class Report {
    private final String recipient;
    private final String body;

    Report(String recipient, String body) {
        this.recipient = recipient;
        this.body = body;
    }

    public String getRecipient() {
        return recipient;
    }

    public String getBody() {
        return body;
    }
}

class User {
    private final String name;
    private final String phone;

    User(String name, String phone) {
        this.name = name;
        this.phone = phone;
    }

    public String getName() {
        return name;
    }

    public String getPhone() {
        return phone;
    }
}

interface Emailer {
    void send(String to, String body);
}

class SmtpEmailer implements Emailer {
    private final String host;

    SmtpEmailer(String host) {
        this.host = host;
    }

    public void send(String to, String body) {
        System.out.println("SMTP email via " + host + " to " + to + ": " + body);
    }
}

interface Sender {
    void send(User user, String message);
}

class PushClient implements Sender {
    private final String apiKey;

    PushClient(String apiKey) {
        this.apiKey = apiKey;
    }

    public void send(User user, String message) {
        System.out.println("Push with key " + apiKey + " to " + user.getName() + ": " + message);
    }
}

class ReportGenerator {
    private final Emailer emailer;

    public ReportGenerator(Emailer emailer) {
        this.emailer = emailer;
    }

    public void send(Report report) {
        emailer.send(report.getRecipient(), report.getBody());
    }
}

class NotificationService {
    private final Sender sender;

    public NotificationService(Sender sender) {
        this.sender = sender;
    }

    public void notify(User user, String message) {
        sender.send(user, message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Config:
    def __init__(self, smtp, push):
        self.smtp = smtp
        self.push = push


class Report:
    def __init__(self, recipient, body):
        self.recipient = recipient
        self.body = body


class User:
    def __init__(self, name, phone):
        self.name = name
        self.phone = phone


class Emailer(ABC):
    @abstractmethod
    def send(self, to, body):
        pass


class SmtpEmailer(Emailer):
    def __init__(self, host):
        self.host = host

    def send(self, to, body):
        print(f"SMTP email via {self.host} to {to}: {body}")


class Sender(ABC):
    @abstractmethod
    def send(self, user, message):
        pass


class PushClient(Sender):
    def __init__(self, api_key):
        self.api_key = api_key

    def send(self, user, message):
        print(f"Push with key {self.api_key} to {user.name}: {message}")


class ReportGenerator:
    def __init__(self, emailer):
        self.emailer = emailer

    def send(self, report):
        self.emailer.send(report.recipient, report.body)


class NotificationService:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, user, message):
        self.sender.send(user, message)


def main():
    config = Config("smtp.example.com", "app-key-7")

    # Manual wiring at application startup, no framework needed
    emailer = SmtpEmailer(config.smtp)
    generator = ReportGenerator(emailer)
    notifier = NotificationService(PushClient(config.push))

    generator.send(Report("ops@example.com", "Daily sales: 42 orders"))
    notifier.notify(User("Asha", "+91 98765 43210"), "Your order has shipped")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Config {
private:
    string smtp;
    string push;

public:
    Config(string smtp, string push) : smtp(smtp), push(push) {}
    string getSmtp() const { return smtp; }
    string getPush() const { return push; }
};

class Report {
private:
    string recipient;
    string body;

public:
    Report(string recipient, string body) : recipient(recipient), body(body) {}
    string getRecipient() const { return recipient; }
    string getBody() const { return body; }
};

class User {
private:
    string name;
    string phone;

public:
    User(string name, string phone) : name(name), phone(phone) {}
    string getName() const { return name; }
    string getPhone() const { return phone; }
};

class Emailer {
public:
    virtual ~Emailer() = default;
    virtual void send(string to, string body) = 0;
};

class SmtpEmailer : public Emailer {
private:
    string host;

public:
    SmtpEmailer(string host) : host(host) {}

    void send(string to, string body) override {
        cout << "SMTP email via " << host << " to " << to << ": " << body << endl;
    }
};

class Sender {
public:
    virtual ~Sender() = default;
    virtual void send(User user, string message) = 0;
};

class PushClient : public Sender {
private:
    string apiKey;

public:
    PushClient(string apiKey) : apiKey(apiKey) {}

    void send(User user, string message) override {
        cout << "Push with key " << apiKey << " to " << user.getName() << ": " << message << endl;
    }
};

class ReportGenerator {
private:
    Emailer* emailer;

public:
    ReportGenerator(Emailer* emailer) : emailer(emailer) {}

    void send(Report report) {
        emailer->send(report.getRecipient(), report.getBody());
    }
};

class NotificationService {
private:
    Sender* sender;

public:
    NotificationService(Sender* sender) : sender(sender) {}

    void notify(User user, string message) {
        sender->send(user, message);
    }
};

int main() {
    Config config("smtp.example.com", "app-key-7");

    // Manual wiring at application startup, no framework needed
    Emailer* emailer = new SmtpEmailer(config.getSmtp());
    ReportGenerator generator(emailer);
    NotificationService notifier(new PushClient(config.getPush()));

    generator.send(Report("ops@example.com", "Daily sales: 42 orders"));
    notifier.notify(User("Asha", "+91 98765 43210"), "Your order has shipped");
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
        Config config = new Config("smtp.example.com", "app-key-7");

        Emailer emailer = new SmtpEmailer(config.Smtp);
        ReportGenerator generator = new ReportGenerator(emailer);
        NotificationService notifier = new NotificationService(new PushClient(config.Push));

        generator.Send(new Report("ops@example.com", "Daily sales: 42 orders"));
        notifier.Notify(new User("Asha", "+91 98765 43210"), "Your order has shipped");
    }
}

class Config
{
    public string Smtp { get; private set; }
    public string Push { get; private set; }

    public Config(string smtp, string push)
    {
        Smtp = smtp;
        Push = push;
    }
}

class Report
{
    public string Recipient { get; private set; }
    public string Body { get; private set; }

    public Report(string recipient, string body)
    {
        Recipient = recipient;
        Body = body;
    }
}

class User
{
    public string Name { get; private set; }
    public string Phone { get; private set; }

    public User(string name, string phone)
    {
        Name = name;
        Phone = phone;
    }
}

interface Emailer
{
    void Send(string to, string body);
}

class SmtpEmailer : Emailer
{
    private readonly string host;

    public SmtpEmailer(string host)
    {
        this.host = host;
    }

    public void Send(string to, string body)
    {
        Console.WriteLine("SMTP email via " + host + " to " + to + ": " + body);
    }
}

interface Sender
{
    void Send(User user, string message);
}

class PushClient : Sender
{
    private readonly string apiKey;

    public PushClient(string apiKey)
    {
        this.apiKey = apiKey;
    }

    public void Send(User user, string message)
    {
        Console.WriteLine("Push with key " + apiKey + " to " + user.Name + ": " + message);
    }
}

class ReportGenerator
{
    private readonly Emailer emailer;

    public ReportGenerator(Emailer emailer)
    {
        this.emailer = emailer;
    }

    public void Send(Report report)
    {
        emailer.Send(report.Recipient, report.Body);
    }
}

class NotificationService
{
    private readonly Sender sender;

    public NotificationService(Sender sender)
    {
        this.sender = sender;
    }

    public void Notify(User user, string message)
    {
        sender.Send(user, message);
    }
}
```

**go**

```go
package main

import "fmt"

type Config struct {
	smtp string
	push string
}

func (c Config) getSmtp() string { return c.smtp }

func (c Config) getPush() string { return c.push }

type Report struct {
	recipient string
	body      string
}

func (r Report) getRecipient() string { return r.recipient }

func (r Report) getBody() string { return r.body }

type User struct {
	name  string
	phone string
}

func (u User) getName() string { return u.name }

func (u User) getPhone() string { return u.phone }

type Emailer interface {
	send(to string, body string)
}

type SmtpEmailer struct {
	host string
}

func newSmtpEmailer(host string) *SmtpEmailer {
	return &SmtpEmailer{host: host}
}

func (e *SmtpEmailer) send(to string, body string) {
	fmt.Println("SMTP email via " + e.host + " to " + to + ": " + body)
}

type Sender interface {
	send(user User, message string)
}

type PushClient struct {
	apiKey string
}

func newPushClient(apiKey string) *PushClient {
	return &PushClient{apiKey: apiKey}
}

func (c *PushClient) send(user User, message string) {
	fmt.Println("Push with key " + c.apiKey + " to " + user.getName() + ": " + message)
}

type ReportGenerator struct {
	emailer Emailer
}

func newReportGenerator(emailer Emailer) *ReportGenerator {
	return &ReportGenerator{emailer: emailer}
}

func (g *ReportGenerator) send(report Report) {
	g.emailer.send(report.getRecipient(), report.getBody())
}

type NotificationService struct {
	sender Sender
}

func newNotificationService(sender Sender) *NotificationService {
	return &NotificationService{sender: sender}
}

func (s *NotificationService) notify(user User, message string) {
	s.sender.send(user, message)
}

func main() {
	config := Config{smtp: "smtp.example.com", push: "app-key-7"}

	var emailer Emailer = newSmtpEmailer(config.getSmtp())
	generator := newReportGenerator(emailer)
	notifier := newNotificationService(newPushClient(config.getPush()))

	generator.send(Report{recipient: "ops@example.com", body: "Daily sales: 42 orders"})
	notifier.notify(User{name: "Asha", phone: "+91 98765 43210"}, "Your order has shipped")
}
```

This single block of wiring code is often called the composition root, the one place in the application allowed to know about every concrete class.

![A composition root at application startup wiring several concrete implementations into the classes that consume them](../images/inversion-of-control/1783512257447-252012312.png)

## 7.5. IoC Containers, Briefly

Larger codebases often reach for a container, a library that reads annotations or configuration and wires dependencies together automatically.

#### What a container actually does

A container maintains a registry mapping an interface to a concrete implementation, and it constructs an entire dependency graph on request, handing every class its wired dependencies.

![An IoC container resolving a dependency graph, looking up and creating each needed dependency in turn before creating the object that depends on them](../images/inversion-of-control/1783512258970-431660402.png)

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.reflect.Constructor;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) throws Exception {
        Container container = new Container();
        container.scan(SmtpEmailer.class, ReportGenerator.class);

        System.out.println("Asking the container for a ReportGenerator");
        ReportGenerator generator = container.resolve(ReportGenerator.class);
        generator.send(new Report("ops@example.com", "Daily sales: 42 orders"));
    }
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
@interface Component {
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.CONSTRUCTOR)
@interface Autowired {
}

class Report {
    private final String recipient;
    private final String body;

    Report(String recipient, String body) {
        this.recipient = recipient;
        this.body = body;
    }

    public String getRecipient() {
        return recipient;
    }

    public String getBody() {
        return body;
    }
}

interface Emailer {
    void send(String to, String body);
}

@Component
class SmtpEmailer implements Emailer {
    public void send(String to, String body) {
        System.out.println("SMTP email to " + to + ": " + body);
    }
}

// Frameworks like Spring do this with annotations instead of manual registration
@Component
class ReportGenerator {
    private final Emailer emailer;

    @Autowired // the framework container resolves and injects this automatically
    public ReportGenerator(Emailer emailer) {
        this.emailer = emailer;
    }

    public void send(Report report) {
        emailer.send(report.getRecipient(), report.getBody());
    }
}

class Container {
    private final List<Class<?>> components = new ArrayList<>();

    public void scan(Class<?>... types) {
        for (Class<?> type : types) {
            if (type.isAnnotationPresent(Component.class)) {
                components.add(type);
            }
        }
    }

    public <T> T resolve(Class<T> type) throws Exception {
        Class<?> implementation = findImplementation(type);
        for (Constructor<?> constructor : implementation.getDeclaredConstructors()) {
            if (constructor.isAnnotationPresent(Autowired.class)) {
                Class<?>[] needs = constructor.getParameterTypes();
                Object[] args = new Object[needs.length];
                for (int i = 0; i < needs.length; i++) {
                    args[i] = resolve(needs[i]);
                }
                return type.cast(constructor.newInstance(args));
            }
        }
        return type.cast(implementation.getDeclaredConstructor().newInstance());
    }

    private Class<?> findImplementation(Class<?> type) {
        for (Class<?> component : components) {
            if (type.isAssignableFrom(component)) {
                return component;
            }
        }
        throw new IllegalStateException("No component for " + type.getSimpleName());
    }
}
```

**python**

```python
import inspect
import typing
from abc import ABC, abstractmethod


def component(cls):
    cls.is_component = True
    return cls


def autowired(init):
    init.is_autowired = True
    return init


class Report:
    def __init__(self, recipient, body):
        self.recipient = recipient
        self.body = body


class Emailer(ABC):
    @abstractmethod
    def send(self, to, body):
        pass


@component
class SmtpEmailer(Emailer):
    def send(self, to, body):
        print(f"SMTP email to {to}: {body}")


@component
class ReportGenerator:
    @autowired
    def __init__(self, emailer: Emailer):
        self.emailer = emailer

    def send(self, report):
        self.emailer.send(report.recipient, report.body)


# A simplified container concept
class Container:
    def __init__(self):
        self.components = []

    def scan(self, *types):
        for t in types:
            if t.__dict__.get("is_component", False):
                self.components.append(t)

    def resolve(self, type_):
        implementation = self.find_implementation(type_)
        init = implementation.__init__
        if getattr(init, "is_autowired", False):
            hints = typing.get_type_hints(init)
            names = [p for p in inspect.signature(init).parameters if p != "self"]
            return implementation(*[self.resolve(hints[name]) for name in names])
        return implementation()

    def find_implementation(self, type_):
        for c in self.components:
            if issubclass(c, type_):
                return c
        raise LookupError(f"No component for {type_.__name__}")


def main():
    container = Container()
    container.scan(SmtpEmailer, ReportGenerator)

    print("Asking the container for a ReportGenerator")
    generator = container.resolve(ReportGenerator)
    generator.send(Report("ops@example.com", "Daily sales: 42 orders"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <string>
using namespace std;

namespace di {
template <class I>
struct Binding {
    function<I*()> factory;

    template <class Impl>
    Binding<I> to() const {
        Binding<I> bound;
        bound.factory = []() -> I* { return new Impl(); };
        return bound;
    }
};

template <class I>
Binding<I> bind() {
    return Binding<I>();
}

template <class I>
class Injector;

template <class I>
struct Resolver {
    const Injector<I>* injector;
    operator I*() const { return injector->resolve(); }
};

template <class I>
class Injector {
private:
    Binding<I> binding;

public:
    explicit Injector(Binding<I> binding) : binding(binding) {}

    I* resolve() const { return binding.factory(); }

    template <class T>
    T create() const {
        return T(Resolver<I>{this});
    }
};

template <class I>
Injector<I> make_injector(Binding<I> binding) {
    return Injector<I>(binding);
}
}

class Report {
private:
    string recipient;
    string body;

public:
    Report(string recipient, string body) : recipient(recipient), body(body) {}
    string getRecipient() const { return recipient; }
    string getBody() const { return body; }
};

class Emailer {
public:
    virtual ~Emailer() = default;
    virtual void send(string to, string body) = 0;
};

class SmtpEmailer : public Emailer {
public:
    void send(string to, string body) override {
        cout << "SMTP email to " << to << ": " << body << endl;
    }
};

// Frameworks like Boost.DI do this with compile-time bindings instead of manual registration
class ReportGenerator {
private:
    Emailer* emailer;

public:
    ReportGenerator(Emailer* emailer) : emailer(emailer) {} // the framework container resolves and injects this automatically

    void send(Report report) {
        emailer->send(report.getRecipient(), report.getBody());
    }
};

int main() {
    auto injector = di::make_injector(di::bind<Emailer>().to<SmtpEmailer>());

    cout << "Asking the container for a ReportGenerator" << endl;
    auto generator = injector.create<ReportGenerator>();
    generator.send(Report("ops@example.com", "Daily sales: 42 orders"));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Reflection;

public class Program
{
    public static void Main(string[] args)
    {
        Container container = new Container();
        container.Scan(typeof(SmtpEmailer), typeof(ReportGenerator));

        Console.WriteLine("Asking the container for a ReportGenerator");
        ReportGenerator generator = container.Resolve<ReportGenerator>();
        generator.Send(new Report("ops@example.com", "Daily sales: 42 orders"));
    }
}

[AttributeUsage(AttributeTargets.Class)]
class ComponentAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Constructor)]
class AutowiredAttribute : Attribute
{
}

class Report
{
    public string Recipient { get; private set; }
    public string Body { get; private set; }

    public Report(string recipient, string body)
    {
        Recipient = recipient;
        Body = body;
    }
}

interface Emailer
{
    void Send(string to, string body);
}

[Component]
class SmtpEmailer : Emailer
{
    public void Send(string to, string body)
    {
        Console.WriteLine("SMTP email to " + to + ": " + body);
    }
}

[Component]
class ReportGenerator
{
    private readonly Emailer emailer;

    [Autowired]
    public ReportGenerator(Emailer emailer)
    {
        this.emailer = emailer;
    }

    public void Send(Report report)
    {
        emailer.Send(report.Recipient, report.Body);
    }
}

class Container
{
    private readonly List<Type> components = new List<Type>();

    public void Scan(params Type[] types)
    {
        foreach (Type type in types)
        {
            if (type.IsDefined(typeof(ComponentAttribute), false))
            {
                components.Add(type);
            }
        }
    }

    public T Resolve<T>()
    {
        return (T)Resolve(typeof(T));
    }

    private object Resolve(Type type)
    {
        Type implementation = FindImplementation(type);
        foreach (ConstructorInfo constructor in implementation.GetConstructors())
        {
            if (constructor.IsDefined(typeof(AutowiredAttribute), false))
            {
                ParameterInfo[] needs = constructor.GetParameters();
                object[] args = new object[needs.Length];
                for (int i = 0; i < needs.Length; i++)
                {
                    args[i] = Resolve(needs[i].ParameterType);
                }
                return constructor.Invoke(args);
            }
        }
        return Activator.CreateInstance(implementation);
    }

    private Type FindImplementation(Type type)
    {
        foreach (Type component in components)
        {
            if (type.IsAssignableFrom(component))
            {
                return component;
            }
        }
        throw new InvalidOperationException("No component for " + type.Name);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type Report struct {
	recipient string
	body      string
}

func (r Report) getRecipient() string { return r.recipient }

func (r Report) getBody() string { return r.body }

type Emailer interface {
	send(to string, body string)
}

type SmtpEmailer struct{}

func newSmtpEmailer() *SmtpEmailer {
	return &SmtpEmailer{}
}

func (e *SmtpEmailer) send(to string, body string) {
	fmt.Println("SMTP email to " + to + ": " + body)
}

type ReportGenerator struct {
	emailer Emailer
}

func newReportGenerator(emailer Emailer) *ReportGenerator {
	return &ReportGenerator{emailer: emailer}
}

func (g *ReportGenerator) send(report Report) {
	g.emailer.send(report.getRecipient(), report.getBody())
}

type Container struct {
	components []reflect.Value
}

func (c *Container) scan(constructors ...interface{}) {
	for _, constructor := range constructors {
		c.components = append(c.components, reflect.ValueOf(constructor))
	}
}

func (c *Container) resolve(t reflect.Type) reflect.Value {
	for _, constructor := range c.components {
		built := constructor.Type().Out(0)
		if built == t || (t.Kind() == reflect.Interface && built.Implements(t)) {
			args := make([]reflect.Value, constructor.Type().NumIn())
			for i := range args {
				args[i] = c.resolve(constructor.Type().In(i))
			}
			return constructor.Call(args)[0]
		}
	}
	panic("No component for " + t.String())
}

func main() {
	container := &Container{}
	container.scan(newSmtpEmailer, newReportGenerator)

	fmt.Println("Asking the container for a ReportGenerator")
	generator := container.resolve(reflect.TypeOf(&ReportGenerator{})).Interface().(*ReportGenerator)
	generator.send(Report{recipient: "ops@example.com", body: "Daily sales: 42 orders"})
}
```

A container is not required to practice IoC, the manual wiring shown earlier is just as valid. It simply automates the composition root once an application has many dependencies.

> **Do not reach for a container too early**
> 
> A small application with a handful of classes gets little benefit from a container and pays real complexity for it. Manual wiring is often the better starting point.

## 8. When Direct Control Is Actually Fine

A small utility class that will only ever use one implementation, and is unlikely to need a test double, does not gain much from inverting control.

Reach for IoC when a dependency is expensive, needs mocking in tests, or is likely to have more than one real implementation over the class's lifetime.

#### A small utility example

A helper class that formats a date string using the standard library rarely needs an injected dependency, there is exactly one sensible way to format a date.

**java**

```java
import java.time.LocalDate;

public class Main {
    public static void main(String[] args) {
        DateFormatter formatter = new DateFormatter();
        System.out.println("Order date: " + formatter.format(LocalDate.of(2026, 11, 29)));
    }
}

// Perfectly fine without any IoC, nothing here varies
class DateFormatter {
    public String format(LocalDate date) {
        return date.toString();
    }
}
```

**python**

```python
from datetime import date


# Perfectly fine without any IoC, nothing here varies
class DateFormatter:
    def format(self, date):
        return date.isoformat()[:10]


def main():
    formatter = DateFormatter()
    print(f"Order date: {formatter.format(date(2026, 11, 29))}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <ctime>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

// Perfectly fine without any IoC, nothing here varies
class DateFormatter {
public:
    string format(tm date) {
        ostringstream oss;
        oss << put_time(&date, "%Y-%m-%d");
        return oss.str();
    }
};

int main() {
    tm date = {};
    date.tm_year = 2026 - 1900;
    date.tm_mon = 11 - 1;
    date.tm_mday = 29;

    DateFormatter formatter;
    cout << "Order date: " << formatter.format(date) << endl;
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
        DateFormatter formatter = new DateFormatter();
        Console.WriteLine("Order date: " + formatter.Format(new DateTime(2026, 11, 29)));
    }
}

class DateFormatter
{
    public string Format(DateTime date)
    {
        return date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type DateFormatter struct{}

func (f DateFormatter) format(date time.Time) string {
	return date.Format("2006-01-02")
}

func main() {
	formatter := DateFormatter{}
	fmt.Println("Order date: " + formatter.format(time.Date(2026, time.November, 29, 0, 0, 0, 0, time.UTC)))
}
```

Adding an interface and an injected formatter here would only make the code harder to follow for zero practical gain.

#### The honest tradeoff

IoC trades a small amount of upfront structure for flexibility later. That trade is worth making exactly when the flexibility will actually be used.

---

## 9. Closing Thoughts

Inversion of Control is less a specific piece of code and more a habit of asking, who should really be deciding this, right here, right now.

Sometimes the honest answer is the class itself, and that is perfectly fine. Sometimes the honest answer is a caller, a framework, or a composition root, and that is where IoC earns its keep.

Recognizing which situation you are in, rather than reaching for IoC out of habit, is the actual skill this lesson is trying to build.

> Do not ask what this class needs to do. Ask who should be deciding how it does it.

- Notice when a class is deciding something that really belongs to its caller.
- Check whether a dependency genuinely varies before adding an interface for it.
- Keep the composition root as the one place allowed to know every concrete type.
- Reach for a container only once manual wiring genuinely becomes painful.

None of this is complicated once it clicks, it is simply a different default question to ask while writing a class.

Practice spotting it in code you already use daily, most frameworks you rely on are built entirely around this one idea.

The next lesson builds directly on this foundation.

#### A quick self check

Before adding an interface and injecting a dependency, ask whether this class genuinely has more than one plausible implementation, now or in the near future.

If the honest answer is no, a direct concrete dependency is simpler, easier to read, and loses nothing in practice.

1. Will this dependency plausibly have more than one implementation.
2. Does testing this class actually require swapping the real dependency out.
3. Is this class expensive or slow to construct in a way that matters for tests.

If at least one answer is yes, IoC earns its place. If all three are no, keep it simple.

> **Coming up next**
> 
> Dependency Injection, the specific technique used throughout this lesson, is covered in more depth as its own topic in this module, including different ways to wire dependencies together at startup.
