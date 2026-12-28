function [seen,price,met] = wo_two_plans(d,C,w,e)
% Price of sharing for two plans. d: difference of the errors of the two plans for
% every user; C: covariance of its error, normally distributed; w: weights.
% e: difference of the real errors (standard: d).
%   seen   expected apparent price;   price   true price;   met   expected price when
%   every plan is chosen with the errors
if nargin < 4, e = d; end
seen = 0;  U = numel(d);
for u = 1:U, seen = seen + w(u)*size_of(d(u),sqrt(C(u,u)))/2; end
seen = seen - size_of(d*w(:),sqrt(w(:)'*C*w(:)))/2;
price = (abs(d)*w(:) - abs(d*w(:)))/2;
met = 0;
for u = 1:U, met = met + w(u)*e(u)*(chance(-d*w(:)/sqrt(w(:)'*C*w(:))) - chance(-d(u)/sqrt(C(u,u)))); end
end

function m = size_of(d,s)
% Mean of the absolute value of a normal number with mean d and deviation s.
m = s*sqrt(2/pi)*exp(-d^2/(2*s^2)) + d*erf(d/(s*sqrt(2)));
end

function p = chance(x)
% Normal distribution function.
p = 0.5*erfc(-x/sqrt(2));
end
