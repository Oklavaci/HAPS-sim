function RSRP = ch2rsrp(hap_positionData, ue_positionData)
    % Constants
    fc = 2.1; % GHz
    fc_UL = 1.8; % GHz
    BS_Tx_power = 43; % dBm
    BS_noise_figure = 5; % dB
    UE_Tx_power = 23; % dBm
    UE_antenna_gain = 0; % dBi
    UE_noise_figure = 7; % dB
    num_UEs_single_cell = 20;
    num_UEs_seven_cell = 210;
    h0 = 20e3; % meters
    n = 2; % Path loss exponent for LOS
    hv_suburban = 10; % meters
    hv = 150; % meters
    c = 3e8; % Speed of light in meters per second
    totalHAPs = size(hap_positionData, 1);
    totalUEs = size(ue_positionData, 1);
    totalTimesteps = size(hap_positionData, 3);
    
    % Initialize RSRP matrix (HAPs x UEs x Timesteps)
    RSRP = zeros(totalHAPs, totalUEs, totalTimesteps);
    
    for t = 1:totalTimesteps
        for i = 1:totalHAPs
            for j = 1:totalUEs
                % Extract HAP and UE positions
                hap_pos = hap_positionData(i, :, t);
                ue_pos = ue_positionData(j, :, t);
                
                % Calculate the distance between HAP and UE (ignoring altitude)
                d = sqrt(sum((hap_pos - ue_pos) .^ 2));
                
                % Calculate elevation angle
                alpha = atan2(h0, d);
                
                % Calculate dv (affected by terrestrial clutters)
                dv = hv / sin(alpha);
                
                % Calculate FSPL
                FSPL = 32.45 + 20*log10(fc) + 20*log10(d);
  
                % Calculate path loss using given model
                PL = FSPL + 10 * (n - 2) * log10(dv) - 10 * n * log10(sin(alpha));
                
                % Calculate RSRP by considering the transmitting power and subtracting path loss
                % Tx_power is the transmitting power of the HAP in dBm
                Tx_power = 43; % Example value in dBm
                RSRP(i, j, t) = Tx_power - PL;
            end
        end
    end
        % Plotting RSRP for a single UE (e.g., 1st UE)
    ue_index = 1;
    figure;
    hold on;
    for j = 1:10
        plot(squeeze(RSRP(ue_index, j, :)));
    end
    title('RSRP for Single UE over Time');
    xlabel('Time Step');
    ylabel('RSRP (dBm)');
    legend(arrayfun(@(x) sprintf('HAP %d', x), 1:10, 'UniformOutput', false));
    hold off;
end
