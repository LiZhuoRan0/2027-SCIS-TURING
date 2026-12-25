function ExportCorrectedFigures()
% Export figures from complete corrected fixed-scenario simulations.
plotDir = fileparts(mfilename('fullpath'));
dataDir = fullfile(plotDir, '..', 'Data');
outputDir = fullfile(plotDir, '..', 'results', 'figures');
oldDir = pwd;
directoryCleanup = onCleanup(@() cd(oldDir));
cd(plotDir);
addpath(fullfile(plotDir, 'SinglePlot'));

paperPlots = {
    'Distance', 'Distance_FixedAngle', 'P_1_5_Distance_in_Paper';
    'Tx',       'Tx',                  'P_1_5_Tx_in_Paper';
    'Rx',       'Rx',                  'P_1_5_Rx_in_Paper';
    'SINR',     'SINR',                'P_1_5_SINR_in_Paper';
    'Rate',     'Rate',                'P_1_5_Rate_in_Paper'
};
for k = 1:size(paperPlots, 1)
    assertCompleteResult(dataDir, paperPlots{k, 2});
end
for name = {'UU', 'LU'}
    assertCompleteResult(dataDir, name{1});
end
if ~isfolder(outputDir)
    mkdir(outputDir);
end

oldVisibility = get(0, 'DefaultFigureVisible');
visibilityCleanup = onCleanup(@() set(0, 'DefaultFigureVisible', oldVisibility));
set(0, 'DefaultFigureVisible', 'off');
for k = 1:size(paperPlots, 1)
    close all;
    eval(paperPlots{k, 3});
    figures = findall(0, 'Type', 'figure');
    assert(isscalar(figures), 'Expected one figure from %s.', paperPlots{k, 3});
    legendHandle = findall(figures, 'Type', 'Legend');
    if ~isempty(legendHandle)
        legendHandle(1).Orientation = 'horizontal';
        legendHandle(1).NumColumns = 5;
        legendHandle(1).Layout.Tile = 'south';
    end
    exportOne(figures, paperPlots{k, 1}, outputDir);
end

for name = {'UU', 'LU'}
    close all;
    eval(['P_1_5_' name{1}]);
    figures = findall(0, 'Type', 'figure');
    assert(numel(figures) == 2, 'Expected two figures from %s.', name{1});
    [~, order] = sort([figures.Number]);
    figures = figures(order);
    crlbLegend = findall(figures(1), 'Type', 'Legend');
    powerLegend = findall(figures(2), 'Type', 'Legend');
    crlbLegend(1).Location = 'eastoutside';
    powerLegend(1).Location = 'eastoutside';
    exportOne(figures(1), [name{1} '_CRLB'], outputDir);
    exportOne(figures(2), [name{1} '_Power'], outputDir);
end
close all;
end

function assertCompleteResult(dataDir, name)
resultFile = fullfile(dataDir, [name '_noiseExpected_phaseMC.mat']);
assert(isfile(resultFile), 'Missing corrected result: %s', resultFile);
result = load(resultFile, 'Nit', 'P', 'CRLB');
assert(result.Nit == size(result.P, 4), ...
    'Incomplete Monte Carlo result: %s', resultFile);
assert(all(isfinite(result.P(:))) && all(result.P(:) > 0), ...
    'Invalid or incomplete power data: %s', resultFile);
if iscell(result.CRLB)
    complete = all(cellfun(@(x) all(isfinite(x(:))) && all(x(:) > 0), result.CRLB));
else
    complete = all(isfinite(result.CRLB(:))) && all(result.CRLB(:) > 0);
end
assert(complete, 'Invalid or incomplete CRLB data: %s', resultFile);
end

function exportOne(fig, name, outputDir)
annotateExplicitScientificMultipliers(fig);
exportgraphics(fig, fullfile(outputDir, [name '.png']), 'Resolution', 300);
fprintf('Exported %s\n', name);
end

function annotateExplicitScientificMultipliers(fig)
% exportgraphics can omit MATLAB's automatic logarithmic-axis multiplier.
% Draw a conventional multiplier above each log axis whose tick labels are
% otherwise expressed only as mantissas (for example, 2, 4, 6, 8, 10).
axesHandles = findall(fig, 'Type', 'axes');
for k = 1:numel(axesHandles)
    ax = axesHandles(k);
    if ~strcmpi(ax.YScale, 'log')
        continue;
    end
    exponent = double(round(ax.YAxis.Exponent));
    if exponent == 0
        continue;
    end
    if strcmp(ax.Title.Tag, 'ExplicitScientificMultiplier')
        continue;
    end
    ticks = ax.YTick;
    scaledTicks = ticks / 10^exponent;
    tickLabels = arrayfun(@(value) sprintf('%.6g', value), ...
        scaledTicks, 'UniformOutput', false);
    % Setting Exponent to zero suppresses MATLAB's automatic secondary
    % multiplier. Keep the log scale, restore the original tick positions,
    % and supply mantissa-only labels so the explicit title remains unique.
    ax.YAxis.Exponent = 0;
    ax.YTick = ticks;
    ax.YTickLabel = tickLabels;
    multiplier = sprintf('\\times10^{%d}', exponent);
    % A title, rather than detached text, makes the layout engine reserve
    % space above the axes so the exponent cannot be clipped on export.
    ax.Title.String = multiplier;
    ax.Title.HorizontalAlignment = 'left';
    ax.Title.FontName = ax.FontName;
    ax.Title.FontSize = max(ax.FontSize - 1, 8);
    ax.Title.FontWeight = 'normal';
    ax.Title.Tag = 'ExplicitScientificMultiplier';
end
end
