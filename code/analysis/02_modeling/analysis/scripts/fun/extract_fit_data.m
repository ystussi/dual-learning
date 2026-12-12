function out_data_t = extract_fit_data(fit, data, param)
%% --------------------------------------------------------EXTRACT FIT DATA

%--------------------------------------------------------------------------
% INPUTS:
%   fit   - fit data
%   data  - data structure
%   param - parameter structure
%
% OUTPUT:
%   data_t - extracted data from fit (table)
%--------------------------------------------------------------------------


%% ---------------------------------------------------------FIT INFORMATION
% FITTED MODELS
models = fields(fit);

% NUMBER OF PARTICIPANTS
n_s = length(fit.(models{1}).latents);

% NUMBER OF TRIALS
n_t = length(fit.(models{1}).latents(1).out_data.trial);
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
% model discount factor & choice trace accumulation rate
model_y = 0; model_tau = 0;
for i = 1:length(param)
    if strcmp(param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    end
end
%--------------------------------------------------------------------------


%% ---------------------------------------------INITIALIZE OUTPUT STRUCTURE
% TOTAL NUMBER OF ROWS
n_row = n_s*n_t;

% OUTPUT STRUCTURE
out_data = struct;

out_data.participant_id = strings(n_row,1);
out_data.trial = nan(n_row,1);
out_data.block = nan(n_row,1);
out_data.phase = strings(n_row,1);
out_data.condition = strings(n_row,1);
out_data.stage1_left = strings(n_row,1);
out_data.stage1_right = strings(n_row,1);
out_data.stage2_left = nan(n_row,1);
out_data.stage2_right = nan(n_row,1);
out_data.stage2_outprob_left = nan(n_row,1);
out_data.stage2_outprob_right = nan(n_row,1);
out_data.trial_cond_count = nan(n_row,1);

for m = 1:length(models)
    mdl = models{m};
    out_data.([mdl,'_stage1_choice']) = nan(n_row,1);
    out_data.([mdl,'_stage2_choice']) = nan(n_row,1);
    out_data.([mdl,'_stage1_enter']) = nan(n_row,1);
    out_data.([mdl,'_stage2_choice_optimal']) = nan(n_row,1);
    out_data.([mdl,'_stage1_switch']) = nan(n_row,1);
    out_data.([mdl,'_stage2_switch']) = nan(n_row,1);
    %out_data.([mdl,'_stage1_out_switch']) = nan(n_row,1);
    out_data.([mdl,'_stage2_out_switch']) = nan(n_row,1);
    out_data.([mdl,'_stage1_out']) = nan(n_row,1);
    out_data.([mdl,'_stage2_out']) = nan(n_row,1);
    out_data.([mdl,'_stage1_qv_left']) = nan(n_row,1);
    out_data.([mdl,'_stage1_qv_right']) = nan(n_row,1);
    out_data.([mdl,'_stage1_pe']) = nan(n_row,1);
    out_data.([mdl,'_stage1_cp_left']) = nan(n_row,1);
    out_data.([mdl,'_stage1_cp_right']) = nan(n_row,1);
    out_data.([mdl,'_stage2_qv_left']) = nan(n_row,1);
    out_data.([mdl,'_stage2_qv_right']) = nan(n_row,1);
    out_data.([mdl,'_stage2_pe']) = nan(n_row,1);
    out_data.([mdl,'_stage2_cp_left']) = nan(n_row,1);
    out_data.([mdl,'_stage2_cp_right']) = nan(n_row,1);
    out_data.([mdl,'_stage1_ct_left']) = nan(n_row,1);
    out_data.([mdl,'_stage1_ct_right']) = nan(n_row,1);
    out_data.([mdl,'_stage2_ct_left']) = nan(n_row,1);
    out_data.([mdl,'_stage2_ct_right']) = nan(n_row,1);
    out_data.([mdl,'_stage1_cpe_c']) = nan(n_row,1);
    out_data.([mdl,'_stage1_cpe_u']) = nan(n_row,1);
    out_data.([mdl,'_stage2_cpe_c']) = nan(n_row,1);
    out_data.([mdl,'_stage2_cpe_u']) = nan(n_row,1);
    out_data.([mdl,'_param_beta']) = nan(n_row,1);
    switch mdl
        case {'Q_std', 'Q_std_cp'}
            out_data.([mdl,'_param_lr']) = nan(n_row,1);
        case {'Q_std_asym', 'Q_std_asym_cp'}
            out_data.([mdl,'_param_lr_ppe']) = nan(n_row,1);
            out_data.([mdl,'_param_lr_npe']) = nan(n_row,1);
    end
    if model_y == 1
        out_data.([mdl,'_param_y']) = nan(n_row,1);
    end
    switch mdl
        case {'Q_std_cp', 'Q_std_asym_cp'}
            if model_tau == 1
                out_data.([mdl,'_param_tau']) = nan(n_row,1);
            end
            out_data.([mdl,'_param_phi']) = nan(n_row,1);
    end
end
%--------------------------------------------------------------------------


%% ------------------------------EXTRACT TRIAL-BY-TRIAL DATA BY PARTICIPANT
for m = 1:length(models)

    mdl = models{m};

    for s = 1:n_s
        % participantID
        out_data.participant_id(1+(s-1)*n_t:s*n_t,1) = data(s).participant_id;
        % trial
        out_data.trial(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.trial;
        % block
        out_data.block(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.block;
        % phase
        out_data.phase(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.phase;
        % condition
        out_data.condition(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.condition;
        % left option at stage 1
        out_data.stage1_left(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_left;
        % right option at stage 1
        out_data.stage1_right(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_right;
        % left option at stage 2
        out_data.stage2_left(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_left;
        % right option at stage 2
        out_data.stage2_right(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_right;
        % probability of outcome when choosing left option
        out_data.stage2_outprob_left(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_outprob_left;
        % probability of outcome when choosing right option
        out_data.stage2_outprob_right(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_outprob_right;
        % condition trial count
        out_data.trial_cond_count(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.trial_cond_count;
        % choice at stage 1
        out_data.([mdl,'_stage1_choice'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_choice;
        % choice at stage 2
        out_data.([mdl,'_stage2_choice'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_choice;
        % enter choice
        out_data.([mdl,'_stage1_enter'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_enter;
        % high-value option choice
        out_data.([mdl,'_stage2_choice_optimal'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_choice_optimal;
        % switch behavior at stage 1
        out_data.([mdl,'_stage1_switch'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_switch;
        % switch behavior at stage 2
        out_data.([mdl,'_stage2_switch'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_switch;
        % % outcome before switch at stage 1
        %out_data.([mdl,'_stage1_out_switch'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_out_switch;
        % outcome before switch at stage 2
        out_data.([mdl,'_stage2_out_switch'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_out_switch;
        % outcome at stage 1
        out_data.([mdl,'_stage1_out'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_out;
        % outcome at stage 2
        out_data.([mdl,'_stage2_out'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_out;
        % left Q-value at stage 1
        out_data.([mdl,'_stage1_qv_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_qv(:,1);
        % right Q-value at stage 1
        out_data.([mdl,'_stage1_qv_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_qv(:,2);
        % prediction error at stage 1
        out_data.([mdl,'_stage1_pe'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_pe;
        % left choice probability at stage 1
        out_data.([mdl,'_stage1_cp_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_cp(:,1);
        % right choice probability at stage 1
        out_data.([mdl,'_stage1_cp_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_cp(:,2);
        % left choice trace at stage 1
        out_data.([mdl,'_stage1_ct_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_ct(:,1);
        % right choice trace at stage 1
        out_data.([mdl,'_stage1_ct_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_ct(:,2);
        % choice prediction error for chosen option at stage 1
        out_data.([mdl,'_stage1_cpe_c'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_cpe_c;
        % choice prediction error for unchosen option at stage 1
        out_data.([mdl,'_stage1_cpe_u'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage1_cpe_u;
        % left Q-value at stage 2
        out_data.([mdl,'_stage2_qv_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_qv(:,1);
        % right Q-value at stage 2
        out_data.([mdl,'_stage2_qv_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_qv(:,2);
        % prediction error at stage 2
        out_data.([mdl,'_stage2_pe'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_pe;
        % left choice probability at stage 2
        out_data.([mdl,'_stage2_cp_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_cp(:,1);
        % right choice probability at stage 2
        out_data.([mdl,'_stage2_cp_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_cp(:,2);
        % left choice trace at stage 2
        out_data.([mdl,'_stage2_ct_left'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_ct(:,1);
        % right choice trace at stage 2
        out_data.([mdl,'_stage2_ct_right'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_ct(:,2);
        % choice prediction error for chosen option at stage 2
        out_data.([mdl,'_stage2_cpe_c'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_cpe_c;
        % choice prediction error for unchosen option at stage 2
        out_data.([mdl,'_stage2_cpe_u'])(1+(s-1)*n_t:s*n_t,1) = fit.(mdl).latents(s).out_data.stage2_cpe_u;
        
        % PARAMETERS
        % inverse temperature (beta)
        out_data.([mdl,'_param_beta'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(1));
        % learning rates (lr) + discount factor (y) + stickiness (k)
        switch mdl
            case 'Q_std'
                out_data.([mdl,'_param_lr'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(2));
                if model_y == 1
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                end
            case 'Q_std_cp'
                out_data.([mdl,'_param_lr'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(2));
                if (model_y == 1) && (model_tau == 1)
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                    out_data.([mdl,'_param_tau'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(5));
                elseif (model_y == 1) && (model_tau == 0)
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                elseif (model_y == 0) && (model_tau == 1)
                    out_data.([mdl,'_param_tau'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                else
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                end
            case 'Q_std_asym'
                out_data.([mdl,'_param_lr_ppe'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(2));
                out_data.([mdl,'_param_lr_npe'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                if model_y == 1
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                end
            case 'Q_std_asym_cp'
                out_data.([mdl,'_param_lr_ppe'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(2));
                out_data.([mdl,'_param_lr_npe'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(3));
                if (model_y == 1) && (model_tau == 1)
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                    out_data.([mdl,'_param_tau'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(5));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(6));
                elseif (model_y == 1) && (model_tau == 0)
                    out_data.([mdl,'_param_y'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(5));
                elseif (model_y == 0) && (model_tau == 1)
                    out_data.([mdl,'_param_tau'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(5));
                else
                    out_data.([mdl,'_param_phi'])(1+(s-1)*n_t:s*n_t,1) = deal(fit.(mdl).latents(s).params(4));
                end
        end
    end
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------DATA TABLE
out_data_t = struct2table(out_data);
%--------------------------------------------------------------------------
end