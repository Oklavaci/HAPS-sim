%% HAPS IN CIRCULAR PATH WITH 6KM Radius
function add_mobility_visual_v2(numObjects, velocity, totalTime, dt)

    N_ue = numObjects * 10;
    hap_coverage_radius = 300; % in km

    min_spacing_km = 200; % Minimum required spacing in km
    min_spacing_deg = min_spacing_km / 111.32; % Convert to degrees
    
    % Initialize the first HAP randomly
    hap_positions_lat(1) = 30 + rand() * (60 - 30);
    hap_positions_lon(1) = -10 + rand() * (40 + 10);
    
    for i = 2:numObjects
        is_spaced = false;
        while ~is_spaced
            % Generate a new random position
            temp_lat = 30 + rand() * (60 - 30);
            temp_lon = -10 + rand() * (40 + 10);
    
            % Check distance to all other HAPs
            delta_lat = abs(hap_positions_lat(1:i-1) - temp_lat);
            delta_lon = abs(hap_positions_lon(1:i-1) - temp_lon);
            distance_deg = sqrt(delta_lat.^2 + (delta_lon .* cosd(temp_lat)).^2);
            
            % Check if minimum spacing is satisfied
            if all(distance_deg >= min_spacing_deg)
                hap_positions_lat(i) = temp_lat;
                hap_positions_lon(i) = temp_lon;
                is_spaced = true;
            end
        end
    end
    hap_speeds = repmat(velocity, numObjects, 1);
    hap_directions = rand(numObjects, 1) * 2 * pi;

    ue_positions_lat = 30 + rand(N_ue, 1) * (60 - 30); 
    ue_positions_lon = -10 + rand(N_ue, 1) * (40 + 10); 
    ue_speeds = repmat(velocity/5, N_ue, 1);
    ue_directions = rand(N_ue, 1) * 2 * pi;

    % Create figure and slider
    figure;
    hSlider = uicontrol('Style', 'slider', 'Min', 0, 'Max', totalTime, 'Value', 0, ...
                        'SliderStep', [dt/totalTime, 5*dt/totalTime], ... % Slider step size
                        'Units', 'normalized', 'Position', [0.1 0.01 0.8 0.05], ...
                        'Callback', @(src, event) updatePlot(src, hap_positions_lat, hap_positions_lon, ue_positions_lat, ue_positions_lon, hap_speeds, ue_speeds, hap_directions, ue_directions, dt));
    
    % Set up the map axes for Europe
    ax = axesm('mercator', 'MapLatLimit', [30 60], 'MapLonLimit', [-10 40]);
    geoshow('landareas.shp', 'FaceColor', [0.5 0.7 0.5]); % Display land
    framem on; gridm on;
    title('HAP and UE Positions');
    plabel; % Add parallel (latitude) labels
    mlabel; % Add meridian (longitude) labels

    % Callback function to update the plot
  function updatePlot(slider, hap_lat, hap_lon, ue_lat, ue_lon, hap_speeds, ue_speeds, hap_directions, ue_directions, dt)
    time = slider.Value;
    cla reset; % Clear the current axes

    % Redraw the map
    ax = axesm('mercator', 'MapLatLimit', [30 60], 'MapLonLimit', [-10 40]);
    geoshow('landareas.shp', 'FaceColor', [0.5 0.7 0.5]);
    plabel; % Add parallel (latitude) labels
    mlabel; % Add meridian (longitude) labels
    
    radius_km = 6; % radius in km
    angular_velocity = 2 * pi / (totalTime); % complete one cycle in totalTime

    for i = 1:numObjects
        % Calculate angular displacement for HAPs
        theta = angular_velocity * time;

        % Calculate the change in latitude and longitude based on circular path
        dlat_hap = (radius_km * cos(theta + hap_directions(i))) / 111.32;
        dlon_hap = (radius_km * sin(theta + hap_directions(i))) / (111.32 * cosd(hap_lat(i)));
        
        lat_hap = hap_lat(i) + dlat_hap;
        lon_hap = hap_lon(i) + dlon_hap;

        % Convert the coverage radius to degrees (approximately)
        coverage_radius_deg = 300 / 111.32;
        
        % Plot the HAPs and their coverage area
        geoshow(lat_hap, lon_hap, 'DisplayType', 'point', 'Marker', 'o', 'MarkerEdgeColor', 'k');

        % Generate lat and lon for small circle with coverage_radius_deg
        [lat_circ, lon_circ] = scircle1(lat_hap, lon_hap, coverage_radius_deg);
        geoshow(lat_circ, lon_circ, 'DisplayType', 'line', 'Color', 'b');
    end
            
         for i = 1:N_ue
            % Calculate new lat and lon for UEs
            dlat_ue = (ue_speeds(i) * cos(ue_directions(i)) * time) / 111.32;
            dlon_ue = (ue_speeds(i) * sin(ue_directions(i)) * time) / (111.32 * cosd(ue_lat(i)));
            lat_ue = ue_lat(i) + dlat_ue;
            lon_ue = ue_lon(i) + dlon_ue;
        
            % Plot the UEs
            geoshow(lat_ue, lon_ue, 'DisplayType', 'point', 'Marker', 'x');
         end
    end
end