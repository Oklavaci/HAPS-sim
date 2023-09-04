function sw = add_swing4(hap_positionData, ue_positionData, RSRP)
% Constants and initialization code here (skipping for brevity)
R_earth = 6371e3; % Earth radius in meters
deg2rad = @(deg) deg * (pi / 180);

hap_height = 20000;  % Height in meters
beam_angle = 80;  % Original beam angle in degrees
t_steps = size(RSRP, 3);
N_hap = size(hap_positionData, 1);
N_ue = size(ue_positionData, 1);

scaled_RSRP = RSRP;
coverage_area = 200000;

% Initialize state and counters for each UE
ue_state = zeros(N_ue, 1);
enter_count = zeros(N_ue, 1);
exit_count = zeros(N_ue, 1);

    for t = 1:t_steps
        for h = 1:N_hap
            azimuth = 20 * rand();
            swing_angle = 15 * (rand() - 0.5);

            azimuth_rad = deg2rad(azimuth);
            swing_rad = deg2rad(swing_angle);

            effective_beam_angle = beam_angle + swing_angle;
            effective_beam_rad = deg2rad(effective_beam_angle);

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
                
                angle_to_hap = acos(hap_height ./ distance);
                
                if distance <= coverage_radius
                    scaled_RSRP(h, n, t) = RSRP(h, n, t);
                     if ground_distance <= coverage_radius && ue_state(n) == 0
                        enter_count(n) = enter_count(n) + 1;
                        ue_state(n) = 1;
                     end
                else
                    scaled_RSRP(h, n, t) = -inf;
                    if ground_distance > coverage_radius && ue_state(n) == 1
                        exit_count(n) = exit_count(n) + 1;
                        ue_state(n) = 0;
                    end
                end

            end
        end
    end
    sw = scaled_RSRP;
end