# Encoding and Decoding JSON

*Go › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/go/module-21-file-handling-and-io/go-encoding-and-decoding-json

JSON is the text format most web APIs speak. Go handles it with the standard `encoding/json` package. `json.Marshal` turns a Go value into JSON bytes and `json.Unmarshal` fills a Go value from JSON bytes. Struct tags tell the package which JSON names to use.

![An Order struct goes through json.Marshal which reads the tags into JSON bytes and json.Unmarshal matches keys to fields to fill the struct again](../images/go-encoding-and-decoding-json/overview.png)

*Marshal and Unmarshal move data between Go and JSON*

This lesson covers struct tags and the options `omitempty` and dash. You will see how Go types map to JSON types and what happens with unknown fields and wrong types. You will also use the streaming Encoder and Decoder that work on any reader or writer.

---

## 1. Why Struct Tags Exist

Go field names start with a capital letter. JSON APIs usually use lower case or snake case names.

### 1.1 A story from Orai

> 💡 **Step by Step**
> 
> - Pradeep runs a pulses wholesale firm in Orai that sends chana and moong to shops across Bundelkhand.
> - His developer Shalini built a Go API that returns orders as JSON for the shop owners' mobile app.
> - The first version returned keys like Buyer and PricePerKg while the app expected buyer and price_per_kg.
> - It also leaked an internal credit note field to every shop.
> - Shalini added json tags to set the names and a dash tag to hide the internal field.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a courier label. The parcel has its own contents but the label tells the courier company what name and address to print on the slip. Some things inside the box never appear on the label.
> 
> **The struct is the parcel. The tag is the label that gives each field its JSON name. A dash tag is an item that stays inside the box. Marshal is printing the slip.**

---

## 2. Tags and Field Rules

encoding/json looks at each field and its tag before it writes anything.

![Unexported fields are ignored and exported fields use the tag name or are left out with omitempty on a zero value or never encoded with a dash](../images/go-encoding-and-decoding-json/tags.png)

*How a struct field decides its JSON output*

| Tag | Effect |
|---|---|
| `json:"buyer"` | Uses buyer as the key |
| `json:"note,omitempty"` | Leaves the key out when the value is zero or empty |
| `json:"-"` | Never encodes or decodes the field |
| No tag | Uses the Go field name as the key |

Only exported fields are seen at all. A lower case field like `secret` is ignored even if it has a tag.

---

## 3. Type Mapping

Each Go type has a natural JSON form.

| Go type | JSON form |
|---|---|
| string | string |
| int and float64 | number |
| bool | true or false |
| slice and array | array or null for a nil slice |
| struct and map | object with keys |
| nil pointer | null |

When you decode into `map[string]any` every number becomes `float64` because JSON has only one number type. Decode into a struct when you know the shape. Maps are encoded with their keys sorted so the output is stable.

---

## 4. Decoding Rules

`Unmarshal` needs a pointer so it can fill your value.

- Keys match field names case insensitively after tags are applied.
- Unknown keys in the input are quietly ignored.
- A wrong type such as a string for an int returns an error that names the field.
- Fields missing from the input keep their zero value.

To reject unknown keys use a Decoder and call `DisallowUnknownFields`. That catches typos in client requests early.

---

## 5. Streaming with Encoder and Decoder

`json.NewDecoder(r)` reads from any `io.Reader` and `json.NewEncoder(w)` writes to any `io.Writer`. They are the usual choice in HTTP handlers.

![An HTTP request body goes through json.NewDecoder into an Order value and json.NewEncoder writes it to the HTTP response writer](../images/go-encoding-and-decoding-json/stream.png)

*Decoder and Encoder work on streams*

---

## 6. Full Example

The program encodes an order and decodes another with both normal and strict settings. It runs on any recent Go version.

```go
package main

import (
	"encoding/json"
	"fmt"
	"os"
	"strings"
)

type Item struct {
	Name  string `json:"name"`
	Kg    int    `json:"kg"`
	Price int    `json:"price_per_kg"`
}

type Order struct {
	ID       int      `json:"id"`
	Buyer    string   `json:"buyer"`
	Items    []Item   `json:"items"`
	Note     string   `json:"note,omitempty"`
	Paid     bool     `json:"paid"`
	Internal string   `json:"-"`
	Tags     []string `json:"tags,omitempty"`
}

func main() {
	o := Order{
		ID:       41,
		Buyer:    "Shree Ganesh Traders",
		Items:    []Item{{"chana dal", 50, 92}, {"moong", 20, 110}},
		Paid:     true,
		Internal: "credit risk low",
	}
	compact, err := json.Marshal(o)
	if err != nil {
		panic(err)
	}
	fmt.Println(string(compact))

	enc := json.NewEncoder(os.Stdout)
	enc.SetIndent("", "  ")
	if err := enc.Encode(o.Items[0]); err != nil {
		panic(err)
	}

	in := `{"id":42,"buyer":"Kalpi Stores","items":[{"name":"urad","kg":30,"price_per_kg":105}],"paid":false,"gst":"09ABCDE"}`
	var got Order
	if err := json.Unmarshal([]byte(in), &got); err != nil {
		panic(err)
	}
	fmt.Printf("decoded: id=%d buyer=%s first=%s kg=%d paid=%v\n", got.ID, got.Buyer, got.Items[0].Name, got.Items[0].Kg, got.Paid)

	dec := json.NewDecoder(strings.NewReader(in))
	dec.DisallowUnknownFields()
	var strict Order
	err = dec.Decode(&strict)
	fmt.Println("strict decode error:", err)

	var loose map[string]any
	if err := json.Unmarshal([]byte(in), &loose); err != nil {
		panic(err)
	}
	fmt.Printf("id in a map is %T with value %v\n", loose["id"], loose["id"])

	bad := `{"id":"forty three"}`
	var b Order
	fmt.Println("type mismatch:", json.Unmarshal([]byte(bad), &b))
}
```

Save it as orders.go and run `go run orders.go` to get this output.

```plaintext
{"id":41,"buyer":"Shree Ganesh Traders","items":[{"name":"chana dal","kg":50,"price_per_kg":92},{"name":"moong","kg":20,"price_per_kg":110}],"paid":true}
{
  "name": "chana dal",
  "kg": 50,
  "price_per_kg": 92
}
decoded: id=42 buyer=Kalpi Stores first=urad kg=30 paid=false
strict decode error: json: unknown field "gst"
id in a map is float64 with value 42
type mismatch: json: cannot unmarshal string into Go struct field Order.id of type int
```

1. Marshal writes keys in field order and leaves out note and tags because of omitempty.
2. The Internal field never shows because of its dash tag.
3. The Encoder with `SetIndent` prints one item in a readable layout.
4. Unmarshal ignores the unknown gst key while the strict Decoder rejects it.
5. A number inside `map[string]any` comes back as float64.
6. A string where an int is expected gives an error that names `Order.id`.

Try these changes yourself.

- Remove `omitempty` from Note and see an empty note key appear.
- Change Paid to a pointer `*bool` and decode input without a paid key.
- Rename a field to lower case and watch it vanish from the output.

---

## 7. Common Mistakes

JSON bugs often show up as silent missing data.

- Using lower case field names and wondering why the JSON is empty.
- Passing a value instead of a pointer to Unmarshal.
- Forgetting that omitempty also hides false and 0 which may be real answers.
- Decoding numbers into `any` and losing precision on large IDs.

> **Golden Rule**
> 
> Give every API struct explicit json tags and decode requests with a Decoder that disallows unknown fields.

---

## 8. Interview Questions

JSON handling comes up in almost every Go backend interview.

| Question | Short answer |
|---|---|
| Why are some fields missing from JSON output? | They are unexported or tagged with a dash or empty with omitempty |
| What does a number become in map[string]any? | float64 |
| How do you reject unknown keys? | Decoder with DisallowUnknownFields |
| Marshal versus Encoder? | Marshal returns bytes while Encoder writes to an io.Writer |
| Why must Unmarshal get a pointer? | It needs to write into your value |

---

## 9. Quick Revision

Five points before the testing module.

- Marshal makes JSON and Unmarshal reads it.
- Tags set names and omitempty and dash control output.
- Only exported fields are encoded.
- Unknown keys are ignored unless you disallow them.
- Encoder and Decoder stream to writers and from readers.

This completes Module 21. The next lesson **The testing Package** starts Module 22 and shows how to write and run tests in Go.

