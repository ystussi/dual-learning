%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                         %
%     DUAL LEARNING RATES FOR POSITIVE AND NEGATIVE PREDICTION ERRORS     %
%                               (DUPALE) -                                %
%                   EXPERIMENT 1: INSTRUMENTAL LEARNING                   %
%                                                                         %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% contact: yoann.stussi@unige.ch; eva.pool@unige.ch

% created on Jun 2, 2025
% last updated on Nov 20, 2026

%% -------------------------------------------------------------DEFINE PATH
% CURRENT DIRECTORY
homedir          = fileparts(which('dupale_exp1_qlearn.m'));
data_dir         = fullfile(homedir,'data');
data_id_dir      = fullfile(extractBefore(homedir, 'code'), 'data');
analysis_dir     = fullfile(homedir,'analysis/output');

% OUTPUT DIRECTORY
database_dir     = fullfile(analysis_dir, 'databases');
csv_database_dir = fullfile(database_dir, 'csv'); % output in .csv
mat_database_dir = fullfile(database_dir, 'mat'); % output in .mat

% MODELING TOOLS
addpath(genpath(fullfile(homedir,'/analysis/scripts')));
%--------------------------------------------------------------------------


%% ---------------------------------------------------------INPUT VARIABLES
% RUN PARAMETERS
% save data (0 = no, 1 = yes)
savedata = 1;
% fit data (0 = no, 1 = yes)
fitdata  = 0;
% simulate data (0 = no, 1 = yes)
simulate = 1;
% perform model and parameter recovery (0 = no, 1 = yes)
recover  = 0;
%--------------------------------------------------------------------------
% SIMULATION PARAMETERS
% simulate data with reversal (0 = no, 1 = yes)
reversal = 0;
% asymmetry in learning rates for positive and negative PEs
asym_lr = 0; % [0 = use weakly informative prior with no asymmetry, 1 = use informative prior with asymmetry]
% distribution of choice decision bias
asym_phi = 0; % [0 = distribution centered on 0, 1 = distribution centered in positive range (m = 1)]

% posterior predictive checks [0 = no, 1 = yes]
post_check = 0;

% simulate effects of a specific parameter for full model (Q_std_asym_cp)
% using posterior predictive checks [0 = no, 1 = yes]
post_check_param = 1;
if post_check_param == 1
    post_check = 1;
end
% which parameter ['beta' = inverse temperature, 'lr_ppe' = excitatory learning rate, 'lr_npe' =  inhibitory learning rate,
% 'y' = discount factor, 'tau' = choice trace accumulation rate, 'phi' = choice trace decision bias]
post_check_param_which = 'phi';
% value to use for sampling parameter ['low' = use 0.25 quantile, 'medium' = use 0.50 quantile/median, 'high' = use 0.75 quantile]
post_check_param_value = 'high';

% empirical priors [0 = no, 1 = use empirical priors based on fitted data
% to simulate data, 2 = use priors based on means + sd of estimated
% parameters, 3 = as 2 + by cluster]
use_empirical_prior = 0;

% cluster to model + comparison of effects of inhibitory learning rate 
% (lr_npe) and choice trace decision bias (phi) on choice behavior for full
% model (Q_std_asym_cp)
if post_check == 0
    if use_empirical_prior == 3
        % cluster to model
        cluster_id = 4;
        % comparison of lr_npe and phi effects [0 = no, 1 = simulate lr_npe
        % based on means/sd across clusters 1-3 while other parameters based on
        % means/sd for cluster 4, 2 = simulate phi]
        comp_lr_npe_phi = 2;
    end
else
    comp_lr_npe_phi = 0;
end
%--------------------------------------------------------------------------
% FIT PARAMETERS
% discount factor (gamma)
model_y = 1; % model as free parameter [0 = no, 1 = yes]
% choice trace accumulation rate
model_cp_tau = 1; % model as free parameter [0 = no, 1 = yes]
% choice trace decision bias (phi) prior
prior_phi = 'palminteri'; % [katahira = prior in Sugawara & Katahira, 2021. Scientific Reports; palminteri = prior in Palminteri, 2023. Behavioral Neuroscience]
%--------------------------------------------------------------------------
% ANALYSIS NAME
analysis_name = 'Q_models';
%--------------------------------------------------------------------------


%% -------------------------------------------------MODELS' FREE PARAMETERS
% use regularizing priors (0 = no [ML estimation], 1 = yes [MAP
% estimation])
reg_priors = 1;

% Q-LEARNING (RESCORLA-WAGNER) MODEL & VARIANTS
% inverse temperature parameter (beta)
param(1).name = 'inverse temperature';
if reg_priors == 1
    param(1).hp = [1.2, 5]; % hyperparameters of gamma distribution
    param(1).logpdf = @(x) sum(log(gampdf(x,param(1).hp(1),param(1).hp(2)))); % log density function for prior
else
    param(1).logpdf = @(x) 0; % uniform prior
end
param(1).lb = 0;
param(1).ub = 50;
param(1).fit = @(x) gamfit(x);

% learning rate (alpha)
param(2).name = 'learning rate';
if reg_priors == 1
    param(2).hp = [1.2, 1.2]; % hyperparameters of beta distribution
    param(2).logpdf = @(x) sum(log(betapdf(x,param(2).hp(1),param(2).hp(2)))); % log density function for prior
else
    param(2).logpdf = @(x) 0; % uniform prior
end
param(2).lb = 0; % lower bound
param(2).ub = 1; % upper bound
param(2).fit = @(x) betafit(x);

% discount factor (gamma)
if model_y == 1
    param(3).name = 'discount factor';
    if reg_priors == 1
        param(3).hp = [1.2, 1.2]; % hyperparameters of beta distribution
        param(3).logpdf = @(x) sum(log(betapdf(x,param(3).hp(1),param(3).hp(2)))); % log density function for prior
    else
        param(3).logpdf = @(x) 0; % uniform prior
    end
    param(3).lb = 0; % lower bound
    param(3).ub = 1; % upper bound
    param(3).fit = @(x) betafit(x);
end

% choice perseveration parameters
% choice trace accumulation rate (tau)
if model_cp_tau == 1
    model_tau = 1; % model accumulation rate [0 = no, 1 = yes]
else
    model_tau = 0; % model accumulation rate [0 = no, 1 = yes]
end

if model_tau == 1
    param(4).name = 'choice trace accumulation rate';
    if reg_priors == 1
        param(4).hp = [1.2, 1.2]; % hyperparameters of beta distribution
        param(4).logpdf = @(x) sum(log(normpdf(x,param(4).hp(1),param(4).hp(2)))); % log density function for prior
    else
        param(4).logpdf = @(x) 0; % uniform prior
    end
    param(4).lb = 0; % lower bound
    param(4).ub = 1; % upper bound
    param(4).fit = @(x) betafit(x);
end

% choice trace decision bias (phi)
param(5).name = 'choice trace decision bias';
if reg_priors == 1
    if strcmp(prior_phi, 'katahira')
        param(5).hp = [0, 5]; % hyperparameters of normal distribution
    else
        param(5).hp = [0, 1]; % hyperparameters of normal distribution
    end
    param(5).logpdf = @(x) sum(log(normpdf(x,param(5).hp(1),param(5).hp(2)))); % log density function for prior
else
    param(5).logpdf = @(x) 0; % uniform prior
end
param(5).lb = -5;
param(5).ub = 5;
param(5).fit = @(x) [mean(x), std(x)];
%--------------------------------------------------------------------------


%% ---------------------------------------------------------------LOAD DATA
if (simulate == 1) && (fitdata == 0) && (post_check == 0) && (use_empirical_prior < 2)
    if reversal == 1
        data = readtable(fullfile(data_dir, 'dupale_exp1_modeling_sim_reversal.csv'));
    else
        data = readtable(fullfile(data_dir, 'dupale_exp1_modeling_sim.csv'));
    end
    data = table2struct(data, 'ToScalar', true);
else
    load(fullfile(data_dir, 'dupale_exp1_task-learn_data.mat'));
end
%--------------------------------------------------------------------------
% ADD N
for i = 1:length(data)
    data(i).N = length(data(i).trial); % add number of trials
end
%--------------------------------------------------------------------------
% PARTICIPANT FILE & EXCLUSION
data_id = readtable(fullfile(data_id_dir, 'participants.tsv'), 'FileType', 'text');

% exclusion criterion based on failed attention checks
data_id.excl_attcheck = double( ...
    (data_id.task_attcheck_acc == 0 | isnan(data_id.task_attcheck_acc)) | ...
    (data_id.quest_attcheck_acc == 0 | isnan(data_id.quest_attcheck_acc)));

% exclude participants [0 = no, 1 = yes]
exclusion = 1;

if exclusion == 1
    % add exclusion criterion to data
    for s = 1:length(data)
        % participant_id
        p_id = data(s).participant_id(1);
        % index
        p_id_idx = strcmp(data_id.participant_id, p_id);
        % add exclusion criterion to data
        data(s).exclusion = table2array(data_id(p_id_idx, 'excl_attcheck'));
    end

    % remove excluded participants
    data([data.exclusion] == 1) = [];
end
%--------------------------------------------------------------------------
% SIMULATION DATA
if simulate == 1
    % determine method to sample parameters
    if post_check == 1
        % estimated parameters
        data_param = readtable(fullfile(csv_database_dir, 'param', 'dupale_exp1_modeling_param.csv'));

        % add estimated parameters to data
        % parameter structure
        data_param_struct = table2struct(data_param);
        % fields
        data_param_fields = fieldnames(data_param_struct);
        for s = 1:length(data)
            % participant_id
            p_id = data(s).participant_id(1);
            % index
            p_id_idx = strcmp({data_param_struct.participant_id}, p_id);
            % loop over fields
            for i_field = 2:numel(data_param_fields)
                f = data_param_fields{i_field};
                data(s).(f) = data_param_struct(p_id_idx).(f);
            end
        end

        % if simulate effects of a specific parameter, load descriptive
        % statistics of parameter estimates
        if post_check_param == 1
            if exclusion == 1
                data_param_dstats = readtable(fullfile(data_dir, 'dupale_exp1_param_dstats.csv'));
                data_param_dstats = data_param_dstats(data_param_dstats.excl_attcheck == 0,:);
            else
                data_param_dstats = readtable(fullfile(data_dir, 'dupale_exp1_param_all_dstats.csv'));
            end
        end

    elseif (post_check == 0) && (use_empirical_prior == 2)
        % descriptive statistics of parameter estimates
        if exclusion == 1
            data_param = readtable(fullfile(data_dir, 'dupale_exp1_param_dstats.csv'));
            data_param = data_param(data_param.excl_attcheck == 0,:);
        else
            data_param = readtable(fullfile(data_dir, 'dupale_exp1_param_all_dstats.csv'));
        end
    elseif (post_check == 0) && (use_empirical_prior == 3)
        % descriptive statistics of parameter estimates by cluster
        data_param = readtable(fullfile(data_dir, 'dupale_exp1_param_cluster_dstats.csv'));

        % cluster allocation
        data_cluster_id = readtable(fullfile(data_dir, 'dupale_exp1_cluster_data.csv'));

        % add cluster information to data
        for s = 1:length(data)
            % participant_id
            p_id = data(s).participant_id(1);
            % index
            p_id_idx = strcmp(data_cluster_id.participant_id, p_id);
            % add cluster to data
            data(s).cluster = table2array(data_cluster_id(p_id_idx, 'cluster4'));
        end
    end
end
%--------------------------------------------------------------------------


%% ------------------------------------------------------------PARTICIPANTS
% NUMBER OF PARTICIPANTS
n = length(data);
%--------------------------------------------------------------------------


%% --------------------------------------------------------FILE NAME SUFFIX
if simulate == 1
    % modeled parameters
    if (model_cp_tau == 1) && (reversal == 1) && (asym_lr == 1) && (asym_phi == 1)
        filename_suffix = '_tau_reversal_asym_phi';
    elseif (model_cp_tau == 1) && (reversal == 1) && (asym_lr == 1) && (asym_phi == 0)
        filename_suffix = '_tau_reversal_asym';
    elseif (model_cp_tau == 1) && (reversal == 1) && (asym_lr == 0) && (asym_phi == 1)
        filename_suffix = '_tau_reversal_phi';
    elseif (model_cp_tau == 1) && (reversal == 1) && (asym_lr == 0) && (asym_phi == 0)
        filename_suffix = '_tau_reversal';
    elseif (model_cp_tau == 1) && (reversal == 0) && (asym_lr == 1) && (asym_phi == 1)
        filename_suffix = '_tau_asym_phi';
    elseif (model_cp_tau == 1) && (reversal == 0) && (asym_lr == 1) && (asym_phi == 0)
        filename_suffix = '_tau_asym';
    elseif (model_cp_tau == 1) && (reversal == 0) && (asym_lr == 0) && (asym_phi == 1)
        filename_suffix = '_tau_phi';
    elseif (model_cp_tau == 1) && (reversal == 0) && (asym_lr == 0) && (asym_phi == 0)
        filename_suffix = '_tau';
    elseif (model_cp_tau == 0) && (reversal == 1) && (asym_lr == 1) && (asym_phi == 1)
        filename_suffix = '_reversal_asym_phi';
    elseif (model_cp_tau == 0) && (reversal == 1) && (asym_lr == 1) && (asym_phi == 0)
        filename_suffix = '_reversal_asym';
    elseif (model_cp_tau == 0) && (reversal == 1) && (asym_lr == 0) && (asym_phi == 1)
        filename_suffix = '_reversal_phi';
    elseif (model_cp_tau == 0) && (reversal == 1) && (asym_lr == 0) && (asym_phi == 0)
        filename_suffix = '_reversal';
    elseif (model_cp_tau == 0) && (reversal == 0) && (asym_lr == 1) && (asym_phi == 1)
        filename_suffix = '_asym_phi';
    elseif (model_cp_tau == 0) && (reversal == 0) && (asym_lr == 1) && (asym_phi == 0)
        filename_suffix = '_asym';
    elseif (model_cp_tau == 0) && (reversal == 0) && (asym_lr == 0) && (asym_phi == 1)
        filename_suffix = '_phi';
    else
        filename_suffix = '';
    end
    % posterior predictive checks
    if post_check == 1
        filename_suffix = '_postcheck';
        % effects of a specific parameter
        if post_check_param == 1
            filename_suffix = [filename_suffix, '_', post_check_param_which, '_', post_check_param_value];
        end
    end
    % cluster
    if exist('cluster_id', 'var')
        filename_suffix = [filename_suffix, '_cluster', num2str(cluster_id)];
    end
    % comparison effects of lr_npe and phi on choice behavior
    if post_check == 0
        switch comp_lr_npe_phi
            case 1
                filename_suffix = '_sim_phi_effect';
            case 2
                filename_suffix = '_sim_lr_npe_effect';
        end
    end
else
    filename_suffix = '';
end


%% ---------------------------------------------------------DATA SIMULATION
if simulate == 1

    %% MODELS TO SIMULATE
    %----------------------------------------------------------------------
    if ((comp_lr_npe_phi > 0) && (post_check == 0)) || (post_check_param == 1)
        models = {'Q_std_asym_cp'};
    else
        models = {'Q_std', ...
            'Q_std_cp', ...
            'Q_std_asym', ...
            'Q_std_asym_cp', ...
            ...
            };
    end
    %----------------------------------------------------------------------

    %% SIMULATION INFO
    %----------------------------------------------------------------------
    % NUMBER OF SIMULATIONS
    if (post_check == 0) && (use_empirical_prior < 2)
        n_sim = 300;
    else
        n_sim = 1;
    end

    % SELECT DATA FOR SIMULATIONS
    if post_check == 0
        switch use_empirical_prior
            case 3
                if comp_lr_npe_phi == 0
                    data_sim = data([data.cluster] == cluster_id);
                else
                    data_sim = data;
                end
            otherwise
                data_sim = data;
        end
    else
        data_sim = data;
    end

    % RANDOM NUMBER GENERATION
    rng(1, 'twister'); % repeatable rng for reproducibility

    % CHECK FIT
    check_fit = 0; % fit model with simulated data to check parameter recovery

    % PLOT
    draw_plot = [1,0]; % plot (1) group and (2) individual model predictions [0 = no, 1 = yes]

    % SIMULATE POST-LEARNING CHOICE TASK
    sim_posttask = 1; % [0 = no, 1 = yes]

    % EXPORT DATA
    export_sim_data = 1; % [0 = no, 1 = yes]
    %----------------------------------------------------------------------

    %% SIMULATION LOOP
    %----------------------------------------------------------------------
    for i_sim = 1:n_sim
        % SHOW SIMULATION NUMBER
        disp(['*---------------------------------------- SIMULATION: ' num2str(i_sim) ' ----------------------------------------*']);

        %% EMPIRICAL PRIORS
        %------------------------------------------------------------------
        if (use_empirical_prior > 1) && (~exist('empirical_prior', 'var') || isempty(empirical_prior))
            load(fullfile(mat_database_dir, 'fit', 'dupale_exp1_empiricalpriors.mat'));
        elseif use_empirical_prior == 0
            empirical_prior = [];
        end

        % ADJUST EMPIRICAL PRIORS BASED ON CLUSTER
        if post_check == 0
            switch use_empirical_prior
                case 2
                    empirical_prior = prior_hyperparam(empirical_prior, data_param);
                case 3
                    switch comp_lr_npe_phi
                        case 1
                            % select data from full model (Q_std_asym_cp)
                            data_param2 = data_param(strcmp(data_param.model, 'Q_std_asym_cp'), :);
                            % compute means and sds for lr_npe based on clusters
                            % 1-3
                            data_param2(data_param2.cluster4 == 4 & strcmp(data_param2.param, 'lr_npe'),'mean') = ...
                                table(mean(table2array(data_param2(data_param2.cluster4 ~= 4 & strcmp(data_param2.param, 'lr_npe'),...
                                'mean'))));
                            data_param2 = data_param2(data_param2.cluster4 == 4, :);
                            % compute empirical priors
                            empirical_prior = prior_hyperparam(empirical_prior, data_param2);
                        case 2
                            % select data from full model (Q_std_asym_cp)
                            data_param2 = data_param(strcmp(data_param.model, 'Q_std_asym_cp'), :);
                            % compute means and sds for phi based on clusters
                            % 1-3
                            data_param2(data_param2.cluster4 == 4 & strcmp(data_param2.param, 'phi'),'mean') = ...
                                table(mean(table2array(data_param2(data_param2.cluster4 ~= 4 & strcmp(data_param2.param, 'phi'),...
                                'mean'))));
                            data_param2 = data_param2(data_param2.cluster4 == 4, :);
                            % compute empirical priors
                            empirical_prior = prior_hyperparam(empirical_prior, data_param2);
                        otherwise
                            empirical_prior = prior_hyperparam(empirical_prior, data_param(data_param.cluster4 == cluster_id, :));
                    end
            end
        end
        %------------------------------------------------------------------

        %% SIMULATE Q-LEARNING MODELS
        %------------------------------------------------------------------
        for i = 1:length(models)

            % MODEL INFORMATION
            mdl = models{i};

            % SAMPLE PARAMETERS
            switch post_check
                case 1
                    if post_check_param == 1
                        % set parameter to specific value across
                        % participants
                        switch post_check_param_which
                            case 'beta'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_beta] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'beta')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_beta] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'beta')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_beta] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'beta')));
                                end
                            case 'lr_ppe'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_lr_ppe] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_ppe')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_lr_ppe] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_ppe')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_lr_ppe] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_ppe')));
                                end
                            case 'lr_npe'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_lr_npe] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_npe')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_lr_npe] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_npe')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_lr_npe] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'lr_npe')));
                                end
                            case 'y'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_y] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'y')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_y] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'y')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_y] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'y')));
                                end
                            case 'tau'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_tau] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'tau')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_tau] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'tau')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_tau] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'tau')));
                                end
                            case 'phi'
                                switch post_check_param_value
                                    case 'low'
                                        [data_sim.Q_std_asym_cp_phi] = deal(data_param_dstats.quantile_25(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'phi')));
                                    case 'medium'
                                        [data_sim.Q_std_asym_cp_phi] = deal(data_param_dstats.quantile_50(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'phi')));
                                    case 'high'
                                        [data_sim.Q_std_asym_cp_phi] = deal(data_param_dstats.quantile_75(strcmp(data_param_dstats.model, 'Q_std_asym_cp') & strcmp(data_param_dstats.param, 'phi')));
                                end
                        end
                    end
                    sim_param = sample_param_ppc(data_sim, param, mdl);
                otherwise
                    sim_param = sample_param(param, n, empirical_prior, mdl, asym_lr, asym_phi);
            end

            % DISPLAY TIME & SIMULATION INFORMATION
            tic; % start time
            disp(['*********************************** SIMULATION MODEL: ' mdl ' ***********************************']);

            % SIMULATE MODEL
            switch check_fit
                case 1
                    [sim_results(i_sim).(mdl), sim_fit_check(i_sim).(mdl)] = simulateQ(sim_param, param, data_sim(1:n), mdl, check_fit, draw_plot);
                    % CORRELATION BETWEEN SIMULATED & RECOVERED PARAMETERS
                    r_simrec(i_sim).(mdl) = corr_simrec(sim_results(i_sim).(mdl));
                otherwise
                    sim_results(i_sim).(mdl) = simulateQ(sim_param, param, data_sim, mdl, check_fit, draw_plot);
            end

            % CLEAR SAMPLED PARAMETERS
            %clear sim_param

            toc; % end time
        end
    end

    %% PLOT SIMULATION RESULTS
    %----------------------------------------------------------------------
    if draw_plot(1) == 1
        for i = 1:length(models)
            % MODEL NAME
            mdl = models{i};
            % PLOT INDIVIDUAL MODEL PREDICTIONS
            plot_sim_results(sim_results, mdl);
        end
        % PLOT 2-BY-2 MODEL PREDICTIONS COMPARISONS
        if length(models) == 4
            plot_sim_results_comp(sim_results, {models{1}, models{2}});
            plot_sim_results_comp(sim_results, {models{1}, models{3}});
            plot_sim_results_comp(sim_results, {models{1}, models{4}});
            plot_sim_results_comp(sim_results, {models{2}, models{3}});
            plot_sim_results_comp(sim_results, {models{2}, models{4}});
            plot_sim_results_comp(sim_results, {models{3}, models{4}});
        elseif comp_lr_npe_phi == 1
            % plot effect of lr_npe vs. phi in full model (Q_std_asym_cp)
            sim_results_phi = sim_results;
            sim_results_lr_npe = load(fullfile(mat_database_dir, 'sim', 'dupale_exp1_sim_sim_lr_npe_effect.mat'));
            sim_results_phi.Q_std_asym_cp_phi = sim_results_phi.Q_std_asym_cp;
            sim_results_phi.Q_std_asym_cp_lr_npe = sim_results_lr_npe.sim_results.Q_std_asym_cp;
            plot_sim_results_comp(sim_results_phi, {'Q_std_asym_cp_lr_npe', 'Q_std_asym_cp_phi'});
        elseif comp_lr_npe_phi == 2
            sim_results_phi = load(fullfile(mat_database_dir, 'sim', 'dupale_exp1_sim_sim_phi_effect.mat'));
            sim_results_lr_npe = sim_results;
            sim_results_lr_npe.Q_std_asym_cp_lr_npe = sim_results_lr_npe.Q_std_asym_cp;
            sim_results_lr_npe.Q_std_asym_cp_phi = sim_results_phi.sim_results.Q_std_asym_cp;
            plot_sim_results_comp(sim_results_lr_npe, {'Q_std_asym_cp_lr_npe', 'Q_std_asym_cp_phi'});
        end
    end
    %----------------------------------------------------------------------

    %% SAVE SIMULATION DATA
    %----------------------------------------------------------------------
    if savedata == 1
        save([mat_database_dir, filesep, 'sim', filesep, ...
            'dupale_exp1_sim', filename_suffix, '.mat'], ...
            'sim_results');

        if check_fit == 1
            save([mat_database_dir, filesep, 'sim', filesep, ...
                'dupale_exp1_sim_fit', filename_suffix, '.mat'], ...
                'sim_fit_check');
        end
    end
    %----------------------------------------------------------------------

    %% SIMULATE POST-LEARNING CHOICE TASK
    %----------------------------------------------------------------------
    if sim_posttask == 1
        posttask = readtable([data_dir, filesep, 'dupale_exp1_modeling_sim_posttask.csv']);
        posttask = table2struct(posttask, 'ToScalar', true);
        [out_posttask_data, out_posttask_data_t] = simulate_posttask(posttask, sim_results, draw_plot(1));
    end
    %----------------------------------------------------------------------

    %% EXTRACT SIMULATION DATA
    %----------------------------------------------------------------------
    if ~exist('sim_results', 'var')
        load([mat_database_dir, filesep, 'sim', filesep, ...
            'dupale_exp1_sim', filename_suffix, '.mat']);
    end

    if export_sim_data == 1
        switch post_check
            case {1,2}
                for i = 1:length(models)
                    mdl = models{i};
                    sim_results2.(mdl).latents = sim_results.(mdl);
                end
                out_sim_data = extract_fit_data(sim_results2, data, param);
            otherwise
                out_sim_data = extract_sim_data(sim_results);
        end

        if savedata == 1
            % export data
            writetable(out_sim_data, [csv_database_dir, filesep, 'sim', filesep, ...
                'dupale_exp1_sim', filename_suffix, '.csv']); % learning task simulations
            if sim_posttask == 1
                writetable(out_posttask_data_t, [csv_database_dir, filesep, 'sim', filesep, ...
                    'dupale_exp1_post_sim', filename_suffix, '.csv']); % post-learning task simulations
            end
        end
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------


%% ----------------------------------------------------------------DATA FIT
if fitdata == 1

    %% MODELS TO SIMULATE
    %----------------------------------------------------------------------
    models = {'Q_std', ...
        'Q_std_cp', ...
        'Q_std_asym', ...
        'Q_std_asym_cp', ...
        ...
        };
    %----------------------------------------------------------------------

    %% FIT SETTINGS
    %----------------------------------------------------------------------
    % PLOT MODEL PREDICTIONS BASED ON FIT
    plot_fit = 1; % [0 = no, 1 = yes]

    % EXPORT FIT DATA
    export_fit = 1; % [0 = no, 1 = yes]
    %----------------------------------------------------------------------

    %% FIT LOOP
    %----------------------------------------------------------------------
    for i_mdl = 1:length(models)

        % MODEL INFORMATION
        mdl = models{i_mdl};

        % DISPLAY TIME & SIMULATION INFORMATION
        tic; % start time
        disp(['*********************************** FITTING MODEL: ' mdl ' ***********************************']);

        % FIT DATA
        fit_results.(mdl) = fitQ(param, data(1:n), mdl);

        % ESTIMATED PARAMETERS + OUTPUT FOR BAYESIAN MODEL SELECTION (BMS)
        for s = 1:n
            % inverse temperature
            estimated.(mdl).beta(s,1) = fit_results.(mdl).x(s,1);
            % learning rates + discount factor + choice perseveration
            % (choice trace accumulation rate + decision bias)
            switch mdl
                case 'Q_std'
                    % learning rate
                    estimated.(mdl).lr(s,1) = fit_results.(mdl).x(s,2);
                    % discount factor
                    if model_y == 1
                        estimated.(mdl).y(s,1) = fit_results.(mdl).x(s,3);
                    end
                case 'Q_std_cp'
                    % learning rate
                    estimated.(mdl).lr(s,1) = fit_results.(mdl).x(s,2);
                    % discount factor
                    if model_y == 1
                        estimated.(mdl).y(s,1) = fit_results.(mdl).x(s,3);
                    end
                    % choice perseveration
                    if model_tau == 1
                        estimated.(mdl).tau(s,1) = fit_results.(mdl).x(s,end-1); % choice trace accumulation rate
                    end
                    estimated.(mdl).phi(s,1) = fit_results.(mdl).x(s,end); % choice trace decision bias
                case 'Q_std_asym'
                    % learning rates
                    estimated.(mdl).lr_ppe(s,1) = fit_results.(mdl).x(s,2); % positive PE
                    estimated.(mdl).lr_npe(s,1) = fit_results.(mdl).x(s,3); % negative PE
                    % discout factor
                    if model_y == 1
                        estimated.(mdl).y(s,1) = fit_results.(mdl).x(s,4);
                    end
                case 'Q_std_asym_cp'
                    % learning rates
                    estimated.(mdl).lr_ppe(s,1) = fit_results.(mdl).x(s,2); % positive PE
                    estimated.(mdl).lr_npe(s,1) = fit_results.(mdl).x(s,3); % negative PE
                    % discout factor
                    if model_y == 1
                        estimated.(mdl).y(s,1) = fit_results.(mdl).x(s,4);
                    end
                    % choice perseveration
                    if model_tau == 1
                        estimated.(mdl).tau(s,1) = fit_results.(mdl).x(s,end-1); % choice trace accumulation rate
                    end
                    estimated.(mdl).phi(s,1) = fit_results.(mdl).x(s,end); % choice trace decision bias
            end
        end
        toc; % end time

        % EMPIRICAL PRIORS & PLOT ESTIMATED PARAMETERS
        if strcmp(mdl, 'random') == 0
            % empirical priors
            empirical_prior.(mdl) = mfit_priorfit(fit_results.(mdl).x, fit_results.(mdl).param);
            % plots
            plot_param(estimated, mdl);
        end
    end
    %----------------------------------------------------------------------

    %% BAYESIAN MODEL SELECTION
    %----------------------------------------------------------------------
    % BMS INFORMATION
    log_indices = [0,1]; % [0 = log-likelihood, 1 = log posterior probability]
    plot_bms = 1; % [0 = do not plot protected exceedence probability (pxp), 1 = plot pxp]

    % PARTICIPANTS TO INCLUDE
    exclusion_bms = 1;

    % create new fit structure
    fit_results_excl = fit_results;

    % add exclusion criteria and remove excluded participants based on
    % failed attention checks
    if exclusion_bms == 1
        for i_mdl = 1:length(models)
            mdl = models{i_mdl};
            for s = 1:height(data_id)
                % add exclusion criteria
                fit_results_excl.(mdl).latents(s).out_data.excl_attcheck = data_id.excl_attcheck(s);
            end
            % create index
            excl = arrayfun(@(x) x.out_data.excl_attcheck, fit_results_excl.(mdl).latents);
            keep_idx = (excl == 0);
            % apply index
            fit_results_excl.(mdl).loglik = fit_results_excl.(mdl).loglik(:,keep_idx);
            fit_results_excl.(mdl).logpost = fit_results_excl.(mdl).logpost(:,keep_idx);
            fit_results_excl.(mdl).H = fit_results_excl.(mdl).H(keep_idx);
            fit_results_excl.(mdl).aic_ll = fit_results_excl.(mdl).aic_ll(keep_idx);
            fit_results_excl.(mdl).bic_ll = fit_results_excl.(mdl).bic_ll(keep_idx);
            fit_results_excl.(mdl).aic_lpp = fit_results_excl.(mdl).aic_lpp(:,keep_idx);
            fit_results_excl.(mdl).bic_lpp = fit_results_excl.(mdl).bic_lpp(:,keep_idx);
        end
    end


    % BMS
    % all participants
    for i_log_idx = 1:size(log_indices,2)
        switch log_indices(i_log_idx)
            case 0 % log-likelihood
                [bms_results_all, bms_bic_results_all, bms_aic_results_all, bms_all] = bayesian_model_selection(fit_results, log_indices(i_log_idx), plot_bms);
            case 1 % log posterior probability
                [bms_lpp_results_all, bms_bic_lpp_results_all, bms_aic_lpp_results_all, bms_lpp_all] = bayesian_model_selection(fit_results, log_indices(i_log_idx), plot_bms);
        end
    end

    % without excluded participants
    if exclusion == 1
        for i_log_idx = 1:size(log_indices,2)
            switch log_indices(i_log_idx)
                case 0 % log-likelihood
                    [bms_results, bms_bic_results, bms_aic_results, bms] = bayesian_model_selection(fit_results_excl, log_indices(i_log_idx), plot_bms);
                case 1 % log posterior probability
                    [bms_lpp_results, bms_bic_lpp_results, bms_aic_lpp_results, bms_lpp] = bayesian_model_selection(fit_results_excl, log_indices(i_log_idx), plot_bms);
            end
        end
    end
    %----------------------------------------------------------------------

    %% PLOT MODEL PREDICTIONS
    %----------------------------------------------------------------------
    if plot_fit == 1
        plot_fit_results(fit_results);
    end
    %----------------------------------------------------------------------

    %% SAVE & EXPORT DATA FROM MODELING
    %----------------------------------------------------------------------
    if savedata == 1
        % EXPORT FIT INDICES & ESTIMATED PARAMETERS
        % participantID vector
        participant_id = strings(n,1);
        for s = 1:n
            participant_id{s,1} = data(s).participant_id{1};
        end

        % initialize tables for fit indices & estimated parameters
        T_fit = table(participant_id, 'VariableNames', {'participant_id'});
        T_param = table(participant_id, 'VariableNames', {'participant_id'});

        % MODEL LOOP
        for i_mdl = 1:length(models)
            % model information
            mdl = models{i_mdl};

            % FIT INDICES
            fit_temp = table(bms_all.(mdl).loglik', bms_all.(mdl).logpost', ...
                bms_all.(mdl).aic_ll', bms_all.(mdl).bic_ll', ...
                bms_all.(mdl).aic_lpp', bms_all.(mdl).bic_lpp', ...
                'VariableNames', {[mdl,'_ll'], [mdl,'_lpp'], ...
                [mdl,'_aic'], [mdl,'_bic'], ...
                [mdl, '_aic_lpp'], [mdl, '_bic_lpp']});
            T_fit = [T_fit,fit_temp];

            % ESTIMATED PARAMETERS
            est_fn = fieldnames(estimated.(mdl));
            est_fn_temp = est_fn;
            est_temp = struct;
            for i_fn = 1:length(est_fn)
                est_fn_temp{i_fn,1} = [mdl,'_',est_fn{i_fn,1}];
                est_temp.(est_fn_temp{i_fn,1}) = estimated.(mdl).(est_fn{i_fn,1});
            end
            param_temp = struct2table(est_temp);
            T_param = [T_param,param_temp];
        end

        % BMS RESULTS
        % all participants
        % log-likelihood
        if exist('bms_all','var')
            T_bms_all = table(string(models(1:length(models)))', ...
                bms_results_all.alpha', bms_results_all.exp_r', bms_results_all.xp', bms_results_all.pxp', ...
                bms_bic_results_all.alpha', bms_bic_results_all.exp_r', bms_bic_results_all.xp', bms_bic_results_all.pxp', ...
                bms_aic_results_all.alpha', bms_aic_results_all.exp_r', bms_aic_results_all.xp', bms_aic_results_all.pxp', ...
                'VariableNames', {'models','alpha','exp_r','xp','pxp',...
                'bic_alpha','bic_exp_r','bic_xp','bic_pxp', ...
                'aic_alpha','aic_exp_r','aic_xp','aic_pxp'});
        end
        % log posterior probability
        if exist('bms_lpp_all','var')
            T_bms_lpp_all = table(string(models(1:length(models)))', ...
                bms_lpp_results_all.alpha', bms_lpp_results_all.exp_r', bms_lpp_results_all.xp', bms_lpp_results_all.pxp', ...
                bms_bic_lpp_results_all.alpha', bms_bic_lpp_results_all.exp_r', bms_bic_lpp_results_all.xp', bms_bic_lpp_results_all.pxp', ...
                bms_aic_lpp_results_all.alpha', bms_aic_lpp_results_all.exp_r', bms_aic_lpp_results_all.xp', bms_aic_lpp_results_all.pxp', ...
                'VariableNames', {'models','alpha','exp_r','xp','pxp',...
                'bic_alpha','bic_exp_r','bic_xp','bic_pxp', ...
                'aic_alpha','aic_exp_r','aic_xp','aic_pxp'});
        end
        % without excluded participants
        % log-likelihood
        if exist('bms','var')
            T_bms = table(string(models(1:length(models)))', ...
                bms_results.alpha', bms_results.exp_r', bms_results.xp', bms_results.pxp', ...
                bms_bic_results.alpha', bms_bic_results.exp_r', bms_bic_results.xp', bms_bic_results.pxp', ...
                bms_aic_results.alpha', bms_aic_results.exp_r', bms_aic_results.xp', bms_aic_results.pxp', ...
                'VariableNames', {'models','alpha','exp_r','xp','pxp',...
                'bic_alpha','bic_exp_r','bic_xp','bic_pxp', ...
                'aic_alpha','aic_exp_r','aic_xp','aic_pxp'});
        end
        % log posterior probability
        if exist('bms_lpp','var')
            T_bms_lpp = table(string(models(1:length(models)))', ...
                bms_lpp_results.alpha', bms_lpp_results.exp_r', bms_lpp_results.xp', bms_lpp_results.pxp', ...
                bms_bic_lpp_results.alpha', bms_bic_lpp_results.exp_r', bms_bic_lpp_results.xp', bms_bic_lpp_results.pxp', ...
                bms_aic_lpp_results.alpha', bms_aic_lpp_results.exp_r', bms_aic_lpp_results.xp', bms_aic_lpp_results.pxp', ...
                'VariableNames', {'models','alpha','exp_r','xp','pxp',...
                'bic_alpha','bic_exp_r','bic_xp','bic_pxp', ...
                'aic_alpha','aic_exp_r','aic_xp','aic_pxp'});
        end

        % SAVE DATA
        % mat
        % fit results
        save([mat_database_dir, filesep, 'fit', filesep, ...
            'dupale_exp1_fit', filename_suffix, '.mat'], ...
            'fit_results');
        % bms results
        % all participants
        if exist('bms','var')
            % log-likelihood
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms', filename_suffix, '_all.mat'], ...
                'bms_results_all');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_bic_ll', filename_suffix, '_all.mat'], ...
                'bms_bic_results_all');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_aic_ll', filename_suffix, '_all.mat'], ...
                'bms_bic_results_all');
        end
        if exist('bms_lpp','var')
            % log posterior probability
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_lpp', filename_suffix, '.mat'], ...
                'bms_lpp_results_all');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_bic_lpp', filename_suffix, '.mat'], ...
                'bms_bic_results_all');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_aic_lpp', filename_suffix, '.mat'], ...
                'bms_bic_results_all');
        end
        % without excluded participants
        if exist('bms','var')
            % log-likelihood
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms', filename_suffix, '.mat'], ...
                'bms_results');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_bic_ll', filename_suffix, '.mat'], ...
                'bms_bic_results');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_aic_ll', filename_suffix, '.mat'], ...
                'bms_bic_results');
        end
        if exist('bms_lpp','var')
            % log posterior probability
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_lpp', filename_suffix, '.mat'], ...
                'bms_lpp_results');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_bic_lpp', filename_suffix, '.mat'], ...
                'bms_bic_results');
            save([mat_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_bms_aic_lpp', filename_suffix, '.mat'], ...
                'bms_bic_results');
        end
        % empirical priors
        save([mat_database_dir, filesep, 'fit', filesep, ...
            'dupale_exp1_empiricalpriors', filename_suffix, '.mat'], ...
            'empirical_prior');
        % csv
        % fit indices
        writetable(T_fit, [csv_database_dir, filesep, 'fit', filesep, ...
            'dupale_exp1_modeling_fit', filename_suffix, '.csv']);
        % bms results
        % all participants
        if exist('bms_all','var')
            % log-likelihood
            writetable(T_bms_all, [csv_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_modeling_bms_ll', filename_suffix, '_all.csv']);
        end
        if exist('bms_lpp_all','var')
            % log posterior probability
            writetable(T_bms_lpp_all, [csv_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_modeling_bms_lpp', filename_suffix, '_all.csv']);
        end
        % without excluded participants
        if exist('bms','var')
            % log-likelihood
            writetable(T_bms, [csv_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_modeling_bms_ll', filename_suffix, '.csv']);
        end
        if exist('bms_lpp','var')
            % log posterior probability
            writetable(T_bms_lpp, [csv_database_dir, filesep, 'fit', filesep, ...
                'dupale_exp1_modeling_bms_lpp', filename_suffix, '.csv']);
        end
        % parameters
        writetable(T_param, [csv_database_dir, filesep, 'param', filesep, ...
            'dupale_exp1_modeling_param', filename_suffix, '.csv']);
    end
    %----------------------------------------------------------------------

    %% EXPORT FIT DATA
    %----------------------------------------------------------------------
    if ~exist('fit_results', 'var')
        load([mat_database_dir, filesep, 'fit', filesep, 'dupale_exp1_fit', filename_suffix, '.mat']);
    end

    if export_fit == 1
        out_fit_data = extract_fit_data(fit_results, data, param);

        % export data
        writetable(out_fit_data, [csv_database_dir, filesep, 'fit', filesep, ...
            'dupale_exp1_latents', filename_suffix, '.csv']);
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------


%% ----------------------------------------------PARAMETER & MODEL RECOVERY
if recover == 1

    %% MODELS TO SIMULATE
    %----------------------------------------------------------------------
    models = {'Q_std', ...
        'Q_std_cp', ...
        'Q_std_asym', ...
        'Q_std_asym_cp', ...
        ...
        };
    %----------------------------------------------------------------------

    %% SIMULATION SEED
    %----------------------------------------------------------------------
    % SET SIMULATION SEED TO PARALLELIZE RECOVERY + FOR REPRODUCIBILITY
    seed = 4; % change seed for each recovery split
    %----------------------------------------------------------------------

    %% EMPIRICAL PRIORS
    %----------------------------------------------------------------------
    use_empirical_prior = 0; %[0 = do not use, 1 = use empirical priors]
    if use_empirical_prior == 1
        if ~exist('empirical_prior', 'var')
            load(fullfile(mat_database_dir, ...
                'fit', ...
                ['dupale_exp1_empiricalpriors', filename_suffix, '.mat']));
        end
    end
    %----------------------------------------------------------------------

    %% RUN PARAMETER RECOVERY
    %----------------------------------------------------------------------
    if use_empirical_prior == 1
        [sim_run] = run_simrecovery(param, data(1:n), models, seed, empirical_prior);
    else
        [sim_run] = run_simrecovery(param, data(1:n), models, seed, [], asym_lr, asym_phi);
    end
    %----------------------------------------------------------------------

    %% LOAD RECOVERY DATA
    %----------------------------------------------------------------------
    if ~exist('sim_run', 'var')
        load([database_dir, filesep, 'recovery', filesep, 'dupale_exp1_sim_recovery', filename_suffix, '.mat']);
    end
    %----------------------------------------------------------------------

    %% PLOT RECOVERY
    %----------------------------------------------------------------------
    % RECOVERY PLOTS (1 = model identifiability, 2 = parameter recovery,
    % 3 = regressions, 4 = correlations/explained variances)
    plot_recov = [1, 1, 1, 1]; % [0 = no, 1 = yes]

    % MODEL COMPARISON INDEX
    % LPP
    if use_empirical_prior == 1
        [r_recov, R2_recov, pxp_recov, bm_recov, sim_param_recov, est_param_recov] = recovery_plot(param, sim_run, empirical_prior, 'lpp', plot_recov);
    else
        [r_recov, R2_recov, pxp_recov, bm_recov, sim_param_recov, est_param_recov] = recovery_plot(param, sim_run, [], 'lpp', plot_recov);
    end

    % AIC
    plot_recov = [1, 0, 0, 0]; % [0 = no, 1 = yes]
    if use_empirical_prior == 1
        [~, ~, pxp_aic_recov, bm_aic_recov] = recovery_plot(param, sim_run, empirical_prior, 'aic', plot_recov);
    else
        [~, ~, pxp_aic_recov, bm_aic_recov] = recovery_plot(param, sim_run, [], 'aic', plot_recov);
    end

    % BIC
    if use_empirical_prior == 1
        [~, ~, pxp_bic_recov, bm_bic_recov] = recovery_plot(param, sim_run, empirical_prior, 'bic', plot_recov);
    else
        [~, ~, pxp_bic_recov, bm_bic_recov] = recovery_plot(param, sim_run, [], 'bic', plot_recov);
    end
    %----------------------------------------------------------------------

    %% SAVE RECOVERY DATA
    %----------------------------------------------------------------------
    if savedata == 1
        % MAT
        save([mat_database_dir, filesep, 'recovery', filesep, 'dupale_exp1_sim_recovery', ...
            filename_suffix, '_', num2str(seed), '.mat'], 'sim_run');

        % CSV
        % parameter recovery
        param_recov_t = extract_recovery_param(sim_param_recov, est_param_recov, param);
        writetable(param_recov_t, [csv_database_dir, filesep, 'recovery', filesep, ...
            'dupale_exp1_modeling_recovery_param', filename_suffix, '.csv']);

        % model identifiability
        modelid_recov_t = extract_recovery_modelid(pxp_recov, pxp_aic_recov, pxp_bic_recov, ...
            bm_recov, bm_aic_recov, bm_bic_recov);
        writetable(modelid_recov_t, [csv_database_dir, filesep, 'recovery', filesep, ...
            'dupale_exp1_modeling_recovery_modelid', filename_suffix, '.csv']);

    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------