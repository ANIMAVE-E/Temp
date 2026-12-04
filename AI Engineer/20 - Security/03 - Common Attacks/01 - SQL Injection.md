# SQL Injection

*AI Engineer › Security › Common Attacks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/sql-injection

Module 2 Application Security covered general habits like input validation and sanitization. This new module Common Attacks starts with SQL Injection. It is the classic attack where text typed by a user ends up being run as part of a database query. It still matters in AI apps because LLM agents now write and run SQL too.

![User input directly inserted into a database query without any real protection SQL injection letting an attacker manipulate that query into doing something dangerous unauthorized data exposed modified or deleted through the manipulated query](../images/sql-injection/1785976165017-69277395.png)

*This is exactly what SQL injection does: manipulating a database query through unsafe input to expose modify or delete data.*

---

## 1. Introduction

### 1.1 What is it?

SQL Injection is an attack where user input is pasted into the text of a SQL query. The database cannot tell which part the developer wrote and which part the user typed. So an attacker can type SQL syntax such as a quote and OR 1=1 and change what the query does. The result can be a login bypass or reading other people's data or deleting tables.

### 1.2 Why does it exist?

It exists because SQL is a language and many programs build SQL by joining strings. When a value is joined into the query text it becomes code. The fix is to send the query and the values separately so values can never become code. Sanitization from Module 2 helps but it is not the real fix here. Parameterized queries are.

### 1.3 Why should you learn it?

Injection has been in every edition of the OWASP Top 10 and SQL injection is tracked as CWE-89. It has caused some of the largest breaches on record. As an AI engineer you will also build text to SQL features where an LLM writes the query. That query is untrusted input in the same way.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form letter that blindly inserts a recipient's name wherever it appears could be tricked into producing an entirely different unintended letter if the name field secretly contained new instructions. SQL injection tricks a database query the same way through unsafe input.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's login form built its query with an f-string. An attacker typed `' OR '1'='1' --` as the username. The WHERE clause became always true and the database returned the first user who was the admin. Switching to parameterized queries closed the hole in one afternoon.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Validation and sanitization from Module 2 try to clean dangerous characters. But a name like O'Brien is valid and still contains a quote. Escaping by hand is easy to get wrong. Parameterized queries remove the problem at the root because the database receives the value as data and never parses it as SQL.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parameterized query | A query with placeholders like ? or :name whose values are sent separately from the SQL text |
| String concatenation | Building SQL by joining strings or f-strings with user input which is the root cause |
| Payload | The crafted input such as ' OR '1'='1' -- that changes the meaning of the query |
| Identifier | A table or column name which cannot be a placeholder and must come from an allowlist |
| Least privilege | Giving the app's database user only the rights it needs so a successful attack can do less |

### 3.2 Fundamental principles

Every SQL statement has two parts. The structure is the SQL the developer wrote. The values are the data that change per request. Injection happens when values are mixed into the structure. Parameterized queries keep them apart all the way to the database engine.

![Sanitization covered earlier being a general defense against dangerous input broadly compared with SQL Injection being the specific well-known attack that database query protection prevents](../images/sql-injection/1785976167264-858326252.png)

*This comparison shows exactly how SQL injection protection is a specific database-focused application of the general sanitization principle.*

### 3.3 Important components

- Placeholders in the SQL text such as ? in sqlite3 or %s in psycopg or :name in SQLAlchemy.
- A driver that sends the values separately so they are never parsed as SQL.
- Allowlists for things placeholders cannot hold such as column names in ORDER BY.
- A database user with only the permissions the app needs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An attacker submits input that contains SQL syntax such as a quote followed by OR 1=1.
> - The application builds the query.
> - If the input was joined into the SQL text the database parses it as code and the query's meaning changes.
> - If the input was passed as a parameter the database treats the whole input as one plain value and the query behaves normally.

### 4.2 Internal processing

The database parses the SQL text first and decides what the query does. Only after that are parameter values bound into the plan. This order is why parameters are safe. By the time a value arrives the structure is already fixed and the value can only be compared or stored.

![An attacker submits input deliberately crafted with malicious SQL syntax the application directly inserting that input into a database query without protection checking if the application uses parameterized queries or direct string concatenation the malicious syntax getting treated as plain data never as executable command if parameterized the malicious syntax executing as part of the real database command if concatenated](../images/sql-injection/1785976169110-924984354.png)

*This flow is exactly the practical process behind how SQL injection succeeds or fails depending on query construction.*

### 4.3 Data flow

The damage depends on what the database user is allowed to do. A read only user leaks data. A user with write rights can change or delete rows. Some databases even allow reading files or running commands from SQL. That is why parameterized queries and least privilege go together.

![Why preventing SQL injection matters for any system with a real database including a successful injection exposing modifying or deleting an entire database remaining one of the most common and damaging web application vulnerabilities overall and applying Sanitization covered earlier specifically to the database query context](../images/sql-injection/1785976171084-464491398.png)

*Recognizing these benefits together is exactly why SQL injection prevention deserves dedicated specific attention beyond general sanitization.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

User input reaches the application layer and may contain SQL syntax. The data access code uses parameterized queries so the query structure and the user data travel separately. The database treats the input strictly as data. The injection attempt fails and only the expected safe result comes back.

![User input reaching the application layer potentially containing malicious syntax parameterized queries separating the query structure from the user-supplied data the database treating user input strictly as data never as part of the command itself the injection attempt failing returning only the expected safe result](../images/sql-injection/1785976172863-331786252.png)

*This end-to-end view is exactly how parameterized queries structurally prevent SQL injection from ever succeeding.*

### 5.2 Component interaction

- The next lesson covers Command Injection where the same mistake happens with operating system shell commands.
- It applies Sanitization and Input Validation from Module 2 to the database context. Validation is still useful as a second layer.
- Later in this module Prompt Injection shows the same idea for LLMs where instructions and data are mixed in one prompt.

### 5.3 Scalability considerations

Parameterized queries add no real overhead. Most drivers and databases can reuse the parsed plan of a prepared statement which can make repeated queries faster.

### 5.4 Where it fits in production

SQL injection protection belongs in the data access layer. Every query that includes any outside value needs it. That includes values from users and also values from files or other services or an LLM.

---

## 6. Examples

### 6.1 Beginner example

A login query written the unsafe way and the safe way with Python's built in sqlite3 module. The unsafe version prints the SQL it sends so you can see the attack change the WHERE clause.

```python
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT, password_hash TEXT)")
conn.executemany(
    "INSERT INTO users (username, password_hash) VALUES (?, ?)",
    [("asha", "hash_of_asha_password"), ("ravi", "hash_of_ravi_password")],
)


def login_unsafe(username, password_hash):
    sql = f"SELECT id, username FROM users WHERE username = '{username}' AND password_hash = '{password_hash}'"
    print("SQL sent:", sql)
    return conn.execute(sql).fetchone()


def login_safe(username, password_hash):
    sql = "SELECT id, username FROM users WHERE username = ? AND password_hash = ?"
    return conn.execute(sql, (username, password_hash)).fetchone()


attack = "' OR '1'='1' --"
print("unsafe result:", login_unsafe(attack, "anything"))
print("safe result:", login_safe(attack, "anything"))
print("safe real user:", login_safe("asha", "hash_of_asha_password"))
```

```text
SQL sent: SELECT id, username FROM users WHERE username = '' OR '1'='1' --' AND password_hash = 'anything'
unsafe result: (1, 'asha')
safe result: None
safe real user: (1, 'asha')
```

The payload closes the username string and adds OR '1'='1' which is always true. The two dashes start a SQL comment so the password check is ignored. The unsafe query returns asha without any password. The safe query looks for a user literally named ' OR '1'='1' -- and finds nobody. Real apps store password hashes and compare them in code but the injection risk in the query is the same.

### 6.2 Intermediate example

Real search features need things that placeholders do not cover directly. This example uses SQLAlchemy 2.x with a LIKE pattern and an IN list and a user chosen sort column. Values go in as bound parameters. The sort column comes only from an allowlist.

```python
from sqlalchemy import create_engine, text, bindparam

engine = create_engine("sqlite+pysqlite:///:memory:")
with engine.begin() as conn:
    conn.execute(text("CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, city TEXT, price INTEGER)"))
    conn.execute(
        text("INSERT INTO products (name, city, price) VALUES (:name, :city, :price)"),
        [
            {"name": "Masala Chai Kit", "city": "Pune", "price": 299},
            {"name": "Filter Coffee Kit", "city": "Chennai", "price": 449},
            {"name": "Chai Glass Set", "city": "Pune", "price": 199},
        ],
    )

SORTABLE = {"name": "name", "price": "price"}


def search(term, cities, sort_by="price"):
    column = SORTABLE.get(sort_by)
    if column is None:
        raise ValueError(f"cannot sort by {sort_by!r}")
    stmt = text(
        f"SELECT name, city, price FROM products "
        f"WHERE name LIKE :pattern AND city IN :cities ORDER BY {column}"
    ).bindparams(bindparam("cities", expanding=True))
    with engine.connect() as conn:
        rows = conn.execute(stmt, {"pattern": f"%{term}%", "cities": cities})
        return [tuple(r) for r in rows]


print(search("Chai", ["Pune", "Chennai"]))
print(search("%' OR 1=1 --", ["Pune"]))
try:
    search("Chai", ["Pune"], sort_by="price; DROP TABLE products")
except ValueError as e:
    print("rejected:", e)
```

```text
[('Chai Glass Set', 'Pune', 199), ('Masala Chai Kit', 'Pune', 299)]
[]
rejected: cannot sort by 'price; DROP TABLE products'
```

The LIKE pattern is still a parameter so the attack text is just searched for and nothing matches. bindparam with expanding=True turns the city list into the right number of placeholders. Column names cannot be parameters so the code maps the user's choice through the SORTABLE dictionary. Anything else is rejected.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Text to SQL assistants are now common in analytics tools. A user asks a question in plain English and an LLM writes the SQL. A prompt injected or simply confused model can write DELETE or read a users table it should never touch. Teams that ship these features run the generated SQL on a read only connection with access to a few allowed tables or views only and pass user supplied values as parameters.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation guards SQL written by an LLM agent. It uses sqlite3's authorizer hook which the database calls for every action while compiling a statement. Only SELECT on the orders table is allowed. Everything else is denied before it runs.

```python
import sqlite3

ALLOWED_TABLES = {"orders"}


def read_only_guard(action, arg1, arg2, db_name, trigger):
    if action in (sqlite3.SQLITE_SELECT, sqlite3.SQLITE_FUNCTION):
        return sqlite3.SQLITE_OK
    if action == sqlite3.SQLITE_READ:
        return sqlite3.SQLITE_OK if arg1 in ALLOWED_TABLES else sqlite3.SQLITE_DENY
    return sqlite3.SQLITE_DENY


def build_db():
    conn = sqlite3.connect(":memory:")
    conn.execute("CREATE TABLE orders (id INTEGER PRIMARY KEY, city TEXT, amount INTEGER)")
    conn.execute("CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT, password_hash TEXT)")
    conn.executemany("INSERT INTO orders (city, amount) VALUES (?, ?)", [("Pune", 500), ("Delhi", 300), ("Pune", 700)])
    conn.execute("INSERT INTO users (email, password_hash) VALUES ('asha@example.in', 'x1y2z3')")
    conn.set_authorizer(read_only_guard)
    return conn


def run_llm_sql(conn, sql, params=()):
    try:
        return conn.execute(sql, params).fetchall()
    except sqlite3.Error as e:
        return f"blocked: {e}"


conn = build_db()
llm_queries = [
    ("SELECT city, SUM(amount) FROM orders GROUP BY city ORDER BY city", ()),
    ("SELECT SUM(amount) FROM orders WHERE city = ?", ("Pune",)),
    ("SELECT email, password_hash FROM users", ()),
    ("DELETE FROM orders", ()),
    ("SELECT 1; DROP TABLE orders", ()),
]
for sql, params in llm_queries:
    print(sql, "->", run_llm_sql(conn, sql, params))
```

```text
SELECT city, SUM(amount) FROM orders GROUP BY city ORDER BY city -> [('Delhi', 300), ('Pune', 1200)]
SELECT SUM(amount) FROM orders WHERE city = ? -> [(1200,)]
SELECT email, password_hash FROM users -> blocked: access to users.email is prohibited
DELETE FROM orders -> blocked: not authorized
SELECT 1; DROP TABLE orders -> blocked: You can only execute one statement at a time.
```

### 7.2 Code explanation

- read_only_guard is called by SQLite for each action during compilation. Returning SQLITE_DENY stops the statement with an error.
- SQLITE_READ arrives with the table and column name so the guard can allow only the orders table. The users table stays invisible even to a valid SELECT.
- DELETE is refused because only SELECT and READ and FUNCTION actions are allowed.
- sqlite3's execute runs one statement only so a stacked query like SELECT 1; DROP TABLE is rejected. Never use executescript for untrusted SQL.
- In PostgreSQL or MySQL you get the same effect with a separate database role that has SELECT on a few views and nothing else.

### 7.3 Best coding practices

- Use placeholders for every value. Never build SQL with f-strings or + or % formatting.
- Take table and column names only from a fixed allowlist.
- Run the app with a database user that has the minimum rights it needs.
- Treat SQL written by an LLM as untrusted. Run it read only with a row limit and a timeout.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sqlite3 and psycopg and mysql-connector all support placeholders out of the box.
- SQLAlchemy 2.x and the Django ORM use bound parameters for every value you pass to filters.
- SQLAlchemy text() still needs :name placeholders. text() with an f-string is just as unsafe as raw SQL.

### 8.2 Frameworks

Web frameworks like Django and FastAPI with SQLModel or SQLAlchemy push you toward the ORM which parameterizes by default. The danger points are raw SQL helpers such as Django's raw() and extra() or SQLAlchemy's text() when someone formats strings into them.

### 8.3 Tools

sqlmap is the standard open source tool for finding and testing SQL injection in apps you are authorized to test. Static analysis tools such as Bandit (check B608) and Semgrep flag SQL built from strings in Python code. OWASP ZAP and Burp Suite scan running web apps.

### 8.4 When to use each

Use the ORM for normal queries. Use parameterized raw SQL when you need a complex query. Use allowlists for identifiers. Use a read only role plus an authorizer or view layer for any SQL an LLM writes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Parameterized queries fully stop classic SQL injection for every value they cover.
- They cost nothing in performance and often help through plan reuse.
- Least privilege limits the damage if one query is still missed.

### 9.2 Drawbacks

- Legacy code built with string concatenation needs real effort to audit and migrate.
- Identifiers and dynamic query shapes cannot be parameterized and need allowlists.
- Stored procedures that build dynamic SQL inside the database can still be injectable.

### 9.3 Trade-offs

Parameterized queries cost almost nothing and give complete protection for values. The trade off is only in dynamic queries where you must write a little extra allowlist code.

### 9.4 Common mistakes

- Building any part of a query with f-strings or + even for numbers or for internal looking values.
- Trusting escaping functions written by hand instead of placeholders.
- Putting user input into ORDER BY or a table name without an allowlist.
- Running LLM generated SQL with the same database user the main app uses.

---

## 10. Best Practices

### 10.1 Industry standards

OWASP's SQL Injection Prevention Cheat Sheet lists prepared statements with parameterized queries as the primary defense. It adds allowlist validation for identifiers and least privilege as extra layers. Escaping user input is listed only as a last resort.

### 10.2 Optimization techniques

Use an ORM or query builder so parameterization is the default. Add a static analysis rule in CI that fails the build when SQL is built from strings.

### 10.3 Performance recommendations

Prepared statements let the database reuse a parsed plan. Some drivers cache prepared statements automatically so the safe way is often also the faster way.

---

## 11. Real Company Usage

### 11.1 OWASP Top 10

OWASP groups SQL injection under the Injection category of its Top 10 (A03 in the 2021 edition and A05 in the 2025 edition). It is also CWE-89 in MITRE's list of weakness types and it appears in the CWE Top 25 most dangerous weaknesses every year.

### 11.2 Heartland Payment Systems

In 2008 attackers used SQL injection as their entry point into Heartland Payment Systems. Card data for more than 100 million cards was stolen. The attacker Albert Gonzalez was later convicted in the United States.

### 11.3 TalkTalk

In 2015 the UK telecom company TalkTalk lost data of about 157000 customers through a SQL injection in old web pages. The UK Information Commissioner's Office fined it 400000 pounds and said the attack used a well known technique that should have been prevented.

### 11.4 MOVEit Transfer

In 2023 the Cl0p group exploited a SQL injection flaw (CVE-2023-34362) in the MOVEit Transfer file sharing product. Thousands of organisations that used it had data stolen. It shows that one injectable query in a widely used product can hit many companies at once.

### 11.5 Django and SQLAlchemy

Popular Python data layers make the safe path the default. Django's ORM and SQLAlchemy pass every filter value as a bound parameter. Their documentation warns that raw SQL helpers are safe only when you use placeholders.

### 11.6 Text to SQL assistants

LLM features that turn questions into SQL are common in analytics tools. The usual safe design runs the generated query on a read only connection against approved views with a row limit and a statement timeout. The model is treated like an untrusted user.

### 11.7 Production architecture

A typical production setup uses an ORM with bound parameters in the app. Static analysis runs in CI. The app connects with a least privilege database role. Any LLM written SQL runs through a separate read only role.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small product search API with FastAPI and SQLite that lets users search by name and sort by a chosen column. Then add a question box where an LLM style function writes SQL and make that path safe too.

### 12.2 Step-by-step implementation

1. Write a vulnerable version of the search query using an f-string.
2. Break it with a payload such as %' OR 1=1 -- and record what leaks.
3. Rewrite it with placeholders and an allowlist for the sort column.
4. Add a read only authorizer like the one in section 7 for generated SQL.
5. Write tests that send each payload and assert the results stay safe.

### 12.3 Production-ready approach

A production ready approach uses parameterized queries everywhere through an ORM. It uses allowlists for identifiers and a least privilege database user. It adds a CI rule that blocks string built SQL and a separate read only role for any LLM written query.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is one overlooked query that still uses string formatting. Another is a sort or filter field passed straight into ORDER BY. A third is a helper that accepts a raw SQL fragment and gets reused with user input later.

### 13.2 Debugging techniques

Search the codebase for execute calls whose first argument is an f-string or uses + or % or format. Tools like Bandit and Semgrep do this automatically. For a running app use sqlmap in a test environment you are authorized to test.

### 13.3 Monitoring

Watch database error rates and slow query logs for syntax errors caused by stray quotes. A burst of SQL syntax errors from one client is a classic sign of someone probing for injection.

### 13.4 Logging

Log the query template and the caller but not the full bound values when they may hold personal data. Log rejected LLM generated SQL so you can see what the model tried.

### 13.5 Security

SQL Injection connects to Input Validation and Sanitization from Module 2 and to Prompt Injection later in this module. Least privilege database users connect to Authorization from Module 1.

### 13.6 Cost optimization

Fixing injection is cheap. A breach costs incident response and legal and regulatory work and lost trust. In India the Digital Personal Data Protection Act 2023 allows penalties of up to 250 crore rupees for failing to take reasonable security safeguards.

---

## 14. Summary

### 14.1 Key takeaways

- SQL Injection happens when user input is joined into SQL text and parsed as code.
- Parameterized queries keep values separate from the query structure and stop it.
- Identifiers need allowlists and the database user needs least privilege.
- SQL written by an LLM is untrusted and should run read only.

### 14.2 Important points to remember

- Never build SQL with f-strings or string joining.
- Use the ORM or placeholders and audit raw SQL in CI.
- The next lesson covers Command Injection where the same mistake happens with shell commands.

### 14.3 Quick revision

SQL Injection lets an attacker change a database query by typing SQL into an input. Parameterized queries stop it and allowlists plus least privilege cover the rest. The next lesson covers Command Injection where unsafe input reaches the operating system shell.

