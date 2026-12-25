function ExportCorrectedTradeoff(dataFile, outputDir)
% Export independent, corrected Fig. 6(b) surfaces for Visio assembly.
root = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1 || isempty(dataFile)
    dataFile = fullfile(root, 'Data', 'Tradeoff_noiseExpected_phaseMC.mat');
end
if nargin < 2 || isempty(outputDir)
    outputDir = fullfile(root, 'results', 'figures');
end
assert(isfile(dataFile), 'Missing corrected tradeoff result: %s', dataFile);
d = load(dataFile);
assert(d.Nit == size(d.P, 4) && d.Scheme == 5 && d.Distance == 220 && ...
    isequal(d.Thre_Rates_LU, 6:0.5:14) && ...
    isequal(d.Thre_SINRs_UU, -24:0.5:-16) && ...
    size(d.P, 1) == numel(d.Thre_Rates_LU) && ...
    size(d.P, 2) == numel(d.Thre_SINRs_UU) && ...
    size(d.P, 3) == 2 && size(d.P, 4) == d.Nit && ...
    size(d.CRLB, 1) == numel(d.Thre_Rates_LU) && ...
    size(d.CRLB, 2) == numel(d.Thre_SINRs_UU) && ...
    size(d.CRLB, 3) == 4 && size(d.CRLB, 4) == d.Nit && ...
    all(isfinite(d.P(:)) & d.P(:) > 0) && ...
    all(isfinite(d.CRLB(:)) & d.CRLB(:) > 0), ...
    'Corrected tradeoff result is incomplete or invalid.');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
crlbMean = mean(mean(d.CRLB, 4), 3);
powerMean = sum(mean(d.P, 4), 3);
makeSurface(d.Thre_SINRs_UU, d.Thre_Rates_LU, crlbMean, ...
    'Perception CRLB [rad^2]', 'Fig6b_Corrected_CRLB', true);
makeSurface(d.Thre_SINRs_UU, d.Thre_Rates_LU, ...
    10 * log10(powerMean / 1e-3), ...
    'Tx Power [dBm]', 'Fig6b_Corrected_Power', false);

    function makeSurface(x, y, z, zText, name, logarithmicZ)
        fig = figure('Visible', 'off', 'Color', 'w', ...
            'Position', [100 100 650 510]);
        ax = axes('Parent', fig);
        surf(ax, x, y, z, 'EdgeColor', 'none');
        if logarithmicZ
            ax.ZScale = 'log';
        end
        xlabel(ax, 'Jamming SINR [dB]');
        ylabel(ax, 'Comm. Rate [bit/s/Hz]');
        zlabel(ax, zText);
        colorbar(ax);
        colormap(ax, 'parula');
        ax.FontName = 'Times New Roman';
        ax.FontSize = 16;
        ax.XTick = [-24 -20 -16];
        ax.YTick = [6 10 14];
        view(ax, 45, 30);
        exportgraphics(fig, fullfile(outputDir, [name '.png']), ...
            'Resolution', 300);
        close(fig);
    end
end
