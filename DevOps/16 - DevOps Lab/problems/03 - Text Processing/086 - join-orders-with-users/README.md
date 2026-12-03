# Join Two Files by Key

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #86** · Full Access

Source: https://algorithmxlr8.io/solve-devops/join-orders-with-users

## Task

`~/data/users.csv` has `user_id,name` and `~/data/orders.csv` has `order_id,user_id,amount`. Neither has a header. Write one line per order to `~/joined.txt` as `<order_id> <name> <amount>`, sorted by order id.

## Checks

Your answer passes when all of these are true:

- [ ] `joined.txt` has `order name amount` per order

## Hints

<details><summary>Hint 1</summary>

In `awk`, `NR == FNR` is only true while reading the first file. Load the names there, then look them up while reading the second file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/users.csv` · mode `644` · 29 bytes
📄 `data/orders.csv` · mode `644` · 51 bytes

## Try it

```bash
./lab.sh start join-orders-with-users
```
