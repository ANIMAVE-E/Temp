# Aggregation

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/aggregation

In the previous chapter, we looked at Association where objects simply know about each other and interact freely. Each object lived its own independent life.

But sometimes the relationship goes a little deeper. Sometimes one object acts as a **container** and another acts as its **content**. One is the whole, the other is a part of it.

Think of a library and its books, a company and its employees, or a shopping cart and its items.

This is exactly what **Aggregation** models. It takes the concept of association one step further by defining a clear **"whole-part"** relationship between two objects while still allowing each part to exist on its own.

---

## 1. What is Aggregation?

Aggregation is a "has-a" relationship where one class contains other objects but those objects don't depend on the container to exist.

The container brings the parts together, but each part has its own independent life outside of it.

##### Key Characteristics:

- **No ownership** the container holds references to its parts but doesn't own them. Parts exist on their own.
- **Parts survive alone** remove the container and the parts are still alive. Delete a playlist and the songs still exist.
- **No lifecycle control** the container didn't create the parts and can't destroy them either.
- **Parts can be shared** the same object can belong to multiple containers at the same time.
- **Independent existence** both sides are created and destroyed completely separately from each other.

> Objects grouped together for a purpose but free to exist on their own. That is aggregation.

#### Real-World Analogy

Think of a sports team and its players:

- A team has many players.
- Players are not owned by the team they are simply part of it.
- If the team is disbanded, the players still exist and can join other teams.
- A player can even be part of multiple teams at the same time a national team and a club team for example.

This is aggregation in action. The team and its players are connected, but neither controls the other's existence. The team can come and go, and so can the players completely independently of each other.

---

## 2. UML Representation

In UML class diagrams, aggregation is represented by a hollow diamond (◊) on the "whole" side of the relationship. The diamond connects to the class that contains or references the other objects.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245769645-939f2dea.png

- `Library` holds references to multiple `Book` objects. The `1` to `*` multiplicity means one library can group many books.
- `Book` is an independent entity with its own data (title, author, isbn). It doesn't know which library is referencing it.
- The hollow diamond (`o--`) on the `Library` side is the UML notation for aggregation. It signals that `Library` is the "whole" and `Book` is the "part" but the books are not owned by the library.

## 3. Code Example

Let's model a real-world aggregation: the relationship between a `Library` and its `Book` objects. A library has books, but the books are independent entities. If the library shuts down, the books still exist and can be moved anywhere `else`.

---

#### Step 1: Build the Book Class

Books are created completely independently. They don't know anything about which library holds them.

**javascript**

```javascript
class Book {
    private String title;
    private String author;

    public Book(String title, String author) {
        this.title = title;
        this.author = author;
    }

    public String getTitle() { return title; }
    public String getAuthor() { return author; }
}
```

**python**

```python
class Book:
    def __init__(self, title, author):
        self.title = title
        self.author = author


if __name__ == "__main__":
    book = Book("Clean Code", "Robert Martin")
    print(f"{book.title} by {book.author}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Book book = new Book("Clean Code", "Robert Martin");
        System.out.println(book.getTitle() + " by " + book.getAuthor());
    }
}

class Book {
    private String title;
    private String author;

    public Book(String title, String author) {
        this.title = title;
        this.author = author;
    }

    public String getTitle() { return title; }
    public String getAuthor() { return author; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Book {
private:
    std::string title;
    std::string author;

public:
    Book(const std::string& title, const std::string& author)
        : title(title), author(author) {}

    std::string getTitle() const { return title; }
    std::string getAuthor() const { return author; }
};

int main() {
    Book book("Clean Code", "Robert Martin");
    std::cout << book.getTitle() << " by " << book.getAuthor() << std::endl;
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
        Book book = new Book("Clean Code", "Robert Martin");
        Console.WriteLine(book.GetTitle() + " by " + book.GetAuthor());
    }
}

class Book
{
    private string title;
    private string author;

    public Book(string title, string author)
    {
        this.title = title;
        this.author = author;
    }

    public string GetTitle() { return title; }
    public string GetAuthor() { return author; }
}
```

**go**

```go
package main

import "fmt"

type Book struct {
	title  string
	author string
}

func NewBook(title, author string) *Book {
	return &Book{title: title, author: author}
}

func (b *Book) GetTitle() string  { return b.title }
func (b *Book) GetAuthor() string { return b.author }

func main() {
	book := NewBook("Clean Code", "Robert Martin")
	fmt.Println(book.GetTitle() + " by " + book.GetAuthor())
}
```

#### Step 2: Build the Library Class

The library receives books from outside it never creates them itself. It simply holds references to them.

**javascript**

```javascript
class Library {
    private String name;
    private List<Book> books;

    public Library(String name, List<Book> books) {
        this.name = name;
        this.books = books;
    }

    public void showBooks() {
        System.out.println("Books available in " + name + " Library:");
        for (Book book : books) {
            System.out.println("- " + book.getTitle() + " by " + book.getAuthor());
        }
    }
}
```

**python**

```python
class Book:
    def __init__(self, title, author):
        self.title = title
        self.author = author


class Library:
    def __init__(self, name, books):
        self.name = name
        self.books = books

    def show_books(self):
        print(f"Books available in {self.name}:")
        for book in self.books:
            print(f"- {book.title} by {book.author}")


if __name__ == "__main__":
    b1 = Book("Clean Code", "Robert Martin")
    b2 = Book("The Pragmatic Programmer", "Andrew Hunt")
    book_list = [b1, b2]

    city_library = Library("City Library", book_list)
    city_library.show_books()
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Book b1 = new Book("Clean Code", "Robert Martin");
        Book b2 = new Book("The Pragmatic Programmer", "Andrew Hunt");
        List<Book> bookList = List.of(b1, b2);

        Library cityLibrary = new Library("City Library", bookList);
        cityLibrary.showBooks();
    }
}

class Book {
    private String title;
    private String author;

    public Book(String title, String author) {
        this.title = title;
        this.author = author;
    }

    public String getTitle() { return title; }
    public String getAuthor() { return author; }
}

class Library {
    private String name;
    private List<Book> books;

    public Library(String name, List<Book> books) {
        this.name = name;
        this.books = books;
    }

    public void showBooks() {
        System.out.println("Books available in " + name + ":");
        for (Book book : books) {
            System.out.println("- " + book.getTitle() + " by " + book.getAuthor());
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Book {
private:
    std::string title;
    std::string author;

public:
    Book(const std::string& title, const std::string& author)
        : title(title), author(author) {}

    std::string getTitle() const { return title; }
    std::string getAuthor() const { return author; }
};

class Library {
private:
    std::string name;
    std::vector<Book> books;

public:
    Library(const std::string& name, const std::vector<Book>& books)
        : name(name), books(books) {}

    void showBooks() const {
        std::cout << "Books available in " << name << ":" << std::endl;
        for (const auto& book : books) {
            std::cout << "- " << book.getTitle() << " by " << book.getAuthor() << std::endl;
        }
    }
};

int main() {
    Book b1("Clean Code", "Robert Martin");
    Book b2("The Pragmatic Programmer", "Andrew Hunt");
    std::vector<Book> bookList = {b1, b2};

    Library cityLibrary("City Library", bookList);
    cityLibrary.showBooks();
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
        Book b1 = new Book("Clean Code", "Robert Martin");
        Book b2 = new Book("The Pragmatic Programmer", "Andrew Hunt");
        List<Book> bookList = new List<Book> { b1, b2 };

        Library cityLibrary = new Library("City Library", bookList);
        cityLibrary.ShowBooks();
    }
}

class Book
{
    private string title;
    private string author;

    public Book(string title, string author)
    {
        this.title = title;
        this.author = author;
    }

    public string GetTitle() { return title; }
    public string GetAuthor() { return author; }
}

class Library
{
    private string name;
    private List<Book> books;

    public Library(string name, List<Book> books)
    {
        this.name = name;
        this.books = books;
    }

    public void ShowBooks()
    {
        Console.WriteLine("Books available in " + name + ":");
        foreach (Book book in books)
        {
            Console.WriteLine("- " + book.GetTitle() + " by " + book.GetAuthor());
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Book struct {
	title  string
	author string
}

func NewBook(title, author string) *Book {
	return &Book{title: title, author: author}
}

func (b *Book) GetTitle() string  { return b.title }
func (b *Book) GetAuthor() string { return b.author }

type Library struct {
	name  string
	books []*Book
}

func NewLibrary(name string, books []*Book) *Library {
	return &Library{name: name, books: books}
}

func (l *Library) ShowBooks() {
	fmt.Println("Books available in " + l.name + ":")
	for _, book := range l.books {
		fmt.Println("- " + book.GetTitle() + " by " + book.GetAuthor())
	}
}

func main() {
	b1 := NewBook("Clean Code", "Robert Martin")
	b2 := NewBook("The Pragmatic Programmer", "Andrew Hunt")
	bookList := []*Book{b1, b2}

	cityLibrary := NewLibrary("City Library", bookList)
	cityLibrary.ShowBooks()
}
```

#### Step 3: Run in Main

Books are created first on their own, then passed into the library. Notice the library never calls `new Book()` anywhere inside it.

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {

        Book b1 = new Book("Clean Code", "Robert Martin");
        Book b2 = new Book("The Pragmatic Programmer", "Andrew Hunt");

        List<Book> bookList = List.of(b1, b2);

        Library cityLibrary = new Library("City Library", bookList);
        cityLibrary.showBooks();

        // cityLibrary can be removed
        // but b1 and b2 still exist and can be used elsewhere
    }
}
```

**python**

```python
class Book:
    def __init__(self, title, author):
        self.title = title
        self.author = author


class Library:
    def __init__(self, name, books):
        self.name = name
        self.books = books

    def show_books(self):
        print(f"Books available in {self.name}:")
        for book in self.books:
            print(f"- {book.title} by {book.author}")


if __name__ == "__main__":
    b1 = Book("Clean Code", "Robert Martin")
    b2 = Book("The Pragmatic Programmer", "Andrew Hunt")
    book_list = [b1, b2]

    city_library = Library("City Library", book_list)
    city_library.show_books()
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Book b1 = new Book("Clean Code", "Robert Martin");
        Book b2 = new Book("The Pragmatic Programmer", "Andrew Hunt");
        List<Book> bookList = List.of(b1, b2);

        Library cityLibrary = new Library("City Library", bookList);
        cityLibrary.showBooks();
    }
}

class Book {
    private String title;
    private String author;

    public Book(String title, String author) {
        this.title = title;
        this.author = author;
    }

    public String getTitle() { return title; }
    public String getAuthor() { return author; }
}

class Library {
    private String name;
    private List<Book> books;

    public Library(String name, List<Book> books) {
        this.name = name;
        this.books = books;
    }

    public void showBooks() {
        System.out.println("Books available in " + name + ":");
        for (Book book : books) {
            System.out.println("- " + book.getTitle() + " by " + book.getAuthor());
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Book {
private:
    std::string title;
    std::string author;

public:
    Book(const std::string& title, const std::string& author)
        : title(title), author(author) {}

    std::string getTitle() const { return title; }
    std::string getAuthor() const { return author; }
};

class Library {
private:
    std::string name;
    std::vector<Book> books;

public:
    Library(const std::string& name, const std::vector<Book>& books)
        : name(name), books(books) {}

    void showBooks() const {
        std::cout << "Books available in " << name << ":" << std::endl;
        for (const auto& book : books) {
            std::cout << "- " << book.getTitle() << " by " << book.getAuthor() << std::endl;
        }
    }
};

int main() {
    Book b1("Clean Code", "Robert Martin");
    Book b2("The Pragmatic Programmer", "Andrew Hunt");
    std::vector<Book> bookList = {b1, b2};

    Library cityLibrary("City Library", bookList);
    cityLibrary.showBooks();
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
        Book b1 = new Book("Clean Code", "Robert Martin");
        Book b2 = new Book("The Pragmatic Programmer", "Andrew Hunt");
        List<Book> bookList = new List<Book> { b1, b2 };

        Library cityLibrary = new Library("City Library", bookList);
        cityLibrary.ShowBooks();
    }
}

class Book
{
    private string title;
    private string author;

    public Book(string title, string author)
    {
        this.title = title;
        this.author = author;
    }

    public string GetTitle() { return title; }
    public string GetAuthor() { return author; }
}

class Library
{
    private string name;
    private List<Book> books;

    public Library(string name, List<Book> books)
    {
        this.name = name;
        this.books = books;
    }

    public void ShowBooks()
    {
        Console.WriteLine("Books available in " + name + ":");
        foreach (Book book in books)
        {
            Console.WriteLine("- " + book.GetTitle() + " by " + book.GetAuthor());
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Book struct {
	title  string
	author string
}

func NewBook(title, author string) *Book {
	return &Book{title: title, author: author}
}

func (b *Book) GetTitle() string  { return b.title }
func (b *Book) GetAuthor() string { return b.author }

type Library struct {
	name  string
	books []*Book
}

func NewLibrary(name string, books []*Book) *Library {
	return &Library{name: name, books: books}
}

func (l *Library) ShowBooks() {
	fmt.Println("Books available in " + l.name + ":")
	for _, book := range l.books {
		fmt.Println("- " + book.GetTitle() + " by " + book.GetAuthor())
	}
}

func main() {
	b1 := NewBook("Clean Code", "Robert Martin")
	b2 := NewBook("The Pragmatic Programmer", "Andrew Hunt")
	bookList := []*Book{b1, b2}

	cityLibrary := NewLibrary("City Library", bookList)
	cityLibrary.ShowBooks()
}
```

#### Step 5: Understanding the Output

`cityLibrary.showBooks()` is called which prints the library name first`City Library`. Then it loops through the book list and prints each title and author one by one.

**javascript**

```javascript
Books available in City Library:
- Clean Code by Robert Martin
- The Pragmatic Programmer by Andrew Hunt
```

`b1` prints `Clean Code by Robert Martin` and `b2` prints `The Pragmatic Programmer by Andrew Hunt`.

The most important thing to notice here is that the library never created these books they were built outside and simply handed in. If you delete `cityLibrary` right now, `b1` and `b2` are still sitting in memory completely unaffected and ready to be passed into any other library. That is aggregation in action.

---

## 4. Why Aggregation Matters in OOP

**Reusability** The same `Book` can exist in multiple libraries at the same time. Write it once, use it anywhere.

**Flexibility** Change how `Library` works without touching `Book` at all. Loose connection means less risk.

**Mirrors Real Life** Libraries have books. Teams have players. Aggregation makes your code feel natural and intuitive.

---

> **Bad → Good → Great**

1. **Bad** `Library` creates and destroys its own books internally. Tight coupling. Hard to change. Hard to test.
2. **Good** `Library` receives books that were created outside and simply holds references to them. Clean and independent.
3. **Great** The book list is injected through the constructor. Swap any books in and out freely. Easy to test, easy to maintain. This is the best approach.

---

## 5. Example: School Management System

Let's build a system that demonstrates aggregation across multiple classes. A school manages teachers, subjects, classrooms, and students. The relationships show how parts can be shared across multiple wholes and how deleting a whole leaves its parts completely intact.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245769879-c82af0f0.png

Here's how the classes connect:

- `Teacher` is an independent entity that teaches subjects.
- `Subject` belongs to a `Teacher` but exists independently of any classroom.
- `Classroom` aggregates multiple `Subject` objects. The same subject can appear in different classrooms.
- `Student` aggregates multiple `Classroom` objects. Removing a student doesn't destroy the classrooms.
- `School` holds the master collection of all subjects, independent of any classroom or student.

#### Step 1: Build the Teacher Class

Simple and independent. A teacher exists on their own.

**javascript**

```javascript
class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}
```

**python**

```python
class Teacher:
    def __init__(self, name):
        self.name = name


if __name__ == "__main__":
    teacher = Teacher("Mr. John")
    print(teacher.name)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Teacher teacher = new Teacher("Mr. John");
        System.out.println(teacher.getName());
    }
}

class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Teacher {
private:
    std::string name;

public:
    Teacher(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

int main() {
    Teacher teacher("Mr. John");
    std::cout << teacher.getName() << std::endl;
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
        Teacher teacher = new Teacher("Mr. John");
        Console.WriteLine(teacher.GetName());
    }
}

class Teacher
{
    private string name;

    public Teacher(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}
```

**go**

```go
package main

import "fmt"

type Teacher struct {
	name string
}

func NewTeacher(name string) *Teacher {
	return &Teacher{name: name}
}

func (t *Teacher) GetName() string { return t.name }

func main() {
	teacher := NewTeacher("Mr. John")
	fmt.Println(teacher.GetName())
}
```

#### Step 2: Build the Subject Class

A subject knows its teacher but doesn't know anything about which classroom it belongs to.

**javascript**

```javascript
class Subject {
    private String title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(String title, Teacher teacher, int hoursPerWeek) {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public String getTitle() { return title; }
    public Teacher getTeacher() { return teacher; }
    public int getHoursPerWeek() { return hoursPerWeek; }

    @Override
    public String toString() {
        return title + " by " + teacher.getName() + " (" + hoursPerWeek + " hrs/week)";
    }
}
```

**python**

```python
class Teacher:
    def __init__(self, name):
        self.name = name


class Subject:
    def __init__(self, title, teacher, hours_per_week):
        self.title = title
        self.teacher = teacher
        self.hours_per_week = hours_per_week

    def __str__(self):
        return f"{self.title} by {self.teacher.name} ({self.hours_per_week} hrs/week)"


if __name__ == "__main__":
    mr_john = Teacher("Mr. John")
    math = Subject("Mathematics", mr_john, 5)
    print(math)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        System.out.println(math);
    }
}

class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}

class Subject {
    private String title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(String title, Teacher teacher, int hoursPerWeek) {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public String getTitle() { return title; }
    public Teacher getTeacher() { return teacher; }
    public int getHoursPerWeek() { return hoursPerWeek; }

    @Override
    public String toString() {
        return title + " by " + teacher.getName() + " (" + hoursPerWeek + " hrs/week)";
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Teacher {
private:
    std::string name;

public:
    Teacher(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

class Subject {
private:
    std::string title;
    Teacher teacher;
    int hoursPerWeek;

public:
    Subject(const std::string& title, const Teacher& teacher, int hoursPerWeek)
        : title(title), teacher(teacher), hoursPerWeek(hoursPerWeek) {}

    std::string getTitle() const { return title; }
    Teacher getTeacher() const { return teacher; }
    int getHoursPerWeek() const { return hoursPerWeek; }

    std::string toString() const {
        return title + " by " + teacher.getName() + " (" + std::to_string(hoursPerWeek) + " hrs/week)";
    }
};

int main() {
    Teacher mrJohn("Mr. John");
    Subject math("Mathematics", mrJohn, 5);
    std::cout << math.toString() << std::endl;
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
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        Console.WriteLine(math);
    }
}

class Teacher
{
    private string name;

    public Teacher(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}

class Subject
{
    private string title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(string title, Teacher teacher, int hoursPerWeek)
    {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public string GetTitle() { return title; }
    public Teacher GetTeacher() { return teacher; }
    public int GetHoursPerWeek() { return hoursPerWeek; }

    public override string ToString()
    {
        return title + " by " + teacher.GetName() + " (" + hoursPerWeek + " hrs/week)";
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

type Teacher struct {
	name string
}

func NewTeacher(name string) *Teacher {
	return &Teacher{name: name}
}

func (t *Teacher) GetName() string { return t.name }

type Subject struct {
	title        string
	teacher      *Teacher
	hoursPerWeek int
}

func NewSubject(title string, teacher *Teacher, hoursPerWeek int) *Subject {
	return &Subject{title: title, teacher: teacher, hoursPerWeek: hoursPerWeek}
}

func (s *Subject) GetTitle() string     { return s.title }
func (s *Subject) GetTeacher() *Teacher { return s.teacher }
func (s *Subject) GetHoursPerWeek() int { return s.hoursPerWeek }

func (s *Subject) String() string {
	return s.title + " by " + s.teacher.GetName() + " (" + strconv.Itoa(s.hoursPerWeek) + " hrs/week)"
}

func main() {
	mrJohn := NewTeacher("Mr. John")
	math := NewSubject("Mathematics", mrJohn, 5)
	fmt.Println(math)
}
```

#### **Step 3: Build the Classroom Class**

A classroom groups subjects together but never creates or destroys them.

**javascript**

```javascript
class Classroom {
    private String name;
    private List<Subject> subjects = new ArrayList<>();

    public Classroom(String name) {
        this.name = name;
    }

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public void removeSubject(Subject subject) {
        subjects.remove(subject);
    }

    public int getSubjectCount() { return subjects.size(); }

    public int getTotalHours() {
        int total = 0;
        for (Subject subject : subjects) {
            total += subject.getHoursPerWeek();
        }
        return total;
    }

    public String getName() { return name; }
    public List<Subject> getSubjects() { return subjects; }
}
```

**python**

```python
class Teacher:
    def __init__(self, name):
        self.name = name


class Subject:
    def __init__(self, title, teacher, hours_per_week):
        self.title = title
        self.teacher = teacher
        self.hours_per_week = hours_per_week


class Classroom:
    def __init__(self, name):
        self.name = name
        self.subjects = []

    def add_subject(self, subject):
        self.subjects.append(subject)

    def remove_subject(self, subject):
        self.subjects.remove(subject)

    def get_subject_count(self):
        return len(self.subjects)

    def get_total_hours(self):
        return sum(subject.hours_per_week for subject in self.subjects)


if __name__ == "__main__":
    mr_john = Teacher("Mr. John")
    math = Subject("Mathematics", mr_john, 5)
    english = Subject("English", mr_john, 4)

    class_a = Classroom("Class A")
    class_a.add_subject(math)
    class_a.add_subject(english)

    print(f"{class_a.name} ({class_a.get_subject_count()} subjects, {class_a.get_total_hours()} hrs/week)")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject english = new Subject("English", mrJohn, 4);

        Classroom classA = new Classroom("Class A");
        classA.addSubject(math);
        classA.addSubject(english);

        System.out.println(classA.getName() + " (" + classA.getSubjectCount()
            + " subjects, " + classA.getTotalHours() + " hrs/week)");
    }
}

class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}

class Subject {
    private String title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(String title, Teacher teacher, int hoursPerWeek) {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public String getTitle() { return title; }
    public Teacher getTeacher() { return teacher; }
    public int getHoursPerWeek() { return hoursPerWeek; }
}

class Classroom {
    private String name;
    private List<Subject> subjects = new ArrayList<>();

    public Classroom(String name) {
        this.name = name;
    }

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public void removeSubject(Subject subject) {
        subjects.remove(subject);
    }

    public int getSubjectCount() { return subjects.size(); }

    public int getTotalHours() {
        int total = 0;
        for (Subject subject : subjects) {
            total += subject.getHoursPerWeek();
        }
        return total;
    }

    public String getName() { return name; }
    public List<Subject> getSubjects() { return subjects; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Teacher {
private:
    std::string name;

public:
    Teacher(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

class Subject {
private:
    std::string title;
    Teacher teacher;
    int hoursPerWeek;

public:
    Subject(const std::string& title, const Teacher& teacher, int hoursPerWeek)
        : title(title), teacher(teacher), hoursPerWeek(hoursPerWeek) {}

    std::string getTitle() const { return title; }
    Teacher getTeacher() const { return teacher; }
    int getHoursPerWeek() const { return hoursPerWeek; }
};

class Classroom {
private:
    std::string name;
    std::vector<Subject> subjects;

public:
    Classroom(const std::string& name) : name(name) {}

    void addSubject(const Subject& subject) {
        subjects.push_back(subject);
    }

    int getSubjectCount() const { return static_cast<int>(subjects.size()); }

    int getTotalHours() const {
        int total = 0;
        for (const auto& subject : subjects) {
            total += subject.getHoursPerWeek();
        }
        return total;
    }

    std::string getName() const { return name; }
};

int main() {
    Teacher mrJohn("Mr. John");
    Subject math("Mathematics", mrJohn, 5);
    Subject english("English", mrJohn, 4);

    Classroom classA("Class A");
    classA.addSubject(math);
    classA.addSubject(english);

    std::cout << classA.getName() << " (" << classA.getSubjectCount()
               << " subjects, " << classA.getTotalHours() << " hrs/week)" << std::endl;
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
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject english = new Subject("English", mrJohn, 4);

        Classroom classA = new Classroom("Class A");
        classA.AddSubject(math);
        classA.AddSubject(english);

        Console.WriteLine(classA.GetName() + " (" + classA.GetSubjectCount()
            + " subjects, " + classA.GetTotalHours() + " hrs/week)");
    }
}

class Teacher
{
    private string name;

    public Teacher(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}

class Subject
{
    private string title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(string title, Teacher teacher, int hoursPerWeek)
    {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public string GetTitle() { return title; }
    public Teacher GetTeacher() { return teacher; }
    public int GetHoursPerWeek() { return hoursPerWeek; }
}

class Classroom
{
    private string name;
    private List<Subject> subjects = new List<Subject>();

    public Classroom(string name)
    {
        this.name = name;
    }

    public void AddSubject(Subject subject)
    {
        subjects.Add(subject);
    }

    public void RemoveSubject(Subject subject)
    {
        subjects.Remove(subject);
    }

    public int GetSubjectCount() { return subjects.Count; }

    public int GetTotalHours()
    {
        int total = 0;
        foreach (Subject subject in subjects)
        {
            total += subject.GetHoursPerWeek();
        }
        return total;
    }

    public string GetName() { return name; }
    public List<Subject> GetSubjects() { return subjects; }
}
```

**go**

```go
package main

import "fmt"

type Teacher struct {
	name string
}

func NewTeacher(name string) *Teacher {
	return &Teacher{name: name}
}

func (t *Teacher) GetName() string { return t.name }

type Subject struct {
	title        string
	teacher      *Teacher
	hoursPerWeek int
}

func NewSubject(title string, teacher *Teacher, hoursPerWeek int) *Subject {
	return &Subject{title: title, teacher: teacher, hoursPerWeek: hoursPerWeek}
}

func (s *Subject) GetTitle() string     { return s.title }
func (s *Subject) GetTeacher() *Teacher { return s.teacher }
func (s *Subject) GetHoursPerWeek() int { return s.hoursPerWeek }

type Classroom struct {
	name     string
	subjects []*Subject
}

func NewClassroom(name string) *Classroom {
	return &Classroom{name: name}
}

func (c *Classroom) AddSubject(subject *Subject) {
	c.subjects = append(c.subjects, subject)
}

func (c *Classroom) RemoveSubject(subject *Subject) {
	for i, s := range c.subjects {
		if s == subject {
			c.subjects = append(c.subjects[:i], c.subjects[i+1:]...)
			return
		}
	}
}

func (c *Classroom) GetSubjectCount() int { return len(c.subjects) }

func (c *Classroom) GetTotalHours() int {
	total := 0
	for _, subject := range c.subjects {
		total += subject.GetHoursPerWeek()
	}
	return total
}

func (c *Classroom) GetName() string         { return c.name }
func (c *Classroom) GetSubjects() []*Subject { return c.subjects }

func main() {
	mrJohn := NewTeacher("Mr. John")
	math := NewSubject("Mathematics", mrJohn, 5)
	english := NewSubject("English", mrJohn, 4)

	classA := NewClassroom("Class A")
	classA.AddSubject(math)
	classA.AddSubject(english)

	fmt.Printf("%s (%d subjects, %d hrs/week)\n", classA.GetName(), classA.GetSubjectCount(), classA.GetTotalHours())
}
```

#### Step 4: Build the Student Class

A student can enroll in multiple classrooms. Removing a student doesn't affect the classrooms at all.

**javascript**

```javascript
class Student {
    private String name;
    private List<Classroom> classrooms = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public Classroom enrollClassroom(String classroomName) {
        Classroom classroom = new Classroom(classroomName);
        classrooms.add(classroom);
        return classroom;
    }

    public void leaveClassroom(Classroom classroom) {
        classrooms.remove(classroom);
    }

    public String getName() { return name; }
    public List<Classroom> getClassrooms() { return classrooms; }
}
```

**python**

```python
class Classroom:
    def __init__(self, name):
        self.name = name


class Student:
    def __init__(self, name):
        self.name = name
        self.classrooms = []

    def enroll_classroom(self, classroom_name):
        classroom = Classroom(classroom_name)
        self.classrooms.append(classroom)
        return classroom

    def leave_classroom(self, classroom):
        self.classrooms.remove(classroom)


if __name__ == "__main__":
    alice = Student("Alice")
    class_a = alice.enroll_classroom("Class A")
    class_b = alice.enroll_classroom("Class B")

    print(f"{alice.name} is enrolled in {len(alice.classrooms)} classrooms")

    alice.leave_classroom(class_a)
    print(f"After leaving {class_a.name}: {len(alice.classrooms)} classroom(s) remain")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Student alice = new Student("Alice");
        Classroom classA = alice.enrollClassroom("Class A");
        Classroom classB = alice.enrollClassroom("Class B");

        System.out.println(alice.getName() + " is enrolled in " + alice.getClassrooms().size() + " classrooms");

        alice.leaveClassroom(classA);
        System.out.println("After leaving " + classA.getName() + ": " + alice.getClassrooms().size() + " classroom(s) remain");
    }
}

class Classroom {
    private String name;

    public Classroom(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}

class Student {
    private String name;
    private List<Classroom> classrooms = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public Classroom enrollClassroom(String classroomName) {
        Classroom classroom = new Classroom(classroomName);
        classrooms.add(classroom);
        return classroom;
    }

    public void leaveClassroom(Classroom classroom) {
        classrooms.remove(classroom);
    }

    public String getName() { return name; }
    public List<Classroom> getClassrooms() { return classrooms; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

class Classroom {
private:
    std::string name;

public:
    Classroom(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

class Student {
private:
    std::string name;
    std::vector<Classroom> classrooms;

public:
    Student(const std::string& name) : name(name) {}

    Classroom enrollClassroom(const std::string& classroomName) {
        Classroom classroom(classroomName);
        classrooms.push_back(classroom);
        return classroom;
    }

    void leaveClassroom(const Classroom& classroom) {
        classrooms.erase(
            std::remove_if(classrooms.begin(), classrooms.end(),
                [&](const Classroom& c) { return c.getName() == classroom.getName(); }),
            classrooms.end());
    }

    std::string getName() const { return name; }
    int classroomCount() const { return static_cast<int>(classrooms.size()); }
};

int main() {
    Student alice("Alice");
    Classroom classA = alice.enrollClassroom("Class A");
    Classroom classB = alice.enrollClassroom("Class B");

    std::cout << alice.getName() << " is enrolled in " << alice.classroomCount() << " classrooms" << std::endl;

    alice.leaveClassroom(classA);
    std::cout << "After leaving " << classA.getName() << ": " << alice.classroomCount() << " classroom(s) remain" << std::endl;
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
        Student alice = new Student("Alice");
        Classroom classA = alice.EnrollClassroom("Class A");
        Classroom classB = alice.EnrollClassroom("Class B");

        Console.WriteLine(alice.GetName() + " is enrolled in " + alice.GetClassrooms().Count + " classrooms");

        alice.LeaveClassroom(classA);
        Console.WriteLine("After leaving " + classA.GetName() + ": " + alice.GetClassrooms().Count + " classroom(s) remain");
    }
}

class Classroom
{
    private string name;

    public Classroom(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}

class Student
{
    private string name;
    private List<Classroom> classrooms = new List<Classroom>();

    public Student(string name)
    {
        this.name = name;
    }

    public Classroom EnrollClassroom(string classroomName)
    {
        Classroom classroom = new Classroom(classroomName);
        classrooms.Add(classroom);
        return classroom;
    }

    public void LeaveClassroom(Classroom classroom)
    {
        classrooms.Remove(classroom);
    }

    public string GetName() { return name; }
    public List<Classroom> GetClassrooms() { return classrooms; }
}
```

**go**

```go
package main

import "fmt"

type Classroom struct {
	name string
}

func NewClassroom(name string) *Classroom {
	return &Classroom{name: name}
}

func (c *Classroom) GetName() string { return c.name }

type Student struct {
	name       string
	classrooms []*Classroom
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) EnrollClassroom(classroomName string) *Classroom {
	classroom := NewClassroom(classroomName)
	s.classrooms = append(s.classrooms, classroom)
	return classroom
}

func (s *Student) LeaveClassroom(classroom *Classroom) {
	for i, c := range s.classrooms {
		if c == classroom {
			s.classrooms = append(s.classrooms[:i], s.classrooms[i+1:]...)
			return
		}
	}
}

func (s *Student) GetName() string             { return s.name }
func (s *Student) GetClassrooms() []*Classroom { return s.classrooms }

func main() {
	alice := NewStudent("Alice")
	classA := alice.EnrollClassroom("Class A")
	classB := alice.EnrollClassroom("Class B")
	_ = classB

	fmt.Printf("%s is enrolled in %d classrooms\n", alice.GetName(), len(alice.GetClassrooms()))

	alice.LeaveClassroom(classA)
	fmt.Printf("After leaving %s: %d classroom(s) remain\n", classA.GetName(), len(alice.GetClassrooms()))
}
```

#### Step 5: Build the School Class

The master collection. Holds all subjects independently of any classroom or student.

**javascript**

```javascript
class School {
    private List<Subject> subjects = new ArrayList<>();

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public int getSubjectCount() { return subjects.size(); }
    public List<Subject> getSubjects() { return subjects; }
}
```

**python**

```python
class Teacher:
    def __init__(self, name):
        self.name = name


class Subject:
    def __init__(self, title, teacher, hours_per_week):
        self.title = title
        self.teacher = teacher
        self.hours_per_week = hours_per_week


class School:
    def __init__(self):
        self.subjects = []

    def add_subject(self, subject):
        self.subjects.append(subject)

    def get_subject_count(self):
        return len(self.subjects)


if __name__ == "__main__":
    mr_john = Teacher("Mr. John")
    math = Subject("Mathematics", mr_john, 5)
    english = Subject("English", mr_john, 4)

    school = School()
    school.add_subject(math)
    school.add_subject(english)

    print(f"School has {school.get_subject_count()} subjects")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject english = new Subject("English", mrJohn, 4);

        School school = new School();
        school.addSubject(math);
        school.addSubject(english);

        System.out.println("School has " + school.getSubjectCount() + " subjects");
    }
}

class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}

class Subject {
    private String title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(String title, Teacher teacher, int hoursPerWeek) {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public String getTitle() { return title; }
}

class School {
    private List<Subject> subjects = new ArrayList<>();

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public int getSubjectCount() { return subjects.size(); }
    public List<Subject> getSubjects() { return subjects; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class Teacher {
private:
    std::string name;

public:
    Teacher(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

class Subject {
private:
    std::string title;
    Teacher teacher;
    int hoursPerWeek;

public:
    Subject(const std::string& title, const Teacher& teacher, int hoursPerWeek)
        : title(title), teacher(teacher), hoursPerWeek(hoursPerWeek) {}

    std::string getTitle() const { return title; }
};

class School {
private:
    std::vector<Subject> subjects;

public:
    void addSubject(const Subject& subject) {
        subjects.push_back(subject);
    }

    int getSubjectCount() const { return static_cast<int>(subjects.size()); }
};

int main() {
    Teacher mrJohn("Mr. John");
    Subject math("Mathematics", mrJohn, 5);
    Subject english("English", mrJohn, 4);

    School school;
    school.addSubject(math);
    school.addSubject(english);

    std::cout << "School has " << school.getSubjectCount() << " subjects" << std::endl;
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
        Teacher mrJohn = new Teacher("Mr. John");
        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject english = new Subject("English", mrJohn, 4);

        School school = new School();
        school.AddSubject(math);
        school.AddSubject(english);

        Console.WriteLine("School has " + school.GetSubjectCount() + " subjects");
    }
}

class Teacher
{
    private string name;

    public Teacher(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}

class Subject
{
    private string title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(string title, Teacher teacher, int hoursPerWeek)
    {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public string GetTitle() { return title; }
}

class School
{
    private List<Subject> subjects = new List<Subject>();

    public void AddSubject(Subject subject)
    {
        subjects.Add(subject);
    }

    public int GetSubjectCount() { return subjects.Count; }
    public List<Subject> GetSubjects() { return subjects; }
}
```

**go**

```go
package main

import "fmt"

type Teacher struct {
	name string
}

func NewTeacher(name string) *Teacher {
	return &Teacher{name: name}
}

func (t *Teacher) GetName() string { return t.name }

type Subject struct {
	title        string
	teacher      *Teacher
	hoursPerWeek int
}

func NewSubject(title string, teacher *Teacher, hoursPerWeek int) *Subject {
	return &Subject{title: title, teacher: teacher, hoursPerWeek: hoursPerWeek}
}

func (s *Subject) GetTitle() string { return s.title }

type School struct {
	subjects []*Subject
}

func NewSchool() *School {
	return &School{}
}

func (s *School) AddSubject(subject *Subject) {
	s.subjects = append(s.subjects, subject)
}

func (s *School) GetSubjectCount() int    { return len(s.subjects) }
func (s *School) GetSubjects() []*Subject { return s.subjects }

func main() {
	mrJohn := NewTeacher("Mr. John")
	math := NewSubject("Mathematics", mrJohn, 5)
	english := NewSubject("English", mrJohn, 4)

	school := NewSchool()
	school.AddSubject(math)
	school.AddSubject(english)

	fmt.Printf("School has %d subjects\n", school.GetSubjectCount())
}
```

#### Step 6: Run Everything Together

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {

        // Create teachers and subjects independently
        Teacher mrJohn = new Teacher("Mr. John");
        Teacher msSmith = new Teacher("Ms. Smith");

        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject physics = new Subject("Physics", msSmith, 4);
        Subject chemistry = new Subject("Chemistry", msSmith, 3);
        Subject english = new Subject("English", mrJohn, 4);

        // Add all subjects to the master school
        School school = new School();
        school.addSubject(math);
        school.addSubject(physics);
        school.addSubject(chemistry);
        school.addSubject(english);

        // Student enrolls in classrooms and adds subjects
        Student alice = new Student("Alice");
        Classroom classA = alice.enrollClassroom("Class A");
        Classroom classB = alice.enrollClassroom("Class B");

        // Same subjects shared across classrooms
        classA.addSubject(math);
        classA.addSubject(physics);
        classA.addSubject(english);

        classB.addSubject(english);
        classB.addSubject(chemistry);

        System.out.println("School has " + school.getSubjectCount() + " subjects");
        System.out.println();

        System.out.println(classA.getName() + " (" + classA.getSubjectCount()
            + " subjects, " + classA.getTotalHours() + " hrs/week):");
        for (Subject s : classA.getSubjects()) {
            System.out.println("  - " + s);
        }
        System.out.println();

        System.out.println(classB.getName() + " (" + classB.getSubjectCount()
            + " subjects, " + classB.getTotalHours() + " hrs/week):");
        for (Subject s : classB.getSubjects()) {
            System.out.println("  - " + s);
        }
        System.out.println();

        // Remove a classroom — subjects survive
        alice.leaveClassroom(classA);
        System.out.println("After removing Class A:");
        System.out.println("  School still has " + school.getSubjectCount() + " subjects");
        System.out.println("  Class B still has " + classB.getSubjectCount() + " subjects");
        System.out.println("  Mathematics still exists: " + math.getTitle());
    }
}
```

**python**

```python
class Teacher:
    def __init__(self, name):
        self.name = name


class Subject:
    def __init__(self, title, teacher, hours_per_week):
        self.title = title
        self.teacher = teacher
        self.hours_per_week = hours_per_week

    def __str__(self):
        return f"{self.title} by {self.teacher.name} ({self.hours_per_week} hrs/week)"


class Classroom:
    def __init__(self, name):
        self.name = name
        self.subjects = []

    def add_subject(self, subject):
        self.subjects.append(subject)

    def remove_subject(self, subject):
        self.subjects.remove(subject)

    def get_subject_count(self):
        return len(self.subjects)

    def get_total_hours(self):
        return sum(subject.hours_per_week for subject in self.subjects)


class Student:
    def __init__(self, name):
        self.name = name
        self.classrooms = []

    def enroll_classroom(self, classroom_name):
        classroom = Classroom(classroom_name)
        self.classrooms.append(classroom)
        return classroom

    def leave_classroom(self, classroom):
        self.classrooms.remove(classroom)


class School:
    def __init__(self):
        self.subjects = []

    def add_subject(self, subject):
        self.subjects.append(subject)

    def get_subject_count(self):
        return len(self.subjects)


def main():
    mr_john = Teacher("Mr. John")
    ms_smith = Teacher("Ms. Smith")

    math = Subject("Mathematics", mr_john, 5)
    physics = Subject("Physics", ms_smith, 4)
    chemistry = Subject("Chemistry", ms_smith, 3)
    english = Subject("English", mr_john, 4)

    school = School()
    school.add_subject(math)
    school.add_subject(physics)
    school.add_subject(chemistry)
    school.add_subject(english)

    alice = Student("Alice")
    class_a = alice.enroll_classroom("Class A")
    class_b = alice.enroll_classroom("Class B")

    class_a.add_subject(math)
    class_a.add_subject(physics)
    class_a.add_subject(english)

    class_b.add_subject(english)
    class_b.add_subject(chemistry)

    print(f"School has {school.get_subject_count()} subjects")
    print()

    print(f"{class_a.name} ({class_a.get_subject_count()} subjects, {class_a.get_total_hours()} hrs/week):")
    for s in class_a.subjects:
        print(f"  - {s}")
    print()

    print(f"{class_b.name} ({class_b.get_subject_count()} subjects, {class_b.get_total_hours()} hrs/week):")
    for s in class_b.subjects:
        print(f"  - {s}")
    print()

    alice.leave_classroom(class_a)
    print("After removing Class A:")
    print(f"  School still has {school.get_subject_count()} subjects")
    print(f"  Class B still has {class_b.get_subject_count()} subjects")
    print(f"  Mathematics still exists: {math.title}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {

        // Create teachers and subjects independently
        Teacher mrJohn = new Teacher("Mr. John");
        Teacher msSmith = new Teacher("Ms. Smith");

        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject physics = new Subject("Physics", msSmith, 4);
        Subject chemistry = new Subject("Chemistry", msSmith, 3);
        Subject english = new Subject("English", mrJohn, 4);

        // Add all subjects to the master school
        School school = new School();
        school.addSubject(math);
        school.addSubject(physics);
        school.addSubject(chemistry);
        school.addSubject(english);

        // Student enrolls in classrooms and adds subjects
        Student alice = new Student("Alice");
        Classroom classA = alice.enrollClassroom("Class A");
        Classroom classB = alice.enrollClassroom("Class B");

        // Same subjects shared across classrooms
        classA.addSubject(math);
        classA.addSubject(physics);
        classA.addSubject(english);

        classB.addSubject(english);
        classB.addSubject(chemistry);

        System.out.println("School has " + school.getSubjectCount() + " subjects");
        System.out.println();

        System.out.println(classA.getName() + " (" + classA.getSubjectCount()
            + " subjects, " + classA.getTotalHours() + " hrs/week):");
        for (Subject s : classA.getSubjects()) {
            System.out.println("  - " + s);
        }
        System.out.println();

        System.out.println(classB.getName() + " (" + classB.getSubjectCount()
            + " subjects, " + classB.getTotalHours() + " hrs/week):");
        for (Subject s : classB.getSubjects()) {
            System.out.println("  - " + s);
        }
        System.out.println();

        // Remove a classroom — subjects survive
        alice.leaveClassroom(classA);
        System.out.println("After removing Class A:");
        System.out.println("  School still has " + school.getSubjectCount() + " subjects");
        System.out.println("  Class B still has " + classB.getSubjectCount() + " subjects");
        System.out.println("  Mathematics still exists: " + math.getTitle());
    }
}

class Teacher {
    private String name;

    public Teacher(String name) {
        this.name = name;
    }

    public String getName() { return name; }
}

class Subject {
    private String title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(String title, Teacher teacher, int hoursPerWeek) {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public String getTitle() { return title; }
    public Teacher getTeacher() { return teacher; }
    public int getHoursPerWeek() { return hoursPerWeek; }

    @Override
    public String toString() {
        return title + " by " + teacher.getName() + " (" + hoursPerWeek + " hrs/week)";
    }
}

class Classroom {
    private String name;
    private List<Subject> subjects = new ArrayList<>();

    public Classroom(String name) {
        this.name = name;
    }

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public void removeSubject(Subject subject) {
        subjects.remove(subject);
    }

    public int getSubjectCount() { return subjects.size(); }

    public int getTotalHours() {
        int total = 0;
        for (Subject subject : subjects) {
            total += subject.getHoursPerWeek();
        }
        return total;
    }

    public String getName() { return name; }
    public List<Subject> getSubjects() { return subjects; }
}

class Student {
    private String name;
    private List<Classroom> classrooms = new ArrayList<>();

    public Student(String name) {
        this.name = name;
    }

    public Classroom enrollClassroom(String classroomName) {
        Classroom classroom = new Classroom(classroomName);
        classrooms.add(classroom);
        return classroom;
    }

    public void leaveClassroom(Classroom classroom) {
        classrooms.remove(classroom);
    }

    public String getName() { return name; }
    public List<Classroom> getClassrooms() { return classrooms; }
}

class School {
    private List<Subject> subjects = new ArrayList<>();

    public void addSubject(Subject subject) {
        subjects.add(subject);
    }

    public int getSubjectCount() { return subjects.size(); }
    public List<Subject> getSubjects() { return subjects; }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Teacher {
private:
    std::string name;

public:
    Teacher(const std::string& name) : name(name) {}
    std::string getName() const { return name; }
};

class Subject {
private:
    std::string title;
    Teacher* teacher;
    int hoursPerWeek;

public:
    Subject(const std::string& title, Teacher* teacher, int hoursPerWeek)
        : title(title), teacher(teacher), hoursPerWeek(hoursPerWeek) {}

    std::string getTitle() const { return title; }
    Teacher* getTeacher() const { return teacher; }
    int getHoursPerWeek() const { return hoursPerWeek; }

    std::string toString() const {
        return title + " by " + teacher->getName() + " (" + std::to_string(hoursPerWeek) + " hrs/week)";
    }
};

class Classroom {
private:
    std::string name;
    std::vector<Subject*> subjects;

public:
    Classroom(const std::string& name) : name(name) {}

    void addSubject(Subject* subject) {
        subjects.push_back(subject);
    }

    void removeSubject(Subject* subject) {
        subjects.erase(std::remove(subjects.begin(), subjects.end(), subject), subjects.end());
    }

    int getSubjectCount() const { return static_cast<int>(subjects.size()); }

    int getTotalHours() const {
        int total = 0;
        for (Subject* subject : subjects) {
            total += subject->getHoursPerWeek();
        }
        return total;
    }

    std::string getName() const { return name; }
    const std::vector<Subject*>& getSubjects() const { return subjects; }
};

class Student {
private:
    std::string name;
    std::vector<std::shared_ptr<Classroom>> classrooms;

public:
    Student(const std::string& name) : name(name) {}

    std::shared_ptr<Classroom> enrollClassroom(const std::string& classroomName) {
        auto classroom = std::make_shared<Classroom>(classroomName);
        classrooms.push_back(classroom);
        return classroom;
    }

    void leaveClassroom(const std::shared_ptr<Classroom>& classroom) {
        classrooms.erase(std::remove(classrooms.begin(), classrooms.end(), classroom), classrooms.end());
    }

    std::string getName() const { return name; }
    const std::vector<std::shared_ptr<Classroom>>& getClassrooms() const { return classrooms; }
};

class School {
private:
    std::vector<Subject*> subjects;

public:
    void addSubject(Subject* subject) {
        subjects.push_back(subject);
    }

    int getSubjectCount() const { return static_cast<int>(subjects.size()); }
    const std::vector<Subject*>& getSubjects() const { return subjects; }
};

int main() {
    Teacher mrJohn("Mr. John");
    Teacher msSmith("Ms. Smith");

    Subject math("Mathematics", &mrJohn, 5);
    Subject physics("Physics", &msSmith, 4);
    Subject chemistry("Chemistry", &msSmith, 3);
    Subject english("English", &mrJohn, 4);

    School school;
    school.addSubject(&math);
    school.addSubject(&physics);
    school.addSubject(&chemistry);
    school.addSubject(&english);

    Student alice("Alice");
    auto classA = alice.enrollClassroom("Class A");
    auto classB = alice.enrollClassroom("Class B");

    classA->addSubject(&math);
    classA->addSubject(&physics);
    classA->addSubject(&english);

    classB->addSubject(&english);
    classB->addSubject(&chemistry);

    std::cout << "School has " << school.getSubjectCount() << " subjects" << std::endl;
    std::cout << std::endl;

    std::cout << classA->getName() << " (" << classA->getSubjectCount()
              << " subjects, " << classA->getTotalHours() << " hrs/week):" << std::endl;
    for (Subject* s : classA->getSubjects()) {
        std::cout << "  - " << s->toString() << std::endl;
    }
    std::cout << std::endl;

    std::cout << classB->getName() << " (" << classB->getSubjectCount()
              << " subjects, " << classB->getTotalHours() << " hrs/week):" << std::endl;
    for (Subject* s : classB->getSubjects()) {
        std::cout << "  - " << s->toString() << std::endl;
    }
    std::cout << std::endl;

    alice.leaveClassroom(classA);
    std::cout << "After removing Class A:" << std::endl;
    std::cout << "  School still has " << school.getSubjectCount() << " subjects" << std::endl;
    std::cout << "  Class B still has " << classB->getSubjectCount() << " subjects" << std::endl;
    std::cout << "  Mathematics still exists: " << math.getTitle() << std::endl;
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
        Teacher mrJohn = new Teacher("Mr. John");
        Teacher msSmith = new Teacher("Ms. Smith");

        Subject math = new Subject("Mathematics", mrJohn, 5);
        Subject physics = new Subject("Physics", msSmith, 4);
        Subject chemistry = new Subject("Chemistry", msSmith, 3);
        Subject english = new Subject("English", mrJohn, 4);

        School school = new School();
        school.AddSubject(math);
        school.AddSubject(physics);
        school.AddSubject(chemistry);
        school.AddSubject(english);

        Student alice = new Student("Alice");
        Classroom classA = alice.EnrollClassroom("Class A");
        Classroom classB = alice.EnrollClassroom("Class B");

        classA.AddSubject(math);
        classA.AddSubject(physics);
        classA.AddSubject(english);

        classB.AddSubject(english);
        classB.AddSubject(chemistry);

        Console.WriteLine("School has " + school.GetSubjectCount() + " subjects");
        Console.WriteLine();

        Console.WriteLine(classA.GetName() + " (" + classA.GetSubjectCount()
            + " subjects, " + classA.GetTotalHours() + " hrs/week):");
        foreach (Subject s in classA.GetSubjects())
        {
            Console.WriteLine("  - " + s);
        }
        Console.WriteLine();

        Console.WriteLine(classB.GetName() + " (" + classB.GetSubjectCount()
            + " subjects, " + classB.GetTotalHours() + " hrs/week):");
        foreach (Subject s in classB.GetSubjects())
        {
            Console.WriteLine("  - " + s);
        }
        Console.WriteLine();

        alice.LeaveClassroom(classA);
        Console.WriteLine("After removing Class A:");
        Console.WriteLine("  School still has " + school.GetSubjectCount() + " subjects");
        Console.WriteLine("  Class B still has " + classB.GetSubjectCount() + " subjects");
        Console.WriteLine("  Mathematics still exists: " + math.GetTitle());
    }
}

class Teacher
{
    private string name;

    public Teacher(string name)
    {
        this.name = name;
    }

    public string GetName() { return name; }
}

class Subject
{
    private string title;
    private Teacher teacher;
    private int hoursPerWeek;

    public Subject(string title, Teacher teacher, int hoursPerWeek)
    {
        this.title = title;
        this.teacher = teacher;
        this.hoursPerWeek = hoursPerWeek;
    }

    public string GetTitle() { return title; }
    public Teacher GetTeacher() { return teacher; }
    public int GetHoursPerWeek() { return hoursPerWeek; }

    public override string ToString()
    {
        return title + " by " + teacher.GetName() + " (" + hoursPerWeek + " hrs/week)";
    }
}

class Classroom
{
    private string name;
    private List<Subject> subjects = new List<Subject>();

    public Classroom(string name)
    {
        this.name = name;
    }

    public void AddSubject(Subject subject)
    {
        subjects.Add(subject);
    }

    public void RemoveSubject(Subject subject)
    {
        subjects.Remove(subject);
    }

    public int GetSubjectCount() { return subjects.Count; }

    public int GetTotalHours()
    {
        int total = 0;
        foreach (Subject subject in subjects)
        {
            total += subject.GetHoursPerWeek();
        }
        return total;
    }

    public string GetName() { return name; }
    public List<Subject> GetSubjects() { return subjects; }
}

class Student
{
    private string name;
    private List<Classroom> classrooms = new List<Classroom>();

    public Student(string name)
    {
        this.name = name;
    }

    public Classroom EnrollClassroom(string classroomName)
    {
        Classroom classroom = new Classroom(classroomName);
        classrooms.Add(classroom);
        return classroom;
    }

    public void LeaveClassroom(Classroom classroom)
    {
        classrooms.Remove(classroom);
    }

    public string GetName() { return name; }
    public List<Classroom> GetClassrooms() { return classrooms; }
}

class School
{
    private List<Subject> subjects = new List<Subject>();

    public void AddSubject(Subject subject)
    {
        subjects.Add(subject);
    }

    public int GetSubjectCount() { return subjects.Count; }
    public List<Subject> GetSubjects() { return subjects; }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Teacher struct {
	name string
}

func NewTeacher(name string) *Teacher {
	return &Teacher{name: name}
}

func (t *Teacher) GetName() string { return t.name }

type Subject struct {
	title        string
	teacher      *Teacher
	hoursPerWeek int
}

func NewSubject(title string, teacher *Teacher, hoursPerWeek int) *Subject {
	return &Subject{title: title, teacher: teacher, hoursPerWeek: hoursPerWeek}
}

func (s *Subject) GetTitle() string     { return s.title }
func (s *Subject) GetTeacher() *Teacher { return s.teacher }
func (s *Subject) GetHoursPerWeek() int { return s.hoursPerWeek }

func (s *Subject) String() string {
	return s.title + " by " + s.teacher.GetName() + " (" + strconv.Itoa(s.hoursPerWeek) + " hrs/week)"
}

type Classroom struct {
	name     string
	subjects []*Subject
}

func NewClassroom(name string) *Classroom {
	return &Classroom{name: name}
}

func (c *Classroom) AddSubject(subject *Subject) {
	c.subjects = append(c.subjects, subject)
}

func (c *Classroom) RemoveSubject(subject *Subject) {
	for i, s := range c.subjects {
		if s == subject {
			c.subjects = append(c.subjects[:i], c.subjects[i+1:]...)
			return
		}
	}
}

func (c *Classroom) GetSubjectCount() int { return len(c.subjects) }

func (c *Classroom) GetTotalHours() int {
	total := 0
	for _, subject := range c.subjects {
		total += subject.GetHoursPerWeek()
	}
	return total
}

func (c *Classroom) GetName() string         { return c.name }
func (c *Classroom) GetSubjects() []*Subject { return c.subjects }

type Student struct {
	name       string
	classrooms []*Classroom
}

func NewStudent(name string) *Student {
	return &Student{name: name}
}

func (s *Student) EnrollClassroom(classroomName string) *Classroom {
	classroom := NewClassroom(classroomName)
	s.classrooms = append(s.classrooms, classroom)
	return classroom
}

func (s *Student) LeaveClassroom(classroom *Classroom) {
	for i, c := range s.classrooms {
		if c == classroom {
			s.classrooms = append(s.classrooms[:i], s.classrooms[i+1:]...)
			return
		}
	}
}

func (s *Student) GetName() string             { return s.name }
func (s *Student) GetClassrooms() []*Classroom { return s.classrooms }

type School struct {
	subjects []*Subject
}

func NewSchool() *School {
	return &School{}
}

func (s *School) AddSubject(subject *Subject) {
	s.subjects = append(s.subjects, subject)
}

func (s *School) GetSubjectCount() int    { return len(s.subjects) }
func (s *School) GetSubjects() []*Subject { return s.subjects }

func main() {
	mrJohn := NewTeacher("Mr. John")
	msSmith := NewTeacher("Ms. Smith")

	math := NewSubject("Mathematics", mrJohn, 5)
	physics := NewSubject("Physics", msSmith, 4)
	chemistry := NewSubject("Chemistry", msSmith, 3)
	english := NewSubject("English", mrJohn, 4)

	school := NewSchool()
	school.AddSubject(math)
	school.AddSubject(physics)
	school.AddSubject(chemistry)
	school.AddSubject(english)

	alice := NewStudent("Alice")
	classA := alice.EnrollClassroom("Class A")
	classB := alice.EnrollClassroom("Class B")

	classA.AddSubject(math)
	classA.AddSubject(physics)
	classA.AddSubject(english)

	classB.AddSubject(english)
	classB.AddSubject(chemistry)

	fmt.Printf("School has %d subjects\n", school.GetSubjectCount())
	fmt.Println()

	fmt.Printf("%s (%d subjects, %d hrs/week):\n", classA.GetName(), classA.GetSubjectCount(), classA.GetTotalHours())
	for _, s := range classA.GetSubjects() {
		fmt.Println("  - " + s.String())
	}
	fmt.Println()

	fmt.Printf("%s (%d subjects, %d hrs/week):\n", classB.GetName(), classB.GetSubjectCount(), classB.GetTotalHours())
	for _, s := range classB.GetSubjects() {
		fmt.Println("  - " + s.String())
	}
	fmt.Println()

	alice.LeaveClassroom(classA)
	fmt.Println("After removing Class A:")
	fmt.Printf("  School still has %d subjects\n", school.GetSubjectCount())
	fmt.Printf("  Class B still has %d subjects\n", classB.GetSubjectCount())
	fmt.Println("  Mathematics still exists: " + math.GetTitle())
}
```

#### Step 7: Output

**javascript**

```javascript
School has 4 subjects

Class A (3 subjects, 13 hrs/week):
  - Mathematics by Mr. John (5 hrs/week)
  - Physics by Ms. Smith (4 hrs/week)
  - English by Mr. John (4 hrs/week)

Class B (2 subjects, 7 hrs/week):
  - English by Mr. John (4 hrs/week)
  - Chemistry by Ms. Smith (3 hrs/week)

After removing Class A:
  School still has 4 subjects
  Class B still has 2 subjects
  Mathematics still exists: Mathematics
```

#### Step 8: Understanding the Output

**javascript**

```javascript
School has 4 subjects
```

All four subjects were added to the `School` master collection independently. The school simply holds references — it didn't create any of them.

**javascript**

```javascript
Class A (3 subjects, 13 hrs/week):
  - Mathematics by Mr. John (5 hrs/week)
  - Physics by Ms. Smith (4 hrs/week)
  - English by Mr. John (4 hrs/week)
```

`classA` groups three subjects and calculates total hours by adding up each subject's `hoursPerWeek`. Notice `English` appears in both `classA` and `classB` — the same object is shared across two classrooms.

**javascript**

```javascript
Class B (2 subjects, 7 hrs/week):
  - English by Mr. John (4 hrs/week)
  - Chemistry by Ms. Smith (3 hrs/week)
```

`classB.getSubjects()` prints English and Chemistry. English is shared between both classrooms — if English's schedule changes, both `classA` and `classB` reflect the change automatically.

**javascript**

```javascript
After removing Class A:
  School still has 4 subjects
  Class B still has 2 subjects
  Mathematics still exists: Mathematics
```

`alice.leaveClassroom(classA)` only removes the classroom from Alice's enrollment. It does not touch a single subject. The school still holds all 4 subjects, `Class B` still has 2 subjects, and `Mathematics` itself is completely unaffected. The container is gone — the contents live on.

## 6. Why This Design Works

Subjects are shared across classrooms. `English` appears in both `Class A` and `Class B` both reference the exact same `Subject`object. Update the subject once and both classrooms see the change automatically.

Removing a classroom doesn't destroy subjects. When `Class A` is removed, the school still has all 4 subjects and `Class B` is completely unaffected. The classroom was just a container of references not an owner.

The school is the authoritative source. Subjects exist in `School` independently of any classroom. Classrooms are simply views over the school's data.

Students own classrooms but classrooms don't own subjects. Aggregation works at two levels here `Student` aggregates `Classroom` and `Classroom` aggregates `Subject`. At every level the parts survive the deletion of the whole.
