% Spare Parts Optimization: Marginal Allocation and Dynamic Programming
% This script compares the marginal allocation method and dynamic programming
% for optimizing spare parts inventory within budgets from $0 to $500.

% Clear workspace and command window
clear;
clc;

%% Input Data for All LRUs

lambdavec = [0.0571, 0.0435, 0.0478, 0.0599, 0.0288, 0.0533, 0.0618, 0.0403, 0.0158];
Tvec = [6, 8, 14, 25, 13, 19, 36, 8, 14];
cvec = [13, 14, 21, 20, 12, 51, 85, 33, 24];

num_LRUs = length(lambdavec);
mu_vec = lambdavec .* Tvec; % Expected number of units in repair for each LRU

%% Part 1: Marginal Allocation Method

% Marginal Allocation Code (Unchanged)

% Maximum s to consider for each LRU
max_s_vec = 50 * ones(1, num_LRUs); % Adjust as necessary

% Precompute EBO(s) for each LRU
EBO_matrix = cell(num_LRUs,1);
for j = 1:num_LRUs
    mu_j = mu_vec(j);
    s_max = max_s_vec(j);
    
    % Compute EBO(s) using recursive method
    % Compute R(s)
    R_values = zeros(s_max+1,1);
    for s = 0:s_max
        R_values(s+1) = 1 - poisscdf(s, mu_j);
    end
    % EBO(0) = mu_j
    EBO_values = zeros(s_max+1,1);
    EBO_values(1) = mu_j;
    for s = 1:s_max
        EBO_values(s+1) = EBO_values(s) - R_values(s);
    end
    EBO_matrix{j} = EBO_values;
end

% Marginal Allocation
C_budget = 500; % Total budget

s_vec = zeros(1, num_LRUs); % Initial spare allocation
total_cost = 0;
% Initial total EBO is sum of EBO(s=0)
total_EBO = sum(mu_vec); % Since EBO(0) = mu_j for each LRU

% Initialize arrays to store EBO vs. cost data
cost_history = [];
EBO_history = [];

% While budget is not exhausted
while true
    % Compute marginal benefits per unit cost for adding one spare to each LRU
    delta_EBO_per_cost = -inf(1, num_LRUs); % Initialize with -inf
    for j = 1:num_LRUs
        s_j = s_vec(j);
        c_j = cvec(j);
        EBO_j = EBO_matrix{j};
        
        % Check if we can add one more spare to LRU j within budget
        if s_j + 1 <= max_s_vec(j) && total_cost + c_j <= C_budget
            % Compute delta EBO for adding one more spare
            delta_EBO = EBO_j(s_j + 1) - EBO_j(s_j + 2); % EBO(s_j) - EBO(s_j + 1)
            delta_EBO_per_cost(j) = delta_EBO / c_j;
        end
    end
    % Find the LRU with the maximum marginal benefit per unit cost
    [max_benefit, j_star] = max(delta_EBO_per_cost);
    
    % Check if we can add one more spare to LRU j_star without exceeding budget
    if max_benefit > 0
        c_j_star = cvec(j_star);
        s_vec(j_star) = s_vec(j_star) + 1;
        total_cost = total_cost + c_j_star;
        % Update total EBO
        total_EBO = total_EBO - (EBO_matrix{j_star}(s_vec(j_star)) - EBO_matrix{j_star}(s_vec(j_star)+1));
        % Record cost and EBO
        cost_history(end+1) = total_cost;
        EBO_history(end+1) = total_EBO;
    else
        % No further allocation with positive marginal benefit per unit cost
        break;
    end
end

% Final Cost and Remaining Budget
fprintf('Marginal Allocation Final Cost: $%.2f\n', total_cost);
fprintf('Remaining Budget: $%.2f\n', C_budget - total_cost);

%% Part 2: Dynamic Programming Method

% Total budgets ranging from 0 to 500
C_budget_values = 0:500;
max_budget = max(C_budget_values);

% Value function V(j, R+1): rows for stages (LRUs), columns for budgets (0 to max_budget)
V = inf(num_LRUs + 1, max_budget + 1);  % Initialize with infinity

% Terminal stage: V(num_LRUs + 1, :) = 0 for all budgets
V(num_LRUs + 1, :) = 0;

% Policy matrix to store optimal s_j for each stage and budget
policy = zeros(num_LRUs, max_budget + 1);

% Dynamic Programming Recursion

% For stages j = num_LRUs down to 1
for j = num_LRUs:-1:1
    c_j = cvec(j);
    EBO_j = EBO_matrix{j};
    max_s_j = length(EBO_j) - 1;
    
    % For each possible remaining budget R_j
    for R_j = 0:max_budget
        min_total_EBO = inf;
        optimal_s_j = 0;
        
        % Maximum feasible s_j for current budget
        s_j_max_feasible = min(floor(R_j / c_j), max_s_j);
        
        % For s_j = 0 to s_j_max_feasible
        for s_j = 0:s_j_max_feasible
            cost_s_j = c_j * s_j;
            R_next = R_j - cost_s_j;
            EBO_s_j = EBO_j(s_j + 1);  % Adjust index for MATLAB (s_j from 0)
            
            % Total EBO including future stages
            total_EBO = EBO_s_j + V(j + 1, R_next + 1);
            
            % Update minimum total EBO and optimal s_j
            if total_EBO < min_total_EBO
                min_total_EBO = total_EBO;
                optimal_s_j = s_j;
            end
        end
        
        % Store the minimum total EBO and optimal s_j
        V(j, R_j + 1) = min_total_EBO;
        policy(j, R_j + 1) = optimal_s_j;
    end
end

% Extract Total EBO for budgets from 0 to 500
DP_EBO = V(1, :); % Total EBO for budgets 0 to 500
DP_Cost = 0:max_budget;

%% Part 3: Comparing the Methods

% Plotting EBO vs. Cost for both methods

figure;
plot(DP_Cost, DP_EBO, 'b-', 'LineWidth', 2);
hold on;
plot(cost_history, EBO_history, 'r--', 'LineWidth', 2);
xlabel('Total Cost ($)');
ylabel('Total Expected Backorders');
title('EBO vs. Cost - Dynamic Programming vs. Marginal Allocation');
legend('Dynamic Programming', 'Marginal Allocation');
grid on;

% Set x-axis limits
xlim([0, 500]);

% Set y-axis limits to encompass both curves
min_EBO = min([DP_EBO, EBO_history]);
max_EBO = max([DP_EBO, EBO_history]);
ylim([min_EBO, max_EBO]);

%% Display Final Allocations

% Marginal Allocation Final Spare Quantities
fprintf('\nMarginal Allocation Final Spare Quantities:\n');
for j = 1:num_LRUs
    fprintf('LRU%d: %d units\n', j, s_vec(j));
end

% Dynamic Programming Final Spare Quantities for C_budget = 500
C_budget_DP = 500;
R_j = C_budget_DP;
DP_s_vec = zeros(1, num_LRUs);
for j = 1:num_LRUs
    s_j = policy(j, R_j + 1);
    DP_s_vec(j) = s_j;
    c_j = cvec(j);
    R_j = R_j - c_j * s_j;
end

fprintf('\nDynamic Programming Final Spare Quantities (Budget $500):\n');
for j = 1:num_LRUs
    fprintf('LRU%d: %d units\n', j, DP_s_vec(j));
end
