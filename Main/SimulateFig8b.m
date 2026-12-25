function result = SimulateFig8b(distance, Nit, outputFile)
% Compare Schemes 1 and 5 at fixed target angles for Fig. 8(b).
% Each realization resamples channel phases and known pilot symbols.

arguments
    distance (1,1) double {mustBePositive}
    Nit (1,1) double {mustBeInteger, mustBePositive}
    outputFile (1,1) string = ""
end

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'Func'));
rng(996);
N_LU = 2;
N_UU = 2;
N_tx = 128;
N_rx = 128;
N_pilot = 100;
Thre_SINR_UU = -20;
Thre_Rate_LU = 10;
Schemes = [1 5];
Distance = repmat(distance, 1, N_UU + N_LU);
AoD = linspace(-60, 60, N_UU + N_LU);

P = zeros(numel(Schemes), 2, Nit);
CRLB = zeros(numel(Schemes), N_UU + N_LU, Nit);
for realization = 1:Nit
    % The two schemes share one physical channel in this realization.
    base = ParaClass(N_LU, N_UU, N_tx, N_rx, N_pilot, ...
        Thre_SINR_UU, Thre_Rate_LU, AoD, Distance, Schemes(1));
    for schemeIndex = 1:numel(Schemes)
        para = base;
        para.Scheme = Schemes(schemeIndex);
        para = para.ObtainBeamformer();
        para = para.UpdatePilots();
        [Pjam, Pcom, crlbUU, crlbLU] = ObtainPowerCRLB(para);
        P(schemeIndex, :, realization) = [Pjam Pcom];
        CRLB(schemeIndex, :, realization) = reshape([crlbUU; crlbLU], 1, []);
    end
    if mod(realization, 100) == 0 || realization == Nit
        fprintf('Fig. 8(b): %d/%d realizations\n', realization, Nit);
    end
end
if any(~isfinite(P(:))) || any(P(:) <= 0) || ...
        any(~isfinite(CRLB(:))) || any(CRLB(:) <= 0)
    error('SimulateFig8b:InvalidResult', 'Invalid power or CRLB samples.');
end

result = struct('distance_m', distance, 'Nit', Nit, 'Schemes', Schemes, ...
    'N_LU', N_LU, 'N_UU', N_UU, 'N_tx', N_tx, 'N_rx', N_rx, ...
    'N_pilot', N_pilot, 'Thre_SINR_UU', Thre_SINR_UU, ...
    'Thre_Rate_LU', Thre_Rate_LU, 'AoD', AoD, 'P', P, 'CRLB', CRLB);
if outputFile ~= ""
    save(outputFile, '-struct', 'result');
end
end
