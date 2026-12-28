function z = wo_normal(n,k,first)
% Table of normal random numbers: n rows, one column for each stream in k.
z = -sqrt(2)*erfcinv(2*wo_uniform(n,k,first));
end
