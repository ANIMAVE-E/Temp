# Make Every File Name Lowercase

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #25** · Full Access

Source: https://algorithmxlr8.io/solve-devops/lowercase-file-names

## Task

A web server on Linux is case-sensitive, so `Logo.PNG` and `logo.png` are different files. Rename every file in `~/assets` to its lowercase name, for example `Hero-Banner.JPG` becomes `hero-banner.jpg`.

## Checks

Your answer passes when all of these are true:

- [ ] All 5 files now have lowercase names
- [ ] Contents were kept with the files

## Hints

<details><summary>Hint 1</summary>

`tr 'A-Z' 'a-z'` lowercases text.

</details>

<details><summary>Hint 2</summary>

Skip files whose name is already lowercase, or `mv` complains that source and destination are the same.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `assets` · mode `755`
📄 `assets/Logo.PNG` · mode `644` · 9 bytes
📄 `assets/app.js` · mode `644` · 7 bytes
📄 `assets/README.Md` · mode `644` · 10 bytes
📄 `assets/Hero-Banner.JPG` · mode `644` · 16 bytes
📄 `assets/Style.CSS` · mode `644` · 10 bytes

## Try it

```bash
./lab.sh start lowercase-file-names
```
