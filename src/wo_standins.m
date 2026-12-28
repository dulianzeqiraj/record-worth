function o = wo_standins(A,near,M,N,draws,first)
% Second field test for N years drawn at random (draws times) and for the first
% N years: mean of the rows of wo_standin (see there), one page for each case.
u = wo_uniform(size(A,1),first + (1:draws),20261226);
o.random = zeros(numel(M),7,draws);
for i = 1:draws
    [~,k] = sort(u(:,i));
    o.random(:,:,i) = wo_standin(A,near,M,sort(k(1:N))');
end
o.first = wo_standin(A,near,M,1:N);
end
