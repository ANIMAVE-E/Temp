# What is the difference between calling the Kubernetes API directly versus shelling out to kubectl

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-calling-the-kubernetes-api-directly-versus-shelling-out-to-kubectl

#### **Interviewer:**

What is the actual difference between calling the Kubernetes API directly versus shelling out to kubectl?

#### **Himanshu:**

Calling the API directly uses a client library returning structured objects rather than parsing kubectl's actual text output.

Shelling out to kubectl means invoking the CLI as a subprocess and parsing whatever text it prints back.

#### **Interviewer:**

Why would you prefer calling the API directly through a client library over shelling out to kubectl?

#### **Himanshu:**

- A client library returns structured data rather than fragile text needing manual parsing
- Error handling becomes real exceptions rather than parsing exit codes and stderr output
- It integrates more naturally into a larger Python or Go automation codebase

#### **Interviewer:**

Would you ever still prefer shelling out to kubectl despite those advantages of a client library?

#### **Himanshu:**

Yes for a quick script kubectl is often faster to write and already handles authentication the same way your local setup does.

A client library earns its place once the automation becomes more substantial or already lives inside a larger codebase.

#### **Interviewer:**

What risk does parsing kubectl's text output introduce that a structured client library call would not have?

#### **Himanshu:**

Kubectl's output format could change between versions silently breaking a script relying on exact text parsing.

A client library's structured response is far more stable across versions than parsing raw human readable CLI text.

#### **Interviewer:**

Have you migrated a script from shelling out to kubectl toward using a proper client library instead?

#### **Himanshu:**

Yes an early script parsed kubectl's text output which broke once a kubectl version changed its actual output formatting.

Rewriting it with the Kubernetes client library removed that fragility entirely by working with structured data instead.

That rewrite made the script far more resilient to future kubectl version changes going forward.
