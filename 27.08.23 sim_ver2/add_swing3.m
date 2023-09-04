function sw = add_swing3(hap_positionData, ue_positionData, RSRP)
    % Constants and initialization code here (skipping for brevity)
    R_earth = 6371e3; % Earth radius in meters
deg2rad = @(deg) deg * (pi / 180);

% Initial Parameters
hap_height = 20000;  % Height in meters

beam_angle = 80;  % Beam angle in degrees
beam_rad = deg2rad(beam_angle);

t_steps = size(RSRP, 3);
N_hap = size(hap_positionData, 1);
N_ue = size(ue_positionData, 1);



    % Initialize scaled_RSRP to store updated RSRP at each time step
    scaled_RSRP = RSRP;

    % Loop through time steps
    for t = 1:t_steps

        % Loop through each HAP to find affected region due to swing
        for h = 1:N_hap
% Randomly generate lat and lon for the HAPs swinging
        azimuth = 20 * rand();  % Random azimuth angle [0, 360]
        swing_angle = 15 * (rand() - 0.5);  

        % Convert to radians
        azimuth_rad = deg2rad(azimuth);
        swing_rad = deg2rad(swing_angle);

        % Calculate HAP's new lat and lon based on swinging
        hap_lat = hap_positionData(h, 1, t) + hap_height * tan(swing_rad) * cos(azimuth_rad) / R_earth;
        hap_lon = hap_positionData(h, 2, t) + hap_height * tan(swing_rad) * sin(azimuth_rad) / R_earth;
        

            % Calculate which UEs are covered by this HAP at this time step
            for n = 1:N_ue
                user_lat = ue_positionData(n, 1, t);
                user_lon = ue_positionData(n, 2, t);

                % Calculate if this UE is inside the shifted beam coverage
                dlat = deg2rad(user_lat - hap_lat);
                dlon = deg2rad(user_lon - hap_lon);
                a = sin(dlat/2).^2 + cos(deg2rad(hap_lat)) * cos(deg2rad(user_lat)) .* sin(dlon/2).^2;
                c = 2 * atan2(sqrt(a), sqrt(1-a));
                ground_distance = R_earth * c;

                % Actual distance considering height of HAP
                distance = sqrt(ground_distance.^2 + hap_height^2);
                
                % Calculate angle between UE and vertical axis to HAP
                angle_to_hap = acos(hap_height ./ distance);
                
                % Check if this angle is within the beam
                if angle_to_hap <= beam_rad*2
                    % Update the RSRP for this UE at this time step
                    scaled_RSRP(h, n, t) = 0.96*RSRP(h, n, t) ;  % Replace scaling_factor with the value by which you want to scale the RSRP
                
                else
                scaled_RSRP(h, n, t) = -inf ;
                end

            end
        end
    end
    
    % Calculate mean RSRP, ignoring -inf values
    finiteInd = isfinite(scaled_RSRP);
    meanValue_scaled = sum(scaled_RSRP(finiteInd)) / numel(scaled_RSRP(finiteInd));



    sw = scaled_RSRP;
end