function q = wo_law(C,c,s2,r,N)
% Mean apparent error (claimed) and mean real error (real) of the update with N
% members, from the exact covariances. claimed and real solve one equation for the
% number kappa, by which few members seem to raise the noise; first holds the terms
% of first order in 1/(N - 1), which are Eq. (7) of the article.
%   C  covariance of the record,  c  covariance of record and goal,
%   s2 variance of the goal,      r  noise variance of every value
n = N - 1;
w = 1./sqrt(r(:));
[V,D] = eig((C + C')/2.*(w*w'));
e = max(diag(D),0);  g = V'*(w.*c(:));             % independent parts of the record
b2 = zeros(size(e));  u = e > 1e-10*max(e);
b2(u) = (g(u)./e(u)).^2;                            % squared slopes
rest = s2 - sum(b2.*e);                             % variance that no record of this kind can explain
a = 1;  b = 2;                                      % kappa = 1 + kappa*d(kappa)/n by bisection
while b*(1 - sum(e./(e + b))/n) < 1, b = 2*b; end
for i = 1:80
    m = (a + b)/2;
    if m*(1 - sum(e./(e + m))/n) < 1, a = m; else, b = m; end
end
k = (a + b)/2;
q.kappa = k;
q.d = sum(e./(e + 1));                              % independent values in the record
q.exact = rest + sum(b2.*e./(e + 1));
q.claimed = (rest + k*sum(b2.*e./(e + k)))/k;
fit = (rest + k^2*sum(b2.*e./(e + k).^2))/(1 - sum((e./(e + k)).^2)/n);
q.noise = q.claimed - fit/k^2;
q.real = (1 + 1/N)*fit + q.noise;
% first order in 1/(N - 1)
t = q.d*rest + sum(b2.*e.*(q.d + e./(e + 1))./(e + 1).^2);
q.first = [q.exact - t/n, q.exact + t/n + (rest + sum(b2.*e./(e + 1).^2))/N];
q.t = t;
end
