function e = wo_leftout(G,z,r,a)
% Square errors of N updates, each learned from N - 1 members and tried on the
% member left out. One factorization is enough for all of them. The mean of the
% noise of the instrument (variance r) is included; a is the factor of wo_fit.
if nargin < 4, a = 1; end
[N,p] = size(G);
A = (G - mean(G,1))./sqrt(a*r(:)');  y = z - mean(z);
if p <= N
    R = chol(A'*A + (N - 2)*eye(p));
    U = R\(R'\A');                         % one column for each member
else
    R = chol(A*A' + (N - 2)*eye(N));
    U = A'*(R\(R'\eye(N)));
end
b = U*y;
h = 1/N + sum(A'.*U,1)';
s = (y - A*b)./(1 - h);                    % error for the member left out
e = s.^2 + (sum(b.^2) - 2*s.*(U'*b) + s.^2.*sum(U.^2,1)')/a;
end
