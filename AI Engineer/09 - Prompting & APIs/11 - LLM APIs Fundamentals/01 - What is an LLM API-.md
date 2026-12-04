# What is an LLM API?

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/what-is-an-llm-api

This lesson starts a new module LLM APIs Fundamentals. The previous module on prompt evaluation showed how to measure prompts. Now the focus moves to the practical mechanics of sending those prompts to a model over an API. It begins with the basic question: what is an LLM API and why does this way of using a model matter?

![Application code sending a request the LLM API processing the request and running the model resulting in a generated response returned to the application](../images/what-is-an-llm-api/1785909661460-343214258.png)

*This is exactly what an LLM API does: taking a request from an application running the model on a provider's infrastructure and returning a generated response.*

---

## 1. Introduction

### 1.1 What is it?

An LLM API is a service that lets an application send a prompt over the internet to a hosted language model and receive a generated response back without running the model itself.

### 1.2 Why does it exist?

LLM APIs exist because running a large language model directly requires significant specialized hardware and infrastructure most applications should not need to manage themselves.

### 1.3 Why should you learn it?

Nearly every real-world AI application is built on top of an LLM API making this the essential practical foundation for everything else covered in this category.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant does not need to grow its own wheat and mill its own flour to serve bread it simply orders from a specialized supplier. An LLM API lets a developer similarly use a powerful model without building and running it themselves.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small startup wanted to build an AI feature but had neither the budget nor the expertise to run large models on their own hardware. Using an LLM API let them build and ship the feature in days instead of months.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Everything covered in earlier modules prompting techniques structured outputs and evaluation ultimately gets applied through exactly this kind of API call making this the practical mechanism tying it all together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LLM API | A service letting applications send prompts to a hosted model over the internet |
| Provider | The company hosting and running the model behind an LLM API |
| Endpoint | The URL a request is sent to such as https://api.openai.com/v1/chat/completions |
| Request and response | The JSON body you send (model messages settings) and the JSON the provider returns (generated text and usage) |
| Token | A small piece of text (roughly three quarters of an English word). Input and output tokens are what you are billed for |

### 3.2 Fundamental principles

Running a model locally requires your own GPUs and setup. An LLM API lets you send a request while the provider handles the infrastructure. Two facts shape everything you build on top of it. First the API is stateless: the model does not remember your earlier requests so a chat app must send the conversation history again with every call. Second you pay per token for both the input you send and the output you get back so long prompts and long histories cost real money.

![Running a model locally requiring your own hardware and setup compared with an LLM API letting you send a request while the provider handles all the infrastructure](../images/what-is-an-llm-api/1785909663588-761217667.png)

*This comparison shows exactly why LLM APIs have become the standard way most applications access powerful language models.*

### 3.3 Important components

- An endpoint the specific address an application sends requests to.
- Authentication covered later in this module verifying who is making the request.
- A request and response format structuring how prompts go in and results come back.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The application sends an HTTP request with a prompt.
> - The provider's servers run the model against that prompt.
> - The model generates a response.
> - The response is returned to the application as structured data.

### 4.2 Internal processing

The application sends an HTTP request with a prompt the provider's servers run the model against that prompt the model generates a response and that response gets returned to the application as structured data.

![Application sending an HTTP request with a prompt provider's servers running the model model generating a response response returned as structured data](../images/what-is-an-llm-api/1785909665239-201115805.png)

*This flow is exactly what happens technically every single time an application makes a call to an LLM API.*

### 4.3 Data flow

An LLM API call has three parts. Authentication is an API key sent in a header that identifies your account. The body holds the model name and the messages with roles such as system and user. It also holds generation settings such as the maximum number of output tokens and the temperature. The response returns the generated message a finish reason (for example stop when the answer is complete or length when it hit the token limit) and a usage section with the token counts.

| Request field | What it does |
|---|---|
| model | Which model should answer such as gpt-4.1-mini |
| messages | The conversation so far as a list of role and content pairs |
| max_completion_tokens | Upper limit on output tokens which also caps cost |
| temperature | Higher values give more varied answers and lower values give more predictable ones |

![What an LLM API call typically includes including authentication identifying who is making the request the prompt or messages being sent and parameters controlling generation behavior](../images/what-is-an-llm-api/1785909666799-766106988.png)

*Recognizing these parts together is exactly what a developer needs to understand to construct a real API call successfully.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer building an AI-powered application sends requests to a provider's LLM API. The provider's infrastructure runs the model and returns a response that the application then uses to power its own features.

![A developer building an AI-powered application application sending requests to a provider's LLM API provider's infrastructure running the model and returning a response application using the response for its own features](../images/what-is-an-llm-api/1785909668368-954012038.png)

*This end-to-end view is exactly the standard architecture behind nearly every AI-powered application built today.*

### 5.2 Component interaction

- The next lesson covers API architecture how these APIs are structured and organized.
- This connects directly to everything covered in earlier modules of this category since prompts structured outputs and evaluation all get delivered through exactly this API mechanism.
- It also connects to OpenAI APIs Anthropic APIs and Google Gemini APIs all covered later in this category as concrete specific implementations of this general concept.

### 5.3 Scalability considerations

Since the provider handles all underlying infrastructure an application using an LLM API can scale its own usage without needing to manage additional model-serving hardware itself.

### 5.4 Where it fits in production

Production applications almost universally rely on an LLM API as their primary way of accessing model capabilities rather than self-hosting a model directly.

---

## 6. Examples

### 6.1 Beginner example

Send one user message such as "What is the capital of France?" and read the generated answer from the response. Nothing else is needed for a first call.

### 6.2 Intermediate example

Send a system message that sets the assistant's behaviour together with the user message. Set max_completion_tokens and temperature. Then read the answer the finish reason and the token usage from the response so you can log the cost of each call.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform sends every incoming customer message to an LLM API receiving generated responses that power its entire AI assistant feature without running any model infrastructure itself.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example that builds the exact JSON body a chat completions endpoint expects and reads a response with the same shape a real provider returns. The provider call is faked so you can run it without an API key.

```python
import json


def build_request(user_message, model="gpt-4.1-mini", max_completion_tokens=100):
    return {
        "model": model,
        "messages": [
            {"role": "system", "content": "You are a helpful assistant. Answer in one sentence."},
            {"role": "user", "content": user_message},
        ],
        "max_completion_tokens": max_completion_tokens,
        "temperature": 0.2,
    }


def fake_provider(request):
    return {
        "id": "chatcmpl-demo123",
        "model": request["model"],
        "choices": [
            {
                "index": 0,
                "message": {"role": "assistant", "content": "The capital of France is Paris."},
                "finish_reason": "stop",
            }
        ],
        "usage": {"prompt_tokens": 27, "completion_tokens": 8, "total_tokens": 35},
    }


request = build_request("What is the capital of France?")
print("Request body sent to POST /v1/chat/completions:")
print(json.dumps(request, indent=2))

response = fake_provider(request)
print("Answer:", response["choices"][0]["message"]["content"])
print("Finish reason:", response["choices"][0]["finish_reason"])
print("Tokens billed:", response["usage"]["total_tokens"])
```

Running this prints:

```text
Request body sent to POST /v1/chat/completions:
{
  "model": "gpt-4.1-mini",
  "messages": [
    {
      "role": "system",
      "content": "You are a helpful assistant. Answer in one sentence."
    },
    {
      "role": "user",
      "content": "What is the capital of France?"
    }
  ],
  "max_completion_tokens": 100,
  "temperature": 0.2
}
Answer: The capital of France is Paris.
Finish reason: stop
Tokens billed: 35
```

The same call to the real API using the official OpenAI Python SDK looks like this. It reads your key from the OPENAI_API_KEY environment variable.

```python
from openai import OpenAI

client = OpenAI()

response = client.chat.completions.create(
    model="gpt-4.1-mini",
    messages=[
        {"role": "system", "content": "You are a helpful assistant. Answer in one sentence."},
        {"role": "user", "content": "What is the capital of France?"},
    ],
    max_completion_tokens=100,
    temperature=0.2,
)

print(response.choices[0].message.content)
print(response.usage.prompt_tokens, response.usage.completion_tokens)
```

Under the hood the SDK sends a normal HTTPS request. You can make the same call with curl:

```bash
curl https://api.openai.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -d '{"model": "gpt-4.1-mini", "messages": [{"role": "user", "content": "What is the capital of France?"}]}'
```

### 7.2 Code explanation

- build_request creates the JSON body: the model name the messages with roles and the generation settings.
- fake_provider returns a dictionary with the same fields a real chat completions response has: choices with the message and finish reason plus usage with token counts.
- The SDK version does the same thing for real. The SDK adds the API key header sends the request and gives you typed objects such as response.choices[0].message.content.
- The curl version shows that an LLM API is just HTTP and JSON so any language can call it.

### 7.3 Best coding practices

- Use the provider's official SDK covered later in this module rather than constructing raw requests manually in production code.
- Handle network errors and API failures gracefully since a real API call can fail for many reasons beyond your control.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI Anthropic and Google Gemini SDKs all covered later in this category providing convenient access to specific provider APIs.
- The requests library in Python and similar HTTP client libraries useful for calling any REST-based LLM API directly.

### 8.2 Frameworks

LangChain and LiteLLM covered later in this category provide a unified interface across multiple different LLM API providers.

### 8.3 Tools

API testing tools like Postman are useful for exploring and testing an LLM API's behavior before writing application code.

### 8.4 When to use each

Use an LLM API for nearly any application needing language model capabilities reserving self-hosting for specific cases needing full infrastructure control.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- LLM APIs remove the need to manage complex expensive model-serving infrastructure yourself.
- They let a team focus on building application features rather than infrastructure.

### 9.2 Drawbacks

- Using an LLM API means depending on a third-party provider's availability and pricing.
- Sending data to an external API raises data privacy considerations for sensitive information.

### 9.3 Trade-offs

LLM APIs trade some infrastructure control and data locality for dramatically simpler faster access to powerful model capabilities.

### 9.4 Common mistakes

- Not handling API errors or rate limits gracefully letting a temporary provider issue break the application.
- Sending genuinely sensitive data to an API without reviewing the provider's data handling policies first.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses an official provider SDK for reliability and convenience rather than constructing raw API requests by hand.

### 10.2 Optimization techniques

Combine LLM API usage with the token and cost optimization techniques covered in an earlier category module since API usage is billed based on tokens consumed.

### 10.3 Performance recommendations

Implement proper error handling and retries for API calls since network issues and rate limits are a normal part of working with any external API.

---

## 11. Real Company Usage

### 11.1 Google

Google provides the Gemini API letting developers access its models without running them locally.

### 11.2 OpenAI

OpenAI's API is one of the most widely used LLM APIs powering countless AI applications.

### 11.3 Meta

Meta releases Llama models with open weights. Developers can run them through cloud providers such as Amazon Bedrock and Azure or through Meta's own Llama API.

### 11.4 Anthropic

Anthropic offers its Claude models through the Messages API. The idea is the same as other providers: send messages and settings and receive generated content with token usage.

### 11.5 Amazon

Amazon provides Bedrock an LLM API service offering access to multiple different model providers.

### 11.6 Microsoft

Microsoft offers Azure OpenAI in Azure AI Foundry which serves OpenAI models from Azure data centres with Azure security and billing.

### 11.7 Production architecture

A typical production architecture calls an LLM API through a provider SDK with proper error handling retries and monitoring around every request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that constructs an LLM API request and simulates the request-response cycle including basic error handling.

### 12.2 Step-by-step implementation

1. Write a function constructing a structured API request.
2. Simulate sending the request and receiving a response.
3. Add basic error handling for a simulated failure case.
4. Test with both a successful and a failing simulated request.

### 12.3 Production-ready approach

A production-ready approach uses an official provider SDK implements robust error handling and retries and monitors API usage and cost continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an application crashing or hanging when an API call fails or times out because no error handling was implemented.

### 13.2 Debugging techniques

When an API call fails unexpectedly check the response status code and error message that usually indicate the specific cause.

### 13.3 Monitoring

Monitor API call success rate latency and cost continuously since these directly reflect the health of a core dependency.

### 13.4 Logging

Log every API request and response excluding sensitive data supporting debugging and cost analysis.

### 13.5 Security

Never expose API keys in client-side code; route all LLM API calls through a secure backend covered further under API keys later in this module.

### 13.6 Cost optimization

Since LLM APIs bill based on token usage every optimization technique covered in an earlier category module directly reduces real API cost.

---

## 14. Summary

### 14.1 Key takeaways

- An LLM API lets an application send prompts to a hosted model and receive generated responses without running the model itself.
- The API is stateless so chat history must be sent with every request.
- You pay per input and output token so prompt length directly affects cost.

### 14.2 Important points to remember

- Use an official provider SDK rather than constructing raw requests by hand.
- Always implement proper error handling for API calls.
- The next lesson covers API architecture how these APIs are structured and organized.

### 14.3 Quick revision

An LLM API lets an application send prompts to a hosted model over the internet and receive generated responses removing the need to manage model infrastructure directly. The next lesson covers API architecture how these APIs are structured and organized.

