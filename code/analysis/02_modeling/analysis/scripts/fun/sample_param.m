function sim_param = sample_param(param, n, empirical_prior, mdl, asym_lr, asym_phi)
%% ---------------------------------------SAMPLE PARAMETERS FOR SIMULATIONS

%--------------------------------------------------------------------------
% INPUTS:
%   param            - parameter vectors
%   n                - number of values to sample for each parameter
%   empirical_priors - use of empirical priors to sample parameters
%                      [0 = no, 1 = yes]
%   mdl              - model from which empirical priors are derived
%   asym_lr          - sample asymmetric learning rates [0 = no, 1 = yes]
%   asym_phi         - sample positively-centered choice trace bias [0 = no, 1 = yes]
% 
% OUTPUT:
%   sim_param        - matrix of sampled parameters
%--------------------------------------------------------------------------


%% ---------------------------------------------------------INPUT ARGUMENTS
if nargin < 3 || isempty(empirical_prior)
    empirical_prior = [];
end

if nargin < 4 || isempty(mdl) && ~isempty(empirical_prior)
    models = fieldnames(empirical_prior);
    mdl = models{end}; % use model with maximal parameters by default
end

if nargin < 5 || isempty(asym_lr)
    asym_lr = 0;
end

if nargin < 6 || isempty(asym_phi)
    asym_phi = 0;
end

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


%% --------------------------------------------------------EMPIRICAL PRIORS
% empirical priors from selected model
if ~isempty(empirical_prior)
    emp_prior = empirical_prior.(mdl);
else
    emp_prior = [];
end
%--------------------------------------------------------------------------

%% -------------------------------------------------------SAMPLE PARAMETERS
if ~isempty(emp_prior)
    % inverse temperature (beta)
    beta = random('Gamma', emp_prior(1).hp(1), emp_prior(1).hp(2), n, 1);
    beta = min(beta, param(1).ub); % sampled beta within upper bound
    % learning rate (lr/alpha) + discount factor (y) + choice perseveration
    % parameters (tau +phi)
    switch mdl
        case 'Q_std'
            lr = random('Beta', emp_prior(2).hp(1), emp_prior(2).hp(2), n, 1); % single learning rate
            lr_PPE = random('Beta', empirical_prior.Q_std_asym(2).hp(1), empirical_prior.Q_std_asym(2).hp(2), n, 1); % learning rate for positive prediction errors
            lr_NPE = random('Beta', empirical_prior.Q_std_asym(3).hp(1), empirical_prior.Q_std_asym(3).hp(2), n, 1); % learning rate for negative prediction errors
            if model_y == 1
                y = random('Beta', emp_prior(3).hp(1), emp_prior(3).hp(2), n, 1); % discount factor
            end
            if model_tau == 1
                tau = random('Beta', empirical_prior.Q_std_cp(end-1).hp(1), empirical_prior.Q_std_cp(end-1).hp(2), n, 1); % choice trace accumulation rate
            end
            phi = random('Normal', empirical_prior.Q_std_cp(end).hp(1), empirical_prior.Q_std_cp(end).hp(2), n, 1); % choice trace decision bias
        case 'Q_std_cp'
            lr = random('Beta', emp_prior(2).hp(1), emp_prior(2).hp(2), n, 1); % single learning rate
            lr_PPE = random('Beta', empirical_prior.Q_std_asym(2).hp(1), empirical_prior.Q_std_asym(2).hp(2), n, 1); % learning rate for positive prediction errors
            lr_NPE = random('Beta', empirical_prior.Q_std_asym(3).hp(1), empirical_prior.Q_std_asym(3).hp(2), n, 1); % learning rate for negative prediction errors
            if model_y == 1
                y = random('Beta', emp_prior(3).hp(1), emp_prior(3).hp(2), n, 1); % discount factor
            end
            if model_tau == 1
                tau = random('Beta', emp_prior(end-1).hp(1), emp_prior(end-1).hp(2), n, 1); % choice trace accumulation rate
            end
            phi = random('Normal', emp_prior(end).hp(1), emp_prior(end).hp(2), n, 1); % choice trace decision bias
        case 'Q_std_asym'
            lr = random('Beta', empirical_prior.Q_std(2).hp(1), empirical_prior.Q_std(2).hp(2), n, 1); % single learning rate
            lr_PPE = random('Beta', emp_prior(2).hp(1), emp_prior(2).hp(2), n, 1); % learning rate for positive prediction errors
            lr_NPE = random('Beta', emp_prior(3).hp(1), emp_prior(3).hp(2), n, 1); % learning rate for negative prediction errors
            if model_y == 1
                y = random('Beta', emp_prior(4).hp(1), emp_prior(4).hp(2), n, 1); % discount factor
            end
            if model_tau == 1
                tau = random('Beta', empirical_prior.Q_std_asym_cp(end-1).hp(1), empirical_prior.Q_std_cp(end-1).hp(2), n, 1); % choice trace accumulation rate
            end
            phi = random('Normal', empirical_prior.Q_std_asym_cp(end).hp(1), empirical_prior.Q_std_cp(end).hp(2), n, 1); % choice trace decision bias
        case 'Q_std_asym_cp'
            lr = random('Beta', empirical_prior.Q_std_cp(2).hp(1), empirical_prior.Q_std_cp(2).hp(2), n, 1); % single learning rate
            lr_PPE = random('Beta', emp_prior(2).hp(1), emp_prior(2).hp(2), n, 1); % learning rate for positive prediction errors
            lr_NPE = random('Beta', emp_prior(3).hp(1), emp_prior(3).hp(2), n, 1); % learning rate for negative prediction errors
            if model_y == 1
                y = random('Beta', emp_prior(4).hp(1), emp_prior(4).hp(2), n, 1); % discount factor
            end
            if model_tau == 1
                tau = random('Beta', emp_prior(end-1).hp(1), emp_prior(end-1).hp(2), n, 1); % choice trace accumulation rate
            end
            phi = random('Normal', emp_prior(end).hp(1), emp_prior(end).hp(2), n, 1); % choice trace decision bias
    end
else
    % inverse temperature (beta)
    beta = random('Gamma', param(1).hp(1), param(1).hp(2), n, 1);
    beta = min(beta, param(1).ub); % sampled beta within upper bound
    % learning rate (alpha)
    lr = random('Beta', param(2).hp(1), param(2).hp(2), n, 1);
    if asym_lr == 1
        lr_PPE = random('Beta', 9, 6, n, 1); % learning rate for positive prediction errors (m = 0.6, sd = 0.12)
        lr_NPE = random('Beta', 2, 8, n, 1); % learning rate for negative prediction errors (m = 0.2, sd = 0.12)
    else
        lr_PPE = random('Beta', param(2).hp(1), param(2).hp(2), n, 1); % learning rate for positive prediction errors
        lr_NPE = random('Beta', param(2).hp(1), param(2).hp(2), n, 1); % learning rate for negative prediction errors
    end
    % discount factor (y)
    if model_y == 1
        y = random('Beta', param(3).hp(1), param(3).hp(2), n, 1);
    end
    % choice perseveration
    if model_tau == 1
        tau = random('Beta', param(end-1).hp(1), param(end-1).hp(2), n, 1); % choice trace accumulation rate
    end
    if asym_phi == 1
        phi = random('Normal', 2, 1, n, 1); % asymmetric choice trace decision bias (m = 1, sd = 1)
    else
        phi = random('Normal', param(end).hp(1), param(end).hp(2), n, 1); % choice trace decision bias
    end
end
%------------------------------------------------------------------
% simulation parameters for dual learning rates
% lr_PPE = random('Beta', 4, 6, n, 1); % (m = 0.4, sd = 0.15)
% lr_NPE = random('Beta', 1.5, 6, n, 1); % (m = 0.2, sd = 0.14)

% lr_PPE = random('Beta', 9, 6, n, 1); % (m = 0.6, sd = 0.12)
% lr_NPE = random('Beta', 2, 8, n, 1); % (m = 0.2, sd = 0.12)
%------------------------------------------------------------------


%% ------------------------------------------CONCATENATE SAMPLED PARAMETERS
% SIMULATION PARAMETERS
% inverse temperature + learning rates
sim_param = [beta, lr, lr_PPE, lr_NPE];

% discount factor
if model_y == 1
    sim_param = [sim_param, y];
end
% choice perseveration
if model_tau == 1
    sim_param = [sim_param, tau, phi];
else
    sim_param = [sim_param, phi];
end
%--------------------------------------------------------------------------
end