function [s,claimed] = wo_choose(G,z,r,k)
% Chooses k sites one after the other; every new site is the one that gives the
% smallest apparent error. claimed is this error after every choice, as a share
% of the variance of the goal.
%   G  members by values by sites,  z  goal of every member,  r  noise variance of one value
[N,q,M] = size(G);
A = reshape(G,N,q*M);  A = (A - mean(A,1))/sqrt(r);
y = z - mean(z);  prior = sum(y.^2);
P = eye(N);                                 % what the chosen sites leave
s = zeros(1,k);  claimed = zeros(1,k);
for i = 1:k
    U = P*A;  c = reshape(U'*y,q,M);        % products with the goal
    gain = zeros(1,M);
    for j = 1:M
        m = (j - 1)*q + (1:q);
        R = chol(A(:,m)'*U(:,m) + (N - 1)*eye(q));
        gain(j) = sum((R'\c(:,j)).^2);
    end
    gain(s(1:i-1)) = -1;
    [~,s(i)] = max(gain);
    m = (s(i) - 1)*q + (1:q);
    W = U(:,m)/chol(A(:,m)'*U(:,m) + (N - 1)*eye(q));
    P = P - W*W';
    claimed(i) = (y'*P*y)/prior;
end
end
