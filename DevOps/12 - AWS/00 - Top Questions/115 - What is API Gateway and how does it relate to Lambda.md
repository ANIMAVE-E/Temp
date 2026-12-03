# What is API Gateway and how does it relate to Lambda

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-api-gateway-and-how-does-it-relate-to-lambda

#### **Interviewer:**

What is API Gateway and how does it relate to Lambda?

#### **Himanshu:**

API Gateway is a managed service exposing HTTP endpoints that can route requests directly to backend services like Lambda.

It commonly pairs with Lambda to build serverless APIs where API Gateway handles the HTTP layer and Lambda handles the actual logic.

#### **Interviewer:**

Why does pairing API Gateway with Lambda specifically appeal to teams building serverless applications?

#### **Himanshu:**

- Neither component requires managing any underlying server infrastructure directly
- API Gateway handles concerns like authentication throttling and request validation that Lambda would otherwise need to handle itself
- That separation lets Lambda functions stay focused purely on business logic rather than HTTP protocol details

#### **Interviewer:**

What HTTP layer concerns does API Gateway handle that would otherwise need custom implementation inside each Lambda function?

#### **Himanshu:**

Request validation authentication throttling and CORS handling can all be configured at the API Gateway layer directly.

Handling those concerns centrally avoids duplicating the same boilerplate logic across every individual Lambda function.

#### **Interviewer:**

Would you always use API Gateway in front of a Lambda function or are there scenarios where it is unnecessary?

#### **Himanshu:**

A Lambda function triggered by an event source other than HTTP like a queue would have no need for API Gateway at all.

API Gateway specifically matters for exposing Lambda functionality through a standard HTTP interface for external clients.

#### **Interviewer:**

Have you built a serverless API pairing API Gateway and Lambda and had API Gateway handle a concern you would otherwise have coded manually?

#### **Himanshu:**

Yes API Gateway's built in request validation caught malformed requests before they ever reached the Lambda function itself.

Handling that validation at the gateway layer meant every Lambda function behind it could assume clean well formed input.

That separation simplified each function's code significantly compared to duplicating validation logic across every single one.
