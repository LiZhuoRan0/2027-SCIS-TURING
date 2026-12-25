function result = SimulateTradeoff(Nit, outputFile, rateGrid, sinrGrid, workerCount)
% Corrected Fig. 6(b) source data. The original grid is 17 by 17.
% Each grid point receives Nit independent phase/pilot realizations.
arguments
    Nit (1,1) double {mustBeInteger, mustBePositive} = 1000
    outputFile (1,1) string = ""
    rateGrid (1,:) double = 6:0.5:14
    sinrGrid (1,:) double = -24:0.5:-16
    workerCount (1,1) double {mustBeInteger, mustBeNonnegative} = 10
end
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'Func'));
if workerCount > 0 && isempty(gcp('nocreate'))
    parpool('local', workerCount);
end
N_LU = 2; N_UU = 2; N_tx = 128; N_rx = 128; N_pilot = 100;
Scheme = 5; Distance = 220; AoD = linspace(-60, 60, 4);
P = nan(numel(rateGrid), numel(sinrGrid), 2, Nit);
CRLB = nan(numel(rateGrid), numel(sinrGrid), 4, Nit);
if outputFile ~= "" && isfile(outputFile)
    previous = load(outputFile);
    assert(previous.Nit == Nit && previous.Scheme == Scheme && ...
        previous.Distance == Distance && ...
        isequal(previous.Thre_Rates_LU, rateGrid) && ...
        isequal(previous.Thre_SINRs_UU, sinrGrid), ...
        'Existing checkpoint uses different experiment settings.');
    P = previous.P;
    CRLB = previous.CRLB;
end
for ir = 1:numel(rateGrid)
    for is = 1:numel(sinrGrid)
        if all(isfinite(P(ir, is, :, :)), 'all') && ...
                all(isfinite(CRLB(ir, is, :, :)), 'all')
            continue
        end
        pointP = zeros(Nit, 2);
        pointCRLB = zeros(Nit, 4);
        if workerCount > 0
            parfor i = 1:Nit
                [pointP(i, :), pointCRLB(i, :)] = oneRealization( ...
                    996 + (ir - 1) * numel(sinrGrid) * Nit + ...
                    (is - 1) * Nit + i, N_LU, N_UU, N_tx, N_rx, ...
                    N_pilot, sinrGrid(is), rateGrid(ir), AoD, ...
                    Distance, Scheme); %#ok<PFBNS>
            end
        else
            for i = 1:Nit
                [pointP(i, :), pointCRLB(i, :)] = oneRealization( ...
                    996 + (ir - 1) * numel(sinrGrid) * Nit + ...
                    (is - 1) * Nit + i, N_LU, N_UU, N_tx, N_rx, ...
                    N_pilot, sinrGrid(is), rateGrid(ir), AoD, Distance, Scheme);
            end
        end
        P(ir, is, :, :) = permute(pointP, [3 4 2 1]);
        CRLB(ir, is, :, :) = permute(pointCRLB, [3 4 2 1]);
        fprintf('Tradeoff: rate %d/%d, SINR %d/%d, samples %d\n', ...
            ir, numel(rateGrid), is, numel(sinrGrid), Nit);
        if outputFile ~= ""
            result = makeResult();
            save(outputFile, '-struct', 'result');
        end
    end
end
result = makeResult();
assert(all(isfinite(P(:)) & P(:) > 0) && ...
    all(isfinite(CRLB(:)) & CRLB(:) > 0), 'Invalid simulation result.');

    function d = makeResult()
        d = struct('Nit', Nit, 'rngSeed', 996, 'N_LU', N_LU, ...
            'N_UU', N_UU, 'N_tx', N_tx, 'N_rx', N_rx, ...
            'N_pilot', N_pilot, 'Scheme', Scheme, 'Distance', Distance, ...
            'AoD', AoD, 'Thre_Rates_LU', rateGrid, ...
            'Thre_SINRs_UU', sinrGrid, 'P', P, 'CRLB', CRLB);
    end
end

function [power, bound] = oneRealization(seed, N_LU, N_UU, N_tx, N_rx, ...
    N_pilot, sinr, rate, AoD, Distance, Scheme)
rng(seed, 'twister');
para = ParaClass(N_LU, N_UU, N_tx, N_rx, N_pilot, ...
    sinr, rate, AoD, repmat(Distance, 1, N_LU + N_UU), Scheme);
para = para.UpdatePilots();
[pj, pc, cu, cl] = ObtainPowerCRLB(para);
power = [pj pc];
bound = reshape([cu; cl], 1, []);
end
