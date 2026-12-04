# Web App Takeover Challenge

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Web Application Risks, Password Security, Authentication, Shell Loops, File Viewing, Authorization, Access Control Models, Input Validation, API Security, Privileged Access, Remediation Validation, Security Reporting, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-web-app-takeover-challenge-656158](https://labex.io/labs/linux-web-app-takeover-challenge-656158) |

> In this challenge, you will achieve total compromise of an internal web portal. You will brute-force a login, discover an IDOR vulnerability to escalate privileges, and deploy a Stored XSS payload to permanently hijack the application.

## Steps

1. Introduction
2. Brute-Force Login Portal *(checked)*
3. Exploit IDOR to Access Admin *(checked)*
4. Inject Stored XSS Payload *(checked)*
5. Verify Complete Compromise *(checked)*
6. Summary

---

## 1. Introduction

You are an elite security researcher who has been authorized to perform a penetration test on a newly deployed internal web portal for a target organization. The development team claims their custom-built application is secure because it is "hidden" on the internal network and uses custom authentication.

Your mission is to prove them wrong by chaining together multiple web vulnerabilities. You will start with zero access, brute-force your way into a low-level employee account, exploit an Insecure Direct Object Reference (IDOR) vulnerability to steal an administrator's session token, and finally, plant a Stored Cross-Site Scripting (XSS) payload to demonstrate a complete system takeover.

The target application is running locally on `http://127.0.0.1:5000`. Are you ready to compromise the portal?

## 2. Brute-Force Login Portal

Your first objective is to gain initial access to the internal portal. Reconnaissance has revealed a login endpoint at `http://127.0.0.1:5000/login`. The endpoint accepts `POST` requests with a JSON payload containing `username` and `password` fields.

You also discovered that a low-level user named `employee` exists in the system. A custom wordlist has been prepared for you at `~/project/wordlist.txt`. You need to use this wordlist to brute-force the employee's password.

### Tasks

- Submit repeated login requests to `http://127.0.0.1:5000/login` for the username `employee`.
- Read candidate passwords from `~/project/wordlist.txt` until you find the one that produces a successful login response.
- Save only the recovered password to `~/project/step1_password.txt`.

### Requirements

- Work in the `~/project` directory.
- The target URL is `http://127.0.0.1:5000/login`.
- The request must be a `POST` method with the header `Content-Type: application/json`.
- The JSON payload format is `{"username": "employee", "password": "<word>"}`.
- Use the provided wordlist file `~/project/wordlist.txt` as the password source.
- Save only the correct password string into `~/project/step1_password.txt`.

### Examples

If the correct password was `qwerty`, your `step1_password.txt` should contain exactly:

```plaintext
qwerty
```

### Hints

<details>
<summary>Hint: Automating the Brute-Force</summary>

You do not need a separate script file. A shell loop that reads one candidate at a time from the wordlist is enough, as long as each iteration sends a fresh login request and checks the response for success.

</details>

<details>
<summary>Hint: Formatting the curl request</summary>

To send JSON data with `curl`, combine `-X POST`, a `Content-Type: application/json` header, and `-d` for the body. The only tricky part is quoting the shell variable correctly inside the JSON string.

</details>

*This step is checked by the lab.*

## 3. Exploit IDOR to Access Admin

Now that you have valid credentials, you can explore the application further. The login response indicated that the employee's user ID is `2`.

By interacting with the application, you discover a profile endpoint at `http://127.0.0.1:5000/profile?id=2`. This endpoint returns the user's profile information, including their secret session token.

The application appears to suffer from an Insecure Direct Object Reference (IDOR) vulnerability. It does not properly verify if the currently logged-in user is authorized to view the requested profile ID.

### Tasks

- Request the administrator's profile from `http://127.0.0.1:5000/profile` by changing the numeric `id` parameter.
- Read the JSON response and extract the administrator's token value.
- Save only that token value to `~/project/admin_token.txt`.

### Requirements

- Work in the `~/project` directory.
- Send a `GET` request to the profile endpoint with the administrator's user ID.
- Target the profile application on `127.0.0.1:5000`.
- The request must retrieve the administrator profile, not the employee profile.
- Save only the token string into `~/project/admin_token.txt`.

### Examples

If the admin token was `adm_secret_999`, your `admin_token.txt` should contain exactly:

```plaintext
adm_secret_999
```

### Hints

<details>
<summary>Hint: Finding the Admin ID</summary>

If the employee's ID is `2`, and the administrator was the first user created in the system, what number should you use for the `id` parameter in the URL?
</details>

<details>
<summary>Hint: Fetching the Profile</summary>

Request the profile endpoint directly with the administrator's numeric ID and inspect the JSON response carefully. You only need the value of the `token` field, not the whole document.
</details>

*This step is checked by the lab.*

## 4. Inject Stored XSS Payload

With the administrator's token in your possession, you now have full administrative privileges over the portal.

The portal features a global announcement board located at `http://127.0.0.1:5000/api/announcement`. Administrators can update this announcement by sending a `POST` request to the endpoint. The request requires the admin token to be passed in a custom header named `X-Token`, and the new announcement text must be provided in a JSON payload under the `text` key.

To ensure permanent compromise of the application, you decide to inject a malicious JavaScript payload into the announcement board. Whenever any user (including other admins) views the announcement, your script will execute.

### Tasks

- Use the token saved in `admin_token.txt` to authenticate to the announcement API as an administrator.
- Send a `POST` request to `http://127.0.0.1:5000/api/announcement`.
- Set the `text` field to the exact stored XSS payload `<script>alert('Takeover')</script>`.

### Requirements

- Work in the `~/project` directory.
- The target URL is `http://127.0.0.1:5000/api/announcement`.
- The request must be a `POST` method.
- You must include the header `X-Token: <admin_token>`.
- You must include the header `Content-Type: application/json`.
- The JSON payload format is `{"text": "<script>alert('Takeover')</script>"}`.
- The request must update the stored announcement content, not print the payload locally only.

### Examples

A successful update means a later `GET` request to the announcement endpoint will return content containing:

```html
<script>alert('Takeover')</script>
```

### Hints

<details>
<summary>Hint: Constructing the POST Request</summary>

You need to combine multiple headers in your `curl` command. Use multiple `-H` flags to include both the Content-Type and the custom X-Token header.
</details>

<details>
<summary>Hint: The curl command structure</summary>

Build the request in pieces: one header for `Content-Type`, one header for `X-Token`, and a JSON body whose `text` value is the exact stored XSS payload from the task. Pay attention to shell quoting so the payload reaches the server unchanged.
</details>

*This step is checked by the lab.*

## 5. Verify Complete Compromise

The Stored XSS payload has been successfully planted in the database. The final step of your penetration test is to verify that the system registers the compromise.

The development team has a hidden endpoint at `http://127.0.0.1:5000/verify_takeover` that simulates an administrator viewing the announcement board. If the board contains your specific XSS payload, the system will consider itself compromised and return a secret flag.

### Tasks

- Trigger the verification endpoint to confirm the takeover.
- Extract the secret flag from the response.
- Save the flag as plain text into a file named `flag.txt` in your `~/project` directory.

### Requirements

- Work in the `~/project` directory.
- Send a `GET` request to `http://127.0.0.1:5000/verify_takeover`.
- Save the raw response or extract the flag from that response before writing the answer file.
- Save the exact flag string (e.g., `FLAG{...}`) into `~/project/flag.txt`.

### Examples

If the returned JSON is `{"flag": "FLAG{example_flag}"}`, your `flag.txt` should contain exactly:

```plaintext
FLAG{example_flag}
```

### Hints

<details>
<summary>Hint: Retrieving the Flag</summary>

Simply use `curl` to send a GET request to the verification endpoint. If your XSS payload from the previous step was correct, the flag will be revealed in the JSON response.
</details>

<details>
<summary>Hint: Parsing and Saving</summary>

You can manually copy the flag from the JSON output and use `echo "FLAG{...}" > ~/project/flag.txt`, or use command-line tools like `grep` or `awk` to extract it automatically.
</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the Web App Takeover Challenge.

In this scenario, you demonstrated how seemingly minor vulnerabilities can be chained together to achieve a devastating impact. You started by brute-forcing weak credentials to gain a foothold. From there, you identified an Insecure Direct Object Reference (IDOR) vulnerability, allowing you to escalate your privileges horizontally and vertically to an administrator account. Finally, you leveraged your new administrative access to inject a Stored Cross-Site Scripting (XSS) payload, ensuring persistent compromise of the application.

This challenge highlights the critical importance of implementing strong password policies, enforcing strict access controls and authorization checks on all API endpoints, and properly sanitizing user input to prevent script injection. Keep practicing these techniques to sharpen your offensive security skills!

