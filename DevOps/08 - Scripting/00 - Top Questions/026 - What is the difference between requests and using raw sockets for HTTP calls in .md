# What is the difference between requests and using raw sockets for HTTP calls in Python

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-requests-and-using-raw-sockets-for-http-calls-in-python

#### **Interviewer:**

What is the actual difference between using the requests library and raw sockets for HTTP calls in Python?

#### **Himanshu:**

Requests handles the entire HTTP protocol details for you returning a clean response object ready to use.

Raw sockets require manually building the HTTP request and parsing the raw response bytes yourself from scratch.

#### **Interviewer:**

Why would you ever choose raw sockets given how much more work that requires?

#### **Himanshu:**

- A specialized protocol scenario needing full control over the raw connection
- Learning or debugging exactly how HTTP works at the actual wire level
- An extremely constrained environment where adding the requests dependency is not possible

#### **Interviewer:**

For a typical automation script calling an internal API which would you recommend?

#### **Himanshu:**

Requests every time for a typical script. It handles connection pooling redirects and encoding correctly without reinventing anything.

Raw sockets would be reinventing a wheel that requests already handles reliably and battle tested across countless real use cases.

#### **Interviewer:**

What risk would writing your own raw socket HTTP client introduce compared to using requests?

#### **Himanshu:**

Subtle bugs in handling edge cases like chunked encoding redirects or connection reuse that requests already handles correctly.

Those edge cases are exactly where a hand rolled implementation is most likely to break in production.

#### **Interviewer:**

Have you seen a script hand rolling raw HTTP handling instead of using a proper library and what happened?

#### **Himanshu:**

Yes an old script built HTTP requests manually over raw sockets rather than using requests for some historical reason.

It broke on a redirect the original author had never tested for since the manual implementation did not handle it.

Rewriting it with requests fixed that immediately and removed an entire class of bugs the manual approach kept introducing.
