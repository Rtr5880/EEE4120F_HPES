# Practical 1: 2D convolution

Edge detection written from scratch with loops in MATLAB, then compared with the built-in `conv2` function. Both give exactly the same output, but `conv2` was up to 595 times faster.

![A test image, its vertical edges, its horizontal edges, and both combined](images/edges.png)

*Output of `my_conv2` on one of the images from `make_sample_images.m`.*

## How it works

Convolution slides a small grid of numbers, called a kernel, over an image. At each position it multiplies the numbers by the pixels underneath and adds up the results. The Sobel kernels used here give large values where the brightness changes suddenly, which marks an edge:

| Gx, for vertical edges | Gy, for horizontal edges |
| --- | --- |
| `-1  0  1`<br>`-2  0  2`<br>`-1  0  1` | `-1 -2 -1`<br>` 0  0  0`<br>` 1  2  1` |

`my_conv2` rotates the kernel by 180 degrees, adds zeros around the image, and works through every pixel with two loops. It supports the same three output sizes as `conv2`:

| Mode | Output size, for an M x N image and an m x n kernel |
| --- | --- |
| `full` | (M + m - 1) x (N + n - 1) |
| `same` | M x N |
| `valid` | (M - m + 1) x (N - n + 1) |

## Results

Each time is the average of five runs, after one warm-up run that isn't counted.

| Image | Loops, Gx (s) | Speedup, Gx | Loops, Gy (s) | Speedup, Gy |
| --- | ---: | ---: | ---: | ---: |
| 128 x 128 | 0.0111 | 282 | 0.0102 | 241 |
| 256 x 256 | 0.0431 | 110 | 0.0416 | 103 |
| 512 x 512 | 0.1692 | 527 | 0.1788 | 595 |
| 1024 x 1024 | 0.6636 | 515 | 0.6629 | 543 |
| 2048 x 2048 | 2.6940 | 194 | 2.6700 | 174 |

![Speedup for each image size](images/speedup.png)

- **Same answer:** the largest difference between the two outputs was zero for every image.
- **The loops scale with the number of pixels.** They took about 0.65 microseconds per pixel at every size.
- **`conv2` is compiled and optimised.** It can use several cores and process many pixels at once, while the loops handle one pixel at a time.
- **The speedup drops at 2048 x 2048.** The likely reason is that the image no longer fits in the processor's cache, so `conv2` has to wait for the slower main memory.
- **The 256 x 256 result is unusual.** `conv2` took longer on it than on the 512 x 512 image. These times are under half a millisecond, so small delays from the rest of the computer have a big effect.

## Run it

You need MATLAB R2020b or later. In this folder, run:

```matlab
make_sample_images   % only needed once
run_analysis
```

`make_sample_images` creates five test images from 128 x 128 to 2048 x 2048. The original images used for the results above came from the course and aren't included. You can also add your own PNG images to `sample_images`.

`run_analysis` prints the results, draws the graphs, and saves the measurements in `conv_benchmark_results.mat`.
