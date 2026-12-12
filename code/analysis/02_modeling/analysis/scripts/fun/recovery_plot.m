function [r, R2, pxp, bm, sims, est] = recovery_plot(param, data, empirical_prior, comp_index, plot_recov)
%% -------------------------PLOT MODEL IDENTIFIABILITY & PARAMETER RECOVERY

% -------------------------------------------------------------------------
% Adapted from scripts from Correa, C. M. C., Noorman, S., Jiang, J.,
% Palmintieri, S., Lebreton, M., & van Gaal, S. (2018). How the level of
% reward awareness changes the computational and electrophysiological
% signatures of reinforcement learning. Journal of Neuroscience, 38,
% 10338-10348. https://doi.org/10.1523/JNEUROSCI.0457-18.2018
% -------------------------------------------------------------------------

%--------------------------------------------------------------------------
% INPUTS:
%   param           - parameter vectors
%   data            - recovery and model identifiability data
%   empirical_prior - empirical prior distributions
%   comp_index      - model comparison index
%                     ('lpp' = log posterior probability;
%                      'aic' = Akaike information criterion;
%                      'bic' = Bayesian information criterion)
%   plot_recov      - draw recovery plots [0 = no, 1 = yes]
%                     (first element: model identifiability plots,
%                      second element: parameter recovery plots
%                      third element: regression plots,
%                      fourth element: correlation and explained variance
%                      plots)
%
% OUTPUTS:
%   r               - correlation matrices between simulated and recovered
%                     parameters (diagonals) or between recovered
%                     parameters (off-diagonals) for each simulation
%   R2              - explained variances matrices between simulated and
%                     recovered parameters (diagonals) or between recovered
%                     parameters (off-diagonals) for each simulation
%   pxp             - protected exceedance probability matrices (rows:
%                     simulated models; columns: estimated models) for each
%                     simulation (3rd dimension)
%   bm              - best model as identified with protected exceedance
%                     probability matrices (rows: simulated models;
%                     columns: estimated models) for each simulation
%   sims            - simulated parameter structure for each model and
%                     simulation (rows: synthetic participants; columns:
%                     parameters; third dimension: simulation)
%   est             - estimated parameter structure for each model and
%                     simulation (rows: synthetic participants; columns:
%                     parameters; third dimension: simulation)
%--------------------------------------------------------------------------


%% ---------------------------------------------------------INPUT ARGUMENTS
% EMPIRICAL PRIORS
if nargin < 3 || isempty(empirical_prior)
    empirical_prior = [];
end

% MODEL COMPARISON INDEX
% use log posterior probability as model evidence as default
if nargin < 4 || isempty(comp_index)
    comp_index = 'lpp';
end

% PLOTS
% draw all plots as default
if nargin < 5 || isempty(plot_recov)
    plot_recov = [1,1,1,1];
end
%--------------------------------------------------------------------------


%% --------------------------------------------------SIMULATION INFORMATION
% NUMBER OF SIMULATION ITERATIONS
n_it = length(data);

% MODEL OPTIONS
% number of models
n_mdl = length(data(1).models);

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
nfpm = zeros(n_mdl,1);

m_fp(:,1) = 1; % inverse temperature
if model_y == 1
    m_fp(:,5) = 1; % discount factor
end

for i_mdl = 1:n_mdl

    mdl_name = data(1).models{i_mdl};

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

    % number of free parameters per model
    nfpm(i_mdl,1) = sum(m_fp(i_mdl,:));
end

% PRE-ALLOCATE MATRICES FOR PLOTTING
bm = zeros(n_mdl, n_mdl, n_it); % best model
pxp = zeros(n_mdl, n_mdl, n_it); % protected exceedance probability

% MODELS
for i = 1:n_mdl

    mdl = data(1).models{i};

    est.(mdl)  = nan(size(data(1).sim_param,1), nfpm(i), n_it);
    sims.(mdl) = nan(size(data(1).sim_param,1), nfpm(i), n_it);
    r.(mdl)    = nan(nfpm(i), nfpm(i), n_it);
    R2.(mdl)   = nan(nfpm(i), nfpm(i), n_it);
end


%% -----------------------------MODEL COMPARISON RESULTS (CONFUSION MATRIX)
for i_it = 1:n_it

    % GET MODEL COMPARISON RESULTS FOR EACH MODEL SMIULATION (/CONFUSION
    % MATRICES)
    for i_sim = 1:n_mdl
        switch comp_index
            case 'lpp'
                bms_res         = data(i_it).bms_output(i_sim);
            case 'aic'
                bms_res         = data(i_it).bms_aic_output(i_sim);
            case 'bic'
                bms_res         = data(i_it).bms_bic_output(i_sim);
        end
        pxp(i_sim, :, i_it)     = 100 * bms_res.mfit.pxp;
        [~, ln_max]             = max(bms_res.mfit.pxp);
        bm(i_sim, ln_max, i_it) = 1;
    end

    % GET PARAMETERS FROM EACH MODEL FOR RECOVERY ANALYSIS
    for i = 1:n_mdl

        mdl = data(1).models{i};

        switch mdl
            case 'Q_std'
                if (model_y == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1:2,5]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1:2,5])); % simulated parameters
                else
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,1:2); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,1:2)); % simulated parameters
                end
            case 'Q_std_cp'
                if (model_y == 1) && (model_tau == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1:2,5:end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1:2,5:end])); % simulated parameters
                elseif (model_y == 1) && (model_tau == 0)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1:2,5,end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1:2,5,end])); % simulated parameters
                elseif (model_y == 0) && (model_tau == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1:2,end-1:end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1:2,end-1:end])); % simulated parameters
                elseif (model_y == 0) && (model_tau == 0)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1:2,end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1:2,end])); % simulated parameters
                end
            case 'Q_std_asym'
                if (model_y == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:5]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:5])); % simulated parameters
                else
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:4]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:4])); % simulated parameters
                end
            case 'Q_std_asym_cp'
                if (model_y == 1) && (model_tau == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:end])); % simulated parameters
                elseif (model_y == 1) && (model_tau == 0)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:5,end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:5,end])); % simulated parameters
                elseif (model_y == 0) && (model_tau == 1)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:4,end-1:end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:4,end-1:end])); % simulated parameters
                elseif (model_y == 0) && (model_tau == 0)
                    est.(mdl)(:,:,i_it) = data(i_it).recov_param(i).val(:,i,[1,3:4,end]); % estimated parameters
                    sims.(mdl)(:,:,i_it) = squeeze(data(i_it).sim_param(:,i,[1,3:4,end])); % simulated parameters
                end
        end
    end

    % COMPUTE CORRELATIONS BETWEEN SIMULATED & ESTIMATED (RECOVERED)
    % PARAMETERS
    for i = 1:n_mdl

        mdl = data(1).models{i};

        r.(mdl)(:, :, i_it) = corr(squeeze(est.(mdl)(:, :, i_it)));
        for i_par = 1:nfpm(i)
            r.(mdl)(i_par,i_par,i_it) = corr(squeeze(est.(mdl)(:,i_par,i_it)), squeeze(sims.(mdl)(:,i_par,i_it)));
        end
        R2.(mdl)(:,:,i_it) = r.(mdl)(:,:,i_it) .* r.(mdl)(:,:,i_it);
    end

end

% compute confusion matrices
mean_pxp = squeeze(mean(pxp,3));
n_goodcl = squeeze(sum(bm,3)/n_it*100);
%--------------------------------------------------------------------------


%% -------------------------------------PLOT MODEL IDENTIFIABILITY ANALYSIS
if plot_recov(1) == 1
    h1 = figure('Units', 'pixels', ...
        'Position', [400, 200, 1000, 350]);
    set(h1, 'Color', [1, 1, 1])

    for k = 1:2
        subplot(1, 2, k)

        switch k
            case 1
                mtp = mean_pxp;
                lbl = 'Protected exceedance probability (%)';
            case 2
                mtp = n_goodcl;
                lbl = '% Best model';
        end

        colormap(flipud(gray))
        imagesc(flipud(mtp))
        ylabel('simulated model')
        xlabel('estimated model')
        set(gca,'XTick', 1:n_mdl, ...
            'YTick', 1:n_mdl, ...
            'XTickLabel', data(1).models,...
            'YTickLabel', fliplr(data(1).models),...
            'TickLabelInterpreter', 'none');

        c = colorbar;
        c.Label.String = lbl;
        caxis([0, 100]);

    end
end

%% -----------------------------------------PLOT PARAMETER RECOVERY ANALSIS
for ii = 1:n_mdl

    mdl = data(1).models{ii};

    if plot_recov(2) == 1
        h2 = figure('Units', 'pixels', ...
            'Position', [400, 150, 600, 600]);
        set(h2, 'Color', [1, 1, 1])
        sgtitle(mdl, 'Interpreter', 'none');

        switch mdl
            case 'Q_std'
                LAB = {'\beta', '\alpha'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                sp1 = 1;
                if length(LAB) > 2
                    sp2 = 3;
                else
                    sp2 = 2;
                end
            case 'Q_std_cp'
                LAB = {'\beta', '\alpha'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if model_tau == 1
                    LAB = [LAB, '\tau'];
                end
                LAB = [LAB, '\phi'];
                if length(LAB) > 4
                    sp1 = 2;
                    sp2 = 3;
                elseif (length(LAB) > 3) && (length(LAB) < 5)
                    sp1 = 2;
                    sp2 = 2;
                else
                    sp1 = 1;
                    sp2 = 3;
                end
            case 'Q_std_asym'
                LAB = {'\beta', '\alpha^+', '\alpha^-'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if length(LAB) > 3
                    sp1 = 2;
                    sp2 = 2;
                else
                    sp1 = 1;
                    sp2 = 3;
                end
            case 'Q_std_asym_cp'
                LAB = {'\beta', '\alpha^+', '\alpha^-'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if model_tau == 1
                    LAB = [LAB, '\tau'];
                end
                LAB = [LAB, '\phi'];
                if length(LAB) > 4
                    sp1 = 2;
                    sp2 = 3;
                else
                    sp1 = 2;
                    sp2 = 2;
                end
        end

        for k = 1:nfpm(ii)

            % PLOT CORRELATION BETWEEN SIMULATED & ESTIMATED PARAMETERS FOR
            % EACH MODEL WITH INDIVIDUAL POINTS
            subplot(sp1,sp2,k)
            hold on;

            switch k
                case 1 % beta
                    x = param(1).lb:0.2:param(1).ub;
                    if ~isempty(empirical_prior)
                        distr_tp = gampdf(x,empirical_prior.(mdl)(k).hp(1),empirical_prior.(mdl)(k).hp(2));
                    else
                        distr_tp = gampdf(x,param(1).hp(1),param(1).hp(2));
                    end
                    xl = [param(1).lb,param(1).ub];
                case 2 % lr
                    x = param(2).lb:0.01:param(2).ub;
                    if ~isempty(empirical_prior)
                        distr_tp = betapdf(x,empirical_prior.(mdl)(k).hp(1),empirical_prior.(mdl)(k).hp(2));
                    else
                        distr_tp = betapdf(x,param(2).hp(1),param(2).hp(2));
                    end
                    xl = [param(2).lb,param(2).ub];
                case 3 % lr or y or tau or phi
                    switch mdl
                        case 'Q_std'
                            x = param(3).lb:0.01:param(3).ub; % y
                            if ~isempty(empirical_prior)
                                distr_tp = betapdf(x,empirical_prior.Q_std(k).hp(1),empirical_prior.Q_std(k).hp(2));
                            else
                                distr_tp = betapdf(x,param(3).hp(1),param(3).hp(2));
                            end
                            xl = [param(3).lb,param(3).ub];
                        case 'Q_std_cp'
                            if model_y == 1
                                x = param(3).lb:0.01:param(3).ub; % y
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(3).hp(1),param(3).hp(2));
                                end
                                xl = [param(3).lb,param(3).ub];
                            elseif (model_y == 0) && (model_tau == 1) % tau
                                x = param(4).lb:0.01:param(4).ub;
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(4).hp(1),param(4).hp(2));
                                end
                                xl = [param(4).lb,param(4).ub];
                            else
                                x = param(5).lb:0.1:param(5).ub; % phi
                                if ~isempty(empirical_prior)
                                    distr_tp = normpdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                                else
                                    distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                                end
                                xl = [param(5).lb,param(5).ub];
                            end
                        case {'Q_std_asym','Q_std_asym_cp'}
                            x = param(2).lb:0.01:param(2).ub; % lr
                            if ~isempty(empirical_prior)
                                distr_tp = betapdf(x,empirical_prior.Q_std_asym(k).hp(1),empirical_prior.Q_std_asym(k).hp(2));
                            else
                                distr_tp = betapdf(x,param(2).hp(1),param(2).hp(2));
                            end
                            xl = [param(2).lb,param(2).ub];
                    end
                case 4 % y or tau or phi
                    switch mdl
                        case 'Q_std_cp'
                            if model_tau == 1
                                x = param(4).lb:0.01:param(4).ub; % tau
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(4).hp(1),param(4).hp(2));
                                end
                                xl = [param(4).lb,param(4).ub];
                            else
                                x = param(5).lb:0.1:param(5).ub; % phi
                                if ~isempty(empirical_prior)
                                    distr_tp = normpdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                                else
                                    distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                                end
                                xl = [param(5).lb,param(5).ub];
                            end
                        case 'Q_std_asym'
                            x = param(3).lb:0.01:param(3).ub; % y
                            if ~isempty(empirical_prior)
                                distr_tp = betapdf(x,empirical_prior.Q_std_asym(k).hp(1),empirical_prior.Q_std_asym(k).hp(2));
                            else
                                distr_tp = betapdf(x,param(3).hp(1),param(3).hp(2));
                            end
                            xl = [param(3).lb,param(3).ub];
                        case 'Q_std_asym_cp'
                            if model_y == 1
                                x = param(3).lb:0.01:param(3).ub; % y
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_asym(k).hp(1),empirical_prior.Q_std_asym(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(3).hp(1),param(3).hp(2));
                                end
                                xl = [param(3).lb,param(3).ub];
                            elseif (model_y == 0) && (model_tau == 1)
                                x = param(4).lb:0.01:param(4).ub; % tau
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_asym_cp(k).hp(1),empirical_prior.Q_std_asym_cp(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(4).hp(1),param(4).hp(2));
                                end
                                xl = [param(4).lb,param(4).ub];
                            else
                                x = param(5).lb:0.1:param(5).ub; % phi
                                if ~isempty(empirical_prior)
                                    distr_tp = normpdf(x,empirical_prior.Q_std_asym_cp(k).hp(1),empirical_prior.Q_std_asym_cp(k).hp(2));
                                else
                                    distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                                end
                                xl = [param(5).lb,param(5).ub];
                            end
                    end
                case 5
                    switch mdl
                        case 'Q_std_cp'
                            x = param(5).lb:0.1:param(5).ub; % phi
                            if ~isempty(empirical_prior)
                                distr_tp = normpdf(x,empirical_prior.Q_std_cp(k).hp(1),empirical_prior.Q_std_cp(k).hp(2));
                            else
                                distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                            end
                            xl = [param(5).lb,param(5).ub];
                        case 'Q_std_asym_cp'
                            if model_tau == 1
                                x = param(4).lb:0.01:param(4).ub; % tau
                                if ~isempty(empirical_prior)
                                    distr_tp = betapdf(x,empirical_prior.Q_std_asym_cp(k).hp(1),empirical_prior.Q_std_asym_cp(k).hp(2));
                                else
                                    distr_tp = betapdf(x,param(4).hp(1),param(4).hp(2));
                                end
                                xl = [param(4).lb,param(4).ub];
                            else
                                x = param(5).lb:0.1:param(5).ub; % phi
                                if ~isempty(empirical_prior)
                                    distr_tp = normpdf(x,empirical_prior.Q_std_asym_cp(k).hp(1),empirical_prior.Q_std_asym_cp(k).hp(2));
                                else
                                    distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                                end
                                xl = [param(5).lb,param(5).ub];
                            end
                    end
                otherwise
                    x = param(5).lb:0.1:param(5).ub; % phi
                    if ~isempty(empirical_prior)
                        distr_tp = normpdf(x,empirical_prior.Q_std_asym_cp(k).hp(1),empirical_prior.Q_std_asym_cp(k).hp(2));
                    else
                        distr_tp = normpdf(x,param(5).hp(1),param(5).hp(2));
                    end
                    xl = [param(5).lb,param(5).ub];
            end

            ax1 = gca; % current axes

            plot(ax1, x, distr_tp, 'Color', .5 * [1, 1, 1])
            set(ax1, 'XLim', xl, ...
                'XAxisLocation', 'top', ...
                'YAxisLocation', 'right', ...
                'XTickLabel', [], ...
                'YTickLabel', [])
            ax1_pos = ax1.Position;
            ax2 = axes('Position', ax1_pos, ...
                'YLim', xl, ...
                'XAxisLocation', 'bottom', ...
                'YAxisLocation', 'left', ...
                'Color', 'none', ...
                'XLim', xl);
            xlabel(strcat(['Simulated ', LAB{k}]));
            ylabel(strcat(['Estimated ', LAB{k}]));

            hold on

            X = squeeze(sims.(mdl)(:, k, :));
            Y = squeeze(est.(mdl)(:, k, :));

            plot(ax2, xl, xl,':k',...
                'LineWidth', 2)
            plot(ax2, X(:), Y(:), 'o', ...
                'MarkerFaceColor', [1, 1, 1], ...
                'MarkerEdgeColor', [0, 0, 0])

            [b,~,stats]        = glmfit(X(:), Y(:), 'normal');
            STORE_REG(k).b     = b;
            STORE_REG(k).stats = stats;

            XX                 = linspace(min(X(:)), max(X(:)), 1000);
            [Yf, Yl, Yh]       = glmval(b, XX, 'identity', stats, 'confidence', 0.95);
            XXX                = sortrows([XX', Yf, Yf - Yl, Yf + Yh], 1);

            Xfill = [XXX(:, 1); flipud(XXX(:, 1))];
            fill(Xfill, [XXX(:, 3); flipud(XXX(:, 4))], .7 * [1, 1, 1], 'EdgeColor', 'none', ...
                'Parent', ax2)
            alpha(0.5)
            hModel =   plot(ax2, XXX(:, 1), XXX(:, 2), '-', ...
                'Color', .5 * [1,0,0], ...
                'LineWidth', 2);

            set(ax2, 'Position', ax1_pos)

        end
    end
    %----------------------------------------------------------------------


    %% --------------PLOT REGRESSION BETAS FROM PARAMETER RECOVERY ANALYSIS
    if plot_recov(3) == 1
        figure('Units', 'pixels', ...
            'Position', [400, 200, 200, 350], ...
            'Color', [1, 1, 1]);

        switch mdl
            case 'Q_std'
                LAB = {'\beta', '\alpha'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                sp1 = 1;
                if length(LAB) > 2
                    sp2 = 3;
                else
                    sp2 = 2;
                end
            case 'Q_std_cp'
                LAB = {'\beta', '\alpha'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if model_tau == 1
                    LAB = [LAB, '\tau'];
                end
                LAB = [LAB, '\phi'];
                if length(LAB) > 4
                    sp1 = 2;
                    sp2 = 3;
                elseif (length(LAB) > 3) && (length(LAB) < 5)
                    sp1 = 2;
                    sp2 = 2;
                else
                    sp1 = 1;
                    sp2 = 3;
                end
            case 'Q_std_asym'
                LAB = {'\beta', '\alpha^+', '\alpha^-'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if length(LAB) > 3
                    sp1 = 2;
                    sp2 = 2;
                else
                    sp1 = 1;
                    sp2 = 3;
                end
            case 'Q_std_asym_cp'
                LAB = {'\beta', '\alpha^+', '\alpha^-'};
                if model_y == 1
                    LAB = [LAB, '\gamma'];
                end
                if model_tau == 1
                    LAB = [LAB, '\tau'];
                end
                LAB = [LAB, '\phi'];
                if length(LAB) > 4
                    sp1 = 2;
                    sp2 = 3;
                else
                    sp1 = 2;
                    sp2 = 2;
                end
        end

        for k = 1:nfpm(ii)

            mtp = STORE_REG(k).stats.beta;
            stp = STORE_REG(k).stats.se;
            subplot(sp1, sp2, k)
            hold on
            bar(mtp, 'FaceColor', .9 .* [1 , 1, 1])
            errorbar(mtp,stp, 'k', 'LineStyle', 'none')
            set(gca, 'YLim', [-0.5, 1.5], ...
                'XLim',[0, 3], ...
                'XTick', [1, 2], ...
                'XTickLabel', {'\beta_0', '\beta_1'})
            ylabel(LAB{k});
            sgtitle(mdl, 'Interpreter', 'none');
        end
    end
    %----------------------------------------------------------------------


    %% ----------------------PLOT PARAMETER CORRELATIONS (CONFUSION MATRIX)
    switch ii
        case 1
            % correlation matrix
            mean_r_diag = nan(n_mdl,1);
            mean_r_ndiag = nan(n_mdl,1);
            % explained variance matrix
            mean_r2_diag = nan(n_mdl,1);
            mean_r2_ndiag = nan(n_mdl,1);
    end

    mat_r = squeeze(mean(r.(mdl),3));
    mat_r2 = squeeze(mean(R2.(mdl),3));

    % plots
    if plot_recov(4) == 1
        for k = 1:2

            figure('Units', 'pixels', ...
                'Position', [400,200,450,350]);
            set(gcf, 'Color', [1,1,1]);

            switch k
                case 1
                    colormap(parula);
                    lbl = 'Pearson correlation (r)';
                    cax = [-1,1];
                    rmat_avg = mat_r;
                case 2
                    colormap(flipud(gray));
                    lbl = 'Explained variance (R^2)';
                    cax = [0,1];
                    r2mat_avg = mat_r2;
            end

            imagesc(flipud(mat_r));
            xlabel('Parameter');
            ylabel('Parameter');
            set(gca, 'XTickLabel', LAB, 'XTick', 1:length(LAB), ...
                'YTickLabel', fliplr(LAB), 'YTick', 1:length(LAB));
            c = colorbar;
            c.Label.String = lbl;
            caxis(cax);
        end

        % AVERAGE ACROSS PARAMETERS
        % correlations
        r_diag = eye(length(rmat_avg)).*rmat_avg;
        r_diag(r_diag == 0) = NaN;
        mean_r_diag(ii) = mean(r_diag(:), 'omitnan');

        r_ndiag = (ones(length(rmat_avg))-eye(length(rmat_avg))).*rmat_avg;
        r_ndiag(r_ndiag == 0) = NaN;
        mean_r_ndiag(ii) = mean(r_ndiag(:), 'omitnan');

        % explained variance
        r2_diag = eye(length(r2mat_avg)).*r2mat_avg;
        r2_diag(r2_diag == 0) = NaN;
        mean_r2_diag(ii) = mean(r2_diag(:), 'omitnan');

        r2_ndiag = (ones(length(r2mat_avg))-eye(length(r2mat_avg))).*r2mat_avg;
        r2_ndiag(r2_ndiag == 0) = NaN;
        mean_r2_ndiag(ii) = mean(r2_ndiag(:), 'omitnan');
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------
end