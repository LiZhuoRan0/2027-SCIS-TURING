function result = JudgeBelongOneSubChannel(i_Para_class_a, i_Para_class_b, i_n_a, i_n_b)
%% judge whether (i_Para_class_a, i_n_a) and (i_Para_class_b, i_n_b) belong to one sub channel or not
% input 
%       i_Para_class_a              1st parameter class
%       i_Para_class_b              2nd parameter class
%       i_n_a                       index of UU or LU in the i_Para_class_a
%       i_n_b                       index of UU or LU in the i_Para_class_b
% output
%       result                      ture or false
%%
% i_Para_class_a: angle , i_Para_class_b: angle
if (i_Para_class_a == 1 && i_Para_class_b == 1)...
    || (i_Para_class_a == 2 && i_Para_class_b == 2)
    if i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_a: angle , i_Para_class_b: jamming amplitude
elseif (i_Para_class_a == 1 && (i_Para_class_b == 3 || i_Para_class_b == 4))...% UU
        || (i_Para_class_a == 2 && (i_Para_class_b == 5 || i_Para_class_b == 6))% LU
    if i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_a: angle , i_Para_class_b: comm amplitude 
elseif (i_Para_class_a == 1 && (i_Para_class_b == 7 || i_Para_class_b == 8))...% UU
        || (i_Para_class_a == 2 && (i_Para_class_b == 9 || i_Para_class_b == 10))% LU
    if i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_a: jamming amplitude , i_Para_class_b: jamming amplitude
elseif (i_Para_class_a >= 3 && i_Para_class_a <= 6) && ...
        (i_Para_class_b >= 3 && i_Para_class_b <= 6)
    if i_Para_class_a == i_Para_class_b && i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_a: jamming amplitude , i_Para_class_b: comm amplitude
elseif (i_Para_class_a >= 3 && i_Para_class_a <= 6) && ...
        (i_Para_class_b >= 7 && i_Para_class_b <= 10)
    result = false;
% i_Para_class_a: comm amplitude , i_Para_class_b: comm amplitude
elseif (i_Para_class_a >= 7 && i_Para_class_a <= 10) && ...
        (i_Para_class_b >= 7 && i_Para_class_b <= 10)
    if i_Para_class_a == i_Para_class_b && i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end    
%%
% i_Para_class_b: angle , i_Para_class_a: jamming amplitude
elseif (i_Para_class_b == 1 && (i_Para_class_a == 3 || i_Para_class_a == 4))...% UU
        || (i_Para_class_b == 2 && (i_Para_class_a == 5 || i_Para_class_a == 6))% LU
    if i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_b: angle , i_Para_class_a: comm amplitude 
elseif (i_Para_class_b == 1 && (i_Para_class_a == 7 || i_Para_class_a == 8))...% UU
        || (i_Para_class_b == 2 && (i_Para_class_a == 9 || i_Para_class_a == 10))% LU
    if i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_b: jamming amplitude , i_Para_class_a: jamming amplitude
elseif (i_Para_class_b >= 3 && i_Para_class_b <= 6) && ...
        (i_Para_class_a >= 3 && i_Para_class_a <= 6)
    if i_Para_class_a == i_Para_class_b && i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end
% i_Para_class_b: jamming amplitude , i_Para_class_a: comm amplitude
elseif (i_Para_class_b >= 3 && i_Para_class_b <= 6) && ...
        (i_Para_class_a >= 7 && i_Para_class_a <= 10)
    result = false;
% i_Para_class_b: comm amplitude , i_Para_class_a: comm amplitude
elseif (i_Para_class_b >= 7 && i_Para_class_b <= 10) && ...
        (i_Para_class_a >= 7 && i_Para_class_a <= 10)
    if i_Para_class_a == i_Para_class_b && i_n_a == i_n_b
        result =  true;
    else
        result = false;
    end        
else
    result = false;
end
end