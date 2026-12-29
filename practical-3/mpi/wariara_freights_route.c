// =========================================================================
// Practical 3: Minimum Energy Consumption Freight Route Optimization
// =========================================================================
//
// GROUP NUMBER:
//
// MEMBERS:
//    - Morena Mofokeng
//   -  Mokhele Malepe

// ========================================================================
//  PART 2: Minimum Energy Consumption Freight Route Optimization using MPI
// =========================================================================

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <limits.h>
#include <sys/time.h>
#include "mpi.h"

#define MAX_N 10

// ============================================================================
// Global variables (each process has its own copy)
// ============================================================================
int n;
int adj[MAX_N][MAX_N];
int best_cost;          // local best cost for this process (across all its subtrees)
int best_path[MAX_N];   // local best route for this process

// ============================================================================
// Timer as provided in starter code
// ============================================================================
double gettime()
{
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec / 1000000.0;
}

// ============================================================================
// Usage function
// ============================================================================
void Usage(char *program) {
    printf("Usage: mpirun -np <num> %s [options]\n", program);
    printf("-i <file>\tInput file name\n");
    printf("-o <file>\tOutput file name\n");
    printf("-h \t\tDisplay this help\n");
}

// ============================================================================
// Greedy heuristic: returns cost AND stores the route in best_path.
// This gives a valid initial upper bound for this process.
// ============================================================================
int greedy_path_and_cost()
{
    int visited[MAX_N] = {0};
    int path[MAX_N];
    int cur = 0;
    int total_cost = 0;
    int step, j;

    visited[0] = 1;
    path[0] = 0;

    for (step = 1; step < n; step++)
    {
        int next = -1;
        int min_cost = INT_MAX;
        for (j = 0; j < n; j++)
        {
            if (!visited[j] && adj[cur][j] < min_cost)
            {
                min_cost = adj[cur][j];
                next = j;
            }
        }
        if (next == -1) break;   // should not happen (graph is complete)
        total_cost += min_cost;
        visited[next] = 1;
        path[step] = next;
        cur = next;
    }

    memcpy(best_path, path, n * sizeof(int));
    return total_cost;
}

// ============================================================================
// Sequential DFS for Branch‑and‑Bound
// Uses the global best_cost and best_path for this process.
// ============================================================================
void dfs_seq(int level, int cur_city, int cur_cost, int visited[], int path[])
{
    int next;

    if (level == n)
    {
        if (cur_cost < best_cost)
        {
            best_cost = cur_cost;
            memcpy(best_path, path, n * sizeof(int));
        }
        return;
    }

    for (next = 0; next < n; next++)
    {
        if (!visited[next])
        {
            int new_cost = cur_cost + adj[cur_city][next];
            if (new_cost >= best_cost) continue;   // prune
            visited[next] = 1;
            path[level] = next;
            dfs_seq(level + 1, next, new_cost, visited, path);
            visited[next] = 0;
        }
    }
}

// ============================================================================
// Solve a single subtree (given first move from city 0).
// Does NOT reset best_cost – it uses the process's current best bound.
// ============================================================================
void solve_subtree(int first_next)
{
    int visited[MAX_N] = {0};
    int path[MAX_N];

    // Initialise the first two levels of this subtree
    visited[0] = 1;
    visited[first_next] = 1;
    path[0] = 0;
    path[1] = first_next;

    dfs_seq(2, first_next, adj[0][first_next], visited, path);
}

// ============================================================================
// Main
// ============================================================================
int main(int argc, char **argv)
{
    int rank, nprocs;
    int opt;
    int i, j;
    char *input_file = NULL;
    char *output_file = NULL;
    FILE *infile = NULL;
    FILE *outfile = NULL;
    int success_flag = 1;

    double t_init_start = 0.0, t_init_end = 0.0;
    double t_comp_start = 0.0, t_comp_end = 0.0;
    double Tinit = 0.0, Tcomp = 0.0;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &nprocs);

    // Only rank 0 measures initialisation time from the very start
    if (rank == 0)
        t_init_start = gettime();

    // -----------------------------------------------------------------
    // Rank 0: parse arguments, read file, open output
    // -----------------------------------------------------------------
    if (rank == 0)
    {
        n = -1;   // sentinel for error

        while ((opt = getopt(argc, argv, "i:o:h")) != -1)
        {
            switch (opt)
            {
                case 'i': input_file = optarg; break;
                case 'o': output_file = optarg; break;
                case 'h': Usage(argv[0]); success_flag = 0; break;
                default:  Usage(argv[0]); success_flag = 0; break;
            }
        }

        if (success_flag && (input_file == NULL || output_file == NULL))
        {
            Usage(argv[0]);
            success_flag = 0;
        }

        if (success_flag)
        {
            infile = fopen(input_file, "r");
            if (!infile)
            {
                fprintf(stderr, "Error: Cannot open input file '%s'\n", input_file);
                perror("");
                success_flag = 0;
            }
            else
            {
                if (fscanf(infile, "%d", &n) != 1)
                {
                    fprintf(stderr, "Error reading n.\n");
                    success_flag = 0;
                }
                else if (n < 1 || n > MAX_N)
                {
                    fprintf(stderr, "Error: n must be 1..%d\n", MAX_N);
                    success_flag = 0;
                }
                else
                {
                    // Initialise diagonal to 0
                    for (i = 0; i < n; i++)
                        adj[i][i] = 0;

                    // Read lower triangular part
                    for (i = 1; i < n; i++)
                    {
                        for (j = 0; j < i; j++)
                        {
                            if (fscanf(infile, "%d", &adj[i][j]) != 1)
                            {
                                fprintf(stderr, "Error reading matrix at (%d,%d)\n", i, j);
                                success_flag = 0;
                                break;
                            }
                            adj[j][i] = adj[i][j];
                        }
                        if (!success_flag) break;
                    }
                }
                fclose(infile);
            }
        }

        if (success_flag)
        {
            outfile = fopen(output_file, "w");
            if (!outfile)
            {
                fprintf(stderr, "Error: Cannot open output file '%s'\n", output_file);
                perror("");
                success_flag = 0;
            }
        }
    }

    // Broadcast success_flag so all processes know if they should continue
    MPI_Bcast(&success_flag, 1, MPI_INT, 0, MPI_COMM_WORLD);
    if (!success_flag)
    {
        MPI_Finalize();
        return 1;
    }

    // Broadcast n and the adjacency matrix
    MPI_Bcast(&n, 1, MPI_INT, 0, MPI_COMM_WORLD);
    MPI_Bcast(&adj[0][0], MAX_N * MAX_N, MPI_INT, 0, MPI_COMM_WORLD);

    // -----------------------------------------------------------------
    // End of initialisation: record t_init_end (rank 0 only)
    // -----------------------------------------------------------------
    if (rank == 0)
        t_init_end = gettime();

    // -----------------------------------------------------------------
    // (Optional) Warning about work imbalance when processes > first branches
    // -----------------------------------------------------------------
    if (rank == 0 && nprocs > n-1 && n > 1)
    {
        printf("Warning: %d processes > %d first branches. Some processes will be idle.\n",
               nprocs, n-1);
        printf("This will cause work imbalance and lower parallel efficiency.\n");
    }

    // -----------------------------------------------------------------
    // Synchronise all processes before starting computation timing
    // -----------------------------------------------------------------
    MPI_Barrier(MPI_COMM_WORLD);
    if (rank == 0)
        t_comp_start = gettime();

    // -----------------------------------------------------------------
    // Computation phase
    // -----------------------------------------------------------------
    if (n == 1)
    {
        best_cost = 0;
        best_path[0] = 0;
    }
    else
    {
        // 1. Initialise local best bound ONCE for this process (greedy)
        best_cost = greedy_path_and_cost();

        // 2. Distribute first moves (cities 1..n-1) round‑robin among processes
        int my_count = 0;
        for (int next = 1; next < n; next++)
            if ((next - 1) % nprocs == rank)
                my_count++;

        int *my_moves = NULL;
        if (my_count > 0)
        {
            my_moves = (int*)malloc(my_count * sizeof(int));
            int idx = 0;
            for (int next = 1; next < n; next++)
                if ((next - 1) % nprocs == rank)
                    my_moves[idx++] = next;
        }

        // 3. Explore each assigned subtree (best_cost persists across calls)
        for (int k = 0; k < my_count; k++)
            solve_subtree(my_moves[k]);

        if (my_moves) free(my_moves);
    }

    // -----------------------------------------------------------------
    // Global reduction: find the best cost and the process that owns it
    // -----------------------------------------------------------------
    int global_best_cost;
    MPI_Allreduce(&best_cost, &global_best_cost, 1, MPI_INT, MPI_MIN, MPI_COMM_WORLD);

    // Determine the owner of the global best cost (lowest rank among those with that cost)
    int owner_rank = nprocs;   // start with a sentinel larger than any valid rank
    if (best_cost == global_best_cost)
        owner_rank = rank;
    // Reduce to the smallest owner_rank across all processes
    MPI_Allreduce(MPI_IN_PLACE, &owner_rank, 1, MPI_INT, MPI_MIN, MPI_COMM_WORLD);

    // Owner broadcasts its best_path
    if (rank == owner_rank)
        MPI_Bcast(best_path, n, MPI_INT, owner_rank, MPI_COMM_WORLD);
    else
        MPI_Bcast(best_path, n, MPI_INT, owner_rank, MPI_COMM_WORLD);

    best_cost = global_best_cost;

    // -----------------------------------------------------------------
    // Synchronise before ending computation timing
    // -----------------------------------------------------------------
    MPI_Barrier(MPI_COMM_WORLD);
    if (rank == 0)
        t_comp_end = gettime();

    // -----------------------------------------------------------------
    // Output and timing (only rank 0)
    // -----------------------------------------------------------------
    if (rank == 0)
    {
        Tinit = t_init_end - t_init_start;
        Tcomp = t_comp_end - t_comp_start;

        fprintf(outfile, "Optimal route: ");
        for (i = 0; i < n; i++)
            fprintf(outfile, "%d%s", best_path[i] + 1, (i == n-1) ? "" : " ");
        fprintf(outfile, "\nMinimum energy cost: %d\n", best_cost);
        fprintf(outfile, "Tinit: %.6f s\n", Tinit);
        fprintf(outfile, "Tcomp: %.6f s\n", Tcomp);
        fprintf(outfile, "Ttotal: %.6f s\n", Tinit + Tcomp);
        fclose(outfile);

        printf("Done. Best cost = %d\n", best_cost);
        printf("Best route = ");
        for (i = 0; i < n; i++) printf("%d ", best_path[i] + 1);
        printf("\nTinit = %.6f s, Tcomp = %.6f s, Total = %.6f s\n", Tinit, Tcomp, Tinit + Tcomp);
    }

    MPI_Finalize();
    return 0;
}