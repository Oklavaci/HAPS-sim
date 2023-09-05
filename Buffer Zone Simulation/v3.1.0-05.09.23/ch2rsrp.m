function RSRP = ch2rsrp(hap_positionData, ue_positionData, deployment)
%CH2RSRP Calculate the Reference Signal Received Power (RSRP) for a network with HAPs and UEs.
%
% Parameters:
%   hap_positionData: Nx2xT array
%       Position data of N High Altitude Platforms (HAPs) over T time steps.
%       Each row is of the form [latitude, longitude].
%
%   ue_positionData: Mx2xT array
%       Position data of M User Equipments (UEs) over T time steps.
%       Each row is of the form [latitude, longitude].
%
%   deployment: String
%       Type of deployment environment. Options are 'urban', 'suburban', 'rural'.
%
% Output:
%   RSRP: NxMxT array
%       Reference Signal Received Power between each HAP and UE at each time step.
%       Dimension N is the number of HAPs, M is the number of UEs, and T is the number of time steps.
%
% Description:
%   The function calculates RSRP based on various parameters including the HAP's and UE's position,
%   deployment environment, path loss model, and other factors such as frequency, power, and antenna gain.
%   It uses probabilistic methods to determine Line-of-Sight (LOS) or Non-Line-of-Sight (NLOS) conditions.
%   The RSRP is calculated for each pair of HAP and UE for every time step.
%
% Example:
%   hap_positionData = rand(5,3,10); % 5 HAPs, 10 time steps
%   ue_positionData = rand(10,2,10); % 10 UEs, 10 time steps
%   deployment = 'urban';
%   RSRP = ch2rsrp(hap_positionData, ue_positionData, deployment);
%
% Notes:
%   - Units are in dBm for power and GHz for frequency.
%   - The function checks for the maximum communication distance, setting RSRP to -inf if exceeded.
%
% See also: OTHER_RELATED_FUNCTIONS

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

        %%%%%% For SNR & SINR Calculations %%%%%%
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
                         LOS_prob = 0.282;
                    case 'suburban'
                         dv = hv_suburban / sin(alpha);
                         LOS_prob = 0.4;
                    case 'rural'
                         dv = 1 / sin(alpha);
                         LOS_prob = 0.7;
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



