function FIMindex = ObtainFIMindex(ParaClass, index_UU_LU, N_UU, N_LU)
%% obtain FIM row or column index
% input
%       ParaClass           there are 6 classes of parameters
%       index_UU_LU         the index of UU or LU in the ParaClass
%       N_UU                # UU
%       N_LU                # LU
% output
%       FIMindex            row or column index
%%
if ParaClass == 1
    FIMindex = index_UU_LU;
elseif ParaClass == 2
    FIMindex = N_UU + index_UU_LU;
elseif ParaClass == 3
    FIMindex = N_UU + N_LU + index_UU_LU;
elseif ParaClass == 4
    FIMindex = 2*N_UU + N_LU + index_UU_LU;
elseif ParaClass == 5
    FIMindex = 3*N_UU + N_LU + index_UU_LU;
elseif ParaClass == 6
    FIMindex = 3*N_UU + 2*N_LU + index_UU_LU;
elseif ParaClass == 7
    FIMindex = 3*N_UU + 3*N_LU + index_UU_LU;
elseif ParaClass == 8
    FIMindex = 4*N_UU + 3*N_LU + index_UU_LU;
elseif ParaClass == 9
    FIMindex = 5*N_UU + 3*N_LU + index_UU_LU;   
elseif ParaClass == 10
    FIMindex = 5*N_UU + 4*N_LU + index_UU_LU; 
end
end