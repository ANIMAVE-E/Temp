# Data Extraction Through Injection

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Web Application Risks, Output Redirection, Input Validation, Authentication, Vulnerability Management, Security Reporting |
| Lab page | [https://labex.io/labs/data-extraction-through-injection-657540](https://labex.io/labs/data-extraction-through-injection-657540) |

> In this challenge, you will confirm a SQL injection flaw, bypass an authentication gate, automate exploitation with sqlmap, and recover a protected customer record.

## Steps

1. Introduction
2. Confirm the Injection Flaw *(checked)*
3. Bypass the Authentication Gate *(checked)*
4. Automate Controlled Exploitation *(checked)*
5. Recover the Target Records *(checked)*
6. Summary

---

## 1. Introduction

Web reconnaissance identified a promising internal application surface. The next task is to determine whether the target really is injectable and whether that flaw can be used to recover protected database records in a controlled way.

This challenge does not ask you to brute-force blindly. Instead, you will confirm the SQL injection behavior, exploit a real authentication bypass, use `sqlmap` to automate the controlled extraction path, and recover a high-value customer record cleanly.

## 2. Confirm the Injection Flaw

A productive injection workflow starts with evidence that the application is actually vulnerable. Error-based clues are often the first reliable sign, because they show the backend is mishandling user input in a SQL context.

Use `curl` to trigger the error-based clue on the login page and save the response.

### Tasks

- Request the vulnerable login endpoint with malformed input.
- Save the response containing the SQL injection clue to `injection_clue.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `curl`.
- Target `http://127.0.0.1:8082/login`.
- Send the malformed input through the `user` query parameter.
- Save the full HTTP response to `~/project/injection_clue.txt`.
- The file must include `SQL syntax error`.

### Examples

The saved response will include text similar to:

```plaintext
SQL syntax error near input
```

### Hints

<details>
<summary>Hint: Break the SQL query</summary>

Add a single quote to the `user` parameter so the backend query becomes malformed.

</details>

<details>
<summary>Hint: Save the whole response</summary>

That preserves the evidence that the parameter is reaching the SQL backend unsafely.

</details>

*This step is checked by the lab.*

## 3. Bypass the Authentication Gate

Once you know the input is reaching a SQL context, the next step is to identify the payload that actually changes application behavior. In this case, the vulnerable login form can be bypassed with a classic boolean injection payload.

Use the payload to log in and save the returned cookie for later requests.

### Tasks

- Submit a SQL injection login payload to the vulnerable form.
- Save the authenticated cookie jar to `admin_cookie.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `curl`.
- Target `http://127.0.0.1:8082/login`.
- Submit the login form with a `POST` request that includes both `username` and `password`.
- Save the cookie jar to `~/project/admin_cookie.txt`.
- The file must contain an `auth` cookie.

### Examples

The saved cookie jar will include a line containing:

```plaintext
auth
```

### Hints

<details>
<summary>Hint: Use a POST request</summary>

Send the payload through the `password` field with `curl -X POST -d`.

</details>

<details>
<summary>Hint: Save the cookie jar</summary>

Use `-c` so you can reuse the authenticated session later if needed.

</details>

<details>
<summary>Hint: A redirect still means success here</summary>

If the payload works, the application redirects you to `/admin` and also writes the `auth` cookie to `admin_cookie.txt`.

</details>

*This step is checked by the lab.*

## 4. Automate Controlled Exploitation

After manual confirmation, move into controlled automation. The search endpoint is injectable, and `sqlmap` can quickly tell you which table is worth dumping.

Use `sqlmap` to enumerate the database structure and save the high-value table name.

### Tasks

- Run `sqlmap` against the injectable search endpoint.
- Identify the high-value table discovered in the database.
- Save it to `target_table.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `sqlmap`.
- Target `http://127.0.0.1:8082/search?id=1`.
- Enumerate tables before choosing the extraction target.
- Save the selected table name to `~/project/target_table.txt`.
- The file must contain only the target table name.

### Examples

The expected output is:

```plaintext
customers
```

### Hints

<details>
<summary>Hint: Enumerate tables first</summary>

Use `--tables --batch` before trying to dump data. That keeps the workflow disciplined.

</details>

<details>
<summary>Hint: Save only the chosen table name</summary>

This step is about isolating the right extraction target, not dumping the final record yet.

</details>

<details>
<summary>Hint: Pick the table that stores the records you were asked to recover</summary>

Look for the table name that clearly matches the protected customer data rather than the application login table.

</details>

*This step is checked by the lab.*

## 5. Recover the Target Records

Now that you know the right table, complete the controlled extraction. Dump the high-value table and isolate the most important recovered customer record.

### Tasks

- Use `sqlmap` to dump the `customers` table.
- Save the highest-value recovered customer email to `target_record.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `sqlmap`.
- Dump only the table identified in the previous step.
- Save the recovered high-value email to `~/project/target_record.txt`.
- The file must contain only the recovered email address.

### Examples

The output should look like:

```plaintext
ceo@examplecorp.internal
```

### Hints

<details>
<summary>Hint: Dump only the target table</summary>

Use `-T customers --dump --batch` so the extraction stays focused.

</details>

<details>
<summary>Hint: Save the high-value email only</summary>

Do not save the entire dump row if the challenge asks for the recovered target record. Extract only the email address.

</details>

<details>
<summary>Hint: Trim the dump row before saving</summary>

If your match returns a full sqlmap table row, strip everything except the email field before writing `target_record.txt`.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you moved from manual SQL injection confirmation to controlled automated extraction. You triggered an error-based clue with `curl`, used a boolean bypass payload to defeat the login gate, leveraged `sqlmap` to identify the target table, and dumped the protected customer record.

This mirrors practical injection work: confirm the flaw, prove exploitability, automate carefully, and recover only the data needed to support the assessment objective.

