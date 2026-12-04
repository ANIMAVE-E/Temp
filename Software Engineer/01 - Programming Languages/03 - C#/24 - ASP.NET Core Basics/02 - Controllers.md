# Controllers

*C# › ASP.NET Core Basics*

Source: https://algorithmxlr8.io/languages/csharp/module-24-aspdotnet-core-basics/csharp-controllers

Controllers are classes that group related endpoints for one resource. Each public method is an action that handles one route and HTTP method. They are the traditional way to build larger APIs in ASP.NET Core and they sit on the same routing and JSON engine as minimal APIs.

![A GET request for /api/cane/2 goes through MapControllers and attribute routing to the GetById action of CaneController which returns 200 with the delivery as JSON](../images/csharp-controllers/overview.png)

*A request reaches a controller action through attribute routing*

This lesson builds a cane delivery API with one controller. You will learn attribute routing and the ApiController behaviours and the ActionResult return type. You will also see automatic model validation return status 400.

---

## 1. Why Controllers

As an API grows a single Program.cs gets crowded.

### 1.1 A story from Kashipur

> 💡 **Step by Step**
> 
> - Nidhi works at a sugar mill near Kashipur that records cane deliveries from hundreds of farmers.
> - The first API was a long Program.cs with endpoints for farmers and deliveries and payments mixed together.
> - Vivek moved each resource into its own controller class with its own routes and validation.
> - New developers could now find the delivery code in one file named after the resource.

### 1.2 Minimal API or controllers

Both are fully supported. Minimal APIs suit small services and microservices. Controllers suit large APIs with many endpoints and shared filters and conventions.

> 💡 **Think of It Like This**
> 
> Think of a mill office with separate counters for weighing and payments and complaints. Each counter has a sign and its own clerk who handles only that kind of work.
> 
> **Each counter is a controller. The sign above it is the route prefix. Each task the clerk does is an action method.**

---

## 2. Building a Controller

Two lines in Program.cs switch controllers on.

```bash
dotnet new webapi -n CaneApi --use-controllers
cd CaneApi
dotnet run --urls http://localhost:5000
```

Replace the template Program.cs with this file.

```csharp
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();

var app = builder.Build();
app.MapControllers();
app.Run();
```

`AddControllers` registers the controller services and `MapControllers` adds a route for every attribute routed action.

### 2.1 Key attributes and types

| Item | Purpose |
|---|---|
| `[ApiController]` | Turns on automatic validation and body binding |
| `[Route("api/[controller]")]` | Sets the route prefix from the class name |
| `[HttpGet]` and `[HttpPost]` | Map an action to an HTTP method |
| `ControllerBase` | Gives helpers like Ok and NotFound and CreatedAtAction |
| `ActionResult<T>` | Returns either a T or any status result |

---

## 3. Attribute Routing

Routes are built from attributes on the class and the method.

![The Route attribute api/ controller  combines with the class name CaneController without the Controller suffix to make api/Cane and HttpGet with id adds api/Cane/{id:int}](../images/csharp-controllers/route.png)

*How the controller route is built*

Routing is not case sensitive so a client can call `/api/cane`. Renaming the class changes the route which is why some teams write the prefix out in full. An action can also add its own template such as `{id:int}` which is appended to the prefix.

---

## 4. Automatic Validation

ApiController checks validation attributes before your action runs.

![A POST with quintals 900 is checked by ApiController against Range 1 to 500 and when invalid it returns 400 with problem details JSON and the action never runs](../images/csharp-controllers/validate.png)

*Invalid input is rejected before the action*

Attributes like `[Required]` and `[Range]` on the input record describe the rules. The response body follows the problem details standard and lists each failing field.

---

## 5. A Full Demo

Save this file as `Controllers/CaneController.cs`. It needs .NET 10 or newer.

```csharp
using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;

namespace CaneApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CaneController : ControllerBase
{
    private static readonly List<Delivery> Deliveries =
    [
        new(1, "Ramesh", 42),
        new(2, "Suman", 37),
    ];

    [HttpGet]
    public IEnumerable<Delivery> GetAll() => Deliveries;

    [HttpGet("{id:int}")]
    public ActionResult<Delivery> GetById(int id)
    {
        var delivery = Deliveries.FirstOrDefault(d => d.Id == id);
        if (delivery is null)
        {
            return NotFound();
        }
        return delivery;
    }

    [HttpPost]
    public ActionResult<Delivery> Create(NewDelivery input)
    {
        var delivery = new Delivery(Deliveries.Count + 1, input.Farmer, input.Quintals);
        Deliveries.Add(delivery);
        return CreatedAtAction(nameof(GetById), new { id = delivery.Id }, delivery);
    }
}

public record Delivery(int Id, string Farmer, int Quintals);

public record NewDelivery([Required] string Farmer, [Range(1, 500)] int Quintals);
```

Run the app and call it from a second terminal.

```bash
curl -s http://localhost:5000/api/cane
curl -s http://localhost:5000/api/cane/2
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5000/api/cane/5
curl -s -X POST http://localhost:5000/api/cane -H "Content-Type: application/json" -d '{"farmer":"Kailash","quintals":55}'
curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:5000/api/cane -H "Content-Type: application/json" -d '{"farmer":"Kailash","quintals":900}'
```

Each response is shown on its own line.

```plaintext
[{"id":1,"farmer":"Ramesh","quintals":42},{"id":2,"farmer":"Suman","quintals":37}]
{"id":2,"farmer":"Suman","quintals":37}
404
{"id":3,"farmer":"Kailash","quintals":55}
400
```

1. GetAll returns both deliveries as a JSON array.
2. GetById finds delivery 2 and the plain value becomes a 200 response.
3. Delivery 5 is missing so the action returns NotFound which is 404.
4. A valid POST creates delivery 3 and CreatedAtAction sets status 201 and a Location header.
5. 900 quintals breaks the Range rule so the request stops with 400.

Try these changes yourself.

- Post an empty farmer name and look at the problem details body.
- Add an HttpDelete action that removes a delivery by id.
- Change the route prefix to `api/deliveries` and update the curl calls.

---

## 6. Common Mistakes

These cause confusing 404 and 405 errors.

- Forgetting AddControllers or MapControllers so no action is reachable.
- Leaving out the HTTP method attribute on an action.
- Inheriting from Controller instead of ControllerBase in an API with no views.
- Checking ModelState by hand when ApiController already does it.
- Storing shared data in static fields that many requests change at once.

> **Golden Rule**
> 
> Give each resource its own controller with ApiController and attribute routes. Return ActionResult of T so every action can send the right status code.

---

## 7. Interview Questions

Controller questions are standard for ASP.NET Core roles.

| Question | Short answer |
|---|---|
| What does ApiController add? | Automatic 400 on invalid models and body binding rules |
| ControllerBase versus Controller? | Controller adds view support which APIs do not need |
| What does [controller] in a route mean? | The class name without the Controller suffix |
| Why return ActionResult of T? | It allows either the value or a status result like NotFound |
| What does CreatedAtAction do? | Returns 201 with a Location header pointing at another action |

---

## 8. Quick Revision

Remember these points.

- A controller groups the endpoints for one resource in one type.
- AddControllers and MapControllers switch them on.
- Route and HttpGet attributes build each route.
- ApiController validates input and returns 400 automatically.
- ActionResult of T returns data or a status result.

The next lesson **Dependency Injection** shows how controllers and handlers get the services they need.

