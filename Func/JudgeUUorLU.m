function UU_LU = JudgeUUorLU(i_Para_class)
%%
% input
%       i_Para_class    class of parameter
% output        
%       UU_LU           1: UU, 0:LU
%%
if i_Para_class == 1 || ...
   i_Para_class == 3 || ...
   i_Para_class == 4 || ...
   i_Para_class == 7 || ...
   i_Para_class == 8
    
    UU_LU = 1;
else
    UU_LU = 0;
end
end