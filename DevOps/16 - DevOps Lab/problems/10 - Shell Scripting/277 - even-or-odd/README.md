# Even or Odd

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #277** · Full Access

Source: https://algorithmxlr8.io/solve-devops/even-or-odd

## Task

Create `~/parity.sh N` that prints `even` when N is even and `odd` when it is odd.

## Checks

Your answer passes when all of these are true:

- [ ] `parity.sh` is executable
- [ ] `./parity.sh 4` prints `even`
- [ ] `./parity.sh 7` prints `odd`
- [ ] `./parity.sh 0` prints `even`

## Hints

<details><summary>Hint 1</summary>

`$(( N % 2 ))` is 0 for even numbers.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 18 bytes

## Try it

```bash
./lab.sh start even-or-odd
```
