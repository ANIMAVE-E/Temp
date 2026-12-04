# ACLs and Smart Routing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Elevated Privileges, Service Control, Directory Creation, Output Duplication, Connectivity Testing |
| Lab page | [https://labex.io/labs/acls-and-smart-routing-636567](https://labex.io/labs/acls-and-smart-routing-636567) |

> In this lab, you will learn how to configure HAProxy ACLs to route traffic based on URL paths. You will set up rules to direct /api requests to a specific backend and handle default traffic.

## Steps

1. Introduction
2. Define the ACL Rule *(checked)*
3. Apply the Routing Rule *(checked)*
4. Set Default Route *(checked)*
5. Verify Routing *(checked)*
6. Summary

---

## 1. Introduction

Imagine you are the receptionist at a large office building.

- If a visitor asks for "Sales", you point them to the 3rd floor.
- If they ask for "Support", you point them to the 2nd floor.
- If they don't ask for anything specific, you just point them to the Waiting Room.

In **HAProxy**, this logic is handled by **ACLs** (**Access Control Lists**). ACLs let the load balancer inspect request properties such as paths, headers, or hostnames and then choose the correct backend.

This is one of the clearest examples of Layer 7 intelligence. HAProxy is no longer just balancing requests evenly; it is making application-aware decisions based on what the client asked for.

This is one reason load balancers are more than simple traffic splitters. They can make routing decisions based on application-layer information.

In this lab, you will configure HAProxy to act as this "Smart Receptionist":

1. Requests starting with `/api` will go to the **API Servers**.
2. Everything else will go to the **Default Servers**.

This is crucial for modern applications where you might run your backend website and your mobile app API on completely different servers but want users to access them via the same domain.

## 2. Define the ACL Rule

First, we need to create the rule. In HAProxy terms, this is an **ACL** (Access Control List).

In practice, an ACL is just a named condition. You define the test first, then reuse that condition in routing statements, which keeps the configuration easier to read.

We want to catch any request where the URL path *begins* with `/api` (for example: `example.com/api/users`).

Open the configuration file:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Append this configuration block. It sets up the standard logging and defines the **Front Door** (frontend) with our special rule.

```haproxy
frontend http_front
    bind *:80
    # The RULE:
    # 1. 'acl' = Create a rule.
    # 2. 'url_api' = The name of this rule.
    # 3. 'path_beg /api' = Check if path starts with /api.
    acl url_api path_beg /api
```

Save (`Ctrl+O`, `Enter`) and Exit (`Ctrl+X`).

*This step is checked by the lab.*

## 3. Apply the Routing Rule

We have the rule (`url_api`), but we haven't told HAProxy what to do when that rule is true.

That separation between condition and action is worth remembering. ACLs describe how to recognize traffic; directives like `use_backend` describe how to handle it once recognized.

We need to say: "**If** the request matches `url_api`, **then** use the `api_servers` group."

Open the file again:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Add these lines to the bottom. We are adding the routing instruction inside the frontend, and then defining the new backend group.

```haproxy
    # "Traffic Director" instruction:
    use_backend api_servers if url_api

## The API Workers
backend api_servers
    balance roundrobin
    server api1 127.0.0.1:8081 check
```

**How to read this:**

- `use_backend api_servers`: Send traffic to the `api_servers` group...
- `if url_api`: ...but ONLY if the `url_api` rule is triggered.

Save (`Ctrl+O`, `Enter`) and Exit (`Ctrl+X`).

*This step is checked by the lab.*

## 4. Set Default Route

What if the request *doesn't* start with `/api`? Right now, HAProxy doesn't know where to put it. It's like a letter without a recognized return address.

This is why default behavior matters in proxy design. Smart routing usually defines specific exceptions first and then a fallback path for everything else.

We need a "Catch-All" or **Default Backend**.

Open the file one last time:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Update your configuration. You need to add `default_backend` to the frontend section, and then define the distinct `default_servers` backend group at the end.

Ensure your entire file looks like this:

```haproxy
## ... global and defaults above ...

frontend http_front
    bind *:80
    # 1. Define Rule
    acl url_api path_beg /api
    # 2. Apply Rule (Exceptions first)
    use_backend api_servers if url_api
    # 3. Default Rule (Everything else)
    default_backend default_servers

backend api_servers
    balance roundrobin
    server api1 127.0.0.1:8081 check

backend default_servers
    balance roundrobin
    server default1 127.0.0.1:8082 check
```

Save (`Ctrl+O`, `Enter`) and Exit (`Ctrl+X`).

*This step is checked by the lab.*

## 5. Verify Routing

Let's test our receptionist logic.

First, restart HAProxy:

```bash
sudo service haproxy restart
```

**Preparation for the Test**

Our simulated "API Server" is just a simple file server (using Python). If we ask HAProxy for `/api/`, it sends the request to the Python server as `/api/`. The Python server will look for a folder named `api`.

To make sure we get a "Success" message instead of a "404 Not Found", let's quickly create that folder structure for our fake server.

```bash
## Create a folder named 'api' inside the API server's root
sudo mkdir -p /var/www/api/api
## Put a welcome file in it
echo "Correctly routed to API Backend" | sudo tee /var/www/api/api/index.html > /dev/null
```

**Test 1: Normal Traffic (Default)**

If we capture `http://localhost/` (no special path), it should go to the Default Server.

```bash
curl http://localhost/
```

Output: `Response from Default Server`

**Test 2: API Traffic (Special Rule)**

If we capture `http://localhost/api/`, it should go to the API Server.

```bash
curl http://localhost/api/
```

Output: `Correctly routed to API Backend`

**You have successfully implemented Smart Routing!**

- Step 1: Request came to port 80.
- Step 2: HAProxy inspected the path.
- Step 3: It saw `/api` and routed it to the special server group.

*This step is checked by the lab.*

## 6. Summary

In this lab, you successfully configured **Layer 7 Smart Routing** using ACLs.

You learned how to:

1. Define an **ACL** (`path_beg /api`) to inspect incoming traffic's address.
2. Create a **conditional rule** (`if url_api`) to direct that traffic to a specific team.
3. Set a **default backend** for everyone else.

This "Receptionist" pattern is extremely powerful. It allows you to host multiple sophisticated applications (web, api, blog, support) behind a single public IP address.

