resultFile = '..\Data\Distance_FixedAngle_noiseExpected_phaseMC.mat';
if ~isfile(resultFile)
    error('Plot:MissingCorrectedData', ...
        'Run the corrected Distance_FixedAngle simulation before plotting: %s', resultFile);
end
load(resultFile)
CRLB_mean_1 = mean(CRLB, 4);
CRLB_mean_2 = mean(CRLB_mean_1, 3);
P_mean = mean(P, 4);
P_sum = sum(P_mean,3);
%% Set figure properties
set(0,'defaultfigurecolor','w')

%% Create subplots for CRLB and Power
figure;
t = tiledlayout(1, 2, 'TileSpacing', 'Compact', 'Padding', 'Compact');
%% 1. CRLB Subplot
nexttile; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

ylabel('CRLB [rad^2]')
p1  = plot(Distance_Range(:,1), CRLB_mean_2(1,:));
    set(p1,'LineStyle','-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p2  = plot(Distance_Range(:,1), CRLB_mean_2(2,:));
    set(p2,'LineStyle','-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p3  = plot(Distance_Range(:,1), CRLB_mean_2(3,:));
    set(p3,'LineStyle','-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p4  = plot(Distance_Range(:,1), CRLB_mean_2(4,:));
    set(p4,'LineStyle','-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p5  = plot(Distance_Range(:,1), CRLB_mean_2(5,:));
    set(p5,'LineStyle','--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3)
    set(gca, 'YScale', 'log')

%% 2. Power Subplot
nexttile; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

ylabel('Power [dBm]')
p1  = plot(Distance_Range(:,1), 10*log10(P_sum(1,:)/0.001));
    set(p1,'LineStyle','-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3)
    set(gca, 'YScale', 'linear')
p2  = plot(Distance_Range(:,1), 10*log10(P_sum(2,:)/0.001));
    set(p2,'LineStyle','-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3)
    set(gca, 'YScale', 'linear')
p3  = plot(Distance_Range(:,1), 10*log10(P_sum(3,:)/0.001));
    set(p3,'LineStyle','-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3)
    set(gca, 'YScale', 'linear')
p4  = plot(Distance_Range(:,1), 10*log10(P_sum(4,:)/0.001));
    set(p4,'LineStyle','-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3)
    set(gca, 'YScale', 'linear')
p5  = plot(Distance_Range(:,1), 10*log10(P_sum(5,:)/0.001));
    set(p5,'LineStyle','--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3)
    set(gca, 'YScale', 'linear')
legend([p1, p2, p3, p4, p5], {
    'S-1',...
    'S-2',...
    'S-3',...
    'S-4',...
    'S-5'},...
    'Interpreter', 'tex', 'NumColumns', 1, 'FontSize', 16, 'FontName', 'Times New Roman');


%% Common X Label
xlabel(t, 'Distance [m]', 'FontSize', 16, 'FontName', 'Times New Roman');
