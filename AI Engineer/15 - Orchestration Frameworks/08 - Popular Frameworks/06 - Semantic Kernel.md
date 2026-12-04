# Semantic Kernel

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/semantic-kernel

The previous lesson covered AutoGen letting multiple agents converse to solve a task. This lesson covers Semantic Kernel a framework focused on a different problem: integrating AI capability directly into an existing application rather than building a new standalone one.

![An existing application needing AI capability given it by Semantic Kernel integrating AI functions directly into that application resulting in AI capability available as a normal part of the application](../images/semantic-kernel/1785916467206-23721282.png)

*This is exactly what Semantic Kernel provides: integrating AI functions directly into an existing application as a normal part of its code.*

---

## 1. Introduction

### 1.1 What is it?

Semantic Kernel is an open source SDK from Microsoft for adding AI to applications written in C# Python and Java. You register your existing code as plugins and connect an AI service such as OpenAI or Azure OpenAI. The model can then call your functions through function calling and your application calls AI the same way it calls any other service.

The word kernel here does not mean an operating system kernel. In Semantic Kernel the Kernel is simply the central object that holds your AI services and your plugins and runs functions for you.

### 1.2 Why does it exist?

Most companies already have large applications in C# or Java with business logic tested over years. They want AI features such as summaries or a support assistant without rewriting that code in a new AI first stack. Semantic Kernel lets them expose existing methods to a model as plugins and keep their dependency injection logging and security setup.

### 1.3 Why should you learn it?

Many Indian IT services companies and global capability centres build on the Microsoft stack with .NET and Azure. Semantic Kernel is a common choice there. It also connects to enterprise AI applications covered in the previous module Building AI Applications with APIs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a new well-integrated feature to an existing building rather than constructing a whole new building next door is often the more practical choice. Semantic Kernel adds AI capability into an application the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A large company had an existing enterprise application and needed to add AI features without rewriting the whole system. Semantic Kernel let them integrate AI functions directly into their existing codebase.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> AutoGen covered in the previous lesson focuses on agent conversation. Semantic Kernel instead focuses on integration fitting AI capability naturally into an existing application's architecture.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Kernel | The central object that holds AI services and plugins and runs functions |
| AI service | A connector to a model provider such as OpenAIChatCompletion or AzureChatCompletion |
| Plugin | A class whose methods are marked with @kernel_function so the model can see and call them |
| Kernel function | One callable function inside a plugin. It can be native code or a prompt template |
| Function choice behavior | The setting that lets the model decide which functions to call. FunctionChoiceBehavior.Auto() is the common choice |
| Planner | The older component that generated a multi step plan. It is deprecated and replaced by automatic function calling |

### 3.2 Fundamental principles

A standalone AI script runs separately from the existing application. Semantic Kernel instead integrates AI functions directly into the application's own code.

![Standalone AI script running separately from the existing application compared with Semantic Kernel integrating AI functions directly into the application own code](../images/semantic-kernel/1785916469231-676623423.png)

*This comparison shows exactly what makes Semantic Kernel valuable: seamless integration instead of a separate standalone AI script.*

### 3.3 Important components

- The Kernel which holds services and plugins.
- AI service connectors for OpenAI Azure OpenAI and other providers.
- Plugins built from native functions in your code or from prompt templates.
- Filters that run before and after a function call for logging approval or blocking.
- The Agent Framework inside Semantic Kernel (ChatCompletionAgent and others) for agent style apps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create a Kernel and add an AI service.
> - Add your existing classes as plugins with @kernel_function on the methods the model may use.
> - Send a prompt with FunctionChoiceBehavior.Auto() in the execution settings.
> - The model asks for a function call and the kernel runs your code and returns the result to the model.
> - The model writes the final answer using that result.

### 4.2 Internal processing

When you invoke a prompt the kernel sends the prompt plus a JSON schema of every allowed plugin function to the model. The schema comes from the function name description and type hints. If the model replies with a function call the kernel finds the matching function runs it and sends the result back to the model. This loop can repeat several times before the model returns plain text.

![Defining AI-powered functions alongside regular code registering those functions with the kernel application calling AI functions the same way it calls regular functions AI capability working as a normal part of the application](../images/semantic-kernel/1785916470769-627851730.png)

*This flow is exactly the practical process behind integrating AI capability seamlessly into an existing application.*

### 4.3 Data flow

Data flows as KernelArguments into a function and a FunctionResult out of it. Prompt settings such as temperature and function choice travel inside the arguments. Chat history holds the user message the model's function call requests the function results and the final answer. Filters can see and change data at each step.

![Key Semantic Kernel features including plugins packaging AI functions for reuse across an application planners automatically sequencing functions to reach a goal and multi-language support working across different programming languages](../images/semantic-kernel/1785916472390-153886100.png)

*Recognizing these features together is exactly what a developer needs to understand what makes Semantic Kernel useful for integration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An existing enterprise application needing integrated AI capability defines and registers AI functions with Semantic Kernel. Application code calls these functions like any other part of the system and AI capability works seamlessly alongside existing application logic.

![An existing enterprise application needing integrated AI capability AI functions defined and registered with Semantic Kernel application code calling these functions like any other part of the system AI capability working seamlessly alongside existing application logic](../images/semantic-kernel/1785916474284-517237069.png)

*This end-to-end view is exactly how Semantic Kernel fits into a real existing application needing integrated AI capability.*

### 5.2 Component interaction

- Your application calls the kernel. The kernel calls the AI service. The AI service may ask for plugin functions which the kernel runs.
- Filters wrap every function call so you can log or block it.
- AutoGen from the previous lesson focuses on conversations between agents. Semantic Kernel focuses on plugging AI into an existing codebase.
- The next lesson covers PydanticAI for building type safe AI applications in Python.

### 5.3 Scalability considerations

Every enabled function adds its schema to each request which costs tokens and can confuse the model. Expose only the plugins a feature needs. Register the kernel through dependency injection in .NET or a factory in Python so each request gets a clean kernel.

### 5.4 Where it fits in production

Production applications use Semantic Kernel when adding AI capability into an existing enterprise system especially one already built in a supported language.

---

## 6. Examples

### 6.1 Beginner example

A support portal registers one native function get_order_status and lets the model call it when a customer asks where their order is.

### 6.2 Intermediate example

An HR app exposes three plugins: leave balance holiday calendar and policy search. With FunctionChoiceBehavior.Auto() the model calls leave balance and holiday calendar in one turn to answer Can I take leave on the Friday before Diwali. A filter logs every call with the employee id.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A typical enterprise setup is an internal .NET line of business app that adds a chat assistant. Existing service classes become plugins. Azure OpenAI is the AI service. Filters write every function call to the existing audit log so compliance teams can review what the assistant did.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a plain Python model of the idea with a fake model so it runs without an API key. It shows how a kernel turns decorated methods into tools and runs the one the model picks.

```python
import inspect


def kernel_function(description):
    def wrap(func):
        func.description = description
        return func
    return wrap


class OrderPlugin:
    ORDERS = {"1234": "out for delivery", "5678": "packed at the Pune warehouse"}

    @kernel_function("Get the delivery status of an order by its id")
    def get_order_status(self, order_id: str) -> str:
        return self.ORDERS.get(order_id, "not found")


class Kernel:
    def __init__(self):
        self.functions = {}

    def add_plugin(self, plugin, plugin_name):
        for name, method in inspect.getmembers(plugin, inspect.ismethod):
            if hasattr(method, "description"):
                self.functions[f"{plugin_name}-{name}"] = method

    def describe(self):
        return [f"{name}: {fn.description}" for name, fn in self.functions.items()]

    def invoke(self, full_name, **kwargs):
        return self.functions[full_name](**kwargs)


def fake_model(question, tools):
    if "order" in question.lower():
        order_id = "".join(ch for ch in question if ch.isdigit())
        return {"call": "orders-get_order_status", "args": {"order_id": order_id}}
    return {"answer": "I can only help with orders."}


kernel = Kernel()
kernel.add_plugin(OrderPlugin(), plugin_name="orders")
print("Tools the model sees:", kernel.describe())

question = "Where is my order 1234?"
decision = fake_model(question, kernel.describe())
status = kernel.invoke(decision["call"], **decision["args"])
print("Model chose:", decision["call"], decision["args"])
print("Final answer: Your order 1234 is", status)
```

Output:

```text
Tools the model sees: ['orders-get_order_status: Get the delivery status of an order by its id']
Model chose: orders-get_order_status {'order_id': '1234'}
Final answer: Your order 1234 is out for delivery
```

Now the real Semantic Kernel Python API. Install it with pip install semantic-kernel and set OPENAI_API_KEY. This calls a paid model so the exact wording of the reply will vary.

```python
import asyncio

from semantic_kernel import Kernel
from semantic_kernel.connectors.ai.function_choice_behavior import FunctionChoiceBehavior
from semantic_kernel.connectors.ai.open_ai import OpenAIChatCompletion, OpenAIChatPromptExecutionSettings
from semantic_kernel.functions import KernelArguments, kernel_function


class OrderPlugin:
    ORDERS = {"1234": "out for delivery", "5678": "packed at the Pune warehouse"}

    @kernel_function(name="get_order_status", description="Get the delivery status of an order by its id")
    def get_order_status(self, order_id: str) -> str:
        return self.ORDERS.get(order_id, "not found")


async def main():
    kernel = Kernel()
    kernel.add_service(OpenAIChatCompletion(ai_model_id="gpt-4o-mini"))
    kernel.add_plugin(OrderPlugin(), plugin_name="orders")

    settings = OpenAIChatPromptExecutionSettings(function_choice_behavior=FunctionChoiceBehavior.Auto())
    result = await kernel.invoke_prompt(
        "Where is my order 1234? Answer in one short sentence.",
        arguments=KernelArguments(settings=settings),
    )
    print(result)


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- In the simulation add_plugin collects methods that carry a description and names them plugin-function which matches how Semantic Kernel names functions for the model.
- In the real code @kernel_function gives the function a name and description. Type hints become the parameter schema.
- kernel.add_service registers the chat model and kernel.add_plugin registers your class under the name orders.
- FunctionChoiceBehavior.Auto() lets the model call any registered function. Without it the model only sees text.
- invoke_prompt runs the full loop and returns the final answer after any function calls.

### 7.3 Best coding practices

- Write clear function descriptions because the model chooses functions from them.
- Keep plugin functions small and side effect free where possible. Put approval filters on functions that change data.
- Use type hints on every parameter so the schema is correct.
- Use automatic function calling instead of the old planners.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- semantic-kernel on PyPI for Python.
- Microsoft.SemanticKernel on NuGet for C# and .NET.
- The Java SDK for teams on the JVM.
- Connectors for OpenAI Azure OpenAI and other model providers and for vector stores used in RAG.

### 8.2 Frameworks

Microsoft Agent Framework is Microsoft's newer framework that brings Semantic Kernel and AutoGen together. Microsoft presents it as the successor to both so check the official docs before starting a large new project. The plugin and function calling ideas you learn here carry over directly.

### 8.3 Tools

Semantic Kernel emits OpenTelemetry traces and logs so calls show up in Azure Application Insights or any tracing tool. In .NET it plugs into the standard dependency injection and logging setup.

### 8.4 When to use each

Use Semantic Kernel when you are adding AI to an existing C# Java or Python application especially on Azure. Use LangChain or LangGraph when your team is Python first and wants a larger ecosystem of integrations. Use a plain provider SDK when you need one or two simple model calls.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Semantic Kernel integrates AI capability naturally into an existing application's own code.
- Its multi-language support fits well into diverse enterprise technology stacks.

### 9.2 Drawbacks

- It adds less value for a small Python script where a provider SDK is enough.
- The Python SDK often gets new features after the .NET SDK.
- APIs have changed across versions so old tutorials with planners or semantic functions may not run.

### 9.3 Trade-offs

Semantic Kernel trades some upfront learning investment for smooth natural AI integration into an existing application.

### 9.4 Common mistakes

- Following old tutorials that use planners or kernel.import_plugin style APIs that no longer exist.
- Exposing every plugin to every prompt which wastes tokens and confuses the model.
- Writing vague function descriptions so the model calls the wrong function.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice organizes AI functions into clear well-scoped plugins and calls them consistently through the kernel.

### 10.2 Optimization techniques

Enable only the functions a request needs. Use a smaller model for simple routing and a stronger one for final answers. Cache results of read only functions that are called often.

### 10.3 Performance recommendations

Test integrated AI functions within the context of the full existing application confirming they behave correctly alongside existing logic.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft builds and maintains Semantic Kernel as open source on GitHub and documents it on Microsoft Learn with samples for C# Python and Java.

### 11.2 Azure customers

Microsoft's own customer stories and samples show Semantic Kernel used with Azure OpenAI to add assistants to existing enterprise apps. The exact list changes so read current case studies before quoting a company name.

### 11.3 Microsoft Agent Framework

Microsoft Agent Framework combines Semantic Kernel's enterprise features with AutoGen's multi agent ideas. Teams already on Semantic Kernel get a migration path to it.

### 11.4 Production architecture

A typical setup creates a kernel per request through dependency injection adds Azure OpenAI as the service registers only the needed plugins adds filters for logging and approval and sends traces to the existing monitoring stack.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool implementing a basic kernel that registers and calls AI-style functions.

### 12.2 Step-by-step implementation

1. Run the simulation and add a second plugin function cancel_order.
2. Port it to Semantic Kernel with @kernel_function on both methods.
3. Enable FunctionChoiceBehavior.Auto() and ask questions that need each function.
4. Add a function invocation filter that prints every call before it runs.

### 12.3 Production-ready approach

A production-ready approach organizes functions into clear plugins calls them consistently through the kernel and tests them within the full existing application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the model never calling your function because function choice behavior was not set. Another is a function name mismatch because Semantic Kernel names functions as plugin name plus function name. A third is code copied from a 0.x tutorial that fails on the 1.x SDK.

### 13.2 Debugging techniques

Turn on logging to see the function schemas sent and the calls returned. Add a filter that prints arguments before each call. Check the function description if the model picks the wrong function.

### 13.3 Monitoring

Monitor the performance and reliability of integrated AI functions the same way you monitor the rest of the existing application.

### 13.4 Logging

Log calls to AI functions through the kernel supporting debugging alongside the rest of the existing application's logs.

### 13.5 Security

Treat every model chosen function call as untrusted input. Validate arguments check that the user is allowed to perform the action and require human approval for functions that change data or send money.

### 13.6 Cost optimization

Each function call adds a round trip to the model. Expose fewer functions keep descriptions short and return compact results so the follow up prompt stays small.

---

## 14. Summary

### 14.1 Key takeaways

- Semantic Kernel adds AI to existing C# Python and Java applications.
- Plugins expose your code to the model and automatic function calling runs it.
- Planners are deprecated. Use FunctionChoiceBehavior.Auto() instead.
- Microsoft Agent Framework is the successor that combines Semantic Kernel and AutoGen.

### 14.2 Important points to remember

- Write clear descriptions and type hints for every kernel function.
- Expose only the plugins a request needs and add filters for risky functions.
- The next lesson covers PydanticAI building type safe AI applications in Python.

### 14.3 Quick revision

Semantic Kernel holds AI services and plugins in a Kernel. The model calls your plugin functions through function calling and the kernel runs them. The next lesson covers PydanticAI building type safe AI applications in Python.

