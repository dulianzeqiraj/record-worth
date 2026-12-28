function f = wo_fit(G,z,r,a)
% Linear update of the goal z with the record G, learned from N members.
%   G  members by values of the record,  z  goal of every member
%   r  noise variance of every value,    a  factor on the noise (1 when it is left out)
% Results: the gain, the variance that the members claim to be left, the part of
% the real error that comes from the noise, and the count d of independent values.
if nargin < 4, a = 1; end
[N,p] = size(G);
f.N = N;  f.a = a;  f.scale = sqrt(a*r(:)');
f.gm = mean(G,1);  f.zm = mean(z);
A = (G - f.gm)./f.scale;  y = z - f.zm;
f.prior = sum(y.^2)/(N - 1);
if p <= N
    R = chol(A'*A + (N - 1)*eye(p));
    f.gain = R\(R'\(A'*y));
    f.d = p - (N - 1)*sum(sum((R'\eye(p)).^2));
else
    R = chol(A*A' + (N - 1)*eye(N));
    f.gain = A'*(R\(R'\y));
    f.d = N - (N - 1)*sum(sum((R'\eye(N)).^2));
end
f.claimed = f.prior - sum((A'*y).*f.gain)/(N - 1);
f.noise = sum(f.gain.^2)/a;
end
