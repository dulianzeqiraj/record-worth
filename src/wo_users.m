function s = wo_users(e,w)
% Error of every user (cases by users) from the square errors of the goals (cases by
% goals). A goal without a value (NaN) is left out of the mean over the goals.
s = zeros(size(e,1),numel(w.name));
for u = 1:numel(w.name)
    k = w.user == u;
    x = e(:,k).*w.scale(k);  gap = isnan(x);  x(gap) = 0;
    s(:,u) = sum(x,2)*sum(k)./sum(~gap,2);
end
end
