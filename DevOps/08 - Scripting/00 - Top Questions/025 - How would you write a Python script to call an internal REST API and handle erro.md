# How would you write a Python script to call an internal REST API and handle errors gracefully

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-call-an-internal-rest-api-and-handle-errors-gracefully

#### **Interviewer:**

How would you write a Python script to call an internal REST API and handle errors gracefully?

#### **Himanshu:**

Using a HTTP client library wrapped in a function that checks the response status and raises a clear error on failure.

Catching network level exceptions separately from API level error responses so each failure mode gets handled appropriately.

#### **Interviewer:**

Why would you distinguish between a network failure and an API returning an error response?

#### **Himanshu:**

- A network failure often deserves an automatic retry since it could be transient
- An API returning a client error like a bad request usually should not be retried blindly
- Treating both the same way risks either wasting retries or giving up too early

#### **Interviewer:**

What would you include in an error message when a call to the internal API fails?

#### **Himanshu:**

The endpoint called the actual status code returned and any error body the API provided for real context.

That detail turns a vague failure into something actionable for whoever reads the error later.

#### **Interviewer:**

Would you retry every failed call automatically or only certain kinds of failures?

#### **Himanshu:**

Only transient failures like timeouts or server errors. A client error usually indicates a real bug worth fixing rather than retrying.

Automatically retrying a broken request would just waste time without ever succeeding.

#### **Interviewer:**

Have you built a script calling an internal API with this kind of graceful error handling before?

#### **Himanshu:**

Yes a script calling our internal deployment API needed clear handling for both network issues and API level errors.

Separating retryable failures from real client errors made the script's behavior predictable and its error messages useful.

That clear separation saved debugging time later since failures pointed directly at the actual root cause rather than a vague exception.
