function [hap_position_data, ue_position_data] = add_mobility(Hap,Ue, totalTime, dt, time_unit, get_visual)
% add_mobility Function to simulate mobility for High Altitude Platforms (HAPs) and User Equipment (UEs)
% 
% Syntax:
%   [hap_position_data, ue_position_data] = add_mobility(Hap, Ue, totalTime, dt, time_interval)
%
% Inputs:
%   Hap         : Struct array containing HAP data (idx, velocity, etc.)
%   Ue          : Struct array containing UE data (idx, velocity, etc.)
%   totalTime   : Total time for the simulation (Can be in 'h', 'm', 's')
%   dt          : Time step for the simulation (Should be in the same unit as totalTime)
%   time_interval: String to specify time unit ('h', 'm', 's')
%   get_visual  : char to provide visualization ('y' -> yes  'n' -> no)
%
% Outputs:
%   hap_position_data : 3D array (N x 2 x T) storing the latitude and longitude of HAPs over time
%   ue_position_data  : 3D array (M x 2 x T) storing the latitude and longitude of UEs over time
%
% Description:
%   - The function initializes the positions of HAPs and UEs within a specified geographic range.
%   - For HAPs, the algorithm ensures a minimum spacing between them.
%   - It then simulates the motion of HAPs and UEs based on their velocities and random initial directions.
%   - The updated positions are stored in 3D arrays hap_position_data and ue_position_data.
%   - A slider control is created to visualize the positions on a map at different time steps.
%
% Time Conversion:
%   - Converts totalTime and dt to hours based on time_interval ('h', 'm', 's')
%
% Algorithm Details:
%   - HAPs follow a circular path. The angular velocity and radius of the circle are pre-defined.
%   - UEs move in random directions with their given speeds.
%   - The positions are updated using basic trigonometric functions considering latitude and longitude.
%
% Example:
%   Hap(1).idx = 1; Hap(1).velocity = 0.1;
%   Ue(1).idx = 1; Ue(1).velocity = 0.1;
%   totalTime = 10; dt = 0.1; time_interval = 'h';
%   [hap_data, ue_data] = add_mobility(Hap, Ue, totalTime, dt, time_interval);
%
% Note:
%   - The map visualization uses 'landareas.shp' to display landmasses.
%   - Distance calculations are approximate, assuming the Earth is a sphere with radius 6,371 km.
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % time conversion to hour
    switch time_unit
    case 'hour'
        disp('time in hours')
    case 'min'
        totalTime = totalTime/60;
        dt = dt/60;
        disp('time in minutes')
        case 'sec'
        totalTime = totalTime/3600;
        dt = dt/3600;
        disp('time in seconds')
    otherwise
        disp('seconds (s), minutes (m) or hours (h)')
    end

    numObjects = length([Hap.idx]); % number of HAPs
    N_ue = length([Ue.idx]); % number of UEs
    numTimeSteps = floor(totalTime / dt);

    % Initialize matrices to store positions
    hap_position_data = zeros(numObjects, numTimeSteps, 2);
    ue_position_data = zeros(N_ue, numTimeSteps, 2);
    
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

    hap_coverage_radius = 300; % in km
    coverage_radius_deg = hap_coverage_radius / 111.32; % Coverage radius converted to degrees
    hap_speeds = [Hap.velocity];
    hap_directions = rand(numObjects, 1) * 2 * pi;

    ue_positions_lat = 30 + rand(N_ue, 1) * (60 - 30); 
    ue_positions_lon = -10 + rand(N_ue, 1) * (40 + 10); 
    ue_speeds = [Ue.velocity];
    ue_directions = rand(N_ue, 1) * 2 * pi;

    % Store initial positions
    hap_position_data(:, 1, 1) = hap_positions_lat;
    hap_position_data(:, 1, 2) = hap_positions_lon;
    ue_position_data(:, 1, 1) = ue_positions_lat;
    ue_position_data(:, 1, 2) = ue_positions_lon;
    
    % Constants and Initialization
    angular_velocity_hap = 2 * pi / totalTime; % Angular velocity for HAPs
    radius_km = 6; % Radius of the circular path for HAPs
    
    % Update logic
    for t = 2:numTimeSteps
        time = (t - 1) * dt;
        
        % Update HAP positions
        theta_hap = angular_velocity_hap * time;
        for i = 1:numObjects
            dlat_hap = (radius_km * cos(theta_hap + hap_directions(i))) / 111.32;
            dlon_hap = (radius_km * sin(theta_hap + hap_directions(i))) / (111.32 * cosd(hap_positions_lat(i)));
            
            new_lat_hap = hap_positions_lat(i) + dlat_hap;
            new_lon_hap = hap_positions_lon(i) + dlon_hap;
            
            % Update current positions
            hap_positions_lat(i) = new_lat_hap;
            hap_positions_lon(i) = new_lon_hap;
            
            % Store in hap_position_data
            hap_position_data(i, t, 1) = new_lat_hap;
            hap_position_data(i, t, 2) = new_lon_hap;
        end
        
        % Update UE positions
        for i = 1:N_ue
            dlat_ue = (ue_speeds(i) * cos(ue_directions(i)) * dt) / 111.32;
            dlon_ue = (ue_speeds(i) * sin(ue_directions(i)) * dt) / (111.32 * cosd(ue_positions_lat(i)));
            
            new_lat_ue = ue_positions_lat(i) + dlat_ue;
            new_lon_ue = ue_positions_lon(i) + dlon_ue;
            
            % Update current positions
            ue_positions_lat(i) = new_lat_ue;
            ue_positions_lon(i) = new_lon_ue;
            
            % Store in ue_position_data
            ue_position_data(i, t, 1) = new_lat_ue;
            ue_position_data(i, t, 2) = new_lon_ue;
        end
    end
    
    % output reshaping
    hap_position_data = permute(hap_position_data, [1 3 2]);
    ue_position_data = permute(ue_position_data, [1 3 2]);


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% VISUAL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    if get_visual=='y'
        % Create figure and slider
        figure;
        hSlider = uicontrol('Style', 'slider', 'Min', 0, 'Max', totalTime, 'Value', 0, ...
                            'SliderStep', [dt/totalTime, 5*dt/totalTime], ... % Slider step size
                            'Units', 'normalized', 'Position', [0.1 0.01 0.8 0.05], ...
                            'Callback', @(src, event) updatePlot(src, hap_position_data, ue_position_data, numObjects, N_ue, dt));
    
        
        % Set up the map axes for Europe
        ax = axesm('mercator', 'MapLatLimit', [30 60], 'MapLonLimit', [-10 40]);
        geoshow('landareas.shp', 'FaceColor', [0.5 0.7 0.5]); % Display land
        framem on; gridm on;
        title('HAP and UE Positions');
        plabel; % Add parallel (latitude) labels
        mlabel; % Add meridian (longitude) labels
    end 

    % Callback function to update the plot
    function updatePlot(slider, hap_position_data, ue_position_data, numObjects, N_ue, dt)
        % Compute the time index from slider value
        timeIndex = floor(slider.Value / dt) + 1;
        cla(ax,'reset'); % Clear the current axes and keep it

        ax = axesm('mercator', 'MapLatLimit', [30 60], 'MapLonLimit', [-10 40]);
        geoshow('landareas.shp', 'FaceColor', [0.5 0.7 0.5]);
        plabel; % Add parallel (latitude) labels
        mlabel; % Add meridian (longitude) labels
        
        % Extract data from hap_position_data and ue_position_data using timeIndex
        hap_lat = hap_position_data(:, timeIndex, 1);
        hap_lon = hap_position_data(:, timeIndex, 2);
        ue_lat = ue_position_data(:, timeIndex, 1);
        ue_lon = ue_position_data(:, timeIndex, 2);
        
        % Plot HAPs and their coverage area
        for i = 1:numObjects
            geoshow(hap_lat(i), hap_lon(i), 'DisplayType', 'point', 'Marker', 'o', 'MarkerEdgeColor', 'k');
            
            [lat_circ, lon_circ] = scircle1(hap_lat(i), hap_lon(i), coverage_radius_deg);
            geoshow(lat_circ, lon_circ, 'DisplayType', 'line', 'Color', 'b');
        end
        
        % Plot UEs
        for i = 1:N_ue
            geoshow(ue_lat(i), ue_lon(i), 'DisplayType', 'point', 'Marker', 'x');
        end
    end


end