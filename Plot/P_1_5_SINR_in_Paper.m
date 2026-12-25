resultFile = '..\Data\SINR_noiseExpected_phaseMC.mat';
if ~isfile(resultFile)
    error('Plot:MissingCorrectedData', ...
        'Run the corrected SINR simulation before plotting: %s', resultFile);
end
load(resultFile)
CRLB_mean_1 = mean(CRLB, 4);
CRLB_mean_2 = mean(CRLB_mean_1, 3);
P_mean = mean(P, 4);
P_sum = sum(P_mean,3);
%% Set figure properties
set(0,'defaultfigurecolor','w')

%% Create figure with subplots
figure;
t = tiledlayout(1, 2, 'TileSpacing', 'Compact', 'Padding', 'Compact');
%% 1. CRLB Subplot
nexttile; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

ylabel('CRLB [rad^2]');
set(gca, 'YScale', 'log');

p1  = plot(Thre_SINRs_UU, CRLB_mean_2(1,:), 'LineStyle', '-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3);
p2  = plot(Thre_SINRs_UU, CRLB_mean_2(2,:), 'LineStyle', '-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3);
p3  = plot(Thre_SINRs_UU, CRLB_mean_2(3,:), 'LineStyle', '-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3);
p4  = plot(Thre_SINRs_UU, CRLB_mean_2(4,:), 'LineStyle', '-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3);
p5  = plot(Thre_SINRs_UU, CRLB_mean_2(5,:), 'LineStyle', '--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3);

% legend([p1, p2, p3, p4, p5], {
%     'Scheme-1',...
%     'Scheme-2',...
%     'Scheme-3',...
%     'Scheme-4',...
%     'Scheme-5'},...
%     'Interpreter', 'tex', 'NumColumns', 1, 'FontSize', 16, 'FontName', 'Times New Roman');

%% 2. Power Subplot
nexttile; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

ylabel('Power [dBm]');
set(gca, 'YScale', 'linear')

p6  = plot(Thre_SINRs_UU, 10*log10(P_sum(1,:)/0.001), 'LineStyle', '-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3);
p7  = plot(Thre_SINRs_UU, 10*log10(P_sum(2,:)/0.001), 'LineStyle', '-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3);
p8  = plot(Thre_SINRs_UU, 10*log10(P_sum(3,:)/0.001), 'LineStyle', '-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3);
p9  = plot(Thre_SINRs_UU, 10*log10(P_sum(4,:)/0.001), 'LineStyle', '-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3);
p10 = plot(Thre_SINRs_UU, 10*log10(P_sum(5,:)/0.001), 'LineStyle', '--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3);

legend([p6, p7, p8, p9, p10], {
    'S-1',...
    'S-2',...
    'S-3',...
    'S-4',...
    'S-5'},...
    'Interpreter', 'tex', 'NumColumns', 1, 'FontSize', 16, 'FontName', 'Times New Roman');

xlabel(t, 'SINR Threshold [dB]', 'FontSize', 16, 'FontName', 'Times New Roman');
