# API Gateway Pattern

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-api-gateway-pattern

Krishna was a platform engineer at a food delivery startup in Hyderabad with about 3 lakh daily orders. The Android and iOS apps talked straight to five backend services, each with its own public load balancer: orders, restaurants, users, payments and offers. Every service checked login tokens in its own way, and two of them had slightly different rules for expired tokens.

Then the restaurants team split their service into two, menus and restaurant profiles, and moved menus to a new URL. The new app version knew about the change. The old versions, still used by about 22% of customers, kept calling the old address. For two days those customers saw blank menus, and the support team counted around 9,000 complaints and roughly ₹11 lakh in lost orders. Nobody had done anything wrong in their own service. The real problem was that every app on every phone knew the internal shape of the backend.

In the review the CTO asked Krishna one question: how do we change the backend without asking 40 lakh phones to update? The answer was the API gateway pattern. This lesson walks through what Krishna built and why it held up.

![Map of this topic. A black header node, API Gateway Pattern, points to six parts. One front door, where clients see a single URL. Jobs it takes over, such as auth, limits, routing and logs. Request flow, from client to service. Building it on AWS with an HTTP API, a VPC link and Terraform. Backend for Frontend, one gateway per client type. And interview questions, what they really ask.](../images/aws-api-gateway-pattern/1796023691610-390025945.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the API Gateway Pattern Actually Is

> 💡 **In one line**
> 
> The API gateway pattern puts one entry point in front of many backend services, so clients call a single stable address while the gateway handles routing, authentication, rate limits and logging, and hides how the backend is split up.

Without a gateway, every client must know every service: its URL, its auth rules and its quirks. That couples your mobile app, which you cannot force users to update, to the internal layout of your backend, which you change every sprint.

With a gateway, the client knows one thing, for example `https://api.foodkart.in`. Paths like `/v1/orders` and `/v1/restaurants` are a public contract. Behind that contract you can split, merge, rename or move services, and only the gateway's routing table changes.

This is a pattern, not a product. On AWS you usually build it with **Amazon API Gateway**, but an Application Load Balancer, AWS AppSync for GraphQL, or a self run gateway such as Kong or Envoy on EKS can all play the role.

---

## 2. The Jobs a Gateway Takes Over

A gateway earns its place by doing work once that every service would otherwise repeat. These are called cross cutting concerns.

| Job | What the gateway does | What it saves the services |
|---|---|---|
| Routing | Maps paths and methods to backends | Clients never learn internal URLs |
| Authentication | Validates JWTs, API keys or IAM signatures | Five copies of token checking code |
| Rate limiting | Rejects excess traffic with 429 | One noisy client hurting everyone |
| Request validation | Rejects malformed bodies early (REST APIs) | Wasted compute on bad input |
| TLS and custom domain | Terminates HTTPS on api.foodkart.in | Certificates on every service |
| Observability | Access logs and metrics per route | Guessing which service failed |
| CORS | Answers browser preflight requests | CORS headers in every service |

What the gateway should *not* do is business logic. Price calculation, order rules and stock checks belong in services. A gateway stuffed with logic becomes a new monolith that every team has to queue up to change.

---

## 3. How a Request Flows Through the Gateway

Here is one request from Krishna's app after the change: `GET /v1/orders/981` with a login token in the `Authorization` header.

![Request flow from top to bottom. First row: the mobile app sends GET /v1/orders/981 to the gateway endpoint, a black node with one public URL, which passes it to the JWT check, a yellow node that returns 401 if the token is bad. Below it the throttle, yellow, returns 429 above the limit, then route match picks a backend from the path. Finally route match sends order paths to the Orders Lambda through an AWS_PROXY integration and restaurant paths to Restaurants on ECS through a VPC link to a private ALB.](../images/aws-api-gateway-pattern/1796023692328-86936327.png)

*Bad tokens and floods stop at the gateway. Only clean requests reach a service.*

1. **Endpoint:** the request lands on the gateway's public URL or custom domain.
2. **Authorizer:** a JWT authorizer checks the token's signature, issuer, audience and expiry. A missing or bad token gets `401` without touching any backend.
3. **Throttling:** the stage and route limits are checked. Over the limit means `429 Too Many Requests`.
4. **Route match:** the most specific matching route wins, for example `ANY /v1/orders/{proxy+}`.
5. **Integration:** the request is forwarded to a Lambda function, or through a VPC link to a private load balancer in front of ECS or EC2.
6. **Response and logs:** the reply goes back to the client and one access log line is written with route, status and latency.

---

## 4. Building It on AWS with Terraform

Krishna chose an **HTTP API** in Amazon API Gateway. It supports JWT authorizers natively, private integrations through a VPC link to an ALB, NLB or AWS Cloud Map, and it costs much less per request than a REST API. The orders service was already a Lambda function. The restaurants services ran on ECS behind a *private* ALB that had no internet access at all.

#### The API, the authorizer and the two integrations

```hcl
resource "aws_apigatewayv2_api" "public" {
  name          = "foodkart-public"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_authorizer" "jwt" {
  api_id           = aws_apigatewayv2_api.public.id
  name             = "cognito-jwt"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [var.app_client_id]
    issuer   = "https://cognito-idp.ap-south-1.amazonaws.com/${var.user_pool_id}"
  }
}

resource "aws_apigatewayv2_vpc_link" "internal" {
  name               = "foodkart-internal"
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [var.vpc_link_sg_id]
}

resource "aws_apigatewayv2_integration" "orders" {
  api_id                 = aws_apigatewayv2_api.public.id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.orders_lambda_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "restaurants" {
  api_id             = aws_apigatewayv2_api.public.id
  integration_type   = "HTTP_PROXY"
  integration_method = "ANY"
  integration_uri    = var.internal_alb_listener_arn
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.internal.id
}
```

*The authorizer trusts tokens from one Cognito user pool. The VPC link lets the public API reach a private ALB listener without exposing it.*

#### Routes, limits and access logs

```hcl
resource "aws_apigatewayv2_route" "orders" {
  api_id             = aws_apigatewayv2_api.public.id
  route_key          = "ANY /v1/orders/{proxy+}"
  target             = "integrations/${aws_apigatewayv2_integration.orders.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_route" "restaurants" {
  api_id    = aws_apigatewayv2_api.public.id
  route_key = "GET /v1/restaurants/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.restaurants.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.public.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_rate_limit  = 2000
    throttling_burst_limit = 1000
  }

  route_settings {
    route_key              = aws_apigatewayv2_route.orders.route_key
    throttling_rate_limit  = 500
    throttling_burst_limit = 250
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.access.arn
    format = jsonencode({
      requestId = "$context.requestId"
      route     = "$context.routeKey"
      status    = "$context.status"
      latencyMs = "$context.integrationLatency"
      sourceIp  = "$context.identity.sourceIp"
    })
  }
}
```

*Orders need a valid token. Browsing restaurants is public. Orders get a tighter route limit than the stage default.*

The full configuration also declares the variables, the CloudWatch log group and an `aws_lambda_permission` that lets `apigateway.amazonaws.com` invoke the orders function. Without that permission every orders call fails with a 500. Note that `{proxy+}` needs at least one path segment, so `/v1/orders` on its own needs a separate route if clients call it.

#### Checking it from the terminal

```bash
aws apigatewayv2 get-routes --api-id a1b2c3d4e5 --query 'Items[].RouteKey' --output table
curl -i https://a1b2c3d4e5.execute-api.ap-south-1.amazonaws.com/v1/orders/981
```

*List the routes, then call a protected route without a token.*

With the AWS CLI v2 against Krishna's API, the output looks like this; your IDs will differ.

```plaintext
----------------------------------
|            GetRoutes           |
+--------------------------------+
|  ANY /v1/orders/{proxy+}       |
|  GET /v1/restaurants/{proxy+}  |
+--------------------------------+
HTTP/2 401
content-type: application/json
content-length: 26
apigw-requestid: Kx3pQjHZBcwEMbQ=

{"message":"Unauthorized"}
```

The 401 came from the gateway itself. The orders Lambda was never invoked, so it cost nothing and logged nothing.

---

## 5. Which AWS Service Should Be the Gateway

| Option | Best for | Watch out for |
|---|---|---|
| API Gateway HTTP API | Most new public APIs, JWT auth, Lambda and private ALB backends | No API keys, usage plans or built in caching |
| API Gateway REST API | Partner APIs needing API keys, usage plans, request validation, AWS WAF, caching | Higher price per request, more setup |
| Application Load Balancer | Simple path and host routing to containers, long lived connections | No per client throttling or API keys |
| AWS AppSync | GraphQL that combines data from several services in one query | Team must learn GraphQL and resolvers |
| Kong, Envoy or NGINX on EKS | Teams already on Kubernetes wanting full control | You run, patch and scale it yourself |

By default both API Gateway types stop waiting for a backend after about 30 seconds, and request payloads are capped at 10 MB. Long reports or big file uploads should go through S3 presigned URLs or an async job, not through the gateway.

---

## 6. Backend for Frontend: One Gateway per Client Type

A single gateway serving everybody slowly fills up with special cases. The mobile app wants small responses for slow 4G connections. The web app wants detailed pages. Restaurant partners want API keys and strict quotas. The **Backend for Frontend** (BFF) variant gives each client type its own gateway, owned by the team that builds that client.

![Backend for Frontend layout in three side by side lanes. Lane one: the mobile app, built for small screens and slow 4G, calls the yellow mobile BFF, which makes one call and returns trimmed JSON, and which calls the orders and restaurants services. Lane two: the web app with rich pages calls the yellow web BFF for full detail pages, which calls the restaurants and users services. Lane three: partner systems such as restaurant POS tools call the yellow partner gateway with API keys and usage plans, which calls only the orders service.](../images/aws-api-gateway-pattern/1796023692964-178850811.png)

*Each client type gets a gateway shaped for it, while services stay shared.*

A BFF can also **aggregate**. Krishna's home screen once needed four calls: user, nearby restaurants, offers and last order. The mobile BFF, a small Lambda behind the gateway, makes those four calls inside AWS where latency is a few milliseconds, and returns one compact response. On a 4G phone in a crowded market, cutting three round trips is very noticeable.

---

## 7. Krishna's Backend, Rebuilt Properly

Here is how the migration went, step by step, over three sprints.

1. **Freeze the contract:** write down the public paths the apps use today, such as `/v1/orders` and `/v1/restaurants`.
2. **Build the gateway:** HTTP API with a JWT authorizer, a VPC link and one route per public path, all in Terraform.
3. **Custom domain:** map `api.foodkart.in` to the API with an ACM certificate, so the URL never changes again.
4. **Ship the app once:** one release points every call at the new domain. Old load balancer URLs keep working for 60 days.
5. **Make services private:** remove the public load balancers, so the gateway is the only way in.
6. **Delete duplicate auth:** services read the already verified user ID that the gateway passes on, instead of each checking tokens.

Two months later the restaurants team split menus out again, this time into a third service. Krishna changed one route to point `/v1/restaurants/{id}/menu` at the new integration, ran `terraform apply`, and no phone noticed. Support tickets about blank menus: zero.

> 💡 **What changed**
> 
> The services did not get smarter. What changed was that phones now depended on a stable public contract instead of on the internal layout of the backend. The gateway absorbs every internal change, so the backend can keep evolving without breaking old apps.

> **Note**
> 
> The gateway is now in the path of every request, so treat it as critical. API Gateway is a managed, multi AZ Regional service, but your limits, authorizer config and routes can still break everything at once. Review gateway changes like production code and watch 4xx and 5xx metrics per route.

---

## 8. Common Myths

**✅ Pros**

- Reality: the gateway handles shared concerns; business rules stay in services.
- Reality: managed gateways add only a few milliseconds, and aggregation often saves far more.
- Reality: services still validate input and check that the user may access that record.
- Reality: small teams with one backend can start with a single ALB and add a gateway later.

**❌ Cons**

- Myth: put all the logic in the gateway so services stay simple.
- Myth: a gateway always makes the app slower.
- Myth: once the gateway checks the token, services need no security at all.
- Myth: every project needs an API gateway from day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving services publicly reachable | Attackers skip the gateway and its auth | Private ALBs and a VPC link, gateway as the only way in |
| Business logic in the gateway | Every team queues to change one shared thing | Keep the gateway to routing, auth, limits and logs |
| No route level throttling | One heavy route drains the whole stage limit | Set tighter limits on expensive routes |
| Exposing internal paths like /svc-orders-v2 | Internal renames leak into the public API | Design stable public paths, map them in routes |
| Using the gateway for 2 GB uploads | Requests fail at the 10 MB payload limit | Upload straight to S3 with presigned URLs |
| Forgetting the Lambda permission | Every call to that route returns 500 | Add aws_lambda_permission for apigateway.amazonaws.com |

---

## 10. Interview Questions on This Topic

This pattern comes up in almost every microservices or AWS architecture round.

| Question | What a strong answer includes |
|---|---|
| What problem does an API gateway solve? | Single entry point, decoupling clients from backend layout, shared concerns done once |
| Gateway versus load balancer? | LB spreads traffic across copies of one service; gateway routes across many services and adds auth and quotas |
| What is the BFF pattern? | One gateway per client type, owned by the client team, often aggregating calls |
| HTTP API or REST API? | HTTP API for cost and JWT; REST API for API keys, usage plans, WAF, validation, caching |
| Is the gateway a single point of failure? | Managed and multi AZ, but config is shared; review changes, use limits, watch metrics |

#### A weak answer and a strong one

> An API gateway is an AWS service that sits in front of your APIs and gives you a URL.

> The API gateway pattern gives clients one stable entry point while the gateway does routing, JWT validation, throttling and access logs. We used an API Gateway HTTP API with a VPC link to private ALBs, so services had no public endpoint. When a team later split the restaurants service, only one route changed and no app release was needed. For partners we used a separate REST API with API keys and usage plans, which is the BFF idea.

The strong answer separates the pattern from the product, names real AWS features and ends with a change that the gateway made painless.

---

## 11. Try This Today

Build a tiny two service gateway on the AWS free tier in about 30 minutes.

- **Create two Lambda functions:** `orders` and `restaurants`, each returning a small JSON message with its own name.
- **Create an HTTP API:** in the API Gateway console, add routes `GET /v1/orders/{proxy+}` and `GET /v1/restaurants/{proxy+}`, each pointing at one function.
- **Call both:** with `curl` and confirm one base URL reaches two backends.
- **Add a throttle:** of 1 request per second with burst 1 on the orders route, then fire 10 quick calls and count the 429 replies.
- **Clean up:** delete the API and both functions so nothing lingers on your bill.

---

## 12. Key Takeaways

- The API gateway pattern gives clients one stable entry point and hides how the backend is split.
- The gateway handles routing, auth, throttling, CORS and access logs once, not in every service.
- On AWS, an API Gateway HTTP API with a VPC link to private ALBs is a common, low cost setup.
- Keep business logic out of the gateway and keep services private behind it.
- Backend for Frontend gives each client type its own gateway and can aggregate several calls into one.
- Next up is **Load Balancer Pattern**, which shows how traffic is spread across many copies of one service so it stays fast and survives failures.
