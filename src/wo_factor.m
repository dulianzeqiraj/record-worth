function [a,e] = wo_factor(G,z,r,list)
% The factor on the noise with the smallest left-out error e among those in list.
e = zeros(size(list));
for i = 1:numel(list)
    e(i) = mean(wo_leftout(G,z,r,list(i)));
end
[e,i] = min(e);
a = list(i);
end
