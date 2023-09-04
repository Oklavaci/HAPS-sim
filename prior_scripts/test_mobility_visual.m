function add_mobility_visual(numObjects, velocity, totalTime, dt)

    % Initialize positions and directions
    positions = rand(numObjects, 2) * 2100; % Initial positions (x, y) in a 100x100 grid
    speeds = repmat(velocity, numObjects, 1); % Constant speed for all objects
    directions = rand(numObjects, 1) * 2 * pi; % Random directions in radians

    % Create figure and slider
    figure;
    hSlider = uicontrol('Style', 'slider', 'Min', 0, 'Max', totalTime, 'Value', 0, ...
                        'Units', 'normalized', 'Position', [0.1 0.01 0.8 0.05], ...
                        'Callback', @(src, event) updatePlot(src, positions, speeds, directions, dt));
    hPlot = plot(positions(:, 1), positions(:, 2), 'o');
    axis([0 2100 0 2100]);
    grid on;
    title('Object Positions');
    xlabel('X');
    ylabel('Y');

    % Callback function to update the plot
    function updatePlot(slider, initialPositions, speeds, directions, dt)
        time = slider.Value;
        newPositions = initialPositions;
        for i = 1:numObjects
            % Calculate new positions based on constant speed and direction
            dx = speeds(i) * cos(directions(i)) * time;
            dy = speeds(i) * sin(directions(i)) * time;
            newPositions(i, :) = initialPositions(i, :) + [dx, dy];
        end
        % Update plot
        plot(newPositions(:, 1), newPositions(:, 2), 'o');
        axis([0 2100 0 2100]);
        grid on;
    end
end
