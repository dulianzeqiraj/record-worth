function u = wo_uniform(n,k,first)
% Table of uniform random numbers: n rows, one column for each stream in k.
s = wo_seed(k,first);
u = zeros(n,numel(k));
for i = 1:n
    [u(i,:),s] = wo_rand(s);
end
end
