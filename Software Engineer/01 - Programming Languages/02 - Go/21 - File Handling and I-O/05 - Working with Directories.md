# Working with Directories

*Go › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/go/module-21-file-handling-and-io/go-working-with-directories

Directories are the folders that hold your files. Go handles them with a few functions in the `os` package and the `path/filepath` package. You can create a whole folder path in one call and list a folder and walk every file below it in a fixed order.

![A bakery root folder holds invoices and photos and a readme and invoices holds 2026 with may and june folders inside](../images/go-working-with-directories/overview.png)

*The folder tree used in this lesson*

This lesson covers creating and listing and walking and renaming and removing folders. You will learn why `filepath` is safer than joining strings with slashes and how to skip a folder during a walk. A full program builds a small invoice tree and then tidies it.

---

## 1. Files Need a Home

Most real tools work with many files spread over folders rather than one file.

### 1.1 A story from Navsari

> 💡 **Step by Step**
> 
> - Jamshed runs a Parsi bakery in Navsari that supplies nankhatai and khari biscuits to shops in three towns.
> - His developer Hetal stored every invoice as a text file inside folders by year and month.
> - Her first script built paths by joining strings with forward slashes and listed folders with a shell command.
> - The script broke on the accountant's Windows laptop and missed files in new month folders.
> - Hetal rewrote it with `filepath.Join` and `filepath.WalkDir` and it now runs the same on every machine.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a steel almirah with shelves and boxes inside the shelves. To find every invoice you open the almirah and go shelf by shelf and box by box in the same order every time.
> 
> **The almirah is the root folder. Shelves and boxes are subfolders. Going through them in a fixed order is `WalkDir`. Deciding to ignore the shelf of photos is returning `SkipDir`.**

---

## 2. Creating Folders

There are two create functions and one handy helper.

| Function | What it does |
|---|---|
| `os.Mkdir(path, 0o755)` | Creates one folder and fails if the parent is missing |
| `os.MkdirAll(path, 0o755)` | Creates every missing folder on the path and is fine if it exists |
| `os.MkdirTemp("", "prefix")` | Creates a unique folder in the system temp area |

The perm `0o755` lets the owner write while others can list and enter the folder. Build every path with `filepath.Join` which uses the right separator for the operating system.

---

## 3. Listing a Folder

`os.ReadDir(path)` returns a slice of `fs.DirEntry` sorted by file name.

- `e.Name()` gives the base name only.
- `e.IsDir()` tells a folder from a file without an extra system call.
- `e.Info()` fetches size and mode and time when you really need them.
- `filepath.Glob(pattern)` lists names that match a pattern like `*.txt`.

---

## 4. Walking a Tree

`filepath.WalkDir(root, fn)` visits the root and every file and folder below it. It goes in lexical order so the output is the same every run.

![WalkDir calls your function for each entry and nil moves to the next entry while SkipDir skips a folder and an error stops the walk](../images/go-working-with-directories/walk.png)

*How your callback steers WalkDir*

1. Your function gets the path and a DirEntry and any error from reading that entry.
2. Return nil to keep going.
3. Return `filepath.SkipDir` on a folder to skip everything inside it.
4. Return any other error to stop the walk and get that error back.

Prefer WalkDir over the older `filepath.Walk`. It avoids a Stat call for every entry and is noticeably faster on large trees.

---

## 5. Renaming and Removing

`os.Rename(old, new)` moves or renames a file or folder in one step on the same disk.

![os.Remove on a folder with files fails with not empty while os.RemoveAll deletes the folder and all its contents](../images/go-working-with-directories/remove.png)

*Remove versus RemoveAll*

`os.Remove` deletes a file or an empty folder. `os.RemoveAll` deletes a folder and everything inside it and returns nil if the path is already gone. Treat it with the same care as `rm -rf`.

---

## 6. Full Example

The program builds an invoice tree in a temporary folder and then lists and walks and renames and removes it. It runs on any recent Go version.

```go
package main

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	root, err := os.MkdirTemp("", "bakery")
	if err != nil {
		panic(err)
	}
	defer os.RemoveAll(root)

	for _, d := range []string{"invoices/2026/may", "invoices/2026/june", "photos"} {
		if err := os.MkdirAll(filepath.Join(root, d), 0o755); err != nil {
			panic(err)
		}
	}
	files := map[string]string{
		"invoices/2026/may/inv-101.txt":  "nankhatai 40 boxes",
		"invoices/2026/may/inv-102.txt":  "batasa 25 boxes",
		"invoices/2026/june/inv-201.txt": "khari 60 boxes",
		"photos/oven.jpg":                "jpeg",
		"readme.md":                      "bakery records",
	}
	for name, body := range files {
		if err := os.WriteFile(filepath.Join(root, name), []byte(body), 0o644); err != nil {
			panic(err)
		}
	}

	entries, err := os.ReadDir(root)
	if err != nil {
		panic(err)
	}
	fmt.Println("top level:")
	for _, e := range entries {
		kind := "file"
		if e.IsDir() {
			kind = "dir"
		}
		fmt.Printf("  %-10s %s\n", e.Name(), kind)
	}

	fmt.Println("walk:")
	txt := 0
	err = filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() && d.Name() == "photos" {
			return filepath.SkipDir
		}
		rel, _ := filepath.Rel(root, path)
		if !d.IsDir() && strings.HasSuffix(d.Name(), ".txt") {
			txt++
			fmt.Println(" ", filepath.ToSlash(rel))
		}
		return nil
	})
	if err != nil {
		panic(err)
	}
	fmt.Println("invoice files:", txt)

	may, _ := filepath.Glob(filepath.Join(root, "invoices", "2026", "may", "*.txt"))
	fmt.Println("glob matches in may:", len(may))

	if err := os.Rename(filepath.Join(root, "invoices", "2026", "may"), filepath.Join(root, "invoices", "2026", "may-closed")); err != nil {
		panic(err)
	}
	_, err = os.Stat(filepath.Join(root, "invoices", "2026", "may"))
	fmt.Println("old may folder gone:", errors.Is(err, fs.ErrNotExist))

	if err := os.Remove(filepath.Join(root, "invoices")); err != nil {
		fmt.Println("Remove on a full folder fails: directory not empty")
	}
	if err := os.RemoveAll(filepath.Join(root, "invoices")); err == nil {
		fmt.Println("RemoveAll cleared invoices")
	}
}
```

Save it as invoices.go and run `go run invoices.go` to see this output.

```plaintext
top level:
  invoices   dir
  photos     dir
  readme.md  file
walk:
  invoices/2026/june/inv-201.txt
  invoices/2026/may/inv-101.txt
  invoices/2026/may/inv-102.txt
invoice files: 3
glob matches in may: 2
old may folder gone: true
Remove on a full folder fails: directory not empty
RemoveAll cleared invoices
```

1. MkdirAll creates the nested year and month folders in one call each.
2. ReadDir lists the top level in name order and marks each entry.
3. WalkDir skips photos and prints the three invoices with june before may in name order.
4. Glob finds the two invoices in the may folder.
5. Rename closes the may folder and Remove fails on a full folder while RemoveAll succeeds.

Try these changes yourself.

- Remove the SkipDir line and count how many entries the walk visits.
- Use `e.Info()` to print the size of each invoice.
- Change the Glob pattern to match every month with `*/*.txt`.

---

## 7. Common Mistakes

Folder code often works on one machine and fails on another.

- Building paths with "/" by hand instead of `filepath.Join`.
- Calling Mkdir for a nested path whose parent does not exist yet.
- Passing a user supplied path to RemoveAll without checking it.
- Using the old Walk on huge trees when WalkDir is faster.

> **Golden Rule**
> 
> Join paths with `filepath.Join` and walk with `filepath.WalkDir`. Double check every path you pass to RemoveAll.

---

## 8. Interview Questions

These come up when tasks involve file processing.

| Question | Short answer |
|---|---|
| Mkdir versus MkdirAll? | MkdirAll creates missing parents and ignores an existing folder |
| In what order does ReadDir return entries? | Sorted by file name |
| How do you skip a folder in WalkDir? | Return filepath.SkipDir for that folder |
| Why prefer WalkDir over Walk? | It avoids a Stat call per entry |
| Remove versus RemoveAll? | Remove needs an empty folder while RemoveAll deletes everything |

---

## 9. Quick Revision

Five points to keep.

- MkdirAll creates a whole folder path at once.
- ReadDir lists one folder sorted by name.
- WalkDir visits a tree in lexical order and SkipDir prunes it.
- Rename moves and Remove deletes a file or an empty folder.
- RemoveAll deletes a folder tree so use it with care.

The next lesson **Encoding and Decoding JSON** shows how to turn Go structs into JSON and back.

