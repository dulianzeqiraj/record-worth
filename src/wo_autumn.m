function [a,ok] = wo_autumn(w,wells,year)
% Mean level of September, October and November of one year from the observed
% weeks. ok is true for wells with at least 10 observed weeks out of 13.
j = w.year == year & w.month >= 9 & w.month <= 11;
s = w.seen(j,wells);
v = w.level(j,wells);  v(~s) = 0;
n = sum(s,1);
a = sum(v,1)./max(n,1);
ok = n >= 10;
end
