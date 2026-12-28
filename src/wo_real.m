function e = wo_real(m,item,noise,G,Z)
% Real error of every goal, as a share of its variance, when the members (records
% G at the values item, goals Z) give the forecast. The mean over all new cases and
% all errors of the instruments follows from the moments m of all runs.
N = size(G,1);
g = mean(G,1);  z = mean(Z,1);  A = G - g;
K = (A'*A + (N - 1)*diag(noise))\(A'*(Z - z));
bias = m.zm - z - (m.gm(item) - g)*K;
e = (m.s2 - 2*sum(K.*m.c(item,:),1) + sum(K.*((m.C(item,item) + diag(noise))*K),1) + bias.^2)./m.s2;
end
