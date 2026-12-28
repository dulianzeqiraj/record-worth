function m = wo_sample(n,N,k,first)
% N different numbers out of 1 to n, one column for each stream in k.
[~,m] = sort(wo_uniform(n,k,first));
m = m(1:N,:);
end
