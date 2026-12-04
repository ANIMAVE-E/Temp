# Minimal APIs

*C# › ASP.NET Core Basics*

Source: https://algorithmxlr8.io/languages/csharp/module-24-aspdotnet-core-basics/csharp-minimal-apis

Minimal APIs are the shortest way to build an HTTP API with ASP.NET Core. You map a URL and an HTTP method straight to a lambda in `Program.cs`. There are no controller classes and the whole service can fit on one screen.

![A curl request for GET /rooms/1 reaches the Kestrel web server where routing matches /rooms/{id:int} and a lambda handler finds room 1 and returns JSON with status 200](../images/csharp-minimal-apis/overview.png)

*A request flows from Kestrel through routing to a handler*

This lesson builds a small room booking API with GET and POST endpoints. You will see how route values and JSON bodies bind to parameters and how Results helpers set status codes. You will call every endpoint with curl.

---

## 1. The Problem Minimal APIs Solve

Many services only need a few endpoints and lots of ceremony slows them down.

### 1.1 A story from Haridwar

> 💡 **Step by Step**
> 
> - Garima manages a dharamshala in Haridwar where pilgrims book rooms through a partner app.
> - The partner needed a simple API to list rooms and add new ones.
> - Ashish wrote the whole API in one Program.cs file in an afternoon.
> - The partner app was calling it the same evening and the service runs on a small Linux machine.

### 1.2 Less code to start

Minimal APIs keep the same fast Kestrel server and routing and JSON support as the rest of ASP.NET Core. You add structure only when the service grows.

> 💡 **Think of It Like This**
> 
> Think of a reception desk with a board of pigeonholes. Each hole is labelled with a request type. A clerk reads the label on each slip and drops it into the matching hole where a helper handles it.
> 
> **The slips are HTTP requests. The labels are routes. The clerk is the routing system. Each helper is a lambda handler.**

---

## 2. Creating and Running the App

The web template gives you an empty app with one endpoint.

```bash
dotnet new web -n DharamshalaApi
cd DharamshalaApi
dotnet run --urls http://localhost:5000
```

The first lines of the run output confirm the address.

```plaintext
info: Microsoft.Hosting.Lifetime[14]
      Now listening on: http://localhost:5000
```

A few more startup lines follow. Leave this terminal running and use a second one for curl.

---

## 3. Mapping Endpoints

Each Map method pairs an HTTP method and a route with a handler.

### 3.1 The main methods

| Method | Handles |
|---|---|
| `MapGet` | Reading data |
| `MapPost` | Creating data |
| `MapPut` | Replacing data |
| `MapDelete` | Removing data |
| `MapGroup("/rooms")` | A shared prefix for related endpoints |

### 3.2 Binding parameters

ASP.NET Core fills handler parameters from the request automatically.

![The route value id from the URL and the JSON body with name and rate are model bound into the handler parameters int id and NewRoom so your code works with typed values](../images/csharp-minimal-apis/binding.png)

*Model binding turns request parts into parameters*

Simple types like int come from the route or query string. A record or class parameter is read from the JSON body. The `{id:int}` constraint means the route only matches whole numbers.

---

## 4. Returning Results

Handlers can return a plain value or a Results helper.

![A handler returns Results.Ok with 200 and JSON when found and Results.NotFound with 404 when missing and Results.Created with 201 and a Location header when created](../images/csharp-minimal-apis/results.png)

*Results helpers set the status code*

Returning a plain object gives status 200 and JSON. Returning a string gives plain text. JSON property names are camel case by default so Name becomes name.

---

## 5. A Full Demo

Replace the template `Program.cs` with this file. It needs .NET 10 or newer and no extra packages.

```csharp
var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

var rooms = new List<Room>
{
    new(1, "Ganga View", 1800, true),
    new(2, "Garden Side", 1200, false),
};

app.MapGet("/", () => "Dharamshala booking API");

var roomsApi = app.MapGroup("/rooms");

roomsApi.MapGet("", () => rooms);

roomsApi.MapGet("/{id:int}", (int id) =>
    rooms.FirstOrDefault(r => r.Id == id) is { } room
        ? Results.Ok(room)
        : Results.NotFound());

roomsApi.MapPost("", (NewRoom input) =>
{
    var room = new Room(rooms.Count + 1, input.Name, input.Rate, false);
    rooms.Add(room);
    return Results.Created($"/rooms/{room.Id}", room);
});

app.Run();

record Room(int Id, string Name, int Rate, bool Booked);

record NewRoom(string Name, int Rate);
```

With the app running try these requests in a second terminal.

```bash
curl -s http://localhost:5000/
curl -s http://localhost:5000/rooms
curl -s http://localhost:5000/rooms/1
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5000/rooms/9
curl -s -X POST http://localhost:5000/rooms -H "Content-Type: application/json" -d '{"name":"Hill Top","rate":2200}'
```

Each response is shown on its own line below.

```plaintext
Dharamshala booking API
[{"id":1,"name":"Ganga View","rate":1800,"booked":true},{"id":2,"name":"Garden Side","rate":1200,"booked":false}]
{"id":1,"name":"Ganga View","rate":1800,"booked":true}
404
{"id":3,"name":"Hill Top","rate":2200,"booked":false}
```

1. The root endpoint returns a plain string.
2. GET /rooms returns the whole list as a JSON array.
3. GET /rooms/1 matches the int route and returns one room.
4. Room 9 does not exist so the handler returns 404.
5. POST reads the JSON body into NewRoom and returns the new room with id 3 and status 201.

Try these changes yourself.

- Add a MapDelete endpoint that removes a room by id.
- Request /rooms/abc and notice that the int constraint gives 404.
- Add a query parameter `maxRate` to the list endpoint to filter rooms.

---

## 6. Common Mistakes

These trip up first time API builders.

- Keeping data in a plain list that is not safe when many requests change it.
- Forgetting the Content Type header so the JSON body is not read.
- Returning null instead of NotFound for a missing item.
- Putting every endpoint in one long file as the service grows.
- Leaving out route constraints and catching the wrong URLs.

> **Golden Rule**
> 
> Return the right status code from every endpoint and group related routes with MapGroup. Move to a real database before more than one user writes data.

---

## 7. Interview Questions

Minimal API questions are common for .NET backend roles.

| Question | Short answer |
|---|---|
| What is a minimal API? | Endpoints mapped directly to handlers without controllers |
| How are route values bound? | By matching the parameter name to the route template |
| Where does a record parameter come from? | From the JSON request body |
| What does Results.Created return? | Status 201 with a Location header and the body |
| What is MapGroup for? | Sharing a route prefix among related endpoints |

---

## 8. Quick Revision

Remember these points.

- Create the app with dotnet new web and run it with dotnet run.
- MapGet and MapPost and friends link routes to handlers.
- Route values and JSON bodies bind to typed parameters.
- Results helpers return the right status codes.
- MapGroup keeps related endpoints under one prefix.

The next lesson **Controllers** shows the class based way to organise larger APIs.

