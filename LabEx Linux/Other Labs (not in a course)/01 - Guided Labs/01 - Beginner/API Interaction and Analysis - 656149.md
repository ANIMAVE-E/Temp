# API Interaction and Analysis

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | API Security, Authorization, Attack Surface, Authentication, Output Redirection, Command Pipelines, Text Field Extraction, Secure Coding |
| Lab page | [https://labex.io/labs/linux-api-interaction-and-analysis-656149](https://labex.io/labs/linux-api-interaction-and-analysis-656149) |

> In this lab, you will focus on modern web applications powered by REST APIs. You will manually authenticate to an API endpoint, interact with different HTTP methods (PUT, DELETE), and parse complex JSON responses using command-line tools like `jq` to test for authorization flaws.

## Steps

1. Introduction
2. Identify API Endpoints *(checked)*
3. Authenticate to the API *(checked)*
4. Parse JSON Responses with jq *(checked)*
5. Test API Endpoint Methods (PUT/DELETE) *(checked)*
6. Summary

---

## 1. Introduction

In modern web development and cybersecurity, interacting with REST (Representational State Transfer) APIs is a fundamental skill. APIs allow different software systems to communicate with each other over HTTP, typically exchanging data in JSON (JavaScript Object Notation) format.

For security work, APIs matter because much of the application's real logic now lives in machine-to-machine endpoints rather than only in rendered HTML pages. If you can understand the API, you can often understand the application faster.

In this lab, you will learn how to manually interact with a local API server using command-line tools. You will start by identifying available API endpoints, authenticating to receive an access token, and using that token to access protected resources. You will also learn how to parse complex JSON responses using `jq` and test various HTTP methods like `PUT` and `DELETE` to modify data on the server.

A local API server has been pre-configured and is running in the background on port `8080` for you to practice these techniques safely.

## 2. Identify API Endpoints

In this step, you will learn how to identify and interact with basic API endpoints using the `curl` command. `curl` is a powerful command-line tool used to transfer data to or from a server using various network protocols, including HTTP.

An API endpoint is a specific URL where an API can be accessed. Our local server is running on `127.0.0.1` (localhost) at port `8080`.

Let's start by making a simple `GET` request to the `/api/v1/info` endpoint to see what the API offers. A `GET` request is the default method used by `curl` to retrieve data from a server.

Endpoint discovery is the API equivalent of directory enumeration. Before testing authorization or business logic, you need to know which resources and actions the application exposes.

Run the following command in your terminal:

```bash
curl http://127.0.0.1:8080/api/v1/info
```

You should see a JSON response similar to this:

```json
{
  "description": "User Management API",
  "endpoints": ["/api/v1/info", "/api/v1/login", "/api/v1/users"],
  "version": "1.0"
}
```

This response tells us that the API is a "User Management API" and provides a list of available endpoints. We can see there is a `/api/v1/login` endpoint for authentication and a `/api/v1/users` endpoint for managing users.

To make the output easier to read, you can append a newline character by using the `echo` command right after `curl`, or we will learn a better way to format JSON in the upcoming steps.

*This step is checked by the lab.*

## 3. Authenticate to the API

In this step, you will authenticate to the API to receive an access token. Many APIs require authentication to ensure that only authorized users can access sensitive data.

It helps to separate authentication from authorization here. Authentication proves who you are. Authorization decides what you are allowed to do after that proof is accepted.

From the previous step, we identified the `/api/v1/login` endpoint. To log in, we need to send our credentials (username and password) to the server. This is typically done using an HTTP `POST` request, which is used to send data to a server to create or update a resource.

We will use `curl` with a few additional flags:

- `-X POST`: Specifies that we want to use the POST method.
- `-H "Content-Type: application/json"`: Tells the server that the data we are sending is in JSON format.
- `-d '...'`: Specifies the actual data (payload) we are sending.

For this lab, the valid credentials are username `admin` and password `password123`.

Execute the following command to authenticate and save the response to a file named `token.txt`:

```bash
curl -X POST \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "password123"}' \
  http://127.0.0.1:8080/api/v1/login > token.txt
```

Now, let's view the contents of the `token.txt` file to see the server's response:

```bash
cat token.txt
```

You should see an output containing your authentication token:

```json
{ "message": "Authentication successful", "token": "secret-token-123" }
```

The `secret-token-123` is your Bearer token. You will need to include this token in the headers of your future requests to prove your identity to the server and access protected endpoints.

*This step is checked by the lab.*

## 4. Parse JSON Responses with jq

In this step, you will use `jq`, a lightweight and flexible command-line JSON processor. When interacting with APIs, responses can be large and difficult to read. `jq` helps format (pretty-print) and extract specific data from JSON outputs.

JSON parsing is not just for convenience. Once responses are structured, they can be filtered, compared, and scripted much more reliably than raw text.

First, let's try to access the protected `/api/v1/users` endpoint using the token we received in the previous step. We will pass the token using the `Authorization` header. We will also use the `-s` (silent) flag with `curl` to hide the progress meter, and pipe (`|`) the output to `jq '.'` to format it nicely.

Run the following command:

```bash
curl -s -H "Authorization: Bearer secret-token-123" http://127.0.0.1:8080/api/v1/users | jq '.'
```

You should see a beautifully formatted JSON response containing a list of users:

```json
{
  "count": 3,
  "users": [
    {
      "id": 1,
      "name": "Alice",
      "role": "admin"
    },
    {
      "id": 2,
      "name": "Bob",
      "role": "user"
    },
    {
      "id": 3,
      "name": "Charlie",
      "role": "user"
    }
  ]
}
```

Now, imagine you only want to extract the names of all users from this response. `jq` allows you to filter the JSON structure. The filter `.users[].name` tells `jq` to go into the `users` array, iterate through each object (`[]`), and extract the `name` field.

Execute the following command to extract the names and save them to a file called `users.txt`:

```bash
curl -s -H "Authorization: Bearer secret-token-123" http://127.0.0.1:8080/api/v1/users | jq -r '.users[].name' > users.txt
```

Note: The `-r` flag in `jq` stands for "raw output", which removes the quotation marks around the extracted strings.

Check the contents of the file to verify the extraction:

```bash
cat users.txt
```

You should see:

```plaintext
Alice
Bob
Charlie
```

*This step is checked by the lab.*

## 5. Test API Endpoint Methods (PUT/DELETE)

In this final step, you will test different HTTP methods to modify data on the server. While `GET` retrieves data and `POST` creates data, `PUT` is typically used to update existing resources, and `DELETE` is used to remove them.

Let's say we want to promote the user "Bob" (who has ID 2) to an admin role. We can use a `PUT` request to the `/api/v1/users/2` endpoint. We must include our authorization token and the new data in JSON format.

Run the following command to update Bob's role:

```bash
curl -X PUT \
  -H "Authorization: Bearer secret-token-123" \
  -H "Content-Type: application/json" \
  -d '{"role": "admin"}' \
  http://127.0.0.1:8080/api/v1/users/2 | jq '.'
```

The server will respond with the updated user object:

```json
{
  "message": "User 2 updated",
  "user": {
    "id": 2,
    "name": "Bob",
    "role": "admin"
  }
}
```

Next, let's test the `DELETE` method. Suppose the user "Charlie" (ID 3) needs to be removed from the system. We can send a `DELETE` request to the `/api/v1/users/3` endpoint. Notice that we don't need to send a JSON payload (`-d`) for a DELETE request, but we still need our authorization token.

Execute the following command to delete user 3:

```bash
curl -X DELETE \
  -H "Authorization: Bearer secret-token-123" \
  http://127.0.0.1:8080/api/v1/users/3 | jq '.'
```

You should receive a confirmation message:

```json
{
  "message": "User 3 deleted"
}
```

To verify that the changes took effect, you can retrieve the user list one more time:

```bash
curl -s -H "Authorization: Bearer secret-token-123" http://127.0.0.1:8080/api/v1/users | jq '.'
```

You will notice that Bob's role is now "admin" and Charlie is no longer in the list. Testing these methods is crucial for understanding how an application manages state and for identifying potential authorization flaws (e.g., checking if a regular user token can delete other users).

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the API Interaction and Analysis lab.

In this lab, you learned how to:

- Use `curl` to identify and interact with basic API endpoints.
- Perform manual authentication using HTTP `POST` requests to obtain a Bearer token.
- Pass authorization headers to access protected API resources.
- Use `jq` to format and extract specific data from complex JSON responses.
- Utilize HTTP `PUT` and `DELETE` methods to modify and remove data on the server.

These fundamental skills are essential for interacting with modern web applications, automating tasks, and performing security assessments on REST APIs.

