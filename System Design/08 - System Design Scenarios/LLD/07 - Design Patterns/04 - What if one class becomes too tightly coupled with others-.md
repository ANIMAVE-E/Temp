# What if one class becomes too tightly coupled with others?

*LLD › Design Patterns*

Difficulty: **Medium** · Read: 8 min · Tags: coupling, dependency-injection, ioc

> Dependency Injection, IoC containers, interface-based design, and Facade to reduce coupling.

Source: https://algorithmxlr8.io/system-design-scenario/lld-tight-coupling

If one class becomes too tightly coupled with other classes, then the system slowly becomes difficult to manage.

For example, suppose there is an `OrderService` class in an e-commerce application. In the beginning, it only creates orders, which is fine. But later, developers keep adding more work into the same class. Now it handles payment, sends emails, updates inventory, generates invoices, tracks delivery, and even writes logs.

At this point, the class becomes tightly connected with many other classes.

The real problem starts when we try to change something. Imagine the company changes the payment provider from Razorpay to Stripe. Ideally, only payment-related code should change. But because everything is connected inside the same class, changing payment logic may accidentally affect invoice generation or order confirmation emails.

Now developers become scared to modify the code because one small change can break multiple features.

Testing also becomes difficult. To test only order creation, we may need payment service, email service, database, and inventory service running together. That wastes time and makes debugging harder.

In real projects, tightly coupled code usually happens when responsibilities are not separated properly.

So I try to keep classes loosely coupled. I make each class responsible for only one task and connect them using interfaces or dependency injection. This makes the code easier to understand, easier to test, and much safer to scale in the future.
