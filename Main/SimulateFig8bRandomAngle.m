function result = SimulateFig8bRandomAngle(Nit, outputFile)
% Original Fig. 8(b) scenario: random separated angles at 200 m.
% The FIM is noise-expected within each realization; its CRLB is then
% averaged across independently regenerated angles, phases and pilots.
arguments
    Nit (1,1) double {mustBeInteger, mustBePositive} = 1000
    outputFile (1,1) string = ""
end
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'Func'));
rng(996);
N_LU = 2; N_UU = 2; N_tx = 128; N_rx = 128; N_pilot = 100;
Thre_SINR_UU = -20; Thre_Rate_LU = 10;
Schemes = [1 5]; Distance = 200 * ones(1, 4);
angleRange = [-60 60]; minimumGap = 10;
P = zeros(2, 2, Nit);
CRLB = zeros(2, 4, Nit);
AoD_samples = zeros(2, 4, Nit);
for s = 1:2
    for i = 1:Nit
        AoD = GenerateSeparatedAngles(angleRange(1), angleRange(2), minimumGap, 4);
        para = ParaClass(N_LU, N_UU, N_tx, N_rx, N_pilot, ...
            Thre_SINR_UU, Thre_Rate_LU, AoD, Distance, Schemes(s));
        para = para.UpdatePilots();
        [pj, pc, cu, cl] = ObtainPowerCRLB(para);
        P(s, :, i) = [pj pc];
        CRLB(s, :, i) = reshape([cu; cl], 1, []);
        AoD_samples(s, :, i) = AoD;
        if mod(i, 100) == 0 || i == Nit
            fprintf('Random-angle Fig. 8(b): scheme %d, %d/%d\n', Schemes(s), i, Nit);
        end
    end
end
assert(all(isfinite(P(:)) & P(:) > 0) && ...
    all(isfinite(CRLB(:)) & CRLB(:) > 0), 'Invalid simulation result.');
result = struct('Nit', Nit, 'rngSeed', 996, 'Schemes', Schemes, ...
    'N_LU', N_LU, 'N_UU', N_UU, 'N_tx', N_tx, 'N_rx', N_rx, ...
    'N_pilot', N_pilot, 'Thre_SINR_UU', Thre_SINR_UU, ...
    'Thre_Rate_LU', Thre_Rate_LU, 'Distance', Distance, ...
    'angleRange', angleRange, 'minimumGap', minimumGap, ...
    'AoD_samples', AoD_samples, 'P', P, 'CRLB', CRLB);
if outputFile ~= ""
    save(outputFile, '-struct', 'result');
end
end
