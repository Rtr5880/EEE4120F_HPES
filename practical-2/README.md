# Practical 2: Mandelbrot set in parallel

The Mandelbrot set calculated in MATLAB, first on one core and then on several at once with the Parallel Computing Toolbox. Four workers were up to 1.75 times faster than the serial version.

![Mandelbrot set at 7680 x 4320](images/mandelbrot.png)

*The 8K image, with 33 million pixels. The colour shows how many steps each point took, up to a limit of 1000.*

## How it works

Each pixel stands for a complex number `c`. Starting from `z = 0`, the program repeats `z = z² + c` until `z` is more than 2 away from zero, or until it reaches 1000 steps. The number of steps gives the pixel its colour.

No pixel depends on any other, so the work is easy to share:

- **Serial version:** two loops go through every row and column.
- **Parallel version:** `parfor` replaces the loop over rows, so different workers calculate different rows at the same time.

The script checks that both versions give exactly the same image, and they did in every test.

## Results

Each time is the average of three runs. Starting the workers isn't included.

| Image | Size | Serial (s) | 2 workers (s) | Speedup | 4 workers (s) | Speedup |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| SVGA | 800 x 600 | 0.74 | 0.72 | 1.03 | 0.93 | 0.80 |
| HD | 1280 x 720 | 1.42 | 1.32 | 1.08 | 1.04 | 1.37 |
| Full HD | 1920 x 1080 | 3.26 | 2.74 | 1.19 | 2.25 | 1.45 |
| 2K | 2048 x 1080 | 3.36 | 2.81 | 1.20 | 2.35 | 1.43 |
| QHD | 2560 x 1440 | 5.42 | 4.73 | 1.15 | 3.47 | 1.56 |
| 4K UHD | 3840 x 2160 | 12.24 | 10.41 | 1.18 | 7.02 | **1.75** |
| 5K | 5120 x 2880 | 21.72 | 18.80 | 1.16 | 13.07 | 1.66 |
| 8K UHD | 7680 x 4320 | 50.12 | 39.31 | 1.28 | 29.13 | 1.72 |

![Speedup for each image size](images/speedup.png)

- **Bigger images gain more.** Sharing out the work takes time, and that cost matters less when there is more work to share.
- **Small images can get slower.** With four workers, SVGA took longer than the serial version.
- **Doubling the workers doesn't double the speed.** Average efficiency, which is the speedup divided by the number of workers, fell from 58% with two workers to 37% with four.
- **Some rows take much longer than others.** Points inside the set always need all 1000 steps, so some workers finish early and wait for the rest.

These results were recorded before a warm-up run was added to the script. The first parallel run on new workers also includes sending them the code, and SVGA was always tested first, so its result may look worse than it should.

## Run it

You need MATLAB R2020b or later with the Parallel Computing Toolbox, and at least four cores. In this folder, run:

```matlab
run_analysis
```

The calculations took about 12 minutes on the computer used here, plus the time to save the images. For a quicker test, remove the largest sizes from `image_sizes` and the matching names from `res_names`.

The script saves an image for every size, along with graphs of the speedup, time and efficiency.
