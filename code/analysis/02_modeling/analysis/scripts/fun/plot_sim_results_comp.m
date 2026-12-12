function plot_sim_results_comp(data, mdls)
%% ------------------------------------------------PLOT Q MODEL PREDICTIONS

%--------------------------------------------------------------------------
% INPUTS:
%   data    - participants data
%   mdls    - models
%--------------------------------------------------------------------------


%% ------------------------------------------------------------------MODELS
for m = 1:numel(mdls)
   
    mdl = mdls{m};

    %% -----------------------------------------EXTRACT DATA BY PARTICIPANT
    for i = 1:length(data)

        for s = 1:length(data(i).(mdl))

            %-----------------------------------------EXTRACT DATA BY CONDITION
            % INDICES
            i_val.(mdl) = strcmp(data(i).(mdl)(s).out_data.condition, 'valued');
            i_deval.(mdl) = strcmp(data(i).(mdl)(s).out_data.condition, 'devalued');

            % ENTER CHOICE AT STAGE 1
            c_enter_val.(mdl)(:,s,i) = data(i).(mdl)(s).out_data.stage1_enter(i_val.(mdl)==1);
            c_enter_deval.(mdl)(:,s,i) = data(i).(mdl)(s).out_data.stage1_enter(i_deval.(mdl)==1);

            % OPTIMAL CHOICE AT STAGE 2
            c_opt_val.(mdl)(:,s,i) = data(i).(mdl)(s).out_data.stage2_choice_optimal(i_val.(mdl)==1);
            c_opt_deval.(mdl)(:,s,i) = data(i).(mdl)(s).out_data.stage2_choice_optimal(i_deval.(mdl)==1);
        end
    end

    %% -------------------------------------------------COMPUTE MEANS & SDs

    %----TRIAL-BY-TRIAL ENTER CHOICE AT STAGE 1 & OPTIMAL CHOICE AT STAGE 2
    % MEANS
    % stage 1
    c_enter.m_val.(mdl) = mean(c_enter_val.(mdl),2:3);
    c_enter.m_deval.(mdl) = mean(c_enter_deval.(mdl),2:3);
    % c_enter_m = [c_enter.m_val, c_enter.m_deval];

    % stage 2
    c_opt.m_val.(mdl) = mean(c_opt_val.(mdl),2:3,'omitnan');
    c_opt.m_deval.(mdl) = mean(c_opt_deval.(mdl),2:3,'omitnan');
    % c_opt_m = [c_opt.m_val, c_opt.m_deval];

    % MEAN STANDARD DEVIATIONS
    % stage 1
    c_enter.sd_val.(mdl) = mean(std(c_enter_val.(mdl)),2:3);
    c_enter.sd_deval.(mdl) = mean(std(c_enter_deval.(mdl)),2:3);

    % stage 2
    c_opt.sd_val.(mdl) = mean(std(c_opt_val.(mdl),'omitnan'),2:3);
    c_opt.sd_deval.(mdl) = mean(std(c_opt_deval.(mdl),'omitnan'),2:3);

    % MEAN STANDARD ERRORS
    % stage 1
    c_enter.se_val.(mdl) = c_enter.sd_val.(mdl)/sqrt(length(data)*length(data(i).(mdl)));
    c_enter.se_deval.(mdl) = c_enter.sd_deval.(mdl)/sqrt(length(data)*length(data(i).(mdl)));
    % c_enter_se = [c_enter.se_val, c_enter.se_deval];

    % stage 2
    c_opt.se_val.(mdl) = c_opt.sd_val.(mdl)/sqrt(length(data)*length(data(i).(mdl)));
    c_opt.se_deval.(mdl) = c_opt.sd_deval.(mdl)/sqrt(length(data)*length(data(i).(mdl)));
    % c_opt_se = [c_opt.se_val, c_opt.se_deval];
end

%% -------------------------------------------------------------------PLOTS
% TRIALS PER CONDITION
n_trials = length(c_enter.m_val.(mdl));

% PLOT INFO
x = 1:n_trials;
x = x(:);
% stage 1
%----model 1
y111 = c_enter.m_val.(mdls{1});
y111_lb = c_enter.m_val.(mdls{1}) - c_enter.se_val.(mdls{1});
y111_ub = c_enter.m_val.(mdls{1}) + c_enter.se_val.(mdls{1});
y112 = c_enter.m_deval.(mdls{1});
y112_lb = c_enter.m_deval.(mdls{1}) - c_enter.se_deval.(mdls{1});
y112_ub = c_enter.m_deval.(mdls{1}) + c_enter.se_deval.(mdls{1});
%----model 2
y121 = c_enter.m_val.(mdls{2});
y121_lb = c_enter.m_val.(mdls{2}) - c_enter.se_val.(mdls{2});
y121_ub = c_enter.m_val.(mdls{2}) + c_enter.se_val.(mdls{2});
y122 = c_enter.m_deval.(mdls{2});
y122_lb = c_enter.m_deval.(mdls{2}) - c_enter.se_deval.(mdls{2});
y122_ub = c_enter.m_deval.(mdls{2}) + c_enter.se_deval.(mdls{2});

% stage 2
%----model 1
y211 = c_opt.m_val.(mdls{1});
y211_lb = c_opt.m_val.(mdls{1}) - c_opt.se_val.(mdls{1});
y211_ub = c_opt.m_val.(mdls{1}) + c_opt.se_val.(mdls{1});
y212 = c_opt.m_deval.(mdls{1});
y212_lb = c_opt.m_deval.(mdls{1}) - c_opt.se_deval.(mdls{1});
y212_ub = c_opt.m_deval.(mdls{1}) + c_opt.se_deval.(mdls{1});
%----model 2
y221 = c_opt.m_val.(mdls{2});
y221_lb = c_opt.m_val.(mdls{2}) - c_opt.se_val.(mdls{2});
y221_ub = c_opt.m_val.(mdls{2}) + c_opt.se_val.(mdls{2});
y222 = c_opt.m_deval.(mdls{2});
y222_lb = c_opt.m_deval.(mdls{2}) - c_opt.se_deval.(mdls{2});
y222_ub = c_opt.m_deval.(mdls{2}) + c_opt.se_deval.(mdls{2});


% CREATE PLOT
figure;

% SUBPLOTS
n_subplot = 2;

%---------------------------------------------------ENTER CHOICE AT STAGE 1
subplot(1,n_subplot,1);
xline(n_trials/2,':');
line111_se = patch([x; x(end:-1:1); x(1)], [y111_lb; y111_ub(end:-1:1); y111_lb(1)], 'r');
alpha(line111_se, .25);
hold on
set(line111_se, 'facecolor', [0 0 1], 'edgecolor', 'none');
line111 = plot(y111, '-b');
set(line111, 'LineWidth', 2);
line112_se = patch([x; x(end:-1:1); x(1)], [y112_lb; y112_ub(end:-1:1); y112_lb(1)], 'r');
alpha(line112_se, .25);
hold on
set(line112_se, 'facecolor', [0 1 1], 'edgecolor', 'none');
line112 = plot(y112, '-c');
set(line112, 'LineWidth', 2);
line121_se = patch([x; x(end:-1:1); x(1)], [y121_lb; y121_ub(end:-1:1); y121_lb(1)], 'r');
alpha(line121_se, .25);
hold on
set(line121_se, 'facecolor', [1 0 0], 'edgecolor', 'none');
line121 = plot(y121, '-r');
set(line121, 'LineWidth', 2);
line122_se = patch([x; x(end:-1:1); x(1)], [y122_lb; y122_ub(end:-1:1); y122_lb(1)], 'r');
alpha(line122_se, .25);
hold on
set(line122_se, 'facecolor', [1 0 1], 'edgecolor', 'none');
line122 = plot(y122, '-m');
set(line122, 'LineWidth', 2);
xlim([0, n_trials]);
ylim([0, 1]);
xlabel('trials');
ylabel('Proportion of enter');
legend([line111, line112, line121, line122], [mdls{1}, ' valued casino'], [mdls{1}, ' (to-be-)devalued casino'], ...
    [mdls{2}, ' valued casino'], [mdls{2}, ' (to-be-)devalued casino'], 'Interpreter', 'none');
title('ENTER CHOICE AT STAGE 1');
hold off

%---------------------------------------------------------CHOICE AT STAGE 2
subplot(1,n_subplot,2);
xline(n_trials/2,':');
line211_se = patch([x; x(end:-1:1); x(1)], [y211_lb; y211_ub(end:-1:1); y211_lb(1)], 'r');
alpha(line211_se, .25);
hold on
set(line211_se, 'facecolor', [0 0 1], 'edgecolor', 'none');
line211 = plot(y211, '-b');
set(line211, 'LineWidth', 2);
line212_se = patch([x; x(end:-1:1); x(1)], [y212_lb; y212_ub(end:-1:1); y212_lb(1)], 'r');
alpha(line212_se, .25);
hold on
set(line212_se, 'facecolor', [0 1 1], 'edgecolor', 'none');
line212 = plot(y212, '-c');
set(line212, 'LineWidth', 2);
line221_se = patch([x; x(end:-1:1); x(1)], [y221_lb; y221_ub(end:-1:1); y221_lb(1)], 'r');
alpha(line221_se, .25);
hold on
set(line221_se, 'facecolor', [1 0 0], 'edgecolor', 'none');
line221 = plot(y221, '-r');
set(line221, 'LineWidth', 2);
line222_se = patch([x; x(end:-1:1); x(1)], [y222_lb; y222_ub(end:-1:1); y222_lb(1)], 'r');
alpha(line222_se, .25);
hold on
set(line222_se, 'facecolor', [1 0 1], 'edgecolor', 'none');
line222 = plot(y222, '-m');
set(line222, 'LineWidth', 2);
xlim([0, n_trials]);
ylim([0, 1]);
xlabel('trials');
ylabel('Proportion of high-value option choice');
legend([line211, line212, line221, line222], [mdls{1}, ' valued casino'], [mdls{1}, ' (to-be-)devalued casino'], ...
    [mdls{2}, ' valued casino'], [mdls{2}, ' (to-be-)devalued casino'], 'Interpreter', 'none');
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
% sgtitle(txt);
end
