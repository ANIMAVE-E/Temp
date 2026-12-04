# Database Compromise Mission

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Web Application Risks, Output Redirection, Input Validation, Authentication, Remediation Validation, Security Reporting |
| Lab page | [https://labex.io/labs/linux-database-compromise-mission-656153](https://labex.io/labs/linux-database-compromise-mission-656153) |

> In this challenge, you act as a security auditor assessing a vulnerable e-commerce platform. You will manually exploit SQL injection to bypass authentication, discover a secondary flaw, and use sqlmap to exfiltrate the database.

## Steps

1. Introduction
2. Bypass Authentication *(checked)*
3. Locate Secondary Injection *(checked)*
4. Automate the Exploit *(checked)*
5. Exfiltrate Customer Data *(checked)*
6. Summary

---

## 1. Introduction

You are a newly hired penetration tester for a cybersecurity consulting firm. Your first major assignment is to audit a legacy e-commerce application before it undergoes a massive architecture upgrade. The development team insists that the internal application is secure because it is not exposed to the public internet, but your job is to prove that internal threats and legacy code can lead to catastrophic data breaches.

The application is currently running locally on your testing environment. Your mission is to simulate a malicious actor: you must first find a way to bypass the administrator login portal without knowing the password. Once inside, you need to locate a secondary vulnerability in the product search feature. Finally, to demonstrate the critical impact of these flaws, you will use automated tools to completely exfiltrate the highly sensitive customer database.

Are you ready to uncover the hidden vulnerabilities and secure the system before real attackers do?

## 2. Bypass Authentication

Your first objective is to gain administrative access to the e-commerce platform. The application's login endpoint is located at `http://localhost:5000/login` and accepts `POST` requests with `username` and `password` parameters.

The developers constructed the database query by directly concatenating user input, which is a classic security anti-pattern. You need to craft a malicious payload that manipulates the SQL logic to always evaluate to true, effectively bypassing the password check.

### Tasks

- Send a crafted `POST` request to `http://localhost:5000/login` with `curl`.
- Place your SQL injection payload in the `username` parameter so the login succeeds without the real password.
- Redirect the successful HTTP response into `~/project/login_bypass.txt`.

### Requirements

- You must operate within the `~/project` directory.
- The request must target `http://localhost:5000/login`.
- The request must send both `username` and `password` form parameters.
- The output file must be exactly named `login_bypass.txt`.
- Use the `curl` command to interact with the web application.
- `login_bypass.txt` must contain the successful login response, not the payload itself or terminal notes.

### Examples

If you send normal, incorrect credentials, the server responds with:

```plaintext
Invalid credentials.
```

If your injection is successful, the server will respond with the same welcome message a real administrator would receive. Redirect that full response into your text file so you preserve the proof of access.

### Hints

<details>
<summary>Hint: Understanding the Query</summary>

The backend query likely looks something like this: `SELECT * FROM users WHERE username='[YOUR_INPUT]' AND password='[YOUR_PASSWORD]'`. Think about how you can make the `username` condition always true and ignore the password check entirely.
  
</details>

<details>
<summary>Hint: SQL Comments</summary>

You need two ideas working together: a condition in the `username` field that evaluates as true, and a SQL comment marker that prevents the original password check from being enforced. Build the payload yourself instead of copying a finished string.
  
</details>

*This step is checked by the lab.*

## 3. Locate Secondary Injection

Now that you have proven the login portal is vulnerable, you need to dig deeper. The application has a product search feature located at `http://localhost:5000/search?q=`.

Often, developers might secure the login page but forget to sanitize inputs on less critical features like search bars. Your task is to probe this endpoint to see if it is also vulnerable to SQL injection. The easiest way to test for this manually is to input characters that break SQL syntax and observe if the application returns a database error.

### Tasks

- Send a `GET` request to the `/search` endpoint using `curl`.
- Append a special character to the `q` parameter that is known to break SQL syntax.
- Save the raw server response to `~/project/search_error.txt`.

### Requirements

- You must operate within the `~/project` directory.
- The request must target `http://localhost:5000/search`.
- The request must include the `q` parameter in the URL.
- The output file must be exactly named `search_error.txt`.
- The file must contain the database error message indicating a syntax issue.

### Examples

A normal request like `curl "http://localhost:5000/search?q=1"` will return information about the product.

Your goal is to trigger an error that looks something like this (and save it to the file):

```plaintext
Error: unrecognized token: "'"
```

### Hints

<details>
<summary>Hint: Breaking Syntax</summary>

Strings in SQL are typically enclosed in single quotes (`'`). If you pass an unescaped single quote in your search query, it will prematurely close the string in the backend query and cause a syntax error.
  
</details>

<details>
<summary>Hint: URL Formatting</summary>

When using `curl` with URLs containing special characters like `?` or `'`, make sure to wrap the entire URL in double quotes to prevent the terminal from misinterpreting them.
  
</details>

*This step is checked by the lab.*

## 4. Automate the Exploit

Manually extracting data through SQL injection can be incredibly tedious, especially if the application doesn't directly display the data you want. Professional penetration testers use automated tools to speed up this process.

You will use `sqlmap`, a powerful open-source penetration testing tool that automates the process of detecting and exploiting SQL injection flaws. Your objective is to use `sqlmap` against the vulnerable search endpoint to enumerate all the tables present in the database.

### Tasks

- Use the `sqlmap` command-line tool to target the `http://localhost:5000/search?q=1` URL.
- Instruct `sqlmap` to automatically discover and list the database tables.
- Save the full `sqlmap` command output to `~/project/tables.txt`.

### Requirements

- You must operate within the `~/project` directory.
- Target the URL `http://localhost:5000/search?q=1`.
- Use the `--batch` flag with `sqlmap` to run it non-interactively (it will automatically choose default answers for prompts).
- Because `sqlmap` might incorrectly guess the database type, explicitly specify it using the `--dbms=sqlite` flag.
- To ensure previous failed attempts don't affect your scan, include the `--flush-session` flag.
- The output file must be exactly named `tables.txt`.

### Examples

The final `tables.txt` file should contain the output from `sqlmap`, which will include a section listing the discovered tables, similar to:

```plaintext
...
[3 tables]
+-----------+
| customers |
| products  |
| users     |
+-----------+
...
```

### Hints

<details>
<summary>Hint: sqlmap Flags</summary>

You can specify the target URL in `sqlmap` using the `-u` flag. To enumerate tables, look for a flag that sounds like `--tables`.
  
</details>

<details>
<summary>Hint: Redirecting Output</summary>

Remember that you can redirect the output of any command line tool into a file using the `>` operator.
  
</details>

*This step is checked by the lab.*

## 5. Exfiltrate Customer Data

You have successfully identified the database structure and noticed a highly sensitive table named `customers`. The final step in your security audit is to demonstrate the severity of the vulnerability by exfiltrating the data contained within this table.

Using `sqlmap`, you will target the specific table you discovered and dump its entire contents. This proves to the development team that an attacker could easily steal credit card numbers and personal information.

### Tasks

- Use `sqlmap` to target the `http://localhost:5000/search?q=1` URL again.
- Instruct `sqlmap` to dump the contents of the `customers` table.
- Save the full `sqlmap` dump output to `~/project/customer_data.txt`.

### Requirements

- You must operate within the `~/project` directory.
- Target the URL `http://localhost:5000/search?q=1`.
- Use the `--batch` flag to run `sqlmap` non-interactively.
- Use the `--dbms=sqlite` flag to correctly target the backend database.
- Target the `customers` table specifically.
- The output file must be exactly named `customer_data.txt`.

### Examples

The `customer_data.txt` file should contain the dumped records, looking something like this:

```plaintext
...
+----+-------------+-------------------+---------------------+
| id | name        | email             | credit_card         |
+----+-------------+-------------------+---------------------+
| 1  | Alice Smith | alice@example.com | 4532-1111-2222-3333 |
| 2  | Bob Jones   | bob@example.com   | 4532-4444-5555-6666 |
+----+-------------+-------------------+---------------------+
...
```

### Hints

<details>
<summary>Hint: Targeting Specific Tables</summary>

In `sqlmap`, you can specify a particular table using the `-T` flag followed by the table name. To extract the data, use the `--dump` flag.
  
</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the Database Compromise Mission.

In this challenge, you stepped into the shoes of a penetration tester and demonstrated the critical dangers of SQL injection. You manually bypassed authentication controls, discovered secondary vulnerabilities by breaking SQL syntax, and utilized automated tools to fully enumerate and exfiltrate sensitive database tables. This highlights the vital importance of secure coding practices and proper input sanitization.

