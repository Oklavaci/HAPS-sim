function [sw,exit_mean,enter_mean,swing_angle] = add_swing2(hap_positionData, ue_positionData, RSRP, zone_radius)
R_earth = 6371e3; % Earth radius in meters
deg2rad = @(deg) deg * (pi / 180);

hap_height = 20000;  % Height in meters
beam_angle = 80;  % Original beam angle in degrees
t_steps = size(RSRP, 3);
N_hap = size(hap_positionData, 1);
N_ue = size(ue_positionData, 1);

scaled_RSRP = RSRP;
coverage_radius = 200000;  % 200 km in meters

% Initialize state and counters for each UE for each HAP
ue_state = zeros(N_hap, N_ue);
enter_count = zeros(N_hap, N_ue);
exit_count = zeros(N_hap, N_ue);

for t = 1:t_steps
    for h = 1:N_hap
        azimuth = 20 * rand();
        swing_angle = 15 * (rand() - 0.5);
        
        azimuth_rad = deg2rad(azimuth);
        swing_rad = deg2rad(swing_angle);
        
        hap_lat = hap_positionData(h, 1, t) + hap_height * tan(swing_rad) * cos(azimuth_rad) / R_earth;
        hap_lon = hap_positionData(h, 2, t) + hap_height * tan(swing_rad) * sin(azimuth_rad) / R_earth;
        
        for n = 1:N_ue
            user_lat = ue_positionData(n, 1, t);
            user_lon = ue_positionData(n, 2, t);
            
            dlat = deg2rad(user_lat - hap_lat);
            dlon = deg2rad(user_lon - hap_lon);
            
            a = sin(dlat/2).^2 + cos(deg2rad(hap_lat)) * cos(deg2rad(user_lat)) .* sin(dlon/2).^2;
            c = 2 * atan2(sqrt(a), sqrt(1-a));
            ground_distance = R_earth * c;
            
            distance = sqrt(ground_distance.^2 + hap_height^2);
            
            if distance <= zone_radius*1
                scaled_RSRP(h, n, t) = RSRP(h, n, t);
                
                if ground_distance <= zone_radius && ue_state(h, n) == 0
                    enter_count(h, n) = enter_count(h, n) + 1;
                    ue_state(h, n) = 1;
                end
            else
                scaled_RSRP(h, n, t) = -inf;
                
                if ground_distance > zone_radius && ue_state(h, n) == 1
                    exit_count(h, n) = exit_count(h, n) + 1;
                    ue_state(h, n) = 0;
                end
            end
            
        end
            total_enters_for_hap(h) = sum(enter_count(h, :));
            total_exits_for_hap(h) = sum(exit_count(h, :));
    end
end
    exit_mean = mean(total_exits_for_hap(:));
    enter_mean = mean(total_enters_for_hap(:));
    sw = scaled_RSRP;
end
