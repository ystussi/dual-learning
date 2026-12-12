function [data, data_choice] = create_datastruct()
%% ------------------------CREATE DATA STRUCTURE FOR COMPUTATIONAL MODELING

%--------------------------------------------------------------------------
% OUTPUTS:
%   data        - data structure in .mat for the information-seeking task
%   data_choice - data structure in .mat for the post-learning choice task
%--------------------------------------------------------------------------


%% ---------------------------------------------------------CLEAR WORKSPACE
clear; close all; clc;
%--------------------------------------------------------------------------


%% ------------------------------------------------------------DEFINE PATHS
% FILE DIRECTORY
directory.file = fileparts(which('create_datastruct.m'));

% HOME DIRECTORY
directory.home = extractBefore(directory.file, ['analysis', filesep, 'scripts']);

% DATA DIRECTORY
directory.data = fullfile(directory.home, 'data');
%--------------------------------------------------------------------------


%% -----------------------------------------------------------------OPTIONS
% CREATE DATA STRUCTURE [0 = no, 1 = yes]
run_tasklearn = 1; % create data structure for two-step decision-making task
run_taskchoice = 1; % create data structure for post-learning choice task

% SAVEDATA
save_tasklearn = 1;
save_taskchoice = 1;
%--------------------------------------------------------------------------


%% ----------------------------------------------------------------DATASETS
% DATA FILENAMES
data_file = fullfile(directory.data, 'dupale_exp1_task-learn_data.tsv');
data_choice_file = fullfile(directory.data, 'dupale_exp1_task-choice_data.tsv');

% LOAD DATA
if ~exist(data_file, 'file')
    message = sprintf('%s does not exist', data_file);
    uiwait(warndlg(message));
elseif ~exist(data_choice_file, 'file')
    message = sprintf('%s does not exist', data_choice_file);
    uiwait(warndlg(message));
else
    data_long = readtable(data_file, 'FileType', 'text', 'Delimiter', '\t');
    data_choice_long = readtable(data_choice_file, 'FileType', 'text', 'Delimiter', '\t');
end
%--------------------------------------------------------------------------


%-------------------------------%
% TWO-STEP DECISION-MAKING TASK %
%-------------------------------%

if run_tasklearn == 1
    %% -------------------------------------------INITIALIZE DATA STRUCTURE
    % NUMBER OF TRIALS BY PARTICIPANT
    n_trial = max(data_long.trial);

    % PREALLOCATE STRUCTURE
    data = repmat(struct('participant_id', strings(n_trial,1),...
        'onset', nan(n_trial,1),...
        'block', nan(n_trial,1),...
        'trial', nan(n_trial,1),...
        'trial_cond_count', nan(n_trial,1),...
        'condition', strings(n_trial,1),...
        'phase', strings(n_trial,1),...
        'casino_door', nan(n_trial,1),...
        'stage1_left', strings(n_trial,1),...
        'stage1_right', strings(n_trial,1),...
        'stage1_choice', nan(n_trial,1),...
        'stage1_enter', nan(n_trial,1),...
        'stage1_out', nan(n_trial,1),...
        'stage1_rt', nan(n_trial,1),...
        'stage2_left', nan(n_trial,1),...
        'stage2_right', nan(n_trial,1),...
        'stage2_slot_left', nan(n_trial,1),...
        'stage2_slot_right', nan(n_trial,1),...
        'stage2_choice', nan(n_trial,1),...
        'stage2_choice_optimal', nan(n_trial,1),...
        'stage2_slot_choice', nan(n_trial,1),...
        'stage2_outprob_left', nan(n_trial,1),...
        'stage2_outprob_right', nan(n_trial,1),...
        'stage2_out', nan(n_trial,1),...
        'stage2_rt', nan(n_trial,1)),...
        length(unique(data_long.participant_id)), 1);
    %----------------------------------------------------------------------


    %% -----CREATE TRIAL-BY-TRIAL DATA FIELD STRUCTURE FOR EACH PARTICIPANT
    % INITIALIZE ROW COUNT
    i_row = 0;

    % DATA STRUCTURE LOOP
    for s = 1:length(unique(data_long.participant_id))

        % TRIAL-BY-TRIAL DATA
        for t = 1:n_trial

            % increment row count
            i_row = i_row + 1;

            % participant info
            data(s).participant_id{t,1} = data_long.participant_id{i_row,1};

            % trial info
            data(s).onset(t,1) = data_long.onset(i_row,1);
            data(s).block(t,1) = data_long.block(i_row,1);
            data(s).trial(t,1) = data_long.trial(i_row,1);
            data(s).trial_cond_count(t,1) = data_long.trial_cond_count(i_row,1);
            data(s).condition{t,1} = data_long.condition{i_row,1};
            data(s).phase{t,1} = data_long.phase{i_row,1};
            data(s).casino_door(t,1) = data_long.casino_door(i_row,1);
            % stage 1
            data(s).stage1_left{t,1} = data_long.stage1_left{i_row,1};
            data(s).stage1_right{t,1} = data_long.stage1_right{i_row,1};
            switch data_long.stage1_choice{i_row,1}
                case 'left'
                    data(s).stage1_choice(t,1) = 1;
                case 'right'
                    data(s).stage1_choice(t,1) = 2;
            end
            data(s).stage1_enter(t,1) = data_long.stage1_enter(i_row,1);
            data(s).stage1_out(t,1) = data_long.stage1_out(i_row,1);
            data(s).stage1_rt(t,1) = data_long.stage1_rt(i_row,1);
            % stage 2
            data(s).stage2_left(t,1) = data_long.stage2_left(i_row,1);
            data(s).stage2_right(t,1) = data_long.stage2_right(i_row,1);
            data(s).stage2_slot_left(t,1) = data_long.stage2_slot_left(i_row,1);
            data(s).stage2_slot_right(t,1) = data_long.stage2_slot_right(i_row,1);
            switch data_long.stage2_choice{i_row,1}
                case 'left'
                    data(s).stage2_choice(t,1) = 1;
                case 'right'
                    data(s).stage2_choice(t,1) = 2;
                otherwise
                    data(s).stage2_choice(t,1) = nan;
            end
            data(s).stage2_choice_optimal(t,1) = data_long.stage2_choice_optimal(i_row,1);
            data(s).stage2_slot_choice(t,1) = data_long.stage2_slot_choice(i_row,1);
            data(s).stage2_outprob_left(t,1) = data_long.stage2_outprob_left(i_row,1);
            data(s).stage2_outprob_right(t,1) = data_long.stage2_outprob_right(i_row,1);
            data(s).stage2_out(t,1) = data_long.stage2_out(i_row,1);
            data(s).stage2_rt(t,1) = data_long.stage2_rt(i_row,1);
        end
    end
    %----------------------------------------------------------------------


    %% -------------------------------------------------SAVE DATA STRUCTURE
    if save_tasklearn == 1
        % SAVE STRUCTURE AS A .MAT FILE
        save(fullfile(directory.data, 'dupale_exp1_task-learn_data.mat'), 'data');
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------


%---------------------------%
% POST-LEARNING CHOICE TASK %
%---------------------------%

if run_taskchoice == 1
    %% --------------------------------------------INTIALIZE DATA STRUCTURE
    % NUMBER OF TRIALS BY PARTICIPANT
    choice_n_trial = max(data_choice_long.trial);

    % PREALLOCATE STRUCTURE
    data_choice = repmat(struct('participant_id', strings(choice_n_trial,1),...
        'trial', nan(choice_n_trial,1),...
        'pair_count', nan(choice_n_trial,1),...
        'pair_type', strings(choice_n_trial,1),...
        'option_left', strings(choice_n_trial,1),...
        'option_right', strings(choice_n_trial,1),...
        'option_choice', strings(choice_n_trial,1),...
        'option_chosen', strings(choice_n_trial,1),...
        'slot_left', nan(choice_n_trial,1),...
        'slot_right', nan(choice_n_trial,1),...
        'slot_choice', nan(choice_n_trial,1),...
        'choice_rt', nan(choice_n_trial,1)),...
        length(unique(data_choice_long.participant_id)), 1);
    %----------------------------------------------------------------------


    %% -----CREATE TRIAL-BY-TRIAL DATA FIELD STRUCTURE FOR EACH PARTICIPANT
    % INITIALIZE ROW COUNT
    j_row = 0;

    % DATA STRUCTURE LOOP
    for sc = 1:length(unique(data_choice_long.participant_id))

        % TRIAL-BY-TRIAL DATA
        for tc = 1:choice_n_trial

            % increment row count
            j_row = j_row + 1;

            % participant info
            data_choice(sc).participant_id{tc,1} = data_choice_long.participant_id{j_row,1};

            % trial info
            data_choice(sc).trial(tc,1) = data_choice_long.trial(j_row,1);
            data_choice(sc).pair_count(tc,1) = data_choice_long.pair_count(j_row,1);
            data_choice(sc).pair_type{tc,1} = data_choice_long.pair_type{j_row,1};
            data_choice(sc).option_left{tc,1} = data_choice_long.option_left{j_row,1};
            data_choice(sc).option_right{tc,1} = data_choice_long.option_right{j_row,1};
            % choice behavior
            data_choice(sc).option_choice{tc,1} = data_choice_long.option_choice{j_row,1};
            data_choice(sc).option_chosen{tc,1} = data_choice_long.option_chosen{j_row,1};
            % stimuli info
            data_choice(sc).slot_left(tc,1) = data_choice_long.slot_left(j_row,1);
            data_choice(sc).slot_right(tc,1) = data_choice_long.slot_right(j_row,1);
            % response time
            data_choice(sc).choice_rt(tc,1) = data_choice_long.choice_rt(j_row,1);
        end
    end
    %----------------------------------------------------------------------


    %% -------------------------------------------------SAVE DATA STRUCTURE
    if save_taskchoice == 1
        % SAVE STRUCTURE AS A .MAT FILE
        save(fullfile(directory.data, 'dupale_exp1_task-choice_data.mat'), 'data_choice');
    end
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------
end