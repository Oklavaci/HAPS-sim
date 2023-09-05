function sw = add_swing(hap_positionData, ue_positionData, RSRP)% Constants
R_earth = 6371e3; % Earth radius in meters
deg2rad = @(deg) deg * (pi / 180);

% Initial Parameters
hap_height = 25000;  % Height in meters

beam_angle = 76;  % Beam angle in degrees
beam_rad = deg2rad(beam_angle);

t_steps = size(RSRP, 3);
N_hap = size(hap_positionData, 1);
N_ue = size(ue_positionData, 1);
res = 100;

% Generate a meshgrid for lat and lon
lat_range = [35, 45];  % Range of latitudes in degrees
lon_range = [25, 40];  % Range of longitudes in degrees

lat = linspace(lat_range(1), lat_range(2), res);
lon = linspace(lon_range(1), lon_range(2), res);

[Lon, Lat] = meshgrid(lon, lat);

% Preallocate light intensity matrix
light_intensity = zeros(size(Lon));


% Loop through time steps
for t = 1:t_steps
    
        for h = 1:N_hap
        % Randomly generate lat and lon for the HAPs swinging
        azimuth = 40 * rand();  % Random azimuth angle [0, 360]
        elevation = 5 * (rand() - 0.5);  % Random elevation [-5, 5]

        % Convert to radians
        azimuth_rad = deg2rad(azimuth);
        elevation_rad = deg2rad(elevation);

        % Calculate HAP's new lat and lon based on swinging
        hap_lat = hap_positionData(h, 1, t) + hap_height * tan(elevation_rad) * cos(azimuth_rad) / R_earth;
        hap_lon = hap_positionData(h, 2, t) + hap_height * tan(elevation_rad) * sin(azimuth_rad) / R_earth;
        
            % Calculate the Haversine distance
            dlat = deg2rad(Lat - hap_lat);
            dlon = deg2rad(Lon - hap_lon);
            a = sin(dlat/2).^2 + cos(deg2rad(hap_lat)) * cos(deg2rad(Lat)) .* sin(dlon/2).^2;
            c = 2 * atan2(sqrt(a), sqrt(1-a));
            ground_distance = R_earth * c;
            
            % Actual distance considering height of HAP
            distance = sqrt(ground_distance.^2 + hap_height^2);
            
            % Calculate angle between ground point and vertical axis to HAP
            illumination_angle = acos(hap_height ./ distance);
            
            % Calculate light intensity
            this_intensity = cos(illumination_angle).^2;
            this_intensity(illumination_angle > beam_rad) = 0;
            
            % Update the intensity matrix
            light_intensity = light_intensity + this_intensity;
       end
end

% Normalize intensity matrix
light_intensity = light_intensity / max(light_intensity(:));

figure;
% Final 2D plot 
imagesc(lon, lat, light_intensity);
colorbar;
xlabel('Longitude');
ylabel('Latitude');
title('Final Normalized Light Intensity from HAPs');


for t = 1:t_steps
    for n = 1:N_ue
        user_lat = ue_positionData(n,1,t);
        user_lon = ue_positionData(n,2,t);
        
        % Find the closest grid point
        [~, lat_idx] = min(abs(lat - user_lat));
        [~, lon_idx] = min(abs(lon - user_lon));
        
        % Get the intensity at the closest grid point
        intensity_at_ue = light_intensity(lat_idx, lon_idx);
        
        % Multiply the RSRP by the intensity
        scaled_RSRP = RSRP * (1+intensity_at_ue);
    end
end
sw = scaled_RSRP;
finiteInd = isfinite(RSRP);
meanValueRSRP = sum(RSRP(finiteInd)) / numel(RSRP(finiteInd));

% Find finite values and calculate mean
finiteInd = isfinite(scaled_RSRP);
meanValue_scaled = sum(scaled_RSRP(finiteInd)) / numel(scaled_RSRP(finiteInd));
end
