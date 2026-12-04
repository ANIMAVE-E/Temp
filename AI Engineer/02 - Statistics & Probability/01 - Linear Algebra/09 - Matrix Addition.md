# Matrix Addition

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/matrix-addition

Matrix addition extends the vector addition from earlier in this module from a single row or column of numbers to a full grid of them. There is nothing more to it than adding matching positions together. Yet it quietly shows up in real AI workflows from accumulating gradients to averaging fine-tuned models.

![Two matrices of the same shape being added position by position into a result matrix](../images/matrix-addition/1785178390484-877557302.png)

*The whole operation in one picture.*

---

## 1. Adding Two Matrices

Matrix addition works position by position: the number in row i column j of the result is simply the sum of the numbers in row i column j of each input matrix.

![Two 2 by 2 matrices added together each matching position summed to produce the result matrix](../images/matrix-addition/inline-27.svg)

*Every position adds independently with no interaction between different positions at all.*

```python
import numpy as np
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
print(A + B)
# [[ 6  8]
#  [10 12]]
```

This also means matrix addition never changes the shape. Adding two 3 by 4 matrices always produces another 3 by 4 matrix because every position in the inputs has exactly one matching position in the output.

A matrix is really several vectors stacked together. Adding two matrices is the same as adding each row vector to the matching row of the other matrix. It is the vector addition from earlier in this module done one row at a time.

> **A quick mental model**
> 
> Picture two identical grids laid directly on top of each other with the numbers in matching cells simply added together to produce a third grid of the same size. That single picture is the entire operation this lesson covers.

---

## 2. Shapes Must Match Exactly

Addition is only defined when both matrices have the exact same shape same number of rows and same number of columns. There is no position in one matrix without a matching position in the other to add it to.

```python
import numpy as np

A = np.array([[1, 2], [3, 4]])       # shape (2, 2)
C = np.array([[1, 2, 3]])            # shape (1, 3)
try:
    A + C
except ValueError as e:
    print("ValueError:", e)
# ValueError: operands could not be broadcast together with shapes (2,2) (1,3)
```

> **An exception not a silent bug**
> 
> Shapes like (2, 2) and (1, 3) cannot be lined up in any way. So NumPy raises a clear ValueError straight away. Be careful though: some mismatched shapes do not raise an error at all because NumPy broadcasts them as section 2.1 shows. The loud error is the friendly case.

This strictness helps you. A silent wrong result from mismatched shapes would be far more dangerous than a loud error. In a machine learning pipeline a wrong but plausible looking number can go unnoticed for a long time.

A useful habit to build early: whenever two matrices are about to be combined in code print both shapes first. It takes a second and confirms the operation is valid before you look at any numbers.

---

### 2.1 A Special Case: Adding a Single Row Everywhere

NumPy does allow some shape mismatches through a feature called broadcasting. Adding a single row or a single number to every row of a larger matrix happens automatically. This is a convenience of NumPy. In pure mathematics matrix addition still needs two matrices of the same shape.

```python
M = np.array([[1, 2], [3, 4]])
row = np.array([10, 20])
print(M + row)
# [[11 22]
#  [13 24]]
```

NumPy decides this by comparing the two shapes starting from the last dimension. Two dimensions are compatible when they are equal or when one of them is 1. Here M has shape (2, 2) and row has shape (2,). NumPy treats row as shape (1, 2) and copies it down both rows of M. The same rule lets a single number be added to every entry.

A single column works the same way. A column of shape (2, 1) is copied across both columns:

```python
col = np.array([[100], [200]])   # shape (2, 1)
print(M + col)
# [[101 102]
#  [203 204]]
```

This convenience has a cost. Broadcasting can hide a real shape mistake by succeeding silently. A classic example is adding a column of shape (3, 1) to a flat array of shape (3,). You may expect three numbers but you get a 3 by 3 matrix:

```python
a = np.array([[1], [2], [3]])   # shape (3, 1)
b = np.array([10, 20, 30])      # shape (3,)
print((a + b).shape)
# (3, 3)
```

So be intentional about when you want broadcasting. When you expect exact shapes check them first.

---

## 3. Matrix Subtraction

Subtraction works identically position by position just with subtraction instead of addition and it requires the same matching shapes.

```python
print(B - A)
# [[4 4]
#  [4 4]]
```

```python
A = np.array([[10, 8], [6, 4]])
B = np.array([[1, 2], [3, 4]])
print(A - B)
# [[9 6]
#  [3 0]]
```

Subtraction shows up just as often as addition in real workflows most commonly when measuring how much a matrix has changed between two points in time comparing a model weights before and after a single training step for example.

A matrix full of zeros the direct extension of the zero vector covered earlier in this module plays the same do-nothing role for addition that it does for vectors: adding it to any matrix or subtracting it from any matrix leaves that matrix completely unchanged.

---

### 3.1 Subtraction as Negative Addition

Just like vector subtraction matrix subtraction can be rewritten as adding the negative `A minus B` equals `A plus (negative B)` where negating a matrix simply flips the sign of every single entry.

```python
B = np.array([[5, 6], [7, 8]])
negative_B = -B
print(negative_B)
# [[-5 -6]
#  [-7 -8]]
```

This reframing is more than a trick. It means every rule that holds for addition also helps with subtraction once you think of it as adding a negated matrix. Many linear algebra proofs use exactly this step.

Negation itself is simply scalar multiplication by -1 applied to every entry of the matrix.

---

## 4. Why Matrix Addition Matters in AI

- Averaging model weights: combining the weight matrices of several models fine-tuned from the same starting point into one model. This is called weight averaging or model merging.
- Accumulating gradients: summing gradient matrices across several small batches before applying one combined update. This lets a GPU with limited memory behave as if it used a bigger batch.
- Residual connections: a core building block of ResNets and Transformers that adds a layer's output matrix directly to that same layer's input matrix.

Residual connections deserve a closer look because they are central to modern deep learning. Very deep networks used to become harder to train as more layers were stacked. The 2015 ResNet paper added each block's input directly back onto its output. This simple addition made networks with more than a hundred layers trainable. Every Transformer layer uses the same trick today.

These three examples use the same operation for three different purposes. A few simple mathematical tools get reused across very different parts of AI systems.

---

### 4.1 Federated Learning: Combining Models Without Sharing Data

> **A real-world scenario**
> 
> Federated learning trains a model separately on several different devices or organizations that cannot share their raw data directly then combines the resulting weight matrices usually by averaging into one improved shared model. Matrix addition is the literal mechanical step that makes this combination possible without any of the original private data ever needing to be exchanged.

This use case is worth remembering. Privacy preserving collaboration between organisations sounds like it needs something sophisticated. Yet the step that combines their work is the same position by position addition followed by a division.

---

### 4.2 A Worked Example: Averaging Two Models

Say two separately trained models produced slightly different weight matrices for the same layer. Averaging them is nothing more than adding the two matrices together and dividing by 2 the exact matrix version of averaging vectors covered earlier in this module.

```python
weights_model_1 = np.array([[0.2, 0.5], [0.1, 0.4]])
weights_model_2 = np.array([[0.3, 0.4], [0.2, 0.3]])
averaged = (weights_model_1 + weights_model_2) / 2
print(averaged)
# [[0.25 0.45]
#  [0.15 0.35]]
```

The same idea scales to more models. Summing ten weight matrices and dividing by ten follows exactly the same pattern. There is one important condition though. Weight averaging works when the models started from the same weights. Examples are several fine-tunes of one pretrained model (the model soups technique) or federated clients that all start each round from the shared model. Averaging two models trained from different random starts usually gives a broken model because their hidden units are not lined up in the same order.

Notice that the averaging works on the numbers alone. The same code would average image pixels or financial tables without any change.

---

## 5. Properties: Commutative and Associative

Just like ordinary number addition and vector addition before it matrix addition is commutative `A + B` always equals `B + A` and associative grouping does not change the result. Matrix subtraction again like vector subtraction is neither.

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
print(A + B)
print(B + A)   # identical to A + B
```

These are the same commutative and associative properties you saw for vector addition. They carry over unchanged because matrix addition is just vector addition applied to each row.

---

### 5.1 Checking Associativity With Three Matrices

```python
A = np.array([[1, 0], [0, 1]])
B = np.array([[2, 1], [1, 2]])
C = np.array([[0, 3], [3, 0]])
print((A + B) + C)
print(A + (B + C))   # identical result either way
# [[3 4]
#  [4 3]]
# [[3 4]
#  [4 3]]
```

A code check like this is an example and not a proof. The proof is short: each entry of the result is an ordinary sum of numbers and ordinary addition is associative. So every entry comes out the same whichever pair you add first.

---

### 5.2 Why Associativity Is Not Just a Curiosity

In distributed training gradient matrices computed on different machines are summed before the update. Associativity and commutativity mean the order in which machines finish does not change the mathematical result. So the system does not need to enforce a strict combining order. One practical caveat: computers store numbers as floating point values and floating point addition is only approximately associative. Different orders can differ in the last few decimal places. This is why two runs of the same distributed job can show tiny differences in the final weights.

Remember that this freedom belongs to addition. Matrix multiplication looks similar on the page but it is not commutative. A times B is usually different from B times A as the next lesson shows.

---

## 6. A Worked Example

```python
P = np.array([[2, 0], [1, 3]])
Q = np.array([[1, 1], [4, 2]])
print(P + Q)
# [[3 1]
#  [5 5]]
print(P - Q)
# [[ 1 -1]
#  [-3  1]]
```

Notice the subtraction result includes negative numbers where Q had a larger entry than P. That is completely normal. Matrix subtraction has no requirement that the result stay positive.

Working through both results side by side shows a pattern. Every entry of P minus Q is the exact negative of the matching entry of Q minus P.

```python
P = np.array([[2, 0], [1, 3]])
Q = np.array([[1, 1], [4, 2]])
print(2 * P + Q)
# [[5 1]
#  [6 8]]
```

Combining scalar multiplication with matrix addition in one expression like this is extremely common. Weighted sums of matrices show up constantly in optimization algorithms and model blending.

In `2 * P + Q` NumPy multiplies first and adds second just like ordinary arithmetic. So every entry of P is doubled before Q is added. Writing `(2 * P) + Q` with brackets makes the order obvious to anyone reading your code. This pattern of scaling and then adding reappears in the gradient descent update later in the course.

---

## 7. Common Mistakes

- Trying to add two matrices with different shapes and expecting NumPy to figure out a sensible result.
- Confusing matrix addition with matrix multiplication. They are entirely different operations covered in separate lessons.
- Forgetting to divide by the count when averaging several matrices and leaving a sum instead of an average.
- Assuming matrix addition combines rows and columns the way matrix multiplication does. It only ever touches matching positions.
- Adding a matrix and a vector without checking whether broadcasting will give the shape you intended.

> **A useful sanity check**
> 
> Before adding two matrices in real code print both shapes side by side. It takes a second and catches the shape mistakes above before they become a runtime error or worse a silently broadcast result you did not intend.

A final gut check: if a matrix result ever looks surprising first confirm which operation you meant. Did you mean addition or element-wise multiplication or true matrix multiplication? Check that before assuming the numbers themselves are wrong.

---

## 8. A Note on Element-Wise vs Matrix Operations

One distinction becomes important in the next lesson. Addition and subtraction are always element-wise: each position matches the same position with no exceptions. Multiplication in NumPy comes in two forms and only one of them is element-wise:

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
print(A * B)    # element-wise, like addition
# [[ 5 12]
#  [21 32]]
print(A @ B)    # true matrix multiplication
# [[19 22]
#  [43 50]]
```

The `*` operator multiplies matching positions just as `+` adds them. The `@` operator is true matrix multiplication which mixes rows with columns. The next lesson explains exactly how `@` produced 19, 22, 43 and 50.

---

## Key Takeaway

Matrix addition and subtraction work position by position exactly extending the vector versions of these operations to a full grid of numbers and both require the two matrices involved to share the exact same shape.

This simple operation is doing real practical work in AI systems: averaging trained models accumulating gradients across batches and forming the residual connections that make modern deep networks easier to train all built from nothing more than adding matching positions together.

Matrix multiplication comes next. It looks similar on the page but works in a very different way. Keep the picture of two grids laid on top of each other for addition only.

