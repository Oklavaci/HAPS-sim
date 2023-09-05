% System parameters for Access Link
fc_DL = 2.1; % GHz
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
hv_urban = 150; % meters

% Constants for Feeder Link
% (We assume these are not necessary for the current RSRP calculation)

% Function to calculate FSPL
FSPL = @(d, fc) 32.45 + 20*log10(fc) + 20*log10(d);

% Path loss exponents for suburban and urban environments
n_suburban = 2; % Example value, adjust based on your data
n_urban = 2.5; % Example value, adjust based on your data

% Function to simulate for a specific environment
simulate_environment = @(alpha, hv, n, num_UEs) arrayfun(@(a) BS_Tx_power + UE_antenna_gain - (FSPL(h0/sind(a), fc_DL) + 10*(n-2)*log10(hv/sind(a)) - 10*n*log10(sind(a))), alpha);

% Elevation angles for single cell and 7-cell scenarios
alpha_single_cell = linspace(0, 90, num_UEs_single_cell);
alpha_seven_cell = linspace(0, 90, num_UEs_seven_cell);

% Simulate for suburban and urban environments with single cell
RSRP_suburban_single_cell = simulate_environment(alpha_single_cell, hv_suburban, n_suburban, num_UEs_single_cell);
RSRP_urban_single_cell = simulate_environment(alpha_single_cell, hv_urban, n_urban, num_UEs_single_cell);

% Simulate for suburban and urban environments with 7 cells
RSRP_suburban_seven_cell = simulate_environment(alpha_seven_cell, hv_suburban, n_suburban, num_UEs_seven_cell);
RSRP_urban_seven_cell = simulate_environment(alpha_seven_cell, hv_urban, n_urban, num_UEs_seven_cell);
% Plotting the results
figure;
plot(alpha_single_cell, RSRP_suburban_single_cell, 'b-', 'LineWidth', 2);
hold on;
plot(alpha_single_cell, RSRP_urban_single_cell, 'r-', 'LineWidth', 2);
plot(alpha_seven_cell, RSRP_suburban_seven_cell, 'b--', 'LineWidth', 2);
plot(alpha_seven_cell, RSRP_urban_seven_cell, 'r--', 'LineWidth', 2);


legend('Suburban (single cell)', 'Urban (single cell)', 'Suburban (7-cell)', 'Urban (7-cell)');
xlabel('Elevation Angle (degrees)');
ylabel('RSRP (dBm)');
title('RSRP vs Elevation Angle for Different Environments and Cell Configurations');
grid on;