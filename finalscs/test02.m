% elevation     coverage diameter(Km)       Max comm distance(Km)
% 0                     1056                        529
% 2                     702                         352
% 5                     420                         212
% 10                    336                         120
% 15                    160                         83
% 30                    30                          44

N_hap = 16;
N_ue = 400;
totalTime = 10; % seconds
dt = 1; % time step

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
    Ue(i).velocity = 60; %km/h
end
ue_pos = [Ue.pos];
ue_velocity = [Ue.velocity];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SETTING UP ENVIRONMENT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Add mobility to environment and get position matrix of HAPS & UE
[hap_positionData, ue_positionData] = add_mobility(Hap, Ue, totalTime, dt, 'hour', 'n');

% Pass Channel Model and get RSRP values experienced by UEs at eachg time step
RSRP = ch2rsrp(hap_positionData, ue_positionData);


handover_connections = deneme(RSRP, -15);



x = [1./hoRate; -swing];

CP = zeros(N_hap,1);
w = [0.33 0.33]; % row vec
max_iter = 20;  iter = 0;

CP = w*x; % 1 x n and  n x m = 1 x m (row vec)
%%%%%%%%%%%%%%%%%%%%%%%%%%





