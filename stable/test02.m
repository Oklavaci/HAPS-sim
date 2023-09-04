clear;
% elevation     coverage diameter(Km)       Max comm distance(Km)
% 0                     1056                        529
% 2                     702                         352
% 5                     420                         212
% 10                    336                         120
% 15                    160                         83
% 30                    30                          44

% RSRP Range	        Signal Strength	Description
% >= -80 dBm	        Excellent	Strong signal with maximum data speeds
% -80, -96 dBm	        Good	Strong signal with good data speeds
% -96 dBm to -120 dBm	Fair to Poor	Reliable data speeds may be attained, but marginal data with drop-outs is possible
% <= -120 dBm	        No Signal	Disconnection

N_hap = 20;
N_ue = 1000;
totalTime = 4; % h,min,sec indicate it when necessary in below functions
dt = 0.2; % time step
totalTimeSteps = totalTime/dt;

% Pre-allocate space for the structure for efficiency
Hap(N_hap).idx = [];
Hap(N_hap).radius = [];
Hap(N_hap).hoRate = [];
Hap(N_hap).swing = [];
Hap(N_hap).zone_radius = [];
Hap(N_hap).pos = [];
Hap(N_hap).velocity = [];

Ue(N_ue).idx = [];
Ue(N_ue).pos = [];
Ue(N_ue).velocity = [];
Ue(N_ue).signal = [];

% HAP init
for i = 1:N_hap
    Hap(i).idx = i - 1;
    Hap(i).radius = 15 + (210 * rand(1));
    Hap(i).hoRate = rand;
    Hap(i).swing = randi([-5 5]);
    Hap(i).pos = [randi(210*[-10 10]) ; randi(210*[-10 10])];
    Hap(i).velocity = 100;

    %hap(i).zone_radius = hap(i).radius;
end
zone_radius = [Hap.radius];
hoRate = [Hap.hoRate];
swing = [Hap.swing];
hap_pos = [Hap.pos];
hap_velocity = [Hap.velocity];

% UE init
for i = 1:N_ue
    Ue(i).idx = i - 1;
    Ue(i).pos = [randi(210*[-10 10]) ; randi(210*[-10 10])];
    Ue(i).velocity = 30; %km/h
end
ue_pos = [Ue.pos];
ue_velocity = [Ue.velocity];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SETTING UP ENVIRONMENT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Add mobility to environment and get position matrix of HAPS & UE
[hap_positionData, ue_positionData] = add_mobility(Hap, Ue, totalTime, dt, 'hour', 'n');

% Pass Channel Model and get RSRP values experienced by UEs at eachg time step
RSRP = ch2rsrp(hap_positionData, ue_positionData, "urban");

[scaledRSRP,exit_mean,enter_mean] = add_swing2(hap_positionData, ue_positionData, RSRP, 99452);

fin_RSRP=RSRP;
fin_scaled_RSRP=scaledRSRP;
connection = exit_mean + enter_mean
%%%%%%%%%%%%%%%%%%%%%%%%%%%

RSRP(RSRP < -120) = -inf;
scaledRSRP(scaledRSRP < -120) = -inf;

HandoverFree = ones(size(RSRP, 1), size(RSRP, 2), size(RSRP, 3));
[~,k] = handover_proc(RSRP, -100);
[~,m] = handover_proc(scaledRSRP, -100);
cnt(i)=k;
cnt_sw(i)=m;

max(max(max(RSRP)))
max(max(max(scaledRSRP)))
no_swing=mean(cnt)
w_swing=mean(cnt_sw)

% Find indices where RSRP values are finite
finiteInd = isfinite(RSRP);
% Extract the finite RSRP values
finiteRSRP = RSRP(finiteInd);
% Calculate the standard deviation
stdRSRP = std(finiteRSRP);
% Find indices where RSRP values are finite
finiteInd = isfinite(scaledRSRP);
% Extract the finite RSRP values
finiteRSRP = scaledRSRP(finiteInd);
% Calculate the standard deviation
stdScaled = std(finiteRSRP);
%%%%%%%%%%%%%%%%%%%%%%%%%




%% OPTIMIZATION

valid_RSRP_values = RSRP(RSRP ~= -inf);
avg_RSRP = mean(valid_RSRP_values);

handover_count = sum(cnt_sw);
hoRate = handover_count/totalTimeSteps;





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% VISUALS

% Plotting RSRP for a single UE (e.g., 1st UE)
ue_index = randi([1 N_ue]);
figure;
stem(squeeze(max(RSRP(:,ue_index,:))));
hold on;
stem(squeeze(max(scaledRSRP(:,ue_index,:))));
legend('RSRP','scaledRSRP');
title('RSRP for Single UE over Time');
xlabel('Time Step');
ylabel('RSRP (dBm)');


% Initialize a matrix to store the mean RSRP values for each HAP at each time step
% Dimensions: HAPs x Time steps
mean_RSRP_over_time = zeros(N_hap, totalTimeSteps);

% Loop to calculate the mean RSRP for each HAP at each time step
for t = 1:totalTimeSteps
    for i = 1:N_hap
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
for i = 1:N_hap
    stem(1:totalTimeSteps, mean_RSRP_over_time(i, :));
end
hold off;

title('Mean RSRP over Time for Each HAP');
xlabel('Time Step');
ylabel('Mean RSRP (dBm)');
legend(arrayfun(@(x) sprintf('HAP %d', x), 1:N_hap, 'UniformOutput', false));
ylim([-120 -80])






