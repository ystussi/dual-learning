function [sim_run] = run_simrecovery(param, data, model, seed, empirical_prior, asym_lr, asym_phi)
%% ------------------------------MODEL IDENTIFIABILITY & PARAMETER RECOVERY

%--------------------------------------------------------------------------
% Adapted from scripts from Correa, C. M. C., Noorman, S., Jiang, J.,
% Palminteri, S., Lebreton, M., & van Gaal, S. (2018). How the level of
% reward awareness changes the computational and electrophysiological
% signatures of reinforcement learning. Journal of Neuroscience, 38,
% 10338-10348. https://doi.org/10.1523/JNEUROSCI.0457-18.2018
%--------------------------------------------------------------------------

%--------------------------------------------------------------------------
% INPUTS:
%   param   - parameter vectors
%   data    - all participants data
%   model   - model to simulate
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
%   seed    - seed for random number generation
%   empirical_prior - empirical prior distributions to sample free
%                     parameters
%   asym_lr - sample asymmetric learning rates [0 = no, 1 = yes]
%--------------------------------------------------------------------------
% OUTPUT:
%   sim_run - structure with fields for each simulation with the model
%             identifiability and parameter recovery anaylsis
%--------------------------------------------------------------------------

if nargin < 5 || isempty(empirical_prior)
    empirical_prior = [];
end

if nargin < 6 || isempty(asym_lr)
    asym_lr = 0;
end

if nargin < 7 || isempty(asym_phi)
    asym_phi = 0;
end
%% ------------------------------------------------RANDOM NUMBER GENERATION
% repeatable random number generation for reproducibility
rng(seed, 'twister');
%--------------------------------------------------------------------------


%% --------------------------------------------------SIMULATION INFORMATION
% NUMBER OF SIMULATIONS
n_it = 5;

% NUMBER OF PARTICIPANTS
n = length(data);

% MODEL OPTIONS
% number of models
n_mdl = length(model);

% maximal number of free parameters
n_param = length(param) + 2; % number of different free parameters (param) + 2 learning rates (±PE)

% model discount factor & choice trace accumulation rate
model_y = 0; model_tau = 0;
for i = 1:length(param)
    if strcmp(param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    elseif isempty(param(i).name)
        n_param = n_param - 1;
    end
end

% matrix of free parameters by model
m_fp = zeros(n_mdl,n_param);

m_fp(:,1) = 1; % inverse temperature
if model_y == 1
    m_fp(:,5) = 1; % discount factor
end

for i_mdl = 1:n_mdl
    
    mdl_name = model{i_mdl};

    switch mdl_name
        case 'Q_std'
            m_fp(i_mdl,2) = 1; % learning rate
        case 'Q_std_cp'
            m_fp(i_mdl,2) = 1; % learning rate
            if model_tau == 1
                m_fp(i_mdl,end-1) = 1; % choice trace accumulation rate
            end
            m_fp(i_mdl,end) = 1; % choice trace decision bias
        case 'Q_std_asym'
            m_fp(i_mdl,3) = 1; % learning rate (PPE)
            m_fp(i_mdl,4) = 1; % learning rate (NPE)
        case 'Q_std_asym_cp'
            m_fp(i_mdl,3) = 1; % learning rate (PPE)
            m_fp(i_mdl,4) = 1; % learning rate (NPE)
            if model_tau == 1
                m_fp(i_mdl,end-1) = 1; % choice trace accumulation rate
            end
            m_fp(i_mdl,end) = 1; % choice trace decision bias
    end
end

% PRE-ALLOCATE OUTPUT STRUCTURE
sim_run(1:n_it) = struct('sim_param', nan(length(data), n_mdl, n_param), ...
    'recov_param', struct('val', repmat({nan(length(data), n_mdl, n_param)}, 1, n_mdl)), ...
    'bms_output', struct('mfit', nan(n_mdl, 1)), ...
    'bms_bic_output', struct('mfit', nan(n_mdl, 1)), ...
    'bms_aic_output', struct('mfit', nan(n_mdl, 1)), ...
    'models', {model});
%--------------------------------------------------------------------------


%% ---------------------------------------------------------RUN SIMULATIONS
for i_it = 1:n_it
    
    % SIMULATION
    disp(['*------------- PARAMETER RECOVERY SIMULATION: ', num2str(i_it), ' -------------*']);

    %% SIMULATE MODELS
    %----------------------------------------------------------------------
    for i_sim = 1:n_mdl
        % show simulated model
        disp(['********** MODEL: ', model{i_sim}, ' **********']);

        % SAMPLE PARAMETERS
        sim_param = sample_param(param, n, empirical_prior, 'Q_std_asym_cp', asym_lr, asym_phi);

        % SIMULATE DATA
        for s = 1:n
            tic; % start time

            % show simulated participant
            disp(['---------- PARTICIPANT: ', num2str(s), ' ----------']);

            % simulate latents with sampled parameters
            sim_run(i_it).sim_param(s,i_sim,:) = sim_param(s,:) .* m_fp(i_sim,:);
            [sim] = simulateQ(sim_param(s,:), param, data(s), model{i_sim}, 0);

            % re-estimate parameters based on simulated data for all models
            for i_est = 1:n_mdl
                % show estimated model
                disp(['#---- PARAMETER RE-ESTIMATION: ', model{i_est}, ' ----#']);
                
                % fit model
                fitCheck = fitQ(param, sim.out_data, model{i_est});

                % PARAMETER ESTIMATES
                %----------------------------------------------------------
                % matrix
                m_recov_param = zeros(1,n_param);
                
                % inverse temperature
                m_recov_param(1,1) = fitCheck.x(1); 

                % learning rates + discount factor + choice perseveration parameters
                switch model{i_est}
                    case 'Q_std'
                        m_recov_param(1,2) = fitCheck.x(2); % learning rate
                        if model_y == 1
                            m_recov_param(1,5) = fitCheck.x(3); % discount factor
                        end
                    case 'Q_std_cp'
                        m_recov_param(1,2) = fitCheck.x(2); % learning rate
                        if model_y == 1
                            m_recov_param(1,5) = fitCheck.x(3); % discount factor
                        end
                        if model_tau == 1
                            m_recov_param(1,end-1) = fitCheck.x(end-1); % choice trace accumulation rate
                        end
                        m_recov_param(1,end) = fitCheck.x(end); % choice trace decision bias
                    case 'Q_std_asym'
                        m_recov_param(1,3) = fitCheck.x(2); % learning rate for positive prediction errors
                        m_recov_param(1,4) = fitCheck.x(3); % learning rate for negative prediction errors
                        if model_y == 1
                            m_recov_param(1,5) = fitCheck.x(4); % discount factor
                        end
                    case 'Q_std_asym_cp'
                        m_recov_param(1,3) = fitCheck.x(2); % learning rate for positive prediction errors
                        m_recov_param(1,4) = fitCheck.x(3); % learning rate for negative prediction errors
                        if model_y == 1
                            m_recov_param(1,5) = fitCheck.x(4); % discount factor
                        end
                        if model_tau == 1
                            m_recov_param(1,end-1) = fitCheck.x(end-1); % choice trace accumulation rate
                        end
                        m_recov_param(1,end) = fitCheck.x(end); % choice trace decision bias
                end

                % add recovered parameters to the output structure
                sim_run(i_it).recov_param(i_sim).val(s,i_est,:) = m_recov_param;
                %----------------------------------------------------------

                % MODEL FIT INDICES
                %----------------------------------------------------------
                sim_run(i_it).K(i_sim).val(1,i_est)       = fitCheck.K;       % number of free parameters
                sim_run(i_it).loglik(i_sim).val(s,i_est)  = fitCheck.loglik;  % log-likelihood
                sim_run(i_it).logpost(i_sim).val(s,i_est) = fitCheck.logpost; % log posterior
                sim_run(i_it).aic(i_sim).val(s,i_est)     = fitCheck.aic;     % AIC
                sim_run(i_it).bic(i_sim).val(s,i_est)     = fitCheck.bic;     % BIC
                sim_run(i_it).aic_lpp(i_sim).val(s,i_est) = fitCheck.aic_lpp; % AIC computed based on log posterior
                sim_run(i_it).bic_lpp(i_sim).val(s,i_est) = fitCheck.bic_lpp; % BIC computed based on log posterior
                sim_run(i_it).H(i_sim).val{s,i_est}       = fitCheck.H;       % Hessians
            end
            %--------------------------------------------------------------
            toc; % end time
        end
    end
    %----------------------------------------------------------------------

    %% MODEL COMPARISON
    %----------------------------------------------------------------------
    for j_sim = 1:n_mdl
        mdl = char(model{j_sim});
        for j_mdl = 1:n_mdl
            bms(i_it).(mdl)(j_mdl).K       = sim_run(i_it).K(j_sim).val(1,j_mdl);       % number of free parameters
            bms(i_it).(mdl)(j_mdl).loglik  = sim_run(i_it).loglik(j_sim).val(:,j_mdl);  % log-likehood
            bms(i_it).(mdl)(j_mdl).logpost = sim_run(i_it).logpost(j_sim).val(:,j_mdl); % log posterior
            bms(i_it).(mdl)(j_mdl).aic     = sim_run(i_it).aic(j_sim).val(:,j_mdl);     % AIC
            bms(i_it).(mdl)(j_mdl).bic     = sim_run(i_it).bic(j_sim).val(:,j_mdl);     % BIC
            bms(i_it).(mdl)(j_mdl).aic_lpp = sim_run(i_it).aic_lpp(j_sim).val(:,j_mdl); % AIC computed based on log posterior
            bms(i_it).(mdl)(j_mdl).bic_lpp = sim_run(i_it).bic_lpp(j_sim).val(:,j_mdl); % BIC computed based on log posterior
            bms(i_it).(mdl)(j_mdl).H       = sim_run(i_it).H(j_sim).val{:,j_mdl};       % Hessians
        end

        % Bayesian model selection using LPP
        bms_results(i_it) = mfit_bms(bms(i_it).(mdl),0);

        % Bayesian model selection using BIC
        bms_bic_results(i_it) = mfit_bms(bms(i_it).(mdl),1);

        % add BMS (LPP + BIC) results to output structure
        sim_run(i_it).bms_output(j_sim).mfit = bms_results(i_it);
        sim_run(i_it).bms_bic_output(j_sim).mfit = bms_bic_results(i_it);

        % Bayesian model selection using AIC
        for k_mdl = 1:n_mdl
            bms(i_it).(mdl)(k_mdl).bic = bms(i_it).(mdl)(k_mdl).aic;
        end
        bms_aic_results(i_it) = mfit_bms(bms(i_it).(mdl),1);

        % add BMS (AIC) results to output structure
        sim_run(i_it).bms_aic_output(j_sim).mfit = bms_aic_results(i_it);
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------
end