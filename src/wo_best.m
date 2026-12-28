function [j,r] = wo_best(A,near,M)
% For every well the well with the highest correlation among its M(k) nearest
% neighbours (one row for every k). A holds years by wells.
[~,n] = size(A);
Z = A - mean(A,1);
Z = Z./sqrt(sum(Z.^2,1));
Q = Z'*Z;
j = zeros(numel(M),n);  r = j;
for k = 1:numel(M)
    m = near(1:M(k),:);
    q = Q(m + (0:n-1)*n);                    % Q is symmetric: rows are candidates
    q = reshape(q,M(k),n);
    [r(k,:),a] = max(q,[],1);
    j(k,:) = m(a + (0:n-1)*M(k));
end
end
