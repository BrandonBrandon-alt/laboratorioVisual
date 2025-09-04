% --- Cargar la imagen ---
img = imread('4.png');

%% --- Cambiar el tamaño de la imagen ---
resized_img = imresize(img, [400 400]); % 400x400 píxeles

figure;
imshow(resized_img);
title('Imagen Redimensionada');

%% --- Obtener dimensiones de la imagen ---
[h, w, ~] = size(img);

% Establecer el centro
center = [w/2, h/2];

% --- Rotar la imagen ---
rotated_img = imrotate(img, 45, 'bilinear', 'crop'); % Rotar 45°

figure;
imshow(rotated_img);
title('Imagen Rotada 45°');

%% --- Operaciones aritméticas ---
img1 = imread('4.png');
img2 = imread('4.png');

% Asegurar que tengan el mismo tamaño
img2 = imresize(img2, [size(img1,1) size(img1,2)]);

sum_img = imadd(img1, img2);
diff_img = imsubtract(img1, img2);
mult_img = immultiply(img1, img2);
div_img = imdivide(im2double(img1), im2double(img2)); % División requiere double

figure;
subplot(2,2,1), imshow(sum_img), title('Suma');
subplot(2,2,2), imshow(diff_img), title('Resta');
subplot(2,2,3), imshow(mult_img), title('Multiplicación');
subplot(2,2,4), imshow(div_img, []), title('División');

%% --- Operaciones lógicas ---
img1_gray = rgb2gray(img1);
img2_gray = rgb2gray(img2);

% Binarizar
img1_bin = imbinarize(img1_gray, 0.5);
img2_bin = imbinarize(img2_gray, 0.5);

and_img = img1_bin & img2_bin;
or_img = img1_bin | img2_bin;
not_img1 = ~img1_bin;
not_img2 = ~img2_bin;

figure;
subplot(2,2,1), imshow(and_img), title('AND');
subplot(2,2,2), imshow(or_img), title('OR');
subplot(2,2,3), imshow(not_img1), title('NOT Imagen 1');
subplot(2,2,4), imshow(not_img2), title('NOT Imagen 2');

%% --- Interpolación ---
resized_bilinear = imresize(img, [400 400], 'bilinear');
resized_nearest = imresize(img, [400 400], 'nearest');

figure;
subplot(2,1,1), imshow(resized_bilinear), title('Interpolación Bilineal');
subplot(2,1,2), imshow(resized_nearest), title('Interpolación Vecino Más Cercano');

%% --- ANÁLISIS DE MÉTRICAS Y EXPORTACIÓN A EXCEL ---
fprintf('\n=== ANÁLISIS DE MÉTRICAS MORFOLÓGICAS ===\n');

% Cargar imagen para análisis morfológico
img_metrics = imread('4.png');
if size(img_metrics, 3) == 3
    img_gray = rgb2gray(img_metrics);
else
    img_gray = img_metrics;
end

% Binarizar la imagen
img_binary = imbinarize(img_gray, 0.5); % Umbral automático con Otsu

% Operaciones morfológicas para limpiar la imagen
se = strel('disk', 5); % Elemento estructural circular
img_opened = imopen(img_binary, se);    % Apertura
img_closed = imclose(img_opened, se);   % Cierre

% Extraer todas las métricas usando regionprops
stats = regionprops(img_closed, img_gray, 'all');

% Mostrar número de objetos detectados
num_objects = length(stats);
fprintf('Objetos detectados: %d\n', num_objects);

%% --- CREAR TABLA DE MÉTRICAS DETALLADAS ---
if num_objects > 0
    % Extraer métricas en vectores
    object_ids = (1:num_objects)';
    areas = [stats.Area]';
    perimeters = [stats.Perimeter]';
    centroids = cat(1, stats.Centroid);
    bboxes = cat(1, stats.BoundingBox);
    circularities = [stats.Circularity]';
    solidities = [stats.Solidity]';
    extents = [stats.Extent]';
    eccentricities = [stats.Eccentricity]';
    major_axes = [stats.MajorAxisLength]';
    minor_axes = [stats.MinorAxisLength]';
    orientations = [stats.Orientation]';
    mean_intensities = [stats.MeanIntensity]';
    
    % Crear tabla principal
    metrics_table = table(object_ids, areas, perimeters, ...
        centroids(:,1), centroids(:,2), ...
        bboxes(:,3), bboxes(:,4), ... % Ancho y alto del bbox
        circularities, solidities, extents, eccentricities, ...
        major_axes, minor_axes, orientations, mean_intensities, ...
        'VariableNames', {'Objeto_ID', 'Area_px2', 'Perimetro_px', ...
        'Centroide_X', 'Centroide_Y', 'Ancho_BBox', 'Alto_BBox', ...
        'Circularidad', 'Solidez', 'Extent', 'Excentricidad', ...
        'Eje_Mayor', 'Eje_Menor', 'Orientacion_grados', 'Intensidad_Media'});
    
    % Mostrar primeras métricas
    fprintf('\n--- MÉTRICAS POR OBJETO ---\n');
    fprintf('ID\tÁrea\t\tPerímetro\tCircularidad\n');
    for i = 1:min(5, num_objects) % Mostrar máximo 5 objetos
        fprintf('%d\t%.2f\t\t%.2f\t\t%.3f\n', i, areas(i), perimeters(i), circularities(i));
    end
    
    %% --- ESTADÍSTICAS RESUMIDAS ---
    stats_summary = table();
    stats_summary.Metrica = {'Numero_Objetos'; 'Area_Total'; 'Area_Promedio'; 'Area_Maxima'; 'Area_Minima'; ...
                            'Perimetro_Promedio'; 'Perimetro_Maximo'; 'Perimetro_Minimo'; ...
                            'Circularidad_Promedio'; 'Circularidad_Maxima'; 'Solidez_Promedio'; ...
                            'Excentricidad_Promedio'};
    
    stats_summary.Valor = [num_objects; sum(areas); mean(areas); max(areas); min(areas); ...
                          mean(perimeters); max(perimeters); min(perimeters); ...
                          mean(circularities); max(circularities); mean(solidities); ...
                          mean(eccentricities)];
    
    stats_summary.Unidad = {'objetos'; 'px²'; 'px²'; 'px²'; 'px²'; ...
                           'px'; 'px'; 'px'; 'ratio'; 'ratio'; 'ratio'; 'ratio'};
    
    % Mostrar estadísticas
    fprintf('\n--- ESTADÍSTICAS GENERALES ---\n');
    fprintf('Área total: %.2f px²\n', sum(areas));
    fprintf('Área promedio: %.2f px²\n', mean(areas));
    fprintf('Circularidad promedio: %.3f\n', mean(circularities));
    fprintf('Objeto más grande: ID %d (%.2f px²)\n', find(areas == max(areas)), max(areas));
    
    %% --- EXPORTAR A EXCEL ---
    % Crear nombre de archivo con timestamp
    timestamp = datestr(now, 'yyyymmdd_HHMMSS');
    excel_filename = sprintf('analisis_metricas_matlab_%s.xlsx', timestamp);
    
    % Hoja 1: Métricas detalladas de cada objeto
    writetable(metrics_table, excel_filename, 'Sheet', 'Objetos_Detectados');
    
    % Hoja 2: Estadísticas resumidas
    writetable(stats_summary, excel_filename, 'Sheet', 'Estadisticas_Resumen');
    
    % Hoja 3: Información de procesamiento
    process_info = table();
    process_info.Parametro = {'Metodo_Binarizacion'; 'Elemento_Estructural'; 'Radio_Morfologia'; ...
                             'Operacion_Apertura'; 'Operacion_Cierre'; 'Total_Objetos_Detectados'};
    process_info.Valor = {'Otsu (imbinarize)'; 'Disco'; '5 px'; 'Si'; 'Si'; num_objects};
    writetable(process_info, excel_filename, 'Sheet', 'Parametros_Procesamiento');
    
    fprintf('\n=== EXPORTACIÓN COMPLETADA ===\n');
    fprintf('📁 Archivo Excel: %s\n', excel_filename);
    fprintf('📊 Hojas incluidas:\n');
    fprintf('   • Objetos_Detectados: Métricas de %d objetos\n', num_objects);
    fprintf('   • Estadisticas_Resumen: %d métricas estadísticas\n', height(stats_summary));
    fprintf('   • Parametros_Procesamiento: Configuración utilizada\n');
    
    %% --- VISUALIZACIÓN DE RESULTADOS ---
    figure('Name', 'Análisis Morfológico MATLAB');
    
    subplot(2,3,1), imshow(img_gray), title('Imagen Original');
    subplot(2,3,2), imshow(img_binary), title('Imagen Binarizada');
    subplot(2,3,3), imshow(img_closed), title('Después de Morfología');
    
    % Mostrar objetos con contornos y centroides
    subplot(2,3,4);
    imshow(img_gray); hold on;
    for k = 1:length(stats)
        boundary = bwboundaries(img_closed);
        if k <= length(boundary)
            plot(boundary{k}(:,2), boundary{k}(:,1), 'g', 'LineWidth', 2);
        end
        plot(stats(k).Centroid(1), stats(k).Centroid(2), 'r*', 'MarkerSize', 10);
        text(stats(k).Centroid(1)+10, stats(k).Centroid(2), sprintf('ID:%d', k), ...
             'Color', 'yellow', 'FontSize', 8, 'FontWeight', 'bold');
    end
    title('Contornos y Centroides');
    
    % Gráfico de áreas
    subplot(2,3,5);
    bar(areas);
    title('Áreas de Objetos');
    xlabel('Objeto ID');
    ylabel('Área (px²)');
    
    % Gráfico de circularidad
    subplot(2,3,6);
    bar(circularities);
    title('Circularidad de Objetos');
    xlabel('Objeto ID');
    ylabel('Circularidad');
    ylim([0 1]);
    
    %% --- CONCLUSIONES AUTOMÁTICAS ---
    fprintf('\n=== CONCLUSIONES DEL ANÁLISIS ===\n');
    if num_objects > 0
        [~, idx_mayor] = max(areas);
        [~, idx_circular] = max(circularities);
        
        fprintf('✓ Se detectaron %d objetos en la imagen\n', num_objects);
        fprintf('✓ Área total ocupada: %.2f px²\n', sum(areas));
        fprintf('✓ Objeto más prominente: ID %d con %.2f px²\n', idx_mayor, areas(idx_mayor));
        fprintf('✓ Forma más regular: ID %d (circularidad: %.3f)\n', idx_circular, circularities(idx_circular));
        
        if mean(circularities) > 0.7
            fprintf('✓ Formas predominantemente circulares detectadas\n');
        else
            fprintf('✓ Formas irregulares o elongadas detectadas\n');
        end
    else
        fprintf('⚠️ No se detectaron objetos. Considerar ajustar umbralización.\n');
    end
    
else
    fprintf('⚠️ No se detectaron objetos en la imagen.\n');
end

fprintf('\n=== ANÁLISIS COMPLETADO ===\n');