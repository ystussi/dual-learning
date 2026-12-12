function out_data_t = extract_recovery_modelid(pxp, pxp_aic, pxp_bic, bm, bm_aic, bm_bic)
%% -----------------------------------------EXTRACT PARAMETER RECOVERY DATA

%--------------------------------------------------------------------------
% INPUTS:
%   pxp     - protected exceedance probability matrices computed based on 
%             log posterior probability (LPP)
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%   pxp_aic - protected exceedance probability matrices computed based on 
%             Akaike information criterion (AIC)
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%   pxp_bic - protected exceedance probability matrices computed based on 
%             Bayesian information criterion (BIC)
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%   bm      - best model selected based on PXP computed with LPP 
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%   bm_aic  - best model selected based on PXP computed with AIC 
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%   bm_bic  - best model selected based on PXP computed with BIC 
%             (rows: simulated model; columns: fitted model; 
%              third dimension: simulation)
%
% OUTPUT:
%   out_data_t - extracted dataframe (table)
%--------------------------------------------------------------------------


%% ---------------------------------------MODEL IDENTIFIABILITY INFORMATION
% NUMBER OF MODELS
n_mdl = size(pxp,1);

% NUMBER OF SIMULATION ITERATIONS
n_it = size(pxp,3);
%--------------------------------------------------------------------------


%% ---------------------------------------------INITIALIZE OUTPUT STRUCTURE
% TOTAL NUMBER OF ROWS
n_row = n_mdl^2*n_it;

% OUTPUT STRUCTURE
out_data = struct;

out_data.sim = nan(n_row,1);
out_data.mdl_sim = strings(n_row,1);
out_data.mdl_est = strings(n_row,1);
out_data.pxp = nan(n_row,1);
if ~isempty(pxp_aic)
    out_data.pxp_aic = nan(n_row,1);
end
if ~isempty(pxp_bic)
    out_data.pxp_bic = nan(n_row,1);
end
out_data.bm = nan(n_row,1);
if ~isempty(bm_aic)
    out_data.bm_aic = nan(n_row,1);
end
if ~isempty(bm_bic)
    out_data.bm_bic = nan(n_row,1);
end
%--------------------------------------------------------------------------


%% ------------------------------------EXTRACT PXP & BEST MODEL INFORMATION
% INITIALIZE ROW INDEX
row_idx = 1;

% LOOP
for it = 1:n_it
    for i_mdl_sim = 1:n_mdl
        for i_mdl_est = 1:n_mdl
            % simulation iteration
            out_data.sim(row_idx,1) = it;
            % simulated model
            switch i_mdl_sim
                case 1
                    out_data.mdl_sim(row_idx,1) = 'Q_std';
                case 2
                    out_data.mdl_sim(row_idx,1) = 'Q_std_cp';
                case 3
                    out_data.mdl_sim(row_idx,1) = 'Q_std_asym';
                case 4
                    out_data.mdl_sim(row_idx,1) = 'Q_std_asym_cp';
            end
            % estimated model
            switch i_mdl_est
                case 1
                    out_data.mdl_est(row_idx,1) = 'Q_std';
                case 2
                    out_data.mdl_est(row_idx,1) = 'Q_std_cp';
                case 3
                    out_data.mdl_est(row_idx,1) = 'Q_std_asym';
                case 4
                    out_data.mdl_est(row_idx,1) = 'Q_std_asym_cp';
            end
            % protected exceedance probability
            % lpp
            out_data.pxp(row_idx,1) = pxp(i_mdl_sim,i_mdl_est,it);
            % aic
            if ~isempty(pxp_aic)
                out_data.pxp_aic(row_idx,1) = pxp_aic(i_mdl_sim,i_mdl_est,it);
            end
            % bic
            if ~isempty(pxp_bic)
                out_data.pxp_bic(row_idx,1) = pxp_bic(i_mdl_sim,i_mdl_est,it);
            end
            % best model
            % lpp
            out_data.bm(row_idx,1) = bm(i_mdl_sim,i_mdl_est,it);
            % aic
            if ~isempty(bm_aic)
                out_data.bm_aic(row_idx,1) = bm_aic(i_mdl_sim,i_mdl_est,it);
            end
            % bic
            if ~isempty(pxp_bic)
                out_data.bm_bic(row_idx,1) = bm_bic(i_mdl_sim,i_mdl_est,it);
            end

            % update row index
            row_idx = row_idx + 1;
        end
    end
end
%--------------------------------------------------------------------------


%% --------------------------------------------------------------DATA TABLE
out_data_t = struct2table(out_data);
%--------------------------------------------------------------------------
end