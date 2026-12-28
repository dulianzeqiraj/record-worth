function s = wo_scale(Z,user)
% Weight of the square error of every goal: the error of a user is the mean over the
% goals of this user, each as a share of its variance. Z may have gaps (NaN).
s = zeros(1,numel(user));
[~,Y] = wo_middle_of(Z);
v = sum(Y.^2,1)./(sum(~isnan(Z),1) - 1);
for u = 1:max(user)
    k = user == u;  s(k) = 1./(sum(k)*v(k));
end
end
