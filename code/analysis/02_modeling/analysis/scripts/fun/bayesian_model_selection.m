function [bms_results, bms_bic_results, bms_aic_results, bms] = bayesian_model_selection(fit_results, log_indices, plot_pxp)
%% ------------------------------------------------BAYESIAN MODEL SELECTION

%--------------------------------------------------------------------------
% INPUTS:
%   fitResults  - results from the fitting procedure
%   log_indices - log used for AIC and BIC (0 = log-likelihood, 1 = log
%                 posterior probability)
%   plot_pxp    - plot protected exceedence probability from Bayesian model
%                 selection
%--------------------------------------------------------------------------
% OUTPUTS:
%   bms_results - results from Bayesian model selection using log posterior
%   bms_bic_results - results from BMS using BIC
%   bms_aic_results - results from BMS using AIC
%   bms         - structure for BMS
%--------------------------------------------------------------------------

%% ---------------------------------------------------------INPUT ARGUMENTS
if nargin < 2||isempty(log_indices)
    log_indices = 0;
end

if nargin < 3||isempty(plot_pxp)
    plot_pxp = 1;
end
%--------------------------------------------------------------------------


%% -------------------------------------------CREATE DATA STRUCTURE FOR BMS
models = fieldnames(fit_results);

for m = 1:length(models)

    mdl = models{m};

    for s = 1:length(fit_results.(mdl).loglik)

        switch mdl
            case 'random'
                bms.(mdl).K = 0; % number of estimated parameters
                bms.(mdl).logpost(1,s) = fit_results.(mdl).loglik(1,s); % LPP
            otherwise
                bms.(mdl).K = fit_results.(mdl).K; % number of estimated parameters
                bms.(mdl).logpost(1,s) = fit_results.(mdl).logpost(1,s); % LPP
                bms.(mdl).H{1,s} = fit_results.(mdl).H{s}; % Hessians
        end

        % log likelihood
        bms.(mdl).loglik(1,s)  = fit_results.(mdl).loglik(1,s);

        % AIC & BIC
        switch log_indices
            case 1 % use AIC and BIC computed based on LPP
                bms.(mdl).aic(1,s) = fit_results.(mdl).aic_lpp(1,s);
                bms.(mdl).bic(1,s) = fit_results.(mdl).bic_lpp(1,s);
            otherwise
                bms.(mdl).aic(1,s) = fit_results.(mdl).aic_ll(s,1);
                bms.(mdl).bic(1,s) = fit_results.(mdl).bic_ll(s,1);
        end
        bms.(mdl).aic_ll(1,s) = fit_results.(mdl).aic_ll(s);
        bms.(mdl).bic_ll(1,s) = fit_results.(mdl).bic_ll(s);
        bms.(mdl).aic_lpp(1,s) = fit_results.(mdl).aic_lpp(s);
        bms.(mdl).bic_lpp(1,s) = fit_results.(mdl).bic_lpp(s);
    end
end
%--------------------------------------------------------------------------


%% ----------------------------PREPARE DATA STRUCTURE FOR MFIT_BMS FUNCTION
% REMOVE RANDOM MODEL
if isfield(bms, 'random')
    bms2 = rmfield(bms, 'random');
else
    bms2 = bms;
end

% PREPARE STRUCTURE
for j = 1:length(fieldnames(bms2))

    names = fieldnames(bms2);
    name = char(cellstr(names(j)));
    databms(j) = bms2.(name);

end
%--------------------------------------------------------------------------


%% -------------------------------------------------------------COMPUTE BMS
% LAPLACE APPROXIMATION (if Hessians not degenerate, BIC otherwise)
bms_results = mfit_bms(databms, 0);

% BIC
bms_bic_results = mfit_bms(databms, 1);

% AIC
% change bic to aic
databms2 = databms;
for j = 1:length(databms2)
    databms2(j).bic = databms2(j).aic;
end
bms_aic_results = mfit_bms(databms2, 1);
%--------------------------------------------------------------------------


%% --------------------------------------------------PLOT BMS RESULTS (PXP)
if plot_pxp
    % LAPLACE APPROXIMATION 
    figure
    bar(bms_results.pxp); colormap bone;
    set(gca, 'XTick', 1:length(names), 'XTickLabel', names', ...
        'FontSize', 14, 'YLim', [0 1]);
    ylabel('Protected exceedance probability', 'FontSize', 14);
    title('Bayesian model selection', 'FontSize', 14);

    % BIC
    figure
    bar(bms_bic_results.pxp); colormap bone;
    set(gca, 'XTick', 1:length(names), 'XTickLabel', names', ...
        'FontSize', 14, 'YLim', [0 1]);
    ylabel('Protected exceedance probability', 'FontSize', 14);
    title('Bayesian model selection (BIC)', 'FontSize', 14);

    % AIC
    figure
    bar(bms_aic_results.pxp); colormap bone;
    set(gca, 'XTick', 1:length(names), 'XTickLabel', names', ...
        'FontSize', 14, 'YLim', [0 1]);
    ylabel('Protected exceedance probability', 'FontSize', 14);
    title('Bayesian model selection (AIC)', 'FontSize', 14);
end
%--------------------------------------------------------------------------
end