function [handover_connections, cnt, discnt,scaled_RSRP]= handover_proc(RSRP, threshold, swing_angle_mat, distance_mat, zone_radius)

    N_hap = size(RSRP, 1);
    N_ue = size(RSRP, 2);
    totalTime = size(RSRP, 3);
    coverage_radius = 200000;  % 200 km in meters
    cnt=0; discnt=0;



    if nargin > 2
        % Initialize scaled_RSRP
        scaled_RSRP = -inf * ones(size(RSRP));
    
        % Create boolean matrices for zone entry and exit conditions
        in_zone = distance_mat <= zone_radius;
        enter_condition = in_zone & circshift(~in_zone, [0, 0, 1]);
        exit_condition = ~in_zone & circshift(in_zone, [0, 0, 1]);
    
        % Count enters and exits for each HAP and UE
        enter_count = sum(enter_condition, 3);
        exit_count = sum(exit_condition, 3);
    
        % Calculate means
        enter_mean = mean(enter_count(:));
        exit_mean = mean(exit_count(:));
        discnt = sum(exit_count(:));
    
        % Update scaled_RSRP where distance is within zone_radius
        scaled_RSRP(in_zone) = RSRP(in_zone);

    else
        fprintf('nargin < 2 : swing_angle_mat = 0, distance_mat = None, zone_radius = coverage_radius are set to default\n');
        scaled_RSRP = RSRP;
        zone_radius = coverage_radius;
        distance_mat = zeros(N_hap, N_ue, totalTime);
    end


    % Initialize connections based on max RSRP
    handover_connections = zeros(N_ue, totalTime);
    handover_connections(:, 1) = findMaxRSRP_HAP(RSRP(:,:,1));

    
    % Iterate through time steps
    for t = 2:totalTime
        handover_connections(:, t) = handover_connections(:, t - 1); % Copy previous connections
        for j = 1:N_ue
            currentHap = handover_connections(j, t);
                if (-120 < scaled_RSRP(currentHap, j, t)) && (scaled_RSRP(currentHap, j, t) < threshold)
                    if ~(coverage_radius<distance_mat(currentHap, j, t) && distance_mat(currentHap, j, t)<zone_radius)
                        % Find new HAP with max RSRP excluding currentHap
                        RSRP_exceptCurrent = scaled_RSRP(:, j, t);
                        RSRP_exceptCurrent(currentHap) = -Inf;
                        [~, newHap] = max(RSRP_exceptCurrent);
                        
                        % Update connection
                        handover_connections(j, t) = newHap;
                        
                        % Print handover information
                        if t ~= 2
                         cnt=cnt+1;
                         %fprintf('Handover occurred for UE %d at time %d: from HAP %d to HAP %d\n', j, t, currentHap, newHap);         
                        end
                    end
                end

                if(nargin <= 2 && -120 > scaled_RSRP(currentHap, j, t) && -120 < scaled_RSRP(currentHap, j, t-1))
                    discnt=discnt+1;
                end
         end
    end
    fprintf('Total Handover = %d\n', cnt);
end

function maxRSRP_HAP = findMaxRSRP_HAP(RSRP_t)
    [~, maxRSRP_HAP] = max(RSRP_t, [], 1);
end








