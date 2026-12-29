 % =========================================================================
% Practical 2: Mandelbrot-Set Serial vs Parallel Analysis
% =========================================================================
%
% GROUP NUMBER:21
%
% MEMBERS:
%   - Morena Mofokeng
%   - Mokhele Malepe

%% ========================================================================
%  PART 4: Testing and Analysis
%  ========================================================================
% Compare the performance of serial Mandelbrot set computation
% with parallel Mandelbrot set computation.

function run_analysis()
    % Array containing all the image sizes to be tested
    image_sizes = [
        [800,600];   %SVGA
        [1280,720];  %HD
        [1920,1080]; %Full HD
        [2048,1080]; %2K Cinema
        [2560,1440]; %2K QHD
        [3840,2160]; %4K UHD
        [5120,2880]; %5K
        [7680,4320]  %8K UHD
    ];

    max_iter = 1000;

    %RUN_ANALYSIS Benchmark serial vs parallel Mandelbrot computation.
    %   This function runs the Mandelbrot set calculation for multiple
    %   resolutions and worker counts, measures execution times, computes
    %   speedup, verifies correctness, and saves images. Results are displayed
    %   in tables and plots.

    % Resolution names for titles and filenames
    res_names = {'SVGA', 'HD', 'Full HD', '2K', 'QHD', '4K UHD', '5K', '8K UHD'};

    % Worker counts to test (from 2 to max physical cores)
    % Adjust based on your system (FOR MATLAB ONLINE we have 8 cores to check use feature('numcores') in cmd_win) 

    worker_counts = [2, 4];
    num_workers = length(worker_counts);
    
    % Number of repeated measurements for averaging
    num_repeats = 3;

    % Preallocate arrays for results
    num_res = size(image_sizes, 1);
    time_serial = zeros(num_res, 1);
    time_parallel = zeros(num_res, num_workers);
    speedup = zeros(num_res, num_workers);


    % --------------------------
    % 2. Main benchmarking loop 
    % --------------------------
    
    % Step 1: Measure serial times for all resolutions (no parallel pool)
    fprintf('\n--- Measuring serial baseline for all resolutions ---\n');
    mandelbrot_serial(160, 90, max_iter);    % warm-up run (not timed)
    serial_results = cell(num_res, 1);   % store all serial matrices
    
    for r = 1:num_res
        width = image_sizes(r, 1);
        height = image_sizes(r, 2);
        res_name = res_names{r};
    
        serial_times = zeros(num_repeats, 1);
        for rep = 1:num_repeats
            tic;
            serial_result = mandelbrot_serial(width, height, max_iter);
            serial_times(rep) = toc;
        end
        time_serial(r) = mean(serial_times);
        serial_results{r} = serial_result;   % store for later verification
        fprintf('  %s: avg time = %.4f s\n', res_name, time_serial(r));
    
        % Save serial image
        serial_img_file = sprintf('mandelbrot_%s_serial.png', lower(strrep(res_name, ' ', '_')));
        mandelbrot_plot(serial_result, res_name, serial_img_file, 'parula');
    end
    
    
    % Step 2: Measure parallel times for each worker count
    for w = 1:num_workers
        n_workers = worker_counts(w);
        fprintf('\n--- Testing with %d workers ---\n', n_workers);
    
        % Start the pool once for this worker count
        pool = gcp('nocreate');
        if ~isempty(pool)
            delete(pool);
        end
        parpool('local', n_workers);

        % Warm-up run (not timed). The first parfor on a new pool also sends the code to
        % every worker, which would otherwise count against the smallest image.
        mandelbrot_parallel(160, 90, max_iter);
    
        for r = 1:num_res
            width = image_sizes(r, 1);
            height = image_sizes(r, 2);
            res_name = res_names{r};
    
            fprintf('  Processing %s (%d x %d)...\n', res_name, width, height);
    
            parallel_times = zeros(num_repeats, 1);
            for rep = 1:num_repeats
                tic;
                parallel_result = mandelbrot_parallel(width, height, max_iter);
                parallel_times(rep) = toc;
            end
            time_parallel(r, w) = mean(parallel_times);
            speedup(r, w) = time_serial(r) / time_parallel(r, w);
            fprintf('    avg time = %.4f s, speedup = %.2f\n', time_parallel(r, w), speedup(r, w));
    
            % Save parallel image
            par_img_file = sprintf('mandelbrot_%s_%dworkers.png', lower(strrep(res_name, ' ', '_')), n_workers);
            mandelbrot_plot(parallel_result, sprintf('%s (%d workers)', res_name, n_workers), par_img_file, 'hot');
    
            % Verify correctness against the stored serial result
            if ~isequal(serial_results{r}, parallel_result)
                warning('Mismatch between serial and parallel (%d workers) for %s!', n_workers, res_name);
            else
                fprintf('    Correctness check passed.\n');
            end
        end
    
        % Close the pool after finishing all resolutions with this worker count
        delete(gcp('nocreate'));
    end


    % -------------------------
    % 3. Display summary table
    % -------------------------
    fprintf('\n\n================= SUMMARY =================\n');
    
    % Define column widths (adjust these if you need more/less space)
    col_width_res = 12;      % for resolution names
    col_width_serial = 12;   % for serial time
    col_width_par = 12;      % for parallel time
    col_width_speed = 10;    % for speedup
    
    % Print header
    fprintf('%-*s %-*s', col_width_res, 'Resolution', col_width_serial, 'Serial (s)');
    for w = 1:num_workers
        time_label = sprintf('%dW Time(s)', worker_counts(w));
        speed_label = 'Speedup';
        fprintf(' %-*s %-*s', col_width_par, time_label, col_width_speed, speed_label);
    end
    fprintf('\n');
    
    % Calculate total width for separator line
    total_width = col_width_res + 1 + col_width_serial ...          % first two columns + space
                  + num_workers * (1 + col_width_par + 1 + col_width_speed); % for each worker: space + time + space + speed
    fprintf('%s\n', repmat('-', 1, total_width));
    
    % Print each data row
    for r = 1:num_res
        fprintf('%-*s %-*.4f', col_width_res, res_names{r}, col_width_serial, time_serial(r));
        for w = 1:num_workers
            fprintf(' %-*.4f %-*.2f', col_width_par, time_parallel(r, w), ...
                    col_width_speed, speedup(r, w));
        end
        fprintf('\n');
    end


% ------------------
% 4. Generate plots
% ------------------

% Plot 1: Speedup vs number of workers (for each resolution)
figure;
hold on;
colors = turbo(num_res);     % one colour for each resolution (lines() repeats after 7)
for r = 1:num_res
    plot(worker_counts, speedup(r, :), 'o-', 'Color', colors(r,:), ...
         'DisplayName', res_names{r});
end
xlabel('Number of workers');
ylabel('Speedup');
title('Speedup vs. Workers for Different Resolutions');
xticks(worker_counts);
legend('Location', 'eastoutside');
grid on;
saveas(gcf, 'speedup_vs_workers.png');

% Plot 2: Execution time vs resolution (log-log maybe to analyze complexity and scaling)
figure;
loglog(image_sizes(:,1).*image_sizes(:,2)/1e6, time_serial, 'b*-', ...
       'DisplayName', 'Serial');
hold on;
for w = 1:num_workers
    loglog(image_sizes(:,1).*image_sizes(:,2)/1e6, time_parallel(:,w), ...
           'o-', 'DisplayName', sprintf('%d workers', worker_counts(w)));
end
xlabel('Resolution (Megapixels)');
ylabel('Execution time (s)');
title('Execution Time vs. Image Size');
legend('Location', 'best');
grid on;
saveas(gcf, 'time_vs_resolution.png');

% Plot 3: Efficiency vs workers for selected resolutions
figure;
efficiency = speedup ./ worker_counts;   % element-wise division
for r = 1:num_res
    plot(worker_counts, efficiency(r, :)*100, 'o-', 'Color', colors(r,:), ...
         'DisplayName', res_names{r});
    hold on;
end
xlabel('Number of workers');
ylabel('Efficiency (%)');
title('Parallel Efficiency vs. Workers');
xticks(worker_counts);
legend('Location', 'eastoutside');
grid on;
saveas(gcf, 'efficiency_vs_workers.png');

fprintf('\nAnalysis complete. Results saved and plots generated.\n');

end

%% ========================================================================
%  PART 1: Mandelbrot Set Image Plotting and Saving
%  ========================================================================
%
function mandelbrot_plot(iter_matrix, resolution_name, filename, cmap)
%
% MANDELBROT_PLOT Plot and save a Mandelbrot set image.
% mandelbrot_plot(iter_matrix, resolution_name, filename, cmap)
% displays the iteration matrix using a colormap, adds a colorbar and
% title, and saves the figure as a high-quality image.

% Inputs: 
%       iter_matrix    - 2D array of iteration counts (size: height x width)
%       resolution_name- string, e.g., 'Full HD' (used in title)
%       filename       - string, output image file name (e.g., 'output.png')
%       cmap           - (optional) colormap name or colormap matrix.
%                        Default: 'parula'

if nargin < 4
    cmap = 'parula';
end

fig = figure("Visible",'off'); % Create an invisible figure so it doesn't always pop up during runs
imagesc(iter_matrix);
axis image;                    % Maintain aspect ratio
colormap(cmap);
title(['Mandelbrot Set - ', resolution_name]);
colorbar; % Add a colorbar to indicate iteration counts
print(fig, filename, '-dpng', '-r300'); % Save as high-quality PNG
close(fig); % Close the figure to free up resources
    
end

%% ========================================================================
%  PART 2: Serial Mandelbrot Set Computation
%  ========================================================================
%
function iter_matrix = mandelbrot_serial(width, height, max_iter, xlim, ylim)

%  
%MANDELBROT_SERIAL Compute Mandelbrot set using serial nested loops.
%   iter_matrix = mandelbrot_serial(width, height, max_iter, xlim, ylim)
%   returns a 2D matrix of iteration counts for the Mandelbrot set.
%
%   Inputs:
%       width, height - image dimensions in pixels
%       max_iter      - maximum number of iterations (default: 1000)
%       xlim, ylim    - 2-element vectors specifying real and imaginary
%                       axis limits (default: xlim = [-2.0, 0.5], 
%                       ylim = [-1.2, 1.2])
%
%   Output:
%       iter_matrix - height x width matrix of iteration counts.
%                     Points inside the set have value = max_iter.

% Default Values for optional inputs
if nargin < 3 || isempty(max_iter)
    max_iter = 1000; % Set default maximum iterations
end
if nargin < 4 || isempty(xlim)
    xlim = [-2.0, 0.5];
end
if nargin < 5 || isempty(ylim)
    ylim = [-1.2, 1.2];
end

% Spaced vectors for real (x) and imaginary (y) axes
x = linspace(xlim(1), xlim(2), width);
y = linspace(ylim(1), ylim(2), height);

% Preallocate the output matrix (rows = y and columns = x)
iter_matrix = zeros(height, width);

% Nested loops over every pixel
for i = 1 : height      % row index (y direction)
    for j = 1 : width   % column index (x direction)

        % Initialize complex number for the current pixel
        c = x(j) + 1i * y(i);

        z = 0;          % Start with z = 0
        iter = 0;       % Initialize iteration count

        % Iterate until the maximum iterations or escape condition is met
        while ((real(z)^2) + (imag(z)^2) <= 4 && iter < max_iter)
            z = z^2 + c; % Update z
            iter = iter + 1; % Increment iteration count
        end
        
        iter_matrix(i, j) = iter; % Store the iteration count
    end
end
    
end

%% ========================================================================
%  PART 3: Parallel Mandelbrot Set Computation
%  ========================================================================
%
function iter_matrix = mandelbrot_parallel(width, height, max_iter, xlim, ylim)
%
%MANDELBROT_PARALLEL Compute Mandelbrot set using parallel parfor loop.
%   iter_matrix = mandelbrot_parallel(width, height, max_iter, xlim, ylim)
%   returns a 2D matrix of iteration counts. The outer loop (over rows) is
%   parallelized using parfor.
%
%   Inputs:
%       width, height - image dimensions in pixels
%       max_iter      - maximum number of iterations (default: 1000)
%       xlim, ylim    - 2-element vectors specifying real and imaginary
%                       axis limits (default: xlim = [-2.0, 0.5], 
%                       ylim = [-1.2, 1.2])
%
%   Output:
%       iter_matrix - height x width matrix of iteration counts.
%                     Points inside the set have value = max_iter.
%
%   Note: This function does not start a parallel pool; it uses the
%   existing pool (if any) or starts one with default settings. For
%   benchmarking, start the pool explicitly before calling this function.

% Set default values for optional inputs
if nargin < 3 || isempty(max_iter)
    max_iter = 1000;
end
if nargin < 4 || isempty(xlim)
    xlim = [-2.0, 0.5];
end
if nargin < 5 || isempty(ylim)
    ylim = [-1.2, 1.2];
end

% Create coordinate vectors (broadcast to all workers)
x = linspace(xlim(1), xlim(2), width);
y = linspace(ylim(1), ylim(2), height);

% Preallocate output matrix (sliced variable)
iter_matrix = zeros(height, width);

% Parallel loop over rows
parfor i = 1:height
    % Temporary row vector to store results for this row
    row_result = zeros(1, width);
    
    
    for j = 1:width
        c = x(j) + 1i * y(i);
        z = 0;
        iter = 0;
        while iter < max_iter && (real(z)^2 + imag(z)^2) <= 4
            z = z^2 + c;
            iter = iter + 1;
        end
        row_result(j) = iter;
    end
    
    % Assign the completed row to the output matrix
    iter_matrix(i, :) = row_result;
end
end

