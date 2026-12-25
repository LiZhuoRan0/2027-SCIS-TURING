function ExportCorrectedFig8bRandomAngle()
% Recreate the original one-chart, two-sided Fig. 8(b) layout.
root = fileparts(fileparts(mfilename('fullpath')));
dataFile = fullfile(root, 'Data', ...
    'Fig8b_RandomAngle_200m_noiseExpected_phaseMC.mat');
outputDir = fullfile(root, 'results', 'figures');
assert(isfile(dataFile), 'Missing Fig. 8(b) result: %s', dataFile);
d = load(dataFile);
assert(d.Nit == size(d.P, 3) && isequal(d.Schemes, [1 5]) && ...
    isequal(d.Distance, [200 200 200 200]) && ...
    size(d.P, 1) == 2 && size(d.P, 2) == 2 && size(d.P, 3) == d.Nit && ...
    size(d.CRLB, 1) == 2 && size(d.CRLB, 2) == 4 && ...
    size(d.CRLB, 3) == d.Nit && ...
    size(d.AoD_samples, 1) == 2 && size(d.AoD_samples, 2) == 4 && ...
    size(d.AoD_samples, 3) == d.Nit && ...
    all(diff(sort(d.AoD_samples, 2), 1, 2) > 10, 'all'), ...
    'Incomplete Fig. 8(b) result.');
assert(all(isfinite(d.P(:))) && all(d.P(:) > 0) && ...
    all(isfinite(d.CRLB(:))) && all(d.CRLB(:) > 0), ...
    'Invalid Fig. 8(b) samples.');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

powerSamples = reshape(sum(d.P, 2), 2, d.Nit);
boundSamples = reshape(mean(d.CRLB, 2), 2, d.Nit);
powerMean = mean(powerSamples, 2);
boundMean = mean(boundSamples, 2);
boundHalfWidth = 1.96 * std(boundSamples, 0, 2) / sqrt(d.Nit);
powerDbm = 10 * log10(powerMean / 1e-3);
boundDb = 10 * log10(boundMean);
boundLow = 10 * log10(boundMean - boundHalfWidth);
boundHigh = 10 * log10(boundMean + boundHalfWidth);

% The corrected powers are negative in dBm. Shift only the displayed pink
% bar heights by +30 dB to retain the original above/below-zero layout.
% The bar labels show the actual, unshifted dBm values.
displayOffsetDb = 30;
powerDisplay = powerDbm + displayOffsetDb;
pink = [1.0 0.50 0.50];
blue = [0.44 0.56 0.97];
x = [1 2];
fig = figure('Visible', 'off', 'Color', 'w', ...
    'Position', [100 100 625 476]);
ax = axes('Parent', fig, 'Position', [0.22 0.16 0.74 0.80]);
hold(ax, 'on');
bar(ax, x, powerDisplay, 0.50, 'FaceColor', pink, ...
    'EdgeColor', 'k', 'LineWidth', 1.6);
bar(ax, x, boundDb, 0.50, 'FaceColor', blue, ...
    'EdgeColor', 'k', 'LineWidth', 1.6);
errorbar(ax, x, boundDb, boundDb - boundLow, boundHigh - boundDb, ...
    'k', 'LineStyle', 'none', 'LineWidth', 1.4, 'CapSize', 14);
yline(ax, 0, 'k-', 'LineWidth', 1.8);
ax.XLim = [0.35 2.65];
ax.YLim = [-52 24];
ax.XTick = x;
ax.XTickLabel = {'Scheme 1', 'Scheme 5'};
% The upper ticks show physical dBm values; the lower ticks show CRLB dB.
% The shared visual baseline is omitted from the tick labels because the
% two quantities have different reference values there.
ax.YTick = [-50 -40 -30 -20 -10 10 20];
ax.YTickLabel = {'-50', '-40', '-30', '-20', '-10', '-20', '-10'};
ax.FontName = 'Times New Roman';
ax.FontSize = 16;
ax.LineWidth = 0.7;
ax.Box = 'off';
ax.Layer = 'top';
grid(ax, 'on');
ax.GridAlpha = 0.17;

for k = 1:2
    text(ax, x(k), powerDisplay(k) / 2, sprintf('%.2f', powerDbm(k)), ...
        'HorizontalAlignment', 'center', 'FontSize', 16, ...
        'FontWeight', 'bold', 'FontName', 'Times New Roman');
    text(ax, x(k), boundDb(k) / 2, sprintf('%.2f', boundDb(k)), ...
        'HorizontalAlignment', 'center', 'FontSize', 16, ...
        'FontWeight', 'bold', 'FontName', 'Times New Roman');
end
text(ax, -0.13, 0.76, 'Power [dBm]', ...
    'Units', 'normalized', 'Rotation', 90, ...
    'HorizontalAlignment', 'center', 'Color', pink, ...
    'FontSize', 16, 'FontName', 'Times New Roman');
text(ax, -0.13, 0.25, 'CRLB [rad^2 in dB]', ...
    'Units', 'normalized', 'Rotation', 90, ...
    'HorizontalAlignment', 'center', 'Color', blue, ...
    'FontSize', 16, 'FontName', 'Times New Roman');
baseName = 'Fig8b_RandomAngle_200m';
exportgraphics(fig, fullfile(outputDir, [baseName '.png']), ...
    'Resolution', 300);
close(fig);
fprintf('Exported %s\n', baseName);
end
