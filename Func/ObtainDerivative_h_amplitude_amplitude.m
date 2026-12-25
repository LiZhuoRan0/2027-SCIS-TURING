function [p_hjam_p_a, p_hjam_p_b, pp_hjam_p_a_p_b,...
                      p_hcom_p_a, p_hcom_p_b, pp_hcom_p_a_p_b] = ObtainDerivative_h_amplitude_amplitude( ...
                      ...
                      Para, ...
                      UU_LU_a, ...
                      i_n_a, ...
                      UU_LU_b, ...
                      i_n_b,...
                      i_Para_class_a,...
                      i_Para_class_b)
%% a and b are both amplitudes, a is the 1st parameter, b is the 2nd parameter
% input
%       Para
%       UU_LU_a                     the 1st parameter belong UU or LU,
%                                   1:UU, 0:LU
%       i_n_a                       the index of parameter in UU_LU_a,
%                                   e.g., if UU_LU_a=1, i_n_a=2, this means
%                                   the angle of 2nd UU
%       UU_LU_b                     the 2nd parameter
%       i_n_b
%       i_Para_class_a              the 1st parameter
%       i_Para_class_b              the 2nd parameter
% output
%       p_hjam_p_a
%       p_hjam_p_b
%       pp_hjam_p_a_p_b
%       p_hcom_p_a
%       p_hcom_p_b
%       pp_hcom_p_a_p_b
%%
pp_hjam_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
pp_hcom_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
%%
if UU_LU_a==1
    theta_a = Para.theta_UU(i_n_a);
else
    theta_a = Para.theta_LU(i_n_a);
end

if UU_LU_b==1
    theta_b = Para.theta_UU(i_n_b);
else
    theta_b = Para.theta_LU(i_n_b);
end

d_lambda_jam = Para.d/Para.lambda_jam_c;
d_lambda_com = Para.d/Para.lambda_com_c;
%%
if mod(i_Para_class_a, 2) == 1
    % real part
    if i_Para_class_a >= 3 && i_Para_class_a <= 6
        p_hjam_p_a =  ...
            ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_jam)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_jam)' ...
            ;
        p_hcom_p_a = zeros(Para.N_rx, Para.N_tx);
    else
        p_hcom_p_a =  ...
            ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_com)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_com)' ...
            ;
        p_hjam_p_a = zeros(Para.N_rx, Para.N_tx);
    end
else
    % imaginary part
    if i_Para_class_a >= 3 && i_Para_class_a <= 6
        p_hjam_p_a = ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_jam)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_jam)') ...
            ;
        p_hcom_p_a = zeros(Para.N_rx, Para.N_tx);
    else
        p_hcom_p_a =  ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_com)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_com)') ...
            ;
        p_hjam_p_a = zeros(Para.N_rx, Para.N_tx);
    end
end
if mod(i_Para_class_b, 2) == 1
    % real part
    if i_Para_class_b >= 3 && i_Para_class_b <= 6
        p_hjam_p_b =  ...
            ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_jam)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_jam)' ...
            ;
        p_hcom_p_b = zeros(Para.N_rx, Para.N_tx);
    else
        p_hcom_p_b =  ...
            ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_com)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_com)' ...
            ;
        p_hjam_p_b = zeros(Para.N_rx, Para.N_tx);
    end
else
    % imaginary part
    if i_Para_class_b >= 3 && i_Para_class_b <= 6
        p_hjam_p_b =  ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_jam)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_jam)') ...
            ;
        p_hcom_p_b = zeros(Para.N_rx, Para.N_tx);
    else
        p_hcom_p_b =  ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_com)* ...
            ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_com)') ...
            ;
        p_hjam_p_b = zeros(Para.N_rx, Para.N_tx);
    end
end

end