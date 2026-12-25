resultFile = '..\Data\UU_noiseExpected_phaseMC.mat';
if ~isfile(resultFile)
    error('Plot:MissingCorrectedData', ...
        'Run the corrected UU simulation before plotting: %s', resultFile);
end
load(resultFile)
%% 1. CRLB
CRLB_mean = zeros(5, length(N_UUs));
for i_UU = 1:length(N_UUs)
    CRLB_mean(:, i_UU) = mean(mean(CRLB{i_UU}, 3), 2);
end

set(0,'defaultfigurecolor','w') 
figure; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

xlabel('Number of Unauthorized UAVs');
ylabel('CRLB [rad^2]')
p1  = plot(N_UUs, CRLB_mean(1,:));
    set(p1,'LineStyle','-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p2  = plot(N_UUs, CRLB_mean(2,:));
    set(p2,'LineStyle','-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p3  = plot(N_UUs, CRLB_mean(3,:));
    set(p3,'LineStyle','-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p4  = plot(N_UUs, CRLB_mean(4,:));
    set(p4,'LineStyle','-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
p5  = plot(N_UUs, CRLB_mean(5,:));
    set(p5,'LineStyle','--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3)
    set(gca, 'YScale', 'log')
axes('position',get(gca,'position'),'visible','off');
l1 = legend([p1, p2, p3, p4, p5],{
        'Scheme-1',...
        'Scheme-2',...
        'Scheme-3',...
        'Scheme-4',...
        'Scheme-5'},...
        'Interpreter','tex',...
        'NumColumns', 1);
l1.FontSize = 16;
l1.FontName = 'Times New Roman';
%% 2. Power
P_mean = mean(P, 4);
P_sum = sum(P_mean,3);

set(0,'defaultfigurecolor','w') 
figure; hold on; box on; grid on;
set(gca,'FontName','Times New Roman','FontSize',16);

xlabel('Number of Unauthorized UAVs');
ylabel('Power [dBm]')
p1  = plot(N_UUs, 10*log10(P_sum(1,:)/0.001));
    set(p1,'LineStyle','-', 'Marker', 'o', 'Color', 'r', 'LineWidth', 3)

p2  = plot(N_UUs, 10*log10(P_sum(2,:)/0.001));
    set(p2,'LineStyle','-', 'Marker', 'o', 'Color', 'g', 'LineWidth', 3)

p3  = plot(N_UUs, 10*log10(P_sum(3,:)/0.001));
    set(p3,'LineStyle','-', 'Marker', 'o', 'Color', 'b', 'LineWidth', 3)

p4  = plot(N_UUs, 10*log10(P_sum(4,:)/0.001));
    set(p4,'LineStyle','-', 'Marker', 'o', 'Color', 'm', 'LineWidth', 3)

p5  = plot(N_UUs, 10*log10(P_sum(5,:)/0.001));
    set(p5,'LineStyle','--', 'Marker', 'o', 'Color', 'c', 'LineWidth', 3)


ah1=axes('position',get(gca,'position'),'visible','off'); 
l1 = legend([p1, p2, p3, p4, p5],{
        'Scheme-1',...
        'Scheme-2',...
        'Scheme-3',...
        'Scheme-4',...
        'Scheme-5'},...
        'Interpreter','tex',...
        'NumColumns', 1);
l1.FontSize = 16;
l1.FontName = 'Times New Roman';
