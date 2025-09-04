clc
clear all
%% --- Cargar imagen ---
img = imread('4.png'); % Cambia por tu imagen
img_gray = rgb2gray(img); % Convertir a escala de grises

figure;
imshow(img_gray);
title('Imagen Original en Escala de Grises');

%% --- Filtro Promedio (Media) ---
filtro_promedio = fspecial('average', [5 5]); % Máscara 5x5
img_promedio = imfilter(img_gray, filtro_promedio);

figure;
imshow(img_promedio);
title('Filtro Promedio (Suavizado)');

%% --- Filtro Gaussiano ---
filtro_gauss = fspecial('gaussian', [5 5], 1); % sigma=1
img_gauss = imfilter(img_gray, filtro_gauss);

figure;
imshow(img_gauss);
title('Filtro Gaussiano (Suavizado)');

%% --- Filtro Mediana ---
img_mediana = medfilt2(img_gray, [5 5]);

figure;
imshow(img_mediana);
title('Filtro de Mediana (Reduce Ruido Sal y Pimienta)');

%% --- Filtro de Sobel (Detección de Bordes) ---
filtro_sobel = fspecial('sobel');
img_sobel_x = imfilter(double(img_gray), filtro_sobel);
img_sobel_y = imfilter(double(img_gray), filtro_sobel');

% Magnitud del gradiente
img_sobel = sqrt(img_sobel_x.^2 + img_sobel_y.^2);

figure;
imshow(uint8(img_sobel));
title('Filtro Sobel (Bordes)');

%% --- Filtro Laplaciano (Realce de Bordes) ---
filtro_lap = fspecial('laplacian', 0.2);
img_lap = imfilter(double(img_gray), filtro_lap);

figure;
imshow(uint8(img_lap + double(img_gray)));
title('Filtro Laplaciano (Realce de Bordes)');

%% --- Filtro High-Boost (Realce de Detalles) ---
A = 1.5; % Factor de realce
img_suavizada = imfilter(double(img_gray), filtro_gauss);
img_highboost = double(img_gray) - img_suavizada;
img_highboost = double(img_gray) + A * img_highboost;

figure;
imshow(uint8(img_highboost));
title('Filtro High-Boost (Realce)');