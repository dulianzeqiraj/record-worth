function m = wo_middle(x,u)
% Mean, its standard error, median and the 95% interval of the median, found by
% drawing the districts at random with replacement.
%   x  one number for each district (NaN: none)
%   u  uniform random numbers, one row for each district, 2000 columns
x = x(~isnan(x));  x = x(:);  n = numel(x);
b = sort(median(x(min(n,floor(u(1:n,:)*n) + 1)),1));
m = [mean(x), std(x)/sqrt(n), median(x), b(50), b(1951)];
end
