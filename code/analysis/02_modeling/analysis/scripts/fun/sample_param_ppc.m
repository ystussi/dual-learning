function sim_param = sample_param_ppc(data, param, model)
%% -----------------------SAMPLE PARAMETERS FOR POSTERIOR PREDICTIVE CHECKS

%--------------------------------------------------------------------------
% INPUTS:
%   data  - data for simulations
%   param - parameter vectors
%   mdl   - model to simulate
%
% OUTPUT:
%   sim_param - matrix of sampled parameters
%--------------------------------------------------------------------------


%% ------------------------------------------------------MODELED PARAMETERS
% model discount factor & choice trace accumulation rate
model_y = 0; model_tau = 0;
for i = 1:length(param)
    if strcmp(param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    end
end
%--------------------------------------------------------------------------

%% ----------------------SAMPLE ESTIMATED PARAMETERS AS A FUNCTION OF MODEL
switch model
    case 'Q_std'
        % inverse temperature + learning rate
        sim_param = [[data.Q_std_beta]', [data.Q_std_lr]', ...
            nan(size(data,1),1), nan(size(data,1),1)];
        % discount factor
        if model_y == 1
            sim_param = [sim_param, [data.Q_std_y]'];
        end
    case 'Q_std_asym'
        % inverse temperature + learning rates
        sim_param = [[data.Q_std_asym_beta]', nan(size(data,1),1), ...
            [data.Q_std_asym_lr_ppe]', [data.Q_std_asym_lr_npe]'];
        % discount factor
        if model_y == 1
            sim_param = [sim_param, [data.Q_std_asym_y]'];
        end
    case 'Q_std_cp'
        % inverse temperature + learning rate
        sim_param = [[data.Q_std_cp_beta]', [data.Q_std_cp_lr]', ...
            nan(size(data,1),1), nan(size(data,1),1)];
        % discount factor
        if model_y == 1
            sim_param = [sim_param, [data.Q_std_cp_y]'];
        end
        % choice trace accumulation
        if model_tau == 1
            sim_param = [sim_param, [data.Q_std_cp_tau]'];
        end
        % choice trace decision bias
        sim_param = [sim_param, [data.Q_std_cp_phi]'];
    case 'Q_std_asym_cp'
        % inverse temperature + learning rates
        sim_param = [[data.Q_std_asym_cp_beta]', nan(size(data,1),1), ...
            [data.Q_std_asym_cp_lr_ppe]', [data.Q_std_asym_cp_lr_npe]'];
        % discount factor
        if model_y == 1
            sim_param = [sim_param, [data.Q_std_asym_cp_y]'];
        end
        % choice trace accumulation
        if model_tau == 1
            sim_param = [sim_param, [data.Q_std_asym_cp_tau]'];
        end
        % choice trace decision bias
        sim_param = [sim_param, [data.Q_std_asym_cp_phi]'];
end
%--------------------------------------------------------------------------
end