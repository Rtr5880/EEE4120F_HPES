% =========================================================================
% Practical 1: 2D Convolution Analysis
% =========================================================================
%
% GROUP NUMBER: 21
%
% MEMBERS:
%   - Member 1 Morena Mofokeng
%   - Member 2 Mokhele Malepe


%% ========================================================================
%  PART 3: Testing and Analysis (Main Function)
%  ========================================================================
%
% Compare the performance of manual 2D convolution (my_conv2) with MATLAB's
% built-in conv2 function (inbuilt_conv2).

function run_analysis()
    % TODO1:
    % Load all the sample images from the 'sample_images' folder

    % TODO2:
    % Define edge detection kernels (Sobel kernel)

    % TODO3:
    % For each image, perform the following:
    %   a. Measure execution time of my_conv2
    %   b. Measure execution time of inbuilt_conv2
    %   c. Compute speedup ratio
    %   d. Verify output correctness (compare results)
    %   e. Store results (image name, time_manual, time_builtin, speedup)
    %   f. Plot and compare results
    %   g. Visualise the edge detection results(Optional)

    % Get the images from the sample
    image_files = dir('sample_images/*.png');
    if isempty(image_files)
        error('No JPG images found in sample_images folder. Check extension or path.');
    end

    % Define Sobel kernels (Gx and Gy) for edge detection
    sobel_x = [-1  0  1;
               -2  0  2;
               -1  0  1];   % vertical edge detector

    sobel_y = [-1 -2 -1;
                0  0  0;
                1  2  1];   % horizontal edge detector

    % Pre-allocate results (store times for both kernels separately)
    num_images = length(image_files);
    % Results columns: image name, time_manual_x, time_builtin_x, speedup_x,
    %                           time_manual_y, time_builtin_y, speedup_y
    results = cell(num_images, 7);

    % Loop over each image
    for idx = 1:num_images
        img_name = image_files(idx).name;
        fprintf('\nProcessing %s (%d/%d)...\n', img_name, idx, num_images);

        % Load and preprocess
        img_path = fullfile('sample_images', img_name);
        img = imread(img_path);
        if size(img, 3) == 3
            img = rgb2gray(img);
        end
        img = double(img);

        % ======= New Improvement code starts here =====
        % ======= What is the improvement and why I added it ?? ====

        % This section improves the timing accuracy by:
        % 1. Performing multiple runs (num_runs) and averaging execution time.
        %    This reduces variability caused by system noise and background processes.
        % 2. Including warm-up runs before timing to avoid initial overhead
        %    such as function loading or cache initialization.
        % These steps provide a more reliable and fair comparison between
        % the manual convolution and the built-in implementation.

        % Number of runs for averaging
        num_runs = 5;

        % Process with Gx kernel

        % Warm-up runs (not timed)
        w = my_conv2(img, sobel_x, 'same');
        w = inbuilt_conv2(img, sobel_x, 'same');

        % Manual convolution timing (averaged)
        time_manual_x = 0;
        for run = 1:num_runs
            tic;
            manual_x = my_conv2(img, sobel_x, 'same'); % change the "same" to valid/full for different kernel convolution results
            time_manual_x = time_manual_x + toc;
        end
        time_manual_x = time_manual_x / num_runs;

        % Built-in convolution timing (averaged)
        time_builtin_x = 0;
        for run = 1: num_runs
            tic;
            builtin_x = inbuilt_conv2(img, sobel_x, 'same');
            time_builtin_x = time_builtin_x + toc;
        end

        time_builtin_x = time_builtin_x / num_runs;
        speedup_x = time_manual_x / time_builtin_x;

        % Verify correctness for Gx
        max_diff_x = max(abs(manual_x(:) - builtin_x(:)));
        fprintf('  Gx max diff: %e\n', max_diff_x);

        % Process with Gy kernel 

        % Warm-up runs (not timed)
        w = my_conv2(img, sobel_y, 'same');
        w = inbuilt_conv2(img, sobel_y, 'same');

        % Manual convolution timing
        time_manual_y = 0;
        for run = 1:num_runs
            tic;
            manual_y = my_conv2(img, sobel_y, 'same');
            time_manual_y = time_manual_y + toc;
        end
        time_manual_y = time_manual_y / num_runs;


        % Built-in convolution timing
        time_builtin_y = 0;
        for run = 1: num_runs
            tic;
            builtin_y = inbuilt_conv2(img, sobel_y, 'same');
            time_builtin_y = time_builtin_y + toc;
        end

        time_builtin_y = time_builtin_y / num_runs;
        speedup_y = time_manual_y / time_builtin_y;

        % Verify correctness for Gy
        max_diff_y = max(abs(manual_y(:) - builtin_y(:)));
        fprintf('  Gy max diff: %e\n', max_diff_y);

         % ======= New Improvement code ends here =====

        % Store results for this image
        results{idx, 1} = img_name;
        results{idx, 2} = time_manual_x;
        results{idx, 3} = time_builtin_x;
        results{idx, 4} = speedup_x;
        results{idx, 5} = time_manual_y;
        results{idx, 6} = time_builtin_y;
        results{idx, 7} = speedup_y;

        % Optional: visualize edge magnitude for the first image
        if idx == 1
            % Compute edge magnitude from both kernels
            edge_manual = sqrt(manual_x.^2 + manual_y.^2);
            edge_builtin = sqrt(builtin_x.^2 + builtin_y.^2);

            figure;
            subplot(2,4,1); imshow(uint8(img)); title('Original');
            subplot(2,4,2); imshow(manual_x, []); title('Manual Gx');
            subplot(2,4,3); imshow(builtin_x, []); title('Built-in Gx');
            subplot(2,4,4); imshow(manual_y, []); title('Manual Gy');
            subplot(2,4,5); imshow(builtin_y, []); title('Built-in Gy');
            subplot(2,4,6); imshow(edge_manual, []); title('Edge Magnitude (Manual)');
            subplot(2,4,7); imshow(edge_builtin, []); title('Edge Mag (Built-in)');
            sgtitle(img_name);
        end
    end

    % Display summary tables for Gx and Gy
    fprintf('\n\n');
    fprintf('==================== Gx Kernel ====================\n');
    fprintf('%-20s %-15s %-15s %-10s\n', 'Image', 'Manual Time (s)', 'Built-in Time (s)', 'Speedup');
    fprintf('%-20s %-15s %-15s %-10s\n', '-----', '----------------', '-----------------', '-------');
    for i = 1:num_images
        fprintf('%-20s %-15.4f %-15.4f %-10.2f\n', results{i,1}, results{i,2}, results{i,3}, results{i,4});
    end

    fprintf('\n==================== Gy Kernel ====================\n');
    fprintf('%-20s %-15s %-15s %-10s\n', 'Image', 'Manual Time (s)', 'Built-in Time (s)', 'Speedup');
    fprintf('%-20s %-15s %-15s %-10s\n', '-----', '----------------', '-----------------', '-------');
    for i = 1:num_images
        fprintf('%-20s %-15.4f %-15.4f %-10.2f\n', results{i,1}, results{i,5}, results{i,6}, results{i,7});
    end

    % Plotting for Gx
    image_names = results(:,1);
    manual_times_x = cell2mat(results(:,2));
    builtin_times_x = cell2mat(results(:,3));
    speedups_x = cell2mat(results(:,4));

    figure;
    bar([manual_times_x, builtin_times_x]);
    set(gca, 'XTickLabel', image_names);
    xtickangle(45);
    legend('Manual Gx', 'Built-in Gx');
    ylabel('Time (seconds)');
    title('Execution Time Comparison (Gx Kernel)');

    figure;
    bar(speedups_x);
    set(gca, 'XTickLabel', image_names);
    xtickangle(45);
    ylabel('Speedup (Manual / Built-in)');
    title('Speedup Factor for Gx Kernel');

    % Plotting for Gy
    manual_times_y = cell2mat(results(:,5));
    builtin_times_y = cell2mat(results(:,6));
    speedups_y = cell2mat(results(:,7));

    figure;
    bar([manual_times_y, builtin_times_y]);
    set(gca, 'XTickLabel', image_names);
    xtickangle(45);
    legend('Manual Gy', 'Built-in Gy');
    ylabel('Time (seconds)');
    title('Execution Time Comparison (Gy Kernel)');

    figure;
    bar(speedups_y);
    set(gca, 'XTickLabel', image_names);
    xtickangle(45);
    ylabel('Speedup (Manual / Built-in)');
    title('Speedup Factor for Gy Kernel');

    % Save results
    save('conv_benchmark_results.mat', 'results', 'image_names', ...
         'manual_times_x', 'builtin_times_x', 'speedups_x', ...
         'manual_times_y', 'builtin_times_y', 'speedups_y');
    fprintf('\nResults saved to conv_benchmark_results.mat\n');
end


%% ========================================================================
%  PART 1: Manual 2D Convolution Implementation (Local Function)
%  ========================================================================
%
% REQUIREMENT: You may NOT use built-in convolution functions (conv2, imfilter, etc.)

% TODO: Implement manual 2D convolution using Sobel Operator(Gx and Gy)
% output - Convolved image result (grayscale)
function output = my_conv2(image, kernel, mode) %Add necessary input arguments
% my_conv2 manual 2D convolution using nested loops

% Set default mode
if nargin < 3
    mode = 'same'; % Default mode for convolution
end

% Get image and kernel sizes
[image_x, image_y] = size(image);
[kernel_x, kernel_y] = size(kernel);

% Flip the kernel for convolution
kernel_flipped = rot90(kernel, 2); % 180 degrees

% Determine the padding

switch mode
    % add zero padding everywhere for a bigger output/feature map
    case  'full'
        pad_x = kernel_x - 1;
        pad_y = kernel_y - 1;
        out_x = image_x + kernel_x -1;
        out_y = image_y + kernel_y - 1;

        % Create padded image with symmetric padding
        padded_image = zeros(image_x + 2*pad_x, image_y + 2*pad_y);
        padded_image(pad_x+1:pad_x+image_x, pad_y+1:pad_y+image_y) = image;

    % add padding for edge detection for same size output as input
    case 'same'
        % Asymmetric padding to match MATLAB's conv2('same')
        pad_top    = floor((kernel_x - 1) / 2);
        pad_bottom = ceil((kernel_x - 1) / 2);
        pad_left   = floor((kernel_y - 1) / 2);
        pad_right  = ceil((kernel_y - 1) / 2);

        out_x = image_x;
        out_y = image_y;

        % Create padded image with asymmetric padding
        padded_image = zeros(image_x + pad_top + pad_bottom, image_y + pad_left + pad_right);
        padded_image(pad_top+1:pad_top+image_x, pad_left+1:pad_left+image_y) = image;

    % add no padding for no edge detection for smaller size output than input
    case 'valid'
        out_x = image_x - kernel_x + 1;
        out_y = image_y - kernel_y + 1;

        if out_x <= 0 || out_y <= 0
            error('Kernel too large for image in ''valid'' mode.');
        end

        % No padding needed
        padded_image = image;

    otherwise
        error('Invalid mode. Use ''full'', ''same'', or ''valid''.');
end

output = zeros(out_x, out_y); % Pre-allocate the output array


% Perform convolution via nested loops
    for i = 1:out_x
        for j = 1:out_y
            region = padded_image(i:i+kernel_x-1, j:j+kernel_y-1);
            output(i,j) = sum(sum(region .* kernel_flipped));
        end
    end
end


%% ========================================================================
%  PART 2: Built-in 2D Convolution Implementation (Local Function)
%  ========================================================================
%   
% REQUIREMENT: You MUST use the built-in conv2 function

% TODO: Use conv2 to perform 2D convolution
% output - Convolved image result (grayscale)
function output = inbuilt_conv2(image, kernel, mode) %Add necessary input arguments

% Set default mode to 'same'
if nargin < 3
    mode = 'same';
end

% Use MATLAB's optimized conv2 function (timing is done in run_analysis)
output = conv2(image, kernel, mode);

end