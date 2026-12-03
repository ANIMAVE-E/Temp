# Dependency Inversion Principle (DIP)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/dip

Have you ever tried to unit test your business logic… only to realize it needed a real database just to run?

Or changed how data is stored… and ended up rewriting code that had nothing to do with storage?

If yes, your business logic is too tightly coupled to your implementation details. And the principle being violated is the **Dependency Inversion Principle (DIP).**

DIP is the **"D"** in **SOLID.** The idea is simple:

> **High-level modules should not depend on low-level modules. Both should depend on abstractions.**

Your business logic should never care whether data lives in MySQL or MongoDB, or whether emails go through SendGrid or Mailgun. Those are details. Business logic shouldn't be hardwired to details.

This chapter covers what DIP really means, why tight coupling kills flexibility, how abstractions fix it, and the mistakes to avoid along the way.

Let's start with a real example.

---

## 1. The Problem: A Tightly Coupled ReportService

Imagine you are building a `ReportService`. Your first task is to generate reports and export them as PDF files. So you write something like this.

Here is the low-level module, a `PDFExporter` that knows how to generate PDF files.

**javascript**

```javascript
class PDFExporter {
    public void exportAsPDF(String reportTitle, String reportContent) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Generating PDF for report: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual PDF generation logic ...
        System.out.println("PDF exported successfully!");
    }
}
```

**python**

```python
class PDFExporter:
    def export_as_pdf(self, report_title, report_content):
        print("Initializing PDF engine...")
        print(f"Generating PDF for report: {report_title}")
        print(f"Content: {report_content}")
        # ... actual PDF generation logic ...
        print("PDF exported successfully!")


if __name__ == "__main__":
    PDFExporter().export_as_pdf("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new PDFExporter().exportAsPDF("Sales Report", "Total Sales: $85000");
    }
}

class PDFExporter {
    public void exportAsPDF(String reportTitle, String reportContent) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Generating PDF for report: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual PDF generation logic ...
        System.out.println("PDF exported successfully!");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class PDFExporter {
public:
    void exportAsPDF(const string& reportTitle, const string& reportContent) {
        cout << "Initializing PDF engine..." << endl;
        cout << "Generating PDF for report: " << reportTitle << endl;
        cout << "Content: " << reportContent << endl;
        // ... actual PDF generation logic ...
        cout << "PDF exported successfully!" << endl;
    }
};

int main() {
    PDFExporter().exportAsPDF("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

class PDFExporter
{
    public void ExportAsPDF(string reportTitle, string reportContent)
    {
        Console.WriteLine("Initializing PDF engine...");
        Console.WriteLine("Generating PDF for report: " + reportTitle);
        Console.WriteLine("Content: " + reportContent);
        Console.WriteLine("PDF exported successfully!");
    }
}

class Program
{
    static void Main(string[] args)
    {
        new PDFExporter().ExportAsPDF("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type PDFExporter struct{}

func (p *PDFExporter) ExportAsPDF(reportTitle string, reportContent string) {
	fmt.Println("Initializing PDF engine...")
	fmt.Println("Generating PDF for report: " + reportTitle)
	fmt.Println("Content: " + reportContent)
	fmt.Println("PDF exported successfully!")
}

func main() {
	exporter := &PDFExporter{}
	exporter.ExportAsPDF("Sales Report", "Total Sales: $85000")
}
```

And here is the high-level module, the`ReportService`that handles business logic like generating sales reports and inventory summaries.

**javascript**

```javascript
class ReportService {
    private PDFExporter pdfExporter;

    public ReportService() {
        this.pdfExporter = new PDFExporter();
    }

    public void generateSalesReport(String month, double totalSales) {
        System.out.println("Fetching sales data for: " + month);
        String content = "Total Sales for " + month + ": $" + totalSales;
        this.pdfExporter.exportAsPDF("Sales Report - " + month, content);
    }

    public void generateInventoryReport(String warehouseId) {
        System.out.println("Fetching inventory data for warehouse: " + warehouseId);
        String content = "Inventory summary for warehouse: " + warehouseId;
        this.pdfExporter.exportAsPDF("Inventory Report - " + warehouseId, content);
    }
}
```

**python**

```python
class PDFExporter:
    def export_as_pdf(self, report_title, report_content):
        print("Initializing PDF engine...")
        print(f"Generating PDF for report: {report_title}")
        print(f"Content: {report_content}")
        print("PDF exported successfully!")


class ReportService:
    def __init__(self):
        self.pdf_exporter = PDFExporter()

    def generate_sales_report(self, month, total_sales):
        print(f"Fetching sales data for: {month}")
        content = f"Total Sales for {month}: ${total_sales}"
        self.pdf_exporter.export_as_pdf(f"Sales Report - {month}", content)

    def generate_inventory_report(self, warehouse_id):
        print(f"Fetching inventory data for warehouse: {warehouse_id}")
        content = f"Inventory summary for warehouse: {warehouse_id}"
        self.pdf_exporter.export_as_pdf(f"Inventory Report - {warehouse_id}", content)


if __name__ == "__main__":
    report_service = ReportService()
    report_service.generate_sales_report("October", 85000.00)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportService reportService = new ReportService();
        reportService.generateSalesReport("October", 85000.00);
    }
}

class PDFExporter {
    public void exportAsPDF(String reportTitle, String reportContent) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Generating PDF for report: " + reportTitle);
        System.out.println("Content: " + reportContent);
        System.out.println("PDF exported successfully!");
    }
}

class ReportService {
    private PDFExporter pdfExporter;

    public ReportService() {
        this.pdfExporter = new PDFExporter();
    }

    public void generateSalesReport(String month, double totalSales) {
        System.out.println("Fetching sales data for: " + month);
        String content = "Total Sales for " + month + ": $" + totalSales;
        this.pdfExporter.exportAsPDF("Sales Report - " + month, content);
    }

    public void generateInventoryReport(String warehouseId) {
        System.out.println("Fetching inventory data for warehouse: " + warehouseId);
        String content = "Inventory summary for warehouse: " + warehouseId;
        this.pdfExporter.exportAsPDF("Inventory Report - " + warehouseId, content);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <iomanip>
using namespace std;

class PDFExporter {
public:
    void exportAsPDF(const string& reportTitle, const string& reportContent) {
        cout << "Initializing PDF engine..." << endl;
        cout << "Generating PDF for report: " << reportTitle << endl;
        cout << "Content: " << reportContent << endl;
        cout << "PDF exported successfully!" << endl;
    }
};

class ReportService {
    PDFExporter pdfExporter;
public:
    void generateSalesReport(const string& month, double totalSales) {
        cout << "Fetching sales data for: " << month << endl;
        ostringstream amount;
        amount << fixed << setprecision(1) << totalSales;
        string content = "Total Sales for " + month + ": $" + amount.str();
        pdfExporter.exportAsPDF("Sales Report - " + month, content);
    }

    void generateInventoryReport(const string& warehouseId) {
        cout << "Fetching inventory data for warehouse: " << warehouseId << endl;
        string content = "Inventory summary for warehouse: " + warehouseId;
        pdfExporter.exportAsPDF("Inventory Report - " + warehouseId, content);
    }
};

int main() {
    ReportService reportService;
    reportService.generateSalesReport("October", 85000.00);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class PDFExporter
{
    public void ExportAsPDF(string reportTitle, string reportContent)
    {
        Console.WriteLine("Initializing PDF engine...");
        Console.WriteLine("Generating PDF for report: " + reportTitle);
        Console.WriteLine("Content: " + reportContent);
        Console.WriteLine("PDF exported successfully!");
    }
}

class ReportService
{
    private PDFExporter pdfExporter;

    public ReportService()
    {
        this.pdfExporter = new PDFExporter();
    }

    public void GenerateSalesReport(string month, double totalSales)
    {
        Console.WriteLine("Fetching sales data for: " + month);
        string content = "Total Sales for " + month + ": $" + totalSales.ToString("0.0", CultureInfo.InvariantCulture);
        this.pdfExporter.ExportAsPDF("Sales Report - " + month, content);
    }

    public void GenerateInventoryReport(string warehouseId)
    {
        Console.WriteLine("Fetching inventory data for warehouse: " + warehouseId);
        string content = "Inventory summary for warehouse: " + warehouseId;
        this.pdfExporter.ExportAsPDF("Inventory Report - " + warehouseId, content);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ReportService reportService = new ReportService();
        reportService.GenerateSalesReport("October", 85000.00);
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

type PDFExporter struct{}

func (p *PDFExporter) ExportAsPDF(reportTitle string, reportContent string) {
	fmt.Println("Initializing PDF engine...")
	fmt.Println("Generating PDF for report: " + reportTitle)
	fmt.Println("Content: " + reportContent)
	fmt.Println("PDF exported successfully!")
}

type ReportService struct {
	pdfExporter *PDFExporter
}

func NewReportService() *ReportService {
	return &ReportService{pdfExporter: &PDFExporter{}}
}

func (r *ReportService) GenerateSalesReport(month string, totalSales float64) {
	fmt.Println("Fetching sales data for: " + month)
	content := "Total Sales for " + month + ": $" + strconv.FormatFloat(totalSales, 'f', 1, 64)
	r.pdfExporter.ExportAsPDF("Sales Report - "+month, content)
}

func (r *ReportService) GenerateInventoryReport(warehouseID string) {
	fmt.Println("Fetching inventory data for warehouse: " + warehouseID)
	content := "Inventory summary for warehouse: " + warehouseID
	r.pdfExporter.ExportAsPDF("Inventory Report - "+warehouseID, content)
}

func main() {
	reportService := NewReportService()
	reportService.GenerateSalesReport("October", 85000.00)
}
```

At first glance, this seems totally fine. It works, it is readable, and it exports reports.

---

## 2. Why Switching Export Formats Is Painful

Then one day, your client asks:

*"Can we also export reports as Excel sheets and CSV files instead of just PDFs?"*

Suddenly, you have a problem. Your `ReportService` a high-level component handling business logic is tightly coupled to `PDFExporter`, a low-level implementation detail. To support a new format, you would have to:

- Rewrite parts of `ReportService`
- Replace every `pdfExporter` method call with the new exporter
- Change the constructor
- Retest all business logic that never actually changed

And that is just for one format change. Now imagine needing to support PDF, Excel, CSV, and HTML exports or dynamically selecting a format based on user preference. Your `ReportService` would quickly turn into a tangled mess of hardcoded dependencies and `if-else` branches.

This is exactly the kind of pain the **Dependency Inversion Principle (DIP)** helps you avoid.

---

## 3. The Dependency Inversion Principle

Robert C. Martin defines DIP with two clear rules:

1. High-level modules should not depend on low-level modules. Both should depend on abstractions.
2. Abstractions should not depend on details. Details should depend on abstractions.

In plain English: your business logic should never be hardwired to a specific implementation. Both sides should connect through a shared interface and that interface is owned by the high-level module, not the low-level one.

This is what gets "inverted." Without DIP, `ReportService` reaches directly down to `PDFExporter`. With DIP, both `ReportService`and `PDFExporter` point toward a shared abstraction. The business logic defines *what it needs*. The exporter defines *how it delivers it*.

## 4. Before: Direct Dependency

![image.png](../images/dip/1778245772364-5d409638.png)

`ReportService`is hardwired to`PDFExporter`. Any format change forces business logic to change too.

## 5. After: Inverted Dependency

![image.png](../images/dip/1778245772535-8212c1b8.png)

`ReportService` now depends only on the `ReportExporter` interface. Swap PDF for Excel, add CSV support, introduce HTML exports — the business logic never changes.

---

#### Why Does DIP Matter?

**1. Clean Decoupling** `ReportService` no longer cares whether reports go to PDF, Excel, or CSV. It only knows the interface. Implementation details stay where they belong in the implementation.

**2. Flexibility Without Fear** Need a new export format? Write a new class that implements `ReportExporter` and plug it in. Nothing in the business logic needs to be touched.

**3. Testability** You can test `ReportService` in complete isolation by injecting a mock exporter. No PDF engine. No file system. No external dependencies. Just clean, fast, focused tests.

**4. Safer to Maintain** When `PDFExporter` internals change, only `PDFExporter` changes. `ReportService` is shielded behind the abstraction and feels nothing.

**5. Parallel Development** Once the `ReportExporter` interface is defined, one team builds `ReportService` while another builds the exporters completely independently, without blocking each other.

---

## 6. Applying DIP

Let's refactor our `ReportService` step by step using DIP.

**Step 1: Define the Abstraction**

We create an interface that defines what any export mechanism must be able to do. This becomes the shared contract that both sides depend on.

**javascript**

```javascript
interface ReportExporter {
    void export(String reportTitle, String reportContent);
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, report_title, report_content):
        pass


class PDFExporter(ReportExporter):
    def export(self, report_title, report_content):
        print(f"Exporting as PDF: {report_title}")


if __name__ == "__main__":
    exporter = PDFExporter()
    exporter.export("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportExporter exporter = new PDFExporter();
        exporter.export("Sales Report", "Total Sales: $85000");
    }
}

interface ReportExporter {
    void export(String reportTitle, String reportContent);
}

class PDFExporter implements ReportExporter {
    public void export(String reportTitle, String reportContent) {
        System.out.println("Exporting as PDF: " + reportTitle);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& reportTitle, const string& reportContent) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& reportTitle, const string& reportContent) override {
        cout << "Exporting as PDF: " << reportTitle << endl;
    }
};

int main() {
    PDFExporter exporter;
    exporter.exportReport("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string reportTitle, string reportContent);
}

class PDFExporter : ReportExporter
{
    public void Export(string reportTitle, string reportContent)
    {
        Console.WriteLine("Exporting as PDF: " + reportTitle);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ReportExporter exporter = new PDFExporter();
        exporter.Export("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type ReportExporter interface {
	Export(reportTitle string, reportContent string)
}

type PDFExporter struct{}

func (e *PDFExporter) Export(reportTitle string, reportContent string) {
	fmt.Println("Exporting as PDF: " + reportTitle)
}

func main() {
	var exporter ReportExporter = &PDFExporter{}
	exporter.Export("Sales Report", "Total Sales: $85000")
}
```

**Step 2: Concrete Implementations**

Now each exporter implements the interface in its own way. They all honor the same contract but deliver it differently.

**PDF Exporter**

**javascript**

```javascript
class PDFExporter implements ReportExporter {
    @Override
    public void export(String reportTitle, String reportContent) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Exporting report as PDF: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual PDF generation logic ...
        System.out.println("PDF exported successfully!");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, report_title, report_content):
        pass


class PDFExporter(ReportExporter):
    def export(self, report_title, report_content):
        print("Initializing PDF engine...")
        print(f"Exporting report as PDF: {report_title}")
        print(f"Content: {report_content}")
        # ... actual PDF generation logic ...
        print("PDF exported successfully!")


if __name__ == "__main__":
    exporter = PDFExporter()
    exporter.export("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PDFExporter exporter = new PDFExporter();
        exporter.export("Sales Report", "Total Sales: $85000");
    }
}

interface ReportExporter {
    void export(String reportTitle, String reportContent);
}

class PDFExporter implements ReportExporter {
    @Override
    public void export(String reportTitle, String reportContent) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Exporting report as PDF: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual PDF generation logic ...
        System.out.println("PDF exported successfully!");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& reportTitle, const string& reportContent) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& reportTitle, const string& reportContent) override {
        cout << "Initializing PDF engine..." << endl;
        cout << "Exporting report as PDF: " << reportTitle << endl;
        cout << "Content: " << reportContent << endl;
        // ... actual PDF generation logic ...
        cout << "PDF exported successfully!" << endl;
    }
};

int main() {
    PDFExporter exporter;
    exporter.exportReport("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string reportTitle, string reportContent);
}

class PDFExporter : ReportExporter
{
    public void Export(string reportTitle, string reportContent)
    {
        Console.WriteLine("Initializing PDF engine...");
        Console.WriteLine("Exporting report as PDF: " + reportTitle);
        Console.WriteLine("Content: " + reportContent);
        Console.WriteLine("PDF exported successfully!");
    }
}

class Program
{
    static void Main(string[] args)
    {
        PDFExporter exporter = new PDFExporter();
        exporter.Export("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type ReportExporter interface {
	Export(reportTitle string, reportContent string)
}

type PDFExporter struct{}

func (e *PDFExporter) Export(reportTitle string, reportContent string) {
	fmt.Println("Initializing PDF engine...")
	fmt.Println("Exporting report as PDF: " + reportTitle)
	fmt.Println("Content: " + reportContent)
	fmt.Println("PDF exported successfully!")
}

func main() {
	exporter := &PDFExporter{}
	exporter.Export("Sales Report", "Total Sales: $85000")
}
```

Excel Exporter

**javascript**

```javascript
class ExcelExporter implements ReportExporter {
    @Override
    public void export(String reportTitle, String reportContent) {
        System.out.println("Initializing Excel engine...");
        System.out.println("Exporting report as Excel: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual Excel generation logic ...
        System.out.println("Excel file exported successfully!");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, report_title, report_content):
        pass


class ExcelExporter(ReportExporter):
    def export(self, report_title, report_content):
        print("Initializing Excel engine...")
        print(f"Exporting report as Excel: {report_title}")
        print(f"Content: {report_content}")
        # ... actual Excel generation logic ...
        print("Excel file exported successfully!")


if __name__ == "__main__":
    exporter = ExcelExporter()
    exporter.export("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ExcelExporter exporter = new ExcelExporter();
        exporter.export("Sales Report", "Total Sales: $85000");
    }
}

interface ReportExporter {
    void export(String reportTitle, String reportContent);
}

class ExcelExporter implements ReportExporter {
    @Override
    public void export(String reportTitle, String reportContent) {
        System.out.println("Initializing Excel engine...");
        System.out.println("Exporting report as Excel: " + reportTitle);
        System.out.println("Content: " + reportContent);
        // ... actual Excel generation logic ...
        System.out.println("Excel file exported successfully!");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& reportTitle, const string& reportContent) = 0;
    virtual ~ReportExporter() = default;
};

class ExcelExporter : public ReportExporter {
public:
    void exportReport(const string& reportTitle, const string& reportContent) override {
        cout << "Initializing Excel engine..." << endl;
        cout << "Exporting report as Excel: " << reportTitle << endl;
        cout << "Content: " << reportContent << endl;
        // ... actual Excel generation logic ...
        cout << "Excel file exported successfully!" << endl;
    }
};

int main() {
    ExcelExporter exporter;
    exporter.exportReport("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string reportTitle, string reportContent);
}

class ExcelExporter : ReportExporter
{
    public void Export(string reportTitle, string reportContent)
    {
        Console.WriteLine("Initializing Excel engine...");
        Console.WriteLine("Exporting report as Excel: " + reportTitle);
        Console.WriteLine("Content: " + reportContent);
        Console.WriteLine("Excel file exported successfully!");
    }
}

class Program
{
    static void Main(string[] args)
    {
        ExcelExporter exporter = new ExcelExporter();
        exporter.Export("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type ReportExporter interface {
	Export(reportTitle string, reportContent string)
}

type ExcelExporter struct{}

func (e *ExcelExporter) Export(reportTitle string, reportContent string) {
	fmt.Println("Initializing Excel engine...")
	fmt.Println("Exporting report as Excel: " + reportTitle)
	fmt.Println("Content: " + reportContent)
	fmt.Println("Excel file exported successfully!")
}

func main() {
	exporter := &ExcelExporter{}
	exporter.Export("Sales Report", "Total Sales: $85000")
}
```

**Step 3: Update the High-Level Module**

`ReportService` no longer knows about `PDFExporter` or `ExcelExporter`. It only knows about the `ReportExporter` interface. The actual implementation is injected from outside.

This technique is called **Dependency Injection (DI)** and it is the most common way to achieve DIP in practice.

**javascript**

```javascript
class ReportService {
    private final ReportExporter reportExporter; // Depends on the INTERFACE!

    // Dependency is injected via the constructor
    public ReportService(ReportExporter reportExporter) {
        this.reportExporter = reportExporter;
    }

    public void generateSalesReport(String month, double totalSales) {
        System.out.println("Fetching sales data for: " + month);
        String content = "Total Sales for " + month + ": $" + totalSales;
        this.reportExporter.export("Sales Report - " + month, content);
    }

    public void generateInventoryReport(String warehouseId) {
        System.out.println("Fetching inventory data for: " + warehouseId);
        String content = "Inventory summary for warehouse: " + warehouseId;
        this.reportExporter.export("Inventory Report - " + warehouseId, content);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, report_title, report_content):
        pass


class PDFExporter(ReportExporter):
    def export(self, report_title, report_content):
        print(f"Exporting as PDF: {report_title}")


class ReportService:
    # Depends on the INTERFACE! Dependency is injected via the constructor
    def __init__(self, report_exporter):
        self.report_exporter = report_exporter

    def generate_sales_report(self, month, total_sales):
        print(f"Fetching sales data for: {month}")
        content = f"Total Sales for {month}: ${total_sales}"
        self.report_exporter.export(f"Sales Report - {month}", content)

    def generate_inventory_report(self, warehouse_id):
        print(f"Fetching inventory data for: {warehouse_id}")
        content = f"Inventory summary for warehouse: {warehouse_id}"
        self.report_exporter.export(f"Inventory Report - {warehouse_id}", content)


if __name__ == "__main__":
    report_service = ReportService(PDFExporter())
    report_service.generate_sales_report("October", 85000.00)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportService reportService = new ReportService(new PDFExporter());
        reportService.generateSalesReport("October", 85000.00);
    }
}

interface ReportExporter {
    void export(String reportTitle, String reportContent);
}

class PDFExporter implements ReportExporter {
    public void export(String reportTitle, String reportContent) {
        System.out.println("Exporting as PDF: " + reportTitle);
    }
}

class ReportService {
    private final ReportExporter reportExporter; // Depends on the INTERFACE!

    // Dependency is injected via the constructor
    public ReportService(ReportExporter reportExporter) {
        this.reportExporter = reportExporter;
    }

    public void generateSalesReport(String month, double totalSales) {
        System.out.println("Fetching sales data for: " + month);
        String content = "Total Sales for " + month + ": $" + totalSales;
        this.reportExporter.export("Sales Report - " + month, content);
    }

    public void generateInventoryReport(String warehouseId) {
        System.out.println("Fetching inventory data for: " + warehouseId);
        String content = "Inventory summary for warehouse: " + warehouseId;
        this.reportExporter.export("Inventory Report - " + warehouseId, content);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <iomanip>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& reportTitle, const string& reportContent) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& reportTitle, const string& reportContent) override {
        cout << "Exporting as PDF: " << reportTitle << endl;
    }
};

class ReportService {
    ReportExporter& reportExporter; // Depends on the INTERFACE!
public:
    // Dependency is injected via the constructor
    ReportService(ReportExporter& reportExporter) : reportExporter(reportExporter) {}

    void generateSalesReport(const string& month, double totalSales) {
        cout << "Fetching sales data for: " << month << endl;
        ostringstream amount;
        amount << fixed << setprecision(1) << totalSales;
        string content = "Total Sales for " + month + ": $" + amount.str();
        reportExporter.exportReport("Sales Report - " + month, content);
    }

    void generateInventoryReport(const string& warehouseId) {
        cout << "Fetching inventory data for: " << warehouseId << endl;
        string content = "Inventory summary for warehouse: " + warehouseId;
        reportExporter.exportReport("Inventory Report - " + warehouseId, content);
    }
};

int main() {
    PDFExporter pdfExporter;
    ReportService reportService(pdfExporter);
    reportService.generateSalesReport("October", 85000.00);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface ReportExporter
{
    void Export(string reportTitle, string reportContent);
}

class PDFExporter : ReportExporter
{
    public void Export(string reportTitle, string reportContent)
    {
        Console.WriteLine("Exporting as PDF: " + reportTitle);
    }
}

class ReportService
{
    private readonly ReportExporter reportExporter;

    public ReportService(ReportExporter reportExporter)
    {
        this.reportExporter = reportExporter;
    }

    public void GenerateSalesReport(string month, double totalSales)
    {
        Console.WriteLine("Fetching sales data for: " + month);
        string content = "Total Sales for " + month + ": $" + totalSales.ToString("0.0", CultureInfo.InvariantCulture);
        this.reportExporter.Export("Sales Report - " + month, content);
    }

    public void GenerateInventoryReport(string warehouseId)
    {
        Console.WriteLine("Fetching inventory data for: " + warehouseId);
        string content = "Inventory summary for warehouse: " + warehouseId;
        this.reportExporter.Export("Inventory Report - " + warehouseId, content);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ReportService reportService = new ReportService(new PDFExporter());
        reportService.GenerateSalesReport("October", 85000.00);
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

type ReportExporter interface {
	Export(reportTitle string, reportContent string)
}

type PDFExporter struct{}

func (p *PDFExporter) Export(reportTitle string, reportContent string) {
	fmt.Println("Exporting as PDF: " + reportTitle)
}

type ReportService struct {
	reportExporter ReportExporter
}

func NewReportService(reportExporter ReportExporter) *ReportService {
	return &ReportService{reportExporter: reportExporter}
}

func (r *ReportService) GenerateSalesReport(month string, totalSales float64) {
	fmt.Println("Fetching sales data for: " + month)
	content := "Total Sales for " + month + ": $" + strconv.FormatFloat(totalSales, 'f', 1, 64)
	r.reportExporter.Export("Sales Report - "+month, content)
}

func (r *ReportService) GenerateInventoryReport(warehouseID string) {
	fmt.Println("Fetching inventory data for: " + warehouseID)
	content := "Inventory summary for warehouse: " + warehouseID
	r.reportExporter.Export("Inventory Report - "+warehouseID, content)
}

func main() {
	reportService := NewReportService(&PDFExporter{})
	reportService.GenerateSalesReport("October", 85000.00)
}
```

`ReportService` is now completely decoupled from any specific export format. It is flexible, extensible, and easy to test.

**Step 4: Wiring It All Together**

Somewhere near your application entry point, you decide which exporter to use and inject it. This is the only place in your entire codebase that knows about concrete implementations.

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        System.out.println("--- Exporting as PDF ---");
        ReportService pdfReportService = new ReportService(new PDFExporter());
        pdfReportService.generateSalesReport("October", 85000.00);

        System.out.println("\n--- Exporting as Excel ---");
        ReportService excelReportService = new ReportService(new ExcelExporter());
        excelReportService.generateSalesReport("October", 85000.00);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, title, content):
        pass


class PDFExporter(ReportExporter):
    def export(self, title, content):
        print("Initializing PDF engine...")
        print(f"Exporting report as PDF: {title}")
        print(f"Content: {content}")
        print("PDF exported successfully!")


class ExcelExporter(ReportExporter):
    def export(self, title, content):
        print("Initializing Excel engine...")
        print(f"Exporting report as Excel: {title}")
        print(f"Content: {content}")
        print("Excel file exported successfully!")


class ReportService:
    def __init__(self, report_exporter):
        self.report_exporter = report_exporter

    def generate_sales_report(self, month, total_sales):
        print(f"Fetching sales data for: {month}")
        content = f"Total Sales for {month}: ${total_sales}"
        self.report_exporter.export(f"Sales Report - {month}", content)


if __name__ == "__main__":
    print("--- Exporting as PDF ---")
    pdf_report_service = ReportService(PDFExporter())
    pdf_report_service.generate_sales_report("October", 85000.00)

    print("\n--- Exporting as Excel ---")
    excel_report_service = ReportService(ExcelExporter())
    excel_report_service.generate_sales_report("October", 85000.00)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("--- Exporting as PDF ---");
        ReportService pdfReportService = new ReportService(new PDFExporter());
        pdfReportService.generateSalesReport("October", 85000.00);

        System.out.println("\n--- Exporting as Excel ---");
        ReportService excelReportService = new ReportService(new ExcelExporter());
        excelReportService.generateSalesReport("October", 85000.00);
    }
}

interface ReportExporter {
    void export(String title, String content);
}

class PDFExporter implements ReportExporter {
    public void export(String title, String content) {
        System.out.println("Initializing PDF engine...");
        System.out.println("Exporting report as PDF: " + title);
        System.out.println("Content: " + content);
        System.out.println("PDF exported successfully!");
    }
}

class ExcelExporter implements ReportExporter {
    public void export(String title, String content) {
        System.out.println("Initializing Excel engine...");
        System.out.println("Exporting report as Excel: " + title);
        System.out.println("Content: " + content);
        System.out.println("Excel file exported successfully!");
    }
}

class ReportService {
    private final ReportExporter reportExporter;

    public ReportService(ReportExporter reportExporter) {
        this.reportExporter = reportExporter;
    }

    public void generateSalesReport(String month, double totalSales) {
        System.out.println("Fetching sales data for: " + month);
        String content = "Total Sales for " + month + ": $" + totalSales;
        this.reportExporter.export("Sales Report - " + month, content);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <iomanip>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& title, const string& content) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& title, const string& content) override {
        cout << "Initializing PDF engine..." << endl;
        cout << "Exporting report as PDF: " << title << endl;
        cout << "Content: " << content << endl;
        cout << "PDF exported successfully!" << endl;
    }
};

class ExcelExporter : public ReportExporter {
public:
    void exportReport(const string& title, const string& content) override {
        cout << "Initializing Excel engine..." << endl;
        cout << "Exporting report as Excel: " << title << endl;
        cout << "Content: " << content << endl;
        cout << "Excel file exported successfully!" << endl;
    }
};

class ReportService {
    ReportExporter& reportExporter;
public:
    ReportService(ReportExporter& reportExporter) : reportExporter(reportExporter) {}

    void generateSalesReport(const string& month, double totalSales) {
        cout << "Fetching sales data for: " << month << endl;
        ostringstream amount;
        amount << fixed << setprecision(1) << totalSales;
        string content = "Total Sales for " + month + ": $" + amount.str();
        reportExporter.exportReport("Sales Report - " + month, content);
    }
};

int main() {
    cout << "--- Exporting as PDF ---" << endl;
    PDFExporter pdfExporter;
    ReportService pdfReportService(pdfExporter);
    pdfReportService.generateSalesReport("October", 85000.00);

    cout << "\n--- Exporting as Excel ---" << endl;
    ExcelExporter excelExporter;
    ReportService excelReportService(excelExporter);
    excelReportService.generateSalesReport("October", 85000.00);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

interface ReportExporter
{
    void Export(string title, string content);
}

class PDFExporter : ReportExporter
{
    public void Export(string title, string content)
    {
        Console.WriteLine("Initializing PDF engine...");
        Console.WriteLine("Exporting report as PDF: " + title);
        Console.WriteLine("Content: " + content);
        Console.WriteLine("PDF exported successfully!");
    }
}

class ExcelExporter : ReportExporter
{
    public void Export(string title, string content)
    {
        Console.WriteLine("Initializing Excel engine...");
        Console.WriteLine("Exporting report as Excel: " + title);
        Console.WriteLine("Content: " + content);
        Console.WriteLine("Excel file exported successfully!");
    }
}

class ReportService
{
    private readonly ReportExporter reportExporter;

    public ReportService(ReportExporter reportExporter)
    {
        this.reportExporter = reportExporter;
    }

    public void GenerateSalesReport(string month, double totalSales)
    {
        Console.WriteLine("Fetching sales data for: " + month);
        string content = "Total Sales for " + month + ": $" + totalSales.ToString("0.0", CultureInfo.InvariantCulture);
        this.reportExporter.Export("Sales Report - " + month, content);
    }
}

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("--- Exporting as PDF ---");
        ReportService pdfReportService = new ReportService(new PDFExporter());
        pdfReportService.GenerateSalesReport("October", 85000.00);

        Console.WriteLine("\n--- Exporting as Excel ---");
        ReportService excelReportService = new ReportService(new ExcelExporter());
        excelReportService.GenerateSalesReport("October", 85000.00);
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

type ReportExporter interface {
	Export(title string, content string)
}

type PDFExporter struct{}

func (p *PDFExporter) Export(title string, content string) {
	fmt.Println("Initializing PDF engine...")
	fmt.Println("Exporting report as PDF: " + title)
	fmt.Println("Content: " + content)
	fmt.Println("PDF exported successfully!")
}

type ExcelExporter struct{}

func (e *ExcelExporter) Export(title string, content string) {
	fmt.Println("Initializing Excel engine...")
	fmt.Println("Exporting report as Excel: " + title)
	fmt.Println("Content: " + content)
	fmt.Println("Excel file exported successfully!")
}

type ReportService struct {
	reportExporter ReportExporter
}

func NewReportService(reportExporter ReportExporter) *ReportService {
	return &ReportService{reportExporter: reportExporter}
}

func (r *ReportService) GenerateSalesReport(month string, totalSales float64) {
	fmt.Println("Fetching sales data for: " + month)
	content := "Total Sales for " + month + ": $" + strconv.FormatFloat(totalSales, 'f', 1, 64)
	r.reportExporter.Export("Sales Report - "+month, content)
}

func main() {
	fmt.Println("--- Exporting as PDF ---")
	pdfReportService := NewReportService(&PDFExporter{})
	pdfReportService.GenerateSalesReport("October", 85000.00)

	fmt.Println("\n--- Exporting as Excel ---")
	excelReportService := NewReportService(&ExcelExporter{})
	excelReportService.GenerateSalesReport("October", 85000.00)
}
```

Switching from PDF to Excel requires zero changes to `ReportService`. You simply pass a different implementation at the entry point.

Need CSV support tomorrow? Create a `CSVExporter` that implements `ReportExporter` and plug it straight in. The rest of the system never notices.

---

## 7. Common Pitfalls While Applying DIP

DIP is powerful but these are the mistakes that quietly undermine it.

**1. Abstracting Everything**

Not every class needs an interface. Creating a `ReportTitleFormatter` interface for a simple utility that formats strings is overkill. Too many unnecessary abstractions turn your codebase into a maze of indirection where simple logic becomes impossible to trace.

Abstract when it genuinely matters external dependencies, swappable implementations, things you need to mock in tests. Leave stable, internal utilities alone.

---

**2. Leaking Implementation Details Into the Interface**

The mistake is writing an interface like this:

**javascript**

```javascript
interface ReportExporter {
    void export(String title, String content);
    void configurePDFPageSize(String size); // ❌ PDF-specific!
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, title, content):
        pass

    @abstractmethod
    def configure_pdf_page_size(self, size):
        # PDF-specific, this leaks an implementation detail into the shared interface
        pass


# An ExcelExporter is now forced to implement a method that makes no sense for it
class ExcelExporter(ReportExporter):
    def export(self, title, content):
        print(f"Exporting as Excel: {title}")

    def configure_pdf_page_size(self, size):
        raise NotImplementedError("Excel has no PDF page size")


if __name__ == "__main__":
    exporter = ExcelExporter()
    exporter.export("Sales Report", "Total Sales: $85000")
    try:
        exporter.configure_pdf_page_size("A4")
    except NotImplementedError as e:
        print(f"Caught: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ExcelExporter exporter = new ExcelExporter();
        exporter.export("Sales Report", "Total Sales: $85000");
        try {
            exporter.configurePDFPageSize("A4");
        } catch (UnsupportedOperationException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

interface ReportExporter {
    void export(String title, String content);
    void configurePDFPageSize(String size); // PDF-specific, this leaks an implementation detail into the shared interface
}

// An ExcelExporter is now forced to implement a method that makes no sense for it
class ExcelExporter implements ReportExporter {
    public void export(String title, String content) {
        System.out.println("Exporting as Excel: " + title);
    }

    public void configurePDFPageSize(String size) {
        throw new UnsupportedOperationException("Excel has no PDF page size");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& title, const string& content) = 0;
    virtual void configurePDFPageSize(const string& size) = 0; // PDF-specific, leaks an implementation detail
    virtual ~ReportExporter() = default;
};

// An ExcelExporter is now forced to implement a method that makes no sense for it
class ExcelExporter : public ReportExporter {
public:
    void exportReport(const string& title, const string& content) override {
        cout << "Exporting as Excel: " << title << endl;
    }

    void configurePDFPageSize(const string& size) override {
        throw runtime_error("Excel has no PDF page size");
    }
};

int main() {
    ExcelExporter exporter;
    exporter.exportReport("Sales Report", "Total Sales: $85000");
    try {
        exporter.configurePDFPageSize("A4");
    } catch (const runtime_error& e) {
        cout << "Caught: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string title, string content);
    void ConfigurePDFPageSize(string size);
}

class ExcelExporter : ReportExporter
{
    public void Export(string title, string content)
    {
        Console.WriteLine("Exporting as Excel: " + title);
    }

    public void ConfigurePDFPageSize(string size)
    {
        throw new NotSupportedException("Excel has no PDF page size");
    }
}

class Program
{
    static void Main(string[] args)
    {
        ExcelExporter exporter = new ExcelExporter();
        exporter.Export("Sales Report", "Total Sales: $85000");
        try
        {
            exporter.ConfigurePDFPageSize("A4");
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type ReportExporter interface {
	Export(title string, content string)
	ConfigurePDFPageSize(size string) error
}

type ExcelExporter struct{}

func (e *ExcelExporter) Export(title string, content string) {
	fmt.Println("Exporting as Excel: " + title)
}

func (e *ExcelExporter) ConfigurePDFPageSize(size string) error {
	return errors.New("Excel has no PDF page size")
}

func main() {
	exporter := &ExcelExporter{}
	exporter.Export("Sales Report", "Total Sales: $85000")
	if err := exporter.ConfigurePDFPageSize("A4"); err != nil {
		fmt.Println("Caught: " + err.Error())
	}
}
```

The moment your interface mentions PDF-specific settings, it is no longer a neutral contract. It is a leaky abstraction. Your high-level module is now indirectly coupled to a specific implementation exactly what DIP was meant to prevent.

Interfaces should only expose what the high-level module needs. Nothing else.

**3. Interface Owned by the Wrong Side**

If `PDFExporter` defines `IPDFExporter` and then `ReportService` depends on `IPDFExporter` nothing has actually changed. The high-level module is still tied to the low-level module's world.

The abstraction must be defined by the **high-level module** or in a neutral shared layer never by the implementation it is meant to replace.

**4. Injecting Nothing Just Hiding the Dependency**

The most common DIP mistake looks like this:

**javascript**

```javascript
// ❌ Still tightly coupled
public ReportService() {
    this.reportExporter = new PDFExporter();
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, title, content):
        pass


class PDFExporter(ReportExporter):
    def export(self, title, content):
        print(f"Exporting as PDF: {title}")


# Still tightly coupled: the constructor decides the concrete class itself
class ReportService:
    def __init__(self):
        self.report_exporter = PDFExporter()

    def export(self, title, content):
        self.report_exporter.export(title, content)


if __name__ == "__main__":
    service = ReportService()
    service.export("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportService service = new ReportService();
        service.export("Sales Report", "Total Sales: $85000");
    }
}

interface ReportExporter {
    void export(String title, String content);
}

class PDFExporter implements ReportExporter {
    public void export(String title, String content) {
        System.out.println("Exporting as PDF: " + title);
    }
}

// Still tightly coupled: the constructor decides the concrete class itself
class ReportService {
    private ReportExporter reportExporter;

    public ReportService() {
        this.reportExporter = new PDFExporter();
    }

    void export(String title, String content) { reportExporter.export(title, content); }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& title, const string& content) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& title, const string& content) override {
        cout << "Exporting as PDF: " << title << endl;
    }
};

// Still tightly coupled: the constructor decides the concrete class itself
class ReportService {
    unique_ptr<ReportExporter> reportExporter;
public:
    ReportService() : reportExporter(make_unique<PDFExporter>()) {}

    void exportReport(const string& title, const string& content) {
        reportExporter->exportReport(title, content);
    }
};

int main() {
    ReportService service;
    service.exportReport("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string title, string content);
}

class PDFExporter : ReportExporter
{
    public void Export(string title, string content)
    {
        Console.WriteLine("Exporting as PDF: " + title);
    }
}

class ReportService
{
    private ReportExporter reportExporter;

    public ReportService()
    {
        this.reportExporter = new PDFExporter();
    }

    public void Export(string title, string content)
    {
        reportExporter.Export(title, content);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ReportService service = new ReportService();
        service.Export("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type ReportExporter interface {
	Export(title string, content string)
}

type PDFExporter struct{}

func (p *PDFExporter) Export(title string, content string) {
	fmt.Println("Exporting as PDF: " + title)
}

type ReportService struct {
	reportExporter ReportExporter
}

func NewReportService() *ReportService {
	return &ReportService{reportExporter: &PDFExporter{}}
}

func (r *ReportService) Export(title string, content string) {
	r.reportExporter.Export(title, content)
}

func main() {
	service := NewReportService()
	service.Export("Sales Report", "Total Sales: $85000")
}
```

You are depending on an interface in name only. The concrete class is still hardwired inside. True inversion means the dependency comes from **outside **the class through constructor injection, setter injection, or a DI framework like Spring.

**javascript**

```javascript
// ✅ Properly inverted
public ReportService(ReportExporter reportExporter) {
    this.reportExporter = reportExporter;
}
```

**python**

```python
from abc import ABC, abstractmethod


class ReportExporter(ABC):
    @abstractmethod
    def export(self, title, content):
        pass


class PDFExporter(ReportExporter):
    def export(self, title, content):
        print(f"Exporting as PDF: {title}")


# Properly inverted: the concrete class is supplied from outside
class ReportService:
    def __init__(self, report_exporter):
        self.report_exporter = report_exporter

    def export(self, title, content):
        self.report_exporter.export(title, content)


if __name__ == "__main__":
    service = ReportService(PDFExporter())
    service.export("Sales Report", "Total Sales: $85000")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReportService service = new ReportService(new PDFExporter());
        service.export("Sales Report", "Total Sales: $85000");
    }
}

interface ReportExporter {
    void export(String title, String content);
}

class PDFExporter implements ReportExporter {
    public void export(String title, String content) {
        System.out.println("Exporting as PDF: " + title);
    }
}

// Properly inverted: the concrete class is supplied from outside
class ReportService {
    private final ReportExporter reportExporter;

    public ReportService(ReportExporter reportExporter) {
        this.reportExporter = reportExporter;
    }

    void export(String title, String content) { reportExporter.export(title, content); }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ReportExporter {
public:
    virtual void exportReport(const string& title, const string& content) = 0;
    virtual ~ReportExporter() = default;
};

class PDFExporter : public ReportExporter {
public:
    void exportReport(const string& title, const string& content) override {
        cout << "Exporting as PDF: " << title << endl;
    }
};

// Properly inverted: the concrete class is supplied from outside
class ReportService {
    ReportExporter& reportExporter;
public:
    ReportService(ReportExporter& reportExporter) : reportExporter(reportExporter) {}

    void exportReport(const string& title, const string& content) {
        reportExporter.exportReport(title, content);
    }
};

int main() {
    PDFExporter pdfExporter;
    ReportService service(pdfExporter);
    service.exportReport("Sales Report", "Total Sales: $85000");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ReportExporter
{
    void Export(string title, string content);
}

class PDFExporter : ReportExporter
{
    public void Export(string title, string content)
    {
        Console.WriteLine("Exporting as PDF: " + title);
    }
}

class ReportService
{
    private readonly ReportExporter reportExporter;

    public ReportService(ReportExporter reportExporter)
    {
        this.reportExporter = reportExporter;
    }

    public void Export(string title, string content)
    {
        reportExporter.Export(title, content);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ReportService service = new ReportService(new PDFExporter());
        service.Export("Sales Report", "Total Sales: $85000");
    }
}
```

**go**

```go
package main

import "fmt"

type ReportExporter interface {
	Export(title string, content string)
}

type PDFExporter struct{}

func (p *PDFExporter) Export(title string, content string) {
	fmt.Println("Exporting as PDF: " + title)
}

type ReportService struct {
	reportExporter ReportExporter
}

func NewReportService(reportExporter ReportExporter) *ReportService {
	return &ReportService{reportExporter: reportExporter}
}

func (r *ReportService) Export(title string, content string) {
	r.reportExporter.Export(title, content)
}

func main() {
	service := NewReportService(&PDFExporter{})
	service.Export("Sales Report", "Total Sales: $85000")
}
```

If you are still using`new`inside the constructor for a swappable dependency, DIP has not been applied it has just been disguised.

---

## 8. Common Questions About DIP

**"Is DIP the same as Dependency Injection?"**

No but they work together. DIP is the **principle**: depend on abstractions, not concrete classes. Dependency Injection is the **technique** that makes it happen by passing dependencies from outside instead of creating them inside. One is the rule, the other is how you follow it.

**"Is DIP the same as Inversion of Control?"**

Not exactly. Inversion of Control is the broader idea a framework controls your code instead of your code controlling everything. DIP is one specific way to achieve it. Think of IoC as the concept and DIP as one tool that applies it.

**"Do I need an interface for every class?"**

No. Only where it genuinely adds value external systems, swappable implementations, or anything you need to mock in tests. If a class is stable and will never have more than one implementation, skip the abstraction.

**"Doesn't this create too many extra classes?"**

Yes and that's fine. A few extra files in exchange for code that is easier to test, easier to change, and easier for teams to work on independently is always a good trade.

**"Where should interfaces live in my project?"**

With the high-level module that uses them not buried inside the low-level implementation. If `ReportService` defines the contract, `ReportExporter` belongs near `ReportService`. For larger codebases, a shared `contracts` or `api` module works well.
