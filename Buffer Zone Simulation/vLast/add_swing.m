function [distance_mat, swing_angle_mat,hap_positionData] = add_swing(hap_positionData, ue_positionData)
R_earth = 6371e3; % Earth radius in meters
deg2rad = @(deg) deg * (pi / 180);

hap_height = 20000;  % Height in meters
t_steps = size(hap_positionData, 3);
N_hap = size(hap_positionData, 1);
N_ue = size(ue_positionData, 1);

swing_angle_mat = zeros(N_hap, t_steps);

distance_mat = zeros(N_hap, N_ue, t_steps);  % Initialize a 3D matrix to store distances


for t = 1:t_steps
    for h = 1:N_hap
        azimuth = 20 * rand();
        swing_angle = 15 * (rand() - 0.5);

        % Store the swing_angle in the swing_angle_matrix
        swing_angle_mat(h, t) = swing_angle;

        azimuth_rad = deg2rad(azimuth);
        swing_rad = deg2rad(swing_angle);
        
        hap_lat = hap_positionData(h, 1, t) + hap_height * tan(swing_rad) * cos(azimuth_rad) / R_earth;
        hap_lon = hap_positionData(h, 2, t) + hap_height * tan(swing_rad) * sin(azimuth_rad) / R_earth;

        hap_positionData(h, 1, t) = hap_positionData(h, 1, t) + hap_height * tan(swing_rad) * cos(azimuth_rad) / R_earth;
        hap_positionData(h, 2, t) = hap_positionData(h, 2, t) + hap_height * tan(swing_rad) * sin(azimuth_rad) / R_earth;
        
        for n = 1:N_ue
            user_lat = ue_positionData(n, 1, t);
            user_lon = ue_positionData(n, 2, t);
            
            dlat = deg2rad(user_lat - hap_lat);
            dlon = deg2rad(user_lon - hap_lon);
            
            a = sin(dlat/2).^2 + cos(deg2rad(hap_lat)) * cos(deg2rad(user_lat)) .* sin(dlon/2).^2;
            c = 2 * atan2(sqrt(a), sqrt(1-a));
            ground_distance = R_earth * c;
            
            distance = sqrt(ground_distance.^2 + hap_height^2);
            % Store the distance in the distance_matrix
            distance_mat(h, n, t) = distance;

        end
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

end
