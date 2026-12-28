function s = wo_weights(o,w,most)
% How the shared plan with the smallest sum depends on the weights of the users.
% In row 1 all users count the same. In row 1 + u user u counts as much as all
% others together.
%   record   records of the plan (rows by most);  common  how many are also in row 1
%   checked  leave-one-out error of every user (rows by users), share of the variance
%   price    cross-validated price with the weights of the row, and its standard error
U = numel(w.name);
s.weight = [ones(1,U)/U; ones(U)/(2*(U - 1)) + eye(U)*(0.5 - 0.5/(U - 1))];
for i = 1:U+1
    v = w;  v.weight = s.weight(i,:);
    t = wo_share(o,v,most);
    s.record(i,:) = t.record(U+1,:);
    s.common(i) = numel(intersect(s.record(i,:),s.record(1,:)));
    s.checked(i,:) = t.checked(end,:,U+1);
    [a,b] = wo_price(t.member,v.weight);
    s.price(i,:) = [a(end,1) b(end,1)];
end
end
