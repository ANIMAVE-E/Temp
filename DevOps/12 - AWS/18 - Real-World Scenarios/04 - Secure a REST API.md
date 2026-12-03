# Secure a REST API

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-secure-a-rest-api

Esha was the only DevOps engineer at a clinic booking startup in Pune. About 2.1 lakh patients used the Android app to book doctor appointments, and every screen talked to one REST API on Amazon API Gateway backed by Lambda and DynamoDB. The API was "secured" with an API key baked into the app. Nobody had thought about it since launch.

One Saturday night someone unpacked the APK, copied the key and wrote a small script that walked through patient IDs one by one. Between 11 PM and 5 AM the script sent 1.4 million requests to `/patients/{id}/appointments` and read about 38,000 appointment records with names, phone numbers and doctor visits. The AWS bill for the night was under ₹2,000. The real damage was a breach notice to every affected patient and a very long Monday meeting.

![Map of this topic. A black header node, Secure a REST API, points to six parts. Who is calling, the Cognito authorizer and JWTs. What they send, AWS WAF managed rules. How much they send, throttling and usage plans. Least privilege backend, an IAM role and own records only. Logs and audit, access logs and CloudTrail. And interview questions, what they really ask.](../images/aws-secure-a-rest-api/1796033585736-302387624.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Securing a REST API Really Means

> 💡 **In one line**
> 
> Securing a REST API means checking every request in layers, who is calling, what they are sending, how often they call and what they are allowed to touch, so that one stolen key or one missed check never exposes all your data.

Esha's API had one check: a static API key. A secure API asks several separate questions, and a different part of AWS answers each one.

| Question | AWS layer that answers it | Fails with |
|---|---|---|
| Is this traffic obviously malicious? | AWS WAF web ACL on the API stage | 403 Forbidden |
| Who is the caller? | Cognito user pool authorizer or a Lambda authorizer | 401 Unauthorized |
| Is the caller sending too much? | Stage throttling and usage plans | 429 Too Many Requests |
| Can this caller see this record? | Your own code, using the token's claims | 403 from your Lambda |
| What can the backend touch? | The Lambda execution role in IAM | AccessDenied from AWS |

This is **defense in depth**: an attacker has to beat every layer at once.

---

## 2. The Layers in One Picture

Here is the architecture Esha ended up with. Every request from the app passes through the same path, and the backend only ever sees requests that survived the earlier checks.

![Architecture of the secured API, top to bottom. The mobile app sends a JWT over HTTPS to AWS WAF, which applies managed rules and a per IP limit, and then to API Gateway, which serves the API on a custom domain with TLS 1.2. API Gateway verifies the token against the Cognito user pool, which signs the tokens, and then calls the Lambda function, shown in black, which runs with a narrow IAM role. The Lambda function reads an SMS provider key from Secrets Manager and reads the appointments DynamoDB table.](../images/aws-secure-a-rest-api/1796033587082-522062483.png)

*Each box answers one security question. The Lambda function is the last line, not the only one.*

Order matters. AWS WAF is evaluated before resource policies and authorizers, so junk traffic is dropped before it costs an authorizer call or a Lambda run. AWS WAF attaches directly to REST APIs; HTTP APIs cannot take a web ACL, so teams put CloudFront with WAF in front of them.

---

## 3. Who Is Calling: The Cognito Authorizer

API keys identify an app, not a person, and anyone holding the APK can extract one. AWS documentation says it plainly: do not use API keys for authentication or authorization. Esha moved sign in to an Amazon Cognito user pool. After login the app holds a signed ID token and access token, and API Gateway checks the signature and expiry on every call without any code.

#### Create the authorizer

```bash
aws apigateway create-authorizer \
  --rest-api-id a1b2c3d4e5 \
  --name patients-pool \
  --type COGNITO_USER_POOLS \
  --provider-arns arn:aws:cognito-idp:ap-south-1:123456789012:userpool/ap-south-1_Ab12Cd34E \
  --identity-source method.request.header.Authorization
```

*The identity source tells API Gateway to read the token from the Authorization header.*

The CLI prints the new authorizer. Your IDs will differ.

```plaintext
{
    "id": "x7y8z9",
    "name": "patients-pool",
    "type": "COGNITO_USER_POOLS",
    "providerARNs": [
        "arn:aws:cognito-idp:ap-south-1:123456789012:userpool/ap-south-1_Ab12Cd34E"
    ],
    "authType": "cognito_user_pools",
    "identitySource": "method.request.header.Authorization"
}
```

#### Attach it to a method and deploy

```bash
aws apigateway update-method \
  --rest-api-id a1b2c3d4e5 \
  --resource-id 7xk2pq \
  --http-method GET \
  --patch-operations op=replace,path=/authorizationType,value=COGNITO_USER_POOLS op=replace,path=/authorizerId,value=x7y8z9

aws apigateway create-deployment --rest-api-id a1b2c3d4e5 --stage-name prod
```

*REST API changes are not live until you create a new deployment to the stage.*

#### Test with and without a token

```bash
curl -i https://api.clinicbook.in/patients/42/appointments
curl -i -H "Authorization: $ID_TOKEN" https://api.clinicbook.in/patients/42/appointments
```

The first call has no token and is rejected by API Gateway itself, so the Lambda function never runs. The trimmed output looks like this:

```plaintext
HTTP/2 401
content-type: application/json
x-amzn-errortype: UnauthorizedException

{"message":"Unauthorized"}
```

By default a Cognito authorizer accepts the ID token. If you add OAuth scopes to the method, it expects an access token with one of those scopes. For custom logic, a **Lambda authorizer** is the alternative; cache its results with a short TTL.

---

## 4. What They Send: AWS WAF in Front

Authentication does not stop a signed in user sending a SQL injection string, or a script flooding from one IP. That is the job of an AWS WAF **web ACL** on the API stage. Esha wrote it in Terraform.

```hcl
resource "aws_wafv2_web_acl" "api" {
  name  = "clinic-api-acl"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "common-rules"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        vendor_name = "AWS"
        name        = "AWSManagedRulesCommonRuleSet"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "common-rules"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "sqli-rules"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        vendor_name = "AWS"
        name        = "AWSManagedRulesSQLiRuleSet"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "sqli-rules"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "per-ip-limit"
    priority = 3

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 500
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "per-ip-limit"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "clinic-api-acl"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_association" "api" {
  resource_arn = var.api_stage_arn
  web_acl_arn  = aws_wafv2_web_acl.api.arn
}
```

*A regional web ACL with two AWS managed rule groups and a rate based rule, associated with the prod stage.*

- **scope = "REGIONAL":** required for API Gateway, ALB and similar resources. CloudFront web ACLs use `CLOUDFRONT` and must be created in us-east-1.
- **override_action none:** keeps the managed group's own block decisions. Use `count {}` for the first few days to see what would be blocked before you enforce it.
- **rate_based_statement:** blocks an IP once it crosses 500 requests in the evaluation window, which is 5 minutes by default. Esha's scraper would have been cut off within minutes.
- **resource_arn:** the stage ARN, which looks like `arn:aws:apigateway:ap-south-1::/restapis/a1b2c3d4e5/stages/prod`.

A blocked request gets `403 Forbidden` with the body `{"message":"Forbidden"}` straight from API Gateway.

---

## 5. How Much They Send: Throttling and Usage Plans

Every account gets a default API Gateway limit per Region of 10,000 requests per second with a burst of 5,000, shared by all your APIs. Esha set tighter stage limits and a separate plan for the one partner lab that called the API from its servers.

```bash
aws apigateway update-stage \
  --rest-api-id a1b2c3d4e5 \
  --stage-name prod \
  --patch-operations 'op=replace,path=/*/*/throttling/rateLimit,value=200' 'op=replace,path=/*/*/throttling/burstLimit,value=400'
```

*The /*/* path applies the limit to every resource and method on the stage.*

```bash
aws apigateway create-usage-plan \
  --name partner-basic \
  --api-stages apiId=a1b2c3d4e5,stage=prod \
  --throttle burstLimit=20,rateLimit=10 \
  --quota limit=50000,period=DAY
```

*A usage plan caps one API key at 10 requests per second and 50,000 calls a day.*

```plaintext
{
    "id": "k9m3qa",
    "name": "partner-basic",
    "apiStages": [
        {
            "apiId": "a1b2c3d4e5",
            "stage": "prod"
        }
    ],
    "throttle": {
        "burstLimit": 20,
        "rateLimit": 10.0
    },
    "quota": {
        "limit": 50000,
        "offset": 0,
        "period": "DAY"
    }
}
```

Here the API key is used the right way: to meter and limit a known partner, who still authenticates through the authorizer. Over the limit, callers get `429 Too Many Requests`. AWS applies these limits on a best effort basis, so treat them as backend protection, not an exact cap.

![Order of checks for one request, top to bottom. A request arrives for GET /patients/42. AWS WAF rules check for a bad payload or an IP flood; a match returns 403 Forbidden and never reaches the API. A clean request goes to the Cognito authorizer, which checks for a valid, unexpired token; if not, the answer is 401 Unauthorized and Lambda never runs. A valid request goes to the throttle check for the stage and usage plan; over the limit returns 429 Too Many Requests and the client should back off. Within the limit, the Lambda function checks the owner, and the token's sub must match the patient.](../images/aws-secure-a-rest-api/1796033590618-852432021.png)

*Each layer rejects a different kind of bad request, and cheaper checks run first.*

---

## 6. What the Backend Can Touch: Least Privilege

The scraper in Esha's story had a valid key, and the old Lambda function happily returned any patient's appointments. Authentication says who you are. **Authorization** says what you may see. OWASP lists broken object level authorization as the top API risk for exactly this reason.

```python
import json
import os

import boto3

secrets = boto3.client("secretsmanager")
table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
_sms_key = None


def sms_key():
    global _sms_key
    if _sms_key is None:
        value = secrets.get_secret_value(SecretId=os.environ["SMS_SECRET_ID"])
        _sms_key = json.loads(value["SecretString"])["api_key"]
    return _sms_key


def handler(event, context):
    caller = event["requestContext"]["authorizer"]["claims"]["sub"]
    patient_id = event["pathParameters"]["patientId"]
    if caller != patient_id:
        return {"statusCode": 403, "body": json.dumps({"message": "Forbidden"})}
    item = table.get_item(Key={"patientId": patient_id}).get("Item")
    if item is None:
        return {"statusCode": 404, "body": json.dumps({"message": "Not found"})}
    return {"statusCode": 200, "body": json.dumps(item, default=str)}
```

*The caller's identity comes from the verified token claims, never from the URL alone. The SMS key is fetched once and cached for the life of the execution environment.*

The function's execution role then gets only what this code needs, on this one table and this one secret.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadOwnTable",
      "Effect": "Allow",
      "Action": ["dynamodb:GetItem", "dynamodb:Query"],
      "Resource": "arn:aws:dynamodb:ap-south-1:123456789012:table/appointments"
    },
    {
      "Sid": "ReadSmsSecret",
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:clinic/sms-*"
    }
  ]
}
```

*The trailing * on the secret ARN covers the six random characters Secrets Manager adds to every secret ARN.*

If this function is ever compromised, the attacker can read one table and one secret, nothing more.

---

## 7. Edges, Input and Logs

A few smaller settings close the remaining gaps.

| Setting | Command or place | Why it matters |
|---|---|---|
| Custom domain with TLS 1.2 or newer | API Gateway custom domain with an ACM certificate | Old TLS versions are refused at the edge |
| Disable the default endpoint | update-rest-api with /disableExecuteApiEndpoint | Nobody can bypass a domain level setup by calling execute-api directly |
| Request validation | create-request-validator plus a JSON schema model | Malformed bodies get 400 before Lambda runs |
| Strict CORS | Allow only https://app.clinicbook.in | Other websites cannot call the API from a browser |

```bash
aws apigateway create-request-validator \
  --rest-api-id a1b2c3d4e5 \
  --name body-and-params \
  --validate-request-body \
  --validate-request-parameters

aws apigateway update-rest-api \
  --rest-api-id a1b2c3d4e5 \
  --patch-operations op=replace,path=/disableExecuteApiEndpoint,value='True'
```

#### Access logs you can actually search

Esha turned on JSON access logs for the stage with this format, set under the stage's logs and tracing settings:

```json
{"requestId":"$context.requestId","ip":"$context.identity.sourceIp","user":"$context.authorizer.claims.sub","method":"$context.httpMethod","path":"$context.resourcePath","status":$context.status,"waf":"$context.wafResponseCode","latencyMs":$context.responseLatency}
```

*status and latencyMs are left unquoted so CloudWatch Logs can filter them as numbers.*

```bash
aws logs filter-log-events \
  --log-group-name /aws/apigateway/clinic-prod-access \
  --filter-pattern '{ $.status = 429 }' \
  --max-items 2
```

The output lists matching events with their raw messages. This sample is trimmed to the useful fields:

```plaintext
{
    "events": [
        {
            "logStreamName": "3c59dc048e8850243be8079a5c74d079",
            "timestamp": 1764460812000,
            "message": "{\"requestId\":\"a41c2e7b-6f0d-4b8e-9c1a-2d7f3e5b9a10\",\"ip\":\"49.36.112.18\",\"user\":\"6b1f4c2e-90aa-4d3e-b7c1-5e8f2a9d0c34\",\"method\":\"GET\",\"path\":\"/patients/{patientId}/appointments\",\"status\":429,\"waf\":\"WAF_ALLOW\",\"latencyMs\":3}"
        }
    ]
}
```

CloudTrail covers the other side: it records who changed the API, the authorizer or the web ACL, which is what an auditor will ask for after an incident.

---

## 8. Esha's API, Rebuilt Properly

Two weeks later, Esha ran the same scraping script against the new API from a test account. This was the order of the work, and it suits any team.

1. **Rotate and remove:** delete the leaked API key and stop shipping keys inside the app.
2. **Add identity:** move sign in to a Cognito user pool and attach the authorizer to every method.
3. **Check ownership:** compare the token's `sub` with the requested patient in Lambda.
4. **Put WAF in front:** managed rules in count mode for three days, then block, plus a per IP rate rule.
5. **Set limits:** stage throttling for everyone, a usage plan for the partner lab.
6. **Shrink permissions:** one execution role per function, scoped to one table and one secret.
7. **Log and alarm:** JSON access logs, WAF logs and a CloudWatch alarm on the BlockedRequests metric.

Without a token the script got 401 on every call. With a test token it got 403 for every patient except its own. When it sped up, the rate based rule blocked the IP after 500 requests and the alarm reached Esha's phone within minutes.

> 💡 **What changed**
> 
> The API code barely changed. What changed was that every request now had to answer four separate questions, and the answer to "can you see this record?" came from a signed token, not from a number in the URL.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: an API key identifies an app and should only meter or limit it.
- Reality: HTTPS protects data in transit, not who can request it.
- Reality: WAF stops bad patterns and floods, but not a valid user reading other users' data.
- Reality: authorization checks must run in your code on every object.

**❌ Cons**

- Myth: an API key in the app is enough security.
- Myth: the API uses HTTPS, so it is secure.
- Myth: once WAF is on, the API is protected.
- Myth: a signed in user can be trusted with any ID they send.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shipping secrets inside a mobile app | Anyone can extract them from the APK | Use user sign in and short lived tokens |
| Trusting the ID in the URL | Users read each other's records | Compare it with the token's sub claim |
| Turning on WAF managed rules straight in block mode | Real traffic gets 403 and support calls start | Run in count mode first, then block |
| One shared role for all functions | One bug exposes every table | One narrow role per function |
| No access logs | You cannot tell what was read after a breach | Enable JSON access logs with the caller's sub |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you secure a public REST API on AWS? | WAF, Cognito or Lambda authorizer, throttling, validation, least privilege, logs |
| Are API keys enough for authentication? | No; they identify apps, AWS says not to use them for auth, use them with usage plans |
| What is broken object level authorization? | A user changes an ID and gets someone else's data; fix with ownership checks |
| In what order are the checks applied? | WAF first, then authorizer, then throttling and the backend |

#### A weak answer and a strong one

> I would put an API key on the API and use HTTPS so that it is secure.

> I think in layers. AWS WAF on the stage with managed rules and a per IP rate rule, a Cognito authorizer so every call carries a signed JWT, stage throttling and usage plans for partners, and request validation. In Lambda I check that the token's sub owns the record, and each function has a role scoped to one table and one secret from Secrets Manager. JSON access logs and CloudTrail give me the audit trail. I rebuilt an API like this after a scraping incident where a leaked API key exposed records.

The strong answer names each layer, what it stops and the one check only your code can do.

---

## 11. Try This Today

Build a tiny protected API in about 45 minutes. Cognito and API Gateway calls at this scale cost nothing or a few rupees; delete everything when you finish.

- **Create a user pool:** in the Cognito console with an app client, and create one test user.
- **Create a REST API:** with one GET method using a mock integration that returns a fixed JSON body, and deploy it to a stage.
- **Add the authorizer:** of type Cognito user pool, attach it to the method, redeploy, and call it with curl with and without a token.
- **Set throttling:** to a rate of 1 and burst of 1 on the stage, then fire ten quick calls in a loop and count the 429s.

---

## 12. Key Takeaways

- Secure an API in layers: WAF, authentication, throttling, validation, authorization in code and least privilege IAM.
- API keys are for metering and usage plans, never for proving who a user is.
- AWS WAF runs before authorizers, so cheap checks drop junk traffic first.
- Always check that the token's identity owns the record being requested.
- JSON access logs with the caller's sub, plus CloudTrail, make incidents answerable.
- Next up is **Scale an E-commerce Application**, which takes a store from a single server to a setup that survives sale day traffic.
