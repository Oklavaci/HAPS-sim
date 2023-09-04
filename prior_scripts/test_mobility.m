function positionData = add_mobility(numObjects, velocity, totalTime, dt)
    % Initialize positions and directions
    positions = rand(numObjects, 2) * 100; % Initial positions (x, y) in a 100x100 grid
    speeds = repmat(velocity, numObjects, 1); % Constant speed for all objects
    directions = rand(numObjects, 1) * 2 * pi; % Random directions in radians

    % Position data for each object at each time step
    positionData = zeros(numObjects, 2, totalTime/dt + 1);
    positionData(:, :, 1) = positions;

    for t = 1:totalTime/dt
        for i = 1:numObjects
            % Calculate new positions based on constant speed and direction
            dx = speeds(i) * cos(directions(i)) * dt;
            dy = speeds(i) * sin(directions(i)) * dt;
            positions(i, :) = positions(i, :) + [dx, dy];
        end
        % Store the positions for this time step
        positionData(:, :, t + 1) = positions;
    end
end
