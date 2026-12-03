# API Gateway

*AWS › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-api-gateway

Parth was a backend engineer at a B2B grocery supply startup in Pune. About 40 partner apps, mostly kirana billing apps and small distributor tools, placed orders through one API. That API was a Flask service on two EC2 instances behind a load balancer, with home made API key checks written into the code. A normal day was around 6 lakh requests.

Then one Saturday morning a single partner shipped an app update with a broken retry loop. Every failed call retried instantly, forever. Within minutes that one partner was sending about 3,000 requests per second. CPU on both instances hit 100%, the health checks failed, and for 25 minutes every partner got errors. Around 1,800 orders were lost, worth roughly ₹6 lakh. The worst part was that 39 partners did nothing wrong and still went down with the one that did.

In the post mortem the CTO asked a simple question: why can one customer's bug take everyone down? Parth's answer, two weeks later, was Amazon API Gateway. This lesson is what Parth built and why it worked.

![Map of this topic. A black header node, API Gateway, points to six parts. The front door, one managed entry point. Three API types, REST, HTTP and WebSocket. Building one with the CLI, Lambda and SAM. Auth and throttling, with keys, usage plans and authorizers. Parth's partner API, where one bad client is contained. And interview questions, what they really ask.](../images/aws-api-gateway/1796023391535-772781571.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What API Gateway Actually Is

> 💡 **In one line**
> 
> Amazon API Gateway is a fully managed AWS service that receives HTTP and WebSocket requests, checks who is calling, applies limits and validation, and forwards each request to a backend such as a Lambda function, an HTTP service or another AWS service.

Think of it as the front door of a serverless application. A Lambda function on its own has no public URL for your mobile app to call with a normal REST style path. API Gateway gives you that URL, such as `https://a1b2c3d4e5.execute-api.ap-south-1.amazonaws.com`, maps paths and methods like `GET /orders/{id}` to backends, and handles the boring but critical work every API needs.

- **Routing:** which path and method goes to which backend.
- **Authentication:** JWT tokens from Amazon Cognito or any OIDC provider, custom Lambda authorizers, or IAM signatures.
- **Throttling:** how many requests per second are allowed, per stage, per route and even per client.
- **Observability:** CloudWatch metrics for request count, latency and 4xx and 5xx errors, plus access logs.

You pay per request, with no servers to patch.

---

## 2. Three API Types and Which One to Pick

API Gateway offers three kinds of API.

| Feature | REST API | HTTP API | WebSocket API |
|---|---|---|---|
| Best for | Public or partner APIs that need control | Simple, low cost APIs in front of Lambda | Chat, live scores, dashboards |
| Price in us-east-1 (first tier) | 3.50 dollars per million | 1.00 dollar per million | 1.00 dollar per million messages plus connection minutes |
| API keys and usage plans | Yes | No | No |
| Response caching | Yes | No | No |
| Request validation against a schema | Yes | No | Yes, on routes |
| AWS WAF | Yes | No | No |
| JWT authorizer built in | No, use Cognito or Lambda authorizer | Yes | No |
| Endpoint types | Edge optimized, Regional, Private | Regional | Regional |
| CLI namespace | aws apigateway | aws apigatewayv2 | aws apigatewayv2 |

A simple rule works well: start with an **HTTP API** unless you need API keys with usage plans, caching, WAF, request validation or a private endpoint. Parth needed per partner keys and limits, so the partner API had to be a **REST API**. The customer mobile app, which only needed JWT login, used an HTTP API.

> **Note**
> 
> Both REST and HTTP APIs have a payload limit of 10 MB. REST APIs time out integrations at 29 seconds by default, and HTTP APIs at 30 seconds at most. Anything slower belongs in an asynchronous flow, not inside one request.

---

## 3. How a Request Flows Through API Gateway

Knowing the order of these stages tells you which layer produced an error.

![Request flow in two rows. First row: the client, an app or partner, calls the endpoint, the execute-api URL, which runs the authorizer, a JWT, Lambda or IAM check, highlighted in yellow. Second row: the throttle step applies limits and API keys, highlighted in yellow, then the integration calls the Lambda proxy, and finally the response goes back to the client, shown in black.](../images/aws-api-gateway/1796023392242-796086448.png)

*Auth and limits are checked before your backend is ever called, so rejected requests cost you no compute.*

- **401 or 403:** the authorizer or API key check rejected the call. Your Lambda never ran.
- **429:** a throttle limit was hit. Again, your Lambda never ran.
- **500, 502 or 504:** the problem is at or behind the integration: missing permission, a bad Lambda response shape, or a timeout.

---

## 4. Your First HTTP API From the Command Line

Here is a working HTTP API in front of a Lambda function called `get-order`. The quick create form of `create-api` builds the API, one route and a `$default` stage that deploys automatically.

```bash
aws apigatewayv2 create-api \
  --name orders-api \
  --protocol-type HTTP \
  --route-key "GET /orders/{id}" \
  --target arn:aws:lambda:ap-south-1:123456789012:function:get-order \
  --region ap-south-1
```

*Quick create: one API, one route, one auto deployed stage.*

The CLI prints the new API as JSON. Your ID and dates will differ.

```plaintext
{
    "ApiEndpoint": "https://a1b2c3d4e5.execute-api.ap-south-1.amazonaws.com",
    "ApiId": "a1b2c3d4e5",
    "ApiKeySelectionExpression": "$request.header.x-api-key",
    "CreatedDate": "2026-11-30T06:12:44+00:00",
    "DisableExecuteApiEndpoint": false,
    "Name": "orders-api",
    "ProtocolType": "HTTP",
    "RouteSelectionExpression": "$request.method $request.path"
}
```

API Gateway also needs permission to invoke the function. This is a resource based policy on the Lambda side, and forgetting it is the classic reason for a 500 error on day one.

```bash
aws lambda add-permission \
  --function-name get-order \
  --statement-id apigw-orders-api \
  --action lambda:InvokeFunction \
  --principal apigateway.amazonaws.com \
  --source-arn "arn:aws:execute-api:ap-south-1:123456789012:a1b2c3d4e5/*"
```

#### The Lambda behind it

With a Lambda proxy integration, API Gateway passes the whole request as an event and expects back a status code, headers and a body. HTTP APIs use payload format version 2.0, where path parameters and JWT claims sit in predictable places.

```python
import json


def handler(event, context):
    order_id = event["pathParameters"]["id"]
    claims = event["requestContext"].get("authorizer", {}).get("jwt", {}).get("claims", {})
    body = {"orderId": order_id, "status": "PACKED", "customer": claims.get("sub", "anonymous")}
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }
```

*The body must be a string. Returning a raw dict as the body is a common source of 502 errors on REST APIs.*

```bash
curl -s https://a1b2c3d4e5.execute-api.ap-south-1.amazonaws.com/orders/A1042
```

No authorizer is attached yet, so the customer comes back as anonymous.

```plaintext
{"orderId": "A1042", "status": "PACKED", "customer": "anonymous"}
```

---

## 5. The Partner API as Code With AWS SAM

Clicking in the console is fine for learning, but production APIs belong in code. Parth wrote the partner REST API as an AWS SAM template. SAM expands it into CloudFormation resources for the API, the stage, the usage plan and the Lambda permission, so the permission step above happens automatically.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Description: Partner orders API with keys and usage plans

Resources:
  PartnerApi:
    Type: AWS::Serverless::Api
    Properties:
      StageName: prod
      EndpointConfiguration:
        Type: REGIONAL
      MethodSettings:
        - ResourcePath: "/*"
          HttpMethod: "*"
          ThrottlingRateLimit: 500
          ThrottlingBurstLimit: 1000
          MetricsEnabled: true
      Auth:
        ApiKeyRequired: true
        UsagePlan:
          CreateUsagePlan: PER_API
          UsagePlanName: partner-standard
          Throttle:
            RateLimit: 50
            BurstLimit: 100
          Quota:
            Limit: 200000
            Period: DAY

  CreateOrderFunction:
    Type: AWS::Serverless::Function
    Properties:
      Runtime: python3.13
      Handler: app.handler
      CodeUri: src/
      MemorySize: 256
      Timeout: 10
      Events:
        CreateOrder:
          Type: Api
          Properties:
            RestApiId: !Ref PartnerApi
            Path: /orders
            Method: POST

Outputs:
  PartnerApiUrl:
    Value: !Sub "https://${PartnerApi}.execute-api.${AWS::Region}.amazonaws.com/prod/orders"
```

*template.yaml, deployed with sam build and sam deploy --guided.*

- **MethodSettings:** a stage wide ceiling of 500 requests per second with bursts up to 1,000, across all callers together.
- **ApiKeyRequired:** every method rejects calls without a valid `x-api-key` header.
- **UsagePlan:** each partner key attached to this plan gets 50 requests per second, bursts of 100 and 200,000 calls per day.

---

## 6. Auth, Throttling and Usage Plans

API Gateway throttles with a **token bucket**. The rate is how fast tokens refill each second, the burst is the size of the bucket. Each request takes one token, and an empty bucket means a `429 Too Many Requests`. Limits are checked from the most specific to the most general.

![Throttle checks in two rows. First row: a request arrives with an x-api-key header, the key check returns 403 when the key is missing or wrong, then the partner's usage plan bucket allows 50 requests per second and returns 429 when empty. Second row: the stage method limit of 500 requests per second for all callers, then the account limit of 10,000 requests per second per Region, and finally the Lambda function runs only when all limits pass.](../images/aws-api-gateway/1796023392934-829872352.png)

*A partner's own bucket empties long before the shared limits, so one bad client cannot starve the rest.*

Each partner gets their own key, attached to the usage plan SAM created.

```bash
aws apigateway create-api-key --name kiranahub-prod --enabled
aws apigateway create-usage-plan-key \
  --usage-plan-id u4v5w6 \
  --key-id k7x2p9q4r1 \
  --key-type API_KEY
```

*Use the id from the create-api-key output and the usage plan id from aws apigateway get-usage-plans.*

When a partner goes over their limit, the call is rejected at the gateway. This is what the partner sees from curl.

```bash
curl -s -X POST "https://p9q8r7s6t5.execute-api.ap-south-1.amazonaws.com/prod/orders" \
  -H "x-api-key: $KIRANAHUB_KEY" \
  -H "Content-Type: application/json" \
  -d '{"sku":"ATTA-5KG","qty":12}' \
  -w "\nstatus %{http_code}\n"
```

```plaintext
{"message":"Too Many Requests"}
status 429
```

Throttling decides *how much*. Authorizers decide *who*. For people logging in, use a Cognito user pool or a JWT authorizer. For custom token formats, use a Lambda authorizer and cache its result with a TTL. For service to service calls inside AWS, use IAM authorization with SigV4 signed requests.

> **Note**
> 
> The account limit of 10,000 requests per second with a burst of 5,000 is shared by every API in your account in that Region. One noisy API without stage limits can throttle all your others. You can request a higher quota through Service Quotas.

---

## 7. Parth's Partner API, Rebuilt

This is the order Parth followed to move the 40 partners without breaking anyone.

1. **Rewrite the handlers:** the Flask routes became small Lambda functions behind a REST API, deployed with SAM.
2. **Issue keys:** one API key per partner, all attached to the partner-standard usage plan at 50 requests per second.
3. **Add real auth:** a Lambda authorizer verifies each partner's signed token, because an API key alone only identifies a caller.
4. **Set alarms:** CloudWatch alarms on 5XXError and Latency, plus access logs that record the API key ID of every request.
5. **Switch traffic:** partners moved in batches of ten over a week, with the old endpoint kept alive for rollback.

Three months later the same kind of bug came back. A different partner pushed a release with a tight retry loop and sent over 2,000 requests per second. This time that partner's bucket emptied in a second and they started getting 429 responses. The other 39 partners did not notice anything. Parth saw the spike in the access logs, found the key ID, and called the partner's developer before lunch. No orders were lost, and the API Gateway line on that month's bill was about 63 dollars for 1.8 crore calls, roughly ₹5,500.

> 💡 **What changed**
> 
> The code that creates orders barely changed. What changed was where the limits lived. Limits inside the app are checked after the request has already used up CPU. Limits at the gateway reject the bad traffic before it reaches any backend at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: API keys identify and meter callers. Use JWT, Lambda or IAM authorizers for real authentication.
- Reality: HTTP APIs are cheaper and faster for most Lambda backends. Pick REST only when you need its extra features.
- Reality: the 10,000 requests per second limit is shared across all APIs in the account and Region.
- Reality: usage plan throttles and quotas are applied on a best effort basis, so treat them as protection, not exact billing.

**❌ Cons**

- Myth: an API key is enough to secure an API.
- Myth: REST APIs are always better because they have more features.
- Myth: every API gets its own 10,000 requests per second.
- Myth: a usage plan stops a client at exactly the request number you set.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting lambda add-permission | API returns 500 and the function never runs | Add the resource policy, or let SAM or Terraform create it |
| Changing a REST API without a new deployment | Changes never reach the stage clients call | Run create-deployment, or deploy through SAM or CloudFormation |
| Doing slow work inside the request | Calls hit the 29 second timeout and return 504 | Return 202, then process through SQS or Step Functions |
| No stage throttle limits | One API can use up the shared account limit | Set rate and burst limits on every stage |
| Returning a dict as the Lambda body | Malformed response errors from the proxy integration | Return body as a string with json.dumps |

---

## 10. Interview Questions on This Topic

API Gateway comes up in almost every serverless or AWS DevOps interview, often together with Lambda.

| Question | What a strong answer includes |
|---|---|
| REST API vs HTTP API? | Cost and latency vs features: usage plans, caching, WAF, validation, private endpoints |
| How does throttling work? | Token bucket, rate vs burst, order: usage plan, stage method, account, Region |
| Are API keys secure auth? | No, they identify and meter; pair with JWT, Lambda or IAM authorizers |
| Client gets 504, what do you check? | Integration timeout of 29 or 30 seconds, backend latency, move to async |
| How do you deploy APIs safely? | Infrastructure as code with SAM or Terraform, stages, canary on REST stages |

#### A weak answer and a strong one

> API Gateway is used to create APIs for Lambda functions, and it is serverless so it scales automatically.

> API Gateway is the managed front door for an API. It handles routing, auth and throttling before the backend runs. I default to HTTP APIs because they are cheaper, and use REST APIs when I need usage plans, caching or WAF. In my last project one partner's retry bug used to take everyone down; per partner usage plans at 50 requests per second contained it to that partner with 429s, and nobody else noticed.

The strong answer shows a real choice between API types and backs it with numbers.

---

## 11. Try This Today

Build a throttled API and watch it say no. This takes about 20 minutes and costs a tiny fraction of a rupee, since Lambda's always free tier covers 1 million requests a month.

- **Create a function:** in the Lambda console, create a Python function named `hello` that returns status 200 and a short body.
- **Create the API:** in the API Gateway console, create an HTTP API with the route `GET /hello` pointing to that function. The console adds the Lambda permission for you.
- **Lower the limit:** run the command below with your API ID, so the stage allows only 1 request per second.
- **Hammer it:** run the loop below and count the 200 and 429 responses. Then delete the API and the function.

```bash
aws apigatewayv2 update-stage \
  --api-id a1b2c3d4e5 \
  --stage-name '$default' \
  --default-route-settings ThrottlingRateLimit=1,ThrottlingBurstLimit=1

URL="https://a1b2c3d4e5.execute-api.ap-south-1.amazonaws.com"
for _ in $(seq 1 10); do
  curl -s -o /dev/null -w "%{http_code} " "$URL/hello"
done
echo
```

From a laptop in India the loop sends several requests per second, so the output looks something like this. Your exact pattern will differ.

```plaintext
200 429 429 429 429 200 429 429 429 429
```

---

## 12. Key Takeaways

- API Gateway is the managed front door for serverless APIs: routing, auth, throttling and metrics with no servers.
- Start with an HTTP API; choose a REST API when you need usage plans, caching, WAF, validation or private endpoints.
- Throttling is a token bucket checked from usage plan to stage to the shared account limit, and rejected calls never reach your backend.
- API keys meter and identify callers; real authentication needs JWT, Lambda or IAM authorizers.
- Keep work under the 29 or 30 second integration timeout, and move slow jobs to an asynchronous flow.
- Next up is **S3 Event Notifications**, which shows how an upload to a bucket can trigger Lambda, SQS or EventBridge with no API call at all.
