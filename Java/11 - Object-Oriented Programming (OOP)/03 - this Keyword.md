# this Keyword

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/this-keyword

Inside almost every method or constructor, Java code needs a way to talk about the specific object it is currently running on. The keyword **this** is exactly that: a reference to the current object, available automatically inside any instance method or constructor, with no need to declare it anywhere.

This topic covers what this actually refers to, its single most common use of resolving a field name that a parameter has shadowed, its role in the constructor chaining already introduced in the Constructors topic, passing the current object to another method, and where this is not allowed to appear at all.

---

## 1. this Refers to the Current Object

Whenever an instance method or constructor runs, Java automatically makes **this** available inside its body, bound to whichever object the call was made on. Calling c.increment() means that, inside increment's body, this refers specifically to c, not to any other Counter object that might exist elsewhere in the program.

this is never declared as a parameter and never assigned a value by the programmer. It is supplied automatically, and it changes to refer to whatever object the current method call happens to be running on.

```java
class Counter {
    int count;

    void increment() {
        this.count = this.count + 1;
    }

    Counter getSelf() {
        return this;
    }
}

public class ThisBasicDemo {
    public static void main(String[] args) {
        Counter c = new Counter();
        c.increment();
        System.out.println(c == c.getSelf()); // true, this is the same object as c
    }
}
```

![Calling c.increment() means that inside the method body, this refers specifically to the object c](images/this-keyword/1784273739745-348275671.png)

*this always refers to whichever object the current call is running on.*

---

## 2. Resolving Field and Parameter Name Shadowing

The single most common reason to write this explicitly is **name shadowing**. When a constructor or method parameter has the same name as a field, the plain name inside that method's body refers to the parameter, not the field, because the parameter is the closer, more local declaration. The field still exists, but it is temporarily hidden, or shadowed, by the parameter of the same name.

Writing this.width reaches past the parameter and refers unambiguously to the field on the current object, while the plain word width continues to refer to the parameter. This is exactly why parameterized constructors are so often written with this.width = width, the two sides of that assignment refer to two genuinely different things.

| Context | Plain Name width | this.width |
|---|---|---|
| Constructor with a width parameter | Refers to the parameter | Refers to the field on the current object |
| Method with no width parameter | Refers to the field directly | Also refers to the field, this. is optional here |

```java
class Rectangle {
    int width;
    int height;

    Rectangle(int width, int height) {
        this.width = width;   // this.width is the field, width is the parameter
        this.height = height;
    }
}
```

![The parameter named width shadows the field named width, so this.width is needed to reach the field](images/this-keyword/1784273742039-371817330.png)

*A plain name reaches the nearest matching declaration, this. reaches past it to the field.*

> **Forgetting this. silently breaks the assignment**
>
> Writing width = width instead of this.width = width inside a constructor assigns the parameter to itself and changes nothing. The field is left at its default value, 0 for an int, and the compiler gives no warning at all, since width = width is a perfectly legal statement on its own.

---

## 3. this(...) and this.field Are Two Different Uses

The Constructors topic already introduced this(...), a call to another constructor in the same class, used as the very first statement in a constructor to chain shared setup logic into one place. this(...) and this.field are both built from the same keyword, but Java tells them apart by a simple rule: parentheses immediately after this mean a constructor call, anything else means a reference to a field or method on the current object.

A single class often uses both forms together, one constructor chaining to another with this(...), and that target constructor using this.field to resolve its own shadowed parameters.

| Form | What It Does | Where It Can Appear |
|---|---|---|
| this(...) | Calls another constructor in the same class | Only as the first statement in a constructor |
| this.field or this.method(...) | Refers to a field or method on the current object | Anywhere inside an instance method or constructor |

```java
class Point {
    int x;
    int y;

    Point() {
        this(0, 0); // this(...): calls the other constructor
    }

    Point(int x, int y) {
        this.x = x; // this.x: refers to the field, x is the parameter
        this.y = y;
    }
}
```

![this(...) with parentheses calls another constructor, this.field without parentheses refers to a field on the current object](images/this-keyword/1784273745956-105082883.png)

*The same keyword, two distinct meanings, told apart by whether parentheses follow.*

---

## 4. Passing the Current Object to Another Method

Because this is simply a reference to the current object, it can be passed as an ordinary argument to any other method, exactly like passing any other variable. This comes up whenever an object needs to hand a reference to itself over to some other piece of code, registering itself with a central registry, adding itself to a collection, or notifying a listener that it exists.

Below, a Person passes this to registry.register(...) from inside its own constructor, letting the Registry keep a reference to this exact Person object for later use.

```java
class Registry {
    void register(Person p) {
        System.out.println("Registered: " + p.name);
    }
}

class Person {
    String name;

    Person(String name, Registry registry) {
        this.name = name;
        registry.register(this); // passes a reference to this Person object
    }
}

public class RegisterDemo {
    public static void main(String[] args) {
        Registry registry = new Registry();
        Person alice = new Person("Alice", registry);
    }
}
```

![Inside the Person constructor, registry.register(this) passes a reference to the Person object currently being constructed](images/this-keyword/1784273748842-841102668.png)

*this can travel out to another object exactly like any other reference.*

> **Passing this out of an unfinished constructor is risky**
>
> A constructor may still have fields left to set when this escapes to another method. If that method reads those fields immediately rather than merely storing the reference for later, it can observe the object in a half-initialized state. Passing this out is safe when the receiving code only stores the reference, riskier when it acts on the object right away.

---

## 5. Returning this for Fluent Method Chaining

A method can also return this, handing the current object back to the caller as the method's result. Since the result of such a call is the very same object, another method can be called directly on that result, and the calls can be strung together in a single expression. This style is often called a **fluent** or **chained** API.

Below, addTopping returns this after modifying the Pizza object, so three calls can be chained one after another in a single statement, each one operating on the same underlying order.

```java
class Pizza {
    StringBuilder toppings = new StringBuilder();

    Pizza addTopping(String topping) {
        toppings.append(topping).append(", ");
        return this;
    }
}

public class FluentDemo {
    public static void main(String[] args) {
        Pizza order = new Pizza();
        order.addTopping("cheese").addTopping("mushroom").addTopping("olive");
        System.out.println(order.toppings);
    }
}
```

![Each call to addTopping returns this, letting the next call be chained directly onto the result](images/this-keyword/1784273751499-227165576.png)

*Returning this is what makes method chaining possible.*

> **This pattern powers StringBuilder itself**
>
> StringBuilder's own append method returns this, which is exactly why calls like builder.append("a").append("b").append("c") can be chained together in one line. Recognizing this pattern here makes that familiar chaining style far less mysterious.

---

## 6. Where this Cannot Be Used

this only makes sense where there is a current object to refer to, so it is only available inside instance methods, constructors, and instance initializer blocks. A **static** method belongs to the class itself rather than to any one object, so there is no current instance for this to point to, and using this inside a static method fails to compile.

This restriction is explored fully in the next topic, static Keyword, but it is worth knowing now as the boundary of what this can even mean: no object, no this.

```java
class MathHelper {
    static int square(int n) {
        return n * n;
        // this.someField would not compile here.
        // A static method has no current object for this to refer to.
    }
}
```

![An instance method has a current object and this is available, a static method has no current object and this cannot be used](images/this-keyword/1784273753816-417361680.png)

*this requires an object to refer to, and a static method has none.*

---

## 7. Key Takeaways

- **this** is an automatically available reference to the current object, bound to whichever object the current method or constructor call is running on.
- The most common use of this is resolving **name shadowing**: when a parameter shares a field's name, the plain name refers to the parameter and this.field is needed to reach the field.
- this(...), with parentheses, calls another constructor in the same class and must be the first statement in the constructor, this.field, without parentheses, refers to a field or method on the current object.
- Because this is just a reference, it can be passed to another method exactly like any other argument, letting an object hand a reference to itself to other code.
- A method can return this so calls can be chained fluently, one right after another, a pattern used throughout the JDK, including StringBuilder's own append method.
- this only exists where there is a current object, so it cannot be used inside a static method, a restriction covered fully in the static Keyword topic.
