# Create a Compressed Archive

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #151** · Full Access

Source: https://algorithmxlr8.io/solve-devops/create-tar-gz-archive

## Task

Before a risky change, archive the static site. Create `~/backup/site.tar.gz`, a gzip-compressed tar archive of the `~/site` directory, so its entries look like `site/index.html`.

## Checks

Your answer passes when all of these are true:

- [ ] `backup/site.tar.gz` is a valid gzip file
- [ ] The archive contains `site/index.html` and `site/js/app.js`

## Hints

<details><summary>Hint 1</summary>

`tar czf ARCHIVE DIR`: c creates, z compresses with gzip, f names the archive file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `site` · mode `755`
📄 `site/index.html` · mode `644` · 14 bytes
📁 `site/css` · mode `755`
📄 `site/css/main.css` · mode `644` · 8 bytes
📁 `site/js` · mode `755`
📄 `site/js/app.js` · mode `644` · 7 bytes

## Try it

```bash
./lab.sh start create-tar-gz-archive
```
