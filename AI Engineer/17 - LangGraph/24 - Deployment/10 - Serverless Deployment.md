# Serverless Deployment

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/serverless-deployment-2

Every option so far in this module from Docker through Fly.io deploys a long running web server. Even Cloud Run's scale to zero keeps a server process alive while any traffic arrives. Serverless Deployment runs the graph as a function instead. A cloud provider such as AWS Lambda calls your handler once per event and you never manage a server or a container yourself.

This closes Module 24 on Deployment with the lightest option. It suits a graph that runs now and then or in response to specific events such as a schedule a queue message or a file upload rather than steady HTTP traffic.

![Serverless no server running at all between requests pay only for actual invocation time](../images/serverless-deployment-2/1786094118903-411123734.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a LangGraph agent that only needed to run once a day to summarise the previous day's data. It still ran as a Cloud Run service from four topics ago that mostly sat idle. They rewrote it as one AWS Lambda function started by a daily schedule. The service disappeared and they now pay only for the few seconds of actual execution each day.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph that runs rarely or only on specific events does not need even a scale to zero container service. A plain function invocation is lighter.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Serverless deployment runs the graph as a function that the cloud provider invokes per event with no server or container for you to manage. It fits infrequent or event driven work.

---

## 2. Core Concepts

### 2.1 A function not a service

A serverless function has no process you keep running. The provider creates an execution environment loads your code and calls the handler. After the call the environment is frozen and may be reused for the next call which is a warm start. When it is not reused or when traffic grows a new environment is created which is a cold start. Code at the top of the file such as building and compiling the graph runs once per cold start and is shared by every warm call.

### 2.2 Event triggers instead of HTTP routes

A serverless function can be triggered by an HTTP request like Module 23's endpoints. It can also be triggered by a schedule a queue message or a file upload. A long running service has no natural way to react to those events without extra glue code.

### 2.3 Cold starts magnified

A cold start loads the Python runtime and imports LangGraph and the model SDKs. That can take one to several seconds. On Lambda each execution environment handles one request at a time so a sudden burst of fifty requests can mean fifty cold starts. Cloud Run from four topics ago lets one instance serve many requests at once so the same burst causes far fewer cold starts.

### 2.4 When serverless genuinely fits

Serverless suits infrequent event driven or scheduled graph runs. There are hard limits to respect. A Lambda function can run for at most 15 minutes. An API Gateway HTTP API stops waiting for the response after about 30 seconds. Nothing in memory survives between invocations reliably so conversation state must live in a checkpointer backed by Module 22's PostgreSQL.

| Deployment Style | Best Fit |
|---|---|
| Containers on Kubernetes Cloud Run Railway Render or Fly.io | Continuous or predictable traffic and long requests |
| Serverless functions this topic | Infrequent scheduled or event driven runs under 15 minutes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow running a graph as a serverless function**
> 
> - Write a handler function that reads the incoming event and calls the graph's invoke.
> - Package the handler with its dependencies as a zip file or as a container image built from a Dockerfile like the one earlier in this module.
> - Deploy it and attach a trigger such as an HTTP endpoint a schedule or a queue.
> - The provider runs the function only when triggered and you pay nothing while it is idle.

![A request arriving the function starting graph.invoke running then the function stopping with zero cost until the next request](../images/serverless-deployment-2/1786094120922-843159698.png)

---

## 4. Architecture & System Design

### 4.1 No persistent process anywhere

A serverless deployment has no process for you to monitor or scale by hand. The provider creates execution environments as events arrive and removes them when they are idle. Your design work moves to the edges. Choose the triggers keep the package small and store every piece of state such as checkpoints and files in an external service.

---

## 5. Examples

### 5.1 A simple example

An AWS SAM template that deploys the handler as a Lambda function behind an HTTP API so each POST to /chat invokes the graph.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31

Resources:
  AgentFunction:
    Type: AWS::Serverless::Function
    Properties:
      Handler: app.handler
      Runtime: python3.12
      CodeUri: src/
      MemorySize: 1024
      Timeout: 29
      Events:
        Chat:
          Type: HttpApi
          Properties:
            Path: /chat
            Method: post
```

### 5.2 A slightly bigger example

A handler for a scheduled run plus an EventBridge Scheduler rule that invokes it every day at 9 AM India time (3:30 AM UTC) with no HTTP trigger at all.

```python
from my_agent import graph


def handler(event, context):
    result = graph.invoke(
        {"messages": [("user", "Summarise yesterday's orders in five bullet points")]}
    )
    return {"summary": result["messages"][-1].content}
```

```bash
aws scheduler create-schedule \
  --name daily-summary \
  --schedule-expression "cron(30 3 * * ? *)" \
  --flexible-time-window Mode=OFF \
  --target '{"Arn": "arn:aws:lambda:ap-south-1:123456789012:function:daily-summary", "RoleArn": "arn:aws:iam::123456789012:role/scheduler-invoke-role"}'
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common pattern looks like this. A LangGraph agent runs as an AWS Lambda function triggered whenever a new file lands in an S3 bucket from Module 22's Cloud Storage topic. It summarises each uploaded document as soon as it arrives. The function runs only for the few seconds each summary takes and costs nothing the rest of the time.

---

## 6. Code Implementation

An AWS Lambda handler that invokes the graph for an HTTP event. The compiled graph is imported from the module where the earlier lessons built it so it is created once per cold start and not on every request.

```python
import json

from my_agent import graph


def handler(event, context):
    body = json.loads(event.get("body") or "{}")
    result = graph.invoke({"messages": [("user", body["message"])]})

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"reply": result["messages"][-1].content}),
    }
```

---

## 7. Libraries & Ecosystem

- AWS Lambda Azure Functions and Google Cloud Run functions (earlier called Cloud Functions) which are the serverless offerings from the three clouds covered earlier in this module.
- AWS SAM or the Serverless Framework for defining functions and their triggers as code.
- EventBridge Scheduler SQS and S3 event notifications as the most common non HTTP triggers on AWS.
- A LangGraph checkpointer backed by Module 22's PostgreSQL so a conversation can continue across separate invocations.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- You pay only for invocation time which is the lowest cost for infrequent usage and exactly this topic's real-life example.
- Schedules queues and file uploads are natural triggers that a long running service does not handle as directly.
- No server container or scaling configuration to manage.

### 8.2 Limitations

- A burst of traffic causes many cold starts because each Lambda environment serves one request at a time.
- Hard time limits. Lambda stops at 15 minutes and API Gateway HTTP APIs stop waiting after about 30 seconds which is short for a multi step agent.
- No reliable in memory state between calls so every graph that needs memory must use an external checkpointer.
- A zip package is limited to 250 MB unzipped. Heavy ML libraries need a container image instead.

### 8.3 Alternatives to consider

For continuous or latency sensitive traffic the container based options earlier in this module such as Kubernetes Cloud Run Railway Render or Fly.io remain the better fit.

---

## 9. Best Practices

- Choose serverless for infrequent scheduled or event driven graph runs rather than as a default.
- Build and compile the graph at module level outside the handler so warm invocations reuse it.
- Keep dependencies small to shorten cold starts and raise the memory setting since Lambda gives more CPU with more memory.
- Set the function timeout above the graph's worst case run time and below the trigger's own limit.

---

## 10. Real Company Usage

Teams with infrequent or event driven agent workloads such as document summaries triggered by file uploads often choose serverless for its pay per invocation cost model.

Teams keep serverless for workloads that fit its time limits and cold start profile and use the container based options earlier in this module for everything else.

Triggering a function from Module 22's Cloud Storage events is a common pattern for document processing agents. For long agent runs a popular split is a fast HTTP function that drops a job on a queue and a worker function that runs the graph.

---

## 11. Hands-on Project

Here is a complete Lambda handler with a small graph. It handles base64 encoded bodies which API Gateway sends for some content types and rejects a request without a message. The block at the bottom lets you run it on your laptop with a fake event before deploying.

```python
import base64
import json
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph
from langgraph.graph.message import add_messages


class State(TypedDict):
    messages: Annotated[list, add_messages]


def respond(state: State) -> dict:
    last_message = state["messages"][-1].content
    return {"messages": [("assistant", f"You said: {last_message}")]}


builder = StateGraph(State)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)

graph = builder.compile()


def handler(event, context):
    raw = event.get("body") or "{}"
    if event.get("isBase64Encoded"):
        raw = base64.b64decode(raw).decode("utf-8")
    body = json.loads(raw)
    if "message" not in body:
        return {"statusCode": 400, "body": json.dumps({"error": "message is required"})}

    result = graph.invoke({"messages": [("user", body["message"])]})

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"reply": result["messages"][-1].content}),
    }


if __name__ == "__main__":
    fake_event = {"body": json.dumps({"message": "Namaste"}), "isBase64Encoded": False}
    print(handler(fake_event, None))
```

Running this file locally prints the response Lambda would return.

```text
{'statusCode': 200, 'headers': {'Content-Type': 'application/json'}, 'body': '{"reply": "You said: Namaste"}'}
```

To deploy it put the file in src/app.py with a requirements.txt that lists langgraph. Then run sam build and sam deploy --guided with the template from Section 5.1. The function exists only for the length of each invocation which is the zero idle cost model this topic describes.

---

## 12. Production Tips & Debugging

- Keep the deployment package small and dependencies minimal to reduce cold start latency.
- Use provisioned concurrency or Lambda SnapStart for Python for a function that cannot tolerate cold starts but still benefits from event driven triggers.
- For agent runs longer than about 30 seconds use a Lambda function URL or an asynchronous invocation instead of a synchronous API Gateway call.
- Read the function's CloudWatch logs and the Init Duration value in the REPORT line to see how long each cold start took.

> **Common mistake**
> 
> Deploying a graph with a multi minute workflow behind a synchronous HTTP trigger. The gateway times out after about 30 seconds and the function itself stops at its timeout. A workload like that needs an asynchronous trigger or a container based option from earlier in this module.

---

## 13. Summary

Serverless deployment runs the graph as a function that the cloud provider invokes per event with no server or container for you to manage. It fits infrequent or event driven work.

- You pay only for invocation time which is the lowest cost for infrequent usage.
- It suits scheduled and event driven triggers but not continuous traffic or runs longer than the platform limits.
- This closes Module 24 on Deployment. Module 25 on Security starts next with API Keys and how to protect the LLM provider's key that every deployment in this module needs.

