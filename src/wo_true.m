function v = wo_true(m,item,noise)
% True error of every goal, as a share of its variance, when the values item are
% observed with errors of the variances noise. m holds the moments of all runs.
R = chol(m.C(item,item) + diag(noise));
v = 1 - sum((R'\m.c(item,:)).^2,1)./m.s2;
end
