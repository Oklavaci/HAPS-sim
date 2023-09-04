function RSRP = ch2rsrp(hap_positionData, ue_positionData, deployment)

    % Constants
    fc = 2.1; % Downlink GHz
    BS_Tx_power = 45; % transmitting power of the HAP in dBm
    UE_antenna_gain = 5; % dBi
    h0 = 20e3; % meters
    n_LOS = 2; % Path loss exponent for LOS = 2 
    n_NLOS = 2.7;
    LOS_prob = 0.282;
    hv_suburban = 10; % meters
    hv_urban = 150; % meters
    % Radius of the Earth in meters
    R = 6371e3;
    max_communication_distance = 352; %in km

        %%%%%% For SINR & SNR Calculations %%%%%%
        fc_UL = 1.8; % Uplink GHz
        BS_noise_figure = 5; % dB
        UE_Tx_power = 23; % dBm
        UE_noise_figure = 7; % dB
        num_UEs_single_cell = 20;
        num_UEs_seven_cell = 210;

    % Initialization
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

                % Calculate elevation angle
                alpha = atan2(h0, d);

                % Calculate dv (affected by terrestrial clutters)
                switch deployment
                    case 'urban' 
                         dv = hv_urban / sin(alpha);
                    case 'suburban'
                         dv = hv_suburban / sin(alpha);
                    otherwise
                        disp('urban, suburban, rural')
                end

                % Determine if the link is LOS or NLOS based on probability
                isLOS = rand() < LOS_prob;
                % Select path loss exponent based on LOS or NLOS
                n = isLOS * n_LOS + ~isLOS * n_NLOS;

                % Calculate FSPL
                FSPL = 32.45 + 20*log10(fc) + 20*log10(d);
  
                % Calculate path loss using given model
                PL = FSPL + 10 * (n - 2) * log10(dv);
                
                %PL = FSPL + 10 * (n - 2) * log10(dv) - 10 * n * log10(sin(alpha));

                % Calculate RSRP by considering the transmitting power and subtracting path loss
                RSRP(i, j, t) = BS_Tx_power + UE_antenna_gain - PL;

                % Check if UE is in the coverage area
                if d > max_communication_distance * 1000
                    RSRP(i, j, t) = -inf;
                    continue;
                end

            end
        end
    end
end



