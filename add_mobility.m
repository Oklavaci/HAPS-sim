function [Hap, Ue, hap_positionData, ue_positionData] = add_mobility_v2(Hap, Ue, totalTime, dt)

    numObjects = length([Hap.idx]); % number of HAPS
    N_ue = length([Ue.idx]); % number of U

    % Minimum HAP spacing radius in km
    minRadius = 4;
    % Initialize circular path parameters for HAPs
    hap_radius = 6000; % 6 km in meters
    hap_angular_velocity = 2 * pi / (3600 * 2); % Complete a circle in 2 hours
    
    % Center points for circular paths
    hap_center_positions = rand(numObjects, 2) * 2100; % Initialize center points randomly

    hap_speeds = repmat([Hap.velocity], numObjects, 1);
    hap_directions = rand(numObjects, 1) * 2 * pi;

    % Initialize positions and directions for UEs
    ue_positions = rand(N_ue, 2) * 2100;
    ue_speeds = repmat([Ue.velocity], N_ue, 1);
    ue_directions = rand(N_ue, 1) * 2 * pi;

    % Initialize position data for HAPs and UEs at each time step
    hap_positionData = zeros(numObjects, 2, totalTime/dt + 1);
    ue_positionData = zeros(N_ue, 2, totalTime/dt + 1);
    ue_positionData(:, :, 1) = ue_positions;

    for t = 1:totalTime/dt
        for i = 1:numObjects
            % Calculate new positions for HAPs based on circular path
            hap_directions(i) = hap_directions(i) + hap_angular_velocity * dt;
            dx_hap = hap_radius * cos(hap_directions(i));
            dy_hap = hap_radius * sin(hap_directions(i));
            hap_positions(i, :) = hap_center_positions(i, :) + [dx_hap, dy_hap];
        end

        % Check HAP spacing and adjust if necessary
        distanceMatrix = pdist2(hap_positions, hap_positions);
        for i = 1:numObjects
            for j = i+1:numObjects
                if distanceMatrix(i, j) < minRadius * 1000
                    directionToMove = atan2(hap_positions(j, 2) - hap_positions(i, 2), hap_positions(j, 1) - hap_positions(i, 1));
                    correctionDistance = (minRadius * 1000 - distanceMatrix(i, j)) / 2;
                    hap_positions(i, :) = hap_positions(i, :) - correctionDistance * [cos(directionToMove), sin(directionToMove)];
                    hap_positions(j, :) = hap_positions(j, :) + correctionDistance * [cos(directionToMove), sin(directionToMove)];
                end
            end
        end

        % Continue with UE mobility calculation
        for i = 1:N_ue
            % Calculate new positions for UEs
            dx_ue = ue_speeds(i) * cos(ue_directions(i)) * dt;
            dy_ue = ue_speeds(i) * sin(ue_directions(i)) * dt;
            ue_positions(i, :) = ue_positions(i, :) + [dx_ue, dy_ue];
        end

        % Store the positions for this time step
        hap_positionData(:, :, t + 1) = hap_positions;
        ue_positionData(:, :, t + 1) = ue_positions;
    end

        % At the end of the function, update the Hap and Ue structures with the new positions
    for i = 1:numObjects
        Hap(i).pos = hap_positions(i, :);
    end

    for i = 1:N_ue
        Ue(i).pos = ue_positions(i, :);
    end
end
