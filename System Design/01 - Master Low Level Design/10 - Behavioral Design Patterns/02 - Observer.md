# Observer

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/observer

Have you ever subscribed to a YouTube channel?

When the creator uploads every subscriber gets notified automatically. The creator does not call each person individually. They just upload and YouTube handles the rest.

This is the **Observer Pattern.**

> One object changes. Everyone watching gets notified. Automatically.

Without it your code looks like this:

**javascript**

```javascript
emailService.notify(order);
smsService.notify(order);
inventoryService.update(order);
// add new service? modify this class again...
```

**python**

```python
class EmailService:
    def notify(self, order):
        print(f"EmailService: sending email for order {order}")


class SmsService:
    def notify(self, order):
        print(f"SmsService: sending SMS for order {order}")


class InventoryService:
    def update(self, order):
        print(f"InventoryService: updating stock for order {order}")


if __name__ == "__main__":
    email_service = EmailService()
    sms_service = SmsService()
    inventory_service = InventoryService()
    order = "ORD-001"

    email_service.notify(order)
    sms_service.notify(order)
    inventory_service.update(order)
    # add new service? modify this class again...
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        EmailService emailService = new EmailService();
        SmsService smsService = new SmsService();
        InventoryService inventoryService = new InventoryService();
        String order = "ORD-001";

        emailService.notify(order);
        smsService.notify(order);
        inventoryService.update(order);
        // add new service? modify this class again...
    }
}

class EmailService {
    public void notify(String order) {
        System.out.println("EmailService: sending email for order " + order);
    }
}

class SmsService {
    public void notify(String order) {
        System.out.println("SmsService: sending SMS for order " + order);
    }
}

class InventoryService {
    public void update(String order) {
        System.out.println("InventoryService: updating stock for order " + order);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class EmailService {
public:
    void notify(const string& order) {
        cout << "EmailService: sending email for order " << order << endl;
    }
};

class SmsService {
public:
    void notify(const string& order) {
        cout << "SmsService: sending SMS for order " << order << endl;
    }
};

class InventoryService {
public:
    void update(const string& order) {
        cout << "InventoryService: updating stock for order " << order << endl;
    }
};

int main() {
    EmailService emailService;
    SmsService smsService;
    InventoryService inventoryService;
    string order = "ORD-001";

    emailService.notify(order);
    smsService.notify(order);
    inventoryService.update(order);
    // add new service? modify this class again...
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        EmailService emailService = new EmailService();
        SmsService smsService = new SmsService();
        InventoryService inventoryService = new InventoryService();
        string order = "ORD-001";

        emailService.Notify(order);
        smsService.Notify(order);
        inventoryService.Update(order);
        // add new service? modify this class again...
    }
}

class EmailService
{
    public void Notify(string order)
    {
        Console.WriteLine("EmailService: sending email for order " + order);
    }
}

class SmsService
{
    public void Notify(string order)
    {
        Console.WriteLine("SmsService: sending SMS for order " + order);
    }
}

class InventoryService
{
    public void Update(string order)
    {
        Console.WriteLine("InventoryService: updating stock for order " + order);
    }
}
```

**go**

```go
package main

import "fmt"

type EmailService struct{}

func (e *EmailService) notify(order string) {
	fmt.Println("EmailService: sending email for order " + order)
}

type SmsService struct{}

func (s *SmsService) notify(order string) {
	fmt.Println("SmsService: sending SMS for order " + order)
}

type InventoryService struct{}

func (i *InventoryService) update(order string) {
	fmt.Println("InventoryService: updating stock for order " + order)
}

func main() {
	emailService := &EmailService{}
	smsService := &SmsService{}
	inventoryService := &InventoryService{}
	order := "ORD-001"

	emailService.notify(order)
	smsService.notify(order)
	inventoryService.update(order)
	// add new service? modify this class again...
}

```

Every new listener means editing the same class. It never stops growing.

With **Observer**:

**javascript**

```javascript
orderSubject.notifyObservers(order);
// anyone who subscribed gets notified automatically
```

**python**

```python
class OrderSubject:
    def __init__(self):
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def notify_observers(self, order):
        for observer in self.observers:
            observer(order)


if __name__ == "__main__":
    order_subject = OrderSubject()
    order_subject.register(lambda o: print(f"Notified about order: {o}"))

    order = "ORD-001"
    order_subject.notify_observers(order)
    # anyone who subscribed gets notified automatically
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderSubject orderSubject = new OrderSubject();
        orderSubject.register(o -> System.out.println("Notified about order: " + o));

        String order = "ORD-001";
        orderSubject.notifyObservers(order);
        // anyone who subscribed gets notified automatically
    }
}

interface OrderObserver {
    void notify(String order);
}

class OrderSubject {
    private List<OrderObserver> observers = new ArrayList<>();

    public void register(OrderObserver observer) {
        observers.add(observer);
    }

    public void notifyObservers(String order) {
        for (OrderObserver observer : observers) {
            observer.notify(order);
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrderSubject {
    vector<function<void(string)>> observers;
public:
    void registerObserver(function<void(string)> observer) {
        observers.push_back(observer);
    }

    void notifyObservers(const string& order) {
        for (auto& observer : observers) {
            observer(order);
        }
    }
};

int main() {
    OrderSubject orderSubject;
    orderSubject.registerObserver([](string o) { cout << "Notified about order: " << o << endl; });

    string order = "ORD-001";
    orderSubject.notifyObservers(order);
    // anyone who subscribed gets notified automatically
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        OrderSubject orderSubject = new OrderSubject();
        orderSubject.Register(o => Console.WriteLine("Notified about order: " + o));

        string order = "ORD-001";
        orderSubject.NotifyObservers(order);
        // anyone who subscribed gets notified automatically
    }
}

delegate void OrderObserver(string order);

class OrderSubject
{
    private List<OrderObserver> observers = new List<OrderObserver>();

    public void Register(OrderObserver observer)
    {
        observers.Add(observer);
    }

    public void NotifyObservers(string order)
    {
        foreach (OrderObserver observer in observers)
        {
            observer(order);
        }
    }
}
```

**go**

```go
package main

import "fmt"

type OrderObserver func(order string)

type OrderSubject struct {
	observers []OrderObserver
}

func (s *OrderSubject) register(observer OrderObserver) {
	s.observers = append(s.observers, observer)
}

func (s *OrderSubject) notifyObservers(order string) {
	for _, observer := range s.observers {
		observer(order)
	}
}

func main() {
	orderSubject := &OrderSubject{}
	orderSubject.register(func(o string) { fmt.Println("Notified about order: " + o) })

	order := "ORD-001"
	orderSubject.notifyObservers(order)
	// anyone who subscribed gets notified automatically
}

```

Add a listener subscribe. Remove a listener unsubscribe. The subject never changes.

It is useful when:

- Multiple parts of your system react to one change.
- You want to add or remove listeners without touching existing code.
- You need loose coupling between the object that changes and the objects that react.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Stock Price Updates

Imagine you are building a Stock Market App. The app connects to a live stock exchange and continuously receives price updates for stocks like Apple, Google, and Tesla.

Multiple modules in your app need to react to every price change:

![A6211BC2-7A9D-47CB-85D4-D3AC84084909_4_5005_c.jpeg](../images/observer/1778245807334-e15ed98a.jpg)

#### The Naive Approach

In a straightforward implementation, `StockPrice` directly holds references to all dependent modules, creates them, and calls their methods every time a price changes.

**javascript**

```javascript
class StockPrice {
    private String symbol;
    private double price;

    // Direct hardcoded references to all modules
    private PriceDisplay display           = new PriceDisplay();
    private AlertService alertService      = new AlertService();
    private TradingBot   tradingBot        = new TradingBot();

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("StockPrice: " + symbol + " updated to $" + newPrice);

        // Manually notify every module
        display.refreshDisplay(symbol, newPrice);
        alertService.checkAlerts(symbol, newPrice);
        tradingBot.evaluateTrade(symbol, newPrice);
    }
}
```

**python**

```python
class PriceDisplay:
    def refresh_display(self, symbol, price):
        print(f"PriceDisplay: refreshing {symbol} to ${price}")


class AlertService:
    def check_alerts(self, symbol, price):
        print(f"AlertService: checking alerts for {symbol} at ${price}")


class TradingBot:
    def evaluate_trade(self, symbol, price):
        print(f"TradingBot: evaluating trade for {symbol} at ${price}")


class StockPrice:
    def __init__(self):
        self.symbol = None
        self.price = None
        # Direct hardcoded references to all modules
        self.display = PriceDisplay()
        self.alert_service = AlertService()
        self.trading_bot = TradingBot()

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"StockPrice: {symbol} updated to ${new_price}")

        # Manually notify every module
        self.display.refresh_display(symbol, new_price)
        self.alert_service.check_alerts(symbol, new_price)
        self.trading_bot.evaluate_trade(symbol, new_price)


if __name__ == "__main__":
    stock = StockPrice()
    stock.price_updated("AAPL", 178.50)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.priceUpdated("AAPL", 178.50);
    }
}

class PriceDisplay {
    public void refreshDisplay(String symbol, double price) {
        System.out.println("PriceDisplay: refreshing " + symbol + " to $" + price);
    }
}

class AlertService {
    public void checkAlerts(String symbol, double price) {
        System.out.println("AlertService: checking alerts for " + symbol + " at $" + price);
    }
}

class TradingBot {
    public void evaluateTrade(String symbol, double price) {
        System.out.println("TradingBot: evaluating trade for " + symbol + " at $" + price);
    }
}

class StockPrice {
    private String symbol;
    private double price;

    // Direct hardcoded references to all modules
    private PriceDisplay display           = new PriceDisplay();
    private AlertService alertService      = new AlertService();
    private TradingBot   tradingBot        = new TradingBot();

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("StockPrice: " + symbol + " updated to $" + newPrice);

        // Manually notify every module
        display.refreshDisplay(symbol, newPrice);
        alertService.checkAlerts(symbol, newPrice);
        tradingBot.evaluateTrade(symbol, newPrice);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class PriceDisplay {
public:
    void refreshDisplay(const string& symbol, double price) {
        cout << "PriceDisplay: refreshing " << symbol << " to $" << fmtNum(price) << endl;
    }
};

class AlertService {
public:
    void checkAlerts(const string& symbol, double price) {
        cout << "AlertService: checking alerts for " << symbol << " at $" << fmtNum(price) << endl;
    }
};

class TradingBot {
public:
    void evaluateTrade(const string& symbol, double price) {
        cout << "TradingBot: evaluating trade for " << symbol << " at $" << fmtNum(price) << endl;
    }
};

class StockPrice {
    string symbol;
    double price;

    // Direct hardcoded references to all modules
    PriceDisplay display;
    AlertService alertService;
    TradingBot tradingBot;
public:
    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;

        // Manually notify every module
        display.refreshDisplay(symbol, newPrice);
        alertService.checkAlerts(symbol, newPrice);
        tradingBot.evaluateTrade(symbol, newPrice);
    }
};

int main() {
    StockPrice stock;
    stock.priceUpdated("AAPL", 178.50);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.PriceUpdated("AAPL", 178.50);
    }
}

class PriceDisplay
{
    public void RefreshDisplay(string symbol, double price)
    {
        Console.WriteLine("PriceDisplay: refreshing " + symbol + " to $" + Fmt.Num(price));
    }
}

class AlertService
{
    public void CheckAlerts(string symbol, double price)
    {
        Console.WriteLine("AlertService: checking alerts for " + symbol + " at $" + Fmt.Num(price));
    }
}

class TradingBot
{
    public void EvaluateTrade(string symbol, double price)
    {
        Console.WriteLine("TradingBot: evaluating trade for " + symbol + " at $" + Fmt.Num(price));
    }
}

class StockPrice
{
    private string symbol;
    private double price;

    // Direct hardcoded references to all modules
    private PriceDisplay display = new PriceDisplay();
    private AlertService alertService = new AlertService();
    private TradingBot tradingBot = new TradingBot();

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("StockPrice: " + symbol + " updated to $" + Fmt.Num(newPrice));

        // Manually notify every module
        display.RefreshDisplay(symbol, newPrice);
        alertService.CheckAlerts(symbol, newPrice);
        tradingBot.EvaluateTrade(symbol, newPrice);
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type PriceDisplay struct{}

func (p *PriceDisplay) refreshDisplay(symbol string, price float64) {
	fmt.Println("PriceDisplay: refreshing " + symbol + " to $" + fmtNum(price))
}

type AlertService struct{}

func (a *AlertService) checkAlerts(symbol string, price float64) {
	fmt.Println("AlertService: checking alerts for " + symbol + " at $" + fmtNum(price))
}

type TradingBot struct{}

func (t *TradingBot) evaluateTrade(symbol string, price float64) {
	fmt.Println("TradingBot: evaluating trade for " + symbol + " at $" + fmtNum(price))
}

type StockPrice struct {
	symbol string
	price  float64

	// Direct hardcoded references to all modules
	display      *PriceDisplay
	alertService *AlertService
	tradingBot   *TradingBot
}

func NewStockPrice() *StockPrice {
	return &StockPrice{display: &PriceDisplay{}, alertService: &AlertService{}, tradingBot: &TradingBot{}}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("StockPrice: " + symbol + " updated to $" + fmtNum(newPrice))

	// Manually notify every module
	s.display.refreshDisplay(symbol, newPrice)
	s.alertService.checkAlerts(symbol, newPrice)
	s.tradingBot.evaluateTrade(symbol, newPrice)
}

func main() {
	stock := NewStockPrice()
	stock.priceUpdated("AAPL", 178.50)
}

```

Here is how the client uses it:

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.priceUpdated("AAPL", 178.50);
        stock.priceUpdated("AAPL", 182.30);
        stock.priceUpdated("AAPL", 175.00);
    }
}
```

**python**

```python
class PriceDisplay:
    def refresh_display(self, symbol, price):
        print(f"PriceDisplay: refreshing {symbol} to ${price}")


class AlertService:
    def check_alerts(self, symbol, price):
        print(f"AlertService: checking alerts for {symbol} at ${price}")


class TradingBot:
    def evaluate_trade(self, symbol, price):
        print(f"TradingBot: evaluating trade for {symbol} at ${price}")


class StockPrice:
    def __init__(self):
        self.symbol = None
        self.price = None
        # Direct hardcoded references to all modules
        self.display = PriceDisplay()
        self.alert_service = AlertService()
        self.trading_bot = TradingBot()

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"StockPrice: {symbol} updated to ${new_price}")

        # Manually notify every module
        self.display.refresh_display(symbol, new_price)
        self.alert_service.check_alerts(symbol, new_price)
        self.trading_bot.evaluate_trade(symbol, new_price)


if __name__ == "__main__":
    stock = StockPrice()
    stock.price_updated("AAPL", 178.50)
    stock.price_updated("AAPL", 182.30)
    stock.price_updated("AAPL", 175.00)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.priceUpdated("AAPL", 178.50);
        stock.priceUpdated("AAPL", 182.30);
        stock.priceUpdated("AAPL", 175.00);
    }
}

class PriceDisplay {
    public void refreshDisplay(String symbol, double price) {
        System.out.println("PriceDisplay: refreshing " + symbol + " to $" + price);
    }
}

class AlertService {
    public void checkAlerts(String symbol, double price) {
        System.out.println("AlertService: checking alerts for " + symbol + " at $" + price);
    }
}

class TradingBot {
    public void evaluateTrade(String symbol, double price) {
        System.out.println("TradingBot: evaluating trade for " + symbol + " at $" + price);
    }
}

class StockPrice {
    private String symbol;
    private double price;

    // Direct hardcoded references to all modules
    private PriceDisplay display           = new PriceDisplay();
    private AlertService alertService      = new AlertService();
    private TradingBot   tradingBot        = new TradingBot();

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("StockPrice: " + symbol + " updated to $" + newPrice);

        // Manually notify every module
        display.refreshDisplay(symbol, newPrice);
        alertService.checkAlerts(symbol, newPrice);
        tradingBot.evaluateTrade(symbol, newPrice);
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class PriceDisplay {
public:
    void refreshDisplay(const string& symbol, double price) {
        cout << "PriceDisplay: refreshing " << symbol << " to $" << fmtNum(price) << endl;
    }
};

class AlertService {
public:
    void checkAlerts(const string& symbol, double price) {
        cout << "AlertService: checking alerts for " << symbol << " at $" << fmtNum(price) << endl;
    }
};

class TradingBot {
public:
    void evaluateTrade(const string& symbol, double price) {
        cout << "TradingBot: evaluating trade for " << symbol << " at $" << fmtNum(price) << endl;
    }
};

class StockPrice {
    string symbol;
    double price;

    // Direct hardcoded references to all modules
    PriceDisplay display;
    AlertService alertService;
    TradingBot tradingBot;
public:
    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;

        // Manually notify every module
        display.refreshDisplay(symbol, newPrice);
        alertService.checkAlerts(symbol, newPrice);
        tradingBot.evaluateTrade(symbol, newPrice);
    }
};

int main() {
    StockPrice stock;
    stock.priceUpdated("AAPL", 178.50);
    stock.priceUpdated("AAPL", 182.30);
    stock.priceUpdated("AAPL", 175.00);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.PriceUpdated("AAPL", 178.50);
        stock.PriceUpdated("AAPL", 182.30);
        stock.PriceUpdated("AAPL", 175.00);
    }
}

class PriceDisplay
{
    public void RefreshDisplay(string symbol, double price)
    {
        Console.WriteLine("PriceDisplay: refreshing " + symbol + " to $" + Fmt.Num(price));
    }
}

class AlertService
{
    public void CheckAlerts(string symbol, double price)
    {
        Console.WriteLine("AlertService: checking alerts for " + symbol + " at $" + Fmt.Num(price));
    }
}

class TradingBot
{
    public void EvaluateTrade(string symbol, double price)
    {
        Console.WriteLine("TradingBot: evaluating trade for " + symbol + " at $" + Fmt.Num(price));
    }
}

class StockPrice
{
    private string symbol;
    private double price;

    // Direct hardcoded references to all modules
    private PriceDisplay display = new PriceDisplay();
    private AlertService alertService = new AlertService();
    private TradingBot tradingBot = new TradingBot();

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("StockPrice: " + symbol + " updated to $" + Fmt.Num(newPrice));

        // Manually notify every module
        display.RefreshDisplay(symbol, newPrice);
        alertService.CheckAlerts(symbol, newPrice);
        tradingBot.EvaluateTrade(symbol, newPrice);
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type PriceDisplay struct{}

func (p *PriceDisplay) refreshDisplay(symbol string, price float64) {
	fmt.Println("PriceDisplay: refreshing " + symbol + " to $" + fmtNum(price))
}

type AlertService struct{}

func (a *AlertService) checkAlerts(symbol string, price float64) {
	fmt.Println("AlertService: checking alerts for " + symbol + " at $" + fmtNum(price))
}

type TradingBot struct{}

func (t *TradingBot) evaluateTrade(symbol string, price float64) {
	fmt.Println("TradingBot: evaluating trade for " + symbol + " at $" + fmtNum(price))
}

type StockPrice struct {
	symbol string
	price  float64

	// Direct hardcoded references to all modules
	display      *PriceDisplay
	alertService *AlertService
	tradingBot   *TradingBot
}

func NewStockPrice() *StockPrice {
	return &StockPrice{display: &PriceDisplay{}, alertService: &AlertService{}, tradingBot: &TradingBot{}}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("StockPrice: " + symbol + " updated to $" + fmtNum(newPrice))

	// Manually notify every module
	s.display.refreshDisplay(symbol, newPrice)
	s.alertService.checkAlerts(symbol, newPrice)
	s.tradingBot.evaluateTrade(symbol, newPrice)
}

func main() {
	stock := NewStockPrice()
	stock.priceUpdated("AAPL", 178.50)
	stock.priceUpdated("AAPL", 182.30)
	stock.priceUpdated("AAPL", 175.00)
}

```

This works at first. But watch what happens as the app grows.

---

### Problems With This Approach

**1. Tight Coupling** `StockPrice` directly knows about `PriceDisplay`, `AlertService`, and `TradingBot`. It knows their class names, their method signatures, and creates them itself. Change any one of them and `StockPrice` breaks.

**2. Violates Open/Closed Principle** Want to add a `PortfolioTracker` that updates the user's portfolio on every price change? Or a `NewsCorrelator` that links price movements to news events?

Every new feature forces you to modify `StockPrice` adding a new field, updating `priceUpdated()`, and touching a class that was already working fine.

**3. Inflexible and Static** Modules cannot be added or removed at runtime. What if the user turns off the trading bot in settings? You end up adding `if` checks inside `StockPrice` making it fragile and messy.

**4. Responsibility Bloat** `StockPrice` should do one thing track the current price of a stock. Instead it is also managing UI updates, alert checks, and trading decisions. It has grown into something it was never meant to be.

**5. Hard to Scale** Every developer adding a new feature must open `priceUpdated()`, understand the entire sequence, and bolt on more code. The method keeps growing with no end in sight.

---

#### What We Really Need

- `StockPrice` should broadcast changes without knowing who is listening.
- Each module should be able to subscribe or unsubscribe at any time.
- Adding a new module should never require touching `StockPrice`.
- Each module should decide for itself how to respond to a price change.

This is exactly what the **Observer Pattern** provides.

---

## 2. Understanding the Observer Pattern

The Observer Pattern provides a clean solution to the problem of broadcasting changes from one central object the **Subject** to many dependent objects the **Observers** while keeping them completely loosely coupled.

Two characteristics define it:

**1. One-to-many notification** A single subject can have any number of observers. When the subject's state changes, it loops through its observer list and calls `update()` on each one. The subject does not know or care what each observer does with the information. It just sends the signal.

**2. Loose coupling** The subject only depends on the observer interface never on concrete observer classes. Observers can be added, removed, or swapped at runtime without the subject ever changing.

> **Note**
> 
> **Real-World Analogy**
> 
> Think about a cricket score app.
> 
> Millions of fans subscribe to live score updates. Every time a wicket falls or a boundary is hit, the app broadcasts the update to every subscriber instantly. 
> 
> The score system does not know whether you are watching on a phone, a laptop, or a smartwatch. It does not care. It just broadcasts and every subscriber reacts in their own way.
> 
> Cancel your subscription and updates stop. A new fan subscribes and updates start. The scoring system never changes.
> 
> The Observer Pattern works exactly the same way.

---

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245807487-6d404e9a.png

#### 

#### The Four Participants

**1. Subject Interface** Declares the three management methods every subject must support `register()`, `remove()`, and `notifyObservers()`. The subject holds a list of observers typed to the interface never to concrete classes. Any class implementing `Observer` can subscribe and the subject never needs to know what it is.

**2. Observer Interface** Declares the single `update()` method that the subject calls whenever its state changes. Every module that wants to react to stock price changes implements this interface.

**3. ConcreteSubject `StockPrice`** Holds the actual stock price and the list of registered observers. Whenever `priceUpdated()`is called, it updates its state and immediately calls `notifyObservers()` to broadcast the change to everyone listening.

**4. ConcreteObservers `PriceDisplay`, `AlertService`, `TradingBot`** Each implements `update()` and defines its own reaction to a price change. `PriceDisplay` refreshes the screen. `AlertService` checks if any user targets were hit. `TradingBot` evaluates whether to buy or sell. The subject knows nothing about any of this.

---

## 3. How It Works

The Observer workflow follows these steps:

---

**Flow Diagram**

![image.png](../images/observer/1778245807736-9c2da9b3.png)

---

**Step 1:** The client creates a `StockPrice` subject and one or more observers.

**Step 2:** Each observer registers itself with the subject by calling `register()`. The subject adds it to its internal list.

**Step 3:** When the price changes, the subject calls `notifyObservers()` which loops through the list and calls `update()` on each observer.

**Step 4:** Each observer pulls the data it needs from the subject via getter methods and runs its own logic.

**Step 5:** To stop receiving updates an observer calls `remove()`. The subject drops it from the list and future notifications skip it completely.

---

## 4. Implementing Observer Pattern

Let's refactor the stock price system using the Observer Pattern step by step.

---

##### Step 1: Define the Observer Interface

**javascript**

```javascript
interface StockObserver {
    void update(StockPrice stockPrice);
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


if __name__ == "__main__":
    print("StockObserver interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("StockObserver interface defined.");
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

class StockPrice {
    private String symbol;
    private double price;
    public String getSymbol() { return symbol; }
    public double getPrice() { return price; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

int main() {
    cout << "StockObserver interface defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("StockObserver interface defined.");
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

class StockPrice
{
    private string symbol = "";
    private double price = 0.0;
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}
```

**go**

```go
package main

import "fmt"

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockPrice struct {
	symbol string
	price  float64
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

func main() {
	fmt.Println("StockObserver interface defined.")
}

```

Each observer receives a reference to the subject and pulls whatever data it needs. This keeps the interface stable even as `StockPrice` gains new fields.

---

##### Step 2: Define the Subject Interface

**javascript**

```javascript
interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


if __name__ == "__main__":
    print("StockSubject interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("StockSubject interface defined.");
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice {
    private String symbol;
    private double price;
    public String getSymbol() { return symbol; }
    public double getPrice() { return price; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

int main() {
    cout << "StockSubject interface defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("StockSubject interface defined.");
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice
{
    private string symbol = "";
    private double price = 0.0;
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}
```

**go**

```go
package main

import "fmt"

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol string
	price  float64
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

func main() {
	fmt.Println("StockSubject interface defined.")
}

```

##### Step 3: Implement the ConcreteSubject

`StockPrice` implements the subject interface. It manages the observer list and calls `notifyObservers()` automatically whenever the price changes.

**javascript**

```javascript
class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


if __name__ == "__main__":
    stock = StockPrice()
    stock.price_updated("AAPL", 178.50)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.priceUpdated("AAPL", 178.50);
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

int main() {
    StockPrice stock;
    stock.priceUpdated("AAPL", 178.50);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.PriceUpdated("AAPL", 178.50);
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

func main() {
	stock := &StockPrice{}
	stock.priceUpdated("AAPL", 178.50)
}

```

Notice that `StockPrice` no longer creates or references any concrete observer. It just maintains a list of `StockObserver`references and iterates through them.

---

##### Step 4: Implement Concrete Observers

**PriceDisplay**

**javascript**

```javascript
class PriceDisplay implements StockObserver {
    @Override
    public void update(StockPrice stock) {
        System.out.println("PriceDisplay → " + stock.getSymbol() +
                           " is now $" + stock.getPrice());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class PriceDisplay(StockObserver):
    def update(self, stock):
        print(f"PriceDisplay → {stock.get_symbol()} is now ${stock.get_price()}")


if __name__ == "__main__":
    stock = StockPrice()
    stock.register(PriceDisplay())
    stock.price_updated("AAPL", 178.50)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.register(new PriceDisplay());
        stock.priceUpdated("AAPL", 178.50);
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class PriceDisplay implements StockObserver {
    @Override
    public void update(StockPrice stock) {
        System.out.println("PriceDisplay → " + stock.getSymbol() +
                           " is now $" + stock.getPrice());
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class PriceDisplay : public StockObserver {
public:
    void update(StockPrice& stock) override {
        cout << "PriceDisplay → " << stock.getSymbol() << " is now $" << fmtNum(stock.getPrice()) << endl;
    }
};

int main() {
    StockPrice stock;
    PriceDisplay display;
    stock.registerObserver(&display);
    stock.priceUpdated("AAPL", 178.50);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.Register(new PriceDisplay());
        stock.PriceUpdated("AAPL", 178.50);
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class PriceDisplay : StockObserver
{
    public void Update(StockPrice stock)
    {
        Console.WriteLine("PriceDisplay → " + stock.GetSymbol() +
                          " is now $" + Fmt.Num(stock.GetPrice()));
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type PriceDisplay struct{}

func (p *PriceDisplay) update(stock *StockPrice) {
	fmt.Println("PriceDisplay → " + stock.getSymbol() + " is now $" + fmtNum(stock.getPrice()))
}

func main() {
	stock := &StockPrice{}
	stock.register(&PriceDisplay{})
	stock.priceUpdated("AAPL", 178.50)
}

```

**AlertService**

**javascript**

```javascript
class AlertService implements StockObserver {
    private final double targetPrice;

    public AlertService(double targetPrice) {
        this.targetPrice = targetPrice;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= targetPrice) {
            System.out.println("AlertService → ALERT! " +
                               stock.getSymbol() +
                               " hit target price $" + targetPrice);
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class AlertService(StockObserver):
    def __init__(self, target_price):
        self.target_price = target_price

    def update(self, stock):
        if stock.get_price() <= self.target_price:
            print(f"AlertService → ALERT! {stock.get_symbol()} hit target price ${self.target_price}")


if __name__ == "__main__":
    stock = StockPrice()
    stock.register(AlertService(175.00))
    stock.price_updated("AAPL", 173.80)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.register(new AlertService(175.00));
        stock.priceUpdated("AAPL", 173.80);
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class AlertService implements StockObserver {
    private final double targetPrice;

    public AlertService(double targetPrice) {
        this.targetPrice = targetPrice;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= targetPrice) {
            System.out.println("AlertService → ALERT! " +
                               stock.getSymbol() +
                               " hit target price $" + targetPrice);
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class AlertService : public StockObserver {
    double targetPrice;
public:
    AlertService(double targetPrice) : targetPrice(targetPrice) {}

    void update(StockPrice& stock) override {
        if (stock.getPrice() <= targetPrice) {
            cout << "AlertService → ALERT! " << stock.getSymbol() << " hit target price $" << fmtNum(targetPrice) << endl;
        }
    }
};

int main() {
    StockPrice stock;
    AlertService alertService(175.00);
    stock.registerObserver(&alertService);
    stock.priceUpdated("AAPL", 173.80);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.Register(new AlertService(175.00));
        stock.PriceUpdated("AAPL", 173.80);
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class AlertService : StockObserver
{
    private readonly double targetPrice;

    public AlertService(double targetPrice)
    {
        this.targetPrice = targetPrice;
    }

    public void Update(StockPrice stock)
    {
        if (stock.GetPrice() <= targetPrice)
        {
            Console.WriteLine("AlertService → ALERT! " +
                              stock.GetSymbol() +
                              " hit target price $" + Fmt.Num(targetPrice));
        }
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type AlertService struct {
	targetPrice float64
}

func NewAlertService(targetPrice float64) *AlertService {
	return &AlertService{targetPrice: targetPrice}
}

func (a *AlertService) update(stock *StockPrice) {
	if stock.getPrice() <= a.targetPrice {
		fmt.Println("AlertService → ALERT! " + stock.getSymbol() + " hit target price $" + fmtNum(a.targetPrice))
	}
}

func main() {
	stock := &StockPrice{}
	stock.register(NewAlertService(175.00))
	stock.priceUpdated("AAPL", 173.80)
}

```

**TradingBot**

**javascript**

```javascript
class TradingBot implements StockObserver {
    private final double buyThreshold;
    private final double sellThreshold;

    public TradingBot(double buyThreshold, double sellThreshold) {
        this.buyThreshold  = buyThreshold;
        this.sellThreshold = sellThreshold;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= buyThreshold) {
            System.out.println("TradingBot → BUY signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        } else if (stock.getPrice() >= sellThreshold) {
            System.out.println("TradingBot → SELL signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class TradingBot(StockObserver):
    def __init__(self, buy_threshold, sell_threshold):
        self.buy_threshold = buy_threshold
        self.sell_threshold = sell_threshold

    def update(self, stock):
        if stock.get_price() <= self.buy_threshold:
            print(f"TradingBot → BUY signal for {stock.get_symbol()} at ${stock.get_price()}")
        elif stock.get_price() >= self.sell_threshold:
            print(f"TradingBot → SELL signal for {stock.get_symbol()} at ${stock.get_price()}")


if __name__ == "__main__":
    stock = StockPrice()
    stock.register(TradingBot(174.00, 185.00))
    stock.price_updated("AAPL", 173.80)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stock = new StockPrice();
        stock.register(new TradingBot(174.00, 185.00));
        stock.priceUpdated("AAPL", 173.80);
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class TradingBot implements StockObserver {
    private final double buyThreshold;
    private final double sellThreshold;

    public TradingBot(double buyThreshold, double sellThreshold) {
        this.buyThreshold  = buyThreshold;
        this.sellThreshold = sellThreshold;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= buyThreshold) {
            System.out.println("TradingBot → BUY signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        } else if (stock.getPrice() >= sellThreshold) {
            System.out.println("TradingBot → SELL signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class TradingBot : public StockObserver {
    double buyThreshold;
    double sellThreshold;
public:
    TradingBot(double buyThreshold, double sellThreshold) : buyThreshold(buyThreshold), sellThreshold(sellThreshold) {}

    void update(StockPrice& stock) override {
        if (stock.getPrice() <= buyThreshold) {
            cout << "TradingBot → BUY signal for " << stock.getSymbol() << " at $" << fmtNum(stock.getPrice()) << endl;
        } else if (stock.getPrice() >= sellThreshold) {
            cout << "TradingBot → SELL signal for " << stock.getSymbol() << " at $" << fmtNum(stock.getPrice()) << endl;
        }
    }
};

int main() {
    StockPrice stock;
    TradingBot tradingBot(174.00, 185.00);
    stock.registerObserver(&tradingBot);
    stock.priceUpdated("AAPL", 173.80);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stock = new StockPrice();
        stock.Register(new TradingBot(174.00, 185.00));
        stock.PriceUpdated("AAPL", 173.80);
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class TradingBot : StockObserver
{
    private readonly double buyThreshold;
    private readonly double sellThreshold;

    public TradingBot(double buyThreshold, double sellThreshold)
    {
        this.buyThreshold = buyThreshold;
        this.sellThreshold = sellThreshold;
    }

    public void Update(StockPrice stock)
    {
        if (stock.GetPrice() <= buyThreshold)
        {
            Console.WriteLine("TradingBot → BUY signal for " +
                              stock.GetSymbol() +
                              " at $" + Fmt.Num(stock.GetPrice()));
        }
        else if (stock.GetPrice() >= sellThreshold)
        {
            Console.WriteLine("TradingBot → SELL signal for " +
                              stock.GetSymbol() +
                              " at $" + Fmt.Num(stock.GetPrice()));
        }
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type TradingBot struct {
	buyThreshold  float64
	sellThreshold float64
}

func NewTradingBot(buyThreshold, sellThreshold float64) *TradingBot {
	return &TradingBot{buyThreshold: buyThreshold, sellThreshold: sellThreshold}
}

func (t *TradingBot) update(stock *StockPrice) {
	if stock.getPrice() <= t.buyThreshold {
		fmt.Println("TradingBot → BUY signal for " + stock.getSymbol() + " at $" + fmtNum(stock.getPrice()))
	} else if stock.getPrice() >= t.sellThreshold {
		fmt.Println("TradingBot → SELL signal for " + stock.getSymbol() + " at $" + fmtNum(stock.getPrice()))
	}
}

func main() {
	stock := &StockPrice{}
	stock.register(NewTradingBot(174.00, 185.00))
	stock.priceUpdated("AAPL", 173.80)
}

```

##### Step 5: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        StockPrice stockPrice = new StockPrice();

        PriceDisplay display      = new PriceDisplay();
        AlertService alertService = new AlertService(175.00);
        TradingBot   tradingBot   = new TradingBot(174.00, 185.00);

        // Register observers
        stockPrice.register(display);
        stockPrice.register(alertService);
        stockPrice.register(tradingBot);

        // Simulate price updates
        stockPrice.priceUpdated("AAPL", 178.50);
        stockPrice.priceUpdated("AAPL", 182.30);
        stockPrice.priceUpdated("AAPL", 173.80);

        // Remove trading bot
        System.out.println("\n--- TradingBot unsubscribed ---");
        stockPrice.remove(tradingBot);
        stockPrice.priceUpdated("AAPL", 186.00);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class PriceDisplay(StockObserver):
    def update(self, stock):
        print(f"PriceDisplay → {stock.get_symbol()} is now ${stock.get_price()}")


class AlertService(StockObserver):
    def __init__(self, target_price):
        self.target_price = target_price

    def update(self, stock):
        if stock.get_price() <= self.target_price:
            print(f"AlertService → ALERT! {stock.get_symbol()} hit target price ${self.target_price}")


class TradingBot(StockObserver):
    def __init__(self, buy_threshold, sell_threshold):
        self.buy_threshold = buy_threshold
        self.sell_threshold = sell_threshold

    def update(self, stock):
        if stock.get_price() <= self.buy_threshold:
            print(f"TradingBot → BUY signal for {stock.get_symbol()} at ${stock.get_price()}")
        elif stock.get_price() >= self.sell_threshold:
            print(f"TradingBot → SELL signal for {stock.get_symbol()} at ${stock.get_price()}")


if __name__ == "__main__":
    stock_price = StockPrice()

    display = PriceDisplay()
    alert_service = AlertService(175.00)
    trading_bot = TradingBot(174.00, 185.00)

    # Register observers
    stock_price.register(display)
    stock_price.register(alert_service)
    stock_price.register(trading_bot)

    # Simulate price updates
    stock_price.price_updated("AAPL", 178.50)
    stock_price.price_updated("AAPL", 182.30)
    stock_price.price_updated("AAPL", 173.80)

    # Remove trading bot
    print("\n--- TradingBot unsubscribed ---")
    stock_price.remove(trading_bot)
    stock_price.price_updated("AAPL", 186.00)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stockPrice = new StockPrice();

        PriceDisplay display      = new PriceDisplay();
        AlertService alertService = new AlertService(175.00);
        TradingBot   tradingBot   = new TradingBot(174.00, 185.00);

        // Register observers
        stockPrice.register(display);
        stockPrice.register(alertService);
        stockPrice.register(tradingBot);

        // Simulate price updates
        stockPrice.priceUpdated("AAPL", 178.50);
        stockPrice.priceUpdated("AAPL", 182.30);
        stockPrice.priceUpdated("AAPL", 173.80);

        // Remove trading bot
        System.out.println("\n--- TradingBot unsubscribed ---");
        stockPrice.remove(tradingBot);
        stockPrice.priceUpdated("AAPL", 186.00);
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class PriceDisplay implements StockObserver {
    @Override
    public void update(StockPrice stock) {
        System.out.println("PriceDisplay → " + stock.getSymbol() +
                           " is now $" + stock.getPrice());
    }
}

class AlertService implements StockObserver {
    private final double targetPrice;

    public AlertService(double targetPrice) {
        this.targetPrice = targetPrice;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= targetPrice) {
            System.out.println("AlertService → ALERT! " +
                               stock.getSymbol() +
                               " hit target price $" + targetPrice);
        }
    }
}

class TradingBot implements StockObserver {
    private final double buyThreshold;
    private final double sellThreshold;

    public TradingBot(double buyThreshold, double sellThreshold) {
        this.buyThreshold  = buyThreshold;
        this.sellThreshold = sellThreshold;
    }

    @Override
    public void update(StockPrice stock) {
        if (stock.getPrice() <= buyThreshold) {
            System.out.println("TradingBot → BUY signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        } else if (stock.getPrice() >= sellThreshold) {
            System.out.println("TradingBot → SELL signal for " +
                               stock.getSymbol() +
                               " at $" + stock.getPrice());
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class PriceDisplay : public StockObserver {
public:
    void update(StockPrice& stock) override {
        cout << "PriceDisplay → " << stock.getSymbol() << " is now $" << fmtNum(stock.getPrice()) << endl;
    }
};

class AlertService : public StockObserver {
    double targetPrice;
public:
    AlertService(double targetPrice) : targetPrice(targetPrice) {}

    void update(StockPrice& stock) override {
        if (stock.getPrice() <= targetPrice) {
            cout << "AlertService → ALERT! " << stock.getSymbol() << " hit target price $" << fmtNum(targetPrice) << endl;
        }
    }
};

class TradingBot : public StockObserver {
    double buyThreshold;
    double sellThreshold;
public:
    TradingBot(double buyThreshold, double sellThreshold) : buyThreshold(buyThreshold), sellThreshold(sellThreshold) {}

    void update(StockPrice& stock) override {
        if (stock.getPrice() <= buyThreshold) {
            cout << "TradingBot → BUY signal for " << stock.getSymbol() << " at $" << fmtNum(stock.getPrice()) << endl;
        } else if (stock.getPrice() >= sellThreshold) {
            cout << "TradingBot → SELL signal for " << stock.getSymbol() << " at $" << fmtNum(stock.getPrice()) << endl;
        }
    }
};

int main() {
    StockPrice stockPrice;

    PriceDisplay display;
    AlertService alertService(175.00);
    TradingBot tradingBot(174.00, 185.00);

    // Register observers
    stockPrice.registerObserver(&display);
    stockPrice.registerObserver(&alertService);
    stockPrice.registerObserver(&tradingBot);

    // Simulate price updates
    stockPrice.priceUpdated("AAPL", 178.50);
    stockPrice.priceUpdated("AAPL", 182.30);
    stockPrice.priceUpdated("AAPL", 173.80);

    // Remove trading bot
    cout << endl << "--- TradingBot unsubscribed ---" << endl;
    stockPrice.removeObserver(&tradingBot);
    stockPrice.priceUpdated("AAPL", 186.00);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stockPrice = new StockPrice();

        PriceDisplay display = new PriceDisplay();
        AlertService alertService = new AlertService(175.00);
        TradingBot tradingBot = new TradingBot(174.00, 185.00);

        // Register observers
        stockPrice.Register(display);
        stockPrice.Register(alertService);
        stockPrice.Register(tradingBot);

        // Simulate price updates
        stockPrice.PriceUpdated("AAPL", 178.50);
        stockPrice.PriceUpdated("AAPL", 182.30);
        stockPrice.PriceUpdated("AAPL", 173.80);

        // Remove trading bot
        Console.WriteLine("\n--- TradingBot unsubscribed ---");
        stockPrice.Remove(tradingBot);
        stockPrice.PriceUpdated("AAPL", 186.00);
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class PriceDisplay : StockObserver
{
    public void Update(StockPrice stock)
    {
        Console.WriteLine("PriceDisplay → " + stock.GetSymbol() +
                          " is now $" + Fmt.Num(stock.GetPrice()));
    }
}

class AlertService : StockObserver
{
    private readonly double targetPrice;

    public AlertService(double targetPrice)
    {
        this.targetPrice = targetPrice;
    }

    public void Update(StockPrice stock)
    {
        if (stock.GetPrice() <= targetPrice)
        {
            Console.WriteLine("AlertService → ALERT! " +
                              stock.GetSymbol() +
                              " hit target price $" + Fmt.Num(targetPrice));
        }
    }
}

class TradingBot : StockObserver
{
    private readonly double buyThreshold;
    private readonly double sellThreshold;

    public TradingBot(double buyThreshold, double sellThreshold)
    {
        this.buyThreshold = buyThreshold;
        this.sellThreshold = sellThreshold;
    }

    public void Update(StockPrice stock)
    {
        if (stock.GetPrice() <= buyThreshold)
        {
            Console.WriteLine("TradingBot → BUY signal for " +
                              stock.GetSymbol() +
                              " at $" + Fmt.Num(stock.GetPrice()));
        }
        else if (stock.GetPrice() >= sellThreshold)
        {
            Console.WriteLine("TradingBot → SELL signal for " +
                              stock.GetSymbol() +
                              " at $" + Fmt.Num(stock.GetPrice()));
        }
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type PriceDisplay struct{}

func (p *PriceDisplay) update(stock *StockPrice) {
	fmt.Println("PriceDisplay → " + stock.getSymbol() + " is now $" + fmtNum(stock.getPrice()))
}

type AlertService struct {
	targetPrice float64
}

func NewAlertService(targetPrice float64) *AlertService {
	return &AlertService{targetPrice: targetPrice}
}

func (a *AlertService) update(stock *StockPrice) {
	if stock.getPrice() <= a.targetPrice {
		fmt.Println("AlertService → ALERT! " + stock.getSymbol() + " hit target price $" + fmtNum(a.targetPrice))
	}
}

type TradingBot struct {
	buyThreshold  float64
	sellThreshold float64
}

func NewTradingBot(buyThreshold, sellThreshold float64) *TradingBot {
	return &TradingBot{buyThreshold: buyThreshold, sellThreshold: sellThreshold}
}

func (t *TradingBot) update(stock *StockPrice) {
	if stock.getPrice() <= t.buyThreshold {
		fmt.Println("TradingBot → BUY signal for " + stock.getSymbol() + " at $" + fmtNum(stock.getPrice()))
	} else if stock.getPrice() >= t.sellThreshold {
		fmt.Println("TradingBot → SELL signal for " + stock.getSymbol() + " at $" + fmtNum(stock.getPrice()))
	}
}

func main() {
	stockPrice := &StockPrice{}

	display := &PriceDisplay{}
	alertService := NewAlertService(175.00)
	tradingBot := NewTradingBot(174.00, 185.00)

	// Register observers
	stockPrice.register(display)
	stockPrice.register(alertService)
	stockPrice.register(tradingBot)

	// Simulate price updates
	stockPrice.priceUpdated("AAPL", 178.50)
	stockPrice.priceUpdated("AAPL", 182.30)
	stockPrice.priceUpdated("AAPL", 173.80)

	// Remove trading bot
	fmt.Println("\n--- TradingBot unsubscribed ---")
	stockPrice.remove(tradingBot)
	stockPrice.priceUpdated("AAPL", 186.00)
}

```

**Output**

**java**

```java
StockPrice: AAPL updated to $178.5
PriceDisplay → AAPL is now $178.5

StockPrice: AAPL updated to $182.3
PriceDisplay → AAPL is now $182.3

StockPrice: AAPL updated to $173.8
PriceDisplay → AAPL is now $173.8
AlertService → ALERT! AAPL hit target price $175.0
TradingBot → BUY signal for AAPL at $173.8

--- TradingBot unsubscribed ---

StockPrice: AAPL updated to $186.0
PriceDisplay → AAPL is now $186.0
```

#### 

#### What We Achieved

- **Loose coupling** `StockPrice` does not know who is listening. It just broadcasts to a list of interfaces.
- **Open/Closed compliance** adding a `PortfolioTracker` only requires implementing `StockObserver` and calling `register()`. Zero changes to `StockPrice`.
- **Runtime flexibility** observers can be added or removed dynamically based on user settings or feature flags.
- **Clean separation** each observer handles its own logic. `StockPrice` manages prices and nothing else.
- **Independent testability** each observer can be tested by creating a mock `StockPrice` and calling `update()` directly.

---

## 5. Evolving the System: Adding a New Observer

The real test of any pattern is what happens when requirements change. The product team wants a new feature a **DailyReportGenerator** that tracks how many times a stock was updated throughout the day and prints a summary.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245807951-108169e4.png

With the Observer Pattern we do not touch `StockPrice` at all. We just create a new observer and register it.

**javascript**

```javascript
class DailyReportGenerator implements StockObserver {
    private int updateCount = 0;
    private double highestPrice = Double.MIN_VALUE;
    private double lowestPrice  = Double.MAX_VALUE;
    private String symbol;

    @Override
    public void update(StockPrice stock) {
        this.symbol   = stock.getSymbol();
        double price  = stock.getPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice)  lowestPrice  = price;

        System.out.println("DailyReport → Update #" + updateCount +
                           " recorded for " + symbol);
    }

    public void printReport() {
        System.out.println("\n=== Daily Report: " + symbol + " ===");
        System.out.println("Total Updates : " + updateCount);
        System.out.println("Highest Price : $" + highestPrice);
        System.out.println("Lowest Price  : $" + lowestPrice);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class DailyReportGenerator(StockObserver):
    def __init__(self):
        self.update_count = 0
        self.highest_price = float("-inf")
        self.lowest_price = float("inf")
        self.symbol = None

    def update(self, stock):
        self.symbol = stock.get_symbol()
        price = stock.get_price()
        self.update_count += 1

        if price > self.highest_price:
            self.highest_price = price
        if price < self.lowest_price:
            self.lowest_price = price

        print(f"DailyReport → Update #{self.update_count} recorded for {self.symbol}")

    def print_report(self):
        print(f"\n=== Daily Report: {self.symbol} ===")
        print(f"Total Updates : {self.update_count}")
        print(f"Highest Price : ${self.highest_price}")
        print(f"Lowest Price  : ${self.lowest_price}")


if __name__ == "__main__":
    stock_price = StockPrice()
    report = DailyReportGenerator()
    stock_price.register(report)

    stock_price.price_updated("AAPL", 178.50)
    stock_price.price_updated("AAPL", 182.30)
    stock_price.price_updated("AAPL", 173.80)

    report.print_report()
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stockPrice = new StockPrice();
        DailyReportGenerator report = new DailyReportGenerator();
        stockPrice.register(report);

        stockPrice.priceUpdated("AAPL", 178.50);
        stockPrice.priceUpdated("AAPL", 182.30);
        stockPrice.priceUpdated("AAPL", 173.80);

        report.printReport();
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class DailyReportGenerator implements StockObserver {
    private int updateCount = 0;
    private double highestPrice = -Double.MAX_VALUE;
    private double lowestPrice  = Double.MAX_VALUE;
    private String symbol;

    @Override
    public void update(StockPrice stock) {
        this.symbol   = stock.getSymbol();
        double price  = stock.getPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice)  lowestPrice  = price;

        System.out.println("DailyReport → Update #" + updateCount +
                           " recorded for " + symbol);
    }

    public void printReport() {
        System.out.println("\n=== Daily Report: " + symbol + " ===");
        System.out.println("Total Updates : " + updateCount);
        System.out.println("Highest Price : $" + highestPrice);
        System.out.println("Lowest Price  : $" + lowestPrice);
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class DailyReportGenerator : public StockObserver {
    int updateCount = 0;
    double highestPrice = numeric_limits<double>::lowest();
    double lowestPrice = numeric_limits<double>::max();
    string symbol;
public:
    void update(StockPrice& stock) override {
        symbol = stock.getSymbol();
        double price = stock.getPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice) lowestPrice = price;

        cout << "DailyReport → Update #" << updateCount << " recorded for " << symbol << endl;
    }

    void printReport() {
        cout << endl << "=== Daily Report: " << symbol << " ===" << endl;
        cout << "Total Updates : " << updateCount << endl;
        cout << "Highest Price : $" << fmtNum(highestPrice) << endl;
        cout << "Lowest Price  : $" << fmtNum(lowestPrice) << endl;
    }
};

int main() {
    StockPrice stockPrice;
    DailyReportGenerator report;
    stockPrice.registerObserver(&report);

    stockPrice.priceUpdated("AAPL", 178.50);
    stockPrice.priceUpdated("AAPL", 182.30);
    stockPrice.priceUpdated("AAPL", 173.80);

    report.printReport();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stockPrice = new StockPrice();
        DailyReportGenerator report = new DailyReportGenerator();
        stockPrice.Register(report);

        stockPrice.PriceUpdated("AAPL", 178.50);
        stockPrice.PriceUpdated("AAPL", 182.30);
        stockPrice.PriceUpdated("AAPL", 173.80);

        report.PrintReport();
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class DailyReportGenerator : StockObserver
{
    private int updateCount = 0;
    private double highestPrice = double.MinValue;
    private double lowestPrice = double.MaxValue;
    private string symbol;

    public void Update(StockPrice stock)
    {
        this.symbol = stock.GetSymbol();
        double price = stock.GetPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice) lowestPrice = price;

        Console.WriteLine("DailyReport → Update #" + updateCount +
                          " recorded for " + symbol);
    }

    public void PrintReport()
    {
        Console.WriteLine("\n=== Daily Report: " + symbol + " ===");
        Console.WriteLine("Total Updates : " + updateCount);
        Console.WriteLine("Highest Price : $" + Fmt.Num(highestPrice));
        Console.WriteLine("Lowest Price  : $" + Fmt.Num(lowestPrice));
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type DailyReportGenerator struct {
	updateCount  int
	highestPrice float64
	lowestPrice  float64
	symbol       string
}

func NewDailyReportGenerator() *DailyReportGenerator {
	return &DailyReportGenerator{highestPrice: -math.MaxFloat64, lowestPrice: math.MaxFloat64}
}

func (r *DailyReportGenerator) update(stock *StockPrice) {
	r.symbol = stock.getSymbol()
	price := stock.getPrice()
	r.updateCount++

	if price > r.highestPrice {
		r.highestPrice = price
	}
	if price < r.lowestPrice {
		r.lowestPrice = price
	}

	fmt.Println("DailyReport → Update #" + strconv.Itoa(r.updateCount) + " recorded for " + r.symbol)
}

func (r *DailyReportGenerator) printReport() {
	fmt.Println("\n=== Daily Report: " + r.symbol + " ===")
	fmt.Println("Total Updates : " + strconv.Itoa(r.updateCount))
	fmt.Println("Highest Price : $" + fmtNum(r.highestPrice))
	fmt.Println("Lowest Price  : $" + fmtNum(r.lowestPrice))
}

func main() {
	stockPrice := &StockPrice{}
	report := NewDailyReportGenerator()
	stockPrice.register(report)

	stockPrice.priceUpdated("AAPL", 178.50)
	stockPrice.priceUpdated("AAPL", 182.30)
	stockPrice.priceUpdated("AAPL", 173.80)

	report.printReport()
}

```

To use it just register it:

**javascript**

```javascript
DailyReportGenerator report = new DailyReportGenerator();
stockPrice.register(report);

// after updates...
report.printReport();
```

**python**

```python
from abc import ABC, abstractmethod


class StockObserver(ABC):
    @abstractmethod
    def update(self, stock_price):
        pass


class StockSubject(ABC):
    @abstractmethod
    def register(self, observer):
        pass

    @abstractmethod
    def remove(self, observer):
        pass

    @abstractmethod
    def notify_observers(self):
        pass


class StockPrice(StockSubject):
    def __init__(self):
        self.symbol = None
        self.price = None
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def notify_observers(self):
        for observer in self.observers:
            observer.update(self)

    def price_updated(self, symbol, new_price):
        self.symbol = symbol
        self.price = new_price

        print(f"\nStockPrice: {symbol} updated to ${new_price}")
        self.notify_observers()

    def get_symbol(self):
        return self.symbol

    def get_price(self):
        return self.price


class DailyReportGenerator(StockObserver):
    def __init__(self):
        self.update_count = 0
        self.highest_price = float("-inf")
        self.lowest_price = float("inf")
        self.symbol = None

    def update(self, stock):
        self.symbol = stock.get_symbol()
        price = stock.get_price()
        self.update_count += 1

        if price > self.highest_price:
            self.highest_price = price
        if price < self.lowest_price:
            self.lowest_price = price

        print(f"DailyReport → Update #{self.update_count} recorded for {self.symbol}")

    def print_report(self):
        print(f"\n=== Daily Report: {self.symbol} ===")
        print(f"Total Updates : {self.update_count}")
        print(f"Highest Price : ${self.highest_price}")
        print(f"Lowest Price  : ${self.lowest_price}")


if __name__ == "__main__":
    stock_price = StockPrice()

    report = DailyReportGenerator()
    stock_price.register(report)

    # after updates...
    stock_price.price_updated("AAPL", 178.50)
    stock_price.price_updated("AAPL", 182.30)

    report.print_report()
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        StockPrice stockPrice = new StockPrice();

        DailyReportGenerator report = new DailyReportGenerator();
        stockPrice.register(report);

        // after updates...
        stockPrice.priceUpdated("AAPL", 178.50);
        stockPrice.priceUpdated("AAPL", 182.30);

        report.printReport();
    }
}

interface StockObserver {
    void update(StockPrice stockPrice);
}

interface StockSubject {
    void register(StockObserver observer);
    void remove(StockObserver observer);
    void notifyObservers();
}

class StockPrice implements StockSubject {
    private String symbol;
    private double price;

    private final List<StockObserver> observers = new ArrayList<>();

    @Override
    public void register(StockObserver observer) {
        observers.add(observer);
    }

    @Override
    public void remove(StockObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers() {
        for (StockObserver observer : observers) {
            observer.update(this);
        }
    }

    public void priceUpdated(String symbol, double newPrice) {
        this.symbol = symbol;
        this.price  = newPrice;

        System.out.println("\nStockPrice: " + symbol +
                           " updated to $" + newPrice);
        notifyObservers();
    }

    // Getters
    public String getSymbol() { return symbol; }
    public double getPrice()  { return price;  }
}

class DailyReportGenerator implements StockObserver {
    private int updateCount = 0;
    private double highestPrice = -Double.MAX_VALUE;
    private double lowestPrice  = Double.MAX_VALUE;
    private String symbol;

    @Override
    public void update(StockPrice stock) {
        this.symbol   = stock.getSymbol();
        double price  = stock.getPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice)  lowestPrice  = price;

        System.out.println("DailyReport → Update #" + updateCount +
                           " recorded for " + symbol);
    }

    public void printReport() {
        System.out.println("\n=== Daily Report: " + symbol + " ===");
        System.out.println("Total Updates : " + updateCount);
        System.out.println("Highest Price : $" + highestPrice);
        System.out.println("Lowest Price  : $" + lowestPrice);
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class StockPrice;

class StockObserver {
public:
    virtual void update(StockPrice& stockPrice) = 0;
    virtual ~StockObserver() = default;
};

class StockSubject {
public:
    virtual void registerObserver(StockObserver* observer) = 0;
    virtual void removeObserver(StockObserver* observer) = 0;
    virtual void notifyObservers() = 0;
    virtual ~StockSubject() = default;
};

class StockPrice : public StockSubject {
    string symbol;
    double price;
    vector<StockObserver*> observers;
public:
    void registerObserver(StockObserver* observer) override {
        observers.push_back(observer);
    }

    void removeObserver(StockObserver* observer) override {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void notifyObservers() override {
        for (auto observer : observers) {
            observer->update(*this);
        }
    }

    void priceUpdated(const string& symbol, double newPrice) {
        this->symbol = symbol;
        this->price = newPrice;

        cout << endl << "StockPrice: " << symbol << " updated to $" << fmtNum(newPrice) << endl;
        notifyObservers();
    }

    string getSymbol() { return symbol; }
    double getPrice() { return price; }
};

class DailyReportGenerator : public StockObserver {
    int updateCount = 0;
    double highestPrice = numeric_limits<double>::lowest();
    double lowestPrice = numeric_limits<double>::max();
    string symbol;
public:
    void update(StockPrice& stock) override {
        symbol = stock.getSymbol();
        double price = stock.getPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice) lowestPrice = price;

        cout << "DailyReport → Update #" << updateCount << " recorded for " << symbol << endl;
    }

    void printReport() {
        cout << endl << "=== Daily Report: " << symbol << " ===" << endl;
        cout << "Total Updates : " << updateCount << endl;
        cout << "Highest Price : $" << fmtNum(highestPrice) << endl;
        cout << "Lowest Price  : $" << fmtNum(lowestPrice) << endl;
    }
};

int main() {
    StockPrice stockPrice;

    DailyReportGenerator report;
    stockPrice.registerObserver(&report);

    // after updates...
    stockPrice.priceUpdated("AAPL", 178.50);
    stockPrice.priceUpdated("AAPL", 182.30);

    report.printReport();
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        StockPrice stockPrice = new StockPrice();

        DailyReportGenerator report = new DailyReportGenerator();
        stockPrice.Register(report);

        // after updates...
        stockPrice.PriceUpdated("AAPL", 178.50);
        stockPrice.PriceUpdated("AAPL", 182.30);

        report.PrintReport();
    }
}

interface StockObserver
{
    void Update(StockPrice stockPrice);
}

interface StockSubject
{
    void Register(StockObserver observer);
    void Remove(StockObserver observer);
    void NotifyObservers();
}

class StockPrice : StockSubject
{
    private string symbol;
    private double price;

    private readonly List<StockObserver> observers = new List<StockObserver>();

    public void Register(StockObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(StockObserver observer)
    {
        observers.Remove(observer);
    }

    public void NotifyObservers()
    {
        foreach (StockObserver observer in observers)
        {
            observer.Update(this);
        }
    }

    public void PriceUpdated(string symbol, double newPrice)
    {
        this.symbol = symbol;
        this.price = newPrice;

        Console.WriteLine("\nStockPrice: " + symbol +
                          " updated to $" + Fmt.Num(newPrice));
        NotifyObservers();
    }

    // Getters
    public string GetSymbol() { return symbol; }
    public double GetPrice() { return price; }
}

class DailyReportGenerator : StockObserver
{
    private int updateCount = 0;
    private double highestPrice = double.MinValue;
    private double lowestPrice = double.MaxValue;
    private string symbol;

    public void Update(StockPrice stock)
    {
        this.symbol = stock.GetSymbol();
        double price = stock.GetPrice();
        updateCount++;

        if (price > highestPrice) highestPrice = price;
        if (price < lowestPrice) lowestPrice = price;

        Console.WriteLine("DailyReport → Update #" + updateCount +
                          " recorded for " + symbol);
    }

    public void PrintReport()
    {
        Console.WriteLine("\n=== Daily Report: " + symbol + " ===");
        Console.WriteLine("Total Updates : " + updateCount);
        Console.WriteLine("Highest Price : $" + Fmt.Num(highestPrice));
        Console.WriteLine("Lowest Price  : $" + Fmt.Num(lowestPrice));
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type StockObserver interface {
	update(stockPrice *StockPrice)
}

type StockSubject interface {
	register(observer StockObserver)
	remove(observer StockObserver)
	notifyObservers()
}

type StockPrice struct {
	symbol    string
	price     float64
	observers []StockObserver
}

var _ StockSubject = (*StockPrice)(nil)

func (s *StockPrice) register(observer StockObserver) {
	s.observers = append(s.observers, observer)
}

func (s *StockPrice) remove(observer StockObserver) {
	for i, o := range s.observers {
		if o == observer {
			s.observers = append(s.observers[:i], s.observers[i+1:]...)
			return
		}
	}
}

func (s *StockPrice) notifyObservers() {
	for _, observer := range s.observers {
		observer.update(s)
	}
}

func (s *StockPrice) priceUpdated(symbol string, newPrice float64) {
	s.symbol = symbol
	s.price = newPrice

	fmt.Println("\nStockPrice: " + symbol + " updated to $" + fmtNum(newPrice))
	s.notifyObservers()
}

func (s *StockPrice) getSymbol() string { return s.symbol }
func (s *StockPrice) getPrice() float64 { return s.price }

type DailyReportGenerator struct {
	updateCount  int
	highestPrice float64
	lowestPrice  float64
	symbol       string
}

func NewDailyReportGenerator() *DailyReportGenerator {
	return &DailyReportGenerator{highestPrice: -math.MaxFloat64, lowestPrice: math.MaxFloat64}
}

func (r *DailyReportGenerator) update(stock *StockPrice) {
	r.symbol = stock.getSymbol()
	price := stock.getPrice()
	r.updateCount++

	if price > r.highestPrice {
		r.highestPrice = price
	}
	if price < r.lowestPrice {
		r.lowestPrice = price
	}

	fmt.Println("DailyReport → Update #" + strconv.Itoa(r.updateCount) + " recorded for " + r.symbol)
}

func (r *DailyReportGenerator) printReport() {
	fmt.Println("\n=== Daily Report: " + r.symbol + " ===")
	fmt.Println("Total Updates : " + strconv.Itoa(r.updateCount))
	fmt.Println("Highest Price : $" + fmtNum(r.highestPrice))
	fmt.Println("Lowest Price  : $" + fmtNum(r.lowestPrice))
}

func main() {
	stockPrice := &StockPrice{}

	report := NewDailyReportGenerator()
	stockPrice.register(report)

	// after updates...
	stockPrice.priceUpdated("AAPL", 178.50)
	stockPrice.priceUpdated("AAPL", 182.30)

	report.printReport()
}

```

The key point we added a completely new feature without modifying a single line in `StockPrice`, `PriceDisplay`, `AlertService`, or `TradingBot`. This is the **Open/Closed Principle** in action.

---

## 6. Practical Example: Weather Station

A `WeatherStation` publishes live weather updates. Multiple observers react to every update a `TemperatureDisplay` shows the current temperature, a `HumidityMonitor` tracks humidity levels, and a `StormAlert` warns users when conditions get dangerous.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245808311-c7f2dea2.png

Implementation

**javascript**

```javascript
import java.util.ArrayList;
import java.util.List;

// Observer Interface
interface WeatherObserver {
    void onWeatherUpdate(WeatherStation station);
}

// Subject
class WeatherStation {
    private double temperature;
    private double humidity;
    private double windSpeed;
    private final List<WeatherObserver> observers = new ArrayList<>();

    public void register(WeatherObserver observer) {
        observers.add(observer);
    }

    public void remove(WeatherObserver observer) {
        observers.remove(observer);
    }

    private void notifyObservers() {
        for (WeatherObserver observer : observers) {
            observer.onWeatherUpdate(this);
        }
    }

    public void updateWeather(double temp, double humidity, double windSpeed) {
        this.temperature = temp;
        this.humidity    = humidity;
        this.windSpeed   = windSpeed;
        System.out.println("\nWeatherStation: Temp=" + temp +
                           "C, Humidity=" + humidity +
                           "%, Wind=" + windSpeed + "km/h");
        notifyObservers();
    }

    public double getTemperature() { return temperature; }
    public double getHumidity()    { return humidity;    }
    public double getWindSpeed()   { return windSpeed;   }
}

// Concrete Observers
class TemperatureDisplay implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        System.out.println("TempDisplay → Current temperature: " +
                           station.getTemperature() + "C");
    }
}

class HumidityMonitor implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        System.out.println("HumidityMonitor → Humidity level: " +
                           station.getHumidity() + "%");
    }
}

class StormAlert implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        if (station.getWindSpeed() > 80) {
            System.out.println("StormAlert → WARNING! High winds: " +
                               station.getWindSpeed() + "km/h");
        }
    }
}

// Client
public class Main {
    public static void main(String[] args) {
        WeatherStation station = new WeatherStation();

        TemperatureDisplay display  = new TemperatureDisplay();
        HumidityMonitor    humidity = new HumidityMonitor();
        StormAlert         alert    = new StormAlert();

        station.register(display);
        station.register(humidity);
        station.register(alert);

        station.updateWeather(22.5, 60.0, 15.0);
        station.updateWeather(19.0, 75.0, 55.0);
        station.updateWeather(15.5, 90.0, 95.0);

        System.out.println("\n--- HumidityMonitor unsubscribed ---");
        station.remove(humidity);
        station.updateWeather(14.0, 88.0, 100.0);
    }
}
```

**python**

```python
# Observer Interface
from abc import ABC, abstractmethod


class WeatherObserver(ABC):
    @abstractmethod
    def on_weather_update(self, station):
        pass


# Subject
class WeatherStation:
    def __init__(self):
        self.temperature = 0.0
        self.humidity = 0.0
        self.wind_speed = 0.0
        self.observers = []

    def register(self, observer):
        self.observers.append(observer)

    def remove(self, observer):
        self.observers.remove(observer)

    def _notify_observers(self):
        for observer in self.observers:
            observer.on_weather_update(self)

    def update_weather(self, temp, humidity, wind_speed):
        self.temperature = temp
        self.humidity = humidity
        self.wind_speed = wind_speed
        print(f"\nWeatherStation: Temp={temp}C, Humidity={humidity}%, Wind={wind_speed}km/h")
        self._notify_observers()

    def get_temperature(self):
        return self.temperature

    def get_humidity(self):
        return self.humidity

    def get_wind_speed(self):
        return self.wind_speed


# Concrete Observers
class TemperatureDisplay(WeatherObserver):
    def on_weather_update(self, station):
        print(f"TempDisplay → Current temperature: {station.get_temperature()}C")


class HumidityMonitor(WeatherObserver):
    def on_weather_update(self, station):
        print(f"HumidityMonitor → Humidity level: {station.get_humidity()}%")


class StormAlert(WeatherObserver):
    def on_weather_update(self, station):
        if station.get_wind_speed() > 80:
            print(f"StormAlert → WARNING! High winds: {station.get_wind_speed()}km/h")


# Client
if __name__ == "__main__":
    station = WeatherStation()

    display = TemperatureDisplay()
    humidity = HumidityMonitor()
    alert = StormAlert()

    station.register(display)
    station.register(humidity)
    station.register(alert)

    station.update_weather(22.5, 60.0, 15.0)
    station.update_weather(19.0, 75.0, 55.0)
    station.update_weather(15.5, 90.0, 95.0)

    print("\n--- HumidityMonitor unsubscribed ---")
    station.remove(humidity)
    station.update_weather(14.0, 88.0, 100.0)
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

// Client
public class Main {
    public static void main(String[] args) {
        WeatherStation station = new WeatherStation();

        TemperatureDisplay display  = new TemperatureDisplay();
        HumidityMonitor    humidity = new HumidityMonitor();
        StormAlert         alert    = new StormAlert();

        station.register(display);
        station.register(humidity);
        station.register(alert);

        station.updateWeather(22.5, 60.0, 15.0);
        station.updateWeather(19.0, 75.0, 55.0);
        station.updateWeather(15.5, 90.0, 95.0);

        System.out.println("\n--- HumidityMonitor unsubscribed ---");
        station.remove(humidity);
        station.updateWeather(14.0, 88.0, 100.0);
    }
}

// Observer Interface
interface WeatherObserver {
    void onWeatherUpdate(WeatherStation station);
}

// Subject
class WeatherStation {
    private double temperature;
    private double humidity;
    private double windSpeed;
    private final List<WeatherObserver> observers = new ArrayList<>();

    public void register(WeatherObserver observer) {
        observers.add(observer);
    }

    public void remove(WeatherObserver observer) {
        observers.remove(observer);
    }

    private void notifyObservers() {
        for (WeatherObserver observer : observers) {
            observer.onWeatherUpdate(this);
        }
    }

    public void updateWeather(double temp, double humidity, double windSpeed) {
        this.temperature = temp;
        this.humidity    = humidity;
        this.windSpeed   = windSpeed;
        System.out.println("\nWeatherStation: Temp=" + temp +
                           "C, Humidity=" + humidity +
                           "%, Wind=" + windSpeed + "km/h");
        notifyObservers();
    }

    public double getTemperature() { return temperature; }
    public double getHumidity()    { return humidity;    }
    public double getWindSpeed()   { return windSpeed;   }
}

// Concrete Observers
class TemperatureDisplay implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        System.out.println("TempDisplay → Current temperature: " +
                           station.getTemperature() + "C");
    }
}

class HumidityMonitor implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        System.out.println("HumidityMonitor → Humidity level: " +
                           station.getHumidity() + "%");
    }
}

class StormAlert implements WeatherObserver {
    @Override
    public void onWeatherUpdate(WeatherStation station) {
        if (station.getWindSpeed() > 80) {
            System.out.println("StormAlert → WARNING! High winds: " +
                               station.getWindSpeed() + "km/h");
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

string fmtNum(double value) {
    ostringstream out;
    out << setprecision(15) << value;
    string text = out.str();
    if (text.find('.') == string::npos) {
        text += ".0";
    }
    return text;
}

class WeatherStation;

// Observer Interface
class WeatherObserver {
public:
    virtual void onWeatherUpdate(WeatherStation& station) = 0;
    virtual ~WeatherObserver() = default;
};

// Subject
class WeatherStation {
    double temperature = 0.0;
    double humidity = 0.0;
    double windSpeed = 0.0;
    vector<WeatherObserver*> observers;

    void notifyObservers() {
        for (auto observer : observers) {
            observer->onWeatherUpdate(*this);
        }
    }
public:
    void registerObserver(WeatherObserver* observer) {
        observers.push_back(observer);
    }

    void removeObserver(WeatherObserver* observer) {
        observers.erase(std::remove(observers.begin(), observers.end(), observer), observers.end());
    }

    void updateWeather(double temp, double hum, double wind) {
        temperature = temp;
        humidity = hum;
        windSpeed = wind;
        cout << endl << "WeatherStation: Temp=" << fmtNum(temp) << "C, Humidity=" << fmtNum(hum) << "%, Wind=" << fmtNum(wind) << "km/h" << endl;
        notifyObservers();
    }

    double getTemperature() { return temperature; }
    double getHumidity() { return humidity; }
    double getWindSpeed() { return windSpeed; }
};

// Concrete Observers
class TemperatureDisplay : public WeatherObserver {
public:
    void onWeatherUpdate(WeatherStation& station) override {
        cout << "TempDisplay → Current temperature: " << fmtNum(station.getTemperature()) << "C" << endl;
    }
};

class HumidityMonitor : public WeatherObserver {
public:
    void onWeatherUpdate(WeatherStation& station) override {
        cout << "HumidityMonitor → Humidity level: " << fmtNum(station.getHumidity()) << "%" << endl;
    }
};

class StormAlert : public WeatherObserver {
public:
    void onWeatherUpdate(WeatherStation& station) override {
        if (station.getWindSpeed() > 80) {
            cout << "StormAlert → WARNING! High winds: " << fmtNum(station.getWindSpeed()) << "km/h" << endl;
        }
    }
};

// Client
int main() {
    WeatherStation station;

    TemperatureDisplay display;
    HumidityMonitor humidity;
    StormAlert alert;

    station.registerObserver(&display);
    station.registerObserver(&humidity);
    station.registerObserver(&alert);

    station.updateWeather(22.5, 60.0, 15.0);
    station.updateWeather(19.0, 75.0, 55.0);
    station.updateWeather(15.5, 90.0, 95.0);

    cout << endl << "--- HumidityMonitor unsubscribed ---" << endl;
    station.removeObserver(&humidity);
    station.updateWeather(14.0, 88.0, 100.0);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

// Client
class Program
{
    static void Main(string[] args)
    {
        WeatherStation station = new WeatherStation();

        TemperatureDisplay display = new TemperatureDisplay();
        HumidityMonitor humidity = new HumidityMonitor();
        StormAlert alert = new StormAlert();

        station.Register(display);
        station.Register(humidity);
        station.Register(alert);

        station.UpdateWeather(22.5, 60.0, 15.0);
        station.UpdateWeather(19.0, 75.0, 55.0);
        station.UpdateWeather(15.5, 90.0, 95.0);

        Console.WriteLine("\n--- HumidityMonitor unsubscribed ---");
        station.Remove(humidity);
        station.UpdateWeather(14.0, 88.0, 100.0);
    }
}

// Observer Interface
interface WeatherObserver
{
    void OnWeatherUpdate(WeatherStation station);
}

// Subject
class WeatherStation
{
    private double temperature;
    private double humidity;
    private double windSpeed;
    private readonly List<WeatherObserver> observers = new List<WeatherObserver>();

    public void Register(WeatherObserver observer)
    {
        observers.Add(observer);
    }

    public void Remove(WeatherObserver observer)
    {
        observers.Remove(observer);
    }

    private void NotifyObservers()
    {
        foreach (WeatherObserver observer in observers)
        {
            observer.OnWeatherUpdate(this);
        }
    }

    public void UpdateWeather(double temp, double humidity, double windSpeed)
    {
        this.temperature = temp;
        this.humidity = humidity;
        this.windSpeed = windSpeed;
        Console.WriteLine("\nWeatherStation: Temp=" + Fmt.Num(temp) +
                          "C, Humidity=" + Fmt.Num(humidity) +
                          "%, Wind=" + Fmt.Num(windSpeed) + "km/h");
        NotifyObservers();
    }

    public double GetTemperature() { return temperature; }
    public double GetHumidity() { return humidity; }
    public double GetWindSpeed() { return windSpeed; }
}

// Concrete Observers
class TemperatureDisplay : WeatherObserver
{
    public void OnWeatherUpdate(WeatherStation station)
    {
        Console.WriteLine("TempDisplay → Current temperature: " +
                          Fmt.Num(station.GetTemperature()) + "C");
    }
}

class HumidityMonitor : WeatherObserver
{
    public void OnWeatherUpdate(WeatherStation station)
    {
        Console.WriteLine("HumidityMonitor → Humidity level: " +
                          Fmt.Num(station.GetHumidity()) + "%");
    }
}

class StormAlert : WeatherObserver
{
    public void OnWeatherUpdate(WeatherStation station)
    {
        if (station.GetWindSpeed() > 80)
        {
            Console.WriteLine("StormAlert → WARNING! High winds: " +
                              Fmt.Num(station.GetWindSpeed()) + "km/h");
        }
    }
}

static class Fmt
{
    public static string Num(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0)
        {
            text += ".0";
        }
        return text;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func fmtNum(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

// Observer Interface
type WeatherObserver interface {
	onWeatherUpdate(station *WeatherStation)
}

// Subject
type WeatherStation struct {
	temperature float64
	humidity    float64
	windSpeed   float64
	observers   []WeatherObserver
}

func (w *WeatherStation) register(observer WeatherObserver) {
	w.observers = append(w.observers, observer)
}

func (w *WeatherStation) remove(observer WeatherObserver) {
	for i, o := range w.observers {
		if o == observer {
			w.observers = append(w.observers[:i], w.observers[i+1:]...)
			return
		}
	}
}

func (w *WeatherStation) notifyObservers() {
	for _, observer := range w.observers {
		observer.onWeatherUpdate(w)
	}
}

func (w *WeatherStation) updateWeather(temp, humidity, windSpeed float64) {
	w.temperature = temp
	w.humidity = humidity
	w.windSpeed = windSpeed
	fmt.Println("\nWeatherStation: Temp=" + fmtNum(temp) +
		"C, Humidity=" + fmtNum(humidity) +
		"%, Wind=" + fmtNum(windSpeed) + "km/h")
	w.notifyObservers()
}

func (w *WeatherStation) getTemperature() float64 { return w.temperature }
func (w *WeatherStation) getHumidity() float64    { return w.humidity }
func (w *WeatherStation) getWindSpeed() float64   { return w.windSpeed }

// Concrete Observers
type TemperatureDisplay struct{}

func (t *TemperatureDisplay) onWeatherUpdate(station *WeatherStation) {
	fmt.Println("TempDisplay → Current temperature: " + fmtNum(station.getTemperature()) + "C")
}

type HumidityMonitor struct{}

func (h *HumidityMonitor) onWeatherUpdate(station *WeatherStation) {
	fmt.Println("HumidityMonitor → Humidity level: " + fmtNum(station.getHumidity()) + "%")
}

type StormAlert struct{}

func (s *StormAlert) onWeatherUpdate(station *WeatherStation) {
	if station.getWindSpeed() > 80 {
		fmt.Println("StormAlert → WARNING! High winds: " + fmtNum(station.getWindSpeed()) + "km/h")
	}
}

func main() {
	// Client
	station := &WeatherStation{}

	display := &TemperatureDisplay{}
	humidity := &HumidityMonitor{}
	alert := &StormAlert{}

	station.register(display)
	station.register(humidity)
	station.register(alert)

	station.updateWeather(22.5, 60.0, 15.0)
	station.updateWeather(19.0, 75.0, 55.0)
	station.updateWeather(15.5, 90.0, 95.0)

	fmt.Println("\n--- HumidityMonitor unsubscribed ---")
	station.remove(humidity)
	station.updateWeather(14.0, 88.0, 100.0)
}

```

**Output**

**java**

```java
WeatherStation: Temp=22.5C, Humidity=60.0%, Wind=15.0km/h
TempDisplay → Current temperature: 22.5C
HumidityMonitor → Humidity level: 60.0%

WeatherStation: Temp=19.0C, Humidity=75.0%, Wind=55.0km/h
TempDisplay → Current temperature: 19.0C
HumidityMonitor → Humidity level: 75.0%

WeatherStation: Temp=15.5C, Humidity=90.0%, Wind=95.0km/h
TempDisplay → Current temperature: 15.5C
HumidityMonitor → Humidity level: 90.0%
StormAlert → WARNING! High winds: 95.0km/h

--- HumidityMonitor unsubscribed ---

WeatherStation: Temp=14.0C, Humidity=88.0%, Wind=100.0km/h
TempDisplay → Current temperature: 14.0C
StormAlert → WARNING! High winds: 100.0km/h
```

`WeatherStation`has no idea whether it is feeding a display, a monitor, or an alert system. It just calls`onWeatherUpdate()`on whoever is registered. Adding a new observer like a`RainfallTracker`means one new class nothing else changes.
