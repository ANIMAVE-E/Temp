# Linux Text Cutting

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Field Extraction, Text Pattern Searching, Command Pipelines, Output Redirection |
| Lab page | [https://labex.io/labs/linux-linux-text-cutting-271259](https://labex.io/labs/linux-linux-text-cutting-271259) |

> In this lab, you will learn how to use the `cut` command in Linux to extract specific sections of text. You'll explore cutting by character position, combining `cut` with other text processing tools, and discover practical applications for text manipulation within Docker environments.

## Steps

1. Introduction
2. Understanding the Basic Usage of the cut Command *(checked)*
3. Cutting by Character Position *(checked)*
4. Combining cut with Other Text Processing Tools *(checked)*
5. Practical Applications of the cut Command *(checked)*
6. Summary

---

## 1. Introduction

Welcome to the Linux Text Cutting Lab. In this lab, you will learn how to use the `cut` command in Linux to extract specific portions of text files. The `cut` command is a powerful text processing tool that allows you to extract sections from each line of files or from piped data.

You will learn how to use different options of the `cut` command to extract text based on delimiters and character positions. This skill is particularly useful when working with structured text files such as CSV files, log files, or any data that follows a consistent format.

By the end of this lab, you will be able to efficiently extract and manipulate text data in Linux environments, which is a fundamental skill for system administration, data processing, and automation tasks.

## 2. Understanding the Basic Usage of the cut Command

In this step, you will learn the basic usage of the `cut` command. The `cut` command in Linux is used to extract sections from each line of files or from piped data.

Let's start by creating a simple data file that we can work with:

```bash
cd ~/project
echo "name:age:city:occupation" > data/users.txt
echo "Alice:25:New York:Engineer" >> data/users.txt
echo "Bob:30:San Francisco:Designer" >> data/users.txt
echo "Charlie:22:Chicago:Student" >> data/users.txt
echo "Diana:28:Boston:Doctor" >> data/users.txt
```

The commands above create a file named `users.txt` in the `~/project/data` directory with five lines of colon-separated values.

Now, let's examine the content of this file:

```bash
cat data/users.txt
```

You should see the following output:

```
name:age:city:occupation
Alice:25:New York:Engineer
Bob:30:San Francisco:Designer
Charlie:22:Chicago:Student
Diana:28:Boston:Doctor
```

### Using cut with a Delimiter

The most common way to use `cut` is with a delimiter to extract specific fields. The basic syntax is:

```
cut -d'delimiter' -f fields file
```

Where:

- `-d` specifies the delimiter character
- `-f` specifies which field(s) to extract
- `file` is the input file

Let's extract the names (first field) from our data file:

```bash
cut -d':' -f1 data/users.txt
```

This command tells `cut` to:

- Use `:` as the delimiter (`-d':'`)
- Extract the first field (`-f1`)
- From the file `data/users.txt`

You should see the following output:

```
name
Alice
Bob
Charlie
Diana
```

Now, let's extract the ages (second field):

```bash
cut -d':' -f2 data/users.txt
```

Output:

```
age
25
30
22
28
```

### Extracting Multiple Fields

You can extract multiple fields by specifying them as a comma-separated list:

```bash
cut -d':' -f1,3 data/users.txt
```

This extracts the first and third fields (name and city):

```
name:city
Alice:New York
Bob:San Francisco
Charlie:Chicago
Diana:Boston
```

### Extracting a Range of Fields

You can also extract a range of fields using a hyphen:

```bash
cut -d':' -f2-4 data/users.txt
```

This extracts fields 2 through 4 (age, city, and occupation):

```
age:city:occupation
25:New York:Engineer
30:San Francisco:Designer
22:Chicago:Student
28:Boston:Doctor
```

### Combining with Other Commands

The `cut` command can be combined with other commands using pipes. For example, to extract just the ages of people who are engineers:

```bash
grep "Engineer" data/users.txt | cut -d':' -f2
```

Output:

```
25
```

Try to experiment with different field combinations to get familiar with the command.

*This step is checked by the lab.*

## 3. Cutting by Character Position

In addition to cutting fields based on delimiters, the `cut` command can also extract text based on character positions. This is useful when working with fixed-width data formats or when you need to extract specific characters from each line.

### Creating Fixed-width Data

Let's create a new file with fixed-width data to demonstrate this feature:

```bash
cd ~/project
echo "ID  Name      Department  Salary" > data/employees.txt
echo "001 John      IT          75000" >> data/employees.txt
echo "002 Mary      HR          65000" >> data/employees.txt
echo "003 Steve     Sales       85000" >> data/employees.txt
echo "004 Jennifer  Marketing   70000" >> data/employees.txt
```

Now, let's examine this file:

```bash
cat data/employees.txt
```

You should see:

```
ID  Name      Department  Salary
001 John      IT          75000
002 Mary      HR          65000
003 Steve     Sales       85000
004 Jennifer  Marketing   70000
```

### Extracting by Character Position

To extract text based on character positions, use the `-c` option followed by the positions you want to extract. The syntax is:

```
cut -c positions file
```

Let's extract the employee IDs (first 3 characters) from our data file:

```bash
cut -c1-3 data/employees.txt
```

This command tells `cut` to extract characters 1 through 3 from each line. You should see:

```
ID
001
002
003
004
```

### Extracting Specific Characters

You can also extract specific, non-consecutive characters:

```bash
cut -c1,5,9 data/employees.txt
```

This extracts the 1st, 5th, and 9th character from each line:

```
I N
0 J
0 M
0 S
0 J
```

### Extracting from a Specific Position to the End

To extract characters from a certain position to the end of the line, use a hyphen after the position number:

```bash
cut -c5- data/employees.txt
```

This extracts characters from position 5 to the end of each line:

```
Name      Department  Salary
John      IT          75000
Mary      HR          65000
Steve     Sales       85000
Jennifer  Marketing   70000
```

### Combining Character Position Extraction with Piping

You can combine the `cut` command with other commands using pipes. For example, to extract only the department names (characters 13-22) from employees with a salary greater than 70000:

```bash
grep -E "[7-9][0-9]000" data/employees.txt | cut -c13-22
```

This should output:

```
IT
Sales
```

### Practice Exercise

Try to extract just the names (characters 5-12) from the employees file:

```bash
cut -c5-12 data/employees.txt
```

You should see:

```
Name
John
Mary
Steve
Jennifer
```

As you can see, cutting by character position is especially useful for processing fixed-width data formats where each field occupies a specific number of characters in each line.

*This step is checked by the lab.*

## 4. Combining cut with Other Text Processing Tools

In this step, you will learn how to combine the `cut` command with other Linux text processing commands to perform more complex data extraction and manipulation tasks.

### Create a CSV Data File

First, let's create a CSV (Comma-Separated Values) file to work with:

```bash
cd ~/project
echo "Date,Product,Quantity,Price,Total" > data/sales.csv
echo "2023-01-15,Laptop,5,1200,6000" >> data/sales.csv
echo "2023-01-16,Mouse,20,25,500" >> data/sales.csv
echo "2023-01-17,Keyboard,15,50,750" >> data/sales.csv
echo "2023-01-18,Monitor,8,200,1600" >> data/sales.csv
echo "2023-01-19,Headphones,12,80,960" >> data/sales.csv
```

Let's check the content of this file:

```bash
cat data/sales.csv
```

You should see:

```
Date,Product,Quantity,Price,Total
2023-01-15,Laptop,5,1200,6000
2023-01-16,Mouse,20,25,500
2023-01-17,Keyboard,15,50,750
2023-01-18,Monitor,8,200,1600
2023-01-19,Headphones,12,80,960
```

### Combining cut with grep

You can use `grep` to find lines containing specific patterns, and then use `cut` to extract specific fields from those lines:

```bash
grep "Laptop" data/sales.csv | cut -d',' -f3-5
```

This command first finds all lines containing "Laptop" and then extracts fields 3-5 (Quantity, Price, and Total). You should see:

```
5,1200,6000
```

### Combining cut with sort

You can use `sort` to arrange the data based on a specific field:

```bash
cut -d',' -f2,4 data/sales.csv | sort -t',' -k2nr
```

This command extracts the Product (field 2) and Price (field 4), then sorts them based on Price in numerical reverse order. The `-t','` option specifies the delimiter for `sort`, `-k2` indicates sorting by the second field, `n` stands for numerical sort, and `r` for reverse order.

You should see:

```
Product,Price
Laptop,1200
Monitor,200
Headphones,80
Keyboard,50
Mouse,25
```

### Combining cut with sed

The `sed` command is a stream editor that can perform basic text transformations. Here's an example combining `cut` with `sed`:

```bash
cut -d',' -f1,2,5 data/sales.csv | sed 's/,/ - /g'
```

This extracts the Date, Product, and Total fields, then replaces all commas with " - ". You should see:

```
Date - Product - Total
2023-01-15 - Laptop - 6000
2023-01-16 - Mouse - 500
2023-01-17 - Keyboard - 750
2023-01-18 - Monitor - 1600
2023-01-19 - Headphones - 960
```

### Combining cut with awk

The `awk` command is a powerful text processing tool. Here's how to combine it with `cut`:

```bash
cut -d',' -f2-4 data/sales.csv | awk -F',' 'NR > 1 {print $1 " costs $" $3 " per unit"}'
```

This extracts fields 2-4 (Product, Quantity, and Price), then uses `awk` to format a message. The `NR > 1` condition skips the header row, and the print statement formats the output.

You should see:

```
Laptop costs $1200 per unit
Mouse costs $25 per unit
Keyboard costs $50 per unit
Monitor costs $200 per unit
Headphones costs $80 per unit
```

### Processing Multiple Files

You can also use `cut` with multiple files. Let's create another file:

```bash
echo "Category,Product,Stock" > data/inventory.csv
echo "Electronics,Laptop,15" >> data/inventory.csv
echo "Accessories,Mouse,50" >> data/inventory.csv
echo "Accessories,Keyboard,30" >> data/inventory.csv
echo "Electronics,Monitor,20" >> data/inventory.csv
echo "Accessories,Headphones,25" >> data/inventory.csv
```

Now, let's extract the Product field from both files:

```bash
cut -d',' -f2 data/sales.csv data/inventory.csv
```

You should see:

```
Product
Laptop
Mouse
Keyboard
Monitor
Headphones
Product
Laptop
Mouse
Keyboard
Monitor
Headphones
```

The `cut` command processes all files and outputs all results sequentially. Notice that both header rows are included.

By combining `cut` with other text processing tools, you can perform sophisticated data manipulation tasks efficiently in Linux.

*This step is checked by the lab.*

## 5. Practical Applications of the cut Command

In this step, you will explore some practical applications of the `cut` command that you might encounter in real-world scenarios.

### Analyzing Log Files

Log files are a common use case for text processing tools. Let's create a simple Apache-style access log file:

```bash
cd ~/project
cat > data/access.log << EOF
192.168.1.100 - - [15/Feb/2023:10:12:01 -0500] "GET /index.html HTTP/1.1" 200 2048
192.168.1.102 - - [15/Feb/2023:10:13:25 -0500] "GET /images/logo.png HTTP/1.1" 200 4096
192.168.1.103 - - [15/Feb/2023:10:14:10 -0500] "POST /login.php HTTP/1.1" 302 1024
192.168.1.100 - - [15/Feb/2023:10:15:30 -0500] "GET /dashboard.html HTTP/1.1" 200 3072
192.168.1.104 - - [15/Feb/2023:10:16:22 -0500] "GET /css/style.css HTTP/1.1" 404 512
192.168.1.105 - - [15/Feb/2023:10:17:40 -0500] "GET /index.html HTTP/1.1" 200 2048
EOF
```

Let's extract the IP addresses (first field) from the log file:

```bash
cut -d' ' -f1 data/access.log
```

You should see:

```
192.168.1.100
192.168.1.102
192.168.1.103
192.168.1.100
192.168.1.104
192.168.1.105
```

Now, let's extract the HTTP status codes (9th field):

```bash
cut -d' ' -f9 data/access.log
```

You should see:

```
200
200
302
200
404
200
```

### Processing Configuration Files

Another common use case is processing configuration files. Let's create a simple configuration file:

```bash
cat > data/config.ini << EOF
[Database]
host=localhost
port=3306
user=dbuser
password=dbpass

[Server]
host=192.168.1.10
port=8080
maxConnections=100

[Logging]
level=INFO
file=/var/log/app.log
EOF
```

To extract all the parameter names (the part before the equals sign):

```bash
grep -v "^\[" data/config.ini | cut -d'=' -f1
```

This command uses `grep -v "^\["` to exclude section headers (lines starting with `[`), then uses `cut` to extract the part before `=`. You should see:

```
host
port
user
password
host
port
maxConnections
level
file
```

### Extracting Data from CSV Files for Reporting

Let's create a more complex CSV file representing student grades:

```bash
cat > data/grades.csv << EOF
StudentID,Name,Math,Science,English,History,Average
S001,John Smith,85,92,78,88,85.75
S002,Mary Johnson,90,88,92,85,88.75
S003,Robert Davis,78,80,85,92,83.75
S004,Jennifer Lee,95,93,90,87,91.25
S005,Michael Brown,82,85,88,90,86.25
EOF
```

To generate a simple report showing student names and their average grades:

```bash
tail -n +2 data/grades.csv | cut -d',' -f2,6
```

The `tail -n +2` command skips the header row, and `cut` extracts the Name and Average fields. You should see:

```
John Smith,85.75
Mary Johnson,88.75
Robert Davis,83.75
Jennifer Lee,91.25
Michael Brown,86.25
```

To find students with an average grade above 85:

```bash
tail -n +2 data/grades.csv | cut -d',' -f2,6 | awk -F',' '$2 > 85 {print $1 " has an average of " $2}'
```

You should see:

```
John Smith has an average of 85.75
Mary Johnson has an average of 88.75
Jennifer Lee has an average of 91.25
Michael Brown has an average of 86.25
```

### Extract Specific Columns from Command Output

You can use `cut` to extract specific columns from command output. For example, to list only the file names and sizes in the current directory:

```bash
ls -l ~/project/data | tail -n +2 | cut -d' ' -f5,9
```

This command lists files in long format, skips the header row, and extracts the size (field 5) and name (field 9). The exact output will depend on your files, but it will look something like:

```
237 access.log
99 config.ini
203 employees.txt
179 grades.csv
110 inventory.csv
150 sales.csv
264 users.txt
```

These examples demonstrate how the `cut` command can be used in various practical scenarios to extract and process specific parts of text data.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned how to use the Linux `cut` command to extract specific portions of text from files. You have covered:

- The basic usage of `cut` with delimiters to extract fields from structured text files
- How to extract text based on character positions for fixed-width data formats
- Combining `cut` with other text processing tools like `grep`, `sort`, `sed`, and `awk` for more complex data manipulation
- Practical applications of the `cut` command for common scenarios such as log analysis, configuration file processing, and data reporting

The `cut` command is a powerful tool in the Linux text processing toolkit. While it may seem simple at first, its ability to extract specific portions of text makes it invaluable for many data processing tasks. When combined with other Linux commands through pipes, it becomes part of a flexible and powerful text processing system.

Some key takeaways:

- Use `-d` to specify a delimiter and `-f` to select fields when working with structured text
- Use `-c` to extract specific characters when working with fixed-width data
- Combine `cut` with other commands using pipes for more sophisticated processing
- The `cut` command is most effective when data follows a consistent format

With these skills, you can now efficiently extract and process text data in Linux environments, which is essential for various administrative and data processing tasks.

