function [p_hjam_p_a, p_hjam_p_b, pp_hjam_p_a_p_b,...
          p_hcom_p_a, p_hcom_p_b, pp_hcom_p_a_p_b] = ObtainDerivative_h_amplitude_theta( ...
          ...
          Para, ...
          UU_LU_a, ...
          i_n_a, ...
          UU_LU_b, ...
          i_n_b,...
          i_Para_class_a,...
          i_Para_class_b)
%% a is amplitude, b is angle, a is the 1st parameter, b is the 2nd parameter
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
if UU_LU_a==1
    theta_a = Para.theta_UU(i_n_a);
else
    theta_a = Para.theta_LU(i_n_a);
end
if UU_LU_b==1
    theta_b = Para.theta_UU(i_n_b);
    amplitude_jam_b = Para.HH_jam_UU_amplitude(i_n_b);
    amplitude_com_b = Para.HH_com_UU_amplitude(i_n_b);
else
    theta_b = Para.theta_LU(i_n_b);
    amplitude_jam_b = Para.HH_jam_LU_amplitude(i_n_b);
    amplitude_com_b = Para.HH_com_LU_amplitude(i_n_b);
end

d_lambda_jam = Para.d/Para.lambda_jam_c;
d_lambda_com = Para.d/Para.lambda_com_c;
%%
if mod(i_Para_class_a, 2) == 1
    % real part
    if i_Para_class_a >= 3 && i_Para_class_a <= 6
        % the derivative of h with respect to alpha_jam
        p_hjam_p_a =  ...
            ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_jam) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_jam)' ...
            ;
        p_hcom_p_a = zeros(Para.N_rx, Para.N_tx);
    else
        % the derivative of h with respect to alpha_com
        p_hjam_p_a = zeros(Para.N_rx, Para.N_tx);
        p_hcom_p_a =  ...
        ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_com) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_com)' ...
        ;
    end
else
    % imaginary part
    if i_Para_class_a >= 3 && i_Para_class_a <= 6
        % the derivative of h with respect to alpha_jam
        p_hjam_p_a =  ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_jam) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_jam)') ...
            ;
        p_hcom_p_a = zeros(Para.N_rx, Para.N_tx);
    else
        % the derivative of h with respect to alpha_com
        p_hjam_p_a = zeros(Para.N_rx, Para.N_tx);
        p_hcom_p_a =  ...
            1j*(ObtainDerivativeSteeringvector(0, Para.N_rx, theta_a, d_lambda_com) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_a, d_lambda_com)') ...
            ;  
    end
end

p_hjam_p_b =  ...
    amplitude_jam_b * ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_jam)'...
    + amplitude_jam_b * ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_jam)' ...
    ;
p_hcom_p_b =  ...
    amplitude_com_b * ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_com)'...
    + amplitude_com_b * ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_com)' ...
    ;
%%
if JudgeBelongOneSubChannel(i_Para_class_a, i_Para_class_b, i_n_a, i_n_b)
    if mod(i_Para_class_a, 2) == 1 
        % real part
        if i_Para_class_a >= 3 && i_Para_class_a <= 6
            pp_hjam_p_a_p_b = ...
            ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_jam)' ...
            + ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_jam)' ...
                ;
            pp_hcom_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
        else
            pp_hjam_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
            pp_hcom_p_a_p_b = ...
            ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_com)' ...
            + ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_com)' ...
            ;
        end
    else
        % imaginary part
        if i_Para_class_a >= 3 && i_Para_class_a <= 6
            pp_hjam_p_a_p_b = ...
            1j*(ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_jam)' ...
            + ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_jam) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_jam)') ...
                ;
            pp_hcom_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
        else
            pp_hcom_p_a_p_b = ...
            1j*(ObtainDerivativeSteeringvector(1, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(0, Para.N_tx, theta_b, d_lambda_com)' ...
            + ObtainDerivativeSteeringvector(0, Para.N_rx, theta_b, d_lambda_com) * ObtainDerivativeSteeringvector(1, Para.N_tx, theta_b, d_lambda_com)') ...
            ;        
            pp_hjam_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
        end
    end
else
    pp_hjam_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
    pp_hcom_p_a_p_b = zeros(Para.N_rx, Para.N_tx);
end
end