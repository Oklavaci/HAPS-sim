function [AvgRSRP, AvgHandover, Avgdiscnt] = simul(zone_radius)
    
    N_hap = 15;
    N_ue = 2000;
    totalTime = 4; % h,min,sec indicate it when necessary in below functions
    dt = 0.2; % time step
    totalTimeSteps = totalTime/dt;
    
    % Pre-allocate space for the structure for efficiency
    Hap(N_hap).idx = [];
    Hap(N_hap).velocity = [];
    
    Ue(N_ue).idx = [];
    Ue(N_ue).velocity = [];
    
    % HAP init
    for i = 1:N_hap
        Hap(i).idx = i - 1;
        Hap(i).velocity = 100;
    end
    
    % UE init
    for i = 1:N_ue
        Ue(i).idx = i - 1;
        Ue(i).velocity = 30; %km/h
    end

    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % SETTING UP ENVIRONMENT
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % Add mobility to environment and get position matrix of HAPS & UE
    [hap_positionData, ue_positionData] = add_mobility(Hap, Ue, totalTime, dt, 'hour', 'n');
 
    % Pass Channel Model and get RSRP values experienced by UEs at eachg time step
    RSRP = ch2rsrp(hap_positionData, ue_positionData, "urban");

    %[~, nsw_cnt, nsw_discnt] = handover_proc(RSRP, -100);

    % Add swing movement to HAPS and get distance matrix od UEs to relative HAPS due to swing
    [distance_mat, swing_angle_mat, hap_positionData] = add_swing(hap_positionData, ue_positionData);
    
    RSRP = ch2rsrp(hap_positionData, ue_positionData, "urban");
    %% HANDOVER PROCESS

    [~, sw_cnt, sw_discnt] = handover_proc(RSRP, -100, swing_angle_mat, distance_mat, zone_radius);
    
    %% OPTIMIZATION SETTING
    valid_RSRP_values = RSRP(RSRP ~= -inf);
    AvgRSRP = mean(valid_RSRP_values);
    
    handover_count = sum(sw_cnt);
    AvgHandover = handover_count/totalTimeSteps;
    Avgdiscnt = sw_discnt/totalTimeSteps;

    fprintf('zone_radius: %f meters\n', zone_radius);
    fprintf('avg handover: %f \n', AvgHandover);
    fprintf('avg rsrp: %f \n', AvgRSRP);
    fprintf('number of disconnection per timestep: %f \n', Avgdiscnt);
        
    
    swing = mean(mean(swing_angle_mat));
end