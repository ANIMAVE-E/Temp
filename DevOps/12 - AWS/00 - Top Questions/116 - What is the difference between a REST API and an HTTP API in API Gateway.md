# What is the difference between a REST API and an HTTP API in API Gateway

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-rest-api-and-an-http-api-in-api-gateway

#### **Interviewer:**

What is the difference between a REST API and an HTTP API in API Gateway?

#### **Himanshu:**

REST API offers the full feature set including request validation and API keys while HTTP API is a simpler lower cost lower latency option.

HTTP API trades some advanced features for meaningfully better performance and lower pricing for straightforward use cases.

#### **Interviewer:**

Why would a team accept HTTP API's reduced feature set in exchange for those performance and cost benefits?

#### **Himanshu:**

- Many APIs never truly need REST API's more advanced features in practice
- Lower latency directly improves the user facing experience for latency sensitive applications
- Lower cost matters meaningfully at scale where API Gateway request volume drives real spend

#### **Interviewer:**

What specific REST API feature would force a team to choose it over the simpler HTTP API option?

#### **Himanshu:**

Needing built in request validation or usage plans with API keys directly at the gateway layer requires REST API specifically.

Those features are not available on HTTP API which is why understanding real requirements matters before choosing between them.

#### **Interviewer:**

Would you default to HTTP API for new projects unless a specific feature requirement demands REST API instead?

#### **Himanshu:**

Yes defaulting to HTTP API for its performance and cost benefits makes sense unless a concrete feature truly requires REST API.

Starting simple and only reaching for the more feature rich option when a real need arises avoids unnecessary complexity upfront.

#### **Interviewer:**

Have you chosen between REST API and HTTP API for a real project and had that choice meaningfully affect cost or performance?

#### **Himanshu:**

Yes migrating a high traffic API from REST API to HTTP API measurably reduced both latency and monthly API Gateway cost.

The original REST API choice had been made without a real need for its advanced features that HTTP API simply did not provide.

That migration reinforced why defaulting to the simpler option unless proven otherwise tends to be the more efficient starting choice.
