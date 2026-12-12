function plot_sim_posttask_results_comp(data, c_data, mdls)
%% -------------------------PLOT Q MODEL PREDICTIONS FOR POST-LEARNING TASK

%--------------------------------------------------------------------------
% INPUTS:
%    data    - participants data
%    c_data  - participants' choice data during post-learning task
%    mdls    - models to compare
%--------------------------------------------------------------------------


%% ------------------------------------------------------------------MODELS
for m = 1:numel(mdls)

    mdl = mdls{m};

    %% -----------------COMPUTE CENTRAL TENDENCY AND VARIABILITY STATISTICS
    % COMPUTE MEANS BY CONDITION
    choice_m.(mdl).val_75 = mean(c_data.(mdl).val_75,1:3);
    choice_m.(mdl).val_25 = mean(c_data.(mdl).val_25,1:3);
    choice_m.(mdl).deval_75 = mean(c_data.(mdl).deval_75,1:3);
    choice_m.(mdl).deval_25 = mean(c_data.(mdl).deval_25,1:3);

    choice_mean.(mdl) = [choice_m.(mdl).val_75, choice_m.(mdl).val_25, ...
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

    choice_sem.(mdl) = [choice_se.(mdl).val_75, choice_se.(mdl).val_25, ...
    choice_se.(mdl).deval_75, choice_se.(mdl).deval_25];
    %----------------------------------------------------------------------
end


%% -------------------------------------------------------------------PLOTS
% CREATE PLOT
figure;

% BARPLOT INFO
y = [choice_mean.(mdls{1}); choice_mean.(mdls{2})];
sem = [choice_sem.(mdls{1}); choice_sem.(mdls{2})];
b = bar(y, 'grouped');
b(1).FaceColor = [75/255 0/255 130/255];
b(2).FaceColor = [128/255 0/255 128/255];
b(3).FaceColor = [255/255 140/255 0/255];
b(4).FaceColor = [255/255 215/255 0/255];
hold on
% calculate number of groups and of bars in each group
[ngroups, nbars] = size(y);
% get the x coordinate of the bars
x = nan(nbars, ngroups);
for i = 1:nbars
    x(i,:) = b(i).XEndPoints;
end
% errorbars
errorbar(x', y, sem, 'k', 'LineStyle', 'none');
% axis labels
set(gca, 'XTick', 1:size(y,1), 'XTickLabel', {...
    mdls{1}, mdls{2}}, ...
    'FontSize', 14, 'YLim', [0 1], ...
    'TickLabelInterpreter', 'none');
ylabel('Proportion of choices', 'FontSize', 14);
% legend
legend(b, 'valued_{high}', 'valued_{low}', 'devalued_{high}', 'devalued_{low}');
hold off
%--------------------------------------------------------------------------
end