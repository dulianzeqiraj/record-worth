function [s,left] = wo_best_sites(C,c,s2,r,q,k)
% The k best sites with an infinite ensemble, chosen one after the other.
%   C, c, s2  covariances of the records of all sites and the goal (q values in each site)
%   r         noise variance of one value
% left is the variance that remains after every choice.
M = size(C,1)/q;
C = C + r*eye(q*M);
s = zeros(1,k);  left = s;
for i = 1:k
    gain = zeros(1,M);
    for j = 1:M
        m = (j - 1)*q + (1:q);
        gain(j) = c(m)'*(C(m,m)\c(m));
    end
    gain(s(1:i-1)) = -1;
    [g,s(i)] = max(gain);
    m = (s(i) - 1)*q + (1:q);
    B = C(:,m)/C(m,m);
    s2 = s2 - g;  left(i) = s2;
    c = c - B*c(m);  C = C - B*C(m,:);
end
end
