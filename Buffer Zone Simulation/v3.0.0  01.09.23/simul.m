function [AvgRSRP, AvgHandover, SwingAngle] = simul(hzone_radius)
    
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
    
    [scaledRSRP,exit_mean,enter_mean,SwingAngle] = add_swing2(hap_positionData, ue_positionData, RSRP, hzone_radius);
    
    fin_RSRP=RSRP;
    fin_scaled_RSRP=scaledRSRP;
    connection = exit_mean + enter_mean
    %%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    RSRP(RSRP < -120) = -inf;
    scaledRSRP(scaledRSRP < -120) = -inf;
    
    [~,k] = handover_proc(RSRP, -100);
    [~,m] = handover_proc(scaledRSRP, -100);
    cnt(i)=k;
    cnt_sw(i)=m;
    
    max(max(max(RSRP)))
    max(max(max(scaledRSRP)))
    no_swing=mean(cnt)
    w_swing=mean(cnt_sw)
    
    
    
    
    
    %% OPTIMIZATION
    valid_RSRP_values = RSRP(RSRP ~= -inf);
    AvgRSRP = mean(valid_RSRP_values);
    
    handover_count = sum(cnt_sw);
    AvgHandover = handover_count/totalTimeSteps;






%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
end