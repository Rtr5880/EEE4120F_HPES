// =========================================================================
// Practical 3: Minimum Energy Consumption Freight Route Optimization
// =========================================================================
//
// MEMBERS:
//   - Morena Mofokeng
//   - Mokhele Malepe
//
// =========================================================================
//  PART 1: Minimum Energy Consumption Freight Route Optimization using OpenMP
// =========================================================================

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/time.h>
#include <omp.h>
#include <limits.h>
#include <string.h>

#define MAX_N 10

// ============================================================================
// Global variables
// ============================================================================

int procs = 1;
int n;
int adj[MAX_N][MAX_N];
int best_cost;
int best_path[MAX_N];

// ============================================================================
// Timing
// ============================================================================
double gettime()
{
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec / 1000000.0;
}

// ============================================================================
// Usage
// ============================================================================
void Usage(char *program)
{
    printf("Usage: %s [options]\n", program);
    printf("-p <num>\tNumber of processors/threads to use\n");
    printf("-i <file>\tInput file name\n");
    printf("-o <file>\tOutput file name\n");
    printf("-h \t\tDisplay this help\n");
}

// ============================================================================
// Greedy heuristic: returns cost AND fills best_path with the greedy route.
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
        if (next == -1) break;   // should not happen
        total_cost += min_cost;
        visited[next] = 1;
        path[step] = next;
        cur = next;
    }

    // Store the greedy route as the initial best
    memcpy(best_path, path, n * sizeof(int));
    return total_cost;
}

// ============================================================================
// Sequential DFS (Branch & Bound)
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

void solve_sequential()
{
    int visited[MAX_N] = {0};
    int path[MAX_N];

    // Initial bound: greedy route (cost and path stored in best_cost/best_path)
    best_cost = greedy_path_and_cost();

    visited[0] = 1;
    path[0] = 0;

    dfs_seq(1, 0, 0, visited, path);
}

// ============================================================================
// Reads the shared best cost safely while other threads may be changing it
// ============================================================================
static inline int current_best()
{
    int cost;
    #pragma omp atomic read
    cost = best_cost;
    return cost;
}

// ============================================================================
// Task function for OpenMP
// ============================================================================
void dfs_task(int level, int cur_city, int cur_cost, int visited[], int path[])
{
    int next;

    if (level == n)
    {
        #pragma omp critical
        {
            if (cur_cost < best_cost)
            {
                #pragma omp atomic write
                best_cost = cur_cost;
                memcpy(best_path, path, n * sizeof(int));
            }
        }
        return;
    }

    for (next = 0; next < n; next++)
    {
        if (!visited[next])
        {
            int new_cost = cur_cost + adj[cur_city][next];
            if (new_cost >= current_best()) continue;   // prune
            visited[next] = 1;
            path[level] = next;
            dfs_task(level + 1, next, new_cost, visited, path);
            visited[next] = 0;
        }
    }
}

void solve_parallel()
{
    // Initial bound using greedy (stores route in best_path)
    best_cost = greedy_path_and_cost();

    #pragma omp parallel
    {
        #pragma omp single
        {
            for (int next = 1; next < n; next++)
            {
                int new_cost = adj[0][next];
                if (new_cost >= current_best()) continue;
                #pragma omp task firstprivate(next, new_cost) default(shared)
                {
                    int local_visited[MAX_N] = {0};
                    int local_path[MAX_N];
                    local_visited[0] = 1;
                    local_visited[next] = 1;
                    local_path[0] = 0;
                    local_path[1] = next;
                    dfs_task(2, next, new_cost, local_visited, local_path);
                }
            }
        }
    }
}

// ============================================================================
// Main
// ============================================================================
int main(int argc, char **argv)
{
    double t_init_start, t_init_end, t_comp_start, t_comp_end;
    double Tinit, Tcomp, Ttotal;

    int opt;
    int i, j;
    char *input_file = NULL;
    char *output_file = NULL;
    FILE *infile = NULL;
    FILE *outfile = NULL;
    int success_flag = 1;

    t_init_start = gettime();

    // Parse arguments
    while ((opt = getopt(argc, argv, "p:i:o:h")) != -1)
    {
        switch (opt)
        {
            case 'p': procs = atoi(optarg); break;
            case 'i': input_file = optarg; break;
            case 'o': output_file = optarg; break;
            case 'h': Usage(argv[0]); success_flag = 0; break;
            default:  Usage(argv[0]); success_flag = 0; break;
        }
    }

    if (success_flag && (input_file == NULL || output_file == NULL || procs < 1))
    {
        Usage(argv[0]);
        success_flag = 0;
    }

    // Check thread limit
    if (success_flag)
    {
        int max_threads = omp_get_max_threads();
        if (procs > max_threads)
        {
            fprintf(stderr, "Warning: Requested %d threads, only %d available. Reducing.\n", procs, max_threads);
            procs = max_threads;
        }
    }

    // Read input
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
                fprintf(stderr, "Error: Failed to read n from input file.\n");
                success_flag = 0;
            }
            else if (n < 1 || n > MAX_N)
            {
                fprintf(stderr, "Error: n must be between 1 and %d\n", MAX_N);
                success_flag = 0;
            }
            else
            {
                // Initialise diagonal
                for (i = 0; i < n; i++) adj[i][i] = 0;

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

    if (!success_flag) return 1;

    // Start the threads now, so that this counts as setup and not as search time
    int threads = 1;
    omp_set_num_threads(procs);
    if (procs > 1)
    {
        #pragma omp parallel
        {
            #pragma omp single
            threads = omp_get_num_threads();
        }
    }

    t_init_end = gettime();
    Tinit = t_init_end - t_init_start;

    printf("Running with %d threads on a graph with %d nodes\n", threads, n);

    // Solve
    t_comp_start = gettime();
    if (n == 1)
    {
        best_cost = 0;
        best_path[0] = 0;
    }
    else if (procs == 1)
        solve_sequential();
    else
        solve_parallel();
    t_comp_end = gettime();
    Tcomp = t_comp_end - t_comp_start;
    Ttotal = Tinit + Tcomp;

    // Output
    fprintf(outfile, "Optimal route: ");
    for (i = 0; i < n; i++)
        fprintf(outfile, "%d%s", best_path[i] + 1, (i == n-1) ? "" : " ");
    fprintf(outfile, "\nMinimum energy cost: %d\n", best_cost);
    fprintf(outfile, "Tinit: %.6f s\n", Tinit);
    fprintf(outfile, "Tcomp: %.6f s\n", Tcomp);
    fprintf(outfile, "Ttotal: %.6f s\n", Ttotal);
    fclose(outfile);

    // Console
    printf("Done.\nBest cost = %d\nBest route = ", best_cost);
    for (i = 0; i < n; i++) printf("%d ", best_path[i] + 1);
    printf("\nTinit = %.6f s, Tcomp = %.6f s, Ttotal = %.6f s\n", Tinit, Tcomp, Ttotal);

    return 0;
}