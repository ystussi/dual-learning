function plot_param(fit, mdl)
%% ---------------------PLOT THE PARAMETER DISTRIBUTIONS FOR THE POPULATION

%--------------------------------------------------------------------------
% INPUTS:
%   fit  - fit data
%   mdl  - model fitted
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
% INVERSE TEMPERATURE (BETA)
if isfield(fit.(mdl), 'beta')
    p.beta = fit.(mdl).beta';
end

% LEARNING RATES (LR)
if isfield(fit.(mdl), 'lr')
    p.lr = fit.(mdl).lr';
elseif isfield(fit.(mdl), 'lr_ppe')
    p.lr = [fit.(mdl).lr_ppe, fit.(mdl).lr_npe]';
end

% DISCOUNT FACTOR
if isfield(fit.(mdl), 'y')
    p.y = fit.(mdl).y';
end

% CHOICE PERSEVERATION
% choice trace accumulation rate (tau)
if isfield(fit.(mdl), 'tau')
    p.tau = fit.(mdl).tau';
end
% choice trace decision bias
if isfield(fit.(mdl), 'phi')
    p.phi = fit.(mdl).phi';
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------------PLOT
% NUMBER OF SUBPLOTS
p_fn = fieldnames(p); 
m    = numel(p_fn);

% CREATE PLOT
figure

for i = 1:m
    subplot(1,m,i);
    switch p_fn{i}
        case 'beta' % INVERSE TEMPERATURE
            barScatter(p.beta, []); box off;
            ylabel('estimated inverse temperature (\beta)');
            ylim([0, 50]);
            set(gca, 'XTickLabel', '\beta');
        case 'lr' % LEARNING RATE
            barScatter(p.lr, []); box off;
            ylabel('estimated learning rate (\alpha)');
            ylim([0, 1]); 
            if isfield(fit.(mdl), 'lr')
                set(gca, 'XTickLabel', '\alpha');
            elseif isfield(fit.(mdl), 'lr_ppe')
                set(gca, 'XTickLabel', {'\alpha^{+}', '\alpha^{-}'});
            end
        case 'y' % DISCOUNT FACTOR
            barScatter(p.y, []); box off;
            ylabel('estimated discount factor (\gamma)');
            ylim([0, 1]);
            set(gca, 'XTickLabel', '\gamma');
        case 'tau' % CHOICE TRACE ACCUMULATION RATE
            barScatter(p.tau, []); box off;
            ylabel('estimated choice trace accumulation rate (\tau)');
            ylim([0, 1]);
            set(gca, 'XTickLabel', '\tau');
        case 'phi' % CHOICE TRACE DECISION BIAS
            barScatter(p.phi, []); box off;
            ylabel('estimated choice trace decision bias (\phi)');
            ylim([-5, 5]);
            set(gca, 'XTickLabel', '\phi');
    end
end
% TITLE
sgtitle(mdl);
%--------------------------------------------------------------------------
end