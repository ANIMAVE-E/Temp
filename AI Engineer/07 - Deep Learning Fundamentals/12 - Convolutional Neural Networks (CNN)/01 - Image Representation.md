# Image Representation

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/image-representation

The previous module covered finding the best hyperparameter settings for training. This module covers convolutional neural networks which are an architecture built specifically for images. It starts with how an image is actually represented as numbers.

![A photo represented as a grid of pixel values forming a matrix of numbers](../images/image-representation/1785843382359-854495885.png)

*This is exactly what image representation means: an image is really just a grid of numbers to a neural network.*

---

## 1. Introduction

### 1.1 What is it?

Image representation is the way a digital image is stored as a grid of numbers. Each number describes the brightness or colour of one pixel. A greyscale photo that is 640 pixels wide and 480 pixels tall is simply a table of 480 rows and 640 columns of numbers.

A colour image stores three numbers per pixel for red and green and blue. So the same photo in colour holds 480 times 640 times 3 which is 921600 numbers. Each number is usually an 8 bit integer from 0 for none of that colour to 255 for full intensity.

### 1.2 Why does it exist?

Image representation exists because neural networks from earlier modules only work with numbers. A JPEG or PNG file is a compressed format made for storage and display. It must be decoded into a plain numeric array before a model can do any maths on it.

### 1.3 Why should you learn it?

Every concept in this module from convolution to pooling operates directly on this numeric image representation. Most early bugs in computer vision code are not model bugs. They are representation bugs such as the wrong channel order or the wrong value range or the wrong dimension order. Understanding the representation makes those bugs easy to spot.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A rangoli made of coloured powder dots or a mosaic made of thousands of tiny coloured tiles looks like a smooth picture from a distance. Up close it is really just a grid of individually coloured pieces. A digital image works the same way. It is a grid of individually coloured pixels that together look like a smooth picture.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team at an e-commerce company wants to sort lakhs of product photos into categories with a neural network. The photos arrive as JPEG and PNG files of different sizes and some are greyscale scans. The network only accepts fixed size arrays of numbers. Image representation is the step that turns every file into the same numeric shape and value range.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear numeric image representation none of the operations covered later in this module like convolution or pooling would have anything concrete to work on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pixel | The smallest unit of a digital image holding one or more colour values |
| Channel | A separate grid of values for one colour component such as red or green or blue |
| Resolution | The width and height of an image measured in pixels |
| Intensity | The value stored for one channel of one pixel. Usually 0 to 255 in an 8 bit image |
| HWC layout | Height then width then channels. Used by Pillow and NumPy and OpenCV |
| CHW layout | Channels then height then width. Used by PyTorch which adds a batch dimension in front to make NCHW |

### 3.2 Fundamental principles

An image is a grid of pixels where each pixel holds one or more numbers describing its colour. This whole grid together becomes a numeric array that a neural network can process. Row 0 is the top of the image and column 0 is the left edge so a pixel is addressed as image[row, column] which is image[y, x] and not image[x, y].

![An image being a grid of pixels each pixel holding one or more numbers describing color and the whole grid becoming a numeric array](../images/image-representation/1785765012289-153429303.png)

*This numeric array is exactly what flows into the convolution operation covered in the next lesson.*

### 3.3 Important components

- Width and height which describe the resolution of the pixel grid.
- Channels which describe how many separate colour values each pixel holds. Greyscale has 1 and RGB has 3 and RGBA adds a fourth transparency channel.
- Pixel intensity values which range from 0 to 255 for standard 8 bit images. Medical and satellite images often use 12 or 16 bits and so have much larger ranges.
- The data type which is usually uint8 when stored and float32 when fed to a model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load an image file that stores pixel values in a compressed format such as JPEG or PNG.
> - Decode it into a grid of pixel values with shape height by width by channels.
> - Convert it to a consistent mode such as RGB and resize it to the size the model expects.
> - Convert the integers to floats and scale them to the range 0 to 1 using feature scaling from an earlier module. Often also normalise each channel with a mean and standard deviation.
> - Rearrange to channels first and stack images into a batch then feed the batch into the network.

### 4.2 Internal processing

Internally an image library such as Pillow reads the file header to find the size and colour mode. It then decompresses the pixel data and stores it in memory. Converting it with np.array gives an array of shape (height, width, channels) and type uint8. Converting colour to greyscale with Pillow uses the weighted sum L = 0.299 R + 0.587 G + 0.114 B because human eyes are most sensitive to green.

### 4.3 Data flow

An image file flows through decoding into a uint8 array of shape (H, W, C). It is then scaled to float32 and rearranged to (C, H, W). Many images are stacked into a batch of shape (N, C, H, W) which flows into the neural network exactly like any other numeric input from earlier modules.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A greyscale image needs only one channel per pixel while a colour image needs three channels for red and green and blue. Different image types need different channel counts. A first convolution layer is built for a fixed number of input channels so every image fed to it must have that same count.

![A grayscale image needing one channel per pixel a color image needing three channels for red green and blue and different image types needing different channel counts](../images/image-representation/1785765013614-375650435.png)

*This channel structure is exactly what the convolution operation covered in the next lesson is designed to process.*

### 5.2 Component interaction

- Image representation feeds directly into the convolution operation covered in the next lesson.
- It builds on the numeric input and tensor concepts from earlier modules applied to grid shaped data.
- Feature scaling from an earlier module is commonly applied to pixel values before training.

### 5.3 Scalability considerations

Memory grows with width times height times channels. One 224 by 224 RGB image is 150528 numbers. As float32 that is about 600 KB. A batch of 256 such images is about 154 MB before the network even starts. Doubling the width and height multiplies this by four. This is why images are usually stored as compressed files or uint8 arrays and converted to float only inside the data loader.

### 5.4 Where it fits in production

Every production computer vision system starts with this same loading and representation step. The exact preprocessing used in training such as resize size and channel order and normalisation values must be repeated exactly at inference time or accuracy drops silently.

---

## 6. Examples

### 6.1 Beginner example

Building a tiny 6 by 6 greyscale image from a NumPy array and reading it back. The 255 values are the eyes and the 200 values form a smile.

```python
import numpy as np
from PIL import Image

pixels = np.array([
    [  0,   0,   0,   0,   0,   0],
    [  0, 255,   0,   0, 255,   0],
    [  0,   0,   0,   0,   0,   0],
    [  0, 200,   0,   0, 200,   0],
    [  0,   0, 200, 200,   0,   0],
    [  0,   0,   0,   0,   0,   0],
], dtype=np.uint8)

image = Image.fromarray(pixels)
back = np.array(image)

print("PIL mode:", image.mode, " size (width, height):", image.size)
print("array shape:", back.shape, " dtype:", back.dtype)
print("min and max:", back.min(), back.max())
print("pixel at row 1 column 1:", back[1, 1])
```

```text
PIL mode: L  size (width, height): (6, 6)
array shape: (6, 6)  dtype: uint8
min and max: 0 255
pixel at row 1 column 1: 255
```

Mode L is Pillow's name for 8 bit greyscale. A greyscale image is just a 2 dimensional array with one number per pixel. Notice that Pillow reports size as width then height while NumPy reports shape as height then width.

### 6.2 Intermediate example

Building a small colour image with a red square on a blue background then inspecting its channels and converting it to greyscale.

```python
import numpy as np
from PIL import Image

rgb = np.zeros((4, 6, 3), dtype=np.uint8)
rgb[:, :] = [30, 60, 200]
rgb[1:3, 2:4] = [255, 0, 0]

image = Image.fromarray(rgb)
r, g, b = image.split()

print("array shape (height, width, channels):", rgb.shape)
print("background pixel:", rgb[0, 0], " square pixel:", rgb[1, 2])
print("red channel row 1:", np.array(r)[1])
print("blue channel row 1:", np.array(b)[1])

gray = np.array(image.convert("L"))
print("grayscale shape:", gray.shape, " background:", gray[0, 0], " square:", gray[1, 2])
```

```text
array shape (height, width, channels): (4, 6, 3)
background pixel: [ 30  60 200]  square pixel: [255   0   0]
red channel row 1: [ 30  30 255 255  30  30]
blue channel row 1: [200 200   0   0 200 200]
grayscale shape: (4, 6)  background: 67  square: 76
```

Each pixel is now three numbers. The red channel is bright where the square is and the blue channel is bright in the background. Converting to greyscale gives 0.299 times 30 plus 0.587 times 60 plus 0.114 times 200 which rounds to 67 for the background. The pure red square becomes only 76. Very different colours can end up with similar grey values so greyscale loses information.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An X-ray screening model and a product photo tagger look very different but both begin the same way. Files are decoded into arrays and converted to the right number of channels and resized and scaled. X-rays are often 1 channel with 12 or 16 bit values while product photos are 3 channel 8 bit images. Getting this step right is the first item on any computer vision checklist.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that converts a Pillow image into a PyTorch tensor ready for a CNN. It does each step by hand so you can see exactly what happens. In real projects torchvision transforms do the same work.

```python
import numpy as np
import torch
from PIL import Image

image = Image.new("RGB", (64, 48), color=(120, 180, 90))
array = np.array(image)
print("PIL size (width, height):", image.size)
print("NumPy array shape (H, W, C):", array.shape, array.dtype)

tensor = torch.from_numpy(array).permute(2, 0, 1).float() / 255.0
print("Tensor shape (C, H, W):", tuple(tensor.shape), tensor.dtype)
print("Red value at top left:", round(tensor[0, 0, 0].item(), 4))

mean = torch.tensor([0.485, 0.456, 0.406]).view(3, 1, 1)
std = torch.tensor([0.229, 0.224, 0.225]).view(3, 1, 1)
normalized = (tensor - mean) / std
print("Normalized red at top left:", round(normalized[0, 0, 0].item(), 4))

batch = normalized.unsqueeze(0)
print("Batch shape (N, C, H, W):", tuple(batch.shape))
print("Memory for one float32 image:", tensor.numel() * 4, "bytes")
```

```text
PIL size (width, height): (64, 48)
NumPy array shape (H, W, C): (48, 64, 3) uint8
Tensor shape (C, H, W): (3, 48, 64) torch.float32
Red value at top left: 0.4706
Normalized red at top left: -0.0629
Batch shape (N, C, H, W): (1, 3, 48, 64)
Memory for one float32 image: 36864 bytes
```

### 7.2 Code explanation

- np.array turns the Pillow image into a uint8 array in HWC layout. A 64 wide and 48 tall image becomes shape (48, 64, 3).
- permute(2, 0, 1) moves the channel axis to the front to get the CHW layout PyTorch expects. Dividing by 255 scales values to 0 to 1 so the red value 120 becomes 0.4706.
- The mean and std values are the standard ImageNet statistics. Subtracting the mean and dividing by the std gives values centred near zero. Pretrained models expect exactly this normalisation.
- unsqueeze(0) adds the batch dimension to give NCHW. A CNN layer always expects a batch even if it holds one image.
- torchvision's ToTensor transform or the newer v2.ToImage plus v2.ToDtype(torch.float32, scale=True) combine the permute and the scaling into one step.

### 7.3 Best coding practices

- Always scale pixel values to a range like 0 to 1 and apply the same normalisation the model was trained with.
- Convert every image to the same mode with image.convert('RGB') so greyscale and RGBA files do not break the batch.
- Resize every image to the same height and width before stacking them into a batch.
- Print the shape and dtype and min and max of the first batch before training starts.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pillow which is the standard Python library for loading and manipulating images.
- Torchvision which provides image decoding and transforms for PyTorch.
- OpenCV which is fast and widely used in production but loads colour images in BGR order instead of RGB.
- pydicom and nibabel for medical image formats such as DICOM and NIfTI.

### 8.2 Frameworks

Most deep learning frameworks provide built-in utilities for loading images directly into tensors. PyTorch uses torchvision datasets and transforms with a DataLoader. Keras provides keras.utils.image_dataset_from_directory. Hugging Face datasets can load image folders and apply image processors that match each pretrained model.

### 8.3 Tools

Matplotlib's imshow is the quickest way to check that an array still looks like the original picture. If an image looks blue tinted then the channels are probably in BGR order. If it looks scrambled then the dimensions are probably in the wrong order.

### 8.4 When to use each

Use Pillow or torchvision for most tasks. Use OpenCV when you need speed or video and remember to convert BGR to RGB. Use specialised libraries such as pydicom for medical scans that store extra bits and metadata.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a simple consistent numeric format that neural networks can process directly.
- Works uniformly across grayscale color and other multi-channel image types.

### 9.2 Drawbacks

- High resolution images require significant memory especially for large datasets.
- Raw pixel values do not capture higher-level patterns such as edges and shapes that the operations later in this module are designed to extract.
- The same object shifted by a few pixels gives a completely different array which a plain network struggles with.

### 9.3 Trade-offs

Higher resolution images preserve more detail but require more memory and compute a trade-off that must be balanced based on the task and available hardware.

### 9.4 Common mistakes

- Forgetting to scale pixel values before training which can slow down or destabilise learning.
- Mixing images with inconsistent channel counts like greyscale and colour without converting them.
- Feeding HWC arrays to a PyTorch model that expects CHW.
- Loading with OpenCV and treating BGR as RGB which silently hurts a pretrained model.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice converts all images to the same colour mode and resolution and scales pixel values to a consistent range. When using a pretrained model the exact resize and normalisation from its training recipe are copied.

### 10.2 Optimization techniques

Preprocess and cache image data efficiently to avoid repeatedly decoding the same files during training. Use several DataLoader workers so decoding runs in parallel with the GPU.

### 10.3 Performance recommendations

Choose an image resolution that balances detail preservation against memory and compute constraints. 224 by 224 is a common default for classification while detection and medical tasks often need larger images to keep small details.

---

## 11. Real Company Usage

### 11.1 ImageNet

The ImageNet dataset made the 224 by 224 RGB input and the per channel mean and std normalisation a standard. Most pretrained image models in torchvision and Hugging Face still expect this format.

### 11.2 MNIST

The classic MNIST handwritten digit dataset stores each digit as a 28 by 28 greyscale image with values from 0 to 255. It is usually the first image dataset people train a CNN on.

### 11.3 Medical imaging

Hospitals store X-ray and CT scans in the DICOM format which often holds 12 or 16 bit greyscale values. These have to be windowed and scaled carefully before a neural network can use them.

### 11.4 Production architecture

A production vision service usually has a decode and preprocess step in front of the model. It validates the file and decodes it and converts the mode and resizes and normalises. The same code is shared between training and serving so the two never drift apart.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Load several images of different types grayscale and color and inspect their numeric representations.

### 12.2 Step-by-step implementation

1. Load a greyscale image and a colour image and print their mode and shape and dtype.
2. Split the colour image into its three channels and view each one with matplotlib.
3. Convert both to RGB and resize them to the same size.
4. Scale both to the 0 to 1 range and convert them to CHW tensors and stack them into one batch.
5. Print the final batch shape and confirm it is (2, 3, H, W).

### 12.3 Production-ready approach

A production-ready approach uses efficient well-tested image loading libraries and consistently scales and resizes images before training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally loading a colour image as greyscale or the reverse which causes a channel count mismatch. Another is a PNG with an alpha channel that gives 4 channels instead of 3. Calling convert('RGB') on every image prevents both.

### 13.2 Debugging techniques

If a model raises a shape error early in training then print the loaded tensor's shape and compare it with what the first layer expects. If training runs but accuracy is poor then plot a few input images after preprocessing to check colours and orientation.

### 13.3 Monitoring

Monitor for unexpected image dimensions or channel counts or very dark and very bright images when ingesting images from varied real-world sources such as user uploads.

### 13.4 Logging

Log image dimensions and channel counts during data loading to catch inconsistencies early.

### 13.5 Security

Validate image files from untrusted sources before processing. Malformed or extremely large files can crash decoders or exhaust memory. Pillow raises a DecompressionBombError for images far beyond its MAX_IMAGE_PIXELS limit. Keep image libraries up to date because decoders have had security bugs.

### 13.6 Cost optimization

Choosing an appropriate image resolution avoids unnecessary memory and compute costs from processing images larger than the task requires.

---

## 14. Summary

### 14.1 Key takeaways

- An image is represented as a grid of numeric pixel values.
- Channels describe how many separate colour values each pixel holds.
- Pillow and NumPy use HWC while PyTorch uses CHW with a batch dimension in front.
- Pixel values are scaled from 0 to 255 integers to floats before they reach a model.

### 14.2 Important points to remember

- Greyscale images use one channel while colour images typically use three.
- Scale and normalise pixel values exactly as the model expects.
- The next lesson covers the convolution operation which actually processes this numeric image data.

### 14.3 Quick revision

An image is represented as a numeric grid of pixel values with channels describing color information forming the foundation for every operation in this module. The next lesson covers the convolution operation the core computation that actually processes this numeric image data.

