function result = SimulateSweep(experimentName, Nit, workerCount, outputFile)
% Run one of the seven one-dimensional Monte Carlo parameter sweeps.
%
% experimentName: "uu", "lu", "sinr", "rate", "tx", "rx", or "distance".
% Nit: number of independent channel-pilot realizations per grid point.
% workerCount: 0 for serial execution, or the local parallel-pool size.
% outputFile: MAT file used for generated simulation data.

arguments
    experimentName (1,1) string {mustBeMember(experimentName, ...
        ["uu" "lu" "sinr" "rate" "tx" "rx" "distance"])}
    Nit (1,1) double {mustBeInteger, mustBePositive} = 1000
    workerCount (1,1) double {mustBeInteger, mustBeNonnegative} = 0
    outputFile (1,1) string = ""
end

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'Func'));
if workerCount > 0 && isempty(gcp('nocreate'))
    parpool('local', workerCount);
end

experimentName = lower(experimentName);
cfg = sweepConfiguration(experimentName);
rng(cfg.rngSeed, 'twister');

numSchemes = numel(cfg.Schemes);
numPoints = numel(cfg.Values);
P = zeros(numSchemes, numPoints, 2, Nit);
if cfg.TargetCountVaries
    CRLB = cell(1, numPoints);
    for pointIndex = 1:numPoints
        CRLB{pointIndex} = zeros(numSchemes, ...
            cfg.TargetCounts(pointIndex), Nit);
    end
else
    CRLB = zeros(numSchemes, numPoints, cfg.TargetCount, Nit);
end

% The original implementation generates deterministic channel and pilot
% batches of ten before evaluating them. Keeping that batch size preserves
% the RNG stream regardless of how many workers are available.
generationBatchSize = 10;
useParallel = workerCount > 0;

for schemeIndex = 1:numSchemes
    for pointIndex = 1:numPoints
        point = pointConfiguration(cfg, pointIndex);
        para = ParaClass(point.N_LU, point.N_UU, point.N_tx, point.N_rx, ...
            cfg.N_pilot, point.sinr, point.rate, point.AoD, ...
            point.DistanceRange, cfg.Schemes(schemeIndex));
        para = para.UpdateDistance(point.DistanceRange);

        fprintf('%s: scheme %d/%d, point %d/%d\n', ...
            cfg.DisplayName, schemeIndex, numSchemes, ...
            pointIndex, numPoints);
        for batchStart = 1:generationBatchSize:Nit
            batchCount = min(generationBatchSize, Nit - batchStart + 1);
            batch = evaluateBatch(para, batchCount, useParallel);
            sampleIndices = batchStart:(batchStart + batchCount - 1);
            P(schemeIndex, pointIndex, :, sampleIndices) = ...
                permute(batch.power, [3 4 2 1]);
            if cfg.TargetCountVaries
                CRLB{pointIndex}(schemeIndex, :, sampleIndices) = ...
                    [batch.crlbUU; batch.crlbLU];
            else
                CRLB(schemeIndex, pointIndex, :, sampleIndices) = ...
                    [batch.crlbUU; batch.crlbLU];
            end
        end
    end
end

assert(all(isfinite(P(:)) & P(:) > 0), ...
    'SimulateSweep:InvalidPower', 'Power samples must be finite and positive.');
if cfg.TargetCountVaries
    validCRLB = all(cellfun( ...
        @(values) all(isfinite(values(:)) & values(:) > 0), CRLB));
else
    validCRLB = all(isfinite(CRLB(:)) & CRLB(:) > 0);
end
assert(validCRLB, 'SimulateSweep:InvalidCRLB', ...
    'CRLB samples must be finite and positive.');

result = makeResult(cfg, P, CRLB, Nit, workerCount);
if outputFile ~= ""
    outputDir = fileparts(outputFile);
    if outputDir ~= "" && ~isfolder(outputDir)
        mkdir(outputDir);
    end
    save(outputFile, '-struct', 'result', '-v7');
end
end

function cfg = sweepConfiguration(name)
cfg = struct( ...
    'Name', name, ...
    'Schemes', 1:5, ...
    'N_LU', 2, 'N_UU', 2, 'N_tx', 128, 'N_rx', 128, ...
    'N_pilot', 100, 'SINR', -20, 'Rate', 10, ...
    'Distance', 220, 'AngleMin', -60, 'AngleMax', 60, ...
    'rngSeed', 996, ...
    'TargetCountVaries', false, ...
    'Values', [], 'TargetCounts', [], 'TargetCount', 4);

switch name
    case "uu"
        cfg.DisplayName = 'Unauthorized-UAV count';
        cfg.Values = 1:4;
        cfg.TargetCountVaries = true;
        cfg.TargetCounts = cfg.Values + cfg.N_LU;
        cfg.OutputFile = "UU_noiseExpected_phaseMC.mat";
    case "lu"
        cfg.DisplayName = 'Legitimate-UAV count';
        cfg.Values = 1:4;
        cfg.TargetCountVaries = true;
        cfg.TargetCounts = cfg.Values + cfg.N_UU;
        cfg.OutputFile = "LU_noiseExpected_phaseMC.mat";
    case "sinr"
        cfg.DisplayName = 'SINR threshold';
        cfg.Values = [-24 -22 -20 -18 -16];
        cfg.OutputFile = "SINR_noiseExpected_phaseMC.mat";
    case "rate"
        cfg.DisplayName = 'Rate threshold';
        cfg.Values = [6 8 10 12 14];
        cfg.OutputFile = "Rate_noiseExpected_phaseMC.mat";
    case "tx"
        cfg.DisplayName = 'Transmit-antenna count';
        cfg.Values = [64 96 128 160 192];
        cfg.OutputFile = "Tx_noiseExpected_phaseMC.mat";
    case "rx"
        cfg.DisplayName = 'Receive-antenna count';
        cfg.Values = [64 96 128 160 192];
        cfg.OutputFile = "Rx_noiseExpected_phaseMC.mat";
    case "distance"
        cfg.DisplayName = 'Fixed-angle distance sweep';
        cfg.Values = linspace(100, 400, 6);
        cfg.OutputFile = "Distance_FixedAngle_noiseExpected_phaseMC.mat";
end
end

function point = pointConfiguration(cfg, pointIndex)
value = cfg.Values(pointIndex);
point.N_LU = cfg.N_LU;
point.N_UU = cfg.N_UU;
point.N_tx = cfg.N_tx;
point.N_rx = cfg.N_rx;
point.sinr = cfg.SINR;
point.rate = cfg.Rate;
point.distanceValue = cfg.Distance;

switch cfg.Name
    case "uu"
        point.N_UU = value;
    case "lu"
        point.N_LU = value;
    case "sinr"
        point.sinr = value;
    case "rate"
        point.rate = value;
    case "tx"
        point.N_tx = value;
    case "rx"
        point.N_rx = value;
    case "distance"
        point.distanceValue = value;
end
point.AoD = linspace(cfg.AngleMin, cfg.AngleMax, ...
    point.N_LU + point.N_UU);
point.DistanceRange = repmat(point.distanceValue, 1, ...
    point.N_LU + point.N_UU);
end

function batch = evaluateBatch(template, batchCount, useParallel)
paraArray = cell(1, batchCount);
for index = 1:batchCount
    paraArray{index} = template.GenChannel();
    paraArray{index} = paraArray{index}.UpdatePilots();
end

power = zeros(batchCount, 2);
crlbUU = cell(batchCount, 1);
crlbLU = cell(batchCount, 1);
if useParallel
    parfor index = 1:batchCount
        [power(index, :), crlbUU{index}, crlbLU{index}] = ...
            evaluateOne(paraArray{index});
    end
else
    for index = 1:batchCount
        [power(index, :), crlbUU{index}, crlbLU{index}] = ...
            evaluateOne(paraArray{index});
    end
end
batch.power = power;
batch.crlbUU = [crlbUU{:}];
batch.crlbLU = [crlbLU{:}];
end

function [power, crlbUU, crlbLU] = evaluateOne(para)
[pJam, pCom, crlbUU, crlbLU] = ObtainPowerCRLB(para);
power = [pJam pCom];
end

function result = makeResult(cfg, P, CRLB, Nit, workerCount)
result = struct();
result.experiment = cfg.Name;
result.Nit = Nit;
result.rngSeed = cfg.rngSeed;
result.generationBatchSize = 10;
result.workerCount = workerCount;
result.Schemes = cfg.Schemes;
result.N_LU = cfg.N_LU;
result.N_UU = cfg.N_UU;
result.N_tx = cfg.N_tx;
result.N_rx = cfg.N_rx;
result.N_pilot = cfg.N_pilot;
result.Thre_SINR_UU = cfg.SINR;
result.Thre_Rate_LU = cfg.Rate;
result.P = P;
result.CRLB = CRLB;

switch cfg.Name
    case "uu"
        result.N_UUs = cfg.Values;
        result.Distance = cfg.Distance;
    case "lu"
        result.N_LUs = cfg.Values;
        result.Distance = cfg.Distance;
    case "sinr"
        result.Thre_SINRs_UU = cfg.Values;
        result.Distance = cfg.Distance;
        result.AoD = linspace(cfg.AngleMin, cfg.AngleMax, ...
            cfg.N_LU + cfg.N_UU);
    case "rate"
        result.Thre_Rates_LU = cfg.Values;
        result.Distance = cfg.Distance;
        result.AoD = linspace(cfg.AngleMin, cfg.AngleMax, ...
            cfg.N_LU + cfg.N_UU);
    case "tx"
        result.N_txs = cfg.Values;
        result.Distance = cfg.Distance;
        result.AoD = linspace(cfg.AngleMin, cfg.AngleMax, ...
            cfg.N_LU + cfg.N_UU);
    case "rx"
        result.N_rxs = cfg.Values;
        result.Distance = cfg.Distance;
        result.AoD = linspace(cfg.AngleMin, cfg.AngleMax, ...
            cfg.N_LU + cfg.N_UU);
    case "distance"
        result.Scheme = cfg.Schemes;
        result.Distance_Range = repmat(cfg.Values.', 1, ...
            cfg.N_LU + cfg.N_UU);
end
end
