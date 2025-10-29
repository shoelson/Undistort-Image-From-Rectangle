<<<<<<< HEAD
function [undistortedImg,tform,newCorners] = undistortImageFromRectangle(inputImg, inputPoints, NV)
% Unwarp image from four corners of a distorted rectangle
%
% Provide 4 corner points of a warped rectangle in [BL, UL, UR, BR] order,
% or request autoSort; this function will automatically unwarp the image
% containing it. (BL = BottomLeft; UL = UpperLeft; UR = UpperRight; BR =
% BottomRight.)
%
% [undistortedImg, tform, newCorners] = ...
%     undistortImageFromRectangle(inputImg, inputPoints, NV)
%
% INPUTS:
%
% inputImage: A distorted image, or the name of a distorted image.
%    (Required).
%
% inputPoints: The coordinates of 4 corners of a distorted rectangle
%    in the image, in a 4x2 array. (Required).
%
%    The points must be in [BL, UL, UR, BR] order, OR you must set
%    autoSort to true.
%
% autoSort: T/F Flag to request auto-sorting of the corners to [BL,
%    TL, TR, BR] order. (Note that this is not guaranteed to work. If, for
%    instance, the image is so skewed that the lower left corner point is
%    closer to the UL ([0, 0]) corner than is the undistorted upper left,
%    the autoSort will fail.) Default: false.
%
% warpOptions: (Optional) A struct containing valid Name-Value options for
%    imwarp. Default: [empty].
%
% OUTPUTS:
% undistortedImg: Distortion-corrected version of inputImg;
%
% tform: The tform object with which the image will be undistorted.
%
% newCorners: The locations of the rectangle corners after
%    transforming.
%
%%% EXAMPLES:
%
% %% EXAMPLE 1: MANUALLY SORT POINTS
% % Create warped image:
% img = imread("coins.png");
% img = padarray(img, [20, 20], 256, "both");
% A = [1 0.55 0; 0 1 0; 0 0 1]; %Fails with |A(1,2)| > 0.75
% tform = affinetform2d(A);
% imgWarped = imwarp(img,tform, FillValues = 256);
% % AUTO-DETECT CORNERS
% harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
% corners = harrisFeatures.Location;
% subplot(2, 1, 1)
% imshow(imgWarped)
% title("Warped Image; Corners Auto-Detected (Harris)")
% hold on
% for ii = 1:4
% 	text(corners(ii, 1), corners(ii, 2), num2str(ii), ...
% 		HorizontalAlignment = "center", ...
% 		FontSize = 10, ...
% 		BackgroundColor = "k", ...
% 		Color = "y");
% end
% % MANUALLY SORT to [BL, TL, TR, BR] order:
% corners = corners([2 1 3 4], :);
% warpOpts.FillValues = 255;
% [unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
% 	corners, ...
% 	warpOptions = warpOpts);
% subplot(2, 1, 2)
% imshow(unwarpedImage)
% title("Auto-Unwarped; Corners sorted CW from Lower Left")
% hold on
% for ii = 1:4
% 	text(newCorners(ii, 1), newCorners(ii, 2), num2str(ii), ...
% 		HorizontalAlignment = "center", ...
% 		FontSize = 10, ...
% 		BackgroundColor = "k", ...
% 		Color = "g");
% end
%
% %% EXAMPLE 2: AUTO-SORT  POINTS
% originalCoinImg = imread('CoinsTouching.jpg');
% subplot(2,1,1)
% imshow(originalCoinImg)
% title('Original')
% mask = imbinarize(im2gray(originalCoinImg));
% mask = imfill(mask,'holes');
% mask = bwareafilt(mask,1);
% corners = detectMinEigenFeatures(mask,'MinQuality',0.6);
% hold on
% plot(corners.Location(:,1),corners.Location(:,2),'ro','MarkerSize',12);
% [newCoinImg,tform,newCorners] = undistortImageFromRectangle(originalCoinImg, ...
%    corners.Location, ...
%    autoSort = true);
% subplot(2,1,2);
% imshow(newCoinImg);
% title('Undistorted')
% hold on
% plot(newCorners(:,1),newCorners(:,2),'go','MarkerSize',12);
%
% Brett Shoelson, PhD
% bshoelso@mathworks.com
% 5/22/2016
%
% Modifications:
%  * 10/09/2025: Added input argument for imwarp options.
%
% SEE ALSO: imwarp affineTransform2d

% Copyright 2016-2025 The MathWorks, Inc.

arguments
	inputImg {mustBeNonempty}
	inputPoints (4, 2) {mustBeNumeric}
	NV.autoSort {mustBeScalarOrEmpty} = false
	NV.warpOptions = struct %Empty struct
end

if ischar(inputImg) || isstring(inputImg)
	inputImg = imread(inputImg);
end

if NV.autoSort
	% Attempt to auto-sort corners into [BL, TL, TR, BR] order. No
	% guarantees, but:
	inputPoints = reorderCorners(inputPoints, inputImg(:,:,1));
end

basepoints = [inputPoints(1,:);
	inputPoints(1,1) inputPoints(2,2);
	inputPoints(4,1) inputPoints(2,2);
	inputPoints(4,1),inputPoints(1,2)];
tform = fitgeotrans(inputPoints,basepoints,'projective');
%tform.T
outputView = imref2d(size(inputImg));

undistortedImg = imwarp(inputImg, tform, ...
	'OutputView', outputView, NV.warpOptions);

if nargout > 2
	% Calculated values--should be pretty close to basepoints, if all went well!
	% isequal(newCorners,basepoints)
	[newX,newY] = tform.transformPointsForward(inputPoints(:,1),inputPoints(:,2));
	newCorners = [newX,newY];
end

	function sortedCorners = reorderCorners(corners, img)
		% SORTS CORNERS (BY DEFAULT) TO [LL, UL, UR, LR]

		% LL = 1;
		% UL = 2;
		% UR = 2;
		% LR = 3;
		[nrows, ncols, ~] = size(img);
		cornerInds = zeros(4,1);

		% INDEX 1: Lower Left, Closest to:
		cornerCoord  = [0 nrows];
		[~, cornerInds(1)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 2: Upper Left, Closest to:
		cornerCoord  = [0 0];
		[~, cornerInds(2)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 3: Upper Right, Closest to:
		cornerCoord  = [ncols 0];
		[~, cornerInds(3)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 4: Lower Left:
		lastVal = setdiff(1:4,cornerInds(1:3));
		if ~isscalar(lastVal)
			error("undistortImageFromRectangle/reorderCorners: Auto-sort failed, likely due to highly skewed image. Try again with a manually-sorted set of corners.")
		end
		cornerInds(4) = lastVal;
		% Reorder corners to Upper Left;Upper Right; Lower Right;
		% Lower Left:
		%sortedCorners = corners(cornerInds(order),:);
		sortedCorners = corners(cornerInds, :);
	end %sortedCorners = reorderCorners(corners, img)

=======
function [undistortedImg,tform,newCorners] = undistortImageFromRectangle(inputImg, inputPoints, NV)
% Unwarp image from four corners of a distorted rectangle
%
% Provide 4 corner points of a warped rectangle in [BL, UL, UR, BR] order,
% or request autoSort; this function will automatically unwarp the image
% containing it. (BL = BottomLeft; UL = UpperLeft; UR = UpperRight; BR =
% BottomRight.)
%
% [undistortedImg, tform, newCorners] = ...
%     undistortImageFromRectangle(inputImg, inputPoints, NV)
%
% INPUTS:
%
% inputImage: A distorted image, or the name of a distorted image.
%    (Required).
%
% inputPoints: The coordinates of 4 corners of a distorted rectangle
%    in the image, in a 4x2 array. (Required).
%
%    The points must be in [BL, UL, UR, BR] order, OR you must set
%    autoSort to true.
%
% autoSort: T/F Flag to request auto-sorting of the corners to [BL,
%    TL, TR, BR] order. (Note that this is not guaranteed to work. If, for
%    instance, the image is so skewed that the lower left corner point is
%    closer to the UL ([0, 0]) corner than is the undistorted upper left,
%    the autoSort will fail.) Default: false.
%
% warpOptions: (Optional) A struct containing valid Name-Value options for
%    imwarp. Default: [empty].
%
% OUTPUTS:
% undistortedImg: Distortion-corrected version of inputImg;
%
% tform: The tform object with which the image will be undistorted.
%
% newCorners: The locations of the rectangle corners after
%    transforming.
%
%%% EXAMPLES:
%
% %% EXAMPLE 1: MANUALLY SORT POINTS
% % Create warped image:
% img = imread("coins.png");
% img = padarray(img, [20, 20], 256, "both");
% A = [1 0.55 0; 0 1 0; 0 0 1]; %Fails with |A(1,2)| > 0.75
% tform = affinetform2d(A);
% imgWarped = imwarp(img,tform, FillValues = 256);
% % AUTO-DETECT CORNERS
% harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
% corners = harrisFeatures.Location;
% subplot(2, 1, 1)
% imshow(imgWarped)
% title("Warped")
% hold on
% for ii = 1:4
% 	text(corners(ii, 1), corners(ii, 2), num2str(ii), ...
% 		HorizontalAlignment = "center", ...
% 		FontSize = 12, ...
% 		BackgroundColor = "k", ...
% 		Color = "y");
% end
% % MANUALLY SORT to [BL, TL, TR, BR] order:
% corners = corners([2 1 3 4], :);
% warpOpts.FillValues = 255;
% [unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
% 	corners, ...
% 	warpOptions = warpOpts);
% subplot(2, 1, 2)
% imshow(unwarpedImage)
% title("Auto-Unwarped")
% hold on
% for ii = 1:4
% 	text(newCorners(ii, 1), newCorners(ii, 2), num2str(ii), ...
% 		HorizontalAlignment = "center", ...
% 		FontSize = 12, ...
% 		BackgroundColor = "k", ...
% 		Color = "g");
% end
%
% %% EXAMPLE 2: AUTO-SORT  POINTS
% originalCoinImg = imread('CoinsTouching.jpg');
% subplot(2,1,1)
% imshow(originalCoinImg)
% title('Original')
% mask = imbinarize(im2gray(originalCoinImg));
% mask = imfill(mask,'holes');
% mask = bwareafilt(mask,1);
% corners = detectMinEigenFeatures(mask,'MinQuality',0.6);
% hold on
% plot(corners.Location(:,1),corners.Location(:,2),'ro','MarkerSize',12);
% [newCoinImg,tform,newCorners] = undistortImageFromRectangle(originalCoinImg, ...
%    corners.Location, ...
%    autoSort = true);
% subplot(2,1,2);
% imshow(newCoinImg);
% title('Undistorted')
% hold on
% plot(newCorners(:,1),newCorners(:,2),'go','MarkerSize',12);
%
% Brett Shoelson, PhD
% bshoelso@mathworks.com
% 5/22/2016
%
% Modifications:
%  * 10/09/2025: Added input argument for imwarp options.
%
% SEE ALSO: imwarp affineTransform2d

% Copyright 2016-2025 The MathWorks, Inc.

arguments
	inputImg {mustBeNonempty}
	inputPoints (4, 2) {mustBeNumeric}
	NV.autoSort {mustBeScalarOrEmpty} = false
	NV.warpOptions = struct %Empty struct
end

if ischar(inputImg) || isstring(inputImg)
	inputImg = imread(inputImg);
end

if NV.autoSort
	% Attempt to auto-sort corners into [BL, TL, TR, BR] order. No
	% guarantees, but:
	inputPoints = reorderCorners(inputPoints, inputImg(:,:,1));
end

basepoints = [inputPoints(1,:);
	inputPoints(1,1) inputPoints(2,2);
	inputPoints(4,1) inputPoints(2,2);
	inputPoints(4,1),inputPoints(1,2)];
tform = fitgeotrans(inputPoints,basepoints,'projective');
%tform.T
outputView = imref2d(size(inputImg));

undistortedImg = imwarp(inputImg, tform, ...
	'OutputView', outputView, NV.warpOptions);

if nargout > 2
	% Calculated values--should be pretty close to basepoints, if all went well!
	% isequal(newCorners,basepoints)
	[newX,newY] = tform.transformPointsForward(inputPoints(:,1),inputPoints(:,2));
	newCorners = [newX,newY];
end

	function sortedCorners = reorderCorners(corners, img)
		% SORTS CORNERS (BY DEFAULT) TO [LL, UL, UR, LR]

		% LL = 1;
		% UL = 2;
		% UR = 2;
		% LR = 3;
		[nrows, ncols, ~] = size(img);
		cornerInds = zeros(4,1);

		% INDEX 1: Lower Left, Closest to:
		cornerCoord  = [0 nrows];
		[~, cornerInds(1)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 2: Upper Left, Closest to:
		cornerCoord  = [0 0];
		[~, cornerInds(2)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 3: Upper Right, Closest to:
		cornerCoord  = [ncols 0];
		[~, cornerInds(3)] = ...
			min(sqrt((corners(:,1)-cornerCoord(1)).^2 + (corners(:,2)-cornerCoord(2)).^2));

		% INDEX 4: Lower Left:
		lastVal = setdiff(1:4,cornerInds(1:3));
		if ~isscalar(lastVal)
			error("undistortImageFromRectangle/reorderCorners: Auto-sort failed, likely due to highly skewed image. Try again with a manually-sorted set of corners.")
		end
		cornerInds(4) = lastVal;
		% Reorder corners to Upper Left;Upper Right; Lower Right;
		% Lower Left:
		%sortedCorners = corners(cornerInds(order),:);
		sortedCorners = corners(cornerInds, :);
	end %sortedCorners = reorderCorners(corners, img)

>>>>>>> e435c9d90f0df794d80adea1a0168fb5b4f09306
end %undistortImageFromRectangle