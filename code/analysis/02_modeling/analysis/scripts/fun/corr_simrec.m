function r_mat = corr_simrec(results)
%% ----------COMPUTE CORRELATION BETWEEN SIMULATED AND RECOVERED PARAMETERS

%--------------------------------------------------------------------------
% INPUTS:
% results     = results from simulations
% models      = models simulated
%
% OUTPUT:
% r_mat       = correlation matrices between simulated and 
%               recovered parameters
%--------------------------------------------------------------------------

%% PREALLOCATE MATRICES
% SIMULATED PARAMETERS
sim_param = nan(length(results), length(results(1).params));
% RECOVERED PARAMETERS 
rec_param = nan(length(results), length(results(1).rec_param));


%% COMPUTE CORRELATION MATRIX
% LOOP OVER SUBJECTS
for s = 1:length(results)
    sim_param(s,:) = results(s).params;    % simulated parameters
    rec_param(s,:) = results(s).rec_param; % recovered parameters
end

% ADD CORRELATION MATRIX FOR MODEL TO STRUCTURE
r_mat = corr(sim_param, rec_param);
end