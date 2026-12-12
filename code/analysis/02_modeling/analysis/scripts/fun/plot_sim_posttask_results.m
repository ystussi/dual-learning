function plot_sim_posttask_results(data, c_data, mdl)
%% -------------------------PLOT Q MODEL PREDICTIONS FOR POST-LEARNING TASK

%--------------------------------------------------------------------------
% INPUTS:
%   data    - participants data
%   c_data  - participants' choice data
%   mdl     - model
%--------------------------------------------------------------------------


%% ---------------------COMPUTE CENTRAL TENDENCY AND VARIABILITY STATISTICS
% COMPUTE MEANS BY CONDITIONS
choice_m.(mdl).val_75 = mean(c_data.(mdl).val_75,1:3);
choice_m.(mdl).val_25 = mean(c_data.(mdl).val_25,1:3);
choice_m.(mdl).deval_75 = mean(c_data.(mdl).deval_75,1:3);
choice_m.(mdl).deval_25 = mean(c_data.(mdl).deval_25,1:3);

choice_mean = [choice_m.(mdl).val_75, choice_m.(mdl).val_25, ...
    choice_m.(mdl).deval_75, choice_m.(mdl).deval_25];

% COMPUTE SDs
choice_sd.(mdl).val_75 = mean(std(c_data.(mdl).val_75),1:3);
choice_sd.(mdl).val_25 = mean(std(c_data.(mdl).val_25),1:3);
choice_sd.(mdl).deval_75 = mean(std(c_data.(mdl).deval_75),1:3);
choice_sd.(mdl).deval_25 = mean(std(c_data.(mdl).deval_25),1:3);

% COMPUTE SEs
choice_se.(mdl).val_75 = choice_sd.(mdl).val_75/sqrt(length(data)*length(data(1).(mdl)));
choice_se.(mdl).val_25 = choice_sd.(mdl).val_25/sqrt(length(data)*length(data(1).(mdl)));
choice_se.(mdl).deval_75 = choice_sd.(mdl).deval_75/sqrt(length(data)*length(data(1).(mdl)));
choice_se.(mdl).deval_25 = choice_sd.(mdl).deval_25/sqrt(length(data)*length(data(1).(mdl)));

choice_sem = [choice_se.(mdl).val_75, choice_se.(mdl).val_25, ...
    choice_se.(mdl).deval_75, choice_se.(mdl).deval_25];
%--------------------------------------------------------------------------


%% -------------------------------------------------------------CREATE PLOT
figure;
x = 1:length(choice_mean);
bar(x, choice_mean);
hold on
err = errorbar(x, choice_mean, choice_sem, choice_sem);
err.Color = [0 0 0 0];
set(gca, 'XTick', 1:length(x), 'XTickLabel', {...
    'valued_{high}', 'valued_{low}', ...
    'devalued_{high}', 'devalued_{low}'}, ...
    'FontSize', 14, 'YLim', [0 1]);
ylabel('Proportion of choices', 'FontSize', 14);
%title('POST-LEARNING CHOICE TASK', 'FontSize', 14);
hold off

% TITLE
switch mdl
    case 'Q_std'
        txt = 'Q_{std}';
    case 'Q_std_asym'
        txt = 'asymmetric Q_{std}';
    case 'Q_std_cp'
        txt = 'Q_{std} with choice perseveration';
    case 'Q_std_asym_cp'
        txt = 'asymmetric Q_{std} with choice perseveration';
end
%sgtitle(txt);
sgtitle(['POST-LEARNING CHOICE TASK,', newline, 'model: ', txt]);
%--------------------------------------------------------------------------
end