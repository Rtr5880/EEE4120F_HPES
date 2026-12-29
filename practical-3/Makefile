# Practical 3: route optimisation with OpenMP and MPI
#
#   make                        builds both programs in the build folder
#   make run-openmp P=4         finds the best route with 4 threads
#   make run-mpi P=4            finds the best route with 4 processes
#   make clean                  deletes the build folder
#
# Add INPUT=inputs/cities4.txt to use another set of cities.

CC     = gcc
MPICC  = mpicc
CFLAGS = -O2 -Wall
P      = 2
INPUT  = inputs/cities10.txt

.PHONY: all run-openmp run-mpi clean

all: build/route_openmp build/route_mpi

build/route_openmp: openmp/wariara_freights_route.c | build
	$(CC) $(CFLAGS) -fopenmp $< -o $@

build/route_mpi: mpi/wariara_freights_route.c | build
	$(MPICC) $(CFLAGS) $< -o $@

run-openmp: build/route_openmp
	./build/route_openmp -p $(P) -i $(INPUT) -o build/result.txt

run-mpi: build/route_mpi
	mpirun -np $(P) ./build/route_mpi -i $(INPUT) -o build/result.txt

build:
	mkdir -p build

clean:
	rm -f build/*
