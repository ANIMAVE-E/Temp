# JSON with System.Text.Json

*C# › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/csharp/module-21-file-handling-and-io/csharp-json-with-system-text-json

JSON is the most common text format for saving data and calling web APIs. The `System.Text.Json` namespace ships with .NET and turns C# objects into JSON text and back. The main entry point is the static `JsonSerializer` type.

![A Trek object is serialized to JSON text and saved to a file or HTTP body then loaded and deserialized into a new Trek object](../images/csharp-json-with-system-text-json/overview.png)

*Serialize to JSON and deserialize back*

This lesson shows how to serialize and deserialize records and how to control property names. You will set options for pretty printing and camel case and read JSON without a class using JsonNode.

---

## 1. The Problem JSON Solves

Programs need a shared text format to exchange and store data.

### 1.1 A story from Uttarkashi

> 💡 **Step by Step**
> 
> - Kusum runs a trekking company in Uttarkashi that books groups for Dayara Bugyal and Har Ki Dun.
> - Bookings came from a partner website in a JSON format and her staff retyped them by hand.
> - Deepak wrote a small C# tool that reads the partner JSON straight into trek objects.
> - The same tool saves confirmed treks back to JSON so the partner site stays in sync.

### 1.2 Why a library

Writing JSON by hand with string building breaks on quotes and special characters. A serializer handles escaping and numbers and arrays and nested objects correctly every time.

> 💡 **Think of It Like This**
> 
> Think of packing a trek kit into a duffel bag for a bus ride. Each item goes into a labelled pouch. At the base camp someone unpacks the pouches and lays the kit out exactly as before.
> 
> **The laid out kit is the object. Packing is Serialize. The labelled pouches are JSON keys. Unpacking at camp is Deserialize.**

---

## 2. Serialize and Deserialize

Two generic methods cover most needs.

### 2.1 The core calls

| Call | Result |
|---|---|
| `JsonSerializer.Serialize(obj)` | A JSON string |
| `JsonSerializer.Deserialize<T>(json)` | A T object or null for the JSON literal null |
| `SerializeAsync(stream, obj)` | Writes JSON straight into a file or network stream |
| `DeserializeAsync<T>(stream)` | Reads an object from a stream |

### 2.2 Useful options

| Option | Effect |
|---|---|
| `WriteIndented = true` | Pretty prints with line breaks and two space indents |
| `PropertyNamingPolicy = JsonNamingPolicy.CamelCase` | GroupSize becomes groupSize |
| `PropertyNameCaseInsensitive = true` | Matches keys ignoring case when reading |

### 2.3 Saving to a file

For files use the stream versions so the JSON never has to sit in one big string.

```csharp
await using FileStream file = File.Create("treks.json");
await JsonSerializer.SerializeAsync(file, trek, options);
```

Reading works the same way with `File.OpenRead` and DeserializeAsync. Both calls accept a cancellation token for long files.

Create one options object and reuse it. Building new options for every call wastes time because the serializer caches metadata per options instance.

---

## 3. Controlling JSON Names

Attributes override the naming policy for single properties.

![Name and Days and Camps follow the camel case policy while GroupSize uses JsonPropertyName to become group_size and Note with JsonIgnore is left out completely](../images/csharp-json-with-system-text-json/names.png)

*How C# properties map to JSON keys*

1. Properties follow the naming policy so Name becomes name.
2. `[JsonPropertyName("group_size")]` sets an exact key and wins over the policy.
3. `[JsonIgnore]` keeps a property out of the JSON in both directions.
4. On a positional record put attributes on the property with the `property:` target.

---

## 4. A Full Demo Program

This program saves one trek as pretty JSON and loads another from the partner format. Run it with `dotnet run treks.cs` on .NET 10 or newer.

```csharp
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;

var options = new JsonSerializerOptions
{
    WriteIndented = true,
    PropertyNamingPolicy = JsonNamingPolicy.CamelCase
};

var trek = new Trek("Dayara Bugyal", 3, 12, ["Raithal", "Barsu", "Dayara"]) { Note = "Collect permits" };
Console.WriteLine(JsonSerializer.Serialize(trek, options));

string incoming = """{"name":"Har Ki Dun","days":7,"group_size":8,"camps":["Sankri","Taluka","Seema"]}""";
Trek back = JsonSerializer.Deserialize<Trek>(incoming, options)!;
Console.WriteLine($"{back.Name} takes {back.Days} days for {back.GroupSize} people");
Console.WriteLine($"First camp: {back.Camps[0]}");
Console.WriteLine($"Note after load: {back.Note ?? "none"}");

JsonNode node = JsonNode.Parse(incoming)!;
Console.WriteLine($"Days from JsonNode: {(int)node["days"]!}");

record Trek(string Name, int Days, [property: JsonPropertyName("group_size")] int GroupSize, string[] Camps)
{
    [JsonIgnore]
    public string? Note { get; init; }
}
```

The output is fixed.

```plaintext
{
  "name": "Dayara Bugyal",
  "days": 3,
  "group_size": 12,
  "camps": [
    "Raithal",
    "Barsu",
    "Dayara"
  ]
}
Har Ki Dun takes 7 days for 8 people
First camp: Sankri
Note after load: none
Days from JsonNode: 7
```

1. Serialize writes the record properties in their declared order with camel case names.
2. GroupSize appears as group_size because of its attribute.
3. Note is ignored so the internal remark never leaves the program.
4. Deserialize calls the record constructor and fills Name and Days and GroupSize and Camps.
5. Note stays null after loading so the line prints none.
6. JsonNode reads one value without any class at all.

Try these changes yourself.

- Remove WriteIndented and compare the single line output.
- Send the incoming JSON with Name in capitals and add PropertyNameCaseInsensitive.
- Use JsonNode to change days to 8 and print the new JSON with ToJsonString.

---

## 5. Choosing the Right API

System.Text.Json offers more than one way to work with JSON.

![Use JsonSerializer when a matching C# type exists and JsonNode to read or edit a tree without one and JsonDocument or Utf8JsonReader for huge read only input](../images/csharp-json-with-system-text-json/choose.png)

*Picking a System.Text.Json API*

---

## 6. Common Mistakes

These cause empty objects and missing values.

- Expecting case insensitive matching when the default is case sensitive.
- Forgetting the property target on attributes in positional records.
- Using public fields instead of properties since fields are skipped unless you opt in.
- Creating a new JsonSerializerOptions object for every call.
- Ignoring a null result from Deserialize.

> **Golden Rule**
> 
> Use one shared options object and match JSON names with a naming policy or JsonPropertyName. Check for null after every Deserialize.

---

## 7. Interview Questions

JSON questions are common in backend interviews.

| Question | Short answer |
|---|---|
| Which namespace is built into .NET for JSON? | System.Text.Json |
| How do you rename one property? | Add JsonPropertyName to it |
| How do you skip a property? | Add JsonIgnore to it |
| Is matching case sensitive by default? | Yes. Set PropertyNameCaseInsensitive to change it |
| When use JsonNode? | When there is no matching class or you need to edit a JSON tree |

---

## 8. Quick Revision

Remember these points.

- JsonSerializer turns objects into JSON and back.
- Options control indenting and naming and case matching.
- JsonPropertyName renames and JsonIgnore skips a property.
- Records deserialize through their constructor.
- JsonNode handles JSON without a matching type.

The next lesson **Working with Paths** shows how to build and split file paths that work on every operating system.

