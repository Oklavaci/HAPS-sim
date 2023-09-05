function RSRP = ch2rsrp(hap_positionData, ue_positionData)
    % Constants
    fc = 2.1; % Downlink GHz
    fc_UL = 1.8; % Uplink GHz
    BS_Tx_power = 48; % transmitting power of the HAP in dBm
    BS_noise_figure = 5; % dB
    UE_Tx_power = 23; % dBm
    UE_antenna_gain = 0; % dBi
    UE_noise_figure = 7; % dB
    num_UEs_single_cell = 20;
    num_UEs_seven_cell = 210;
    h0 = 20e3; % meters
    n_LOS = 2; % Path loss exponent for LOS = 2 
    n_NLOS = 2.7;
    LOS_prob = 0.282;
    hv_suburban = 10; % meters
    hv_urban = 150; % meters
    % Radius of the Earth in meters
    R = 6371e3;
    max_coverage_distance = 529; %in km

    totalHAPs = size(hap_positionData, 1);
    totalUEs = size(ue_positionData, 1);
    totalTimesteps = size(hap_positionData, 3);
    
    % Initialize RSRP matrix (HAPs x UEs x Timesteps)
    RSRP = zeros(totalHAPs, totalUEs, totalTimesteps);


    for t = 1:totalTimesteps
        for i = 1:totalHAPs
            for j = 1:totalUEs
                % Extract HAP and UE positions in latitude and longitude
                hap_lat = hap_positionData(i, 1, t);
                hap_lon = hap_positionData(i, 2, t);
                ue_lat = ue_positionData(j, 1, t);
                ue_lon = ue_positionData(j, 2, t);

                % Convert differences in lat, lon to meters
                dlat = deg2rad(ue_lat - hap_lat);
                dlon = deg2rad(ue_lon - hap_lon);

                a = sin(dlat/2)^2 + cos(deg2rad(hap_lat)) * cos(deg2rad(ue_lat)) * sin(dlon/2)^2;
                c = 2 * atan2(sqrt(a), sqrt(1-a));

                d_horizontal = R * c;  % Horizontal distance in meters

                % Calculate 3D distance (due to HAP altitude)
                d = sqrt(d_horizontal^2 + h0^2);

                % Check if UE is in the coverage area
                if d > max_coverage_distance*1000
                    RSRP(i, j, t) = -inf;
                    continue;
                end

                % Calculate elevation angle
                alpha = atan2(h0, d);
                
                % Calculate dv (affected by terrestrial clutters)
                dv = hv_urban / sin(alpha);

                % Determine if the link is LOS or NLOS based on probability
                isLOS = rand() < LOS_prob;
                % Select path loss exponent based on LOS or NLOS
                n = isLOS * n_LOS + ~isLOS * n_NLOS;

                % Calculate FSPL
                FSPL = 32.45 + 20*log10(fc) + 20*log10(d);
  
                % Calculate path loss using given model
                PL = FSPL + 10 * (n - 2) * log10(dv);
                
                % Calculate RSRP by considering the transmitting power and subtracting path loss
                RSRP(i, j, t) = BS_Tx_power - PL;
            end
        end
    end
    
    % Plotting RSRP for a single UE (e.g., 1st UE)
    ue_index = 1;
    
    figure;
    for j = 1:10
        stem(squeeze(RSRP(ue_index, j, :)));
    end
    title('RSRP for Single UE over Time');
    xlabel('Time Step');
    ylabel('RSRP (dBm)');
    legend(arrayfun(@(x) sprintf('HAP %d', x), 1:10, 'UniformOutput', false));
    hold off;





% Initialize a matrix to store the mean RSRP values for each HAP at each time step
% Dimensions: HAPs x Time steps
mean_RSRP_over_time = zeros(totalHAPs, totalTimesteps);

% Loop to calculate the mean RSRP for each HAP at each time step
for t = 1:totalTimesteps
    for i = 1:totalHAPs
        % Filtering out -inf (no coverage) before calculating the mean
        valid_RSRP_values = RSRP(i, :, t);
        valid_RSRP_values = valid_RSRP_values(valid_RSRP_values ~= -inf);
        
        if isempty(valid_RSRP_values)
            mean_RSRP_over_time(i, t) = -inf;  % No coverage
        else
            mean_RSRP_over_time(i, t) = mean(valid_RSRP_values);
        end
    end
end

% Stem plot of the mean RSRP values
figure;
hold on;
for i = 1:totalHAPs
    stem(1:totalTimesteps, mean_RSRP_over_time(i, :));
end
hold off;

title('Mean RSRP over Time for Each HAP');
xlabel('Time Step');
ylabel('Mean RSRP (dBm)');
legend(arrayfun(@(x) sprintf('HAP %d', x), 1:totalHAPs, 'UniformOutput', false));
ylim([-140 -80])


end
