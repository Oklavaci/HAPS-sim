% Initial Parameters
lantern_height = 10;  % Height in meters
beam_angle = 60;  % Beam angle in degrees
t_steps = 100;  % Number of time steps for swinging
res = 1000; % Resolution for ground plane

% Ground plane
[x, y] = meshgrid(linspace(-20, 20, res), linspace(-20, 20, res));

% Preallocate light intensity matrix
light_intensity = zeros(size(x));

% Loop through time steps
for t = 1:t_steps
    % Generate random angles for swinging
    azimuth = 20 * rand();  % Azimuth angle [0, 360]
    elevation = 0 * (rand() - 0.5);  % Elevation angle [-90, 90]
    
    % Convert to radians
    azimuth_rad = deg2rad(azimuth);
    elevation_rad = deg2rad(elevation);
    beam_rad = deg2rad(beam_angle);
    
    % Lantern position
    lantern_x = lantern_height * tan(elevation_rad) * cos(azimuth_rad);
    lantern_y = lantern_height * tan(elevation_rad) * sin(azimuth_rad);
    
    % Calculate distance from each ground point to the lantern
    distance_squared = (x - lantern_x).^2 + (y - lantern_y).^2 + lantern_height^2;
    distance = sqrt(distance_squared);
    
    % Calculate angle between ground point, lantern, and vertical axis
    illumination_angle = acos(lantern_height ./ distance);
    
    % Calculate light intensity using cosine law, only illuminate where the angle is less than beam angle
    this_intensity = cos(illumination_angle).^2;
    this_intensity(illumination_angle > beam_rad) = 0;
    
    % Update the intensity matrix
    light_intensity = light_intensity + this_intensity;
end

% Normalize intensity matrix
light_intensity = light_intensity / max(light_intensity(:));

% Final 2D plot (heat map)
imagesc(x(1,:), y(:,1), light_intensity);
colorbar;
axis equal tight;
xlabel('X (m)');
ylabel('Y (m)');
title('Final Normalized Light Intensity');
    