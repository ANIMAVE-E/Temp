# What is an API?

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/what-is-an-api

Every app you open, every button you click something is talking to something else behind the scenes. That "**something**" is an API. Let's break it down from scratch.

## 1. What is an API?

![Every API follows the same pattern, defined input in, predictable output back](../images/what-is-an-api/1785274925461-208053268.png)

API stands for Application Programming Interface**. The simplest way to think about it: an API is a defined way for two pieces of software to talk to each other.

One side says "**here's what you can send me**" the other side sends it and gets a predictable result back.

> **Note**
> 
> **Think** of it like a power socket. You don’t need to know how electricity is made you just plug in and use it. The socket is like an API: a simple interface that hides all the complexity behind it.

The pattern is always the same:

**defined input → predictable output**. Whether it's a network request or a function call, the concept is identical.

#### 

#### Real-world examples

- Google Maps API: **Send two locations → get route, distance, and travel time.

![Google Maps API takes two locations and returns route, distance, and travel time](../images/what-is-an-api/1785274926950-861580396.png)

- Razorpay Payment API: **Send payment details → get success or failure.

![Razorpay Payment API takes payment details and returns success or failure](../images/what-is-an-api/1785396018497-926406350.png)

- Python `list.sort()`**

Give an unsorted list → get a sorted list.

Even built-in functions act like APIs.

![Even a built-in function like sort acts like an API, defined input, predictable output](../images/what-is-an-api/1785274930209-801950703.png)

---

## 2. The request-response model

Every API call follows this loop. Your app sends a **request**. The server processes it and sends back a **response** usually JSON.

- Your App (Client) MC creates and sends a request (e.g., login, fetch data)
- Request goes to API Layer
- **API Layer**: Validates request (auth, input checks) Converts request into standard format (JSON/REST)Applies rules
- API forwards the request to Server
- **Server**: Executes business logic Interacts with database if needed Processes the request
- Server generates a BC response
- Response is sent back to API Layer
- **API Layer**: Formats response (structure, status codes)Filters or transforms data if required
- API sends response back to Your App
- Your App receives response and updates UI accordingly

---

## 3. HTTP Methods: What Action Are You Taking?

![The four core HTTP methods each represent a different action on a resource](../images/what-is-an-api/1785274933348-237260606.png)

These methods define what kind of operation you want to perform on a server resource.

#### 1. GET

Used to **fetch data** from the server.  
It does not change anything on the server.

![GET fetches data without changing anything on the server](../images/what-is-an-api/1785274934916-381445361.png)

**Example**:

You open a website or request user data → you are using GET.

**Key points:**

- Read-only operation
- Safe (no side effects)
- Can be cached

---

#### 2. POST

Used to **create a new resource** on the server.

**Example:**

Submitting a form, creating a new user, adding a post.

**Key points:**

- Creates new data
- Data is sent in the request body
- Not idempotent (calling it multiple times creates multiple resources)

---

#### 3. PUT

Used to **update an existing resource completely**.

![PUT replaces an existing resource in full](../images/what-is-an-api/1785274938149-889069813.png)

**Example:**

Updating a user profile by replacing all fields.

**Key points:**

- Replaces the entire resource
- Idempotent (same request multiple times → same result)

---

#### 4. DELETE

Used to **remove a resource** from the server.

![DELETE removes a resource from the server](../images/what-is-an-api/1785274939724-608772501.png)

**Example:**

Deleting a user or removing a post.

**Key points:**

- Deletes data permanently
- Idempotent (deleting again has no further effect)

---

#### Note
Simple Way to Remember
GET → Read  
POST → Create  
PUT → Update (full replace)  
DELETE → Remove

## 4. HTTP Status Codes: What Did the Server Say?

These codes tell you the result of your request whether it succeeded or failed.

![HTTP status codes fall into success, client error, and server error categories](../images/what-is-an-api/1785274941301-72630098.png)

1. 200** OK, everything worked
2. 201** Created, a new resource was successfully created
3. 400** Bad Request, your input was invalid or missing required data
4. 401 **Unauthorized, authentication is required or credentials are invalid
5. 404 **Not Found, the requested resource does not exist
6. 500 **Server Error, something went wrong on the server side

---

## 5. Types of APIs

APIs can be categorized based on who can access them and how they are used.

![APIs are categorized as public, private, or library depending on who can access them](../images/what-is-an-api/1785274942929-917545723.png)

APIs can be categorized based on who can access them and how they are used.

**1. Public (Open APIs)**

Anyone can use them. Companies expose these so developers can build applications on top of their services

examples include Twitter API, OpenWeather, Stripe.

**2. Private (Internal APIs)**

Used only within a company. Different internal services communicate with each other using these APIs.

example, Amazon’s order, payment, and logistics systems.

**3. Library (Code APIs)**

These are functions provided by programming languages or frameworks. There is no network call you directly use code like `numpy.mean()` or `str.split()`.

---

## 6. How APIs Communicate

APIs don't all speak the same language. The protocol defines the rules: what format the data is in, how requests are structured, and what the server expects back.

| PROTOCOL | FORMAT | BEST FOR | EXAMPLE USE |
|---|---|---|---|
| REST | JSON | Most web & mobile apps | Instagram, Twitter, Spotify |
| GraphQL | JSON (query) | When client controls shape of data | GitHub, Shopify, Meta |
| gRPC | Protobuf (binary) | Microservice-to-microservice | Google internal systems |
| SOAP | XML | Enterprise / banking / legacy | Bank of America, SAP |

**REST is the default choice **for most systems you'll design. Simple, stateless, and universally understood.

Only reach for GraphQL, gRPC, or SOAP when REST's limitations are a real problem.

---

## 7. How to Use an API: Step by Step

When you work with APIs, you’ll mostly see two situations.

- First, sometimes a company already gives you an API. Like GitHub. You don’t build anything there, you just use it.

You take their URL, send a request, and get data back.

> **For example**, you hit  
>  `**https://api.github.com/users/torvalds/repos**`, and GitHub returns all the repositories. That’s just consuming an API.

- Second, when you become a backend developer, you create your own APIs. Instead of calling someone else’s URL, you define your own URL in your backend.

> **For example**, you create something like `/users`, and decide what should happen when someone hits it.

So in your backend, you might write something like:

**javascript**

```javascript
@PostMapping("/users")
public User createUser(@RequestBody User user) {
    return user;
}
```

Now this becomes an API. Anyone (Postman, frontend, mobile app) can call this URL.

So in real life, you’ll always see both things happening:

- **Sometimes** you are calling external APIs (GitHub, payments, maps)
- **Sometimes** you are creating your own APIs for others to use

In both cases, the flow is the same. Someone sends a request to a URL, some logic runs, and a response comes back.

That’s it. That’s what **APIs** are in actual development.

---

## 8. APIs in High-Level Design

In system design, APIs are the **contracts between services**. Before you design the database or pick the infrastructure, you define:

- What APIs does each service expose?
- What does each service need from others?

![In HLD, a client talks to an API gateway, which routes to the right service, which talks to the database](../images/what-is-an-api/1785396019237-953376623.png)

APIs in **High-Level Design** define how different parts of a system communicate with each other. Instead of thinking about internal code, HLD focuses on the **external contract:** what requests a component accepts, what responses it returns, and how components are connected.

In the **diagram**, the flow starts from the client, which could be a mobile app. The client does not directly talk to individual services. It sends an **HTTP** request to a single entry point called the **API Gateway**. This gateway acts as the front door of the system.

The API Gateway is responsible for receiving requests, identifying where they should go, and **forwarding** them to the correct service. For **example**, a request related to users is routed to the User Service, a request related to orders goes to the Order Service, and a payment request goes to the Payment Service. This routing is based on API paths such as `/users`, `/orders`, or `/payments`.

Each service exposes its own APIs. **These are internal or public** endpoints that define what operations are allowed. The User Service might expose APIs to create or fetch users, the Order Service handles order creation and retrieval, and the **Payment Service processes transactions**. These services are usually independent and follow the microservices architecture style.

Once a service processes a request, it interacts with the database if needed. For example, the **Order Service **might write a new order or read existing order data. After processing, the response flows back through the API Gateway to the client.

From an **HLD** perspective, APIs are important because they define system boundaries. They allow teams to work independently on different services as long as the **API contracts** are respected. They also make the system scalable and maintainable because services can evolve without tightly coupling to each other.

In **summary**, APIs in HLD are not just endpoints. They are the backbone of communication, defining how requests flow from the client through the gateway to services and back, ensuring modularity, scalability, and clear separation of concerns.

---

## 9. API Familiarization Only

Got it. This is just a basic exposure to how an API looks, nothing to overthink right now.

At this stage, the only thing to be comfortable with is the idea that a method like this represents an endpoint where a client sends some data and gets something back. The annotations define how the outside world interacts with it, and the method body defines what happens.

We can revisit this later in a much deeper way, including request flow, validation, serialization, gateway routing, and real system design usage.

**javascript**

```javascript
@PostMapping("/users")
public User createUser(@RequestBody User user) {
    return user;
}
```

Request and response are already visible inside this method.

Request is this part:

**javascript**

```javascript
@PostMapping("/users")
@RequestBody User user
```

The client sends an HTTP POST request to `/users` with a JSON body. That JSON body is converted into the `User user` object. So:

- URL `/users` → tells where request is going
- `@PostMapping` → tells it is a POST request
- `@RequestBody User user` → this is the incoming request data

Response is this part:

**javascript**

```javascript
return user;
```

Whatever you return from the method becomes the HTTP response. Here, the same `user` object is sent back to the client as JSON.

Now what each thing is used for:

`@PostMapping("/users")`

**Defines the API endpoint.** It means “this method handles POST requests on /users”.

`@RequestBody`

**Used to take incoming JSON** from the client and convert it into a Java object.

`User user`

This is the **request payload object**. It holds data sent by the client (like name, email, etc.).

`return user`

This is the **response**. Spring automatically converts it back to JSON and sends it to the client.

So in **simple** terms:

Client sends JSON → goes into `@RequestBody User user` (request)  
Method processes → returns `user` (response)
