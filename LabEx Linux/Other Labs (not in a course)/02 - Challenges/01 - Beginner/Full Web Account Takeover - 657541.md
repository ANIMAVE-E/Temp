# Full Web Account Takeover

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Web Application Risks, Privileged Access, Authentication, Password Security, Authorization, Access Control Models, Input Validation, Security Reporting, File Viewing |
| Lab page | [https://labex.io/labs/full-web-account-takeover-657541](https://labex.io/labs/full-web-account-takeover-657541) |

> In this challenge, you will chain weak authentication, broken authorization, and a server-side template flaw to recover the final administrative secret.

## Steps

1. Introduction
2. Break the Initial Authentication *(checked)*
3. Escalate Through Authorization Weakness *(checked)*
4. Exploit the Final Web Vulnerability *(checked)*
5. Capture the Administrative Secret *(checked)*
6. Summary

---

## 1. Introduction

Not every web compromise comes from a single severe bug. Often, real application takeovers happen because several weaker issues combine into one practical attack path.

In this challenge, you will chain a weak low-privilege login, a broken access-control flaw, and a final server-side template injection issue to recover an administrative secret from a live lab application.

## 2. Break the Initial Authentication

The first foothold is a weak but valid low-privilege login. Before you can abuse authorization or template flaws, you need a real authenticated session.

The supplied low-privilege account has username `intern` and password `Winter2024`. Use these credentials for the initial login.

### Tasks

- Log in to the lab application on `http://127.0.0.1:8083` with the low-privilege account provided by the challenge.
- Save the authenticated cookie jar created by that login request to `~/project/initial_creds.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `curl`.
- Target the lab application on `127.0.0.1:8083`.
- Submit the login form with a `POST` request that includes both `username` and `password`.
- The login request must create a reusable authenticated session, not just print the response body.
- Save the cookie jar to `~/project/initial_creds.txt`.
- The file must contain a session cookie named `sid`.

### Examples

The cookie jar will include a line containing:

```plaintext
sid
```

### Hints

<details>
<summary>Hint: Use the low-privilege credential pair</summary>

Use the credential pair supplied above to obtain a session cookie before you attempt any authorization bypass.

</details>

<details>
<summary>Hint: Save the cookie jar</summary>

Use `-c` so you can reuse the authenticated session in later steps.

</details>

<details>
<summary>Hint: The file stores a session cookie, not the username</summary>

After the login request succeeds, `initial_creds.txt` should contain the `sid` cookie in cookie-jar format.

</details>

*This step is checked by the lab.*

## 3. Escalate Through Authorization Weakness

Once authenticated, the next weakness is broken access control. By changing the object reference, the low-privilege account can read an administrator profile and recover the promotion token embedded there.

### Tasks

- Reuse the authenticated session stored in `initial_creds.txt` to request the administrator profile.
- Extract the exposed promotion token from that profile response.
- Save only the token value to `~/project/idor_clue.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `curl` with your saved session cookie.
- Request the administrator profile, not the low-privilege user's own profile.
- Save the result to `~/project/idor_clue.txt`.
- Extract only the token value from the profile response.
- The file must contain `promote-me`.

### Examples

The output should look like:

```plaintext
promote-me
```

### Hints

<details>
<summary>Hint: Compare profile identifiers</summary>

Compare the identifier of the account you control with the identifier pattern used by the application. The administrator profile uses a smaller numeric ID, so try the most likely privileged object reference first.

</details>

<details>
<summary>Hint: Save the token value only</summary>

You want the reusable privilege-escalation token, not the full profile response.

</details>

<details>
<summary>Hint: Extract only the right side of the line</summary>

The response includes a key-value pair for the promotion clue. Save only the reusable token value, not the parameter name or the rest of the response body.

</details>

*This step is checked by the lab.*

## 4. Exploit the Final Web Vulnerability

The last technical step is to abuse a server-side template injection issue available only after privilege escalation. First, upgrade the session with the exposed token, then use a simple template payload to recover the administrative secret.

### Tasks

- Upgrade the existing session by calling the promotion endpoint with the token saved in `idor_clue.txt`.
- Send a request to the vulnerable template endpoint that causes the server to render the administrative secret.
- Save only the recovered secret value to `~/project/admin_secret.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `curl` with your saved session cookie.
- Reuse the same authenticated session after it has been upgraded.
- Call the promotion endpoint before requesting the admin-only template endpoint.
- Save the rendered result to `~/project/admin_secret.txt`.
- The file must contain only the recovered secret value.
- The file must contain `ADMIN-ROOT-ACCESS-KEY`.

### Examples

The output should look like:

```plaintext
ADMIN-ROOT-ACCESS-KEY
```

### Hints

<details>
<summary>Hint: Upgrade the session first</summary>

Call `/support/promote?token=...` before you try to access the admin-only template endpoint.

</details>

<details>
<summary>Hint: Render the secret directly</summary>

Use a minimal template expression that asks the server to render the secret variable itself. If your shell interferes with curly braces, encode the payload before sending it.

</details>

<details>
<summary>Hint: Save only the rendered secret</summary>

The final file should contain only the secret value returned by the vulnerable template endpoint, with no labels or extra explanation text.

</details>

*This step is checked by the lab.*

## 5. Capture the Administrative Secret

The final handoff should explain the whole takeover path cleanly. Another tester should be able to read one file and understand how the weak login, authorization flaw, and final template issue combined into the compromise.

### Tasks

- Create `takeover_summary.txt`.
- Include the low-privilege foothold.
- Include the authorization token clue.
- Include the final administrative secret.

### Requirements

- Work in the `~/project` directory.
- Build the summary from `initial_creds.txt`, `idor_clue.txt`, and `admin_secret.txt`.
- Save the file as `~/project/takeover_summary.txt`.
- The file must include `sid`.
- The file must include `promote-me`.
- The file must include `ADMIN-ROOT-ACCESS-KEY`.

### Examples

A valid summary could look like:

```plaintext
Session: sid cookie captured
Authorization Clue: promote-me
Administrative Secret: ADMIN-ROOT-ACCESS-KEY
```

### Hints

<details>
<summary>Hint: Reuse your existing artifacts</summary>

You already captured the session cookie jar, the authorization token, and the final secret. Build the summary from those artifacts.

</details>

<details>
<summary>Hint: Keep the summary compact</summary>

This file should explain the chain clearly without becoming a long report.

</details>

<details>
<summary>Hint: Keep the summary structured</summary>

Use short labels so another tester can immediately see the session foothold, the authorization clue, and the final secret.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you chained three web weaknesses into one practical compromise path. You obtained a real low-privilege session, abused an IDOR to recover a privilege-escalation token, upgraded the session, and exploited a server-side template flaw to recover the final administrative secret.

This reflects how real web account takeovers often work: individually moderate weaknesses become severe when they can be chained cleanly.

