function s = wo_check_update()
% Tests of the update and of the leave-one-out errors against plain formulas, and
% of Theorem 1 with strongly skewed members.
%   plain    largest relative difference of gain, apparent error and number d
%   leftout  largest relative difference between the errors from one factorization
%            and the errors of N separate updates
%   choice   the same for the choice of loggers against separate updates
%   claimed, real   mean change of the apparent and of the real error for members
%            with a skewed distribution, times (N - 1)/t: Theorem 1 gives -1 and 1
%            (claimed_sd and real_sd are the uncertainties of these two means)
%   t_ratio  t of this distribution over t of a normal one
s.plain = 0;  s.leftout = 0;
size2 = [40 6; 30 52; 25 25; 60 12];
for i = 1:4
    N = size2(i,1);  q = size2(i,2);
    u = wo_normal(q + 1,1:N,600 + i)';
    G = cumsum(u(:,1:q),2);  z = 0.3*G(:,end) + u(:,end);
    r = 0.2 + 0.1*mod(1:q,4);  a = 1 + 2*(i > 2);
    f = wo_fit(G,z,r,a);
    [k,claimed,d] = plain(G,z,a*r);
    s.plain = max([s.plain, abs(f.claimed/claimed - 1), abs(f.d/d - 1), norm(f.gain./f.scale' - k)/norm(k)]);
    e = wo_leftout(G,z,r,a);  o = zeros(N,1);
    for j = 1:N
        in = [1:j-1, j+1:N];
        k = plain(G(in,:),z(in),a*r);
        o(j) = (z(j) - mean(z(in)) - (G(j,:) - mean(G(in,:),1))*k)^2 + r*k.^2;
    end
    s.leftout = max(s.leftout,max(abs(e./o - 1)));
end
N = 30;  u = wo_normal(4*7 + 1,1:N,700)';
G = cumsum(reshape(u(:,1:28),N,4,7),2);  z = G(:,2,3) + 0.5*G(:,4,6) + u(:,29);
[t,claimed] = wo_choose(G,z,0.3,3);  s.choice = 0;
for k = 1:3
    best = Inf;
    for j = setdiff(1:7,t(1:k-1))
        [~,c] = plain(reshape(G(:,:,[t(1:k-1) j]),N,[]),z,0.3*ones(1,4*k));
        if c < best, best = c;  m = j; end
    end
    s.choice = max([s.choice, abs(claimed(k)*var(z)/best - 1), m ~= t(k)]);
end

% Theorem 1: three values that share skewed parts, N = 200, 20,000 ensembles
N = 200;  draws = 20000;  q = 3;  r = [0.5 0.3 0.4];
B = [1 0.6 0.3; 0 0.8 0.5; 0 0 0.7];  b = [0.8; -0.4; 0.5];
C = B'*B;  c = C*b;  s2 = b'*c + 0.6;                 % the rest of the goal has the variance 0.6
S = C + diag(r);  k = S\c;  v = s2 - c'*k;
x = skewed(400000,4,800);
g = x(:,1:3)*B;  e = g*b + sqrt(0.6)*x(:,4) - g*k;
h = g.*(e*ones(1,3));  h = h - mean(h,1);
t = trace(S\(h'*h/size(h,1)));
m = v - r*k.^2;  d = trace(S\C);
s.t = t;  s.t_ratio = t/(d*m + (r'.*k)'*(S\(r'.*k)));
claimed = zeros(draws,1);  tried = zeros(draws,1);
x = reshape(skewed(N*draws,4,900),N,draws,4);
for i = 1:draws
    y = reshape(x(:,i,:),N,4);  G = y(:,1:3)*B;  z = G*b + sqrt(0.6)*y(:,4);
    f = wo_fit(G,z,r);
    claimed(i) = f.claimed - var(z - G*k) - r*k.^2;     % the last two have the mean v
    tried(i) = wo_truth(f,C,c,s2,zeros(1,3),0) - v;
end
s.claimed = mean(claimed)*(N - 1)/t;
s.real = (mean(tried) - m/N)*(N - 1)/t;
s.claimed_sd = std(claimed)/sqrt(draws)*(N - 1)/t;
s.real_sd = std(tried)/sqrt(draws)*(N - 1)/t;
end
function [k,claimed,d] = plain(G,z,r)
A = G - mean(G,1);  y = z - mean(z);  n = numel(z) - 1;
C = A'*A/n;  c = A'*y/n;
k = (C + diag(r))\c;
claimed = y'*y/n - c'*k;  d = trace((C + diag(r))\C);
end
function x = skewed(n,m,first)
% Numbers with an exponential distribution, mean 0 and variance 1.
k = 2000;
u = wo_uniform(ceil(n*m/k),1:k,first);
x = reshape(-log(u(1:n*m)) - 1,n,m);
end
