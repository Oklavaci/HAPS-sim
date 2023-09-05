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

N_hap = 15;
N_ue = 4000;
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

[distance_mat, swing_angle_mat, hap_positionData] = add_swing(hap_positionData, ue_positionData);

updated_RSRP = ch2rsrp(hap_positionData, ue_positionData, "urban");
%%%%%%%%%%%%%%%%%%%%%%%%%%%

%RSRP(RSRP < -120) = -inf;

zone_radius = 210000;

[~, nsw_cnt, nsw_discnt] = handover_proc(RSRP, -100);
[~, sw_cnt, sw_discnt] = handover_proc(updated_RSRP, -100, swing_angle_mat, distance_mat, zone_radius);

% threshold = -120;  % Replace with your actual threshold
% excess_indices_prev = find(RSRP < threshold);
% excess_indices_new = find(updated_RSRP < threshold);
% new_excess_indices = setdiff(excess_indices_new, excess_indices_prev);
% count_new_excess = numel(new_excess_indices);

max(max(max(RSRP)))
max(max(max(updated_RSRP)))

%%%%%%%%%%%%%%%%%%%%%%%%%




%% OPTIMIZATION

valid_RSRP_values = RSRP(RSRP ~= -inf);
avg_RSRP = mean(valid_RSRP_values);

handover_count = sum(sw_cnt);
AvgHandover = (handover_count/totalTimeSteps)/N_hap;


fprintf('zone_radius: %f meters\n', zone_radius);
fprintf('avg handover: %f \n', AvgHandover);
fprintf('avg rsrp: %f \n', avg_RSRP);
fprintf('number of disconnection: %f \n', sw_discnt);




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% VISUALS

% % Plotting RSRP for a single UE (e.g., 1st UE)
% ue_index = randi([1 N_ue]);
% figure;
% stem(squeeze(max(RSRP(:,ue_index,:))));
% legend('RSRP');
% title('RSRP for Single UE over Time');
% xlabel('Time Step');
% ylabel('RSRP (dBm)');
% 
% 
% % Initialize a matrix to store the mean RSRP values for each HAP at each time step
% % Dimensions: HAPs x Time steps
% mean_RSRP_over_time = zeros(N_hap, totalTimeSteps);
% 
% % Loop to calculate the mean RSRP for each HAP at each time step
% for t = 1:totalTimeSteps
%     for i = 1:N_hap
%         % Filtering out -inf (no coverage) before calculating the mean
%         valid_RSRP_values = RSRP(i, :, t);
%         valid_RSRP_values = valid_RSRP_values(valid_RSRP_values ~= -inf);
% 
%         if isempty(valid_RSRP_values)
%             mean_RSRP_over_time(i, t) = -inf;  % No coverage
%         else
%             mean_RSRP_over_time(i, t) = mean(valid_RSRP_values);
%         end
%     end
% end
% 
% % Stem plot of the mean RSRP values
% figure;
% hold on;
% for i = 1:N_hap
%     stem(1:totalTimeSteps, mean_RSRP_over_time(i, :));
% end
% hold off;
% 
% title('Mean RSRP over Time for Each HAP');
% xlabel('Time Step');
% ylabel('Mean RSRP (dBm)');
% legend(arrayfun(@(x) sprintf('HAP %d', x), 1:N_hap, 'UniformOutput', false));
% ylim([-120 -80])






