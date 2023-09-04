% Main optimization loop
function optimize_zone_radius()
    % Initial radius
    coverage_radius = 200000;  % 200 km in meters
    
    % Learning rate for the gradient descent
    alpha = 100;  % Choose a suitable value
    
    % Iteration count
    iter = 0;
    
    % Tolerance level for performance metrics
    tolerance = 1e-4;  
    
    while (coverage_radius >100000 && coverage_radius<300000)
        % Run your simulation with the current coverage_radius
        [AvgRSRP, AvgHandover, SwingAngle] = simul(coverage_radius);
        
        % Compute your objective function
        obj = objective_function(AvgRSRP, AvgHandover, SwingAngle);
        
        % Gradient of the objective function
        grad = gradient_objective_function(AvgRSRP, AvgHandover, SwingAngle);
        
        % Update coverage_radius
        coverage_radius = coverage_radius - alpha * grad;
        
        % Check if metrics are within acceptable bounds
        if abs(grad) < tolerance
            break;
        end
        
        % Increase iteration
        iter = iter + 1;
        
        fprintf('Iteration %d: Objective = %f, Gradient = %f\n', iter, obj, grad);
    end
    
    fprintf('Optimized coverage_radius: %f meters\n', coverage_radius);
end

% Your objective function combining the three metrics
function obj = objective_function(AvgRSRP, AvgHandover, SwingAngle)
    % Combine the metrics into a single objective function.
    % These weights can be adjusted based on the importance of each metric.
    weight_RSRP = 1.0;
    weight_Handover = 0.5;
    weight_SwingAngle = 0.2;
    
    obj = -weight_RSRP * AvgRSRP + weight_Handover * AvgHandover + weight_SwingAngle * SwingAngle;
end

% Gradient calculation for the objective function
function grad = gradient_objective_function(AvgRSRP, AvgHandover, SwingAngle)
    % Placeholder gradient computation. Replace with the correct gradient computation
    % if you have the mathematical expression.
    grad = -0.1 * AvgRSRP + 0.05 * AvgHandover + 0.02 * SwingAngle;
end
