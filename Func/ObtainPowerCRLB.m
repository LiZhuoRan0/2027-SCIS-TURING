function [Pjam, Pcom, CRLBUU, CRLBLU, FIM] = ObtainPowerCRLB(Para)
%% Compute transmit power and the noise-expected, pilot-conditional CRLB.
% The channel phases and pilot matrices in Para are fixed for this call.
% The fifth output is optional and exposes the FIM for verification.

Pjam = norm(Para.F_jam, "fro")^2;
Pcom = norm(Para.F_com, "fro")^2;

X_tilde_jam = Para.F_jam * Para.S_jam;
X_tilde_com = Para.F_com * Para.S_com;
nAngles = Para.N_UU + Para.N_LU;
nParameters = 5 * nAngles;
nObservations = Para.N_rx * Para.N_pilot;
D_jam = complex(zeros(nObservations, nParameters));
D_com = complex(zeros(nObservations, nParameters));

% Each column is the derivative of the vectorized observation mean with
% respect to one real-valued parameter. The derivative helpers return the
% unscaled echo channel derivative, so apply the model's alpha scaling.
for parameterClass = 1:10
    isUU = JudgeUUorLU(parameterClass);
    nTargets = isUU * Para.N_UU + (1 - isUU) * Para.N_LU;
    for targetIndex = 1:nTargets
        if parameterClass <= 2
            [dh_jam, ~, ~, dh_com] = ObtainDerivative_h_theta( ...
                Para, isUU, targetIndex, isUU, targetIndex, ...
                parameterClass, parameterClass);
        else
            [dh_jam, ~, ~, dh_com] = ObtainDerivative_h_amplitude_amplitude( ...
                Para, isUU, targetIndex, isUU, targetIndex, ...
                parameterClass, parameterClass);
        end
        index = ObtainFIMindex(parameterClass, targetIndex, Para.N_UU, Para.N_LU);
        D_jam(:, index) = reshape(Para.alpha * dh_jam * X_tilde_jam, [], 1);
        D_com(:, index) = reshape(Para.alpha * dh_com * X_tilde_com, [], 1);
    end
end

% Both the known pilots and receive noise are normalized by sqrt(N_pilot).
% sigma2 already includes the same alpha^2 scaling as the echo channel.
% Pjam and Pcom therefore represent average per-pilot transmit power.
noiseVarianceJam = Para.sigma2_jam / Para.N_pilot;
noiseVarianceCom = Para.sigma2_com / Para.N_pilot;
if ~isfinite(noiseVarianceJam) || noiseVarianceJam <= 0 || ...
        ~isfinite(noiseVarianceCom) || noiseVarianceCom <= 0
    error('ObtainPowerCRLB:InvalidNoiseVariance', ...
        'The per-sample receive-noise variance must be positive and finite.');
end

FIM = 2 * real(D_jam' * D_jam) / noiseVarianceJam ...
    + 2 * real(D_com' * D_com) / noiseVarianceCom;
FIM = (FIM + FIM.') / 2;
if any(~isfinite(FIM(:)))
    error('ObtainPowerCRLB:InvalidFIM', 'The expected FIM contains non-finite values.');
end

% Eliminate the complex echo amplitudes as nuisance parameters before
% taking the diagonal of the angular CRLB.
A = FIM(1:nAngles, 1:nAngles);
B = FIM(1:nAngles, nAngles+1:end);
C = FIM(nAngles+1:end, nAngles+1:end);
conditionC = rcond(C);
if conditionC < 1e-12
    error('ObtainPowerCRLB:SingularNuisanceFIM', ...
        'The nuisance-parameter FIM is singular or ill-conditioned (rcond=%g).', conditionC);
end
angularInformation = A - B * (C \ B.');
angularInformation = (angularInformation + angularInformation.') / 2;
conditionAngular = rcond(angularInformation);
if any(~isfinite(angularInformation(:))) || conditionAngular < 1e-12
    error('ObtainPowerCRLB:SingularAngularFIM', ...
        'The angular information matrix is singular or ill-conditioned (rcond=%g).', conditionAngular);
end
CRLB = diag(angularInformation \ eye(nAngles));
if any(~isfinite(CRLB)) || any(CRLB < 0)
    error('ObtainPowerCRLB:InvalidCRLB', ...
        'The angular CRLB must be finite and nonnegative.');
end
CRLBUU = CRLB(1:Para.N_UU);
CRLBLU = CRLB(Para.N_UU+1:end);
end
