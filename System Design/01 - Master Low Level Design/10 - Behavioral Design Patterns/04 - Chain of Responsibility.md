# Chain of Responsibility

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/chain-of-responsibility

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245813628-5d7b7e7a.png

Have you ever called customer support**?

You call the helpline. The first agent picks up they can solve basic issues. If your issue is too complex, they escalate it to a senior agent. If the senior agent cannot handle it either, it goes to a specialist team.

Each person in the chain tries to handle your request. If they can't they pass it along. You never know who will ultimately solve your problem, and you don't need to.

This is exactly what the **Chain of Responsibility Pattern** does.

Without the pattern:

**java**

```java
public class Main {
    public static void main(String[] args) {
        SupportDesk desk = new SupportDesk();
        desk.handleRequest(new Request("Password reset", SupportDesk.BASIC));
        desk.handleRequest(new Request("Billing dispute", SupportDesk.SENIOR));
        desk.handleRequest(new Request("Server outage", SupportDesk.SPECIALIST));
    }
}

class Request {
    private String issue;
    private int level;

    public Request(String issue, int level) {
        this.issue = issue;
        this.level = level;
    }

    public String getIssue() {
        return issue;
    }

    public int getLevel() {
        return level;
    }
}

class Agent {
    private String name;

    public Agent(String name) {
        this.name = name;
    }

    public void handle(Request request) {
        System.out.println(name + " handled: " + request.getIssue());
    }
}

class SupportDesk {
    static final int BASIC = 1;
    static final int SENIOR = 2;
    static final int SPECIALIST = 3;

    private Agent basicAgent = new Agent("Basic agent");
    private Agent seniorAgent = new Agent("Senior agent");
    private Agent specialist = new Agent("Specialist");

    public void handleRequest(Request request) {
        if (request.getLevel() == BASIC) {
            basicAgent.handle(request);
        } else if (request.getLevel() == SENIOR) {
            seniorAgent.handle(request);
        } else if (request.getLevel() == SPECIALIST) {
            specialist.handle(request);
        }
    }
}
```

**python**

```python
class Request:
    def __init__(self, issue, level):
        self._issue = issue
        self._level = level

    def getIssue(self):
        return self._issue

    def getLevel(self):
        return self._level


class Agent:
    def __init__(self, name):
        self._name = name

    def handle(self, request):
        print(self._name + " handled: " + request.getIssue())


class SupportDesk:
    BASIC = 1
    SENIOR = 2
    SPECIALIST = 3

    def __init__(self):
        self.basicAgent = Agent("Basic agent")
        self.seniorAgent = Agent("Senior agent")
        self.specialist = Agent("Specialist")

    def handleRequest(self, request):
        if request.getLevel() == self.BASIC:
            self.basicAgent.handle(request)
        elif request.getLevel() == self.SENIOR:
            self.seniorAgent.handle(request)
        elif request.getLevel() == self.SPECIALIST:
            self.specialist.handle(request)


def main():
    desk = SupportDesk()
    desk.handleRequest(Request("Password reset", SupportDesk.BASIC))
    desk.handleRequest(Request("Billing dispute", SupportDesk.SENIOR))
    desk.handleRequest(Request("Server outage", SupportDesk.SPECIALIST))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Request {
private:
    string issue;
    int level;

public:
    Request(string issue, int level) {
        this->issue = issue;
        this->level = level;
    }

    string getIssue() {
        return issue;
    }

    int getLevel() {
        return level;
    }
};

class Agent {
private:
    string name;

public:
    Agent(string name) {
        this->name = name;
    }

    void handle(Request request) {
        cout << name << " handled: " << request.getIssue() << endl;
    }
};

class SupportDesk {
public:
    static const int BASIC = 1;
    static const int SENIOR = 2;
    static const int SPECIALIST = 3;

private:
    Agent basicAgent = Agent("Basic agent");
    Agent seniorAgent = Agent("Senior agent");
    Agent specialist = Agent("Specialist");

public:
    void handleRequest(Request request) {
        if (request.getLevel() == BASIC) {
            basicAgent.handle(request);
        } else if (request.getLevel() == SENIOR) {
            seniorAgent.handle(request);
        } else if (request.getLevel() == SPECIALIST) {
            specialist.handle(request);
        }
    }
};

int main() {
    SupportDesk desk;
    desk.handleRequest(Request("Password reset", SupportDesk::BASIC));
    desk.handleRequest(Request("Billing dispute", SupportDesk::SENIOR));
    desk.handleRequest(Request("Server outage", SupportDesk::SPECIALIST));
    return 0;
}
```

**go**

```go
package main

import "fmt"

const (
	BASIC      = 1
	SENIOR     = 2
	SPECIALIST = 3
)

type Request struct {
	issue string
	level int
}

func NewRequest(issue string, level int) *Request {
	return &Request{issue: issue, level: level}
}

func (r *Request) getIssue() string {
	return r.issue
}

func (r *Request) getLevel() int {
	return r.level
}

type Agent struct {
	name string
}

func (a *Agent) handle(request *Request) {
	fmt.Println(a.name + " handled: " + request.getIssue())
}

type SupportDesk struct {
	basicAgent  *Agent
	seniorAgent *Agent
	specialist  *Agent
}

func NewSupportDesk() *SupportDesk {
	return &SupportDesk{
		basicAgent:  &Agent{name: "Basic agent"},
		seniorAgent: &Agent{name: "Senior agent"},
		specialist:  &Agent{name: "Specialist"},
	}
}

func (d *SupportDesk) handleRequest(request *Request) {
	if request.getLevel() == BASIC {
		d.basicAgent.handle(request)
	} else if request.getLevel() == SENIOR {
		d.seniorAgent.handle(request)
	} else if request.getLevel() == SPECIALIST {
		d.specialist.handle(request)
	}
}

func main() {
	desk := NewSupportDesk()
	desk.handleRequest(NewRequest("Password reset", BASIC))
	desk.handleRequest(NewRequest("Billing dispute", SENIOR))
	desk.handleRequest(NewRequest("Server outage", SPECIALIST))
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        SupportDesk desk = new SupportDesk();
        desk.HandleRequest(new Request("Password reset", SupportDesk.BASIC));
        desk.HandleRequest(new Request("Billing dispute", SupportDesk.SENIOR));
        desk.HandleRequest(new Request("Server outage", SupportDesk.SPECIALIST));
    }
}

class Request
{
    private string issue;
    private int level;

    public Request(string issue, int level)
    {
        this.issue = issue;
        this.level = level;
    }

    public string GetIssue()
    {
        return issue;
    }

    public int GetLevel()
    {
        return level;
    }
}

class Agent
{
    private string name;

    public Agent(string name)
    {
        this.name = name;
    }

    public void Handle(Request request)
    {
        Console.WriteLine(name + " handled: " + request.GetIssue());
    }
}

class SupportDesk
{
    public const int BASIC = 1;
    public const int SENIOR = 2;
    public const int SPECIALIST = 3;

    private Agent basicAgent = new Agent("Basic agent");
    private Agent seniorAgent = new Agent("Senior agent");
    private Agent specialist = new Agent("Specialist");

    public void HandleRequest(Request request)
    {
        if (request.GetLevel() == BASIC)
        {
            basicAgent.Handle(request);
        }
        else if (request.GetLevel() == SENIOR)
        {
            seniorAgent.Handle(request);
        }
        else if (request.GetLevel() == SPECIALIST)
        {
            specialist.Handle(request);
        }
    }
}
```

The sender has to know every possible handler. Add a new handler and you crack open this method again. Remove one and you risk breaking the whole chain.

With **Chain of Responsibility**:

**java**

```java
public class Main {
    public static void main(String[] args) {
        SupportHandler basicAgent = new BasicAgent();
        SupportHandler seniorAgent = new SeniorAgent();
        SupportHandler specialist = new Specialist();
        Request request = new Request("Server outage", 3);

        // Each handler decides: handle it or pass it on
        basicAgent.setNext(seniorAgent).setNext(specialist);

        // Sender just fires the request
        basicAgent.handle(request);
    }
}

class Request {
    private String issue;
    private int level;

    public Request(String issue, int level) {
        this.issue = issue;
        this.level = level;
    }

    public String getIssue() {
        return issue;
    }

    public int getLevel() {
        return level;
    }
}

abstract class SupportHandler {
    private SupportHandler next;

    public SupportHandler setNext(SupportHandler next) {
        this.next = next;
        return next;
    }

    public abstract void handle(Request request);

    protected void passOn(Request request) {
        if (next != null) {
            next.handle(request);
        } else {
            System.out.println("Nobody could handle: " + request.getIssue());
        }
    }
}

class BasicAgent extends SupportHandler {
    @Override
    public void handle(Request request) {
        if (request.getLevel() <= 1) {
            System.out.println("BasicAgent handled: " + request.getIssue());
        } else {
            System.out.println("BasicAgent: too complex, passing it on");
            passOn(request);
        }
    }
}

class SeniorAgent extends SupportHandler {
    @Override
    public void handle(Request request) {
        if (request.getLevel() <= 2) {
            System.out.println("SeniorAgent handled: " + request.getIssue());
        } else {
            System.out.println("SeniorAgent: too complex, passing it on");
            passOn(request);
        }
    }
}

class Specialist extends SupportHandler {
    @Override
    public void handle(Request request) {
        if (request.getLevel() <= 3) {
            System.out.println("Specialist handled: " + request.getIssue());
        } else {
            passOn(request);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Request:
    def __init__(self, issue, level):
        self._issue = issue
        self._level = level

    def getIssue(self):
        return self._issue

    def getLevel(self):
        return self._level


class SupportHandler(ABC):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler

    @abstractmethod
    def handle(self, request):
        pass

    def passOn(self, request):
        if self._next is not None:
            self._next.handle(request)
        else:
            print("Nobody could handle: " + request.getIssue())


class BasicAgent(SupportHandler):
    def handle(self, request):
        if request.getLevel() <= 1:
            print("BasicAgent handled: " + request.getIssue())
        else:
            print("BasicAgent: too complex, passing it on")
            self.passOn(request)


class SeniorAgent(SupportHandler):
    def handle(self, request):
        if request.getLevel() <= 2:
            print("SeniorAgent handled: " + request.getIssue())
        else:
            print("SeniorAgent: too complex, passing it on")
            self.passOn(request)


class Specialist(SupportHandler):
    def handle(self, request):
        if request.getLevel() <= 3:
            print("Specialist handled: " + request.getIssue())
        else:
            self.passOn(request)


def main():
    basicAgent = BasicAgent()
    seniorAgent = SeniorAgent()
    specialist = Specialist()
    request = Request("Server outage", 3)

    # Each handler decides: handle it or pass it on
    basicAgent.setNext(seniorAgent).setNext(specialist)

    # Sender just fires the request
    basicAgent.handle(request)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Request {
private:
    string issue;
    int level;

public:
    Request(string issue, int level) {
        this->issue = issue;
        this->level = level;
    }

    string getIssue() {
        return issue;
    }

    int getLevel() {
        return level;
    }
};

class SupportHandler {
private:
    SupportHandler* next = nullptr;

public:
    SupportHandler* setNext(SupportHandler* next) {
        this->next = next;
        return next;
    }

    virtual void handle(Request request) = 0;
    virtual ~SupportHandler() {}

protected:
    void passOn(Request request) {
        if (next != nullptr) {
            next->handle(request);
        } else {
            cout << "Nobody could handle: " << request.getIssue() << endl;
        }
    }
};

class BasicAgent : public SupportHandler {
public:
    void handle(Request request) override {
        if (request.getLevel() <= 1) {
            cout << "BasicAgent handled: " << request.getIssue() << endl;
        } else {
            cout << "BasicAgent: too complex, passing it on" << endl;
            passOn(request);
        }
    }
};

class SeniorAgent : public SupportHandler {
public:
    void handle(Request request) override {
        if (request.getLevel() <= 2) {
            cout << "SeniorAgent handled: " << request.getIssue() << endl;
        } else {
            cout << "SeniorAgent: too complex, passing it on" << endl;
            passOn(request);
        }
    }
};

class Specialist : public SupportHandler {
public:
    void handle(Request request) override {
        if (request.getLevel() <= 3) {
            cout << "Specialist handled: " << request.getIssue() << endl;
        } else {
            passOn(request);
        }
    }
};

int main() {
    BasicAgent basic;
    SeniorAgent senior;
    Specialist expert;
    SupportHandler* basicAgent = &basic;
    SupportHandler* seniorAgent = &senior;
    SupportHandler* specialist = &expert;
    Request request("Server outage", 3);

    // Each handler decides: handle it or pass it on
    basicAgent->setNext(seniorAgent)->setNext(specialist);

    // Sender just fires the request
    basicAgent->handle(request);
    return 0;
}
```

**go**

```go
package main

import "fmt"

type Request struct {
	issue string
	level int
}

func NewRequest(issue string, level int) *Request {
	return &Request{issue: issue, level: level}
}

func (r *Request) getIssue() string {
	return r.issue
}

func (r *Request) getLevel() int {
	return r.level
}

type SupportHandler interface {
	setNext(next SupportHandler) SupportHandler
	handle(request *Request)
}

type BaseSupportHandler struct {
	next SupportHandler
}

func (b *BaseSupportHandler) setNext(next SupportHandler) SupportHandler {
	b.next = next
	return next
}

func (b *BaseSupportHandler) passOn(request *Request) {
	if b.next != nil {
		b.next.handle(request)
	} else {
		fmt.Println("Nobody could handle: " + request.getIssue())
	}
}

type BasicAgent struct {
	BaseSupportHandler
}

func (h *BasicAgent) handle(request *Request) {
	if request.getLevel() <= 1 {
		fmt.Println("BasicAgent handled: " + request.getIssue())
	} else {
		fmt.Println("BasicAgent: too complex, passing it on")
		h.passOn(request)
	}
}

type SeniorAgent struct {
	BaseSupportHandler
}

func (h *SeniorAgent) handle(request *Request) {
	if request.getLevel() <= 2 {
		fmt.Println("SeniorAgent handled: " + request.getIssue())
	} else {
		fmt.Println("SeniorAgent: too complex, passing it on")
		h.passOn(request)
	}
}

type Specialist struct {
	BaseSupportHandler
}

func (h *Specialist) handle(request *Request) {
	if request.getLevel() <= 3 {
		fmt.Println("Specialist handled: " + request.getIssue())
	} else {
		h.passOn(request)
	}
}

func main() {
	var basicAgent SupportHandler = &BasicAgent{}
	var seniorAgent SupportHandler = &SeniorAgent{}
	var specialist SupportHandler = &Specialist{}
	request := NewRequest("Server outage", 3)

	// Each handler decides: handle it or pass it on
	basicAgent.setNext(seniorAgent).setNext(specialist)

	// Sender just fires the request
	basicAgent.handle(request)
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        SupportHandler basicAgent = new BasicAgent();
        SupportHandler seniorAgent = new SeniorAgent();
        SupportHandler specialist = new Specialist();
        Request request = new Request("Server outage", 3);

        // Each handler decides: handle it or pass it on
        basicAgent.SetNext(seniorAgent).SetNext(specialist);

        // Sender just fires the request
        basicAgent.Handle(request);
    }
}

class Request
{
    private string issue;
    private int level;

    public Request(string issue, int level)
    {
        this.issue = issue;
        this.level = level;
    }

    public string GetIssue()
    {
        return issue;
    }

    public int GetLevel()
    {
        return level;
    }
}

abstract class SupportHandler
{
    private SupportHandler next;

    public SupportHandler SetNext(SupportHandler next)
    {
        this.next = next;
        return next;
    }

    public abstract void Handle(Request request);

    protected void PassOn(Request request)
    {
        if (next != null)
        {
            next.Handle(request);
        }
        else
        {
            Console.WriteLine("Nobody could handle: " + request.GetIssue());
        }
    }
}

class BasicAgent : SupportHandler
{
    public override void Handle(Request request)
    {
        if (request.GetLevel() <= 1)
        {
            Console.WriteLine("BasicAgent handled: " + request.GetIssue());
        }
        else
        {
            Console.WriteLine("BasicAgent: too complex, passing it on");
            PassOn(request);
        }
    }
}

class SeniorAgent : SupportHandler
{
    public override void Handle(Request request)
    {
        if (request.GetLevel() <= 2)
        {
            Console.WriteLine("SeniorAgent handled: " + request.GetIssue());
        }
        else
        {
            Console.WriteLine("SeniorAgent: too complex, passing it on");
            PassOn(request);
        }
    }
}

class Specialist : SupportHandler
{
    public override void Handle(Request request)
    {
        if (request.GetLevel() <= 3)
        {
            Console.WriteLine("Specialist handled: " + request.GetIssue());
        }
        else
        {
            PassOn(request);
        }
    }
}
```

The sender only knows the first handler. Each handler knows the next one. The request flows down the chain until someone handles it.

It is useful when:

- Multiple handlers could potentially process a request.
- You want to add, remove, or reorder handlers without touching the client.
- You want each handler focused on one responsibility only.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Processing Loan Applications

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245813739-1de7ab62.png

Let's say you are building a loan approval system for a bank. Every loan application must pass through several checks before it gets approved.

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        System.out.println("Applicant: " + app.applicantName);
        System.out.println("Credit score: " + app.creditScore);
        System.out.println("Monthly income: $" + app.monthlyIncome);
        System.out.println("Loan amount: $" + app.loanAmount);
        System.out.println("Existing debt: " + app.hasExistingDebt);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}
```

**python**

```python
class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


def main():
    app = LoanApplication(
        "Alice", 720, 8000, 150000, False)
    print("Applicant: " + app.applicantName)
    print("Credit score: " + str(app.creditScore))
    print("Monthly income: $" + str(app.monthlyIncome))
    print("Loan amount: $" + str(app.loanAmount))
    print("Existing debt: " + str(app.hasExistingDebt).lower())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    char buf[64];
    if (value == floor(value)) {
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) {
            break;
        }
    }
    return buf;
}

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

int main() {
    LoanApplication app(
        "Alice", 720, 8000, 150000, false);
    cout << "Applicant: " << app.applicantName << endl;
    cout << "Credit score: " << app.creditScore << endl;
    cout << "Monthly income: $" << formatDouble(app.monthlyIncome) << endl;
    cout << "Loan amount: $" << formatDouble(app.loanAmount) << endl;
    cout << "Existing debt: " << (app.hasExistingDebt ? "true" : "false") << endl;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

func main() {
	app := NewLoanApplication(
		"Alice", 720, 8000, 150000, false)
	fmt.Println("Applicant: " + app.applicantName)
	fmt.Println("Credit score: " + strconv.Itoa(app.creditScore))
	fmt.Println("Monthly income: $" + formatDouble(app.monthlyIncome))
	fmt.Println("Loan amount: $" + formatDouble(app.loanAmount))
	fmt.Println("Existing debt: " + strconv.FormatBool(app.hasExistingDebt))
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
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        Console.WriteLine("Applicant: " + app.ApplicantName);
        Console.WriteLine("Credit score: " + app.CreditScore);
        Console.WriteLine("Monthly income: $" + NumberText.Format(app.MonthlyIncome));
        Console.WriteLine("Loan amount: $" + NumberText.Format(app.LoanAmount));
        Console.WriteLine("Existing debt: " + (app.HasExistingDebt ? "true" : "false"));
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

static class NumberText
{
    public static string Format(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("F1", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}
```

Before a loan gets approved, it must pass through these checks:

1. **Credit Score Check** Is the applicant's credit score above the minimum threshold?
2. **Income Check** Does the applicant earn enough to repay the loan?
3. **Debt Check** Does the applicant have existing unpaid debt?
4. **Loan Amount Check** Is the requested amount within the approved limit?

---

##### The Naive Approach

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false
        );
        LoanProcessor processor = new LoanProcessor();
        processor.process(app);
    }
}

class LoanProcessor {
    public void process(LoanApplication app) {

        if (app.creditScore < 650) {
            System.out.println("Rejected: Credit score too low. Score: " + app.creditScore);
            return;
        }

        if (app.monthlyIncome < app.loanAmount / 36) {
            System.out.println("Rejected: Insufficient monthly income.");
            return;
        }

        if (app.hasExistingDebt) {
            System.out.println("Rejected: Applicant has existing unpaid debt.");
            return;
        }

        if (app.loanAmount > 500000) {
            System.out.println("Rejected: Loan amount exceeds approved limit.");
            return;
        }

        System.out.println("Loan APPROVED for " + app.applicantName);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}
```

**python**

```python
class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanProcessor:
    def process(self, app):

        if app.creditScore < 650:
            print("Rejected: Credit score too low. Score: " + str(app.creditScore))
            return

        if app.monthlyIncome < app.loanAmount / 36:
            print("Rejected: Insufficient monthly income.")
            return

        if app.hasExistingDebt:
            print("Rejected: Applicant has existing unpaid debt.")
            return

        if app.loanAmount > 500000:
            print("Rejected: Loan amount exceeds approved limit.")
            return

        print("Loan APPROVED for " + app.applicantName)


def main():
    app = LoanApplication(
        "Alice", 720, 8000, 150000, False
    )
    processor = LoanProcessor()
    processor.process(app)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanProcessor {
public:
    void process(LoanApplication app) {

        if (app.creditScore < 650) {
            cout << "Rejected: Credit score too low. Score: " << app.creditScore << endl;
            return;
        }

        if (app.monthlyIncome < app.loanAmount / 36) {
            cout << "Rejected: Insufficient monthly income." << endl;
            return;
        }

        if (app.hasExistingDebt) {
            cout << "Rejected: Applicant has existing unpaid debt." << endl;
            return;
        }

        if (app.loanAmount > 500000) {
            cout << "Rejected: Loan amount exceeds approved limit." << endl;
            return;
        }

        cout << "Loan APPROVED for " << app.applicantName << endl;
    }
};

int main() {
    LoanApplication app(
        "Alice", 720, 8000, 150000, false
    );
    LoanProcessor processor;
    processor.process(app);
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanProcessor struct{}

func (p *LoanProcessor) process(app *LoanApplication) {

	if app.creditScore < 650 {
		fmt.Println("Rejected: Credit score too low. Score: " + strconv.Itoa(app.creditScore))
		return
	}

	if app.monthlyIncome < app.loanAmount/36 {
		fmt.Println("Rejected: Insufficient monthly income.")
		return
	}

	if app.hasExistingDebt {
		fmt.Println("Rejected: Applicant has existing unpaid debt.")
		return
	}

	if app.loanAmount > 500000 {
		fmt.Println("Rejected: Loan amount exceeds approved limit.")
		return
	}

	fmt.Println("Loan APPROVED for " + app.applicantName)
}

func main() {
	app := NewLoanApplication(
		"Alice", 720, 8000, 150000, false,
	)
	processor := &LoanProcessor{}
	processor.process(app)
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false
        );
        LoanProcessor processor = new LoanProcessor();
        processor.Process(app);
    }
}

class LoanProcessor
{
    public void Process(LoanApplication app)
    {

        if (app.CreditScore < 650)
        {
            Console.WriteLine("Rejected: Credit score too low. Score: " + app.CreditScore);
            return;
        }

        if (app.MonthlyIncome < app.LoanAmount / 36)
        {
            Console.WriteLine("Rejected: Insufficient monthly income.");
            return;
        }

        if (app.HasExistingDebt)
        {
            Console.WriteLine("Rejected: Applicant has existing unpaid debt.");
            return;
        }

        if (app.LoanAmount > 500000)
        {
            Console.WriteLine("Rejected: Loan amount exceeds approved limit.");
            return;
        }

        Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}
```

---

#### Why This Breaks Down

**1. Violates Open/Closed Principle** Every new check employment verification, age check, collateral check means opening `LoanProcessor` and adding more `if` blocks. The class is never stable.

**2. Poor Separation of Concerns** Credit scoring logic, income logic, debt logic, and amount logic are all crammed into one method. Each check has nothing to do with the others yet they all live together. Testing one means dealing with all.

**3. No Reusability** What if a mortgage application needs the same credit score check? Or a car loan needs the same income check? You copy the code or create awkward shared utility methods.

**4. Inflexible Configuration** Want to skip the debt check for premium customers? Or make the loan amount limit configurable per branch? You add more `if` statements inside an already tangled method.

**5. No Clear Rejection Reason** When a loan is rejected it is hard to trace exactly which rule caused it especially as the number of checks grows.

#### What We Really Need

- Break each check into its own isolated handler.
- Let each handler decide approve and pass it on, or reject and stop.
- Allow new checks to be added, removed, or reordered without touching existing code.
- Keep each check clean, focused, and independently testable.

This is exactly what the **Chain of Responsibility Pattern** provides.

---

## 2. Understanding Chain of Responsibility Pattern

The Chain of Responsibility Pattern allows a request to be passed along a chain of handlers. Each handler can either:

- Handle the request and **stop** the chain
- **Pass** it to the next handler
- Handle the request and **then** pass it along

This decouples the sender from the receivers giving you the flexibility to compose chains dynamically, reuse logic, and avoid rigid conditional blocks.

---

> **Note**
> 
> **Real-World Analogy**
> 
> Think about a loan application at a bank.
> 
> You submit your application at the front desk. The clerk does a basic document check. If documents are fine, it moves to the credit department. The credit officer checks your score. If that passes, it goes to the income verification team. If that clears, a senior manager does the final approval.
> 
> You the applicant just submit at the start. The application flows through the chain until someone approves or rejects it. You never deal with each department individually.
> 
> The Chain of Responsibility Pattern works exactly the same way the client sends a request to the first handler, and it flows through the chain until one handler stops it or it reaches the end.

**Class Diagram**

![image.png](../images/chain-of-responsibility/1778245814277-a614e4de.png)

---

#### The Three Participants

**Handler Interface `LoanHandler`** Declares the common interface for all handlers. Defines `setNext()` to link handlers together and `handle()` to process a request. Every handler in the chain is treated uniformly the client never knows which concrete handler it is talking to.

**Abstract Base Handler `BaseLoanHandler`** Holds the reference to the next handler and provides the `forward()` method that concrete handlers call to pass the request along. This avoids repeating the chaining logic in every concrete handler.

**Concrete Handlers `CreditScoreHandler`, `IncomeHandler`, `DebtCheckHandler`, `LoanAmountHandler`** Each implements one check. Decides whether to reject the application and stop the chain, or call `forward()` to pass it to the next handler. Each handler is completely independent and knows nothing about the others.

**Client** Builds the chain by linking handlers with `setNext()` and sends the application to the first handler. Completely unaware of which handler ultimately approves or rejects it.

---

## 3. How It Works

The Chain of Responsibility workflow follows a clear delegation sequence:

![image.png](../images/chain-of-responsibility/1778245814646-cfda02a2.png)

**Step 1** The client creates concrete handler objects `CreditScoreHandler`, `IncomeHandler`, `DebtCheckHandler`, `LoanAmountHandler`.

**Step 2** The client links them using `setNext()`, forming the chain in the desired order.

**Step 3** The client sends the loan application to the first handler `CreditScoreHandler`.

**Step 4** Each handler runs its check. If the application passes, it calls `forward()` to push it to the next handler. If it fails, the handler rejects it and the chain stops immediately.

**Step 5** This continues until a handler rejects the application or it clears all checks and gets approved at the end.

---

## 4. Implementing Chain of Responsibility

Let's refactor our monolithic `LoanProcessor` into a clean, extensible chain of modular handlers.

---

#### Step 1: Define the Handler Interface

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoanHandler handler = new CreditScoreHandler();
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        handler.handle(app);
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}

class CreditScoreHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.creditScore < 650) {
            System.out.println("CreditScoreHandler: REJECTED. " +
                               "Score " + app.creditScore + " is below minimum 650.");
            return;
        }
        System.out.println("CreditScoreHandler: PASSED. Score " + app.creditScore);
        forward(app);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class CreditScoreHandler(BaseLoanHandler):
    def handle(self, app):
        if app.creditScore < 650:
            print("CreditScoreHandler: REJECTED. "
                  + "Score " + str(app.creditScore) + " is below minimum 650.")
            return
        print("CreditScoreHandler: PASSED. Score " + str(app.creditScore))
        self.forward(app)


def main():
    handler = CreditScoreHandler()
    app = LoanApplication(
        "Alice", 720, 8000, 150000, False)
    handler.handle(app)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class CreditScoreHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.creditScore < 650) {
            cout << "CreditScoreHandler: REJECTED. "
                 << "Score " << app.creditScore << " is below minimum 650." << endl;
            return;
        }
        cout << "CreditScoreHandler: PASSED. Score " << app.creditScore << endl;
        forward(app);
    }
};

int main() {
    LoanHandler* handler = new CreditScoreHandler();
    LoanApplication app(
        "Alice", 720, 8000, 150000, false);
    handler->handle(app);
    delete handler;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

type CreditScoreHandler struct {
	BaseLoanHandler
}

func (h *CreditScoreHandler) handle(app *LoanApplication) {
	if app.creditScore < 650 {
		fmt.Println("CreditScoreHandler: REJECTED. " +
			"Score " + strconv.Itoa(app.creditScore) + " is below minimum 650.")
		return
	}
	fmt.Println("CreditScoreHandler: PASSED. Score " + strconv.Itoa(app.creditScore))
	h.forward(app)
}

func main() {
	var handler LoanHandler = &CreditScoreHandler{}
	app := NewLoanApplication(
		"Alice", 720, 8000, 150000, false)
	handler.handle(app)
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        LoanHandler handler = new CreditScoreHandler();
        LoanApplication app = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        handler.Handle(app);
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}

class CreditScoreHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.CreditScore < 650)
        {
            Console.WriteLine("CreditScoreHandler: REJECTED. " +
                              "Score " + app.CreditScore + " is below minimum 650.");
            return;
        }
        Console.WriteLine("CreditScoreHandler: PASSED. Score " + app.CreditScore);
        Forward(app);
    }
}
```

#### Step 2: Create the Abstract Base Handler

To avoid duplicating the `setNext()` and forwarding logic in every handler, we define an abstract base class. Concrete handlers only need to implement their specific check.

**java**

```java
public class Main {
    public static void main(String[] args) {
        BaseLoanHandler creditCheck = new CreditScoreHandler();
        BaseLoanHandler incomeCheck = new IncomeHandler();
        creditCheck.setNext(incomeCheck);
        creditCheck.handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
    }
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

class CreditScoreHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.creditScore < 650) {
            System.out.println("CreditScoreHandler: REJECTED. " +
                               "Score " + app.creditScore + " is below minimum 650.");
            return;
        }
        System.out.println("CreditScoreHandler: PASSED. Score " + app.creditScore);
        forward(app);
    }
}

class IncomeHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            System.out.println("IncomeHandler: REJECTED. " +
                               "Monthly income $" + app.monthlyIncome +
                               " insufficient. Required: $" + required);
            return;
        }
        System.out.println("IncomeHandler: PASSED. Income sufficient.");
        forward(app);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class CreditScoreHandler(BaseLoanHandler):
    def handle(self, app):
        if app.creditScore < 650:
            print("CreditScoreHandler: REJECTED. "
                  + "Score " + str(app.creditScore) + " is below minimum 650.")
            return
        print("CreditScoreHandler: PASSED. Score " + str(app.creditScore))
        self.forward(app)


class IncomeHandler(BaseLoanHandler):
    def handle(self, app):
        required = app.loanAmount / 36
        if app.monthlyIncome < required:
            print("IncomeHandler: REJECTED. "
                  + "Monthly income $" + str(app.monthlyIncome)
                  + " insufficient. Required: $" + str(required))
            return
        print("IncomeHandler: PASSED. Income sufficient.")
        self.forward(app)


def main():
    creditCheck = CreditScoreHandler()
    incomeCheck = IncomeHandler()
    creditCheck.setNext(incomeCheck)
    creditCheck.handle(LoanApplication(
        "Alice", 720, 8000, 150000, False))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    char buf[64];
    if (value == floor(value)) {
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) {
            break;
        }
    }
    return buf;
}

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class CreditScoreHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.creditScore < 650) {
            cout << "CreditScoreHandler: REJECTED. "
                 << "Score " << app.creditScore << " is below minimum 650." << endl;
            return;
        }
        cout << "CreditScoreHandler: PASSED. Score " << app.creditScore << endl;
        forward(app);
    }
};

class IncomeHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            cout << "IncomeHandler: REJECTED. "
                 << "Monthly income $" << formatDouble(app.monthlyIncome)
                 << " insufficient. Required: $" << formatDouble(required) << endl;
            return;
        }
        cout << "IncomeHandler: PASSED. Income sufficient." << endl;
        forward(app);
    }
};

int main() {
    BaseLoanHandler* creditCheck = new CreditScoreHandler();
    BaseLoanHandler* incomeCheck = new IncomeHandler();
    creditCheck->setNext(incomeCheck);
    creditCheck->handle(LoanApplication(
        "Alice", 720, 8000, 150000, false));
    delete creditCheck;
    delete incomeCheck;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type CreditScoreHandler struct {
	BaseLoanHandler
}

func (h *CreditScoreHandler) handle(app *LoanApplication) {
	if app.creditScore < 650 {
		fmt.Println("CreditScoreHandler: REJECTED. " +
			"Score " + strconv.Itoa(app.creditScore) + " is below minimum 650.")
		return
	}
	fmt.Println("CreditScoreHandler: PASSED. Score " + strconv.Itoa(app.creditScore))
	h.forward(app)
}

type IncomeHandler struct {
	BaseLoanHandler
}

func (h *IncomeHandler) handle(app *LoanApplication) {
	required := app.loanAmount / 36
	if app.monthlyIncome < required {
		fmt.Println("IncomeHandler: REJECTED. " +
			"Monthly income $" + formatDouble(app.monthlyIncome) +
			" insufficient. Required: $" + formatDouble(required))
		return
	}
	fmt.Println("IncomeHandler: PASSED. Income sufficient.")
	h.forward(app)
}

func main() {
	var creditCheck LoanHandler = &CreditScoreHandler{}
	var incomeCheck LoanHandler = &IncomeHandler{}
	creditCheck.setNext(incomeCheck)
	creditCheck.handle(NewLoanApplication(
		"Alice", 720, 8000, 150000, false))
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
        BaseLoanHandler creditCheck = new CreditScoreHandler();
        BaseLoanHandler incomeCheck = new IncomeHandler();
        creditCheck.SetNext(incomeCheck);
        creditCheck.Handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
    }
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

class CreditScoreHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.CreditScore < 650)
        {
            Console.WriteLine("CreditScoreHandler: REJECTED. " +
                              "Score " + app.CreditScore + " is below minimum 650.");
            return;
        }
        Console.WriteLine("CreditScoreHandler: PASSED. Score " + app.CreditScore);
        Forward(app);
    }
}

class IncomeHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        double required = app.LoanAmount / 36;
        if (app.MonthlyIncome < required)
        {
            Console.WriteLine("IncomeHandler: REJECTED. " +
                              "Monthly income $" + NumberText.Format(app.MonthlyIncome) +
                              " insufficient. Required: $" + NumberText.Format(required));
            return;
        }
        Console.WriteLine("IncomeHandler: PASSED. Income sufficient.");
        Forward(app);
    }
}

static class NumberText
{
    public static string Format(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("F1", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}
```

Every concrete handler focuses solely on its own check and calls `forward()` to continue the chain.

---

#### Step 3: Create Concrete Handlers

**CreditScoreHandler**

**java**

```java
public class Main {
    public static void main(String[] args) {
        CreditScoreHandler handler = new CreditScoreHandler();
        handler.handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.handle(new LoanApplication(
            "Bob", 580, 6000, 100000, false));
    }
}

class CreditScoreHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.creditScore < 650) {
            System.out.println("CreditScoreHandler: REJECTED. " +
                               "Score " + app.creditScore + " is below minimum 650.");
            return;
        }
        System.out.println("CreditScoreHandler: PASSED. Score " + app.creditScore);
        forward(app);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class CreditScoreHandler(BaseLoanHandler):
    def handle(self, app):
        if app.creditScore < 650:
            print("CreditScoreHandler: REJECTED. "
                  + "Score " + str(app.creditScore) + " is below minimum 650.")
            return
        print("CreditScoreHandler: PASSED. Score " + str(app.creditScore))
        self.forward(app)


def main():
    handler = CreditScoreHandler()
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, False))
    handler.handle(LoanApplication(
        "Bob", 580, 6000, 100000, False))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class CreditScoreHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.creditScore < 650) {
            cout << "CreditScoreHandler: REJECTED. "
                 << "Score " << app.creditScore << " is below minimum 650." << endl;
            return;
        }
        cout << "CreditScoreHandler: PASSED. Score " << app.creditScore << endl;
        forward(app);
    }
};

int main() {
    CreditScoreHandler handler;
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, false));
    handler.handle(LoanApplication(
        "Bob", 580, 6000, 100000, false));
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type CreditScoreHandler struct {
	BaseLoanHandler
}

func (h *CreditScoreHandler) handle(app *LoanApplication) {
	if app.creditScore < 650 {
		fmt.Println("CreditScoreHandler: REJECTED. " +
			"Score " + strconv.Itoa(app.creditScore) + " is below minimum 650.")
		return
	}
	fmt.Println("CreditScoreHandler: PASSED. Score " + strconv.Itoa(app.creditScore))
	h.forward(app)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

func main() {
	handler := &CreditScoreHandler{}
	handler.handle(NewLoanApplication(
		"Alice", 720, 8000, 150000, false))
	handler.handle(NewLoanApplication(
		"Bob", 580, 6000, 100000, false))
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        CreditScoreHandler handler = new CreditScoreHandler();
        handler.Handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.Handle(new LoanApplication(
            "Bob", 580, 6000, 100000, false));
    }
}

class CreditScoreHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.CreditScore < 650)
        {
            Console.WriteLine("CreditScoreHandler: REJECTED. " +
                              "Score " + app.CreditScore + " is below minimum 650.");
            return;
        }
        Console.WriteLine("CreditScoreHandler: PASSED. Score " + app.CreditScore);
        Forward(app);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}
```

**IncomeHandler**

**java**

```java
public class Main {
    public static void main(String[] args) {
        IncomeHandler handler = new IncomeHandler();
        handler.handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.handle(new LoanApplication(
            "Eve", 700, 3000, 180000, false));
    }
}

class IncomeHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            System.out.println("IncomeHandler: REJECTED. " +
                               "Monthly income $" + app.monthlyIncome +
                               " insufficient. Required: $" + required);
            return;
        }
        System.out.println("IncomeHandler: PASSED. Income sufficient.");
        forward(app);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class IncomeHandler(BaseLoanHandler):
    def handle(self, app):
        required = app.loanAmount / 36
        if app.monthlyIncome < required:
            print("IncomeHandler: REJECTED. "
                  + "Monthly income $" + str(app.monthlyIncome)
                  + " insufficient. Required: $" + str(required))
            return
        print("IncomeHandler: PASSED. Income sufficient.")
        self.forward(app)


def main():
    handler = IncomeHandler()
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, False))
    handler.handle(LoanApplication(
        "Eve", 700, 3000, 180000, False))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    char buf[64];
    if (value == floor(value)) {
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) {
            break;
        }
    }
    return buf;
}

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class IncomeHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            cout << "IncomeHandler: REJECTED. "
                 << "Monthly income $" << formatDouble(app.monthlyIncome)
                 << " insufficient. Required: $" << formatDouble(required) << endl;
            return;
        }
        cout << "IncomeHandler: PASSED. Income sufficient." << endl;
        forward(app);
    }
};

int main() {
    IncomeHandler handler;
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, false));
    handler.handle(LoanApplication(
        "Eve", 700, 3000, 180000, false));
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

type IncomeHandler struct {
	BaseLoanHandler
}

func (h *IncomeHandler) handle(app *LoanApplication) {
	required := app.loanAmount / 36
	if app.monthlyIncome < required {
		fmt.Println("IncomeHandler: REJECTED. " +
			"Monthly income $" + formatDouble(app.monthlyIncome) +
			" insufficient. Required: $" + formatDouble(required))
		return
	}
	fmt.Println("IncomeHandler: PASSED. Income sufficient.")
	h.forward(app)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

func main() {
	handler := &IncomeHandler{}
	handler.handle(NewLoanApplication(
		"Alice", 720, 8000, 150000, false))
	handler.handle(NewLoanApplication(
		"Eve", 700, 3000, 180000, false))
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
        IncomeHandler handler = new IncomeHandler();
        handler.Handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.Handle(new LoanApplication(
            "Eve", 700, 3000, 180000, false));
    }
}

class IncomeHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        double required = app.LoanAmount / 36;
        if (app.MonthlyIncome < required)
        {
            Console.WriteLine("IncomeHandler: REJECTED. " +
                              "Monthly income $" + NumberText.Format(app.MonthlyIncome) +
                              " insufficient. Required: $" + NumberText.Format(required));
            return;
        }
        Console.WriteLine("IncomeHandler: PASSED. Income sufficient.");
        Forward(app);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}

static class NumberText
{
    public static string Format(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("F1", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}
```

**IncomeHandler**

**java**

```java
public class Main {
    public static void main(String[] args) {
        DebtCheckHandler handler = new DebtCheckHandler();
        handler.handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.handle(new LoanApplication(
            "Carol", 700, 9000, 200000, true));
    }
}

class DebtCheckHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.hasExistingDebt) {
            System.out.println("DebtCheckHandler: REJECTED. " +
                               "Applicant has existing unpaid debt.");
            return;
        }
        System.out.println("DebtCheckHandler: PASSED. No existing debt.");
        forward(app);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class DebtCheckHandler(BaseLoanHandler):
    def handle(self, app):
        if app.hasExistingDebt:
            print("DebtCheckHandler: REJECTED. "
                  + "Applicant has existing unpaid debt.")
            return
        print("DebtCheckHandler: PASSED. No existing debt.")
        self.forward(app)


def main():
    handler = DebtCheckHandler()
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, False))
    handler.handle(LoanApplication(
        "Carol", 700, 9000, 200000, True))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class DebtCheckHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.hasExistingDebt) {
            cout << "DebtCheckHandler: REJECTED. "
                 << "Applicant has existing unpaid debt." << endl;
            return;
        }
        cout << "DebtCheckHandler: PASSED. No existing debt." << endl;
        forward(app);
    }
};

int main() {
    DebtCheckHandler handler;
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, false));
    handler.handle(LoanApplication(
        "Carol", 700, 9000, 200000, true));
    return 0;
}
```

**go**

```go
package main

import "fmt"

type DebtCheckHandler struct {
	BaseLoanHandler
}

func (h *DebtCheckHandler) handle(app *LoanApplication) {
	if app.hasExistingDebt {
		fmt.Println("DebtCheckHandler: REJECTED. " +
			"Applicant has existing unpaid debt.")
		return
	}
	fmt.Println("DebtCheckHandler: PASSED. No existing debt.")
	h.forward(app)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

func main() {
	handler := &DebtCheckHandler{}
	handler.handle(NewLoanApplication(
		"Alice", 720, 8000, 150000, false))
	handler.handle(NewLoanApplication(
		"Carol", 700, 9000, 200000, true))
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        DebtCheckHandler handler = new DebtCheckHandler();
        handler.Handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.Handle(new LoanApplication(
            "Carol", 700, 9000, 200000, true));
    }
}

class DebtCheckHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.HasExistingDebt)
        {
            Console.WriteLine("DebtCheckHandler: REJECTED. " +
                              "Applicant has existing unpaid debt.");
            return;
        }
        Console.WriteLine("DebtCheckHandler: PASSED. No existing debt.");
        Forward(app);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}
```

**LoanAmountHandler**

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoanAmountHandler handler = new LoanAmountHandler();
        handler.handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.handle(new LoanApplication(
            "Dave", 780, 20000, 600000, false));
    }
}

class LoanAmountHandler extends BaseLoanHandler {
    private static final double MAX_LOAN = 500000;

    @Override
    public void handle(LoanApplication app) {
        if (app.loanAmount > MAX_LOAN) {
            System.out.println("LoanAmountHandler: REJECTED. " +
                               "Loan $" + app.loanAmount +
                               " exceeds maximum limit $" + MAX_LOAN);
            return;
        }
        System.out.println("LoanAmountHandler: PASSED. Amount within limit.");
        forward(app);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class LoanAmountHandler(BaseLoanHandler):
    MAX_LOAN = 500000.0

    def handle(self, app):
        if app.loanAmount > self.MAX_LOAN:
            print("LoanAmountHandler: REJECTED. "
                  + "Loan $" + str(app.loanAmount)
                  + " exceeds maximum limit $" + str(self.MAX_LOAN))
            return
        print("LoanAmountHandler: PASSED. Amount within limit.")
        self.forward(app)


def main():
    handler = LoanAmountHandler()
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, False))
    handler.handle(LoanApplication(
        "Dave", 780, 20000, 600000, False))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    char buf[64];
    if (value == floor(value)) {
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) {
            break;
        }
    }
    return buf;
}

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class LoanAmountHandler : public BaseLoanHandler {
private:
    static constexpr double MAX_LOAN = 500000;

public:
    void handle(LoanApplication app) override {
        if (app.loanAmount > MAX_LOAN) {
            cout << "LoanAmountHandler: REJECTED. "
                 << "Loan $" << formatDouble(app.loanAmount)
                 << " exceeds maximum limit $" << formatDouble(MAX_LOAN) << endl;
            return;
        }
        cout << "LoanAmountHandler: PASSED. Amount within limit." << endl;
        forward(app);
    }
};

int main() {
    LoanAmountHandler handler;
    handler.handle(LoanApplication(
        "Alice", 720, 8000, 150000, false));
    handler.handle(LoanApplication(
        "Dave", 780, 20000, 600000, false));
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

const maxLoan float64 = 500000

type LoanAmountHandler struct {
	BaseLoanHandler
}

func (h *LoanAmountHandler) handle(app *LoanApplication) {
	if app.loanAmount > maxLoan {
		fmt.Println("LoanAmountHandler: REJECTED. " +
			"Loan $" + formatDouble(app.loanAmount) +
			" exceeds maximum limit $" + formatDouble(maxLoan))
		return
	}
	fmt.Println("LoanAmountHandler: PASSED. Amount within limit.")
	h.forward(app)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

func main() {
	handler := &LoanAmountHandler{}
	handler.handle(NewLoanApplication(
		"Alice", 720, 8000, 150000, false))
	handler.handle(NewLoanApplication(
		"Dave", 780, 20000, 600000, false))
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
        LoanAmountHandler handler = new LoanAmountHandler();
        handler.Handle(new LoanApplication(
            "Alice", 720, 8000, 150000, false));
        handler.Handle(new LoanApplication(
            "Dave", 780, 20000, 600000, false));
    }
}

class LoanAmountHandler : BaseLoanHandler
{
    private const double MaxLoan = 500000;

    public override void Handle(LoanApplication app)
    {
        if (app.LoanAmount > MaxLoan)
        {
            Console.WriteLine("LoanAmountHandler: REJECTED. " +
                              "Loan $" + NumberText.Format(app.LoanAmount) +
                              " exceeds maximum limit $" + NumberText.Format(MaxLoan));
            return;
        }
        Console.WriteLine("LoanAmountHandler: PASSED. Amount within limit.");
        Forward(app);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}

static class NumberText
{
    public static string Format(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("F1", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}
```

#### Step 4: Assemble the Chain in Client Code

**java**

```java
public class Main {
    public static void main(String[] args) {

        // Create handlers
        BaseLoanHandler creditCheck  = new CreditScoreHandler();
        BaseLoanHandler incomeCheck  = new IncomeHandler();
        BaseLoanHandler debtCheck    = new DebtCheckHandler();
        BaseLoanHandler amountCheck  = new LoanAmountHandler();

        // Build the chain fluently
        creditCheck
            .setNext(incomeCheck)
            .setNext(debtCheck)
            .setNext(amountCheck);

        // Valid application
        System.out.println("--- Application 1: Alice ---");
        LoanApplication app1 = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        creditCheck.handle(app1);

        // Low credit score
        System.out.println("\n--- Application 2: Bob ---");
        LoanApplication app2 = new LoanApplication(
            "Bob", 580, 6000, 100000, false);
        creditCheck.handle(app2);

        // Has existing debt
        System.out.println("\n--- Application 3: Carol ---");
        LoanApplication app3 = new LoanApplication(
            "Carol", 700, 9000, 200000, true);
        creditCheck.handle(app3);

        // Loan amount too high
        System.out.println("\n--- Application 4: Dave ---");
        LoanApplication app4 = new LoanApplication(
            "Dave", 780, 20000, 600000, false);
        creditCheck.handle(app4);
    }
}

class LoanApplication {
    public String applicantName;
    public int creditScore;
    public double monthlyIncome;
    public double loanAmount;
    public boolean hasExistingDebt;

    public LoanApplication(String name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           boolean hasExistingDebt) {
        this.applicantName   = name;
        this.creditScore     = creditScore;
        this.monthlyIncome   = monthlyIncome;
        this.loanAmount      = loanAmount;
        this.hasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler {
    LoanHandler setNext(LoanHandler next);
    void handle(LoanApplication app);
}

abstract class BaseLoanHandler implements LoanHandler {
    private LoanHandler next;

    @Override
    public LoanHandler setNext(LoanHandler next) {
        this.next = next;
        return next; // enables fluent chaining
    }

    protected void forward(LoanApplication app) {
        if (next != null) {
            next.handle(app);
        } else {
            System.out.println("Loan APPROVED for " + app.applicantName);
        }
    }
}

class CreditScoreHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.creditScore < 650) {
            System.out.println("CreditScoreHandler: REJECTED. " +
                               "Score " + app.creditScore + " is below minimum 650.");
            return;
        }
        System.out.println("CreditScoreHandler: PASSED. Score " + app.creditScore);
        forward(app);
    }
}

class IncomeHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            System.out.println("IncomeHandler: REJECTED. " +
                               "Monthly income $" + app.monthlyIncome +
                               " insufficient. Required: $" + required);
            return;
        }
        System.out.println("IncomeHandler: PASSED. Income sufficient.");
        forward(app);
    }
}

class DebtCheckHandler extends BaseLoanHandler {
    @Override
    public void handle(LoanApplication app) {
        if (app.hasExistingDebt) {
            System.out.println("DebtCheckHandler: REJECTED. " +
                               "Applicant has existing unpaid debt.");
            return;
        }
        System.out.println("DebtCheckHandler: PASSED. No existing debt.");
        forward(app);
    }
}

class LoanAmountHandler extends BaseLoanHandler {
    private static final double MAX_LOAN = 500000;

    @Override
    public void handle(LoanApplication app) {
        if (app.loanAmount > MAX_LOAN) {
            System.out.println("LoanAmountHandler: REJECTED. " +
                               "Loan $" + app.loanAmount +
                               " exceeds maximum limit $" + MAX_LOAN);
            return;
        }
        System.out.println("LoanAmountHandler: PASSED. Amount within limit.");
        forward(app);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class LoanApplication:
    def __init__(self, name, creditScore, monthlyIncome, loanAmount, hasExistingDebt):
        self.applicantName = name
        self.creditScore = creditScore
        self.monthlyIncome = float(monthlyIncome)
        self.loanAmount = float(loanAmount)
        self.hasExistingDebt = hasExistingDebt


class LoanHandler(ABC):
    @abstractmethod
    def setNext(self, next_handler):
        pass

    @abstractmethod
    def handle(self, app):
        pass


class BaseLoanHandler(LoanHandler):
    def __init__(self):
        self._next = None

    def setNext(self, next_handler):
        self._next = next_handler
        return next_handler  # enables fluent chaining

    def forward(self, app):
        if self._next is not None:
            self._next.handle(app)
        else:
            print("Loan APPROVED for " + app.applicantName)


class CreditScoreHandler(BaseLoanHandler):
    def handle(self, app):
        if app.creditScore < 650:
            print("CreditScoreHandler: REJECTED. "
                  + "Score " + str(app.creditScore) + " is below minimum 650.")
            return
        print("CreditScoreHandler: PASSED. Score " + str(app.creditScore))
        self.forward(app)


class IncomeHandler(BaseLoanHandler):
    def handle(self, app):
        required = app.loanAmount / 36
        if app.monthlyIncome < required:
            print("IncomeHandler: REJECTED. "
                  + "Monthly income $" + str(app.monthlyIncome)
                  + " insufficient. Required: $" + str(required))
            return
        print("IncomeHandler: PASSED. Income sufficient.")
        self.forward(app)


class DebtCheckHandler(BaseLoanHandler):
    def handle(self, app):
        if app.hasExistingDebt:
            print("DebtCheckHandler: REJECTED. "
                  + "Applicant has existing unpaid debt.")
            return
        print("DebtCheckHandler: PASSED. No existing debt.")
        self.forward(app)


class LoanAmountHandler(BaseLoanHandler):
    MAX_LOAN = 500000.0

    def handle(self, app):
        if app.loanAmount > self.MAX_LOAN:
            print("LoanAmountHandler: REJECTED. "
                  + "Loan $" + str(app.loanAmount)
                  + " exceeds maximum limit $" + str(self.MAX_LOAN))
            return
        print("LoanAmountHandler: PASSED. Amount within limit.")
        self.forward(app)


def main():

    # Create handlers
    creditCheck = CreditScoreHandler()
    incomeCheck = IncomeHandler()
    debtCheck = DebtCheckHandler()
    amountCheck = LoanAmountHandler()

    # Build the chain fluently
    (creditCheck
        .setNext(incomeCheck)
        .setNext(debtCheck)
        .setNext(amountCheck))

    # Valid application
    print("--- Application 1: Alice ---")
    app1 = LoanApplication(
        "Alice", 720, 8000, 150000, False)
    creditCheck.handle(app1)

    # Low credit score
    print("\n--- Application 2: Bob ---")
    app2 = LoanApplication(
        "Bob", 580, 6000, 100000, False)
    creditCheck.handle(app2)

    # Has existing debt
    print("\n--- Application 3: Carol ---")
    app3 = LoanApplication(
        "Carol", 700, 9000, 200000, True)
    creditCheck.handle(app3)

    # Loan amount too high
    print("\n--- Application 4: Dave ---")
    app4 = LoanApplication(
        "Dave", 780, 20000, 600000, False)
    creditCheck.handle(app4)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cmath>
#include <cstdio>
#include <cstdlib>
using namespace std;

string formatDouble(double value) {
    char buf[64];
    if (value == floor(value)) {
        snprintf(buf, sizeof(buf), "%.1f", value);
        return buf;
    }
    for (int precision = 1; precision <= 17; precision++) {
        snprintf(buf, sizeof(buf), "%.*g", precision, value);
        if (strtod(buf, nullptr) == value) {
            break;
        }
    }
    return buf;
}

class LoanApplication {
public:
    string applicantName;
    int creditScore;
    double monthlyIncome;
    double loanAmount;
    bool hasExistingDebt;

    LoanApplication(string name, int creditScore,
                     double monthlyIncome, double loanAmount,
                     bool hasExistingDebt) {
        this->applicantName   = name;
        this->creditScore     = creditScore;
        this->monthlyIncome   = monthlyIncome;
        this->loanAmount      = loanAmount;
        this->hasExistingDebt = hasExistingDebt;
    }
};

class LoanHandler {
public:
    virtual LoanHandler* setNext(LoanHandler* next) = 0;
    virtual void handle(LoanApplication app) = 0;
    virtual ~LoanHandler() {}
};

class BaseLoanHandler : public LoanHandler {
private:
    LoanHandler* next = nullptr;

public:
    LoanHandler* setNext(LoanHandler* next) override {
        this->next = next;
        return next; // enables fluent chaining
    }

protected:
    void forward(LoanApplication app) {
        if (next != nullptr) {
            next->handle(app);
        } else {
            cout << "Loan APPROVED for " << app.applicantName << endl;
        }
    }
};

class CreditScoreHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.creditScore < 650) {
            cout << "CreditScoreHandler: REJECTED. "
                 << "Score " << app.creditScore << " is below minimum 650." << endl;
            return;
        }
        cout << "CreditScoreHandler: PASSED. Score " << app.creditScore << endl;
        forward(app);
    }
};

class IncomeHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        double required = app.loanAmount / 36;
        if (app.monthlyIncome < required) {
            cout << "IncomeHandler: REJECTED. "
                 << "Monthly income $" << formatDouble(app.monthlyIncome)
                 << " insufficient. Required: $" << formatDouble(required) << endl;
            return;
        }
        cout << "IncomeHandler: PASSED. Income sufficient." << endl;
        forward(app);
    }
};

class DebtCheckHandler : public BaseLoanHandler {
public:
    void handle(LoanApplication app) override {
        if (app.hasExistingDebt) {
            cout << "DebtCheckHandler: REJECTED. "
                 << "Applicant has existing unpaid debt." << endl;
            return;
        }
        cout << "DebtCheckHandler: PASSED. No existing debt." << endl;
        forward(app);
    }
};

class LoanAmountHandler : public BaseLoanHandler {
private:
    static constexpr double MAX_LOAN = 500000;

public:
    void handle(LoanApplication app) override {
        if (app.loanAmount > MAX_LOAN) {
            cout << "LoanAmountHandler: REJECTED. "
                 << "Loan $" << formatDouble(app.loanAmount)
                 << " exceeds maximum limit $" << formatDouble(MAX_LOAN) << endl;
            return;
        }
        cout << "LoanAmountHandler: PASSED. Amount within limit." << endl;
        forward(app);
    }
};

int main() {

    // Create handlers
    BaseLoanHandler* creditCheck = new CreditScoreHandler();
    BaseLoanHandler* incomeCheck = new IncomeHandler();
    BaseLoanHandler* debtCheck   = new DebtCheckHandler();
    BaseLoanHandler* amountCheck = new LoanAmountHandler();

    // Build the chain fluently
    creditCheck
        ->setNext(incomeCheck)
        ->setNext(debtCheck)
        ->setNext(amountCheck);

    // Valid application
    cout << "--- Application 1: Alice ---" << endl;
    LoanApplication app1(
        "Alice", 720, 8000, 150000, false);
    creditCheck->handle(app1);

    // Low credit score
    cout << "\n--- Application 2: Bob ---" << endl;
    LoanApplication app2(
        "Bob", 580, 6000, 100000, false);
    creditCheck->handle(app2);

    // Has existing debt
    cout << "\n--- Application 3: Carol ---" << endl;
    LoanApplication app3(
        "Carol", 700, 9000, 200000, true);
    creditCheck->handle(app3);

    // Loan amount too high
    cout << "\n--- Application 4: Dave ---" << endl;
    LoanApplication app4(
        "Dave", 780, 20000, 600000, false);
    creditCheck->handle(app4);

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

type LoanApplication struct {
	applicantName   string
	creditScore     int
	monthlyIncome   float64
	loanAmount      float64
	hasExistingDebt bool
}

func NewLoanApplication(name string, creditScore int,
	monthlyIncome float64, loanAmount float64,
	hasExistingDebt bool) *LoanApplication {
	return &LoanApplication{
		applicantName:   name,
		creditScore:     creditScore,
		monthlyIncome:   monthlyIncome,
		loanAmount:      loanAmount,
		hasExistingDebt: hasExistingDebt,
	}
}

type LoanHandler interface {
	setNext(next LoanHandler) LoanHandler
	handle(app *LoanApplication)
}

type BaseLoanHandler struct {
	next LoanHandler
}

func (b *BaseLoanHandler) setNext(next LoanHandler) LoanHandler {
	b.next = next
	return next // enables fluent chaining
}

func (b *BaseLoanHandler) forward(app *LoanApplication) {
	if b.next != nil {
		b.next.handle(app)
	} else {
		fmt.Println("Loan APPROVED for " + app.applicantName)
	}
}

type CreditScoreHandler struct {
	BaseLoanHandler
}

func (h *CreditScoreHandler) handle(app *LoanApplication) {
	if app.creditScore < 650 {
		fmt.Println("CreditScoreHandler: REJECTED. " +
			"Score " + strconv.Itoa(app.creditScore) + " is below minimum 650.")
		return
	}
	fmt.Println("CreditScoreHandler: PASSED. Score " + strconv.Itoa(app.creditScore))
	h.forward(app)
}

type IncomeHandler struct {
	BaseLoanHandler
}

func (h *IncomeHandler) handle(app *LoanApplication) {
	required := app.loanAmount / 36
	if app.monthlyIncome < required {
		fmt.Println("IncomeHandler: REJECTED. " +
			"Monthly income $" + formatDouble(app.monthlyIncome) +
			" insufficient. Required: $" + formatDouble(required))
		return
	}
	fmt.Println("IncomeHandler: PASSED. Income sufficient.")
	h.forward(app)
}

type DebtCheckHandler struct {
	BaseLoanHandler
}

func (h *DebtCheckHandler) handle(app *LoanApplication) {
	if app.hasExistingDebt {
		fmt.Println("DebtCheckHandler: REJECTED. " +
			"Applicant has existing unpaid debt.")
		return
	}
	fmt.Println("DebtCheckHandler: PASSED. No existing debt.")
	h.forward(app)
}

const maxLoan float64 = 500000

type LoanAmountHandler struct {
	BaseLoanHandler
}

func (h *LoanAmountHandler) handle(app *LoanApplication) {
	if app.loanAmount > maxLoan {
		fmt.Println("LoanAmountHandler: REJECTED. " +
			"Loan $" + formatDouble(app.loanAmount) +
			" exceeds maximum limit $" + formatDouble(maxLoan))
		return
	}
	fmt.Println("LoanAmountHandler: PASSED. Amount within limit.")
	h.forward(app)
}

func main() {

	// Create handlers
	var creditCheck LoanHandler = &CreditScoreHandler{}
	var incomeCheck LoanHandler = &IncomeHandler{}
	var debtCheck LoanHandler = &DebtCheckHandler{}
	var amountCheck LoanHandler = &LoanAmountHandler{}

	// Build the chain fluently
	creditCheck.
		setNext(incomeCheck).
		setNext(debtCheck).
		setNext(amountCheck)

	// Valid application
	fmt.Println("--- Application 1: Alice ---")
	app1 := NewLoanApplication(
		"Alice", 720, 8000, 150000, false)
	creditCheck.handle(app1)

	// Low credit score
	fmt.Println("\n--- Application 2: Bob ---")
	app2 := NewLoanApplication(
		"Bob", 580, 6000, 100000, false)
	creditCheck.handle(app2)

	// Has existing debt
	fmt.Println("\n--- Application 3: Carol ---")
	app3 := NewLoanApplication(
		"Carol", 700, 9000, 200000, true)
	creditCheck.handle(app3)

	// Loan amount too high
	fmt.Println("\n--- Application 4: Dave ---")
	app4 := NewLoanApplication(
		"Dave", 780, 20000, 600000, false)
	creditCheck.handle(app4)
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

        // Create handlers
        BaseLoanHandler creditCheck  = new CreditScoreHandler();
        BaseLoanHandler incomeCheck  = new IncomeHandler();
        BaseLoanHandler debtCheck    = new DebtCheckHandler();
        BaseLoanHandler amountCheck  = new LoanAmountHandler();

        // Build the chain fluently
        creditCheck
            .SetNext(incomeCheck)
            .SetNext(debtCheck)
            .SetNext(amountCheck);

        // Valid application
        Console.WriteLine("--- Application 1: Alice ---");
        LoanApplication app1 = new LoanApplication(
            "Alice", 720, 8000, 150000, false);
        creditCheck.Handle(app1);

        // Low credit score
        Console.WriteLine("\n--- Application 2: Bob ---");
        LoanApplication app2 = new LoanApplication(
            "Bob", 580, 6000, 100000, false);
        creditCheck.Handle(app2);

        // Has existing debt
        Console.WriteLine("\n--- Application 3: Carol ---");
        LoanApplication app3 = new LoanApplication(
            "Carol", 700, 9000, 200000, true);
        creditCheck.Handle(app3);

        // Loan amount too high
        Console.WriteLine("\n--- Application 4: Dave ---");
        LoanApplication app4 = new LoanApplication(
            "Dave", 780, 20000, 600000, false);
        creditCheck.Handle(app4);
    }
}

class LoanApplication
{
    public string ApplicantName;
    public int CreditScore;
    public double MonthlyIncome;
    public double LoanAmount;
    public bool HasExistingDebt;

    public LoanApplication(string name, int creditScore,
                           double monthlyIncome, double loanAmount,
                           bool hasExistingDebt)
    {
        this.ApplicantName   = name;
        this.CreditScore     = creditScore;
        this.MonthlyIncome   = monthlyIncome;
        this.LoanAmount      = loanAmount;
        this.HasExistingDebt = hasExistingDebt;
    }
}

interface LoanHandler
{
    LoanHandler SetNext(LoanHandler next);
    void Handle(LoanApplication app);
}

abstract class BaseLoanHandler : LoanHandler
{
    private LoanHandler next;

    public LoanHandler SetNext(LoanHandler next)
    {
        this.next = next;
        return next; // enables fluent chaining
    }

    public abstract void Handle(LoanApplication app);

    protected void Forward(LoanApplication app)
    {
        if (next != null)
        {
            next.Handle(app);
        }
        else
        {
            Console.WriteLine("Loan APPROVED for " + app.ApplicantName);
        }
    }
}

class CreditScoreHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.CreditScore < 650)
        {
            Console.WriteLine("CreditScoreHandler: REJECTED. " +
                              "Score " + app.CreditScore + " is below minimum 650.");
            return;
        }
        Console.WriteLine("CreditScoreHandler: PASSED. Score " + app.CreditScore);
        Forward(app);
    }
}

class IncomeHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        double required = app.LoanAmount / 36;
        if (app.MonthlyIncome < required)
        {
            Console.WriteLine("IncomeHandler: REJECTED. " +
                              "Monthly income $" + NumberText.Format(app.MonthlyIncome) +
                              " insufficient. Required: $" + NumberText.Format(required));
            return;
        }
        Console.WriteLine("IncomeHandler: PASSED. Income sufficient.");
        Forward(app);
    }
}

class DebtCheckHandler : BaseLoanHandler
{
    public override void Handle(LoanApplication app)
    {
        if (app.HasExistingDebt)
        {
            Console.WriteLine("DebtCheckHandler: REJECTED. " +
                              "Applicant has existing unpaid debt.");
            return;
        }
        Console.WriteLine("DebtCheckHandler: PASSED. No existing debt.");
        Forward(app);
    }
}

class LoanAmountHandler : BaseLoanHandler
{
    private const double MaxLoan = 500000;

    public override void Handle(LoanApplication app)
    {
        if (app.LoanAmount > MaxLoan)
        {
            Console.WriteLine("LoanAmountHandler: REJECTED. " +
                              "Loan $" + NumberText.Format(app.LoanAmount) +
                              " exceeds maximum limit $" + NumberText.Format(MaxLoan));
            return;
        }
        Console.WriteLine("LoanAmountHandler: PASSED. Amount within limit.");
        Forward(app);
    }
}

static class NumberText
{
    public static string Format(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("F1", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}
```

**Output**:

**java**

```java
--- Application 1: Alice ---
CreditScoreHandler: PASSED. Score 720
IncomeHandler: PASSED. Income sufficient.
DebtCheckHandler: PASSED. No existing debt.
LoanAmountHandler: PASSED. Amount within limit.
Loan APPROVED for Alice

--- Application 2: Bob ---
CreditScoreHandler: REJECTED. Score 580 is below minimum 650.

--- Application 3: Carol ---
CreditScoreHandler: PASSED. Score 700
IncomeHandler: PASSED. Income sufficient.
DebtCheckHandler: REJECTED. Applicant has existing unpaid debt.

--- Application 4: Dave ---
CreditScoreHandler: PASSED. Score 780
IncomeHandler: PASSED. Income sufficient.
DebtCheckHandler: PASSED. No existing debt.
LoanAmountHandler: REJECTED. Loan $600000.0 exceeds maximum limit $500000.0
```

Notice how clean this is. No conditional logic orchestrating the steps. Each handler is isolated and focused on one rule. Adding a new check like`EmploymentVerificationHandler`or`AgeCheckHandler`only requires creating a new class and plugging it into the chain zero changes to existing handlers.

#### What We Achieved

![055DBCE6-EDC0-4648-BD00-302366AC9C58_1_201_a.jpeg](../images/chain-of-responsibility/1778245815546-3c6e5aca.jpg)

---

## 5. Practical Example: Employee Leave Approval

A second example to reinforce the pattern. An employee submits a leave request. The request passes through a chain of approvers each one can approve it directly if it falls within their authority, or pass it up the hierarchy.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245815803-d53a1980.png

The key difference from the loan example here the chain does not reject, it escalates**. Each handler either approves or passes upward. This is the "escalate until handled" variant of the pattern.

**java**

```java
// Client
public class Main {
    public static void main(String[] args) {
        TeamLead teamLead = new TeamLead();
        Manager  manager  = new Manager();
        Director director = new Director();

        teamLead.setNext(manager).setNext(director);

        System.out.println("--- Alice requests 2 days ---");
        teamLead.approve(new LeaveRequest("Alice", 2));

        System.out.println("\n--- Bob requests 7 days ---");
        teamLead.approve(new LeaveRequest("Bob", 7));

        System.out.println("\n--- Carol requests 20 days ---");
        teamLead.approve(new LeaveRequest("Carol", 20));

        System.out.println("\n--- Dave requests 45 days ---");
        teamLead.approve(new LeaveRequest("Dave", 45));
    }
}

// Request
class LeaveRequest {
    public String employeeName;
    public int daysRequested;

    public LeaveRequest(String name, int days) {
        this.employeeName  = name;
        this.daysRequested = days;
    }
}

// Interface
interface LeaveApprover {
    LeaveApprover setNext(LeaveApprover next);
    void approve(LeaveRequest request);
}

// Abstract Base
abstract class BaseApprover implements LeaveApprover {
    private LeaveApprover next;

    @Override
    public LeaveApprover setNext(LeaveApprover next) {
        this.next = next;
        return next;
    }

    protected void escalate(LeaveRequest request) {
        if (next != null) {
            next.approve(request);
        } else {
            System.out.println("No approver available. Request pending HR review.");
        }
    }
}

// Concrete Approvers
class TeamLead extends BaseApprover {
    @Override
    public void approve(LeaveRequest request) {
        if (request.daysRequested <= 3) {
            System.out.println("TeamLead: Approved " + request.daysRequested +
                               " days for " + request.employeeName);
        } else {
            System.out.println("TeamLead: " + request.daysRequested +
                               " days exceeds limit. Escalating to Manager...");
            escalate(request);
        }
    }
}

class Manager extends BaseApprover {
    @Override
    public void approve(LeaveRequest request) {
        if (request.daysRequested <= 10) {
            System.out.println("Manager: Approved " + request.daysRequested +
                               " days for " + request.employeeName);
        } else {
            System.out.println("Manager: " + request.daysRequested +
                               " days exceeds limit. Escalating to Director...");
            escalate(request);
        }
    }
}

class Director extends BaseApprover {
    @Override
    public void approve(LeaveRequest request) {
        if (request.daysRequested <= 30) {
            System.out.println("Director: Approved " + request.daysRequested +
                               " days for " + request.employeeName);
        } else {
            System.out.println("Director: " + request.daysRequested +
                               " days exceeds authority. Escalating to HR...");
            escalate(request);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


# Request
class LeaveRequest:
    def __init__(self, name, days):
        self.employeeName = name
        self.daysRequested = days


# Interface
class LeaveApprover(ABC):
    @abstractmethod
    def setNext(self, next_approver):
        pass

    @abstractmethod
    def approve(self, request):
        pass


# Abstract Base
class BaseApprover(LeaveApprover):
    def __init__(self):
        self._next = None

    def setNext(self, next_approver):
        self._next = next_approver
        return next_approver

    def escalate(self, request):
        if self._next is not None:
            self._next.approve(request)
        else:
            print("No approver available. Request pending HR review.")


# Concrete Approvers
class TeamLead(BaseApprover):
    def approve(self, request):
        if request.daysRequested <= 3:
            print("TeamLead: Approved " + str(request.daysRequested)
                  + " days for " + request.employeeName)
        else:
            print("TeamLead: " + str(request.daysRequested)
                  + " days exceeds limit. Escalating to Manager...")
            self.escalate(request)


class Manager(BaseApprover):
    def approve(self, request):
        if request.daysRequested <= 10:
            print("Manager: Approved " + str(request.daysRequested)
                  + " days for " + request.employeeName)
        else:
            print("Manager: " + str(request.daysRequested)
                  + " days exceeds limit. Escalating to Director...")
            self.escalate(request)


class Director(BaseApprover):
    def approve(self, request):
        if request.daysRequested <= 30:
            print("Director: Approved " + str(request.daysRequested)
                  + " days for " + request.employeeName)
        else:
            print("Director: " + str(request.daysRequested)
                  + " days exceeds authority. Escalating to HR...")
            self.escalate(request)


# Client
def main():
    teamLead = TeamLead()
    manager = Manager()
    director = Director()

    teamLead.setNext(manager).setNext(director)

    print("--- Alice requests 2 days ---")
    teamLead.approve(LeaveRequest("Alice", 2))

    print("\n--- Bob requests 7 days ---")
    teamLead.approve(LeaveRequest("Bob", 7))

    print("\n--- Carol requests 20 days ---")
    teamLead.approve(LeaveRequest("Carol", 20))

    print("\n--- Dave requests 45 days ---")
    teamLead.approve(LeaveRequest("Dave", 45))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Request
class LeaveRequest {
public:
    string employeeName;
    int daysRequested;

    LeaveRequest(string name, int days) {
        this->employeeName  = name;
        this->daysRequested = days;
    }
};

// Interface
class LeaveApprover {
public:
    virtual LeaveApprover* setNext(LeaveApprover* next) = 0;
    virtual void approve(LeaveRequest request) = 0;
    virtual ~LeaveApprover() {}
};

// Abstract Base
class BaseApprover : public LeaveApprover {
private:
    LeaveApprover* next = nullptr;

public:
    LeaveApprover* setNext(LeaveApprover* next) override {
        this->next = next;
        return next;
    }

protected:
    void escalate(LeaveRequest request) {
        if (next != nullptr) {
            next->approve(request);
        } else {
            cout << "No approver available. Request pending HR review." << endl;
        }
    }
};

// Concrete Approvers
class TeamLead : public BaseApprover {
public:
    void approve(LeaveRequest request) override {
        if (request.daysRequested <= 3) {
            cout << "TeamLead: Approved " << request.daysRequested
                 << " days for " << request.employeeName << endl;
        } else {
            cout << "TeamLead: " << request.daysRequested
                 << " days exceeds limit. Escalating to Manager..." << endl;
            escalate(request);
        }
    }
};

class Manager : public BaseApprover {
public:
    void approve(LeaveRequest request) override {
        if (request.daysRequested <= 10) {
            cout << "Manager: Approved " << request.daysRequested
                 << " days for " << request.employeeName << endl;
        } else {
            cout << "Manager: " << request.daysRequested
                 << " days exceeds limit. Escalating to Director..." << endl;
            escalate(request);
        }
    }
};

class Director : public BaseApprover {
public:
    void approve(LeaveRequest request) override {
        if (request.daysRequested <= 30) {
            cout << "Director: Approved " << request.daysRequested
                 << " days for " << request.employeeName << endl;
        } else {
            cout << "Director: " << request.daysRequested
                 << " days exceeds authority. Escalating to HR..." << endl;
            escalate(request);
        }
    }
};

// Client
int main() {
    TeamLead* teamLead = new TeamLead();
    Manager*  manager  = new Manager();
    Director* director = new Director();

    teamLead->setNext(manager)->setNext(director);

    cout << "--- Alice requests 2 days ---" << endl;
    teamLead->approve(LeaveRequest("Alice", 2));

    cout << "\n--- Bob requests 7 days ---" << endl;
    teamLead->approve(LeaveRequest("Bob", 7));

    cout << "\n--- Carol requests 20 days ---" << endl;
    teamLead->approve(LeaveRequest("Carol", 20));

    cout << "\n--- Dave requests 45 days ---" << endl;
    teamLead->approve(LeaveRequest("Dave", 45));

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

// Request
type LeaveRequest struct {
	employeeName  string
	daysRequested int
}

func NewLeaveRequest(name string, days int) *LeaveRequest {
	return &LeaveRequest{employeeName: name, daysRequested: days}
}

// Interface
type LeaveApprover interface {
	setNext(next LeaveApprover) LeaveApprover
	approve(request *LeaveRequest)
}

// Abstract Base
type BaseApprover struct {
	next LeaveApprover
}

func (b *BaseApprover) setNext(next LeaveApprover) LeaveApprover {
	b.next = next
	return next
}

func (b *BaseApprover) escalate(request *LeaveRequest) {
	if b.next != nil {
		b.next.approve(request)
	} else {
		fmt.Println("No approver available. Request pending HR review.")
	}
}

// Concrete Approvers
type TeamLead struct {
	BaseApprover
}

func (a *TeamLead) approve(request *LeaveRequest) {
	if request.daysRequested <= 3 {
		fmt.Println("TeamLead: Approved " + strconv.Itoa(request.daysRequested) +
			" days for " + request.employeeName)
	} else {
		fmt.Println("TeamLead: " + strconv.Itoa(request.daysRequested) +
			" days exceeds limit. Escalating to Manager...")
		a.escalate(request)
	}
}

type Manager struct {
	BaseApprover
}

func (a *Manager) approve(request *LeaveRequest) {
	if request.daysRequested <= 10 {
		fmt.Println("Manager: Approved " + strconv.Itoa(request.daysRequested) +
			" days for " + request.employeeName)
	} else {
		fmt.Println("Manager: " + strconv.Itoa(request.daysRequested) +
			" days exceeds limit. Escalating to Director...")
		a.escalate(request)
	}
}

type Director struct {
	BaseApprover
}

func (a *Director) approve(request *LeaveRequest) {
	if request.daysRequested <= 30 {
		fmt.Println("Director: Approved " + strconv.Itoa(request.daysRequested) +
			" days for " + request.employeeName)
	} else {
		fmt.Println("Director: " + strconv.Itoa(request.daysRequested) +
			" days exceeds authority. Escalating to HR...")
		a.escalate(request)
	}
}

// Client
func main() {
	teamLead := &TeamLead{}
	manager := &Manager{}
	director := &Director{}

	teamLead.setNext(manager).setNext(director)

	fmt.Println("--- Alice requests 2 days ---")
	teamLead.approve(NewLeaveRequest("Alice", 2))

	fmt.Println("\n--- Bob requests 7 days ---")
	teamLead.approve(NewLeaveRequest("Bob", 7))

	fmt.Println("\n--- Carol requests 20 days ---")
	teamLead.approve(NewLeaveRequest("Carol", 20))

	fmt.Println("\n--- Dave requests 45 days ---")
	teamLead.approve(NewLeaveRequest("Dave", 45))
}
```

**csharp**

```csharp
using System;

// Client
public class Program
{
    public static void Main(string[] args)
    {
        TeamLead teamLead = new TeamLead();
        Manager  manager  = new Manager();
        Director director = new Director();

        teamLead.SetNext(manager).SetNext(director);

        Console.WriteLine("--- Alice requests 2 days ---");
        teamLead.Approve(new LeaveRequest("Alice", 2));

        Console.WriteLine("\n--- Bob requests 7 days ---");
        teamLead.Approve(new LeaveRequest("Bob", 7));

        Console.WriteLine("\n--- Carol requests 20 days ---");
        teamLead.Approve(new LeaveRequest("Carol", 20));

        Console.WriteLine("\n--- Dave requests 45 days ---");
        teamLead.Approve(new LeaveRequest("Dave", 45));
    }
}

// Request
class LeaveRequest
{
    public string EmployeeName;
    public int DaysRequested;

    public LeaveRequest(string name, int days)
    {
        this.EmployeeName  = name;
        this.DaysRequested = days;
    }
}

// Interface
interface LeaveApprover
{
    LeaveApprover SetNext(LeaveApprover next);
    void Approve(LeaveRequest request);
}

// Abstract Base
abstract class BaseApprover : LeaveApprover
{
    private LeaveApprover next;

    public LeaveApprover SetNext(LeaveApprover next)
    {
        this.next = next;
        return next;
    }

    public abstract void Approve(LeaveRequest request);

    protected void Escalate(LeaveRequest request)
    {
        if (next != null)
        {
            next.Approve(request);
        }
        else
        {
            Console.WriteLine("No approver available. Request pending HR review.");
        }
    }
}

// Concrete Approvers
class TeamLead : BaseApprover
{
    public override void Approve(LeaveRequest request)
    {
        if (request.DaysRequested <= 3)
        {
            Console.WriteLine("TeamLead: Approved " + request.DaysRequested +
                              " days for " + request.EmployeeName);
        }
        else
        {
            Console.WriteLine("TeamLead: " + request.DaysRequested +
                              " days exceeds limit. Escalating to Manager...");
            Escalate(request);
        }
    }
}

class Manager : BaseApprover
{
    public override void Approve(LeaveRequest request)
    {
        if (request.DaysRequested <= 10)
        {
            Console.WriteLine("Manager: Approved " + request.DaysRequested +
                              " days for " + request.EmployeeName);
        }
        else
        {
            Console.WriteLine("Manager: " + request.DaysRequested +
                              " days exceeds limit. Escalating to Director...");
            Escalate(request);
        }
    }
}

class Director : BaseApprover
{
    public override void Approve(LeaveRequest request)
    {
        if (request.DaysRequested <= 30)
        {
            Console.WriteLine("Director: Approved " + request.DaysRequested +
                              " days for " + request.EmployeeName);
        }
        else
        {
            Console.WriteLine("Director: " + request.DaysRequested +
                              " days exceeds authority. Escalating to HR...");
            Escalate(request);
        }
    }
}
```

Output

**java**

```java
--- Alice requests 2 days ---
TeamLead: Approved 2 days for Alice

--- Bob requests 7 days ---
TeamLead: 7 days exceeds limit. Escalating to Manager...
Manager: Approved 7 days for Bob

--- Carol requests 20 days ---
TeamLead: 20 days exceeds limit. Escalating to Manager...
Manager: 20 days exceeds limit. Escalating to Director...
Director: Approved 20 days for Carol

--- Dave requests 45 days ---
TeamLead: 45 days exceeds limit. Escalating to Manager...
Manager: 45 days exceeds limit. Escalating to Director...
Director: 45 days exceeds authority. Escalating to HR...
No approver available. Request pending HR review.
```

Each approver handles what falls within their authority and escalates the rest. Adding a new level like`CEO`for requests over 60 days means one new class plugged at the end of the chain nothing else changes.
