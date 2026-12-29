# EEE4120F High Performance Embedded Systems

Practicals for the EEE4120F High Performance Embedded Systems course at the University of Cape Town, 2026. They look at how to make programs run faster, from optimised library functions to parallel programming, and end with a processor designed from scratch.

![Mandelbrot set at 7680 x 4320](practical-2/images/mandelbrot.png)

*The Mandelbrot set from Practical 2, calculated in parallel at 8K resolution.*

## Practicals

| Practical | What it does | Main result | Tools |
| --- | --- | --- | --- |
| [1: 2D convolution](practical-1/README.md) | Edge detection written with loops, compared with MATLAB's own function | The built-in function was up to 595 times faster | MATLAB |
| [2: Mandelbrot set](practical-2/README.md) | Calculates the same image on one core and on several | Up to 1.75 times faster with 4 workers | MATLAB, Parallel Computing Toolbox |
| [3: Route optimisation](practical-3/README.md) | Finds the route that uses the least energy, with threads and with separate processes | Up to 3.06 times faster with 4 processes | C, OpenMP, MPI |
| [4: StarCore-1 processor](practical-4/README.md) | A 16-bit processor that finishes one instruction in every clock cycle | All module and full-program tests passed | Verilog, Icarus Verilog, GTKWave |

Practicals 1 and 2 include the code. Practicals 3 and 4 have the method and results only.

For the course project, StarCore-1 was extended to run encrypted programs. That has its own repository: [starcore-secure-boot](https://github.com/Rtr5880/starcore-secure-boot).

## What they showed

- **Use optimised libraries where they exist.** In Practical 1, replacing loops with `conv2` helped far more than adding cores did in Practicals 2 and 3.
- **Parallel code has a cost.** Starting workers, sending data and sharing results all take time, so small problems can end up slower.
- **More cores give less and less.** In Practical 2, average efficiency fell from 58% with two workers to 37% with four.
- **Uneven work limits the speedup.** Some rows or routes take much longer than others, which leaves some cores waiting.

## Skills covered

- **Parallel programming:** `parfor`, OpenMP tasks, MPI messages and shared or separate memory
- **Performance testing:** fair timing, warm-up runs, speedup, efficiency and checking that faster code gives the same answer
- **Algorithms:** 2D convolution, the Mandelbrot set, and branch and bound search
- **Digital design:** a single-cycle processor, its control logic and self-checking testbenches in Verilog

## Running the code

Practicals 1 and 2 need MATLAB R2020b or later, and Practical 2 also needs the Parallel Computing Toolbox. Open the practical's folder in MATLAB and follow the steps on its page.

## Team

Morena Mofokeng and Mokhele Malepe.
