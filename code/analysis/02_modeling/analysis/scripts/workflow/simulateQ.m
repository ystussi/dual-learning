function [sim_results, sim_fitCheck] = simulateQ(sim_x, param, data, mdl, checkFit, draw_plot)
%% -------------------------------------------------------SIMULATE Q MODELS

%--------------------------------------------------------------------------
% INPUTS:
%   sim_x   - sampled parameter values
%   param   - parameter vectors
%   data    - all participants data
%   mdl     - model to simulate
%             + Q_std         - standard Q learning model with 1 learning 
%                               rate (lr)
%             + Q_std_cp      - standard Q learning model with 1 learning 
%                               rate (lr) + choice perseveration (choice
%                               trace accumulation [tau] + choice trace
%                               decision bias [phi])
%             + Q_std_asym    - standard Q-learning model with differential
%                               learning rate for positive and negative 
%                               prediction errors (±PE)
%             + Q_std_asym_cp - standard Q learning model with differential
%                               learning rates for positive and negative 
%                               prediction erros (±PE)+choice perseveration 
%                               (choice trace accumulation [tau] + choice
%                               trace decision bias [phi])
%   d_plot  - plot model predictions [0 = no, 1 = yes]
%--------------------------------------------------------------------------
% OUTPUT:
%   sim_results - structure with fields for each model with the model 
%                 predictions for each participant
%--------------------------------------------------------------------------

%% ---------------------------------------------------------INPUT ARGUMENTS
if nargin < 6
    draw_plot = [0, 0];
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
% add parameter structure to data to pass to other functions
for s = 1:length(data)
    data(s).param = param;
end
% model discount factor & choice trace accumulation rate
model_y = 0; model_tau = 0;
for i = 1:length(data(1).param)
    if strcmp(data(1).param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(data(1).param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    end
end
%--------------------------------------------------------------------------


%% -------------------------------------------------------SIMULATION MODELS
% MODEL PARAMETERS
if model_y == 1 % if discount factor is modeled
    switch mdl
        case 'Q_std'
            p     = [1, 2, 3];
            sim_p = [1:2, 5];
        case 'Q_std_cp'
            if model_tau == 1
                p     = [1, 2, 3, 4, 5];
                sim_p = [1:2, 5:size(sim_x,2)];
            else
                p     = [1, 2, 3, 5];
                sim_p = [1:2, 5, size(sim_x,2)];
            end
        case 'Q_std_asym'
            p     = [1, 2, 2, 3];
            sim_p = [1, 3:5];
        case 'Q_std_asym_cp'
            if model_tau == 1
                p     = [1, 2, 2, 3, 4, 5];
                sim_p = [1, 3:size(sim_x,2)];
            else
                p     = [1, 2, 2, 3, 5];
                sim_p = [1, 3:5, size(sim_x,2)];
            end
    end
else % discount factor = 1
    switch mdl
        case 'Q_std'
            p     = [1, 2];
            sim_p = 1:2;
        case 'Q_std_cp'
            if model_tau == 1
                p     = [1, 2, 4, 5];
                sim_p = [1:2, 6:size(sim_x,2)];
            else
                p     = [1, 2, 5];
                sim_p = [1:2, 6:size(sim_x,2)];
            end
        case 'Q_std_asym'
            p     = [1, 2, 2];
            sim_p = [1, 3:4];
        case 'Q_std_asym_cp'
            if model_tau == 1
                p     = [1, 2, 2, 4, 5];
                sim_p = [1, 3:4, 6:size(sim_x,2)];
            else
                p     = [1, 2, 2, 5];
                sim_p = [1, 3:4, size(sim_x,2)];
            end
    end
end

% FUNCTION
f = str2func(['lik', char(mdl)]);
%--------------------------------------------------------------------------


%% ------------------------------------------SIMULATE MODELS BY PARTICIPANT
for s = 1:length(data)
    
    % SIMULATION MODE
    data(s).stage1_choice = [];
    data(s).stage2_choice = [];
    
    % RUN SIMULATION
    [~, sim_results(s)] = f(sim_x(s,sim_p), data(s), draw_plot(2));
    
end
%--------------------------------------------------------------------------


%% ----------------------------------------------RECOVER SAMPLED PARAMETERS
if checkFit == 1
    % RANDOM INITIALIZATIONS
    nstarts = 5;
    
    %% SANITY CHECK
    for s = 1:length(data)
        
        % ESTIMATE PARAMETERS
        sim_results(s).out_data.param = param;
        sim_fitCheck(s) = mfit_optimize(f, param(p), sim_results(s).out_data, nstarts);
        sim_results(s).rec_param = sim_fitCheck.x;
        
    end
end
%--------------------------------------------------------------------------
end