function angles = GenerateSeparatedAngles(angleMin, angleMax, minimumGap, count)
% Reproduce the angle sampler in the legacy Paper_AntUAV_ZF project.
% Randomly allocate the remaining span to the two edges and internal gaps.
assert(angleMax - angleMin > (count - 1) * minimumGap, ...
    'The requested angular separation is infeasible.');
extra = angleMax - angleMin - (count - 1) * minimumGap;
weights = rand(1, count + 1);
weights = weights / sum(weights);
margins = extra * weights;
angles = zeros(1, count);
angles(1) = angleMin + margins(1);
for k = 2:count
    angles(k) = angles(k - 1) + minimumGap + margins(k);
end
angles = angles(randperm(count));
end
