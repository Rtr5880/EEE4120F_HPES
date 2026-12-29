% Makes five test images in the sample_images folder, from 128x128 to 2048x2048.
% Any other PNG images placed in that folder are used as well.
function make_sample_images()
    if ~exist('sample_images', 'dir')
        mkdir('sample_images');
    end

    for n = [128, 256, 512, 1024, 2048]
        [x, y] = meshgrid(linspace(-1, 1, n));
        img = 0.25 + 0.15 * y;                                             % Smooth background, with no edges

        img((x + 0.45).^2 + (y + 0.45).^2 < 0.09) = 0.9;                   % Circle
        img(abs(x - 0.45) < 0.3 & abs(y + 0.45) < 0.3) = 0.75;             % Square
        img(y > 0.15 & y < 0.75 & abs(x + 0.45) < (y - 0.15) / 2) = 1;     % Triangle
        r = sqrt((x - 0.45).^2 + (y - 0.45).^2);
        rings = r < 0.32;
        img(rings) = 0.5 + 0.5 * sign(sin(r(rings) * 60));                 % Rings

        imwrite(uint8(255 * img), fullfile('sample_images', sprintf('image_%dx%d.png', n, n)));
    end
end
