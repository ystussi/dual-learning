function plot_fit_results(fit)
%% ------------------------------------------------PLOT Q MODEL PREDICTIONS

%--------------------------------------------------------------------------
% INPUTS:
%   fit     - results from model fitting
%--------------------------------------------------------------------------


%% ----------------------------------------------EXTRACT MODELS INFORMATION
models = fieldnames(fit);


%% ---------------------------------------------EXTRACT DATA BY PARTICIPANT
for i = 1:length(models)

    % MODEL INFORMATION
    mdl = models{i};
    
    for s = 1:length(fit.(mdl).latents)
        
        %-----------------------------------------EXTRACT DATA BY CONDITION
        % INDICES
        i_val = strcmp(fit.(mdl).latents(s).out_data.condition, 'valued');
        i_deval = strcmp(fit.(mdl).latents(s).out_data.condition, 'devalued');
        
        % ENTER CHOICE AT STAGE 1
        c_enter_val(:,s,i) = fit.(mdl).latents(s).out_data.stage1_enter(i_val==1);
        c_enter_deval(:,s,i) = fit.(mdl).latents(s).out_data.stage1_enter(i_deval==1);

        % OPTIMAL CHOICE AT STAGE 2
        c_opt_val(:,s,i) = fit.(mdl).latents(s).out_data.stage2_choice_optimal(i_val==1);
        c_opt_deval(:,s,i) = fit.(mdl).latents(s).out_data.stage2_choice_optimal(i_deval==1);
    end
end


%% -----------------------------------------------------COMPUTE MEANS & SDs

%------------------------------------TRIAL-BY-TRIAL ENTER CHOICE AT STAGE 1
% MEANS
% stage 1
c_enter.m_val = mean(c_enter_val,2:3);
c_enter.m_deval = mean(c_enter_deval,2:3);
% c_enter_m = [c_enter.m_val, c_enter.m_deval];

% stage 2
c_opt.m_val = mean(c_opt_val,2:3,'omitnan');
c_opt.m_deval = mean(c_opt_deval,2:3,'omitnan');
% c_opt_m = [c_opt.m_val, c_opt.m_deval];

% MEAN STANDARD DEVIATIONS
% stage 1
c_enter.sd_val = mean(std(c_enter_val),2:3);
c_enter.sd_deval = mean(std(c_enter_deval),2:3);

% stage 2
c_opt.sd_val = mean(std(c_opt_val,'omitnan'),2:3);
c_opt.sd_deval = mean(std(c_opt_deval,'omitnan'),2:3);

% MEAN STANDARD ERRORS
% stage 1
c_enter.se_val = c_enter.sd_val/sqrt(size(fit.(mdl),2));
c_enter.se_deval = c_enter.sd_deval/sqrt(size(fit.(mdl),2));
% c_enter_se = [c_enter.se_val, c_enter.se_deval];

% stage 2
c_opt.se_val = c_opt.sd_val/sqrt(size(fit.(mdl),2));
c_opt.se_deval = c_opt.sd_deval/sqrt(size(fit.(mdl),2));
% c_opt_se = [c_opt.se_val, c_opt.se_deval];


%% -------------------------------------------------------------------PLOTS
% TRIALS PER CONDITION
n_trials = length(c_enter.m_val);

% PLOT INFO
x = 1:n_trials;
x = x(:);
% stage 1
y1 = c_enter.m_val;
y1_lb = c_enter.m_val - c_enter.se_val;
y1_ub = c_enter.m_val + c_enter.se_val;
y2 = c_enter.m_deval;
y2_lb = c_enter.m_deval - c_enter.se_deval;
y2_ub = c_enter.m_deval + c_enter.se_deval;
% stage 2
y21 = c_opt.m_val;
y21_lb = c_opt.m_val - c_opt.se_val;
y21_ub = c_opt.m_val + c_opt.se_val;
y22 = c_opt.m_deval;
y22_lb = c_opt.m_deval - c_opt.se_deval;
y22_ub = c_opt.m_deval + c_opt.se_deval;

% CREATE PLOT
figure;

% SUBPLOTS
n_subplot = 2;

%---------------------------------------------------ENTER CHOICE AT STAGE 1
subplot(1,n_subplot,1);
xline(n_trials/2,':');
line1_se = patch([x; x(end:-1:1); x(1)], [y1_lb; y1_ub(end:-1:1); y1_lb(1)], 'r');
alpha(line1_se, .25);
hold on
set(line1_se, 'facecolor', [0 0 1], 'edgecolor', 'none');
line1 = plot(y1, '-b');
set(line1, 'LineWidth', 2);
line2_se = patch([x; x(end:-1:1); x(1)], [y2_lb; y2_ub(end:-1:1); y2_lb(1)], 'r');
alpha(line2_se, .25);
hold on
set(line2_se, 'facecolor', [0 1 0], 'edgecolor', 'none');
line2 = plot(y2, '-g');
set(line2, 'LineWidth', 2);
xlim([0, n_trials]);
ylim([0, 1]);
xlabel('trials');
ylabel('Proportion of enter');
legend([line1, line2], 'valued casino', '(to-be-)devalued casino');
title('ENTER CHOICE AT STAGE 1');
hold off

%---------------------------------------------------------CHOICE AT STAGE 2
subplot(1,n_subplot,2);
xline(n_trials/2,':');
line1_se = patch([x; x(end:-1:1); x(1)], [y21_lb; y21_ub(end:-1:1); y21_lb(1)], 'r');
alpha(line1_se, .25);
hold on
set(line1_se, 'facecolor', [0 0 1], 'edgecolor', 'none');
line1 = plot(y21, '-b');
set(line1, 'LineWidth', 2);
line2_se = patch([x; x(end:-1:1); x(1)], [y22_lb; y22_ub(end:-1:1); y22_lb(1)], 'r');
alpha(line2_se, .25);
hold on
set(line2_se, 'facecolor', [0 1 0], 'edgecolor', 'none');
line2 = plot(y22, '-g');
set(line2, 'LineWidth', 2);
xlim([0, n_trials]);
ylim([0, 1]);
xlabel('trials');
ylabel('Proportion of high-value option choice');
legend([line1, line2], 'valued casino', '(to-be-)devalued casino');
title('CHOICE AT STAGE 2');
hold off

%---------------------------------------------------------------------TITLE
% switch mdl
%     case 'Q_std'
%         txt = 'Q_{std}';
%     case 'Q_std_cp'
%         txt = 'Q_{std} with choice perseveration';
%     case 'Q_std_asym'
%         txt = 'asymmetric Q_{std}';
%     case 'Q_std_asym_cp'
%         txt = 'asymmetric Q_{std} with choice perseveration';
% end
txt = 'Behavioral choices';
sgtitle(txt);
end