function [m,s] = wo_mean(x)
% Mean of every column and its standard error. Gaps (NaN) are left out.
n = sum(~isnan(x),1);
[m,d] = wo_middle_of(x);
s = sqrt(sum(d.^2,1)./(n - 1)./n);
end
