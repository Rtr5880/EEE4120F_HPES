# Practical 3: Route optimisation with OpenMP and MPI

An electric truck starts at a hub and has to visit every client once, using as little energy as possible. This practical finds the best route with a search program in C, parallelised in two ways: with OpenMP, where threads share memory, and with MPI, where separate processes send each other messages.

With 10 cities and four processes, MPI was 3.06 times faster than one process. OpenMP reached 1.35 times with four threads, although its times also included starting the threads.

## How it works

The number of routes grows very quickly. With 10 cities there are already 362,880 possible orders. **Branch and bound** avoids checking them all:

1. Find a reasonable first route by always going to the cheapest next city. Its cost is the one to beat.
2. Build other routes one city at a time, adding up the energy.
3. As soon as a partial route costs more than the best complete one, drop it along with every route that starts the same way.
4. Whenever a complete route is cheaper, it becomes the new best.

The first choice after the hub splits the search into separate parts, which can run at the same time:

| | OpenMP | MPI |
| --- | --- | --- |
| Memory | Shared by all threads | Separate for each process |
| Sharing the work | One task for each first city | First cities dealt out to the processes in turn |
| Best route so far | Shared, and updated by one thread at a time | Each process keeps its own, and they are compared at the end |
| Input data | Read once, visible to every thread | Read by process 0, then sent to the others |

## Results

Both programs found the same lowest cost for each set of cities, however many threads or processes they used. For example, it was 105 for 4 cities, 155 for 8, 171 for 9 and 207 for 10.

The times below are for the search, in microseconds, on a computer with four hardware threads.

### OpenMP

| Cities | 1 thread | 2 threads | 3 threads | 4 threads | Best speedup |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 4 | 1 | 342 | 445 | 1905 | None |
| 5 | 2 | 133 | 285 | 240 | None |
| 6 | 2 | 152 | 238 | 285 | None |
| 7 | 9 | 144 | 194 | 277 | None |
| 8 | 33 | 154 | 226 | 282 | None |
| 9 | 131 | 205 | 258 | 1369 | None |
| 10 | 730 | 909 | 557 | 542 | 1.35 |

### MPI

| Cities | 1 process | 2 processes | 3 processes | 4 processes | Best speedup |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 4 | 9 | 12 | 17 | 21 | None |
| 5 | 9 | 13 | 32 | 24 | None |
| 6 | 14 | 13 | 16 | 23 | 1.08 |
| 7 | 20 | 15 | 22 | 39 | 1.33 |
| 8 | 67 | 39 | 33 | 35 | 2.03 |
| 9 | 131 | 107 | 80 | 90 | 1.64 |
| 10 | 1030 | 457 | 487 | 337 | 3.06 |

![Speedup for the three largest sets of cities](images/speedup.png)

## What the results show

- **Parallel code needs enough work.** Below 8 cities, the whole search takes less time than starting the threads or sending the messages.
- **MPI scaled well.** Its processes work alone during the search and only communicate at the start and end. With 10 cities, its best time was 337 microseconds.
- **OpenMP looks slower than it is.** Its search time included starting the threads, which takes longer than the search itself for small problems. MPI's processes were already running when its timer started, so the two tables aren't a fair comparison.
- **The work isn't shared evenly.** Some first cities are ruled out almost immediately and others need a long search, so some threads or processes finish early.
- **These runs are very short.** The longest took about 1 millisecond, so small delays affect them. That may explain why two MPI processes appear slightly more than twice as fast with 10 cities.

### Fixing the OpenMP timing

The OpenMP program now starts its threads during setup, so only the search is timed. This was tested on a different computer with two cores, using the median of 300 runs:

| Cities | 1 thread | 2 threads, before | 2 threads, after |
| ---: | ---: | ---: | ---: |
| 4 | 1 | 127 | 30 |
| 10 | 308 | 312 | 207 |

With 10 cities, two threads went from no gain at all to about 1.5 times faster. The four-thread results above haven't been measured again.

## Run it

You need Linux or WSL with GCC and an MPI library. On Ubuntu:

```bash
sudo apt install build-essential openmpi-bin libopenmpi-dev
```

Then, in this folder:

```bash
make
make run-openmp P=4
make run-mpi P=4
```

`P` is the number of threads or processes. Both commands use the 10-city example in `inputs`, where the lowest cost is 143. To use another file, add `INPUT=inputs/cities4.txt`.

The programs can also be run directly:

```bash
./build/route_openmp -p 4 -i inputs/cities10.txt -o result.txt
mpirun -np 4 ./build/route_mpi -i inputs/cities10.txt -o result.txt
```

An input file starts with the number of cities, up to 10. Each line after that gives the energy from the next city to all the earlier ones:

```text
4
12
30 25
18 40 22
```

Here, going between cities 1 and 2 costs 12, and between cities 3 and 4 costs 22. City 1 is the hub. The course files used for the results above aren't included.

Both programs were also checked on 60 random problems with 1 to 10 cities, against a separate solver, and always found the lowest cost.

## Possible improvements

- Let each OpenMP thread keep its own best route and compare them at the end.
- Hand out new work to MPI processes when they finish, instead of dealing it all out at the start.
- Test with more than 10 cities, so that the search takes longer than the overhead.
