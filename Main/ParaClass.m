classdef ParaClass
% Class of system parameters   

properties
    Scheme      % 1~4
    alpha       % to make sure the computation accuracy
    B
    f_jam_c
    f_com_c
    lambda_jam_c
    lambda_com_c
    d
    G_tx
    G_rx
    N_tx
    N_rx
    N_LU
    N_UU
    N_pilot

    R_th
    SINR_th
    S_eff
    r_LU
    r_UU
    theta_LU
    theta_UU    
    
    P_tx
    sigma2_LU
    sigma2_UU
    sigma2_jam
    sigma2_com
    P_e

    H_jam_UU
    H_jam_LU
    H_jam
    H_com_UU
    H_com_LU
    H_com

    HH_jam_UU
    HH_jam_UU_amplitude
    HH_jam_LU
    HH_jam_LU_amplitude
    HH_jam
    HH_com_UU
    HH_com_UU_amplitude
    HH_com_LU
    HH_com_LU_amplitude
    HH_com

    S_jam
    S_com
    F_jam
    F_com

%     Noise_UU
%     Noise_LU
    Noise_BS_jam
    Noise_BS_com
end

methods
%% 
    function obj = ParaClass(N_LU, N_UU, N_tx, N_rx, N_pilot,...
                    Thre_SINR_UU, Thre_Rate_LU, ...
                    AoD, Distance, Scheme)
        obj.Scheme              = Scheme;
        obj.alpha               = 1e5;
        obj.B                   = 1e6;
        obj.f_jam_c             = 5.8e9;
        obj.f_com_c             = 6.8e9;
        obj.lambda_jam_c        = 3e8/obj.f_jam_c;
        obj.lambda_com_c        = 3e8/obj.f_com_c;
        obj.d                   = obj.lambda_com_c/2;
        obj.N_tx                = N_tx;
        obj.N_rx                = N_rx;
        obj.G_tx                = 10^(10/10);
        obj.G_rx                = 10^(10/10);
        obj.R_th                = Thre_Rate_LU;%bit/(s*Hz)
        obj.SINR_th             = Thre_SINR_UU;%13.19;%dB, QPSK, BER=1e-5
        
        obj.N_LU                = N_LU;
        obj.N_UU                = N_UU; 
        obj.N_pilot             = N_pilot;
        
        obj.S_eff               = 0.01;
        obj.r_UU                = Distance(1:N_UU);
        obj.r_LU                = Distance(1+N_UU:N_UU+N_LU);
        obj.theta_UU            = AoD(1:N_UU);
        obj.theta_LU            = AoD(1+N_UU:N_UU+N_LU);
        
        % Convert dBm to watts before applying the numerical alpha scaling.
        obj.P_tx                = 10^((40-30)/10);
        obj.sigma2_LU           = obj.alpha^2*10^((-174+10*log10(obj.B)-30)/10);
        obj.sigma2_UU           = obj.sigma2_LU;
        obj.sigma2_jam          = obj.sigma2_LU;
        obj.sigma2_com          = obj.sigma2_UU;
        obj.P_e                 = 10*obj.sigma2_UU;
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        obj = obj.GenChannel();
    end
%% 
    function obj = GenChannel(obj)
    % Generate channel according to system parameters
%         obj.H_jam_UU = zeros(obj.N_UU, obj.N_tx);
%         obj.H_jam_LU = zeros(obj.N_LU, obj.N_tx);
%         obj.H_jam = [obj.H_jam_UU; obj.H_jam_LU];
% 
%         obj.H_com_UU = zeros(obj.N_UU, obj.N_tx);
%         obj.H_com_LU = zeros(obj.N_LU, obj.N_tx);
%         obj.H_com = [obj.H_com_UU; obj.H_com_LU];
% 
%         obj.HH_jam_UU = zeros(obj.N_rx, obj.N_tx);
%         obj.HH_jam_LU = zeros(obj.N_rx, obj.N_tx);
%         obj.HH_jam = obj.HH_jam_UU + obj.HH_jam_LU;
% 
%         obj.HH_com_UU = zeros(obj.N_rx, obj.N_tx);
%         obj.HH_com_LU = zeros(obj.N_rx, obj.N_tx);
%         obj.HH_com = obj.HH_com_UU + obj.HH_com_LU;
        %%
        obj.H_jam_UU = obj.alpha*exp(1j*2*pi*rand)*sqrt(obj.G_tx)*...
                    obj.lambda_jam_c./...
                    (4*pi*(obj.r_UU).').*...
                    exp(1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_UU).'*(0:obj.N_tx-1));
        obj.H_jam_LU = obj.alpha*exp(1j*2*pi*rand)*sqrt(obj.G_tx)*...
                    obj.lambda_jam_c./...
                    (4*pi*(obj.r_LU).').*...
                    exp(1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_LU).'*(0:obj.N_tx-1));
        obj.H_jam = [obj.H_jam_UU; obj.H_jam_LU];
%%
        obj.H_com_UU = obj.alpha*exp(1j*2*pi*rand)*sqrt(obj.G_tx)*...
                    obj.lambda_com_c./...
                    (4*pi*(obj.r_UU).').*...
                    exp(1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_UU).'*(0:obj.N_tx-1));
        obj.H_com_LU = obj.alpha*exp(1j*2*pi*rand)*sqrt(obj.G_tx)*...
                    obj.lambda_com_c./...
                    (4*pi*(obj.r_LU).').*...
                    exp(1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_LU).'*(0:obj.N_tx-1));
        obj.H_com = [obj.H_com_UU; obj.H_com_LU];
%%
        obj.HH_jam_UU_amplitude =  ...
                        exp(1j*2*pi*rand(1,length(obj.r_UU)))*sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
                        obj.lambda_jam_c./...
                        sqrt((4*pi)^3*(obj.r_UU.^4))...
                        ;
%         obj.HH_jam_UU_amplitude =  ...
%                         sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
%                         obj.lambda_jam_c./...
%                         sqrt((4*pi)^3*(obj.r_UU.^4))...
%                         ;        
%         obj.HH_jam_LU_amplitude =  ...
%                         sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
%                         obj.lambda_jam_c./...
%                         sqrt((4*pi)^3*(obj.r_LU.^4))...
%                         ;
        obj.HH_jam_LU_amplitude =  ...
                        exp(1j*2*pi*rand(1,length(obj.r_LU)))*sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
                        obj.lambda_jam_c./...
                        sqrt((4*pi)^3*(obj.r_LU.^4))...
                        ;        
        obj.HH_jam_UU = obj.alpha*exp(-1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_UU).*(0:obj.N_rx-1).')*...
                        diag(obj.HH_jam_UU_amplitude)*...
                        exp(1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_UU).'*(0:obj.N_tx-1));
        obj.HH_jam_LU = obj.alpha*exp(-1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_LU).*(0:obj.N_rx-1).')*...
                        diag(obj.HH_jam_LU_amplitude)*...
                        exp(1j*2*pi*obj.d/obj.lambda_jam_c*sind(obj.theta_LU).'*(0:obj.N_tx-1));
        obj.HH_jam = obj.HH_jam_UU + obj.HH_jam_LU;
%%
        obj.HH_com_UU_amplitude =  ...
                        exp(1j*2*pi*rand(1,length(obj.r_UU)))*sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
                        obj.lambda_com_c./...
                        sqrt((4*pi)^3*(obj.r_UU.^4))...
                        ;
%         obj.HH_com_UU_amplitude =  ...
%                         sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
%                         obj.lambda_com_c./...
%                         sqrt((4*pi)^3*(obj.r_UU.^4))...
%                         ;        
        obj.HH_com_UU = obj.alpha*exp(-1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_UU).*(0:obj.N_rx-1).')*...
                        diag(obj.HH_com_UU_amplitude)*...
                        exp(1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_UU).'*(0:obj.N_tx-1));
        obj.HH_com_LU_amplitude = ...
                        exp(1j*2*pi*rand(1,length(obj.r_LU)))*sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
                        obj.lambda_com_c./...
                        sqrt((4*pi)^3*(obj.r_LU.^4));
%         obj.HH_com_LU_amplitude = ...
%                         sqrt(obj.G_tx*obj.G_rx*obj.S_eff)*...
%                         obj.lambda_com_c./...
%                         sqrt((4*pi)^3*(obj.r_LU.^4));        
        obj.HH_com_LU = obj.alpha*exp(-1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_LU).*(0:obj.N_rx-1).')*...
                        diag(obj.HH_com_LU_amplitude)*...
                        exp(1j*2*pi*obj.d/obj.lambda_com_c*sind(obj.theta_LU).'*(0:obj.N_tx-1));
        obj.HH_com = obj.HH_com_UU + obj.HH_com_LU; 
%%
        obj = ObtainBeamformer(obj);
    end
%%
    function obj = ObtainBeamformer(obj) 
        if obj.Scheme == 1
            obj.F_jam = pinv(obj.H_jam)*sqrt((10^(-obj.SINR_th/10)*obj.P_e-obj.sigma2_UU));
            obj.F_com = pinv(obj.H_com)*sqrt((2^obj.R_th-1) * obj.sigma2_LU);
        elseif obj.Scheme == 2
            obj.F_jam = pinv(obj.H_jam)*sqrt((10^(-obj.SINR_th/10)*obj.P_e-obj.sigma2_UU));
            obj.F_com = pinv(obj.H_com_LU)*sqrt((2^obj.R_th-1) * obj.sigma2_LU);
        elseif obj.Scheme == 3
            obj.F_jam = pinv(obj.H_jam_UU)*sqrt((10^(-obj.SINR_th/10)*obj.P_e-obj.sigma2_UU));
            obj.F_com = pinv(obj.H_com)*sqrt((2^obj.R_th-1) * obj.sigma2_LU);
        elseif obj.Scheme == 4
            obj.F_jam = pinv(obj.H_jam_UU)*sqrt((10^(-obj.SINR_th/10)*obj.P_e-obj.sigma2_UU));
            obj.F_com = pinv(obj.H_com_LU)*sqrt((2^obj.R_th-1) * obj.sigma2_LU);
        elseif obj.Scheme == 5
            obj.F_jam = pinv(obj.H_jam_UU)*sqrt((10^(-obj.SINR_th/10)*obj.P_e-obj.sigma2_UU))*sqrt(2);
            obj.F_com = pinv(obj.H_com_LU)*sqrt((2^obj.R_th-1) * obj.sigma2_LU)*sqrt(2);
        end
    end
%%  
    function obj = UpdatePilots(obj)
    % S = U/sqrt(N_pilot) normalizes the whole observation block.
    % Each column of U has unchanged power as N_pilot grows.
        if obj.Scheme == 1
            obj.S_jam = (1/sqrt(2)*randn(obj.N_LU+obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU+obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
            obj.S_com = (1/sqrt(2)*randn(obj.N_LU+obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU+obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
        elseif obj.Scheme == 2
            obj.S_jam = (1/sqrt(2)*randn(obj.N_LU+obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU+obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
            obj.S_com = (1/sqrt(2)*randn(obj.N_LU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU, obj.N_pilot))/sqrt(obj.N_pilot);
        elseif obj.Scheme == 3
            obj.S_jam = (1/sqrt(2)*randn(obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
            obj.S_com = (1/sqrt(2)*randn(obj.N_LU+obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU+obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
        elseif obj.Scheme == 4 || obj.Scheme == 5
            obj.S_jam = (1/sqrt(2)*randn(obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
            obj.S_com = (1/sqrt(2)*randn(obj.N_LU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU, obj.N_pilot))/sqrt(obj.N_pilot);
        end
    end
%%
    function obj = UpdateNoise(obj)
    % Keep the original pilot-and-noise update for existing callers.
        obj = obj.UpdatePilots();
        % update noise
%         obj.Noise_LU = (1/sqrt(2)*randn(obj.N_LU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_LU, obj.N_pilot))/sqrt(obj.N_pilot);
%         obj.Noise_UU = (1/sqrt(2)*randn(obj.N_UU, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_UU, obj.N_pilot))/sqrt(obj.N_pilot);
        % The channel and sigma2 already include alpha. Signal and noise
        % share the 1/sqrt(N_pilot) observation normalization.
        obj.Noise_BS_jam = (1/sqrt(2)*randn(obj.N_rx, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_rx, obj.N_pilot))/sqrt(obj.N_pilot)*sqrt(obj.sigma2_jam);
        obj.Noise_BS_com = (1/sqrt(2)*randn(obj.N_rx, obj.N_pilot)+1/sqrt(2)*1j*randn(obj.N_rx, obj.N_pilot))/sqrt(obj.N_pilot)*sqrt(obj.sigma2_com);
    end
%%
    function obj = UpdateDistance(obj, Distance_list)
    % update distance
        obj.r_UU = Distance_list(1:obj.N_UU);
        obj.r_LU = Distance_list(1+obj.N_UU:obj.N_UU+obj.N_LU);
        obj = obj.GenChannel();
    end
%%
    function obj = UpdateAoD(obj, AoD_list)
    % update AoD
        obj.theta_UU = AoD_list(1:obj.N_UU);
        obj.theta_LU = AoD_list(1+obj.N_UU:obj.N_UU+obj.N_LU);
        obj = obj.GenChannel();
    end
%%
    function obj = UpdateDistanceAoDNoise(obj, Distance_list, AoD_list)
    % add noise after update distance and AoD
    obj = obj.UpdateDistance(Distance_list);
    obj = obj.UpdateAoD(AoD_list);
    obj = obj.UpdateNoise();
    end
end
end
