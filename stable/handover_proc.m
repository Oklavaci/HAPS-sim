function [handover_connections, cnt]= handover_proc(RSRP, threshold, HandoverFree)
    if nargin < 2
        HandoverFree = ones(size(RSRP, 1), size(RSRP, 2), size(RSRP, 3));
    end
    cnt=0;
    numHap = size(RSRP, 1);
    numUe = size(RSRP, 2);
    totalTime = size(RSRP, 3);
    
    % Initialize connections based on max RSRP
    handover_connections = zeros(numUe, totalTime);
    handover_connections(:, 1) = findMaxRSRP_HAP(RSRP(:,:,1));

    

    % Iterate through time steps
    for t = 2:totalTime
        handover_connections(:, t) = handover_connections(:, t - 1); % Copy previous connections
        for j = 1:numUe
            currentHap = handover_connections(j, t);
                if (-120 < RSRP(currentHap, j, t)) && (RSRP(currentHap, j, t) < threshold)
                    % Find new HAP with max RSRP excluding currentHap
                    RSRP_exceptCurrent = RSRP(:, j, t);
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
    end
    fprintf('Total Handover = %d\n', cnt);
end

function maxRSRP_HAP = findMaxRSRP_HAP(RSRP_t)
    [~, maxRSRP_HAP] = max(RSRP_t, [], 1);
end
