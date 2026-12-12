function out_data_t = extract_recovery_param(sims, est, param)
%% -----------------------------------------EXTRACT PARAMETER RECOVERY DATA

%--------------------------------------------------------------------------
% INPUTS:
%   sims  - simulated parameter structure (participant_id, parameter,
%           simulation iteration) for each model
%   est   - estimated parameter structure (participant_id, parameter,
%           simulation iteration) for each model
%   param - parameter vectors
%
% OUTPUT:
%   out_data_t - extracted dataframe (table)
%--------------------------------------------------------------------------


%% ------------------------------------------PARAMETER RECOVERY INFORMATION
% SIMULATED MODELS
models = fields(sims);

% NUMBER OF SIMULATION ITERATIONS
n_it = size(sims.(models{1}),3);

% NUMBER OF SIMULATED PARTICIPANTS PER SIMULATION
n_s = size(sims.(models{1}),1);

% NUMBER OF PARAMETERS
n_param = zeros(1,numel(models));

for i = 1:numel(models)
    n_param(1,i) = size(sims.(models{i}),2);
end
%--------------------------------------------------------------------------


%% ---------------------------------------------INITIALIZE OUTPUT STRUCTURE
% TOTAL NUMBER OF ROWS
n_row = n_it*n_s*sum(n_param);

% OUTPUT STRUCTURE
out_data = struct;

out_data.participant_id = nan(n_row,1);
out_data.sim = nan(n_row,1);
out_data.mdl = strings(n_row,1);
out_data.param = strings(n_row,1);
out_data.sim_value = nan(n_row,1);
out_data.est_value = nan(n_row,1);
%--------------------------------------------------------------------------


%% --------------------------------------------------------------PARAMETERS
% model discount factor & choice trace accumulation rate
model_y = 0; model_tau = 0;
for i = 1:numel(param)
    if strcmp(param(i).name, 'discount factor')
        model_y = 1;
    elseif strcmp(param(i).name, 'choice trace accumulation rate')
        model_tau = 1;
    end
end
%--------------------------------------------------------------------------


%% --------------------------------EXTRACT SIMULATED & ESTIMATED PARAMETERS
% INITIALIZE ROW INDEX
row_idx = 1;

% LOOP
for m = 1:numel(models)

    mdl = models{m};

    % simulation iteration
    for it = 1:n_it

        % parameter
        for p = 1:n_param(1,m)

            % row index range
            idx_range = row_idx:row_idx + n_s - 1;
            
            % participant_id
            out_data.participant_id(idx_range,1) = 1:n_s;
            % simulation iteration
            out_data.sim(idx_range,1) = it;
            % model
            out_data.mdl(idx_range,1) = mdl;
            % parameter
            switch p
                case 1
                    out_data.param(idx_range,1) = 'beta';
                case 2
                    switch mdl
                        case {'Q_std', 'Q_std_cp'}
                            out_data.param(idx_range,1) = 'lr';
                        case {'Q_std_asym', 'Q_std_asym_cp'}
                            out_data.param(idx_range,1) = 'lr_ppe';
                    end
                case 3
                    switch mdl
                        case {'Q_std', 'Q_std_cp'}
                            if model_y == 1 % discuount factor
                                out_data.param(idx_range,1) = 'y';
                            elseif model_tau == 1 % choice trace accumulation rate
                                out_data.param(idx_range,1) = 'tau';
                            else % choice trace decision bias
                                out_data.param(idx_range,1) = 'phi';
                            end
                        case {'Q_std_asym', 'Q_std_asym_cp'}
                            out_data.param(idx_range,1) = 'lr_npe';
                    end
                case 4
                    switch mdl
                        case 'Q_std_cp'
                            if model_tau == 1 % choice trace decision bias
                                out_data.param(idx_range,1) = 'tau';
                            else % choice trace decision bias
                                out_data.param(idx_range,1) = 'phi';
                            end
                        case {'Q_std_asym', 'Q_std_asym_cp'}
                            if model_y == 1 % discuount factor
                                out_data.param(idx_range,1) = 'y';
                            elseif model_tau == 1 % choice trace accumulation rate
                                out_data.param(idx_range,1) = 'tau';
                            else % choice trace decision bias
                                out_data.param(idx_range,1) = 'phi';
                            end
                    end
                case 5
                    if model_tau == 1 % choice trace accumulation rate
                        out_data.param(idx_range,1) = 'tau';
                    else % choice trace decision bias
                        out_data.param(idx_range,1) = 'phi';
                    end
                case 6
                    out_data.param(idx_range,1) = 'phi';
            end
            % simulated parameters
            out_data.sim_value(idx_range,1) = sims.(mdl)(:,p,it);
            % estimated parameters
            out_data.est_value(idx_range,1) = est.(mdl)(:,p,it);

            % update row index
            row_idx = row_idx + n_s;
        end
    end
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------DATA TABLE
out_data_t = struct2table(out_data);
%--------------------------------------------------------------------------
end