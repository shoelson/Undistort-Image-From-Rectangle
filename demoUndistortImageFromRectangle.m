<<<<<<< HEAD
purge
img = imread("coins.png");
img = padarray(img, [20, 20], 256, "both");
A = [1 0.55 0; 0 1 0; 0 0 1]; %Fails with |A(1,2)| > 0.75
tform = affinetform2d(A);
imgWarped = imwarp(img,tform, FillValues = 256);
% AUTO-DETECT CORNERS
harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
corners = harrisFeatures.Location;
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
warpOpts.FillValues = 255;
[unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
	corners, ...
	autoSort = true, ...
	warpOptions = warpOpts);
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
=======
purge
img = imread("coins.png");
img = padarray(img, [20, 20], 256, "both");
A = [1 0.55 0; 0 1 0; 0 0 1]; %Fails with |A(1,2)| > 0.75
tform = affinetform2d(A);
imgWarped = imwarp(img,tform, FillValues = 256);
% AUTO-DETECT CORNERS
harrisFeatures = detectHarrisFeatures(imgWarped, MinQuality = 0.1);
corners = harrisFeatures.Location;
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
warpOpts.FillValues = 255;
[unwarpedImage, tform, newCorners] = undistortImageFromRectangle(imgWarped, ...
	corners, ...
	autoSort = true, ...
	warpOptions = warpOpts);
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
>>>>>>> e435c9d90f0df794d80adea1a0168fb5b4f09306
