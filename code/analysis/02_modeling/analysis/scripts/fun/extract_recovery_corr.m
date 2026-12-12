function out_data_t = extract_recovery_corr(r, r2, param)
%% -----------EXTRACT CORRELATION AND EXPLAINED VARIANCES ACROSS PARAMETERS

%--------------------------------------------------------------------------
% INPUTS:
%   r     - correlation matrices between simulated and estimated parameters
%           (diagonals) and across estimated parameters (off-diagonals)
%   r2    - explained variance matrices between simulated and estimated
%           parameters (diagonals) and across estimated parameters
%           (off-diagonals)
%   param - parameter vectors
%
% OUTPUT:
%   out_data_t - extracted dataframe (table)
%--------------------------------------------------------------------------


%% ------------------------------------------PARAMETER RECOVERY INFORMATION
% SIMULATED MODELS
models = fields(r);

% NUMBER OF SIMULATION ITERATIONS
n_it = size(r.(models{1}),3);

% NUMBER OF PARAMETERS
n_param = zeros(1,numel(models));

for i = 1:numel(models)
    n_param(1,i) = size(r.(models{i}),1);
end
%--------------------------------------------------------------------------


%% ---------------------------------------------INITIALIZE OUTPUT STRUCTURE
% TOTAL NUMBER OF ROWS
n_row = sum(n_param.^2)*n_it;

% OUTPUT STRUCTURE
out_data = struct;

out_data.sim = nan(n_row,1);
out_data.mdl = strings(n_row,1);
out_data.param1 = strings(n_row,1);
out_data.param2 = strings(n_row,1);
out_data.r = nan(n_row,1);
out_data.r2 = nan(n_row,1);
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


%% ----------EXTRACT CORRELATIONS AND EXPLAINED VARIANCES ACROSS PARAMETERS
% INITIALIZE ROW INDEX
row_idx = 1;

% LOOP
for m = 1:numel(models)

    mdl = models{m};

    for it = 1:n_it
        for p1 = 1:n_param
            for p2 = 1:n_param
                % simulation iteration
                out_data.sim(row_idx,1) = it;
                % model
                out_data.mdl(row_idx,1) = mdl;
                % parameter 1
                switch p1
                    case 1
                        out_data.param1(row_idx,1) = 'beta';
                    case 2
                        switch mdl
                            case {'Q_std', 'Q_std_cp'}
                                out_data.param1(row_idx,1) = 'lr';
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                out_data.param1(row_idx,1) = 'lr_ppe';
                        end
                    case 3
                        switch mdl
                            case {'Q_std', 'Q_std_cp'}
                                if model_y == 1 % discuount factor
                                    out_data.param1(row_idx,1) = 'y';
                                elseif model_tau == 1 % choice trace accumulation rate
                                    out_data.param1(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param1(row_idx,1) = 'phi';
                                end
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                out_data.param1(row_idx,1) = 'lr_npe';
                        end
                    case 4
                        switch mdl
                            case 'Q_std_cp'
                                if model_tau == 1 % choice trace decision bias
                                    out_data.param1(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param1(row_idx,1) = 'phi';
                                end
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                if model_y == 1 % discuount factor
                                    out_data.param1(row_idx,1) = 'y';
                                elseif model_tau == 1 % choice trace accumulation rate
                                    out_data.param1(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param1(row_idx,1) = 'phi';
                                end
                        end
                    case 5
                        if model_tau == 1 % choice trace accumulation rate
                            out_data.param1(row_idx,1) = 'tau';
                        else % choice trace decision bias
                            out_data.param1(row_idx,1) = 'phi';
                        end
                    case 6
                        out_data.param1(row_idx,1) = 'phi';
                end
                % parameter 2
                switch p2
                    case 1
                        out_data.param2(row_idx,1) = 'beta';
                    case 2
                        switch mdl
                            case {'Q_std', 'Q_std_cp'}
                                out_data.param2(row_idx,1) = 'lr';
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                out_data.param2(row_idx,1) = 'lr_ppe';
                        end
                    case 3
                        switch mdl
                            case {'Q_std', 'Q_std_cp'}
                                if model_y == 1 % discuount factor
                                    out_data.param2(row_idx,1) = 'y';
                                elseif model_tau == 1 % choice trace accumulation rate
                                    out_data.param2(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param2(row_idx,1) = 'phi';
                                end
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                out_data.param2(row_idx,1) = 'lr_npe';
                        end
                    case 4
                        switch mdl
                            case 'Q_std_cp'
                                if model_tau == 1 % choice trace decision bias
                                    out_data.param2(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param2(row_idx,1) = 'phi';
                                end
                            case {'Q_std_asym', 'Q_std_asym_cp'}
                                if model_y == 1 % discuount factor
                                    out_data.param2(row_idx,1) = 'y';
                                elseif model_tau == 1 % choice trace accumulation rate
                                    out_data.param2(row_idx,1) = 'tau';
                                else % choice trace decision bias
                                    out_data.param2(row_idx,1) = 'phi';
                                end
                        end
                    case 5
                        if model_tau == 1 % choice trace accumulation rate
                            out_data.param2(row_idx,1) = 'tau';
                        else % choice trace decision bias
                            out_data.param2(row_idx,1) = 'phi';
                        end
                    case 6
                        out_data.param2(row_idx,1) = 'phi';
                end
                % correlations
                out_data.r(row_idx,1) = r.(mdl)(p1,p2,it);
                % explained variances
                out_data.r2(row_idx,1) = r2.(mdl)(p1,p2,it);

                % update row index
                row_idx = row_idx + 1;
            end
        end
    end
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------DATA TABLE
out_data_t = struct2table(out_data);
%--------------------------------------------------------------------------
end