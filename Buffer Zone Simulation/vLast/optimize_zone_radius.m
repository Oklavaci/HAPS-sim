% Main optimization loop
function optimize_zone_radius()
    % Initial radius
    zone_radius = 220000;  % 200 km in meters
    swing = 5;

    % Learning rate for the gradient descent
    alpha = 100;  % Choose a suitable value
    % Iteration count
    iter = 0;
    % Tolerance level for performance metrics
    tolerance = 1e-4;  
    
    [AvgRSRP, AvgHandover, discnt] = simul(zone_radius);

    prev_obj=0;
    while (zone_radius > 200000 && zone_radius < 250000)
        % Run the optimization based on the SwingAngleMatrix generated in the previous run
        obj = objective_function(AvgRSRP, AvgHandover, discnt);
        sgn = sign(obj-prev_obj);
        prev_obj = obj;

        grad = gradient_objective_function(AvgHandover, discnt, swing, obj);


        
        zone_radius = zone_radius + sgn * alpha * grad;
        
        % Run your simulation with the new coverage_radius and get new SwingAngleMatrix
        [AvgRSRP, AvgHandover, discnt] = simul(zone_radius);

        % Check if metrics are within acceptable bounds
        if abs(grad) < tolerance
            break;
        end
        
        % Increase iteration
        iter = iter + 1;
        
        fprintf('Iteration %d: Objective = %f, Gradient = %f\n', iter, obj, grad);
    end
    
    fprintf('Optimized coverage_radius: %f meters\n', zone_radius);
end

% Your objective function combining the three metrics
function obj = objective_function(AvgRSRP, AvgHandover, discnt)
    % Combine the metrics into a single objective function.
    % These weights can be adjusted based on the importance of each metric.
    weight_RSRP = 0.1;
    weight_Handover = 0.7;
    weight_discnt = 0.2;
    
    obj = -weight_RSRP * AvgRSRP + weight_Handover * AvgHandover + weight_discnt * discnt;
end

% Gradient calculation for the objective function
function grad = gradient_objective_function(AvgHandover, discnt, swing, obj)
   

    grad = 0.01 * swing^2 - 0.01 * obj;

    % Placeholder gradient computation. Replace with the correct gradient computation
    % if you have the mathematical expression.

  
end
% optimal = 220km