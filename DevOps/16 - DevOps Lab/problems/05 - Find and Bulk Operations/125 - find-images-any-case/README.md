# Find Images Whatever the Case

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #125** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-images-any-case

## Task

Photos under `~/media` end in `.jpg`, `.JPG` or `.Jpg`. List every one of them, as paths relative to your home, sorted, in `~/images.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `images.txt` lists the 3 `.jpg` files in any case

## Hints

<details><summary>Hint 1</summary>

`find -iname` matches names without caring about letter case.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `media` · mode `755`
📁 `media/2025` · mode `755`
📄 `media/2025/beach.jpg` · mode `644` · 0 bytes
📄 `media/2025/DSC001.JPG` · mode `644` · 0 bytes
📄 `media/cover.jpeg` · mode `644` · 0 bytes
📁 `media/2026` · mode `755`
📄 `media/2026/team.Jpg` · mode `644` · 0 bytes
📄 `media/2026/logo.png` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start find-images-any-case
```
