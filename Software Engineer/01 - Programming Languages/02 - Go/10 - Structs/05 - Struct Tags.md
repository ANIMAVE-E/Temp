# Struct Tags

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-struct-tags

A struct tag is a short piece of text attached to a field. The compiler stores it with the type and ignores it. Packages such as `encoding/json` read the tag at run time to decide how to encode and decode that field.

![A field with a json tag stores the tag in type information which reflect reads so encoding/json can rename the key or leave the field out](../images/go-struct-tags/overview.png)

*Tags travel with the type and libraries read them*

This lesson covers the tag syntax and the common JSON tag options. You will read tags yourself with the reflect package. The demo encodes namkeen orders for a shop that sends them to a delivery app.

---

## 1. Why Tags Exist

Go field names and outside formats rarely use the same style.

### 1.1 A story from Rajkot

> 💡 **Step by Step**
> 
> - Jignesh sells namkeen from a shop in Rajkot and sends orders to a delivery partner as JSON.
> - The partner expected lowercase keys like id and item but Go produced ID and Item.
> - His JSON also leaked customer phone numbers that the partner never needed.
> - Hetal added struct tags that renamed the keys and hid the phone field.

### 1.2 Labels on jars

> 💡 **Think of It Like This**
> 
> In a namkeen shop each jar has a small paper label stuck on it. The label does not change what is inside. It tells the helper how to pack it for a delivery and which jars must never leave the shop.
> 
> **The jar is the field. The paper label is the struct tag. The helper who reads labels is the encoding package. A label that says do not send is the dash option.**

---

## 2. Tag Syntax

A tag goes after the field type inside backquotes.

```go
type Order struct {
	ID    int    `json:"id"`
	Grams int    `json:"grams,omitempty"`
	Note  string `json:"note" db:"order_note"`
}
```

Inside the backquotes write `key:"value"` pairs separated by spaces. There must be no space around the colon. A single tag may hold several keys such as json and db. `go vet` checks the format and reports tags that libraries cannot parse.

---

## 3. Common JSON Options

The json key takes a name followed by optional flags.

| Tag | Effect |
|---|---|
| `json:"id"` | Use id as the key |
| `json:"grams,omitempty"` | Leave out when the value is empty such as 0 or an empty string |
| `json:"discount,omitzero"` | Leave out when the value is the zero value. Added in Go 1.24 |
| `json:"-"` | Never encode or decode this field |
| No tag | Use the Go field name as the key |

![Marshal checks each field and skips lowercase fields and dash tags and empty fields with omitempty and writes the rest with the tag name as key](../images/go-struct-tags/rules.png)

*How encoding/json decides what to write*

Only exported fields are seen at all. A lowercase field is skipped even if it has a tag. When decoding the json package matches keys to tag names first and then to field names while ignoring upper and lower case differences.

---

## 4. Reading Tags Yourself

The reflect package exposes tags through the `StructTag` type.

- `reflect.TypeFor[Order]()` gives the type information for Order.
- `FieldByName("Note")` finds one field.
- `field.Tag.Get("db")` returns the value for one key.
- `field.Tag.Lookup("xml")` also tells you whether the key was present.

Database libraries and validators and config loaders all use this mechanism. You rarely read tags yourself but knowing how it works helps when a library ignores a field.

---

## 5. Full Demo Program

This program encodes and decodes namkeen orders. It needs Go 1.24 or newer for `omitzero` and Go 1.22 for `reflect.TypeFor`.

```go
package main

import (
	"encoding/json"
	"fmt"
	"reflect"
)

type Order struct {
	ID       int     `json:"id"`
	Item     string  `json:"item"`
	Grams    int     `json:"grams,omitempty"`
	Discount float64 `json:"discount,omitzero"`
	Phone    string  `json:"-"`
	Note     string  `json:"note" db:"order_note"`
	internal string
}

func main() {
	o := Order{ID: 301, Item: "Bhavnagri gathiya", Grams: 500, Phone: "98250 00000", Note: "extra papdi", internal: "x"}
	out, _ := json.Marshal(o)
	fmt.Println(string(out))

	small := Order{ID: 302, Item: "Chevdo"}
	out, _ = json.Marshal(small)
	fmt.Println(string(out))

	var back Order
	_ = json.Unmarshal([]byte(`{"id":303,"item":"Khakhra","grams":250,"Phone":"123"}`), &back)
	fmt.Printf("%+v\n", back)

	t := reflect.TypeFor[Order]()
	f, _ := t.FieldByName("Note")
	fmt.Println("json tag:", f.Tag.Get("json"), "db tag:", f.Tag.Get("db"))
	_, ok := f.Tag.Lookup("xml")
	fmt.Println("has xml tag:", ok)
}
```

Save it as namkeen.go and run `go run namkeen.go` to see this output.

```plaintext
{"id":301,"item":"Bhavnagri gathiya","grams":500,"note":"extra papdi"}
{"id":302,"item":"Chevdo","note":""}
{ID:303 Item:Khakhra Grams:250 Discount:0 Phone: Note: internal:}
json tag: note db tag: order_note
has xml tag: false
```

1. Keys use the tag names and the phone and internal fields never appear.
2. The small order drops grams and discount but keeps an empty note because it has no omit flag.
3. Decoding ignores the Phone key because the field is tagged with a dash.
4. `Tag.Get` reads both the json and db values from one tag.
5. `Tag.Lookup` reports that no xml key exists.

Try these changes yourself.

- Add omitempty to the note tag and run the small order again.
- Put a space after the colon in a tag and run `go vet`.
- Rename the internal field to Internal and see it appear in the JSON.

---

## 6. Common Mistakes

Tag bugs are silent because the compiler ignores tags.

- Adding tags to lowercase fields and expecting them to be encoded.
- Writing a space after the colon so the tag cannot be parsed.
- Using omitempty on a struct field and expecting it to be dropped.
- Forgetting that a dash tag also blocks decoding.

> **Golden Rule**
> 
> Run go vet on every change that touches tags. The compiler will never warn you about a broken tag.

---

## 7. Interview Questions

Tags come up in any API or database discussion.

| Question | Short answer |
|---|---|
| What is a struct tag? | Metadata text on a field that packages read with reflect |
| What does omitempty do? | Leaves out empty values when encoding |
| How do you hide a field from JSON? | Tag it with a dash |
| Why is a tagged lowercase field missing? | Unexported fields are not visible to other packages |
| How do you read a tag in code? | reflect StructField.Tag.Get |

---

## 8. Quick Revision

Five tag facts.

- Tags are backquoted key value pairs after a field type.
- The compiler stores tags and libraries read them with reflect.
- json tags rename keys and omitempty or omitzero drop empty values.
- A dash tag hides a field and lowercase fields are always hidden.
- go vet checks tag syntax for you.

The next lesson **Comparing Structs** shows when two struct values can be compared with the equality operator.

