function v = wo_next_errors(C,m,d,plan)
% True errors of all goals when every candidate in turn is added to the plan
% (candidates by goals). C: covariances of the observed records of all candidates,
% d values each;  m: moments of all runs (wo_facts).
M = size(C,1)/d;  c = m.c;  left = m.s2;  G = zeros(0,size(C,1));
if ~isempty(plan)
    k = reshape((1:d)' + d*(plan - 1),1,[]);
    R = chol(C(k,k));  G = R'\C(k,:);  g = R'\c(k,:);
    left = left - sum(g.^2,1);  c = c - G'*g;
end
v = repmat(left,M,1);
for j = setdiff(1:M,plan)
    k = d*(j - 1) + (1:d);
    v(j,:) = left - sum((chol(C(k,k) - G(:,k)'*G(:,k))'\c(k,:)).^2,1);
end
v = v./m.s2;
end
