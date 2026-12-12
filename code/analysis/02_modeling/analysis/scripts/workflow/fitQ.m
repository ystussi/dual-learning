function results = fitQ(param, data, mdl)
%% ------------------------------------------------------------FIT Q MODELS

%--------------------------------------------------------------------------
% INPUTS:
%   param   - parameter vectors
%   data    - all participants data
%   mdl     - model to fit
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
%--------------------------------------------------------------------------
% OUTPUT:
%   results - structure with fields for each model with the parameter 
%             estimates and latent variables for each participant
%--------------------------------------------------------------------------

%% --------------------------------------------------RANDOM INITIALIZATIONS
nstarts = 25;
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
% add parameter structure to the data to pass to other functions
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


%% --------------------------------------------------------------FIT MODELS
% MODEL PARAMETERS
if model_y == 1
    switch mdl
        case 'Q_std'
            p = [1, 2, 3];
        case 'Q_std_cp'
            if model_tau == 1
                p = [1, 2, 3, 4, 5];
            else
                p = [1, 2, 3, 5];
            end
        case 'Q_std_asym'
            p = [1, 2, 2, 3];
        case 'Q_std_asym_cp'
            if model_tau == 1
                p = [1, 2, 2, 3, 4, 5];
            else
                p = [1, 2, 2, 3, 5];
            end
    end
else
    switch mdl
        case 'Q_std'
            p = [1, 2];
        case 'Q_std_cp'
            if model_tau == 1
                p = [1, 2, 4, 5];
            else
                p = [1, 2, 5];
            end
        case 'Q_std_asym'
            p = [1, 2, 2];
        case 'Q_std_asym_cp'
            if model_tau == 1
                p = [1, 2, 2, 4, 5];
            else
                p = [1, 2, 2, 5];
            end
    end
end

% FUNCTION
f = str2func(['lik', char(mdl)]);
%--------------------------------------------------------------------------


%% ---------------------------------------------------ESTIMATING PARAMETERS
results = mfit_optimize(f, param(p), data, nstarts);
%--------------------------------------------------------------------------


%% -------------------------------------------------------COMPUTE AIC & BIC
% compute number of choices per participant
n_choices = nan(length(data),1);

for s = 1:length(data)

    n_choices(s) = ...
        sum(~isnan(data(s).stage1_choice)) + ...
        sum(~isnan(data(s).stage2_choice));

end

% loglikelihood (LL)
results.aic_ll = results.aic; % AIC
%results.bic_ll = results.bic; % BIC
results.bic_ll = results.K.*log(n_choices(:)) - 2*results.loglik(:); % BIC

% log posterior probability (LPP)
results.aic_lpp = results.K*2 - 2*results.logpost; % AIC
%results.bic_lpp = results.K*log(length(data(1).trial)) - 2*results.logpost; % BIC
results.bic_lpp = results.K.*log(n_choices(:)) - 2*results.logpost(:); % BIC
%--------------------------------------------------------------------------
end