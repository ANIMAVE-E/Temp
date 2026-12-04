# Embedding Files

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-embedding-files

Go can put files inside your compiled binary. With the `//go:embed` directive the compiler reads a text file or an image or a whole folder at build time and stores its bytes in a variable. The program then reads those files from memory and you ship one binary with no folder of assets next to it.

![A source folder with prices and templates and static files is copied into the binary at build time by go:embed so the server needs no files next to the binary](../images/go-embedding-files/overview.png)

*Files travel inside the binary*

This lesson shows the three variable types that can hold embedded data and the rules for the directive. You will use `embed.FS` with templates and with `fs.WalkDir`. You will also learn the limits of embedding.

---

## 1. The Missing Template Problem

Many Go programs need templates or config or web assets. Shipping them as separate files is easy to get wrong.

### 1.1 A story from Varanasi

> 💡 **Step by Step**
> 
> - Shashank runs a Banarasi silk saree shop in Varanasi with an online store written in Go.
> - His developer Meera copied the binary to a new server during a festival sale.
> - She forgot the templates folder and every receipt page crashed with a file not found error.
> - She moved the templates and static assets into the binary with `//go:embed`.
> - Every deploy now copies just one file and receipts can never go missing again.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a tiffin carrier with every dish packed inside its own compartment. You hand over one carrier and the whole meal arrives together. Nobody has to bring the dal in a separate bag.
> 
> **The tiffin carrier is the binary. Each compartment is an embedded file. Packing it in the morning is the build. Opening it at lunch is reading the embed.FS at run time.**

---

## 2. Writing the Directive

The directive sits right above a package level variable and names the files to embed.

```go
//go:embed prices.txt
var prices string
```

![The go:embed directive can fill a string for one text file or a byte slice for one binary file or an embed.FS for many files and folders](../images/go-embedding-files/kinds.png)

*Three kinds of embed variables*

- Import the `embed` package. Use a blank import if you only embed into string or byte slice.
- Paths are relative to the folder of the source file and use forward slashes.
- Patterns like `templates/*.tmpl` are allowed for an embed.FS.
- Files outside the module or above the package folder cannot be embedded.
- Names starting with a dot or the `_` character are skipped in folders unless you use the `all:` prefix.

---

## 3. Using embed.FS

An `embed.FS` is a read only file system that implements `fs.FS`. Many standard functions accept any value of that type.

![A read only embed.FS satisfies the fs.FS interface so it works with fs.WalkDir and template.ParseFS and http.FileServerFS](../images/go-embedding-files/fs.png)

*embed.FS plugs into fs.FS functions*

| Call | What it does |
|---|---|
| `static.ReadFile("static/app.js")` | Returns the bytes of one file |
| `fs.WalkDir(static, ".", fn)` | Visits every embedded file |
| `template.ParseFS(templates, "templates/*.tmpl")` | Loads templates from the embed |
| `http.FileServerFS(static)` | Serves the embedded files over HTTP |

---

## 4. Full Example

The demo folder holds a price list and a template and two static files next to the Go code. It needs Go 1.22 or newer.

```plaintext
silk/
  go.mod
  main.go
  prices.txt
  templates/
    receipt.tmpl
  static/
    app.js
    style.css
```

The template file is plain text with two actions.

```plaintext
Receipt for {{.Buyer}}
{{range .Items}}- {{.}}
{{end}}Thank you for shopping at Ghat Road Silks
```

The program embeds all of them in four ways.

```go
package main

import (
	"embed"
	"fmt"
	"io/fs"
	"os"
	"strings"
	"text/template"
)

//go:embed prices.txt
var prices string

//go:embed templates/receipt.tmpl
var receiptBytes []byte

//go:embed static
var static embed.FS

//go:embed templates/*.tmpl
var templates embed.FS

func main() {
	lines := strings.Split(strings.TrimSpace(prices), "\n")
	fmt.Println("price lines:", len(lines))
	fmt.Println("first line:", lines[0])
	fmt.Println("template bytes:", len(receiptBytes))

	fmt.Println("static files:")
	fs.WalkDir(static, ".", func(path string, d fs.DirEntry, err error) error {
		if !d.IsDir() {
			info, _ := d.Info()
			fmt.Printf("  %s %d bytes\n", path, info.Size())
		}
		return nil
	})

	t := template.Must(template.ParseFS(templates, "templates/*.tmpl"))
	data := struct {
		Buyer string
		Items []string
	}{"Kashi Weaves", []string{"Banarasi silk saree", "Katan silk dupatta"}}
	if err := t.ExecuteTemplate(os.Stdout, "receipt.tmpl", data); err != nil {
		panic(err)
	}

	_, err := static.ReadFile("static/missing.png")
	fmt.Println("missing file error:", err != nil)
}
```

Run `go run .` in the folder to get this output.

```plaintext
price lines: 2
first line: Banarasi silk saree 8500
template bytes: 96
static files:
  static/app.js 21 bytes
  static/style.css 29 bytes
Receipt for Kashi Weaves
- Banarasi silk saree
- Katan silk dupatta
Thank you for shopping at Ghat Road Silks
missing file error: true
```

1. The string variable holds the two price lines exactly as on disk.
2. The byte slice holds the 96 bytes of the template file.
3. WalkDir over the static FS lists both files with their sizes in name order.
4. ParseFS loads the template and it prints a receipt for Kashi Weaves.
5. Asking for a file that was not embedded returns an error.

Try these changes yourself.

- Build the binary and run it from another folder to confirm it needs no files.
- Serve the static folder with `http.FileServerFS` on an httptest server.
- Add a file named `.secret` to static and see that it is not embedded.

---

## 5. Common Mistakes

Embedding has a few strict rules.

- Putting the directive above a local variable inside a function. It works only at package level.
- Leaving a blank line or other comment between the directive and the variable.
- Expecting changes to the files to appear without rebuilding.
- Embedding huge media folders and making every deploy slow.

> **Golden Rule**
> 
> Embed small assets that must always ship with the code such as templates and migrations. Keep large or changing data outside the binary.

---

## 6. Interview Questions

These test practical deployment sense.

| Question | Short answer |
|---|---|
| What does go:embed do? | Stores file contents inside the compiled program |
| Which types can hold embedded data? | string and byte slice and embed.FS |
| Can embedded files be changed at run time? | No. embed.FS is read only |
| Are dot files in a folder embedded? | Not unless you use the all prefix |
| How do you serve embedded assets? | Pass the embed.FS to http.FileServerFS |

---

## 7. Quick Revision

Five lines to keep.

- The go:embed directive packs files into the program when you build.
- Use string or byte slice for one file and embed.FS for many.
- embed.FS is read only and implements fs.FS.
- Paths are relative and cannot leave the module.
- Rebuild to pick up changes to embedded files.

The next lesson **Idiomatic Go** brings the whole course together with the habits that make Go code feel natural.

