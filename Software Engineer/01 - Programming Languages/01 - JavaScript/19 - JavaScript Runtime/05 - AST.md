# AST

*JavaScript › JavaScript Runtime*

Source: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-ast

The parser in the previous topic reads raw source code and produces a structured representation without going into detail about what that structure actually looks like.

An AST is exactly that structure since it represents code's grammatical structure as a tree and this topic looks closely at what that tree actually contains.

![An AST represents code's grammatical structure as a tree](../images/js-ast/1789456086355-247064593.png)

*This is the direct output of the parsing stage covered in the previous topic*

---

## 1. What An AST Actually Is

AST stands for abstract syntax tree and it's a tree shaped data structure where each node represents one grammatical piece of the original source code.

> 💡 **What Is An AST?**
> 
> An AST is a tree shaped representation of source code's grammatical structure produced by the parser. Each node represents one piece of the code such as a variable declaration or a function call and nested nodes represent expressions contained within larger ones.

---

## 2. A Simple Example

A single variable declaration like let x equals 5 becomes a small tree with a node for the declaration itself and child nodes for the identifier and the actual value assigned to it.

![A simple variable declaration becomes a small tree](../images/js-ast/1789456087149-361985593.png)

*Each meaningful piece of the statement gets its own node*

```javascript
let x = 5;
console.log("this single line becomes a small tree with nodes for the declaration identifier and value");
```

---

## 3. Nested Expressions Become Nested Nodes

An expression containing another expression inside it such as a plus b becomes a parent node with its own child nodes representing each individual operand.

![A binary expression becomes a node with two child operand nodes](../images/js-ast/1789456087697-642864916.png)

*Nesting in the tree directly mirrors nesting in the original code*

```javascript
let a = 2;
let b = 3;
let sum = a + b;
console.log("the plus expression becomes one node with two child nodes for a and b");
```

---

## 4. Real Tools That Work With An AST

Several real world tools operate directly on an AST rather than on raw text since a structured tree is far easier to analyze transform or check than a flat string ever could be.

![Linters formatters and transpilers all work directly with an AST](../images/js-ast/1789456088264-108471261.png)

*A structured tree is far easier to analyze than raw text*

| Tool Category | What It Does With An AST |
|---|---|
| A linter | walks the tree looking for patterns that violate a style rule |
| A code formatter | rebuilds source text from the tree in a consistent style |
| A transpiler like Babel | transforms the tree into a different but equivalent tree |

---

## 5. Exploring An AST Directly

Tools exist specifically for visualizing the AST a piece of code actually produces which makes the otherwise abstract concept genuinely concrete to see for yourself.

> **AST Explorer Is A Useful Tool**
> 
> A website called AST Explorer lets you paste in real JavaScript code and see the exact tree structure it produces which is a genuinely useful way to build real intuition for how parsing actually works.

---

## 6. Why Understanding The AST Matters

Understanding the AST explains how tools like Babel can transform modern syntax into an older equivalent since they simply walk the tree and rebuild it using different node patterns rather than doing clever text manipulation.

```javascript
function double(n) {
    return n * 2;
}
console.log("Babel transforms this function's AST into an equivalent tree targeting an older syntax");
```

> 💡 **An Analogy For An AST**
> 
> An AST is like a sentence diagram breaking a written sentence down into its subject verb and object rather than leaving it as one flat string of words. That structured breakdown makes the sentence's actual grammar immediately visible.

---

## 7. A Function Declaration As A Tree

A whole function declaration becomes a larger tree combining several of the smaller node types already covered including an identifier for its name and a nested block containing every statement inside it.

```javascript
function greet(name) {
    return "hello " + name;
}
console.log("this whole function becomes one FunctionDeclaration node containing nested parameter and body nodes");
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| AST | a tree shaped representation of code's grammatical structure |
| Node | one piece of the tree representing a specific grammatical element |
| Nesting | child nodes represent expressions contained within larger ones |
| Real uses | linters formatters and transpilers all operate directly on an AST |

---

## 9. Common Mistakes

- Assuming an AST is just a fancy name for the original raw source text
- Forgetting tools like linters and formatters work on the tree rather than plain strings
- Not realizing a transpiler transforms one AST into another equivalent AST
- Overlooking that nesting in the tree directly mirrors nesting in the original code

---

## 10. Key Takeaways

- An AST is a tree shaped representation of code's grammatical structure
- Each node represents one specific grammatical piece of the source code
- Nested expressions in code become nested nodes in the tree
- Linters formatters and transpilers all operate directly on an AST
- Tools like AST Explorer make this otherwise abstract structure genuinely visible

