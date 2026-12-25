function derivative = ObtainDerivativeSteeringvector(order, N_tx, theta, d_lambda)
%% obtain derivatives of steeringvector
% input
%       order           0 or 1 or 2
%       N_tx            # tx antennas
%       theta           AoD
%       d_lambda        d/lambda
% output
%       derivative      derivative of steeringvector
%%
n_tx = (0:N_tx-1).';
if order == 0
    derivative = exp(-1j*2*pi*n_tx*d_lambda*sind(theta));
elseif order == 1
    derivative = -1j*2*pi*n_tx*d_lambda*cosd(theta).*exp(-1j*2*pi*n_tx*d_lambda*sind(theta));
elseif order == 2
    derivative = 1j*2*pi*n_tx*d_lambda*sind(theta).*exp(-1j*2*pi*n_tx*d_lambda*sind(theta)) ...
        -(2*pi*n_tx*d_lambda*cosd(theta)).^2.*exp(-1j*2*pi*n_tx*d_lambda*sind(theta));
else
    error('order is neither 0, 1, nor 2!')
end
end