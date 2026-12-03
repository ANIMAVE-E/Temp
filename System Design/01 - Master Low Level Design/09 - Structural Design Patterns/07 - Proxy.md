# Proxy

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/proxy

The Proxy Design Pattern is a structural pattern that acts as a **gatekeeper or stand-in** for another object, giving you **full control** over how it is accessed.

Some objects are too costly to create upfront, too sensitive to expose directly, or hidden behind a network. Handing clients direct access to these is rarely a smart move.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245784575-5f103cc0.png

A proxy steps in when you need to:

- Postpone object creation until it is actually required (lazy loading).
- Guard sensitive resources behind permission checks or request throttling.
- Quietly inject behavior like caching, logging, or retries without touching the original class.

![image.png](../images/proxy/1778245784682-2b06ba5a.png)

The proxy plants itself right between the client and the real object. Every request passes through it first it then decides whether to forward it, block it, or enrich it with extra logic before reaching the destination.

---

## 1. The Problem: Eager Loading

Imagine you are building a simple document viewer. Users open an app and see a list of documents, but only read a few of them.

The naive approach loads every document upfront:

**javascript**

```javascript
class Document {
    private String name;
    private String content;

    public Document(String name) {
        this.name = name;
        loadFromDisk();
    }

    private void loadFromDisk() {
        System.out.println("Loading: " + name + "...");
        this.content = "Big content of " + name;
        System.out.println(name + " loaded.");
    }

    public void open() {
        System.out.println("Opening: " + name);
    }
}

public class DocumentApp {
    public static void main(String[] args) {
        System.out.println("App starting...");

        Document d1 = new Document("resume.pdf");
        Document d2 = new Document("report.pdf");
        Document d3 = new Document("notes.pdf");

        System.out.println("\nUser opens only one document...");
        d1.open();
    }
}
```

**python**

```python
class Document:
    def __init__(self, name):
        self.name = name
        self.content = None
        self._load_from_disk()

    def _load_from_disk(self):
        print(f"Loading: {self.name}...")
        self.content = f"Big content of {self.name}"
        print(f"{self.name} loaded.")

    def open(self):
        print(f"Opening: {self.name}")


def main():
    print("App starting...")

    d1 = Document("resume.pdf")
    d2 = Document("report.pdf")
    d3 = Document("notes.pdf")

    print("\nUser opens only one document...")
    d1.open()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DocumentApp.main(args);
    }
}

class Document {
    private String name;
    private String content;

    public Document(String name) {
        this.name = name;
        loadFromDisk();
    }

    private void loadFromDisk() {
        System.out.println("Loading: " + name + "...");
        this.content = "Big content of " + name;
        System.out.println(name + " loaded.");
    }

    public void open() {
        System.out.println("Opening: " + name);
    }
}

class DocumentApp {
    public static void main(String[] args) {
        System.out.println("App starting...");

        Document d1 = new Document("resume.pdf");
        Document d2 = new Document("report.pdf");
        Document d3 = new Document("notes.pdf");

        System.out.println("\nUser opens only one document...");
        d1.open();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class Document {
private:
    std::string name;
    std::string content;

    void loadFromDisk() {
        std::cout << "Loading: " << name << "..." << std::endl;
        content = "Big content of " + name;
        std::cout << name << " loaded." << std::endl;
    }

public:
    Document(const std::string& name) : name(name) {
        loadFromDisk();
    }

    void open() {
        std::cout << "Opening: " << name << std::endl;
    }
};

int main() {
    std::cout << "App starting..." << std::endl;

    Document d1("resume.pdf");
    Document d2("report.pdf");
    Document d3("notes.pdf");

    std::cout << "\nUser opens only one document..." << std::endl;
    d1.open();

    return 0;
}

```

**csharp**

```csharp
using System;

class Document
{
    private string name;
    private string content;

    public Document(string name)
    {
        this.name = name;
        LoadFromDisk();
    }

    private void LoadFromDisk()
    {
        Console.WriteLine("Loading: " + name + "...");
        this.content = "Big content of " + name;
        Console.WriteLine(name + " loaded.");
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

public class DocumentApp
{
    public static void Main(string[] args)
    {
        Console.WriteLine("App starting...");

        Document d1 = new Document("resume.pdf");
        Document d2 = new Document("report.pdf");
        Document d3 = new Document("notes.pdf");

        Console.WriteLine("\nUser opens only one document...");
        d1.Open();
    }
}

```

**go**

```go
package main

import "fmt"

type Document struct {
	name    string
	content string
}

func NewDocument(name string) *Document {
	d := &Document{name: name}
	d.loadFromDisk()
	return d
}

func (d *Document) loadFromDisk() {
	fmt.Println("Loading: " + d.name + "...")
	d.content = "Big content of " + d.name
	fmt.Println(d.name + " loaded.")
}

func (d *Document) Open() {
	fmt.Println("Opening: " + d.name)
}

func main() {
	fmt.Println("App starting...")

	d1 := NewDocument("resume.pdf")
	d2 := NewDocument("report.pdf")
	d3 := NewDocument("notes.pdf")
	_, _ = d2, d3

	fmt.Println("\nUser opens only one document...")
	d1.Open()
}

```

Here is what happens at startup:

![image.png](../images/proxy/1778245784775-cef94e6b.png)

#### 

#### Where This Goes Wrong

**1. Wasted Memory** All documents load at startup even if the user never opens them. Ten documents means ten unnecessary loads.

**2. No Extra Behavior** Want to log when a document is opened? You have to modify `Document` directly and mix in extra responsibilities.

**3. One Class Doing Too Much** `Document` manages its content and also decides when to load it. These are two different jobs crammed into one class.

---

#### What We Actually Need

A better design should:

- Load a document only when the user actually opens it.
- Add logging or access checks without modifying `Document`.
- Keep everything working the same way for the rest of the app.

This is exactly what the Proxy Pattern solves.

---

## 2. What is the Proxy Pattern?

The Proxy Pattern is a structural pattern that puts a middle-man in front of a real object to manage how and when it gets reached. The client never directly touches the real object it goes through the proxy, which decides what to do with every incoming request.

Two core ideas define it:

**1. Identical Interface** The proxy wears the same mask as the real object. Both implement the same interface, so the client cannot tell the difference. It just calls methods and gets results no idea what is actually behind the curtain.

**2. Request Interception** Every call passes through the proxy first. It can hold back the real object's creation, verify user permissions, serve a cached result, or silently record the activity all without the client suspecting a thing.

![image.png](../images/proxy/1778245784938-d6f4b8a2.png)

#### 

#### The Four Participants

**1. Service `BankAccount`** The common interface shared by both the proxy and the real object. The client only ever interacts with this interface and stays completely unaware of what lies underneath.

**2. RealService `RealBankAccount`** The actual object doing the real work. In a banking app, this is the class that connects to the database and processes transactions. It is sensitive and expensive direct access is a bad idea.

**3. Proxy `BankAccountProxy`** The gatekeeper. It sits in front of `RealBankAccount` and only lets requests through after running checks. It can also answer lightweight queries like account number lookups without ever waking up the real object.

**4. Client `BankingApp`** The consumer that works purely through the `BankAccount` interface. It calls methods, gets responses, and has absolutely no knowledge of whether it is speaking to a proxy or the real account object.

---

#### Types of Proxies

Depending on the situation, a proxy can play different roles:

- **Virtual Proxy:** Delays spinning up the real object until the very last moment (lazy creation).
- **Protection Proxy:** Verifies identity or role before granting access to restricted operations.
- **Remote Proxy:** Represents an object that physically lives on a different machine or server.
- **Caching Proxy:** Remembers previous results and skips redundant calls to the real object.
- **Smart Proxy:** Quietly wraps calls with audit logs, usage counters, or performance metrics.

---

## 3. How It Works

Here is the Proxy workflow for our document viewer, step by step:

![image.png](../images/proxy/1778245785093-d5387b1e.png)

**Step 1: Create the proxy** The client creates a `DocumentProxy` with just the filename. Nothing is read from disk. The proxy is instant and nearly weightless.

**Step 2: No loading happens** The real `RealDocument` does not exist yet. Zero disk activity, zero memory used for content.

**Step 3: Call a cheap operation** The client calls `getName()`. The proxy returns the stored filename directly without touching the real document at all.

**Step 4: Call an expensive operation** The client calls `open()`. The proxy checks if the real document exists it does not so it creates one, which triggers the actual file read.

**Step 5: Delegate to the real object** With the real document now created, the proxy hands the `open()` call straight to it.

**Step 6: Subsequent calls skip creation** The client calls `open()` again. The proxy sees the real document already exists and delegates immediately with no loading overhead.

---

## 4. Implementing the Proxy

![image.png](../images/proxy/1778245785190-8332b1ed.png)

#### 1. Create the Proxy Class

The`DocumentProxy`implements the same`Document`interface as`RealDocument`, so the client can use it interchangeably. It stores just the filename and only creates the real document when`open()`is actually called.

**javascript**

```javascript
class DocumentProxy implements Document {
    private String name;
    private RealDocument realDoc;

    public DocumentProxy(String name) {
        this.name = name;
        System.out.println("Proxy created for: " + name + ". Not loaded yet.");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (realDoc == null) {
            System.out.println("Proxy: Loading document for the first time...");
            realDoc = new RealDocument(name);
        } else {
            System.out.println("Proxy: Using already loaded document.");
        }
        realDoc.open();
    }
}
```

**python**

```python
class Document:
    def get_name(self):
        raise NotImplementedError

    def open(self):
        raise NotImplementedError


class RealDocument(Document):
    def __init__(self, name):
        self.name = name
        print(f"Loading: {name}...")
        self.content = f"Big content of {name}"
        print(f"{name} loaded from disk.")

    def get_name(self):
        return self.name

    def open(self):
        print(f"Opening: {self.name}")


class DocumentProxy(Document):
    def __init__(self, name):
        self.name = name
        self.real_doc = None
        print(f"Proxy created for: {name}. Not loaded yet.")

    def get_name(self):
        return self.name

    def open(self):
        if self.real_doc is None:
            print("Proxy: Loading document for the first time...")
            self.real_doc = RealDocument(self.name)
        else:
            print("Proxy: Using already loaded document.")
        self.real_doc.open()


def main():
    doc = DocumentProxy("resume.pdf")
    print(f"Document name: {doc.get_name()}")
    doc.open()
    doc.open()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Document doc = new DocumentProxy("resume.pdf");
        System.out.println("Document name: " + doc.getName());
        doc.open();
        doc.open();
    }
}

interface Document {
    String getName();
    void open();
}

class RealDocument implements Document {
    private String name;
    private String content;

    public RealDocument(String name) {
        this.name = name;
        System.out.println("Loading: " + name + "...");
        this.content = "Big content of " + name;
        System.out.println(name + " loaded from disk.");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        System.out.println("Opening: " + name);
    }
}

class DocumentProxy implements Document {
    private String name;
    private RealDocument realDoc;

    public DocumentProxy(String name) {
        this.name = name;
        System.out.println("Proxy created for: " + name + ". Not loaded yet.");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (realDoc == null) {
            System.out.println("Proxy: Loading document for the first time...");
            realDoc = new RealDocument(name);
        } else {
            System.out.println("Proxy: Using already loaded document.");
        }
        realDoc.open();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Document {
public:
    virtual std::string getName() = 0;
    virtual void open() = 0;
    virtual ~Document() = default;
};

class RealDocument : public Document {
private:
    std::string name;
    std::string content;

public:
    RealDocument(const std::string& name) : name(name) {
        std::cout << "Loading: " << name << "..." << std::endl;
        content = "Big content of " + name;
        std::cout << name << " loaded from disk." << std::endl;
    }

    std::string getName() override {
        return name;
    }

    void open() override {
        std::cout << "Opening: " << name << std::endl;
    }
};

class DocumentProxy : public Document {
private:
    std::string name;
    std::unique_ptr<RealDocument> realDoc;

public:
    DocumentProxy(const std::string& name) : name(name) {
        std::cout << "Proxy created for: " << name << ". Not loaded yet." << std::endl;
    }

    std::string getName() override {
        return name;
    }

    void open() override {
        if (!realDoc) {
            std::cout << "Proxy: Loading document for the first time..." << std::endl;
            realDoc = std::make_unique<RealDocument>(name);
        } else {
            std::cout << "Proxy: Using already loaded document." << std::endl;
        }
        realDoc->open();
    }
};

int main() {
    DocumentProxy doc("resume.pdf");
    std::cout << "Document name: " << doc.getName() << std::endl;
    doc.open();
    doc.open();

    return 0;
}

```

**csharp**

```csharp
using System;

interface Document
{
    string GetName();
    void Open();
}

class RealDocument : Document
{
    private string name;
    private string content;

    public RealDocument(string name)
    {
        this.name = name;
        Console.WriteLine("Loading: " + name + "...");
        this.content = "Big content of " + name;
        Console.WriteLine(name + " loaded from disk.");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

class DocumentProxy : Document
{
    private string name;
    private RealDocument realDoc;

    public DocumentProxy(string name)
    {
        this.name = name;
        Console.WriteLine("Proxy created for: " + name + ". Not loaded yet.");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        if (realDoc == null)
        {
            Console.WriteLine("Proxy: Loading document for the first time...");
            realDoc = new RealDocument(name);
        }
        else
        {
            Console.WriteLine("Proxy: Using already loaded document.");
        }
        realDoc.Open();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Document doc = new DocumentProxy("resume.pdf");
        Console.WriteLine("Document name: " + doc.GetName());
        doc.Open();
        doc.Open();
    }
}

```

**go**

```go
package main

import "fmt"

type Document interface {
	GetName() string
	Open()
}

type RealDocument struct {
	name    string
	content string
}

func NewRealDocument(name string) *RealDocument {
	fmt.Println("Loading: " + name + "...")
	d := &RealDocument{name: name, content: "Big content of " + name}
	fmt.Println(name + " loaded from disk.")
	return d
}

func (d *RealDocument) GetName() string {
	return d.name
}

func (d *RealDocument) Open() {
	fmt.Println("Opening: " + d.name)
}

type DocumentProxy struct {
	name    string
	realDoc *RealDocument
}

func NewDocumentProxy(name string) *DocumentProxy {
	fmt.Println("Proxy created for: " + name + ". Not loaded yet.")
	return &DocumentProxy{name: name}
}

func (p *DocumentProxy) GetName() string {
	return p.name
}

func (p *DocumentProxy) Open() {
	if p.realDoc == nil {
		fmt.Println("Proxy: Loading document for the first time...")
		p.realDoc = NewRealDocument(p.name)
	} else {
		fmt.Println("Proxy: Using already loaded document.")
	}
	p.realDoc.Open()
}

func main() {
	var doc Document = NewDocumentProxy("resume.pdf")
	fmt.Println("Document name: " + doc.GetName())
	doc.Open()
	doc.Open()
}

```

#### 2. Client Code

From the client's perspective nothing changes at all. It still works with `Document` references. But now instead of loading everything upfront, it gets lightweight proxies that only load on demand.

**javascript**

```javascript
public class DocumentApp {
    public static void main(String[] args) {
        System.out.println("App starting...");

        Document d1 = new DocumentProxy("resume.pdf");
        Document d2 = new DocumentProxy("report.pdf");
        Document d3 = new DocumentProxy("notes.pdf");

        System.out.println("\nApp ready. Nothing loaded yet.");
        System.out.println("Document name: " + d1.getName());

        System.out.println("\nUser opens resume.pdf");
        d1.open();

        System.out.println("\nUser opens resume.pdf again");
        d1.open();

        System.out.println("\nUser opens notes.pdf");
        d3.open();

        System.out.println("\nDone. report.pdf was never loaded.");
    }
}

```

**python**

```python
class Document:
    def get_name(self):
        raise NotImplementedError

    def open(self):
        raise NotImplementedError


class RealDocument(Document):
    def __init__(self, name):
        self.name = name
        print(f"Loading: {name}...")
        self.content = f"Big content of {name}"
        print(f"{name} loaded from disk.")

    def get_name(self):
        return self.name

    def open(self):
        print(f"Opening: {self.name}")


class DocumentProxy(Document):
    def __init__(self, name):
        self.name = name
        self.real_doc = None
        print(f"Proxy created for: {name}. Not loaded yet.")

    def get_name(self):
        return self.name

    def open(self):
        if self.real_doc is None:
            print("Proxy: Loading document for the first time...")
            self.real_doc = RealDocument(self.name)
        else:
            print("Proxy: Using already loaded document.")
        self.real_doc.open()


def main():
    print("App starting...")

    d1 = DocumentProxy("resume.pdf")
    d2 = DocumentProxy("report.pdf")
    d3 = DocumentProxy("notes.pdf")

    print("\nApp ready. Nothing loaded yet.")
    print(f"Document name: {d1.get_name()}")

    print("\nUser opens resume.pdf")
    d1.open()

    print("\nUser opens resume.pdf again")
    d1.open()

    print("\nUser opens notes.pdf")
    d3.open()

    print("\nDone. report.pdf was never loaded.")


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DocumentApp.main(args);
    }
}

interface Document {
    String getName();
    void open();
}

class RealDocument implements Document {
    private String name;
    private String content;

    public RealDocument(String name) {
        this.name = name;
        System.out.println("Loading: " + name + "...");
        this.content = "Big content of " + name;
        System.out.println(name + " loaded from disk.");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        System.out.println("Opening: " + name);
    }
}

class DocumentProxy implements Document {
    private String name;
    private RealDocument realDoc;

    public DocumentProxy(String name) {
        this.name = name;
        System.out.println("Proxy created for: " + name + ". Not loaded yet.");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (realDoc == null) {
            System.out.println("Proxy: Loading document for the first time...");
            realDoc = new RealDocument(name);
        } else {
            System.out.println("Proxy: Using already loaded document.");
        }
        realDoc.open();
    }
}

class DocumentApp {
    public static void main(String[] args) {
        System.out.println("App starting...");

        Document d1 = new DocumentProxy("resume.pdf");
        Document d2 = new DocumentProxy("report.pdf");
        Document d3 = new DocumentProxy("notes.pdf");

        System.out.println("\nApp ready. Nothing loaded yet.");
        System.out.println("Document name: " + d1.getName());

        System.out.println("\nUser opens resume.pdf");
        d1.open();

        System.out.println("\nUser opens resume.pdf again");
        d1.open();

        System.out.println("\nUser opens notes.pdf");
        d3.open();

        System.out.println("\nDone. report.pdf was never loaded.");
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Document {
public:
    virtual std::string getName() = 0;
    virtual void open() = 0;
    virtual ~Document() = default;
};

class RealDocument : public Document {
private:
    std::string name;
    std::string content;

public:
    RealDocument(const std::string& name) : name(name) {
        std::cout << "Loading: " << name << "..." << std::endl;
        content = "Big content of " + name;
        std::cout << name << " loaded from disk." << std::endl;
    }

    std::string getName() override { return name; }

    void open() override {
        std::cout << "Opening: " << name << std::endl;
    }
};

class DocumentProxy : public Document {
private:
    std::string name;
    std::unique_ptr<RealDocument> realDoc;

public:
    DocumentProxy(const std::string& name) : name(name) {
        std::cout << "Proxy created for: " << name << ". Not loaded yet." << std::endl;
    }

    std::string getName() override { return name; }

    void open() override {
        if (!realDoc) {
            std::cout << "Proxy: Loading document for the first time..." << std::endl;
            realDoc = std::make_unique<RealDocument>(name);
        } else {
            std::cout << "Proxy: Using already loaded document." << std::endl;
        }
        realDoc->open();
    }
};

int main() {
    std::cout << "App starting..." << std::endl;

    std::unique_ptr<Document> d1 = std::make_unique<DocumentProxy>("resume.pdf");
    std::unique_ptr<Document> d2 = std::make_unique<DocumentProxy>("report.pdf");
    std::unique_ptr<Document> d3 = std::make_unique<DocumentProxy>("notes.pdf");

    std::cout << "\nApp ready. Nothing loaded yet." << std::endl;
    std::cout << "Document name: " << d1->getName() << std::endl;

    std::cout << "\nUser opens resume.pdf" << std::endl;
    d1->open();

    std::cout << "\nUser opens resume.pdf again" << std::endl;
    d1->open();

    std::cout << "\nUser opens notes.pdf" << std::endl;
    d3->open();

    std::cout << "\nDone. report.pdf was never loaded." << std::endl;

    return 0;
}

```

**csharp**

```csharp
using System;

interface Document
{
    string GetName();
    void Open();
}

class RealDocument : Document
{
    private string name;
    private string content;

    public RealDocument(string name)
    {
        this.name = name;
        Console.WriteLine("Loading: " + name + "...");
        this.content = "Big content of " + name;
        Console.WriteLine(name + " loaded from disk.");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

class DocumentProxy : Document
{
    private string name;
    private RealDocument realDoc;

    public DocumentProxy(string name)
    {
        this.name = name;
        Console.WriteLine("Proxy created for: " + name + ". Not loaded yet.");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        if (realDoc == null)
        {
            Console.WriteLine("Proxy: Loading document for the first time...");
            realDoc = new RealDocument(name);
        }
        else
        {
            Console.WriteLine("Proxy: Using already loaded document.");
        }
        realDoc.Open();
    }
}

public class DocumentApp
{
    public static void Main(string[] args)
    {
        Console.WriteLine("App starting...");

        Document d1 = new DocumentProxy("resume.pdf");
        Document d2 = new DocumentProxy("report.pdf");
        Document d3 = new DocumentProxy("notes.pdf");

        Console.WriteLine("\nApp ready. Nothing loaded yet.");
        Console.WriteLine("Document name: " + d1.GetName());

        Console.WriteLine("\nUser opens resume.pdf");
        d1.Open();

        Console.WriteLine("\nUser opens resume.pdf again");
        d1.Open();

        Console.WriteLine("\nUser opens notes.pdf");
        d3.Open();

        Console.WriteLine("\nDone. report.pdf was never loaded.");
    }
}

```

**go**

```go
package main

import "fmt"

type Document interface {
	GetName() string
	Open()
}

type RealDocument struct {
	name    string
	content string
}

func NewRealDocument(name string) *RealDocument {
	fmt.Println("Loading: " + name + "...")
	d := &RealDocument{name: name, content: "Big content of " + name}
	fmt.Println(name + " loaded from disk.")
	return d
}

func (d *RealDocument) GetName() string {
	return d.name
}

func (d *RealDocument) Open() {
	fmt.Println("Opening: " + d.name)
}

type DocumentProxy struct {
	name    string
	realDoc *RealDocument
}

func NewDocumentProxy(name string) *DocumentProxy {
	fmt.Println("Proxy created for: " + name + ". Not loaded yet.")
	return &DocumentProxy{name: name}
}

func (p *DocumentProxy) GetName() string {
	return p.name
}

func (p *DocumentProxy) Open() {
	if p.realDoc == nil {
		fmt.Println("Proxy: Loading document for the first time...")
		p.realDoc = NewRealDocument(p.name)
	} else {
		fmt.Println("Proxy: Using already loaded document.")
	}
	p.realDoc.Open()
}

func main() {
	fmt.Println("App starting...")

	var d1 Document = NewDocumentProxy("resume.pdf")
	var d2 Document = NewDocumentProxy("report.pdf")
	var d3 Document = NewDocumentProxy("notes.pdf")
	_ = d2

	fmt.Println("\nApp ready. Nothing loaded yet.")
	fmt.Println("Document name: " + d1.GetName())

	fmt.Println("\nUser opens resume.pdf")
	d1.Open()

	fmt.Println("\nUser opens resume.pdf again")
	d1.Open()

	fmt.Println("\nUser opens notes.pdf")
	d3.Open()

	fmt.Println("\nDone. report.pdf was never loaded.")
}

```

**Output**

**javascript**

```javascript
App starting...
Proxy created for: resume.pdf. Not loaded yet.
Proxy created for: report.pdf. Not loaded yet.
Proxy created for: notes.pdf. Not loaded yet.

App ready. Nothing loaded yet.
Document name: resume.pdf

User opens resume.pdf
Proxy: Loading document for the first time...
Loading: resume.pdf...
resume.pdf loaded from disk.
Opening: resume.pdf

User opens resume.pdf again
Proxy: Using already loaded document.
Opening: resume.pdf

User opens notes.pdf
Proxy: Loading document for the first time...
Loading: notes.pdf...
notes.pdf loaded from disk.
Opening: notes.pdf

Done. report.pdf was never loaded.
```

---

#### What We Achieved

- **Lazy loading** Documents load only when the user actually opens them, startup is instant
- **Memory savings** `report.pdf` was never touched, its memory was never consumed
- **Same interface** Client code uses `Document` references throughout, completely unaware of the proxy
- **Zero changes to real object** `RealDocument` was never modified
- **Free caching** The second `open()` on `resume.pdf` reused the already loaded document instantly

---

## 5. Extending the Design: Other Proxy Types

One of the most powerful things about the Proxy pattern is how naturally it stretches to cover different problems. The virtual proxy we just built handles lazy loading. But the exact same structure can enforce access rules, record activity, and serve cached results all without touching the real object or rewriting the client.

---

**1. Adding a Protection Proxy**

A protection proxy gates access based on who is making the request. For example, only users with a `ADMIN` role should be allowed to open confidential documents.

The key decision here is where to pass the user context. Changing the `open()` method signature would break the `Document` interface. Instead, the role is injected through the proxy's constructor the interface stays clean and the client code stays the same.

**javascript**

```javascript
class SecureDocumentProxy implements Document {
    private String name;
    private String userRole;
    private RealDocument realDoc;

    public SecureDocumentProxy(String name, String userRole) {
        this.name = name;
        this.userRole = userRole;
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (!hasAccess()) {
            System.out.println("SecureProxy: ACCESS DENIED for " + name + " (role: " + userRole + ")");
            return;
        }
        if (realDoc == null) {
            realDoc = new RealDocument(name);
        }
        realDoc.open();
    }

    private boolean hasAccess() {
        System.out.println("SecureProxy: Checking role '" + userRole + "' for " + name);
        return "ADMIN".equals(userRole) || !name.contains("confidential");
    }
}
```

**python**

```python
class Document:
    def get_name(self):
        raise NotImplementedError

    def open(self):
        raise NotImplementedError


class RealDocument(Document):
    def __init__(self, name):
        self.name = name
        print(f"Loading: {name}...")

    def get_name(self):
        return self.name

    def open(self):
        print(f"Opening: {self.name}")


class SecureDocumentProxy(Document):
    def __init__(self, name, user_role):
        self.name = name
        self.user_role = user_role
        self.real_doc = None

    def get_name(self):
        return self.name

    def open(self):
        if not self._has_access():
            print(f"SecureProxy: ACCESS DENIED for {self.name} (role: {self.user_role})")
            return
        if self.real_doc is None:
            self.real_doc = RealDocument(self.name)
        self.real_doc.open()

    def _has_access(self):
        print(f"SecureProxy: Checking role '{self.user_role}' for {self.name}")
        return self.user_role == "ADMIN" or "confidential" not in self.name


def main():
    admin_doc = SecureDocumentProxy("confidential_report.pdf", "ADMIN")
    admin_doc.open()

    user_doc = SecureDocumentProxy("confidential_report.pdf", "USER")
    user_doc.open()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SecureProxyDemo.main(args);
    }
}

interface Document {
    String getName();
    void open();
}

class RealDocument implements Document {
    private String name;

    public RealDocument(String name) {
        this.name = name;
        System.out.println("Loading: " + name + "...");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        System.out.println("Opening: " + name);
    }
}

class SecureDocumentProxy implements Document {
    private String name;
    private String userRole;
    private RealDocument realDoc;

    public SecureDocumentProxy(String name, String userRole) {
        this.name = name;
        this.userRole = userRole;
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (!hasAccess()) {
            System.out.println("SecureProxy: ACCESS DENIED for " + name + " (role: " + userRole + ")");
            return;
        }
        if (realDoc == null) {
            realDoc = new RealDocument(name);
        }
        realDoc.open();
    }

    private boolean hasAccess() {
        System.out.println("SecureProxy: Checking role '" + userRole + "' for " + name);
        return "ADMIN".equals(userRole) || !name.contains("confidential");
    }
}

class SecureProxyDemo {
    public static void main(String[] args) {
        Document adminDoc = new SecureDocumentProxy("confidential_report.pdf", "ADMIN");
        adminDoc.open();

        Document userDoc = new SecureDocumentProxy("confidential_report.pdf", "USER");
        userDoc.open();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Document {
public:
    virtual std::string getName() = 0;
    virtual void open() = 0;
    virtual ~Document() = default;
};

class RealDocument : public Document {
private:
    std::string name;

public:
    RealDocument(const std::string& name) : name(name) {
        std::cout << "Loading: " << name << "..." << std::endl;
    }

    std::string getName() override { return name; }

    void open() override {
        std::cout << "Opening: " << name << std::endl;
    }
};

class SecureDocumentProxy : public Document {
private:
    std::string name;
    std::string userRole;
    std::unique_ptr<RealDocument> realDoc;

    bool hasAccess() {
        std::cout << "SecureProxy: Checking role '" << userRole << "' for " << name << std::endl;
        return userRole == "ADMIN" || name.find("confidential") == std::string::npos;
    }

public:
    SecureDocumentProxy(const std::string& name, const std::string& userRole)
        : name(name), userRole(userRole) {}

    std::string getName() override { return name; }

    void open() override {
        if (!hasAccess()) {
            std::cout << "SecureProxy: ACCESS DENIED for " << name << " (role: " << userRole << ")" << std::endl;
            return;
        }
        if (!realDoc) {
            realDoc = std::make_unique<RealDocument>(name);
        }
        realDoc->open();
    }
};

int main() {
    std::unique_ptr<Document> adminDoc = std::make_unique<SecureDocumentProxy>("confidential_report.pdf", "ADMIN");
    adminDoc->open();

    std::unique_ptr<Document> userDoc = std::make_unique<SecureDocumentProxy>("confidential_report.pdf", "USER");
    userDoc->open();

    return 0;
}

```

**csharp**

```csharp
using System;

interface Document
{
    string GetName();
    void Open();
}

class RealDocument : Document
{
    private string name;

    public RealDocument(string name)
    {
        this.name = name;
        Console.WriteLine("Loading: " + name + "...");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

class SecureDocumentProxy : Document
{
    private string name;
    private string userRole;
    private RealDocument realDoc;

    public SecureDocumentProxy(string name, string userRole)
    {
        this.name = name;
        this.userRole = userRole;
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        if (!HasAccess())
        {
            Console.WriteLine("SecureProxy: ACCESS DENIED for " + name + " (role: " + userRole + ")");
            return;
        }
        if (realDoc == null)
        {
            realDoc = new RealDocument(name);
        }
        realDoc.Open();
    }

    private bool HasAccess()
    {
        Console.WriteLine("SecureProxy: Checking role '" + userRole + "' for " + name);
        return "ADMIN" == userRole || !name.Contains("confidential");
    }
}

public class SecureProxyDemo
{
    public static void Main(string[] args)
    {
        Document adminDoc = new SecureDocumentProxy("confidential_report.pdf", "ADMIN");
        adminDoc.Open();

        Document userDoc = new SecureDocumentProxy("confidential_report.pdf", "USER");
        userDoc.Open();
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

type Document interface {
	GetName() string
	Open()
}

type RealDocument struct {
	name string
}

func NewRealDocument(name string) *RealDocument {
	d := &RealDocument{name: name}
	fmt.Println("Loading: " + name + "...")
	return d
}

func (d *RealDocument) GetName() string {
	return d.name
}

func (d *RealDocument) Open() {
	fmt.Println("Opening: " + d.name)
}

type SecureDocumentProxy struct {
	name     string
	userRole string
	realDoc  *RealDocument
}

func NewSecureDocumentProxy(name, userRole string) *SecureDocumentProxy {
	return &SecureDocumentProxy{name: name, userRole: userRole}
}

func (p *SecureDocumentProxy) GetName() string {
	return p.name
}

func (p *SecureDocumentProxy) Open() {
	if !p.hasAccess() {
		fmt.Println("SecureProxy: ACCESS DENIED for " + p.name + " (role: " + p.userRole + ")")
		return
	}
	if p.realDoc == nil {
		p.realDoc = NewRealDocument(p.name)
	}
	p.realDoc.Open()
}

func (p *SecureDocumentProxy) hasAccess() bool {
	fmt.Println("SecureProxy: Checking role '" + p.userRole + "' for " + p.name)
	return p.userRole == "ADMIN" || !strings.Contains(p.name, "confidential")
}

func main() {
	var adminDoc Document = NewSecureDocumentProxy("confidential_report.pdf", "ADMIN")
	adminDoc.Open()

	var userDoc Document = NewSecureDocumentProxy("confidential_report.pdf", "USER")
	userDoc.Open()
}

```

The `Document` interface is completely untouched. An admin gets through every time. A regular user gets blocked the moment the filename contains "confidential".

---

**2. Adding a Logging Proxy**

A logging proxy silently wraps every method call and records it for auditing, debugging, or usage tracking. It captures a timestamp before and after each operation so you have a full trail of activity.

**javascript**

```javascript
class LoggingDocumentProxy implements Document {
    private Document wrappedDoc;

    public LoggingDocumentProxy(Document wrappedDoc) {
        this.wrappedDoc = wrappedDoc;
    }

    @Override
    public String getName() {
        return wrappedDoc.getName();
    }

    @Override
    public void open() {
        System.out.println("[LOG " + new java.util.Date() + "] open() called for " + getName());
        wrappedDoc.open();
        System.out.println("[LOG " + new java.util.Date() + "] open() completed for " + getName());
    }
}
```

**python**

```python
class Document:
    def get_name(self):
        raise NotImplementedError

    def open(self):
        raise NotImplementedError


class RealDocument(Document):
    def __init__(self, name):
        self.name = name
        print(f"Loading: {name}...")

    def get_name(self):
        return self.name

    def open(self):
        print(f"Opening: {self.name}")


class DocumentProxy(Document):
    def __init__(self, name):
        self.name = name
        self.real_doc = None

    def get_name(self):
        return self.name

    def open(self):
        if self.real_doc is None:
            self.real_doc = RealDocument(self.name)
        self.real_doc.open()


class LoggingDocumentProxy(Document):
    def __init__(self, wrapped_doc):
        self.wrapped_doc = wrapped_doc

    def get_name(self):
        return self.wrapped_doc.get_name()

    def open(self):
        print(f"[LOG] open() called for {self.get_name()}")
        self.wrapped_doc.open()
        print(f"[LOG] open() completed for {self.get_name()}")


def main():
    doc = LoggingDocumentProxy(DocumentProxy("resume.pdf"))
    doc.open()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        LoggingProxyDemo.main(args);
    }
}

interface Document {
    String getName();
    void open();
}

class RealDocument implements Document {
    private String name;

    public RealDocument(String name) {
        this.name = name;
        System.out.println("Loading: " + name + "...");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        System.out.println("Opening: " + name);
    }
}

class DocumentProxy implements Document {
    private String name;
    private RealDocument realDoc;

    public DocumentProxy(String name) {
        this.name = name;
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (realDoc == null) {
            realDoc = new RealDocument(name);
        }
        realDoc.open();
    }
}

class LoggingDocumentProxy implements Document {
    private Document wrappedDoc;

    public LoggingDocumentProxy(Document wrappedDoc) {
        this.wrappedDoc = wrappedDoc;
    }

    @Override
    public String getName() {
        return wrappedDoc.getName();
    }

    @Override
    public void open() {
        System.out.println("[LOG] open() called for " + getName());
        wrappedDoc.open();
        System.out.println("[LOG] open() completed for " + getName());
    }
}

class LoggingProxyDemo {
    public static void main(String[] args) {
        Document doc = new LoggingDocumentProxy(new DocumentProxy("resume.pdf"));
        doc.open();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Document {
public:
    virtual std::string getName() = 0;
    virtual void open() = 0;
    virtual ~Document() = default;
};

class RealDocument : public Document {
private:
    std::string name;

public:
    RealDocument(const std::string& name) : name(name) {
        std::cout << "Loading: " << name << "..." << std::endl;
    }

    std::string getName() override { return name; }

    void open() override {
        std::cout << "Opening: " << name << std::endl;
    }
};

class DocumentProxy : public Document {
private:
    std::string name;
    std::unique_ptr<RealDocument> realDoc;

public:
    DocumentProxy(const std::string& name) : name(name) {}

    std::string getName() override { return name; }

    void open() override {
        if (!realDoc) {
            realDoc = std::make_unique<RealDocument>(name);
        }
        realDoc->open();
    }
};

class LoggingDocumentProxy : public Document {
private:
    std::shared_ptr<Document> wrappedDoc;

public:
    LoggingDocumentProxy(std::shared_ptr<Document> wrappedDoc) : wrappedDoc(wrappedDoc) {}

    std::string getName() override { return wrappedDoc->getName(); }

    void open() override {
        std::cout << "[LOG] open() called for " << getName() << std::endl;
        wrappedDoc->open();
        std::cout << "[LOG] open() completed for " << getName() << std::endl;
    }
};

int main() {
    std::shared_ptr<Document> inner = std::make_shared<DocumentProxy>("resume.pdf");
    LoggingDocumentProxy doc(inner);
    doc.open();

    return 0;
}

```

**csharp**

```csharp
using System;

interface Document
{
    string GetName();
    void Open();
}

class RealDocument : Document
{
    private string name;

    public RealDocument(string name)
    {
        this.name = name;
        Console.WriteLine("Loading: " + name + "...");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

class DocumentProxy : Document
{
    private string name;
    private RealDocument realDoc;

    public DocumentProxy(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        if (realDoc == null)
        {
            realDoc = new RealDocument(name);
        }
        realDoc.Open();
    }
}

class LoggingDocumentProxy : Document
{
    private Document wrappedDoc;

    public LoggingDocumentProxy(Document wrappedDoc)
    {
        this.wrappedDoc = wrappedDoc;
    }

    public string GetName()
    {
        return wrappedDoc.GetName();
    }

    public void Open()
    {
        Console.WriteLine("[LOG] open() called for " + GetName());
        wrappedDoc.Open();
        Console.WriteLine("[LOG] open() completed for " + GetName());
    }
}

public class LoggingProxyDemo
{
    public static void Main(string[] args)
    {
        Document doc = new LoggingDocumentProxy(new DocumentProxy("resume.pdf"));
        doc.Open();
    }
}

```

**go**

```go
package main

import "fmt"

type Document interface {
	GetName() string
	Open()
}

type RealDocument struct {
	name string
}

func NewRealDocument(name string) *RealDocument {
	d := &RealDocument{name: name}
	fmt.Println("Loading: " + name + "...")
	return d
}

func (d *RealDocument) GetName() string {
	return d.name
}

func (d *RealDocument) Open() {
	fmt.Println("Opening: " + d.name)
}

type DocumentProxy struct {
	name    string
	realDoc *RealDocument
}

func NewDocumentProxy(name string) *DocumentProxy {
	return &DocumentProxy{name: name}
}

func (p *DocumentProxy) GetName() string {
	return p.name
}

func (p *DocumentProxy) Open() {
	if p.realDoc == nil {
		p.realDoc = NewRealDocument(p.name)
	}
	p.realDoc.Open()
}

type LoggingDocumentProxy struct {
	wrappedDoc Document
}

func NewLoggingDocumentProxy(wrappedDoc Document) *LoggingDocumentProxy {
	return &LoggingDocumentProxy{wrappedDoc: wrappedDoc}
}

func (p *LoggingDocumentProxy) GetName() string {
	return p.wrappedDoc.GetName()
}

func (p *LoggingDocumentProxy) Open() {
	fmt.Println("[LOG] open() called for " + p.GetName())
	p.wrappedDoc.Open()
	fmt.Println("[LOG] open() completed for " + p.GetName())
}

func main() {
	var doc Document = NewLoggingDocumentProxy(NewDocumentProxy("resume.pdf"))
	doc.Open()
}

```

Notice the logging proxy wraps any`Document`, not just`RealDocument`. You can stack it directly on top of the virtual proxy like this:

**javascript**

```javascript
Document doc = new LoggingDocumentProxy(new DocumentProxy("resume.pdf"));
```

**python**

```python
class Document:
    def get_name(self):
        raise NotImplementedError

    def open(self):
        raise NotImplementedError


class RealDocument(Document):
    def __init__(self, name):
        self.name = name
        print(f"Loading: {name}...")

    def get_name(self):
        return self.name

    def open(self):
        print(f"Opening: {self.name}")


class DocumentProxy(Document):
    def __init__(self, name):
        self.name = name
        self.real_doc = None

    def get_name(self):
        return self.name

    def open(self):
        if self.real_doc is None:
            self.real_doc = RealDocument(self.name)
        self.real_doc.open()


class LoggingDocumentProxy(Document):
    def __init__(self, wrapped_doc):
        self.wrapped_doc = wrapped_doc

    def get_name(self):
        return self.wrapped_doc.get_name()

    def open(self):
        print(f"[LOG] open() called for {self.get_name()}")
        self.wrapped_doc.open()
        print(f"[LOG] open() completed for {self.get_name()}")


def main():
    doc = LoggingDocumentProxy(DocumentProxy("resume.pdf"))
    doc.open()


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Document doc = new LoggingDocumentProxy(new DocumentProxy("resume.pdf"));
        doc.open();
    }
}

interface Document {
    String getName();
    void open();
}

class RealDocument implements Document {
    private String name;

    public RealDocument(String name) {
        this.name = name;
        System.out.println("Loading: " + name + "...");
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        System.out.println("Opening: " + name);
    }
}

class DocumentProxy implements Document {
    private String name;
    private RealDocument realDoc;

    public DocumentProxy(String name) {
        this.name = name;
    }

    @Override
    public String getName() {
        return name;
    }

    @Override
    public void open() {
        if (realDoc == null) {
            realDoc = new RealDocument(name);
        }
        realDoc.open();
    }
}

class LoggingDocumentProxy implements Document {
    private Document wrappedDoc;

    public LoggingDocumentProxy(Document wrappedDoc) {
        this.wrappedDoc = wrappedDoc;
    }

    @Override
    public String getName() {
        return wrappedDoc.getName();
    }

    @Override
    public void open() {
        System.out.println("[LOG] open() called for " + getName());
        wrappedDoc.open();
        System.out.println("[LOG] open() completed for " + getName());
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Document {
public:
    virtual std::string getName() = 0;
    virtual void open() = 0;
    virtual ~Document() = default;
};

class RealDocument : public Document {
private:
    std::string name;

public:
    RealDocument(const std::string& name) : name(name) {
        std::cout << "Loading: " << name << "..." << std::endl;
    }

    std::string getName() override { return name; }

    void open() override {
        std::cout << "Opening: " << name << std::endl;
    }
};

class DocumentProxy : public Document {
private:
    std::string name;
    std::unique_ptr<RealDocument> realDoc;

public:
    DocumentProxy(const std::string& name) : name(name) {}

    std::string getName() override { return name; }

    void open() override {
        if (!realDoc) {
            realDoc = std::make_unique<RealDocument>(name);
        }
        realDoc->open();
    }
};

class LoggingDocumentProxy : public Document {
private:
    std::shared_ptr<Document> wrappedDoc;

public:
    LoggingDocumentProxy(std::shared_ptr<Document> wrappedDoc) : wrappedDoc(wrappedDoc) {}

    std::string getName() override { return wrappedDoc->getName(); }

    void open() override {
        std::cout << "[LOG] open() called for " << getName() << std::endl;
        wrappedDoc->open();
        std::cout << "[LOG] open() completed for " << getName() << std::endl;
    }
};

int main() {
    std::shared_ptr<Document> doc = std::make_shared<LoggingDocumentProxy>(std::make_shared<DocumentProxy>("resume.pdf"));
    doc->open();

    return 0;
}

```

**csharp**

```csharp
using System;

interface Document
{
    string GetName();
    void Open();
}

class RealDocument : Document
{
    private string name;

    public RealDocument(string name)
    {
        this.name = name;
        Console.WriteLine("Loading: " + name + "...");
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        Console.WriteLine("Opening: " + name);
    }
}

class DocumentProxy : Document
{
    private string name;
    private RealDocument realDoc;

    public DocumentProxy(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }

    public void Open()
    {
        if (realDoc == null)
        {
            realDoc = new RealDocument(name);
        }
        realDoc.Open();
    }
}

class LoggingDocumentProxy : Document
{
    private Document wrappedDoc;

    public LoggingDocumentProxy(Document wrappedDoc)
    {
        this.wrappedDoc = wrappedDoc;
    }

    public string GetName()
    {
        return wrappedDoc.GetName();
    }

    public void Open()
    {
        Console.WriteLine("[LOG] open() called for " + GetName());
        wrappedDoc.Open();
        Console.WriteLine("[LOG] open() completed for " + GetName());
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Document doc = new LoggingDocumentProxy(new DocumentProxy("resume.pdf"));
        doc.Open();
    }
}

```

**go**

```go
package main

import "fmt"

type Document interface {
	GetName() string
	Open()
}

type RealDocument struct {
	name string
}

func NewRealDocument(name string) *RealDocument {
	d := &RealDocument{name: name}
	fmt.Println("Loading: " + name + "...")
	return d
}

func (d *RealDocument) GetName() string {
	return d.name
}

func (d *RealDocument) Open() {
	fmt.Println("Opening: " + d.name)
}

type DocumentProxy struct {
	name    string
	realDoc *RealDocument
}

func NewDocumentProxy(name string) *DocumentProxy {
	return &DocumentProxy{name: name}
}

func (p *DocumentProxy) GetName() string {
	return p.name
}

func (p *DocumentProxy) Open() {
	if p.realDoc == nil {
		p.realDoc = NewRealDocument(p.name)
	}
	p.realDoc.Open()
}

type LoggingDocumentProxy struct {
	wrappedDoc Document
}

func NewLoggingDocumentProxy(wrappedDoc Document) *LoggingDocumentProxy {
	return &LoggingDocumentProxy{wrappedDoc: wrappedDoc}
}

func (p *LoggingDocumentProxy) GetName() string {
	return p.wrappedDoc.GetName()
}

func (p *LoggingDocumentProxy) Open() {
	fmt.Println("[LOG] open() called for " + p.GetName())
	p.wrappedDoc.Open()
	fmt.Println("[LOG] open() completed for " + p.GetName())
}

func main() {
	var doc Document = NewLoggingDocumentProxy(NewDocumentProxy("resume.pdf"))
	doc.Open()
}

```

The logging proxy records the call, then passes it down to the virtual proxy, which handles the lazy loading. Each proxy owns exactly one concern and nothing more.

---

## 6. Practical Example: API Request Caching Proxy

To show the Proxy pattern in a completely different domain, let's build an API request caching system. The interface defines a simple fetch operation. The real implementation simulates a slow external API call. The caching proxy stores responses and returns saved results for repeated requests.

![image.png](../images/proxy/1778245785346-10744c8b.png)

**Implementation**

**javascript**

```javascript
import java.util.HashMap;
import java.util.Map;

interface ApiService {
    String fetch(String endpoint);
}

class RealApiService implements ApiService {
    @Override
    public String fetch(String endpoint) {
        System.out.println("RealApi: Calling external API: " + endpoint);
        try {
            Thread.sleep(100);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return "Response from [" + endpoint + "]";
    }
}

class CachingApiProxy implements ApiService {
    private RealApiService realService;
    private Map<String, String> cache = new HashMap<>();

    public CachingApiProxy() {
        this.realService = new RealApiService();
    }

    @Override
    public String fetch(String endpoint) {
        if (cache.containsKey(endpoint)) {
            System.out.println("CachingProxy: Cache HIT for: " + endpoint);
            return cache.get(endpoint);
        }
        System.out.println("CachingProxy: Cache MISS for: " + endpoint);
        String result = realService.fetch(endpoint);
        cache.put(endpoint, result);
        return result;
    }

    public void clearCache() {
        System.out.println("CachingProxy: Cache cleared.");
        cache.clear();
    }
}

public class ApiCacheDemo {
    public static void main(String[] args) {
        CachingApiProxy api = new CachingApiProxy();

        System.out.println("--- First request (cache miss) ---");
        System.out.println(api.fetch("/api/users"));

        System.out.println("\n--- Same request again (cache hit) ---");
        System.out.println(api.fetch("/api/users"));

        System.out.println("\n--- Different request (cache miss) ---");
        System.out.println(api.fetch("/api/products?status=active"));

        System.out.println("\n--- Clear cache and retry ---");
        api.clearCache();
        System.out.println(api.fetch("/api/users"));
    }
}

```

**python**

```python
import time


class ApiService:
    def fetch(self, endpoint):
        raise NotImplementedError


class RealApiService(ApiService):
    def fetch(self, endpoint):
        print(f"RealApi: Calling external API: {endpoint}")
        time.sleep(0.1)
        return f"Response from [{endpoint}]"


class CachingApiProxy(ApiService):
    def __init__(self):
        self.real_service = RealApiService()
        self.cache = {}

    def fetch(self, endpoint):
        if endpoint in self.cache:
            print(f"CachingProxy: Cache HIT for: {endpoint}")
            return self.cache[endpoint]
        print(f"CachingProxy: Cache MISS for: {endpoint}")
        result = self.real_service.fetch(endpoint)
        self.cache[endpoint] = result
        return result

    def clear_cache(self):
        print("CachingProxy: Cache cleared.")
        self.cache.clear()


def main():
    api = CachingApiProxy()

    print("--- First request (cache miss) ---")
    print(api.fetch("/api/users"))

    print("\n--- Same request again (cache hit) ---")
    print(api.fetch("/api/users"))

    print("\n--- Different request (cache miss) ---")
    print(api.fetch("/api/products?status=active"))

    print("\n--- Clear cache and retry ---")
    api.clear_cache()
    print(api.fetch("/api/users"))


if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        ApiCacheDemo.main(args);
    }
}

interface ApiService {
    String fetch(String endpoint);
}

class RealApiService implements ApiService {
    @Override
    public String fetch(String endpoint) {
        System.out.println("RealApi: Calling external API: " + endpoint);
        try {
            Thread.sleep(100);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return "Response from [" + endpoint + "]";
    }
}

class CachingApiProxy implements ApiService {
    private RealApiService realService;
    private Map<String, String> cache = new HashMap<>();

    public CachingApiProxy() {
        this.realService = new RealApiService();
    }

    @Override
    public String fetch(String endpoint) {
        if (cache.containsKey(endpoint)) {
            System.out.println("CachingProxy: Cache HIT for: " + endpoint);
            return cache.get(endpoint);
        }
        System.out.println("CachingProxy: Cache MISS for: " + endpoint);
        String result = realService.fetch(endpoint);
        cache.put(endpoint, result);
        return result;
    }

    public void clearCache() {
        System.out.println("CachingProxy: Cache cleared.");
        cache.clear();
    }
}

class ApiCacheDemo {
    public static void main(String[] args) {
        CachingApiProxy api = new CachingApiProxy();

        System.out.println("--- First request (cache miss) ---");
        System.out.println(api.fetch("/api/users"));

        System.out.println("\n--- Same request again (cache hit) ---");
        System.out.println(api.fetch("/api/users"));

        System.out.println("\n--- Different request (cache miss) ---");
        System.out.println(api.fetch("/api/products?status=active"));

        System.out.println("\n--- Clear cache and retry ---");
        api.clearCache();
        System.out.println(api.fetch("/api/users"));
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <thread>
#include <chrono>

class ApiService {
public:
    virtual std::string fetch(const std::string& endpoint) = 0;
    virtual ~ApiService() = default;
};

class RealApiService : public ApiService {
public:
    std::string fetch(const std::string& endpoint) override {
        std::cout << "RealApi: Calling external API: " << endpoint << std::endl;
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
        return "Response from [" + endpoint + "]";
    }
};

class CachingApiProxy : public ApiService {
private:
    RealApiService realService;
    std::unordered_map<std::string, std::string> cache;

public:
    std::string fetch(const std::string& endpoint) override {
        auto it = cache.find(endpoint);
        if (it != cache.end()) {
            std::cout << "CachingProxy: Cache HIT for: " << endpoint << std::endl;
            return it->second;
        }
        std::cout << "CachingProxy: Cache MISS for: " << endpoint << std::endl;
        std::string result = realService.fetch(endpoint);
        cache[endpoint] = result;
        return result;
    }

    void clearCache() {
        std::cout << "CachingProxy: Cache cleared." << std::endl;
        cache.clear();
    }
};

int main() {
    CachingApiProxy api;

    std::cout << "--- First request (cache miss) ---" << std::endl;
    std::cout << api.fetch("/api/users") << std::endl;

    std::cout << "\n--- Same request again (cache hit) ---" << std::endl;
    std::cout << api.fetch("/api/users") << std::endl;

    std::cout << "\n--- Different request (cache miss) ---" << std::endl;
    std::cout << api.fetch("/api/products?status=active") << std::endl;

    std::cout << "\n--- Clear cache and retry ---" << std::endl;
    api.clearCache();
    std::cout << api.fetch("/api/users") << std::endl;

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

interface ApiService
{
    string Fetch(string endpoint);
}

class RealApiService : ApiService
{
    public string Fetch(string endpoint)
    {
        Console.WriteLine("RealApi: Calling external API: " + endpoint);
        Thread.Sleep(100);
        return "Response from [" + endpoint + "]";
    }
}

class CachingApiProxy : ApiService
{
    private RealApiService realService;
    private Dictionary<string, string> cache = new Dictionary<string, string>();

    public CachingApiProxy()
    {
        this.realService = new RealApiService();
    }

    public string Fetch(string endpoint)
    {
        if (cache.ContainsKey(endpoint))
        {
            Console.WriteLine("CachingProxy: Cache HIT for: " + endpoint);
            return cache[endpoint];
        }
        Console.WriteLine("CachingProxy: Cache MISS for: " + endpoint);
        string result = realService.Fetch(endpoint);
        cache[endpoint] = result;
        return result;
    }

    public void ClearCache()
    {
        Console.WriteLine("CachingProxy: Cache cleared.");
        cache.Clear();
    }
}

public class ApiCacheDemo
{
    public static void Main(string[] args)
    {
        CachingApiProxy api = new CachingApiProxy();

        Console.WriteLine("--- First request (cache miss) ---");
        Console.WriteLine(api.Fetch("/api/users"));

        Console.WriteLine("\n--- Same request again (cache hit) ---");
        Console.WriteLine(api.Fetch("/api/users"));

        Console.WriteLine("\n--- Different request (cache miss) ---");
        Console.WriteLine(api.Fetch("/api/products?status=active"));

        Console.WriteLine("\n--- Clear cache and retry ---");
        api.ClearCache();
        Console.WriteLine(api.Fetch("/api/users"));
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

type ApiService interface {
	Fetch(endpoint string) string
}

type RealApiService struct{}

func (s *RealApiService) Fetch(endpoint string) string {
	fmt.Println("RealApi: Calling external API: " + endpoint)
	time.Sleep(100 * time.Millisecond)
	return "Response from [" + endpoint + "]"
}

type CachingApiProxy struct {
	realService *RealApiService
	cache       map[string]string
}

func NewCachingApiProxy() *CachingApiProxy {
	return &CachingApiProxy{realService: &RealApiService{}, cache: make(map[string]string)}
}

func (p *CachingApiProxy) Fetch(endpoint string) string {
	if result, ok := p.cache[endpoint]; ok {
		fmt.Println("CachingProxy: Cache HIT for: " + endpoint)
		return result
	}
	fmt.Println("CachingProxy: Cache MISS for: " + endpoint)
	result := p.realService.Fetch(endpoint)
	p.cache[endpoint] = result
	return result
}

func (p *CachingApiProxy) ClearCache() {
	fmt.Println("CachingProxy: Cache cleared.")
	p.cache = make(map[string]string)
}

func main() {
	api := NewCachingApiProxy()

	fmt.Println("--- First request (cache miss) ---")
	fmt.Println(api.Fetch("/api/users"))

	fmt.Println("\n--- Same request again (cache hit) ---")
	fmt.Println(api.Fetch("/api/users"))

	fmt.Println("\n--- Different request (cache miss) ---")
	fmt.Println(api.Fetch("/api/products?status=active"))

	fmt.Println("\n--- Clear cache and retry ---")
	api.ClearCache()
	fmt.Println(api.Fetch("/api/users"))
}

```

**javascript**

```javascript
--- First request (cache miss) ---
CachingProxy: Cache MISS for: /api/users
RealApi: Calling external API: /api/users
Response from [/api/users]

--- Same request again (cache hit) ---
CachingProxy: Cache HIT for: /api/users
Response from [/api/users]

--- Different request (cache miss) ---
CachingProxy: Cache MISS for: /api/products?status=active
RealApi: Calling external API: /api/products?status=active
Response from [/api/products?status=active]

--- Clear cache and retry ---
CachingProxy: Cache cleared.
CachingProxy: Cache MISS for: /api/users
RealApi: Calling external API: /api/users
Response from [/api/users]
```

The first request takes a full 100 milliseconds hitting the external API. The identical second request comes back instantly from cache. Once the cache is cleared, the same endpoint hits the real API again. The client works through the`ApiService`interface the entire time, completely unaware that caching is happening underneath.
