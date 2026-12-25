function run_all(Nit, workerCount, experiments)
%RUN_ALL Reproduce all paper simulations and export PNG figures.
%
%   run_all
%       Runs the full 1000-realization study using up to ten local workers
%       when Parallel Computing Toolbox is available.
%
%   run_all(Nit, workerCount)
%       Overrides the Monte Carlo sample count and the local worker count.
%       Use workerCount=0 for a serial run.
%
%   run_all(Nit, workerCount, experiments)
%       Runs a subset such as "sinr", "fig8b_random", or "tradeoff".
%       PNG export runs when all experiment data are present.

if nargin < 1 || isempty(Nit)
    Nit = 1000;
end
if nargin < 2 || isempty(workerCount)
    workerCount = recommendedWorkerCount();
end
allExperiments = ["uu", "lu", "sinr", "rate", "tx", "rx", ...
    "distance", "fig8b_fixed", "fig8b_random", "tradeoff"];
if nargin < 3 || isempty(experiments)
    experiments = allExperiments;
else
    experiments = lower(string(experiments));
end
experiments = cellstr(experiments(:).');
assert(all(ismember(experiments, cellstr(allExperiments))), ...
    'Unknown experiment name. Valid names: %s', ...
    strjoin(cellstr(allExperiments), ', '));
assert(Nit > 0 && Nit == fix(Nit), 'Nit must be a positive integer.');
assert(workerCount >= 0 && workerCount == fix(workerCount), ...
    'workerCount must be a nonnegative integer.');

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'Main'), fullfile(root, 'Func'), ...
    fullfile(root, 'Plot'), fullfile(root, 'Plot', 'SinglePlot'));
dataDir = fullfile(root, 'Data');
figureDir = fullfile(root, 'results', 'figures');
if ~isfolder(dataDir)
    mkdir(dataDir);
end
if ~isfolder(figureDir)
    mkdir(figureDir);
end

startedPool = false;
if workerCount > 0
    pool = gcp('nocreate');
    if isempty(pool)
        parpool('local', workerCount);
        startedPool = true;
    end
end
poolCleanup = onCleanup(@() closeStartedPool(startedPool));

fprintf('\nTURING reproduction: Nit=%d, workers=%d\n', Nit, workerCount);
experimentToSweep = struct( ...
    'uu', "uu", 'lu', "lu", 'sinr', "sinr", 'rate', "rate", ...
    'tx', "tx", 'rx', "rx", 'distance', "distance");
sweepToFile = struct( ...
    'uu', "UU_noiseExpected_phaseMC.mat", ...
    'lu', "LU_noiseExpected_phaseMC.mat", ...
    'sinr', "SINR_noiseExpected_phaseMC.mat", ...
    'rate', "Rate_noiseExpected_phaseMC.mat", ...
    'tx', "Tx_noiseExpected_phaseMC.mat", ...
    'rx', "Rx_noiseExpected_phaseMC.mat", ...
    'distance', "Distance_FixedAngle_noiseExpected_phaseMC.mat");
for index = 1:numel(experiments)
    name = experiments{index};
    if isfield(experimentToSweep, name)
        sweepName = experimentToSweep.(name);
        outputFile = fullfile(dataDir, sweepToFile.(name));
        SimulateSweep(sweepName, Nit, workerCount, outputFile);
    elseif strcmp(name, 'fig8b_fixed')
        SimulateFig8b(200, Nit, fullfile(dataDir, ...
            'Fig8b_FixedAngle_200m_noiseExpected_phaseMC.mat'));
    elseif strcmp(name, 'fig8b_random')
        SimulateFig8bRandomAngle(Nit, fullfile(dataDir, ...
            'Fig8b_RandomAngle_200m_noiseExpected_phaseMC.mat'));
    elseif strcmp(name, 'tradeoff')
        SimulateTradeoff(Nit, fullfile(dataDir, ...
            'Tradeoff_noiseExpected_phaseMC.mat'), ...
            6:0.5:14, -24:0.5:-16, workerCount);
    end
end

dataFiles = [ ...
    "UU_noiseExpected_phaseMC.mat", ...
    "LU_noiseExpected_phaseMC.mat", ...
    "SINR_noiseExpected_phaseMC.mat", ...
    "Rate_noiseExpected_phaseMC.mat", ...
    "Tx_noiseExpected_phaseMC.mat", ...
    "Rx_noiseExpected_phaseMC.mat", ...
    "Distance_FixedAngle_noiseExpected_phaseMC.mat", ...
    "Fig8b_FixedAngle_200m_noiseExpected_phaseMC.mat", ...
    "Fig8b_RandomAngle_200m_noiseExpected_phaseMC.mat", ...
    "Tradeoff_noiseExpected_phaseMC.mat"];
if all(isfile(fullfile(string(dataDir), dataFiles)))
    fprintf('\nAll simulation data are present; exporting PNG figures...\n');
    ExportCorrectedFigures();
    ExportCorrectedTradeoff();
    ExportCorrectedFig8b();
    ExportCorrectedFig8bRandomAngle();
    fprintf('Finished. PNG figures: %s\n', figureDir);
else
    fprintf(['Subset finished. Run all experiments to export the complete ', ...
        'PNG set.\n']);
end
end

function count = recommendedWorkerCount()
count = 0;
if license('test', 'Distrib_Computing_Toolbox') && ...
        ~isempty(which('parpool'))
    count = min(10, max(1, feature('numcores')));
end
end

function closeStartedPool(startedPool)
if startedPool
    pool = gcp('nocreate');
    if ~isempty(pool)
        delete(pool);
    end
end
end
