function hp_param = prior_hyperparam(param, data, mean_val)
%% --------------------COMPUTE DISTRIBUTION HYPERPARAMETERS FOR SIMULATIONS

%--------------------------------------------------------------------------
% INPUTS:
%   param      - parameter structure
%   data       - data with means and standard deviations of estimated
%                parameters
%   mean_val   - value to use as mean to sample parameters ['mean' = mean,
%                'low' = quartile_25, 'high' = quartile_75]
%
% OUTPUT:
%   hyp_param  - prior parameter structure with updated hyperparameters
%--------------------------------------------------------------------------


%% ---------------------------------------------------------INPUT ARGUMENTS
if nargin < 3 || isempty(mean_val)
    mean_val = 'mean';
end
%--------------------------------------------------------------------------


%% ------------------------------------------------PREPARE OUTPUT STRUCTURE
hp_param = param;
%--------------------------------------------------------------------------


%% -------------------------------------------------------MODEL INFORMATION
% models
models = unique(data.model);
n_mdl = numel(models);
%--------------------------------------------------------------------------


%% --------------------------COMPUTE HYPERPARAMETERS BASED ON MEANS AND SDs
for i_mdl = 1:n_mdl

    % MODEL
    mdl = models{i_mdl};
    % filter model data
    data_mdl = data(strcmp(data.model, mdl),:);

    % HYPERPARAMETERS
    % parameters within model
    mdl_param = unique(data_mdl.param);
    n_params = numel(mdl_param);

    % compute hp for all parameters
    for i_param = 1:n_params

        % parameter
        p = mdl_param{i_param};

        % extract mean and sd
        switch mean_val
            case 'mean'
                p_mean = data_mdl.mean(strcmp(data_mdl.param, p),:);
            case 'low'
                p_mean = data_mdl.quantile_25(strcmp(data_mdl.param, p),:);
            case 'high'
                p_mean = data_mdl.quantile_75(strcmp(data_mdl.param, p),:);
        end
        p_sd = data_mdl.sd(strcmp(data_mdl.param, p),:);

        % compute hyperparameters
        switch p
            case 'beta' % inverse temperature
                % gamma distribution
                hp1 = (p_mean/p_sd)^2;
                hp2 = p_sd^2/p_mean;

                % index
                idx = strcmp({hp_param.(mdl).name}, 'inverse temperature');

            case 'phi' % choice trace decision bias
                % normal distribution
                hp1 = p_mean;
                hp2 = p_sd;

                % index
                idx = strcmp({hp_param.(mdl).name}, 'choice trace decision bias');

            otherwise
                % beta distribution
                hp1 = ((1-p_mean)/p_sd^2 - 1/p_mean)*p_mean^2;
                hp2 = hp1*(1/p_mean - 1);

                % index
                switch p
                    case 'y' % discount factor
                        idx = strcmp({hp_param.(mdl).name}, 'discount factor');
                    case 'lr_npe' % inhibitory learning rate
                        idx = strcmp({hp_param.(mdl).name}, 'learning rate');
                        idx = find(idx, 1, 'last');
                    otherwise % single or excitatory learning rate
                        idx = strcmp({hp_param.(mdl).name}, 'learning rate');
                        idx = find(idx, 1, 'first');

                end
        end

        % update hyperparameters
        if any(idx)
            hp_param.(mdl)(idx).hp = [hp1, hp2];
        end
    end
end
%--------------------------------------------------------------------------
end