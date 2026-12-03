# Clean Temporary Build Files

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #11** · Full Access

Source: https://algorithmxlr8.io/solve-devops/clean-build-tmp-files

## Task

The build directory `~/build` has leftovers from a failed run.

- Delete the whole `~/build/tmp` directory.
- Delete every `.tmp` file directly inside `~/build/cache`.
- Keep `~/build/out.bin` and `~/build/cache/index.json`.

## Checks

Your answer passes when all of these are true:

- [ ] `build/tmp` is gone
- [ ] No `.tmp` file is left in `build/cache`
- [ ] `build/out.bin` is still there
- [ ] `build/cache/index.json` is still there

## Hints

<details><summary>Hint 1</summary>

Remove the directory and the files with two separate commands.

</details>

<details><summary>Hint 2</summary>

`build/cache/*.tmp` only matches files ending in `.tmp`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `build` · mode `755`
📁 `build/tmp` · mode `755`
📁 `build/tmp/stage` · mode `755`
📄 `build/tmp/stage/b.o` · mode `644` · 2 bytes
📄 `build/tmp/a.o` · mode `644` · 2 bytes
📄 `build/out.bin` · mode `644` · 4 bytes
📁 `build/cache` · mode `755`
📄 `build/cache/chunk2.tmp` · mode `644` · 2 bytes
📄 `build/cache/index.json` · mode `644` · 3 bytes
📄 `build/cache/chunk3.tmp` · mode `644` · 2 bytes
📄 `build/cache/chunk1.tmp` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start clean-build-tmp-files
```
