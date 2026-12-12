function plot_latents_id(data, mdl)
%% ------------------------------------------------PLOT Q MODEL PREDICTIONS

%--------------------------------------------------------------------------
% INPUTS:
%   data - single participant data
%   mdl  - mdl
%--------------------------------------------------------------------------


%% -----------------------------------------------EXTRACT DATA BY CONDITION
% INDICES
% condition
i_val = strcmp(data.out_data.condition, 'valued');
i_deval = strcmp(data.out_data.condition, 'devalued');


%% -----------------------------------------------------------------STAGE 1
figure;

%% ------------------------------------PLOT MODEL PREDICTIONS ACROSS TRIALS
%% CHOICE DATA
subplot(6,3,1)
y1 = plot(data.out_data.stage1_enter);
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage1_enter)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('enter choice at stage 1');
% title
title('predictions across trials');

%% Q-VALUES
subplot(6,3,4)
value1 = plot(data.out_data.stage1_qv(:,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage1_qv(:,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage1_qv)]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 1');
legend(data.out_data.stage1_left{1}, data.out_data.stage1_right{1});

%% PREDICTION ERRORS
subplot(6,3,7);
PE1 = plot(data.out_data.stage1_pe(:, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage1_pe(:, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage1_out, 'k*');
xlim([0, length(data.out_data.stage1_pe)]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error');

%% CHOICE PROBABILITY
subplot(6,3,10);
CP1 = plot(data.out_data.stage1_cp(:, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage1_cp(:, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage1_choice - 1, 'k*');
xlim([0, length(data.CP1)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability');

%% CHOICE TRACE
subplot(6,3,13);
CT1 = plot(data.out_data.stage1_ct(:, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage1_ct(:, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage1_choice - 1, 'k*');
xlim([0, length(data.out_data.stage1_ct)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace');

%% CHOICE PREDICTION ERROR
subplot(6,3,16);
CPE1 = plot(data.out_data.stage1_cpe_c(:, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage1_cpe_u(:, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage1_choice - 1, 'k*');
xlim([0, length(data.out_data.stage1_cpe_c)]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error');
legend('chosen', 'unchosen');

%% ---------------------------------PLOT MODEL PREDICTIONS FOR EACH OUTCOME

%% -----------------------------------------------------------VALUED CASINO
%% CHOICE DATA
subplot(6,3,2);
y1 = plot(data.out_data.stage1_enter(i_val==1));
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage1_enter(i_val==1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('enter choice at stage 1');
% title
title('predictions across valued casino trials');

%% Q-VALUES
subplot(6,3,5);
value1 = plot(data.out_data.stage1_qv(i_val,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage1_qv(i_val,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage1_qv(i_val,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 1');
legend(data.out_data.stage1_left{1}, data.out_data.stage1_right{1});

%% PREDICTION ERRORS
subplot(6,3,8);
PE1 = plot(data.out_data.stage1_pe(i_val, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage1_pe(i_val, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage1_out(i_val), 'k*');
xlim([0, length(data.out_data.stage1_pe(i_val))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error at stage 1');

%% CHOICE PROBABILITY
subplot(6,3,11);
CP1 = plot(data.out_data.stage1_cp(i_val, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage1_cp(i_val, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_val) - 1, 'k*');
xlim([0, length(data.out_data.stage1_cp(i_val,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability at stage 1');

%% CHOICE TRACE
subplot(6,3,14);
CT1 = plot(data.out_data.stage1_ct(i_val, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage1_ct(i_val, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_val) - 1, 'k*');
xlim([0, length(data.out_data.stage1_ct(i_val,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace at stage 1');

%% CHOICE PREDICTION ERROR
subplot(6,3,17);
CPE1 = plot(data.out_data.stage1_cpe_c(i_val, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage1_cpe_u(i_val, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_val)-1, 'k*');
xlim([0, length(data.out_data.stage1_cpe_c(i_val,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error at stage 1');
legend('chosen', 'unchosen');

%% ---------------------------------------------------------DEVALUED CASINO
%% CHOICE DATA
subplot(6,3,3);
y1 = plot(data.out_data.stage1_enter(i_deval==1));
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage1_enter(i_deval==1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('enter choice at stage 1');
% title
title('predictions across (to-be-)devalued casino trials');

%% Q-VALUES
subplot(6,3,6);
value1 = plot(data.out_data.stage1_qv(i_deval,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage1_qv(i_deval,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage1_qv(i_deval,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 1');
legend(data.out_data.stage1_left{1}, data.out_data.stage1_right{1});

%% PREDICTION ERRORS
subplot(6,3,9);
PE1 = plot(data.out_data.stage1_pe(i_deval, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage1_pe(i_deval, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage1_out(i_deval), 'k*');
xlim([0, length(data.out_data.stage1_pe(i_deval))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error at stage 1');

%% CHOICE PROBABILITY
subplot(6,3,12);
CP1 = plot(data.out_data.stage1_cp(i_deval, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage1_cp(i_deval, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_deval) - 1, 'k*');
xlim([0, length(data.out_data.stage1_cp(i_deval,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability at stage 1');

%% CHOICE TRACE
subplot(6,3,15);
CT1 = plot(data.out_data.stage1_ct(i_deval, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage1_ct(i_deval, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_deval) - 1, 'k*');
xlim([0, length(data.out_data.stage1_ct(i_deval,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace at stage 1');

%% CHOICE PREDICTION ERROR
subplot(6,3,18);
CPE1 = plot(data.out_data.stage1_cpe_c(i_deval, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage1_cpe_u(i_deval, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage1_choice(i_deval)-1, 'k*');
xlim([0, length(data.out_data.stage1_cpe_c(i_deval,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error at stage 1');
legend('chosen', 'unchosen');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% -----------------------------------------------------------------STAGE 2
figure;

%% ------------------------------------PLOT MODEL PREDICTIONS ACROSS TRIALS
%% CHOICE DATA
subplot(6,3,1);
y1 = plot(data.out_data.stage2_choice);
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage2_choice)]);
ylim([0.9, 2.1]);
xlabel('trials');
ylabel('choice at stage 2');
% title
title('predictions across trials');

%% Q-VALUES
subplot(6,3,4);
value1 = plot(data.out_data.stage2_qv(:,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage2_qv(:,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage2_qv)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 2');
legend('choice left', 'choice right');

%% PREDICTION ERRORS
subplot(6,3,7);
PE1 = plot(data.out_data.stage2_pe(:, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage2_pe(:, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage2_out, 'k*');
xlim([0, length(data.out_data.stage2_pe)]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error at stage 2');

%% CHOICE PROBABILITY
subplot(6,3,10);
CP1 = plot(data.out_data.stage2_cp(:, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage2_cp(:, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage2_choice - 1, 'k*');
xlim([0, length(data.out_data.stage2_cp)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability at stage 2');

%% CHOICE TRACE
subplot(6,3,13);
CT1 = plot(data.out_data.stage2_ct(:, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage2_ct(:, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage2_choice - 1, 'k*');
xlim([0, length(data.out_data.stage2_ct)]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace');

%% CHOICE PREDICTION ERROR
subplot(6,3,16);
CPE1 = plot(data.out_data.stage2_cpe_c(:, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage2_cpe_u(:, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage2_choice - 1, 'k*');
xlim([0, length(data.out_data.stage2_cpe_c)]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error');
legend('chosen', 'unchosen');


%% ---------------------------------PLOT MODEL PREDICTIONS FOR EACH OUTCOME

%% -----------------------------------------------------------VALUED CASINO
%% CHOICE DATA
subplot(6,3,2);
y1 = plot(data.out_data.stage2_choice(i_val==1));
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage2_choice(i_val==1))]);
ylim([0.9, 2.1]);
xlabel('trials');
ylabel('choice at stage 2');
% title
title('predictions across valued casino trials');

%% Q-VALUES
subplot(6,3,5)
value1 = plot(data.out_data.stage2_qv(i_val,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage2_qv(i_val,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage2_qv(i_val,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 2');
legend('choice left', 'choice right');

%% PREDICTION ERRORS
subplot(6,3,8);
PE1 = plot(data.out_data.stage2_pe(i_val, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage2_pe(i_val, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage2_out(i_val), 'k*');
xlim([0, length(data.out_data.stage2_pe(i_val))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error at stage 2');

%% CHOICE PROBABILITY
subplot(6,3,11);
CP1 = plot(data.out_data.stage2_cp(i_val, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage2_cp(i_val, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_val) - 1, 'k*');
xlim([0, length(data.out_data.stage2_cp(i_val,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability at stage 2');

%% CHOICE TRACE
subplot(6,3,14);
CT1 = plot(data.out_data.stage2_ct(i_val, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage2_ct(i_val, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_val) - 1, 'k*');
xlim([0, length(data.out_data.stage2_ct(i_val,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace at stage 2');

%% CHOICE PREDICTION ERROR
subplot(6,3,17);
CPE1 = plot(data.out_data.stage2_cpe_c(i_val, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage2_cpe_u(i_val, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_val)-1, 'k*');
xlim([0, length(data.out_data.stage2_cpe_c(i_val,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error at stage 2');
legend('chosen', 'unchosen');

%% ---------------------------------------------------------DEVALUED CASINO
%% CHOICE DATA
subplot(6,3,3);
y1 = plot(data.out_data.stage2_choice(i_deval==1));
set(y1, 'linewidth',2);
xlim([0, length(data.out_data.stage2_choice(i_deval==1))]);
ylim([0.9, 2.1]);
xlabel('trials');
ylabel('choice at stage 2');
% title
title('predictions across (to-be-)devalued casino trials');

%% Q-VALUES
subplot(6,3,6);
value1 = plot(data.out_data.stage2_qv(i_deval,1), '-b');
set(value1, 'linewidth', 2);
hold;
value2 = plot(data.out_data.stage2_qv(i_deval,2), '-g');
set(value2, 'linewidth', 2);
xlim([0, length(data.out_data.stage2_qv(i_deval,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Q-value (Q) at stage 2');
legend('choice left', 'choice right');

%% PREDICTION ERRORS
subplot(6,3,9);
PE1 = plot(data.out_data.stage2_pe(i_deval, 1), '-b');
set(PE1, 'linewidth', 2);
hold;
%     PE2 = plot(data.out_data.stage2_pe(i_deval, 2), '-g');
%     set(PE2, 'linewidth', 2);
plot(data.out_data.stage2_out(i_deval), 'k*');
xlim([0, length(data.out_data.stage2_pe(i_deval))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Prediction error at stage 2');

%% CHOICE PROBABILITY
subplot(6,3,12);
CP1 = plot(data.out_data.stage2_cp(i_deval, 1), '-b');
set(CP1, 'linewidth', 2);
hold;
CP2 = plot(data.out_data.stage2_cp(i_deval, 2), '-g');
set(CP2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_deval) - 1, 'k*');
xlim([0, length(data.out_data.stage2_cp(i_deval,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice probability at stage 2');

%% CHOICE TRACE
subplot(6,3,15);
CT1 = plot(data.out_data.stage2_ct(i_deval, 1), '-b');
set(CT1, 'linewidth', 2);
hold;
CT2 = plot(data.out_data.stage2_ct(i_deval, 2), '-g');
set(CT2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_deval) - 1, 'k*');
xlim([0, length(data.out_data.stage2_ct(i_deval,1))]);
ylim([-0.1, 1.1]);
xlabel('trials');
ylabel('Choice trace at stage 2');

%% CHOICE PREDICTION ERROR
subplot(6,3,18);
CPE1 = plot(data.out_data.stage2_cpe_c(i_deval, 1), '-b');
set(CPE1, 'linewidth', 2);
hold;
CPE2 = plot(data.out_data.stage2_cpe_u(i_deval, 1), '-g');
set(CPE2, 'linewidth', 2);
plot(data.out_data.stage2_choice(i_deval)-1, 'k*');
xlim([0, length(data.out_data.stage2_cpe_c(i_deval,1))]);
ylim([-1.1, 1.1]);
xlabel('trials');
ylabel('Choice prediction error at stage 2');
legend('chosen', 'unchosen');

%% -------------------------------------------------------------------TITLE
switch mdl
    case 'Q_std'
        txt = 'Q_{std}';
    case 'Q_std_cp'
        txt = 'Q_{std} with choice perseveration';
    case 'Q_std_asym'
        txt = 'asymmetric Q_{std}';
    case 'Q_std_asym_cp'
        txt = 'asymmetric Q_{std} with choice perseveration';
end
sgtitle(txt);
end