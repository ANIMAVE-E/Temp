# Many-to-Many

*AI Engineer › FastAPI › Relationships* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/many-to-many

One-to-many connects one record to several. Many-to-many goes one step further. Records on both sides can connect to several records on the other side. A student enrolls in many courses and every course has many students.

No single foreign key column can hold that shape. You need a third table called an association table that sits between the two and stores one row per connection.

![Students and Courses connected through a association table](../images/many-to-many/1786059369390-672657883.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a coaching institute in Kota. Priya joins Physics and Chemistry. Rahul joins Physics only. If the students table had a course_id column Priya could hold only one course. If the courses table had a student_id column Physics could hold only one student. The team added an enrollments table with two columns student_id and course_id. Each row is one enrollment so any combination fits.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many real relationships connect several records on both sides. A single foreign key column on either table can store only one value per row so it cannot represent that shape. Copying the data into comma separated strings breaks joins and integrity checks.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An association table turns one many-to-many relationship into two one-to-many relationships. Each side keeps clean foreign keys and the database can still check that every pair points at real rows.

---

## 2. Core Concepts

### 2.1 Why a direct foreign key cannot work

A foreign key column holds exactly one value per row. A students row with course_id can point at one course only. Adding course_id_1 and course_id_2 columns caps the number of courses and makes every query awkward.

### 2.2 The association table

The association table holds pairs of foreign keys. One row means one valid student and course combination. Making the pair the composite primary key also stops the same student being enrolled twice in the same course.

### 2.3 SQLAlchemy secondary argument

In SQLAlchemy you pass secondary=enrollment_table to relationship() on both models. SQLAlchemy then writes and deletes rows in the association table for you when you append to or remove from student.courses. back_populates keeps both sides in sync inside the session.

### 2.4 An association table with extra data

When the connection itself needs data such as an enrollment date or a status the plain Table is no longer enough. You turn it into a full mapped class called an association object. Each side then has a one-to-many relationship to that class.

| Relationship | Representation | Example |
|---|---|---|
| One-to-many | A single foreign key column on the many side | author_id on posts |
| Many-to-many | A separate association table with two foreign keys | student_id and course_id in enrollments |
| Many-to-many with data | An association object model with its own columns | Enrollment with enrolled_on and status |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow modeling a many-to-many relationship**
> 
> - Create an association table with a foreign key to each connected table and make the pair the primary key.
> - Define relationship() on each model with secondary pointing at that table and back_populates naming the other side.
> - Add or remove connections by appending to or removing from the relationship list.
> - On commit SQLAlchemy inserts or deletes the matching rows in the association table.

![No association table being unable to represent many-to-many directly](../images/many-to-many/1786059371466-383292415.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The enrollments table sits between students and courses. Each of its rows links one student_id to one course_id. Reading student.courses joins students to enrollments to courses behind the scenes.

![An association table holding student_id and course_id together](../images/many-to-many/1786059373091-911454815.png)

---

## 5. Examples

### 5.1 A simple example

Two students and two courses connected through the enrollments table. The last line reads the raw association rows so you can see exactly what SQLAlchemy stored.

```python
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, Table, select
from sqlalchemy.orm import declarative_base, relationship, sessionmaker

engine = create_engine("sqlite://")
Base = declarative_base()

enrollment_table = Table(
    "enrollments",
    Base.metadata,
    Column("student_id", Integer, ForeignKey("students.id"), primary_key=True),
    Column("course_id", Integer, ForeignKey("courses.id"), primary_key=True),
)

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True)
    name = Column(String(100))
    courses = relationship("Course", secondary=enrollment_table, back_populates="students")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True)
    title = Column(String(100))
    students = relationship("Student", secondary=enrollment_table, back_populates="courses")

Base.metadata.create_all(engine)
SessionLocal = sessionmaker(bind=engine)

with SessionLocal() as db:
    priya = Student(name="Priya")
    rahul = Student(name="Rahul")
    python_course = Course(title="Python Basics")
    sql_course = Course(title="SQL Basics")
    priya.courses = [python_course, sql_course]
    rahul.courses = [python_course]
    db.add_all([priya, rahul])
    db.commit()

    print([c.title for c in priya.courses])
    print([s.name for s in python_course.students])
    print(db.execute(select(enrollment_table).order_by("student_id", "course_id")).all())

# Output:
# ['Python Basics', 'SQL Basics']
# ['Priya', 'Rahul']
# [(1, 1), (1, 2), (2, 1)]
```

### 5.2 A slightly bigger example

A FastAPI endpoint that enrolls a student in a course and another that removes the enrollment. Both work by changing the relationship list. The duplicate check keeps the endpoint safe to call twice.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, Table
from sqlalchemy.orm import declarative_base, relationship, sessionmaker, Session
from sqlalchemy.pool import StaticPool

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

enrollment_table = Table(
    "enrollments",
    Base.metadata,
    Column("student_id", Integer, ForeignKey("students.id"), primary_key=True),
    Column("course_id", Integer, ForeignKey("courses.id"), primary_key=True),
)

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True)
    name = Column(String(100))
    courses = relationship("Course", secondary=enrollment_table, back_populates="students")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True)
    title = Column(String(100))
    students = relationship("Student", secondary=enrollment_table, back_populates="courses")

Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([Student(id=1, name="Priya"), Course(id=1, title="Python Basics"), Course(id=2, title="SQL Basics")])
    db.commit()

app = FastAPI()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@app.post("/students/{student_id}/courses/{course_id}")
def enroll(student_id: int, course_id: int, db: Session = Depends(get_db)):
    student = db.get(Student, student_id)
    course = db.get(Course, course_id)
    if student is None or course is None:
        raise HTTPException(status_code=404, detail="Student or course not found")
    if course not in student.courses:
        student.courses.append(course)
        db.commit()
    return {"student": student.name, "courses": [c.title for c in student.courses]}

@app.delete("/students/{student_id}/courses/{course_id}")
def unenroll(student_id: int, course_id: int, db: Session = Depends(get_db)):
    student = db.get(Student, student_id)
    course = db.get(Course, course_id)
    if student is None or course is None or course not in student.courses:
        raise HTTPException(status_code=404, detail="Enrollment not found")
    student.courses.remove(course)
    db.commit()
    return {"student": student.name, "courses": [c.title for c in student.courses]}

client = TestClient(app)
print(client.post("/students/1/courses/1").json())
print(client.post("/students/1/courses/2").json())
print(client.post("/students/1/courses/2").json())
print(client.delete("/students/1/courses/1").json())
print(client.post("/students/1/courses/9").status_code)

# Output:
# {'student': 'Priya', 'courses': ['Python Basics']}
# {'student': 'Priya', 'courses': ['Python Basics', 'SQL Basics']}
# {'student': 'Priya', 'courses': ['Python Basics', 'SQL Basics']}
# {'student': 'Priya', 'courses': ['SQL Basics']}
# 404
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Learning platforms usually need more than the pair itself. They want the date of enrollment and whether the course is active or completed. The pattern is to promote the association table into its own Enrollment model that carries those columns next to the two foreign keys. The code below shows that association object pattern.

```python
from datetime import date
from sqlalchemy import create_engine, Column, Integer, String, Date, ForeignKey
from sqlalchemy.orm import declarative_base, relationship, sessionmaker

engine = create_engine("sqlite://")
Base = declarative_base()

class Enrollment(Base):
    __tablename__ = "enrollments"
    student_id = Column(Integer, ForeignKey("students.id"), primary_key=True)
    course_id = Column(Integer, ForeignKey("courses.id"), primary_key=True)
    enrolled_on = Column(Date, nullable=False)
    status = Column(String(20), default="active", nullable=False)
    student = relationship("Student", back_populates="enrollments")
    course = relationship("Course", back_populates="enrollments")

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True)
    name = Column(String(100))
    enrollments = relationship("Enrollment", back_populates="student", cascade="all, delete-orphan")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True)
    title = Column(String(100))
    enrollments = relationship("Enrollment", back_populates="course", cascade="all, delete-orphan")

Base.metadata.create_all(engine)
SessionLocal = sessionmaker(bind=engine)

with SessionLocal() as db:
    priya = Student(name="Priya")
    course = Course(title="FastAPI in Depth")
    priya.enrollments.append(Enrollment(course=course, enrolled_on=date(2026, 7, 1)))
    db.add(priya)
    db.commit()

    for e in priya.enrollments:
        print(e.course.title, e.enrolled_on, e.status)

# Output:
# FastAPI in Depth 2026-07-01 active
```

---

## 6. Code Implementation

Student and Course models connected through a plain association table. This is the core pattern every later example in this lesson builds on.

```python
from sqlalchemy import Column, Integer, String, ForeignKey, Table
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()

enrollment_table = Table(
    "enrollments",
    Base.metadata,
    Column("student_id", Integer, ForeignKey("students.id"), primary_key=True),
    Column("course_id", Integer, ForeignKey("courses.id"), primary_key=True),
)

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True)
    name = Column(String)
    courses = relationship("Course", secondary=enrollment_table, back_populates="students")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True)
    title = Column(String)
    students = relationship("Student", secondary=enrollment_table, back_populates="courses")

# student.courses.append(some_course) enrolls the student
# course.students gives every student enrolled in it
```

---

## 7. Libraries & Ecosystem

- SQLAlchemy relationship() with secondary for a plain many-to-many link.
- The Table construct for an association table that has no model class of its own.
- The association object pattern for links that carry their own columns.
- selectinload() for loading the related lists of many rows in one extra query instead of one query per row.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Models real many-sided connections that a simple foreign key cannot represent.
- Appending or removing from the relationship list feels natural in Python code.
- Can upgrade to a full association model when the connection itself needs extra data.

### 8.2 Limitations

- Adds an extra table and an extra join compared to one-to-many.
- A plain association table cannot hold extra data. You must upgrade it to an association object.
- Lazy loading the related list for every row in a loop triggers one query per row which is the N+1 problem.

### 8.3 Alternatives to consider

If the connection needs fields like a date or a status model the association as its own class from the start. Moving from a plain Table to an association object later needs a migration and code changes on both sides.

---

## 9. Best Practices

- Use a plain association table when the connection carries no extra data.
- Make the two foreign keys the composite primary key so duplicate pairs are impossible.
- Upgrade to an association object as soon as the connection needs its own fields.
- Name the association table after the relationship such as enrollments or post_tags.

---

## 10. Real Company Usage

SQLAlchemy documents both the secondary table pattern and the association object pattern in its official relationship guides. Most FastAPI and Flask projects that use SQLAlchemy follow one of the two.

Tagging is the classic case. An article has many tags and each tag applies to many articles. Stack Overflow questions and tags and GitHub repositories and topics both follow this shape.

Role based access control uses it too. A user has many roles and each role belongs to many users. Django ships its auth system with exactly this design through its user groups and permissions tables.

---

## 11. Hands-on Project

Here is a complete script with two students and two courses. It enrolls them reads the relationship from both sides removes one enrollment and finally loads every course with its students in one extra query.

```python
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, Table, select
from sqlalchemy.orm import declarative_base, relationship, sessionmaker, selectinload

engine = create_engine("sqlite:///./mtm_app.db")
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

enrollment_table = Table(
    "enrollments",
    Base.metadata,
    Column("student_id", Integer, ForeignKey("students.id"), primary_key=True),
    Column("course_id", Integer, ForeignKey("courses.id"), primary_key=True),
)

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True)
    name = Column(String(100))
    courses = relationship("Course", secondary=enrollment_table, back_populates="students")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True)
    title = Column(String(100))
    students = relationship("Student", secondary=enrollment_table, back_populates="courses")

Base.metadata.drop_all(bind=engine)
Base.metadata.create_all(bind=engine)

with SessionLocal() as db:
    priya = Student(name="Priya")
    aman = Student(name="Aman")
    math = Course(title="Math 101")
    physics = Course(title="Physics 101")
    priya.courses.extend([math, physics])
    aman.courses.append(math)
    db.add_all([priya, aman])
    db.commit()

    print(sorted(s.name for s in math.students))

    priya.courses.remove(physics)
    db.commit()
    print([c.title for c in priya.courses])

    courses = db.scalars(select(Course).options(selectinload(Course.students)).order_by(Course.id)).all()
    for course in courses:
        print(course.title, len(course.students))

# Output:
# ['Aman', 'Priya']
# ['Math 101']
# Math 101 2
# Physics 101 0
```

Run it and compare the output with the comments at the end. Math 101 lists both students which proves the relationship works from the course side. Removing Physics from Priya deletes only that row from enrollments and leaves the course itself untouched.

---

## 12. Production Tips & Debugging

- If a connection suddenly needs extra data plan the move to an association object as a proper migration.
- Use back_populates on both sides so the two lists stay in sync inside one session.
- Use selectinload() when an endpoint returns many rows with their related lists to avoid the N+1 query problem.
- Paginate large related lists because a popular course can have thousands of students.

> **Common mistake**
> 
> Trying to model many-to-many with a single foreign key column on one side. It works for the first record and then fails the moment one row needs to belong to two related records.

---

## 13. Summary

A many-to-many relationship uses an association table so that both sides can link to several records.

- SQLAlchemy secondary manages the association rows when you append to or remove from the relationship list.
- A composite primary key on the association table blocks duplicate pairs.
- Upgrade to an association object when the connection needs its own data.
- The next topic covers Foreign Keys directly. That is the mechanism every relationship in this module has relied on.

