function [out_data, out_data_t] = simulate_posttask(task, data, drawplot)
%% --------------------------------------SIMULATE POST-LEARNING CHOICE TASK

%--------------------------------------------------------------------------
% INPUTS:
%   task     - task structure
%   data     - simulation data
%   drawplot - draw plots for simulated choice data [0 = no, 1 = yes]
%
% OUTPUT:
%   out_data   - simulated output data from post-learning choice task (mat)
%   out_data_t - simulated output data from post-learning choice task
%                (table)
%--------------------------------------------------------------------------

if nargin < 3
    drawplot = 0;
end

disp('%%%%----POST-LEARNING TASK SIMULATION----%%%%%');

%% --------------------------------------------------------SIMULATED MODELS
models = fields(data);


%% -----------------------------------------------------------SIMULATE TASK
for m = 1:length(models)

    % SET SIMULATED MODEL
    mdl = models{m};

    disp(['*********************************** SIMULATION MODEL: ' mdl ' ***********************************']);

    for i = 1:length(data)

        % INITIALIZE OUTPUT STRUCTURE
        out_data(i).(mdl) = task;

        disp(['*---------------------------------------- SIMULATION: ' num2str(i) ' ----------------------------------------*']);

        for s = 1:length(data(i).(mdl))

            %% INITIALIZE VARIABLES
            %--------------------------------------------------------------
            % INITIALIZE VALUE VARIABLES
            % initialize stage2 cue values
            Q_val_75 = data(i).(mdl)(s).out_data.last_t.qv_val_75; % slot machine associated with a 75% of getting reward outcome (valued casino)
            Q_val_25 = data(i).(mdl)(s).out_data.last_t.qv_val_25; % slot machine associated with a 25% of getting reward outcome (valued casino)
            Q_deval_75 = data(i).(mdl)(s).out_data.last_t.qv_deval_75; % slot machine previously associated with a 75% of getting reward outcome (devalued casino)
            Q_deval_25 = data(i).(mdl)(s).out_data.last_t.qv_deval_25; % slot machine previously associated with a 25% of getting reward outcome (devalued casino)

            % initialize Q-value vector
            Q = nan(1,2);

            % INITIALIZE CHOICE VARIABLES
            % initialize choice probability vector
            p = nan(1,2);

            % initialize previous choice parameters
            beta = data(i).(mdl)(s).params(1); % inverse temperature parameter
            switch mdl
                case {'Q_std_cp', 'Q_std_asym_cp'}
                    tau = data(i).(mdl)(s).params(end-1);
                    phi = data(i).(mdl)(s).params(end);
                otherwise
                    tau = 0;
                    phi = 0;
            end

            % initialize previous choice vector
            u = zeros(1, 2);

            u_val_75 = 0; % choice of slot machine associated with a 75% of getting reward outcome (valued casino)
            u_val_25 = 0; % choice of slot machine associated with a 25% of getting reward outcome (valued casino)
            u_deval_75 = 0; % choice of slot machine associated with a 75% (acquisiton) or 0% (extinction) of getting reward outcome (devalued casino)
            u_deval_25 = 0; % choice of slot machine associated with a 25% (acquisiton) or 0% (extinction) of getting reward outcome (devalued casino)

            % initialize choice traces
            ct = zeros(1,2);

            ct_val_75 = data(i).(mdl)(s).out_data.last_t.ct_val_75;
            ct_val_25 = data(i).(mdl)(s).out_data.last_t.ct_val_25;
            ct_deval_75 = data(i).(mdl)(s).out_data.last_t.ct_deval_75;
            ct_deval_25 = data(i).(mdl)(s).out_data.last_t.ct_deval_25;

            % TASK INFORMATION
            % trial number
            n_trials = length(task.option_left);

            % INITIALIZE OUTPUTS
            out_data(i).(mdl)(s).choice = nan(n_trials,1);
            out_data(i).(mdl)(s).switch = nan(n_trials,1);
            out_data(i).(mdl)(s).choice_val_75 = nan(n_trials,1);
            out_data(i).(mdl)(s).choice_val_25 = nan(n_trials,1);
            out_data(i).(mdl)(s).choice_deval_75 = nan(n_trials,1);
            out_data(i).(mdl)(s).choice_deval_25 = nan(n_trials,1);
            %--------------------------------------------------------------

            %% TASK SIMULATION
            %--------------------------------------------------------------
            for t = 1:n_trials

                % GENERATE RANDOM NUMBERS
                r_c = rand(1); % stochastic choice
                %----------------------------------------------------------
                % TRIAL STRUCTURE (left & right options)
                switch task.option_left{t}
                    case 'val_75'
                        Q(1) = Q_val_75;
                        u(1) = u_val_75;
                        ct(1) = ct_val_75;
                    case 'val_25'
                        Q(1) = Q_val_25;
                        u(1) = u_val_25;
                        ct(1) = ct_val_25;
                    case 'deval_75'
                        Q(1) = Q_deval_75;
                        u(1) = u_deval_75;
                        ct(1) = ct_deval_75;
                    case 'deval_25'
                        Q(1) = Q_deval_25;
                        u(1) = u_deval_25;
                        ct(1) = ct_deval_25;
                end

                switch task.option_right{t}
                    case 'val_75'
                        Q(2) = Q_val_75;
                        u(2) = u_val_75;
                        ct(2) = ct_val_75;
                    case 'val_25'
                        Q(2) = Q_val_25;
                        u(2) = u_val_25;
                        ct(2) = ct_val_25;
                    case 'deval_75'
                        Q(2) = Q_deval_75;
                        u(2) = u_deval_75;
                        ct(2) = ct_deval_75;
                    case 'deval_25'
                        Q(2) = Q_deval_25;
                        u(2) = u_deval_25;
                        ct(2) = ct_deval_25;
                end
                %----------------------------------------------------------
                % COMPUTE LIKELIHOOD OF EACH OPTION (1 = left, 2 = right)
                % COMPUTE CHOICE PROBABILITY
                p(1) = 1 ./ (1 + exp(-beta * (Q(1)-Q(2)) - phi * (ct(1)-ct(2))));
                p(2) = 1 ./ (1 + exp(-beta * (Q(2)-Q(1)) - phi * (ct(2)-ct(1))));
                %----------------------------------------------------------
                % CHOICE
                if r_c < p(1)
                    c = 1; % choose left option
                else
                    c = 2; % choose right option
                end

                % SWITCH BEHAVIORS
                if t > 1
                    switch u(c)
                        case 0
                            choice_switch = 1;
                        case 1
                            choice_switch = 0;
                    end
                else
                    choice_switch = 0;
                end
                %----------------------------------------------------------
                % COMPUTE CHOICE PREDICTION ERROR
                cpe_c = 1 - ct(c); % chosen option
                cpe_u = 0 - ct(3-c); % unchosen option
                %----------------------------------------------------------
                % UPDATE CHOICE TRACE
                ct(c) = ct(c) + tau * cpe_c;
                ct(3-c) = ct(c) + tau * cpe_u;
                %----------------------------------------------------------
                % STORE CHOICE, SWITCH, & INFORMATION CUE CHOICE
                out_data(i).(mdl)(s).choice(t,1) = c;
                out_data(i).(mdl)(s).switch(t,1) = choice_switch;
                % chosen cue
                switch task.option_left{t}
                    case 'val_75'
                        switch c
                            case 1
                                out_data(i).(mdl)(s).choice_val_75(t,1) = 1;
                                u_val_75 = 1;
                                ct_val_75 = ct(1);
                            otherwise
                                out_data(i).(mdl)(s).choice_val_75(t,1) = 0;
                                u_val_75 = 0;
                                ct_val_75 = ct(2);
                        end
                    case 'val_25'
                        switch c
                            case 1
                                out_data(i).(mdl)(s).choice_val_25(t,1) = 1;
                                u_val_25 = 1;
                                ct_val_25 = ct(1);
                            otherwise
                                out_data(i).(mdl)(s).choice_val_25(t,1) = 0;
                                u_val_25 = 0;
                                ct_val_25 = ct(2);
                        end
                    case 'deval_75'
                        switch c
                            case 1
                                out_data(i).(mdl)(s).choice_deval_75(t,1) = 1;
                                u_deval_75 = 1;
                                ct_deval_75 = ct(1);
                            otherwise
                                out_data(i).(mdl)(s).choice_deval_75(t,1) = 0;
                                u_deval_75 = 0;
                                ct_deval_75 = ct(2);
                        end
                    case 'deval_25'
                        switch c
                            case 1
                                out_data(i).(mdl)(s).choice_deval_25(t,1) = 1;
                                u_deval_25 = 1;
                                ct_deval_25 = ct(1);
                            otherwise
                                out_data(i).(mdl)(s).choice_deval_25(t,1) = 0;
                                u_deval_25 = 0;
                                ct_deval_25 = ct(2);
                        end
                end
                switch task.option_right{t}
                    case 'val_75'
                        switch c
                            case 2
                                out_data(i).(mdl)(s).choice_val_75(t,1) = 1;
                                u_val_75 = 1;
                                ct_val_75 = ct(2);
                            otherwise
                                out_data(i).(mdl)(s).choice_val_75(t,1) = 0;
                                u_val_75 = 0;
                                ct_val_75 = ct(1);
                        end
                    case 'val_25'
                        switch c
                            case 2
                                out_data(i).(mdl)(s).choice_val_25(t,1) = 1;
                                u_val_25 = 1;
                                ct_val_25 = ct(2);
                            otherwise
                                out_data(i).(mdl)(s).choice_val_25(t,1) = 0;
                                u_val_25 = 0;
                                ct_val_25 = ct(1);
                        end
                    case 'deval_75'
                        switch c
                            case 2
                                out_data(i).(mdl)(s).choice_deval_75(t,1) = 1;
                                u_deval_75 = 1;
                                ct_deval_75 = ct(2);
                            otherwise
                                out_data(i).(mdl)(s).choice_deval_75(t,1) = 0;
                                u_deval_75 = 0;
                                ct_deval_75 = ct(1);
                        end
                    case 'deval_25'
                        switch c
                            case 2
                                out_data(i).(mdl)(s).choice_deval_25(t,1) = 1;
                                u_deval_25 = 1;
                                ct_deval_25 = ct(2);
                            otherwise
                                out_data(i).(mdl)(s).choice_deval_25(t,1) = 0;
                                u_deval_25 = 0;
                                ct_deval_25 = ct(1);
                        end
                end
            end
            %--------------------------------------------------------------
            % COMPUTE AND STORE MEAN CHOICE FOR EACH INFORMATION CUE
            % INFORMATION CHOICE
            c_cue.(mdl).val_75(s,i) = mean(out_data(i).(mdl)(s).choice_val_75, 'omitnan');
            c_cue.(mdl).val_25(s,i) = mean(out_data(i).(mdl)(s).choice_val_25, 'omitnan');
            c_cue.(mdl).deval_75(s,i) = mean(out_data(i).(mdl)(s).choice_deval_75, 'omitnan');
            c_cue.(mdl).deval_25(s,i) = mean(out_data(i).(mdl)(s).choice_deval_25, 'omitnan');
            %--------------------------------------------------------------
        end
    end
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------DATA TABLE
out_data_t = table([1:(length(data)*length(data(1).(mdl)))]', 'VariableNames', {'participantID'});

for m = 1:length(models)

    mdl = models{m};

    n_cond = fieldnames(c_cue.(mdl));

    for j = 1:length(n_cond)

        cond = n_cond{j};

        new_col = reshape(c_cue.(mdl).(cond),[],1);

        out_data_t = addvars(out_data_t, new_col, 'NewVariableNames', {[mdl, '-', cond]});
    end
end


%% -------------------------------------------------------------------PLOTS
if drawplot == 1
    for m = 1:length(models)
        mdl = models{m};
        plot_sim_posttask_results(data, c_cue, mdl);
    end

    % PLOT 2-BY-2 MODEL PREDICTIONS COMPARISONS
    if length(models) == 4
        plot_sim_posttask_results_comp(data, c_cue, {models{1}, models{2}});
        plot_sim_posttask_results_comp(data, c_cue, {models{1}, models{3}});
        plot_sim_posttask_results_comp(data, c_cue, {models{1}, models{4}});
        plot_sim_posttask_results_comp(data, c_cue, {models{2}, models{3}});
        plot_sim_posttask_results_comp(data, c_cue, {models{2}, models{4}});
        plot_sim_posttask_results_comp(data, c_cue, {models{3}, models{4}});
    end
end
%--------------------------------------------------------------------------
end
