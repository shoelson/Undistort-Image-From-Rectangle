# undistortImageFromRectangle

**Undistort perspective-distorted images using a known rectangular object in the scene.**

<img src="screenCap1.png" alt="Example Image" width="300"/>
<img src="screenCap2.png" alt="Example Image" width="300"/>

## Overview

`undistortImageFromRectangle()` is a MATLAB&reg; utility that simplifies the process of correcting perspective distortion in images. By leveraging the known geometry of a rectangular object within the image, this function transforms the distorted view into a fronto-parallel (undistorted) representation.

This tool is ideal for applications in:
- Document and whiteboard image correction
- Architectural photography
- Machine vision preprocessing
- Any scenario where a rectangular reference is available

## Features

- **Manual Corner Input**: Specify the four corners of the rectangle in clockwise order starting from the bottom-left (BL, TL, TR, BR).
- **Auto-Sorting Option**: Enable `autoSort = true` to let the function attempt automatic corner ordering. *(Note: Auto-sorting works in many cases but may fail if the image is skewed such that TL is farther from [0,0] than BL.)*
- **Robust Perspective Correction**: Uses projective geometry to compute the homography and rectify the image.
- **Simple Interface**: Designed for ease of use with minimal dependencies.

## Requirements

- MATLAB&reg; (R2021a or later recommended)
- Image Processing Toolbox&trade;

## Installation

Download the function from [MATLAB Central File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/) and add it to your MATLAB&reg; path.

```matlab
addpath('path_to_function_folder');
```

## Function Signature

```matlab
[undistortedImage, tform, newCorners] = undistortImageFromRectangle(originalImage, cornerPoints, autoSort, warpOptions);
```

### Returns:
- `undistortedImage`: The corrected image.
- `tform`: The transformation matrix used.
- `newCorners`: The coordinates of the corners in the undistorted image.

## Example: Auto-Unwarping a Skewed Image

```matlab
img = imread("coins.png");
img = padarray(img, [20, 20], 256, "both");

% Apply affine warp
A = [1 0.55 0; 0 1 0; 0 0 1]; % Note: |A(1,2)| > 0.75 may cause failure
tform = affinetform2d(A);
imgWarped = imwarp(img, tform, FillValues = 256);

% Detect corners
harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
corners = harrisFeatures.Location;

% Visualize warped image
subplot(2, 1, 1)
imshow(imgWarped)
title("Warped")
hold on
for ii = 1:4
    text(corners(ii, 1), corners(ii, 2), num2str(ii), ...
        HorizontalAlignment = "center", ...
        FontSize = 12, ...
        BackgroundColor = "k", ...
        Color = "y");
end

% Undistort
warpOpts.FillValues = 255;
[unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
    corners, ...
    autoSort = true, ...
    warpOptions = warpOpts);

% Visualize result
subplot(2, 1, 2)
imshow(unwarpedImage)
title("Auto-Unwarped")
hold on
for ii = 1:4
    text(newCorners(ii, 1), newCorners(ii, 2), num2str(ii), ...
        HorizontalAlignment = "center", ...
        FontSize = 12, ...
        BackgroundColor = "k", ...
        Color = "g");
end
```

## Limitations

- Auto-sorting may not work in all cases. Manual corner specification is recommended for best results.
- Requires a clearly visible rectangular object in the image.

## How to Get Started

1. Download the function from [MATLAB Central File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/).
2. Try it on an image with a visible rectangle.
3. Share feedback or improvements with the community!

# undistortImageFromRectangle

**Undistort perspective-distorted images using a known rectangular object in the scene.**

## Overview

`undistortImageFromRectangle()` is a MATLAB&reg; utility that simplifies the process of correcting perspective distortion in images. By leveraging the known geometry of a rectangular object within the image, this function transforms the distorted view into a fronto-parallel (undistorted) representation.

This tool is ideal for applications in:
- Document and whiteboard image correction
- Architectural photography
- Machine vision preprocessing
- Any scenario where a rectangular reference is available

## Features

- **Manual Corner Input**: Specify the four corners of the rectangle in clockwise order starting from the bottom-left (BL, TL, TR, BR).
- **Auto-Sorting Option**: Enable `autoSort = true` to let the function attempt automatic corner ordering. *(Note: Auto-sorting works in many cases but may fail if the image is skewed such that TL is farther from [0,0] than BL.)*
- **Robust Perspective Correction**: Uses projective geometry to compute the homography and rectify the image.
- **Simple Interface**: Designed for ease of use with minimal dependencies.

## Requirements

- MATLAB&reg; (R2021a or later recommended)
- Image Processing Toolbox&trade;

## Installation

Download the function from [MATLAB Central File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/) and add it to your MATLAB&reg; path.

```matlab
addpath('path_to_function_folder');
```

## Function Signature

```matlab
[undistortedImage, tform, newCorners] = undistortImageFromRectangle(originalImage, cornerPoints, autoSort, warpOptions);
```

### Returns:
- `undistortedImage`: The corrected image.
- `tform`: The transformation matrix used.
- `newCorners`: The coordinates of the corners in the undistorted image.

## Example: Auto-Unwarping a Skewed Image

```matlab
img = imread("coins.png");
img = padarray(img, [20, 20], 256, "both");

% Apply affine warp
A = [1 0.55 0; 0 1 0; 0 0 1]; % Note: |A(1,2)| > 0.75 may cause failure
tform = affinetform2d(A);
imgWarped = imwarp(img, tform, FillValues = 256);

% Detect corners
harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
corners = harrisFeatures.Location;

% Visualize warped image
subplot(2, 1, 1)
imshow(imgWarped)
title("Warped")
hold on
for ii = 1:4
    text(corners(ii, 1), corners(ii, 2), num2str(ii), ...
        HorizontalAlignment = "center", ...
        FontSize = 12, ...
        BackgroundColor = "k", ...
        Color = "y");
end

% Undistort
warpOpts.FillValues = 255;
[unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
    corners, ...
    autoSort = true, ...
    warpOptions = warpOpts);

% Visualize result
subplot(2, 1, 2)
imshow(unwarpedImage)
title("Auto-Unwarped")
hold on
for ii = 1:4
    text(newCorners(ii, 1), newCorners(ii, 2), num2str(ii), ...
        HorizontalAlignment = "center", ...
        FontSize = 12, ...
        BackgroundColor = "k", ...
        Color = "g");
end
```

## Limitations

- Auto-sorting may not work in all cases. Manual corner specification is recommended for best results.
- Requires a clearly visible rectangular object in the image.

## How to Get Started

1. Download the function from [MATLAB Central File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/).
2. Try it on an image with a visible rectangle.
3. Share feedback or improvements with the community!
# Undistort-Image-From-Rectangle
