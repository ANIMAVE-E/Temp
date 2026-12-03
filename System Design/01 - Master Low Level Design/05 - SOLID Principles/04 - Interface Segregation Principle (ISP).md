# Interface Segregation Principle (ISP)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/isp

Have you ever implemented an interface… only to leave half the methods empty because your class simply didn't need them?

Or added one method to a shared interface… and watched five unrelated classes break instantly?

If yes, you've likely violated the **Interface Segregation Principle (ISP).**

ISP is simple:

> **No class should be forced to implement methods it doesn't use.**

ISP is the **"I"** in **SOLID.** When interfaces grow too large, they become a burden. Classes are forced to implement things they don't need, fake methods start appearing everywhere, and a single interface change ripples through your entire codebase.

This chapter covers what ISP really means, why fat interfaces cause real damage, how to split them properly, and the mistakes to avoid along the way.

Let's start with a real example.

---

## 1. The Problem: A Fat Interface

Imagine you are building a smart home system that controls different types of devices:

- Basic devices (lights, fans)
- Advanced devices (smart TVs, security cameras)

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245771943-a6c8667e.png

All seven methods crammed into one interface. Every class is forced to implement everything even methods it will never use.`SmartLight`ends up with four broken or empty methods just to satisfy the compiler.

You might start with what feels like a convenient design: a single unified interface that handles everything.

**javascript**

```javascript
interface SmartDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);

    void streamContent(String url);
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


class SmartDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass

    @abstractmethod
    def stream_content(self, url):
        pass

    @abstractmethod
    def record_footage(self, filename):
        pass

    @abstractmethod
    def enable_motion_detection(self, enabled):
        pass

    @abstractmethod
    def send_security_alert(self, message):
        pass


class MinimalDevice(SmartDevice):
    # A minimal implementation just to prove the interface works;
    # notice every class is forced to provide all seven methods.
    def turn_on(self):
        print("Device turned on.")

    def turn_off(self):
        print("Device turned off.")

    def adjust_brightness(self, level):
        print(f"Brightness set to: {level}")

    def stream_content(self, url):
        raise NotImplementedError("Not supported.")

    def record_footage(self, filename):
        raise NotImplementedError("Not supported.")

    def enable_motion_detection(self, enabled):
        pass  # no-op

    def send_security_alert(self, message):
        raise NotImplementedError("Not supported.")


if __name__ == "__main__":
    device = MinimalDevice()
    device.turn_on()
    device.adjust_brightness(40)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // A minimal implementation just to prove the interface compiles;
        // notice every class is forced to provide all seven methods.
        SmartDevice device = new SmartDevice() {
            public void turnOn() { System.out.println("Device turned on."); }
            public void turnOff() { System.out.println("Device turned off."); }
            public void adjustBrightness(int level) { System.out.println("Brightness set to: " + level); }
            public void streamContent(String url) { throw new UnsupportedOperationException("Not supported."); }
            public void recordFootage(String filename) { throw new UnsupportedOperationException("Not supported."); }
            public void enableMotionDetection(boolean enabled) { /* no-op */ }
            public void sendSecurityAlert(String message) { throw new UnsupportedOperationException("Not supported."); }
        };

        device.turnOn();
        device.adjustBrightness(40);
    }
}

interface SmartDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);

    void streamContent(String url);
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class SmartDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;

    virtual void stream_content(const std::string& url) = 0;
    virtual void record_footage(const std::string& filename) = 0;
    virtual void enable_motion_detection(bool enabled) = 0;
    virtual void send_security_alert(const std::string& message) = 0;

    virtual ~SmartDevice() = default;
};

class MinimalDevice : public SmartDevice {
public:
    void turn_on() override { std::cout << "Device turned on." << std::endl; }
    void turn_off() override { std::cout << "Device turned off." << std::endl; }
    void adjust_brightness(int level) override {
        std::cout << "Brightness set to: " << level << std::endl;
    }
    void stream_content(const std::string& url) override {
        throw std::runtime_error("Not supported.");
    }
    void record_footage(const std::string& filename) override {
        throw std::runtime_error("Not supported.");
    }
    void enable_motion_detection(bool enabled) override { /* no-op */ }
    void send_security_alert(const std::string& message) override {
        throw std::runtime_error("Not supported.");
    }
};

int main() {
    MinimalDevice device;
    device.turn_on();
    device.adjust_brightness(40);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        ISmartDevice device = new MinimalDevice();

        device.TurnOn();
        device.AdjustBrightness(40);
    }
}

interface ISmartDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);

    void StreamContent(string url);
    void RecordFootage(string filename);
    void EnableMotionDetection(bool enabled);
    void SendSecurityAlert(string message);
}

class MinimalDevice : ISmartDevice
{
    public void TurnOn() { Console.WriteLine("Device turned on."); }
    public void TurnOff() { Console.WriteLine("Device turned off."); }
    public void AdjustBrightness(int level) { Console.WriteLine("Brightness set to: " + level); }
    public void StreamContent(string url) { throw new NotSupportedException("Not supported."); }
    public void RecordFootage(string filename) { throw new NotSupportedException("Not supported."); }
    public void EnableMotionDetection(bool enabled) { }
    public void SendSecurityAlert(string message) { throw new NotSupportedException("Not supported."); }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type SmartDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)

	StreamContent(url string) error
	RecordFootage(filename string) error
	EnableMotionDetection(enabled bool)
	SendSecurityAlert(message string) error
}

type MinimalDevice struct{}

func (d *MinimalDevice) TurnOn()  { fmt.Println("Device turned on.") }
func (d *MinimalDevice) TurnOff() { fmt.Println("Device turned off.") }
func (d *MinimalDevice) AdjustBrightness(level int) {
	fmt.Printf("Brightness set to: %d\n", level)
}
func (d *MinimalDevice) StreamContent(url string) error {
	return errors.New("Not supported.")
}
func (d *MinimalDevice) RecordFootage(filename string) error {
	return errors.New("Not supported.")
}
func (d *MinimalDevice) EnableMotionDetection(enabled bool) {}
func (d *MinimalDevice) SendSecurityAlert(message string) error {
	return errors.New("Not supported.")
}

func main() {
	var device SmartDevice = &MinimalDevice{}

	device.TurnOn()
	device.AdjustBrightness(40)
}
```

At first, this seems efficient. One interface, all capabilities. But as your system grows, problems start to show.

Let's say you want to create a simple smart light, a class that should only handle turning on, off, and adjusting brightness:

**javascript**

```javascript
class SmartLight implements SmartDevice {
    @Override
    public void turnOn() {
        System.out.println("Light turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("Light turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("Brightness set to: " + level);
    }

    // Methods this class should not care about:
    @Override
    public void streamContent(String url) {
        throw new UnsupportedOperationException("Not supported.");
    }

    @Override
    public void recordFootage(String filename) {
        throw new UnsupportedOperationException("Not supported.");
    }

    @Override
    public void enableMotionDetection(boolean enabled) { /* no-op */ }

    @Override
    public void sendSecurityAlert(String message) {
        throw new UnsupportedOperationException("Not supported.");
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class SmartDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass

    @abstractmethod
    def stream_content(self, url):
        pass

    @abstractmethod
    def record_footage(self, filename):
        pass

    @abstractmethod
    def enable_motion_detection(self, enabled):
        pass

    @abstractmethod
    def send_security_alert(self, message):
        pass


class SmartLight(SmartDevice):
    def turn_on(self):
        print("Light turned on.")

    def turn_off(self):
        print("Light turned off.")

    def adjust_brightness(self, level):
        print(f"Brightness set to: {level}")

    # Methods this class should not care about:
    def stream_content(self, url):
        raise NotImplementedError("Not supported.")

    def record_footage(self, filename):
        raise NotImplementedError("Not supported.")

    def enable_motion_detection(self, enabled):
        pass  # no-op

    def send_security_alert(self, message):
        raise NotImplementedError("Not supported.")


if __name__ == "__main__":
    light = SmartLight()
    light.turn_on()
    light.adjust_brightness(70)

    try:
        light.stream_content("http://example.com/video")
    except NotImplementedError as e:
        print(f"Error: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SmartLight light = new SmartLight();
        light.turnOn();
        light.adjustBrightness(70);

        try {
            light.streamContent("http://example.com/video");
        } catch (UnsupportedOperationException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

interface SmartDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);

    void streamContent(String url);
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}

class SmartLight implements SmartDevice {
    @Override
    public void turnOn() {
        System.out.println("Light turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("Light turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("Brightness set to: " + level);
    }

    // Methods this class should not care about:
    @Override
    public void streamContent(String url) {
        throw new UnsupportedOperationException("Not supported.");
    }

    @Override
    public void recordFootage(String filename) {
        throw new UnsupportedOperationException("Not supported.");
    }

    @Override
    public void enableMotionDetection(boolean enabled) { /* no-op */ }

    @Override
    public void sendSecurityAlert(String message) {
        throw new UnsupportedOperationException("Not supported.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>

class SmartDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;

    virtual void stream_content(const std::string& url) = 0;
    virtual void record_footage(const std::string& filename) = 0;
    virtual void enable_motion_detection(bool enabled) = 0;
    virtual void send_security_alert(const std::string& message) = 0;

    virtual ~SmartDevice() = default;
};

class SmartLight : public SmartDevice {
public:
    void turn_on() override {
        std::cout << "Light turned on." << std::endl;
    }

    void turn_off() override {
        std::cout << "Light turned off." << std::endl;
    }

    void adjust_brightness(int level) override {
        std::cout << "Brightness set to: " << level << std::endl;
    }

    // Methods this class should not care about:
    void stream_content(const std::string& url) override {
        throw std::runtime_error("Not supported.");
    }

    void record_footage(const std::string& filename) override {
        throw std::runtime_error("Not supported.");
    }

    void enable_motion_detection(bool enabled) override { /* no-op */ }

    void send_security_alert(const std::string& message) override {
        throw std::runtime_error("Not supported.");
    }
};

int main() {
    SmartLight light;
    light.turn_on();
    light.adjust_brightness(70);

    try {
        light.stream_content("http://example.com/video");
    } catch (const std::runtime_error& e) {
        std::cout << "Error: " << e.what() << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        SmartLight light = new SmartLight();
        light.TurnOn();
        light.AdjustBrightness(70);

        try
        {
            light.StreamContent("http://example.com/video");
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}

interface ISmartDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);

    void StreamContent(string url);
    void RecordFootage(string filename);
    void EnableMotionDetection(bool enabled);
    void SendSecurityAlert(string message);
}

class SmartLight : ISmartDevice
{
    public void TurnOn()
    {
        Console.WriteLine("Light turned on.");
    }

    public void TurnOff()
    {
        Console.WriteLine("Light turned off.");
    }

    public void AdjustBrightness(int level)
    {
        Console.WriteLine("Brightness set to: " + level);
    }

    public void StreamContent(string url)
    {
        throw new NotSupportedException("Not supported.");
    }

    public void RecordFootage(string filename)
    {
        throw new NotSupportedException("Not supported.");
    }

    public void EnableMotionDetection(bool enabled) { }

    public void SendSecurityAlert(string message)
    {
        throw new NotSupportedException("Not supported.");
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

type SmartDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)

	StreamContent(url string) error
	RecordFootage(filename string) error
	EnableMotionDetection(enabled bool)
	SendSecurityAlert(message string) error
}

type SmartLight struct{}

func (l *SmartLight) TurnOn() {
	fmt.Println("Light turned on.")
}

func (l *SmartLight) TurnOff() {
	fmt.Println("Light turned off.")
}

func (l *SmartLight) AdjustBrightness(level int) {
	fmt.Printf("Brightness set to: %d\n", level)
}

func (l *SmartLight) StreamContent(url string) error {
	return errors.New("Not supported.")
}

func (l *SmartLight) RecordFootage(filename string) error {
	return errors.New("Not supported.")
}

func (l *SmartLight) EnableMotionDetection(enabled bool) {}

func (l *SmartLight) SendSecurityAlert(message string) error {
	return errors.New("Not supported.")
}

var _ SmartDevice = (*SmartLight)(nil)

func main() {
	light := &SmartLight{}
	light.TurnOn()
	light.AdjustBrightness(70)

	if err := light.StreamContent("http://example.com/video"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

Even though`SmartLight`only needs three methods, it is forced to implement four completely unrelated security and streaming capabilities. You either throw exceptions or write empty methods. Neither is a good outcome.

## 2. What's Wrong With This?

**Interface Pollution**

The `SmartDevice` interface is doing too much. It combines multiple unrelated responsibilities: basic device control, content streaming, security recording, and motion detection.

Any class that implements this interface must carry the weight of all seven methods even when it only needs three. This is what's known as a "fat" or "polluted" interface.

**Fragile Code**

Now imagine you add a new method like `enableFaceRecognition()`. Suddenly, all existing implementations smart lights, fans, TVs must be updated. A simple feature addition for security cameras forces changes across every device class in your system.

**Violates Liskov Substitution**

A client may expect any `SmartDevice` to support security alerts, but passing in a `SmartLight` will crash the program with an `UnsupportedOperationException`. That is a clear LSP violation. If a subtype cannot stand in for its base type without breaking callers, the contract is unreliable.

---

****

## 3. The Interface Segregation Principle (ISP)

> "Clients should not be forced to depend on methods they do not use."

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245772105-c7b70f1c.png

This matters most in growing codebases. The bigger an interface gets, the more classes it drags into changes that have nothing to do with them. One new method added to a fat interface can force updates across dozens of unrelated classes.

ISP is the **"I"** in **SOLID**, introduced by Robert C. Martin. It applies to any language that supports interfaces or abstract base classes but it hits hardest in statically typed languages like Java, where the compiler demands every interface method be implemented, whether the class needs it or not.

---

## 4. Why Does ISP Matter?

**1. Less Unnecessary Coupling**

Focused interfaces mean classes only know about what they actually use. `SmartLight` has no business knowing about `recordFootage()` or `sendSecurityAlert()`. ISP makes sure it never has to.

**2. Easier to Combine Capabilities**

Small interfaces are like building blocks. A `SecurityCamera` can implement both `Recordable` and `MotionDetectable`. A `SmartTV` can implement both `Streamable` and `BasicDevice`. You compose exactly what you need nothing more.

**3. Clearer Intent**

When a class implements `BasicDevice`, you immediately know what it can do. When it implements a seven-method `SmartDevice` interface but throws exceptions on four of them, nobody knows what it actually supports. ISP makes capabilities explicit and honest.

**4. Simpler Testing**

Testing a class that uses a focused `Recordable` interface means mocking only recording methods. No stubbing out brightness controls, streaming URLs, or motion detection flags that have nothing to do with the test.

**5. Prevents LSP Violations**

Fat interfaces are a direct pipeline to LSP violations. When classes are forced to implement methods they don't support, `UnsupportedOperationException` becomes inevitable. ISP cuts the problem off at the source before broken implementations ever get written.

---

## 5. Applying ISP

Time to apply ISP and break down our bloated `SmartDevice` interface into focused, logical pieces.

**Step 1: Define Smaller, Cohesive Interfaces**

Instead of one fat `SmartDevice` interface, we create multiple focused ones:

**javascript**

```javascript
// Basic device capabilities
interface BasicDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);
}

// Streaming capabilities
interface Streamable {
    void streamContent(String url);
}

// Security capabilities
interface SecurityDevice {
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


# Basic device capabilities
class BasicDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass


# Streaming capabilities
class Streamable(ABC):
    @abstractmethod
    def stream_content(self, url):
        pass


# Security capabilities
class SecurityDevice(ABC):
    @abstractmethod
    def record_footage(self, filename):
        pass

    @abstractmethod
    def enable_motion_detection(self, enabled):
        pass

    @abstractmethod
    def send_security_alert(self, message):
        pass


class Fan(BasicDevice):
    # A class can now implement only the interface(s) it actually needs.
    def turn_on(self):
        print("Fan turned on.")

    def turn_off(self):
        print("Fan turned off.")

    def adjust_brightness(self, level):
        print(f"Speed set to: {level}")


if __name__ == "__main__":
    fan = Fan()
    fan.turn_on()
    fan.adjust_brightness(3)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // A class can now implement only the interface(s) it actually needs.
        BasicDevice fan = new BasicDevice() {
            public void turnOn() { System.out.println("Fan turned on."); }
            public void turnOff() { System.out.println("Fan turned off."); }
            public void adjustBrightness(int level) { System.out.println("Speed set to: " + level); }
        };

        fan.turnOn();
        fan.adjustBrightness(3);
    }
}

// Basic device capabilities
interface BasicDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);
}

// Streaming capabilities
interface Streamable {
    void streamContent(String url);
}

// Security capabilities
interface SecurityDevice {
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

// Basic device capabilities
class BasicDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;
    virtual ~BasicDevice() = default;
};

// Streaming capabilities
class Streamable {
public:
    virtual void stream_content(const std::string& url) = 0;
    virtual ~Streamable() = default;
};

// Security capabilities
class SecurityDevice {
public:
    virtual void record_footage(const std::string& filename) = 0;
    virtual void enable_motion_detection(bool enabled) = 0;
    virtual void send_security_alert(const std::string& message) = 0;
    virtual ~SecurityDevice() = default;
};

class Fan : public BasicDevice {
public:
    void turn_on() override { std::cout << "Fan turned on." << std::endl; }
    void turn_off() override { std::cout << "Fan turned off." << std::endl; }
    void adjust_brightness(int level) override {
        std::cout << "Speed set to: " << level << std::endl;
    }
};

int main() {
    Fan fan;
    fan.turn_on();
    fan.adjust_brightness(3);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        IBasicDevice fan = new Fan();

        fan.TurnOn();
        fan.AdjustBrightness(3);
    }
}

interface IBasicDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);
}

interface IStreamable
{
    void StreamContent(string url);
}

interface ISecurityDevice
{
    void RecordFootage(string filename);
    void EnableMotionDetection(bool enabled);
    void SendSecurityAlert(string message);
}

class Fan : IBasicDevice
{
    public void TurnOn() { Console.WriteLine("Fan turned on."); }
    public void TurnOff() { Console.WriteLine("Fan turned off."); }
    public void AdjustBrightness(int level) { Console.WriteLine("Speed set to: " + level); }
}
```

**go**

```go
package main

import "fmt"

type BasicDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)
}

type Streamable interface {
	StreamContent(url string)
}

type SecurityDevice interface {
	RecordFootage(filename string)
	EnableMotionDetection(enabled bool)
	SendSecurityAlert(message string)
}

type Fan struct{}

func (f *Fan) TurnOn()  { fmt.Println("Fan turned on.") }
func (f *Fan) TurnOff() { fmt.Println("Fan turned off.") }
func (f *Fan) AdjustBrightness(level int) {
	fmt.Printf("Speed set to: %d\n", level)
}

func main() {
	var fan BasicDevice = &Fan{}

	fan.TurnOn()
	fan.AdjustBrightness(3)
}
```

**Step 2: Classes Implement Only the Interfaces They Need**

Now each device class implements only what it actually supports. No empty methods. No exceptions. No wasted code.

**SmartLight (Basic only)**

**javascript**

```javascript
class SmartLight implements BasicDevice {
    @Override
    public void turnOn() {
        System.out.println("SmartLight: Light turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SmartLight: Light turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SmartLight: Brightness set to " + level);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class BasicDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass


class SmartLight(BasicDevice):
    def turn_on(self):
        print("SmartLight: Light turned on.")

    def turn_off(self):
        print("SmartLight: Light turned off.")

    def adjust_brightness(self, level):
        print(f"SmartLight: Brightness set to {level}")


if __name__ == "__main__":
    light = SmartLight()
    light.turn_on()
    light.adjust_brightness(80)
    light.turn_off()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SmartLight light = new SmartLight();
        light.turnOn();
        light.adjustBrightness(80);
        light.turnOff();
    }
}

interface BasicDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);
}

class SmartLight implements BasicDevice {
    @Override
    public void turnOn() {
        System.out.println("SmartLight: Light turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SmartLight: Light turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SmartLight: Brightness set to " + level);
    }
}
```

**cpp**

```cpp
#include <iostream>

class BasicDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;
    virtual ~BasicDevice() = default;
};

class SmartLight : public BasicDevice {
public:
    void turn_on() override {
        std::cout << "SmartLight: Light turned on." << std::endl;
    }

    void turn_off() override {
        std::cout << "SmartLight: Light turned off." << std::endl;
    }

    void adjust_brightness(int level) override {
        std::cout << "SmartLight: Brightness set to " << level << std::endl;
    }
};

int main() {
    SmartLight light;
    light.turn_on();
    light.adjust_brightness(80);
    light.turn_off();
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        SmartLight light = new SmartLight();
        light.TurnOn();
        light.AdjustBrightness(80);
        light.TurnOff();
    }
}

interface IBasicDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);
}

class SmartLight : IBasicDevice
{
    public void TurnOn()
    {
        Console.WriteLine("SmartLight: Light turned on.");
    }

    public void TurnOff()
    {
        Console.WriteLine("SmartLight: Light turned off.");
    }

    public void AdjustBrightness(int level)
    {
        Console.WriteLine("SmartLight: Brightness set to " + level);
    }
}
```

**go**

```go
package main

import "fmt"

type BasicDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)
}

type SmartLight struct{}

func (l *SmartLight) TurnOn() {
	fmt.Println("SmartLight: Light turned on.")
}

func (l *SmartLight) TurnOff() {
	fmt.Println("SmartLight: Light turned off.")
}

func (l *SmartLight) AdjustBrightness(level int) {
	fmt.Printf("SmartLight: Brightness set to %d\n", level)
}

var _ BasicDevice = (*SmartLight)(nil)

func main() {
	light := &SmartLight{}
	light.TurnOn()
	light.AdjustBrightness(80)
	light.TurnOff()
}
```

**SmartTV (Basic + Streaming)**

**javascript**

```javascript
class SmartTV implements BasicDevice, Streamable {
    @Override
    public void turnOn() {
        System.out.println("SmartTV: TV turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SmartTV: TV turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SmartTV: Brightness set to " + level);
    }

    @Override
    public void streamContent(String url) {
        System.out.println("SmartTV: Streaming content from " + url);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class BasicDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass


class Streamable(ABC):
    @abstractmethod
    def stream_content(self, url):
        pass


class SmartTV(BasicDevice, Streamable):
    def turn_on(self):
        print("SmartTV: TV turned on.")

    def turn_off(self):
        print("SmartTV: TV turned off.")

    def adjust_brightness(self, level):
        print(f"SmartTV: Brightness set to {level}")

    def stream_content(self, url):
        print(f"SmartTV: Streaming content from {url}")


if __name__ == "__main__":
    tv = SmartTV()
    tv.turn_on()
    tv.adjust_brightness(60)
    tv.stream_content("https://streaming.example.com/movie")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SmartTV tv = new SmartTV();
        tv.turnOn();
        tv.adjustBrightness(60);
        tv.streamContent("https://streaming.example.com/movie");
    }
}

interface BasicDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);
}

interface Streamable {
    void streamContent(String url);
}

class SmartTV implements BasicDevice, Streamable {
    @Override
    public void turnOn() {
        System.out.println("SmartTV: TV turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SmartTV: TV turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SmartTV: Brightness set to " + level);
    }

    @Override
    public void streamContent(String url) {
        System.out.println("SmartTV: Streaming content from " + url);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class BasicDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;
    virtual ~BasicDevice() = default;
};

class Streamable {
public:
    virtual void stream_content(const std::string& url) = 0;
    virtual ~Streamable() = default;
};

class SmartTV : public BasicDevice, public Streamable {
public:
    void turn_on() override {
        std::cout << "SmartTV: TV turned on." << std::endl;
    }

    void turn_off() override {
        std::cout << "SmartTV: TV turned off." << std::endl;
    }

    void adjust_brightness(int level) override {
        std::cout << "SmartTV: Brightness set to " << level << std::endl;
    }

    void stream_content(const std::string& url) override {
        std::cout << "SmartTV: Streaming content from " << url << std::endl;
    }
};

int main() {
    SmartTV tv;
    tv.turn_on();
    tv.adjust_brightness(60);
    tv.stream_content("https://streaming.example.com/movie");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        SmartTV tv = new SmartTV();
        tv.TurnOn();
        tv.AdjustBrightness(60);
        tv.StreamContent("https://streaming.example.com/movie");
    }
}

interface IBasicDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);
}

interface IStreamable
{
    void StreamContent(string url);
}

class SmartTV : IBasicDevice, IStreamable
{
    public void TurnOn()
    {
        Console.WriteLine("SmartTV: TV turned on.");
    }

    public void TurnOff()
    {
        Console.WriteLine("SmartTV: TV turned off.");
    }

    public void AdjustBrightness(int level)
    {
        Console.WriteLine("SmartTV: Brightness set to " + level);
    }

    public void StreamContent(string url)
    {
        Console.WriteLine("SmartTV: Streaming content from " + url);
    }
}
```

**go**

```go
package main

import "fmt"

type BasicDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)
}

type Streamable interface {
	StreamContent(url string)
}

type SmartTV struct{}

func (t *SmartTV) TurnOn() {
	fmt.Println("SmartTV: TV turned on.")
}

func (t *SmartTV) TurnOff() {
	fmt.Println("SmartTV: TV turned off.")
}

func (t *SmartTV) AdjustBrightness(level int) {
	fmt.Printf("SmartTV: Brightness set to %d\n", level)
}

func (t *SmartTV) StreamContent(url string) {
	fmt.Println("SmartTV: Streaming content from " + url)
}

var _ BasicDevice = (*SmartTV)(nil)
var _ Streamable = (*SmartTV)(nil)

func main() {
	tv := &SmartTV{}
	tv.TurnOn()
	tv.AdjustBrightness(60)
	tv.StreamContent("https://streaming.example.com/movie")
}
```

What if you need a full security camera that handles everything? It simply implements all relevant interfaces.

**SecurityCamera (Basic + Security)**

**javascript**

```javascript
class SecurityCamera implements BasicDevice, SecurityDevice {
    @Override
    public void turnOn() {
        System.out.println("SecurityCamera: Camera turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SecurityCamera: Camera turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SecurityCamera: Brightness set to " + level);
    }

    @Override
    public void recordFootage(String filename) {
        System.out.println("SecurityCamera: Recording to " + filename);
    }

    @Override
    public void enableMotionDetection(boolean enabled) {
        System.out.println("SecurityCamera: Motion detection set to " + enabled);
    }

    @Override
    public void sendSecurityAlert(String message) {
        System.out.println("SecurityCamera: Alert sent - " + message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class BasicDevice(ABC):
    @abstractmethod
    def turn_on(self):
        pass

    @abstractmethod
    def turn_off(self):
        pass

    @abstractmethod
    def adjust_brightness(self, level):
        pass


class SecurityDevice(ABC):
    @abstractmethod
    def record_footage(self, filename):
        pass

    @abstractmethod
    def enable_motion_detection(self, enabled):
        pass

    @abstractmethod
    def send_security_alert(self, message):
        pass


class SecurityCamera(BasicDevice, SecurityDevice):
    def turn_on(self):
        print("SecurityCamera: Camera turned on.")

    def turn_off(self):
        print("SecurityCamera: Camera turned off.")

    def adjust_brightness(self, level):
        print(f"SecurityCamera: Brightness set to {level}")

    def record_footage(self, filename):
        print(f"SecurityCamera: Recording to {filename}")

    def enable_motion_detection(self, enabled):
        print(f"SecurityCamera: Motion detection set to {str(enabled).lower()}")

    def send_security_alert(self, message):
        print(f"SecurityCamera: Alert sent - {message}")


if __name__ == "__main__":
    camera = SecurityCamera()
    camera.turn_on()
    camera.enable_motion_detection(True)
    camera.record_footage("front_door.mp4")
    camera.send_security_alert("Motion detected at front door")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        SecurityCamera camera = new SecurityCamera();
        camera.turnOn();
        camera.enableMotionDetection(true);
        camera.recordFootage("front_door.mp4");
        camera.sendSecurityAlert("Motion detected at front door");
    }
}

interface BasicDevice {
    void turnOn();
    void turnOff();
    void adjustBrightness(int level);
}

interface SecurityDevice {
    void recordFootage(String filename);
    void enableMotionDetection(boolean enabled);
    void sendSecurityAlert(String message);
}

class SecurityCamera implements BasicDevice, SecurityDevice {
    @Override
    public void turnOn() {
        System.out.println("SecurityCamera: Camera turned on.");
    }

    @Override
    public void turnOff() {
        System.out.println("SecurityCamera: Camera turned off.");
    }

    @Override
    public void adjustBrightness(int level) {
        System.out.println("SecurityCamera: Brightness set to " + level);
    }

    @Override
    public void recordFootage(String filename) {
        System.out.println("SecurityCamera: Recording to " + filename);
    }

    @Override
    public void enableMotionDetection(boolean enabled) {
        System.out.println("SecurityCamera: Motion detection set to " + enabled);
    }

    @Override
    public void sendSecurityAlert(String message) {
        System.out.println("SecurityCamera: Alert sent - " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class BasicDevice {
public:
    virtual void turn_on() = 0;
    virtual void turn_off() = 0;
    virtual void adjust_brightness(int level) = 0;
    virtual ~BasicDevice() = default;
};

class SecurityDevice {
public:
    virtual void record_footage(const std::string& filename) = 0;
    virtual void enable_motion_detection(bool enabled) = 0;
    virtual void send_security_alert(const std::string& message) = 0;
    virtual ~SecurityDevice() = default;
};

class SecurityCamera : public BasicDevice, public SecurityDevice {
public:
    void turn_on() override {
        std::cout << "SecurityCamera: Camera turned on." << std::endl;
    }

    void turn_off() override {
        std::cout << "SecurityCamera: Camera turned off." << std::endl;
    }

    void adjust_brightness(int level) override {
        std::cout << "SecurityCamera: Brightness set to " << level << std::endl;
    }

    void record_footage(const std::string& filename) override {
        std::cout << "SecurityCamera: Recording to " << filename << std::endl;
    }

    void enable_motion_detection(bool enabled) override {
        std::cout << "SecurityCamera: Motion detection set to " << std::boolalpha << enabled << std::endl;
    }

    void send_security_alert(const std::string& message) override {
        std::cout << "SecurityCamera: Alert sent - " << message << std::endl;
    }
};

int main() {
    SecurityCamera camera;
    camera.turn_on();
    camera.enable_motion_detection(true);
    camera.record_footage("front_door.mp4");
    camera.send_security_alert("Motion detected at front door");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        SecurityCamera camera = new SecurityCamera();
        camera.TurnOn();
        camera.EnableMotionDetection(true);
        camera.RecordFootage("front_door.mp4");
        camera.SendSecurityAlert("Motion detected at front door");
    }
}

interface IBasicDevice
{
    void TurnOn();
    void TurnOff();
    void AdjustBrightness(int level);
}

interface ISecurityDevice
{
    void RecordFootage(string filename);
    void EnableMotionDetection(bool enabled);
    void SendSecurityAlert(string message);
}

class SecurityCamera : IBasicDevice, ISecurityDevice
{
    public void TurnOn()
    {
        Console.WriteLine("SecurityCamera: Camera turned on.");
    }

    public void TurnOff()
    {
        Console.WriteLine("SecurityCamera: Camera turned off.");
    }

    public void AdjustBrightness(int level)
    {
        Console.WriteLine("SecurityCamera: Brightness set to " + level);
    }

    public void RecordFootage(string filename)
    {
        Console.WriteLine("SecurityCamera: Recording to " + filename);
    }

    public void EnableMotionDetection(bool enabled)
    {
        Console.WriteLine("SecurityCamera: Motion detection set to " + (enabled ? "true" : "false"));
    }

    public void SendSecurityAlert(string message)
    {
        Console.WriteLine("SecurityCamera: Alert sent - " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type BasicDevice interface {
	TurnOn()
	TurnOff()
	AdjustBrightness(level int)
}

type SecurityDevice interface {
	RecordFootage(filename string)
	EnableMotionDetection(enabled bool)
	SendSecurityAlert(message string)
}

type SecurityCamera struct{}

func (c *SecurityCamera) TurnOn() {
	fmt.Println("SecurityCamera: Camera turned on.")
}

func (c *SecurityCamera) TurnOff() {
	fmt.Println("SecurityCamera: Camera turned off.")
}

func (c *SecurityCamera) AdjustBrightness(level int) {
	fmt.Printf("SecurityCamera: Brightness set to %d\n", level)
}

func (c *SecurityCamera) RecordFootage(filename string) {
	fmt.Println("SecurityCamera: Recording to " + filename)
}

func (c *SecurityCamera) EnableMotionDetection(enabled bool) {
	fmt.Printf("SecurityCamera: Motion detection set to %t\n", enabled)
}

func (c *SecurityCamera) SendSecurityAlert(message string) {
	fmt.Println("SecurityCamera: Alert sent - " + message)
}

var _ BasicDevice = (*SecurityCamera)(nil)
var _ SecurityDevice = (*SecurityCamera)(nil)

func main() {
	camera := &SecurityCamera{}
	camera.TurnOn()
	camera.EnableMotionDetection(true)
	camera.RecordFootage("front_door.mp4")
	camera.SendSecurityAlert("Motion detected at front door")
}
```

Each class implements only what it needs. `SmartLight` handles basic control. `SmartTV` adds streaming. `SecurityCamera` opts into security capabilities. No empty methods. No exceptions. No broken contracts.

---

## 6. Common Pitfalls While Applying ISP

Even with good intentions, these are the traps developers fall into most often.

**1. Over-Segregating Interfaces**

Creating a separate interface for every single method  `Turnable`, `Dimmable`, `Alertable`, `Recordable`  is just as bad as one fat interface. Now instead of one bloated file, you have twenty tiny ones that are equally hard to manage.

Group methods that **naturally belong together**. `turnOn()`, `turnOff()`, and `adjustBrightness()` all control the same thing  keep them in one `BasicDevice` interface.

**2. Designing for the Implementer, Not the Client**

ISP is not about making life easier for the class implementing the interface. It is about making life easier for the **client using it**.

Ask the right question: *"What is the minimum this caller actually needs?"* If a security monitoring service only needs `recordFootage()` and `sendAlert()`, it should never be forced to depend on brightness controls it will never touch.

**3. Low Cohesion Inside Interfaces**

Splitting a fat interface into smaller ones means nothing if those smaller interfaces still mix unrelated methods together.

Every method inside an interface should serve the **same logical role**. Think of an interface as a job description. If the methods don't all belong to the same job, the interface lacks cohesion and you haven't really solved the problem, just reorganized it.

## 7. Common Questions About ISP

**"How small should my interfaces be?"**

No strict rule but a simple test: if different clients need different methods from the same interface, split it. Every method in an interface should be used by every class that implements it.

**"Won't lots of small interfaces add complexity?"**

It adds more files, not more complexity. One focused interface is far easier to understand than one giant interface with fifteen methods. Structure on purpose beats confusion by accident.

**"Should I refactor old code too?"**

Yes when you spot the warning signs. Empty method bodies, frequent `UnsupportedOperationException`, or one interface change breaking unrelated classes. Start with the interfaces causing the most pain.

**"Can a class implement multiple small interfaces?"**

Absolutely that's the whole point. A `SecurityCamera` implementing `BasicDevice` and `SecurityDevice` is cleaner and more honest than one class forced into a seven-method interface it can only half support.

**"How does ISP relate to LSP?"**

They work together. ISP keeps interfaces lean and honest. LSP keeps implementations trustworthy. Fat interfaces force incomplete implementations which directly causes LSP violations. Fix ISP, and LSP becomes much easier to follow.
