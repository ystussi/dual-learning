function [loglik, latents] = likQ_std_asym_cp(param, data, drawplot)

%-------------------------------------------------------------------------%
%   SIMULATE STANDARD Q-LEARNING MODEL WITH ASYMMETRICAL LEARNING RATES   %
%                        WITH CHOICE PERSEVERATION                        %
%-------------------------------------------------------------------------%

%--------------------------------------------------------------------------
% INPUTS:
% param        = vector of parameter values for inverse temperature (beta),
%                + learning rates (lr) + [discount factor (y)] + choice
%                perseveration (choice trace accumulation rate [tau] +
%                choice trace decision bias [phi])
%                [1 beta, 2 lr for positive and negative PE, (1 y), 1 tau,
%                1 phi]
% data         = task structure
% drawplot     = plot model predictions/latent variables [0 = no, 1 = yes]
%
% OUTPUT:
% loglik       = loglikelihood
% latents      = structure containing timeseries of Q-values at stage 1 
%                (stage1_qv) and 2 (stage2_qv), prediciton errors at stage 
%                1 (stage1_pe) and 2 (stage2_pe), choice probability at
%                stage 1 (stage1_cp) and 2 (stage2_cp), choice trace at
%                stage 1 (stage1_ct) and 2 (stage2_ct), choice prediction
%                errors at stage 1 and 2 for the chosen (stage1_cpe_c,
%                stage2_cpe_c) and unchosen (stage1_cpe_u, stage2_cpe_u)
%                options, and the task structure and behavioral/simulated
%                data (out_data)
%--------------------------------------------------------------------------

% last modified July 22, 2025 by YS

%% ---------------------------------------------------------INPUT ARGUMENTS
if nargin < 3
    drawplot = 0;
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
%% GET PARAMETER VALUES
%--------------------------------------------------------------------------
beta = param(1); % inverse temperature
lr_PPE = param(2); % learning rate for positive prediction errors (PPE)
lr_NPE = param(3); % learning rate for negative prediction errors (NPE)

% model discount factor & choice accumulation rate
model_y = 0;
model_tau = 0;
for i = 1:length(data.param)
    if strcmp(data.param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(data.param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    end
end

% discount factor
if model_y == 1
    y = param(4);
else
    y = 1;
end

% choice perseveration
if model_tau == 1
    tau = param(end-1); % choice trace accumulation rate
else
    tau = 1;
end
phi = param(end); % choice trace decision bias
%--------------------------------------------------------------------------

%% -----------------------------------------------------------------LATENTS
%% Q-VALUES
%--------------------------------------------------------------------------
% SET INITIAL Q-VALUE FOR EACH CASINO (STAGE 1)
Q0_stage1 = 0;

Q_val_enter = Q0_stage1;
Q_val_pass = Q0_stage1;
Q_deval_enter = Q0_stage1;
Q_deval_pass = Q0_stage1;

% SET INITIAL Q-VALUE FOR EACH SLOT MACHINGE (STAGE 2)
Q0_stage2 = 0;

Q_val_75 = Q0_stage2; % slot machine associated with a 75% of getting reward outcome (valued casino)
Q_val_25 = Q0_stage2; % slot machine associated with a 25% of getting reward outcome (valued casino)
Q_deval_75 = Q0_stage2; % slot machine associated with a 75% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)
Q_deval_25 = Q0_stage2; % slot machine associated with a 25% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)

% INITIALIZE Q-VALUE VECTOR
% stage 1
Q1 = nan(1, 2);
% stage 2
Q2 = nan(1, 2);
%--------------------------------------------------------------------------

%% CHOICES
%--------------------------------------------------------------------------
% INITIALIZE CHOICE PROBABILITY VECTOR
% stage 1
p1 = nan(1, 2);
% stage 2
p2 = nan(1, 2);

% INITIALIZE PREVIOUS CHOICE
% stage 1
u1 = zeros(1, 2);

u_val_enter = 0; % choice to enter valued casino
u_val_pass = 0; % choice to pass for valued casino
u_deval_enter = 0; % choice to enter (to-be-)devalued casino
u_deval_pass = 0; % choice to pass for (to-be-)devalued casino

% stage 2
u2 = zeros(1, 2);

u_val_75 = 0; % choice of slot machine associated with a 75% of getting reward outcome (valued casino)
u_val_25 = 0; % choice of slot machine associated with a 25% of getting reward outcome (valued casino)
u_deval_75 = 0; % choice of slot machine associated with a 75% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)
u_deval_25 = 0; % choice of slot machine associated with a 25% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)

% INITIALIZE CHOICE TRACES
% stage 1
ct1 = zeros(1, 2);

ct_val_enter = 0; % choice trace enter valued casino
ct_val_pass = 0; % choice trace pass valued casino
ct_deval_enter = 0; % choice enter (to-be-)devalued casino
ct_deval_pass = 0; % choice pass (to-be-)devalued casino

% stage 2
ct2 = zeros(1, 2);

ct_val_75 = 0; % choice trace of slot machine associated with a 75% of getting reward outcome (valued casino)
ct_val_25 = 0; % choice trace of slot machine associated with a 25% of getting reward outcome (valued casino)
ct_deval_75 = 0; % choice trace of slot machine associated with a 75% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)
ct_deval_25 = 0; % choice trace of slot machine associated with a 25% (acquisiton) or 0% (extinction) of getting reward outcome ([to-be-]devalued casino)
%--------------------------------------------------------------------------

%% LOG-LIKELIHOOD
%--------------------------------------------------------------------------
% INITIALIZE LOG-LIKELIHOOD
loglik = 0;
%--------------------------------------------------------------------------


%% --------------------------------------------------------TASK INFORMATION
% TRIAL NUMBER
n_trials = length(data.trial);

% NUMBER OF CHOICE OPTIONS AT EACH TRIAL
n_opt    = 2;

% SIMULATION MODE [0 = actual data, 1 = simulated data]
if (isempty(data.stage1_choice)) || (isempty(data.stage2_choice))
    sim_mode = 1;
else
    sim_mode = 0;
end
%--------------------------------------------------------------------------


%% --------------------------------------------INITIALIZE OUTPUT STRUCTURES
% INITIALIZE OUTPUT STRUCTURE
out_data = {};

% ADD TASK CONDITIONS
out_data.trial = data.trial;
out_data.block = data.block;
out_data.phase = data.phase;
out_data.condition = data.condition;
out_data.stage1_left  = data.stage1_left;
out_data.stage1_right = data.stage1_right;
out_data.stage2_left  = data.stage2_left;
out_data.stage2_right = data.stage2_right;
out_data.stage2_outprob_left = data.stage2_outprob_left;
out_data.stage2_outprob_right = data.stage2_outprob_right;
out_data.trial_cond_count = data.trial_cond_count;
out_data.N = data.N; % number of trials

% INITIALIZE CHOICE, CORRECT CHOICE, CHOICE SWITCH, QV, & PE OUTCOME VECTORS
out_data.stage1_choice = nan(n_trials, 1);
out_data.stage2_choice = nan(n_trials, 1);
out_data.stage1_enter = nan(n_trials, 1);
out_data.stage2_choice_optimal = nan(n_trials, 1);
out_data.stage1_switch = nan(n_trials, 1);
out_data.stage2_switch = nan(n_trials, 1);
out_data.stage1_out_switch = nan(n_trials, 1);
out_data.stage2_out_switch = nan(n_trials, 1);
out_data.stage1_out = nan(n_trials, 1);
out_data.stage2_out = nan(n_trials, 1);
out_data.stage1_qv = nan(n_trials, n_opt);
out_data.stage2_qv = nan(n_trials, n_opt);
out_data.stage1_pe = nan(n_trials, 1);
out_data.stage2_pe = nan(n_trials, 1);
out_data.stage1_cp = nan(n_trials, n_opt);
out_data.stage2_cp = nan(n_trials, n_opt);
out_data.stage1_ct = nan(n_trials, n_opt);
out_data.stage2_ct = nan(n_trials, n_opt);
out_data.stage1_cpe_c = nan(n_trials, 1);
out_data.stage1_cpe_u = nan(n_trials, 1);
out_data.stage2_cpe_c = nan(n_trials, 1);
out_data.stage2_cpe_u = nan(n_trials, 1);
%--------------------------------------------------------------------------


%% ----------------------------------------------------------SIMULATE MODEL
for t = 1:n_trials

    %% TRIAL STRUCTURE (left & right options)
    %----------------------------------------------------------------------
    switch out_data.condition{t}
        case 'valued' % valued casino
            %-------------------------------------------------------STAGE 1
            switch out_data.stage1_left{t} % left option
                case 'enter'
                    Q1(1) = Q_val_enter;
                    u1(1) = u_val_enter;
                    ct1(1) = ct_val_enter;
                case 'pass'
                    Q1(1) = Q_val_pass;
                    u1(1) = u_val_pass;
                    ct1(1) = ct_val_pass;
            end
            switch out_data.stage1_right{t} % right option
                case 'enter'
                    Q1(2) = Q_val_enter;
                    u1(2) = u_val_enter;
                    ct1(2) = ct_val_enter;
                case 'pass'
                    Q1(2) = Q_val_pass;
                    u1(2) = u_val_pass;
                    ct1(2) = ct_val_pass;
            end

            %-------------------------------------------------------STAGE 2
            switch out_data.stage2_left(t) % left stimulus
                case 75
                    Q2(1) = Q_val_75;
                    u2(1) = u_val_75;
                    ct2(1) = ct_val_75;
                case 25
                    Q2(1) = Q_val_25;
                    u2(1) = u_val_25;
                    ct2(1) = ct_val_25;
                otherwise % choose left or right at random if participants chose not to enter but simulation does enter casino
                    if sim_mode == 1
                        r_stim_left = rand(1);
                        if r_stim_left >= .5
                            out_data.stage2_left(t) = 75;
                            Q2(1) = Q_val_75;
                            u2(1) = u_val_75;
                            ct2(1) = ct_val_75;
                        else
                            out_data.stage2_left(t) = 25;
                            Q2(1) = Q_val_25;
                            u2(1) = u_val_25;
                            ct2(1) = ct_val_25;
                        end
                    end
            end
            switch out_data.stage2_right(t) % right stimulus
                case 75
                    Q2(2) = Q_val_75;
                    u2(2) = u_val_75;
                    ct2(2) = ct_val_75;
                case 25
                    Q2(2) = Q_val_25;
                    u2(2) = u_val_25;
                    ct2(2) = ct_val_25;
                otherwise % if participants chose not to enter but simulation does enter casino
                    if sim_mode == 1
                        switch out_data.stage2_left(t)
                            case 75
                                out_data.stage2_right(t) = 25;
                                Q2(2) = Q_val_25;
                                u2(2) = u_val_25;
                                ct2(2) = ct_val_25;
                            case 25
                                out_data.stage2_right(t) = 75;
                                Q2(2) = Q_val_75;
                                u2(2) = u_val_75;
                                ct2(2) = ct_val_75;
                        end
                    end
            end
        case 'devalued' % (to-be-)devalued casino
            %-------------------------------------------------------STAGE 1
            switch out_data.stage1_left{t} % left option
                case 'enter'
                    Q1(1) = Q_deval_enter;
                    u1(1) = u_deval_enter;
                    ct1(1) = ct_deval_enter;
                case 'pass'
                    Q1(1) = Q_deval_pass;
                    u1(1) = u_deval_pass;
                    ct1(1) = ct_deval_pass;
            end
            switch out_data.stage1_right{t} % right option
                case 'enter'
                    Q1(2) = Q_deval_enter;
                    u1(2) = u_deval_enter;
                    ct1(2) = ct_deval_enter;
                case 'pass'
                    Q1(2) = Q_deval_pass;
                    u1(2) = u_deval_pass;
                    ct1(2) = ct_deval_pass;
            end

            %-------------------------------------------------------STAGE 2
            switch out_data.stage2_left(t) % left stimulus
                case 75
                    Q2(1) = Q_deval_75;
                    u2(1) = u_deval_75;
                    ct2(1) = ct_deval_75;
                case 25
                    Q2(1) = Q_deval_25;
                    u2(1) = u_deval_25;
                    ct2(1) = ct_deval_25;
                otherwise % choose left or right at random if participants chose not to enter but simulation does enter casino
                    if sim_mode == 1
                        r_stim_left = rand(1);
                        if r_stim_left >= .5
                            out_data.stage2_left(t) = 75;
                            Q2(1) = Q_deval_75;
                            u2(1) = u_deval_75;
                            ct2(1) = ct_deval_75;
                        else
                            out_data.stage2_left(t) = 25;
                            Q2(1) = Q_deval_25;
                            u2(1) = u_deval_25;
                            ct2(1) = ct_deval_25;
                        end
                    end
            end
            switch out_data.stage2_right(t) % right stimulus
                case 75
                    Q2(2) = Q_deval_75;
                    u2(2) = u_deval_75;
                    ct2(2) = ct_deval_75;
                case 25
                    Q2(2) = Q_deval_25;
                    u2(2) = u_deval_25;
                    ct2(2) = ct_deval_25;
                otherwise % if participants chose not to enter but simulation does enter casino
                    if sim_mode == 1
                        switch out_data.stage2_left(t)
                            case 75
                                out_data.stage2_right(t) = 25;
                                Q2(2) = Q_deval_25;
                                u2(2) = u_deval_25;
                                ct2(2) = ct_deval_25;
                            case 25
                                out_data.stage2_right(t) = 75;
                                Q2(2) = Q_deval_75;
                                u2(2) = u_deval_75;
                                ct2(2) = ct_deval_75;
                        end
                    end
            end
    end
    %----------------------------------------------------------------------

    %% STAGE 1
    %----------------------------------------------------------------------
    %---------------COMPUTE LIKELIHOOD OF EACH OPTION (1 = left, 2 = right)
    p1(1) = 1 ./ (1 + exp(-beta * (Q1(1)-Q1(2)) - phi * (ct1(1)-ct1(2))));
    p1(2) = 1 ./ (1 + exp(-beta * (Q1(2)-Q1(1)) - phi * (ct1(2)-ct1(1))));

    %------------------------------------------------------CHOICE & OUTCOME
    if sim_mode == 1

        % GENERATE RANDOM NUMBERS
        r_c1 = rand(1); % stochastic choice stage 1

        % SIMULATE CHOICE
        if r_c1 < p1(1)
            c1 = 1; % choose left option
        else
            c1 = 2; % choose right option
        end

        % SIMULATE OUTCOME
        switch c1
            case 1 % left option chosen
                switch out_data.stage1_left{t}
                    case 'enter'
                        r1 = -0.1;
                    case 'pass'
                        r1 = 0;
                end
            case 2 % right option chosen
                switch out_data.stage1_right{t}
                    case 'enter'
                        r1 = -0.1;
                    case 'pass'
                        r1 = 0;
                end
        end
    else
        % CHOICE
        c1 = data.stage1_choice(t);

        % OUTCOME
        r1 = data.stage1_out(t);
    end

    % SWITCH BEHAVIOR
    switch u1(c1)
        case 0
            stage1_choice_switch = 1;
        case 1
            stage1_choice_switch = 0;
    end

    % STORE CHOICE, SWITCH, & OUTCOME
    out_data.stage1_choice(t, 1) = c1;
    switch c1
        case 1
            switch out_data.stage1_left{t}
                case 'enter'
                    out_data.stage1_enter(t, 1) = 1;
                case 'pass'
                    out_data.stage1_enter(t, 1) = 0;
            end
        case 2
            switch out_data.stage1_right{t}
                case 'enter'
                    out_data.stage1_enter(t, 1) = 1;
                case 'pass'
                    out_data.stage1_enter(t, 1) = 0;
            end
    end
    out_data.stage1_switch(t, 1) = stage1_choice_switch;
    out_data.stage1_out(t, 1) = r1;

    %---------------------------------------------ACCUMULATE LOG-LIKELIHOOD
    loglik = loglik + log(p1(c1));

    %------------------------------------------------------------COMPUTE PE
    % OUTCOME PE
    pe1 = r1 + y*max(Q2) - Q1(c1);%pe1 = r1 + y * (max(Q2) - Q1(c1));

    % CHOICE PE
    cpe1_c = 1 - ct1(c1); % chosen option
    cpe1_u = 0 - ct1(n_opt+1-c1); % unchosen option

    %------------------------------STORE OUTPUT Q-VALUES, PE, CP, CT, & CPE
    out_data.stage1_qv(t, :) = Q1;
    out_data.stage1_pe(t, 1) = pe1;
    out_data.stage1_cp(t, :) = p1;
    out_data.stage1_ct(t, :) = ct1;
    out_data.stage1_cpe_c(t, 1) = cpe1_c;
    out_data.stage1_cpe_u(t, 1) = cpe1_u;

    %-------------------------------------------UPDATE VALUE & CHOICE TRACE
    % VALUE
    if r1 == 0 % pass chosen
        Q1(c1) = Q1(c1); % no value update
    else % enter chosen
        if pe1 > 0
            Q1(c1) = Q1(c1) + lr_PPE * pe1;
        else
            Q1(c1) = Q1(c1) + lr_NPE * pe1;
        end
    end

    % CHOICE TRACE
    ct1(c1) = ct1(c1) + tau * cpe1_c; % chosen option
    ct1(n_opt+1-c1) = ct1(n_opt+1-c1) + tau * cpe1_u; % unchosen option

    % update stimulus value individually for next trial + update & store
    % previous choice
    switch out_data.condition{t}
        case 'valued' % valued casino
            switch c1
                case 1 % left option chosen
                    switch out_data.stage1_left{t}
                        case 'enter'
                            Q_val_enter = Q1(c1);
                            u_val_enter = 1;
                            u_val_pass = 0;
                            ct_val_enter = ct1(1);
                            ct_val_pass = ct1(2);
                        case 'pass'
                            Q_val_pass = Q1(c1);
                            u_val_enter = 0;
                            u_val_pass = 1;
                            ct_val_enter = ct1(2);
                            ct_val_pass = ct1(1);
                    end
                case 2 % right option chosen
                    switch out_data.stage1_right{t}
                        case 'enter'
                            Q_val_enter = Q1(c1);
                            u_val_enter = 1;
                            u_val_pass = 0;
                            ct_val_enter = ct1(2);
                            ct_val_pass = ct1(1);
                        case 'pass'
                            Q_val_pass = Q1(c1);
                            u_val_enter = 0;
                            u_val_pass = 1;
                            ct_val_enter = ct1(1);
                            ct_val_pass = ct1(2);
                    end
            end
        case 'devalued' % (to-be-)devalued casino
            switch c1
                case 1 % left option chosen
                    switch out_data.stage1_left{t}
                        case 'enter'
                            Q_deval_enter = Q1(c1);
                            u_deval_enter = 1;
                            u_deval_pass = 0;
                            ct_deval_enter = ct1(1);
                            ct_deval_pass = ct1(2);
                        case 'pass'
                            Q_deval_pass = Q1(c1);
                            u_deval_enter = 0;
                            u_deval_pass = 1;
                            ct_deval_enter = ct1(2);
                            ct_deval_pass = ct1(1);
                    end
                case 2 % right option chosen
                    switch out_data.stage1_right{t}
                        case 'enter'
                            Q_deval_enter = Q1(c1);
                            u_deval_enter = 1;
                            u_deval_pass = 0;
                            ct_deval_enter = ct1(2);
                            ct_deval_pass = ct1(1);
                        case 'pass'
                            Q_deval_pass = Q1(c1);
                            u_deval_enter = 0;
                            u_deval_pass = 1;
                            ct_deval_enter = ct1(1);
                            ct_deval_pass = ct1(2);
                    end
            end
    end
    %----------------------------------------------------------------------

    %% STAGE 2
    %----------------------------------------------------------------------
    if r1 ~= 0 % stage 2 only if enter chosen
        %-----------COMPUTE LIKELIHOOD OF EACH OPTION (1 = left, 2 = right)
        p2(1) = 1 ./ (1 + exp(-beta * (Q2(1)-Q2(2)) - phi * (ct2(1)-ct2(2))));
        p2(2) = 1 ./ (1 + exp(-beta * (Q2(2)-Q2(1)) - phi * (ct2(2)-ct2(1))));

        %--------------------------------------------------CHOICE & OUTCOME
        if sim_mode == 1

            % GENERATE RANDOM NUMBERS
            r_c2  = rand(1); % stochastic choice stage 2
            r_out = rand(1); % probabilistic outcome

            % SIMULATE CHOICE
            if r_c2 < p2(1)
                c2 = 1; % choose left option
            else
                c2 = 2; % choose right option
            end

            % SIMULATE OUTCOME
            switch c2
                case 1 % left option chosen
                    if strcmp(out_data.condition{t}, 'valued')
                        if r_out <= out_data.stage2_outprob_left(t)
                            r2 = 1;
                        else
                            r2 = 0;
                        end
                    elseif (strcmp(out_data.condition{t}, 'devalued')) && (strcmp(out_data.phase{t}, 'acquisition'))
                        if r_out <= out_data.stage2_outprob_left(t)
                            r2 = 1;
                        else
                            r2 = 0;
                        end
                    else
                        r2 = 0;
                    end
                case 2 % right option chosen
                    if strcmp(out_data.condition{t}, 'valued')
                        if r_out <= out_data.stage2_outprob_right(t)
                            r2 = 1;
                        else
                            r2 = 0;
                        end
                    elseif strcmp(out_data.condition{t}, 'devalued') && strcmp(out_data.phase{t}, 'acquisition')
                        if r_out <= out_data.stage2_outprob_right(t)
                            r2 = 1;
                        else
                            r2 = 0;
                        end
                    else
                        r2 = 0;
                    end
            end

            % SIMULATE OPTIMAL CHOICE/ACCURACY
            switch c2
                case 1 % left option chosen
                    if out_data.stage2_outprob_left(t) > out_data.stage2_outprob_right(t)
                        acc = 1;
                    else
                        acc = 0;
                    end
                case 2 % right option chosen
                    if out_data.stage2_outprob_left(t) < out_data.stage2_outprob_right(t)
                        acc = 1;
                    else
                        acc = 0;
                    end
            end
        else
            % CHOICE
            c2 = data.stage2_choice(t);

            % OUTCOME
            r2 = data.stage2_out(t);

            % OPTIMAL CHOICE/ACCURACY
            acc = data.stage2_choice_optimal(t);
        end

        % SWITCH BEHAVIOR
        switch u2(c2)
            case 0
                stage2_choice_switch = 1;
            case 1
                stage2_choice_switch = 0;
        end

        % STORE CHOICE, OPTIMAL CHOICE, SWITCH, & OUTCOME
        out_data.stage2_choice(t, 1) = c2;
        out_data.stage2_choice_optimal(t, 1)  = acc;
        out_data.stage2_switch(t, 1) = stage2_choice_switch;
        if t > 1
            out_data.stage2_out_switch(t, 1) = out_data.stage2_out(t-1, 1);
        end
        out_data.stage2_out(t, 1) = r2;

        %-----------------------------------------ACCUMULATE LOG-LIKELIHOOD
        loglik = loglik + log(p2(c2));

        %--------------------------------------------------------COMPUTE PE
        % OUTCOME PE
        pe2 = r2 - Q2(c2);

        % CHOICE PE
        cpe2_c = 1 - ct2(c2); % chosen option
        cpe2_u = 0 - ct2(n_opt+1-c2); % unchosen option

        %----------------------------------------STORE OUTPUT PE, CT, & CPE
        out_data.stage2_pe(t, 1) = pe2;
        out_data.stage2_ct(t, :) = ct2;
        out_data.stage2_cpe_c(t, 1) = cpe2_c;
        out_data.stage2_cpe_u(t, 1) = cpe2_u;

        %---------------------------------------UPDATE VALUE & CHOICE TRACE
        % VALUE
        if pe2 > 0
            Q2(c2) = Q2(c2) + lr_PPE * pe2;
        else
            Q2(c2) = Q2(c2) + lr_NPE * pe2;
        end

        % CHOICE TRACE
        ct2(c2) = ct2(c2) + tau * cpe2_c; % chosen option
        ct2(n_opt+1-c2) = ct2(n_opt+1-c2) + tau * cpe2_u; % unchosen option

        % update stimulus value individually for next trial + update & store
        % previous choice
        switch out_data.condition{t}
            case 'valued' % valued casino
                switch c2
                    case 1 % left option chosen
                        switch out_data.stage2_left(t)
                            case 75
                                Q_val_75 = Q2(c2);
                                u_val_75 = 1;
                                u_val_25 = 0;
                                ct_val_75 = ct2(1);
                                ct_val_25 = ct2(2);
                            case 25
                                Q_val_25 = Q2(c2);
                                u_val_75 = 0;
                                u_val_25 = 1;
                                ct_val_75 = ct2(2);
                                ct_val_25 = ct2(1);
                        end
                    case 2 % right option chosen
                        switch out_data.stage2_right(t)
                            case 75
                                Q_val_75 = Q2(c2);
                                u_val_75 = 1;
                                u_val_25 = 0;
                                ct_val_75 = ct2(2);
                                ct_val_25 = ct2(1);
                            case 25
                                Q_val_25 = Q2(c2);
                                u_val_75 = 0;
                                u_val_25 = 1;
                                ct_val_75 = ct2(1);
                                ct_val_25 = ct2(2);
                        end
                end
            case 'devalued' % (to-be-)devalued casino
                switch c2
                    case 1 % left option chosen
                        switch out_data.stage2_left(t)
                            case 75
                                Q_deval_75 = Q2(c2);
                                u_deval_75 = 1;
                                u_deval_25 = 0;
                                ct_deval_75 = ct2(1);
                                ct_deval_25 = ct2(2);
                            case 25
                                Q_deval_25 = Q2(c2);
                                u_deval_75 = 0;
                                u_deval_25 = 1;
                                ct_deval_75 = ct2(2);
                                ct_deval_25 = ct2(1);
                        end
                    case 2 % right option chosen
                        switch out_data.stage2_right(t)
                            case 75
                                Q_deval_75 = Q2(c2);
                                u_deval_75 = 1;
                                u_deval_25 = 0;
                                ct_deval_75 = ct2(2);
                                ct_deval_25 = ct2(1);
                            case 25
                                Q_deval_25 = Q2(c2);
                                u_deval_75 = 0;
                                u_deval_25 = 1;
                                ct_deval_75 = ct2(1);
                                ct_deval_25 = ct2(2);
                        end
                end
        end
        %------------------------------------------------------------------
    end
    %--------------------------------------------STORE OUTPUT Q-VALUES & CP
    out_data.stage2_qv(t, :) = Q2;
    out_data.stage2_cp(t, :) = p2;
    %----------------------------------------------------------------------
end
%--------------------------------------------------------------------------


%% ----------------------------SAVE LAST Q-VALUE & CT FOR EACH SLOT MACHINE
% Q-VALUES
out_data.last_t.qv_val_75 = Q_val_75;
out_data.last_t.qv_val_25 = Q_val_25;
out_data.last_t.qv_deval_75 = Q_deval_75;
out_data.last_t.qv_deval_25 = Q_deval_25;

% CHOICE TRACES
out_data.last_t.ct_val_75 = ct_val_75;
out_data.last_t.ct_val_25 = ct_val_25;
out_data.last_t.ct_deval_75 = ct_deval_75;
out_data.last_t.ct_deval_25 = ct_deval_25;
%--------------------------------------------------------------------------


%% -------------------------------------------------------------EXPORT DATA
latents = struct('loglik', loglik, ...
    'params', param, ...
    'out_data', out_data);
%--------------------------------------------------------------------------


%% --------------------------------------------------------------------PLOT
if drawplot
    plot_latents_id(latents, 'Q_std_asym_cp');
end
%--------------------------------------------------------------------------
end