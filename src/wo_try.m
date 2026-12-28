function e = wo_try(o,Z,w,record,G,Y)
% Errors of the users for new cases, when the records of a plan are used.
%   o, Z, w   members, as in wo_plan;   record  numbers of the chosen records
%   G, Y      true records and goals of the new cases (cases by values, cases by goals)
% Result: cases by users. The mean effect of the instrument errors is added.
N = size(Z,1);
m = ismember(o.block,record);
A = (o.G(:,m) - mean(o.G(:,m),1))./sqrt(o.r(m));  [z,D] = wo_middle_of(Z);
R = chol(A'*A + (N - 1)*eye(sum(m)));
gain = R\(R'\(A'*D));
d = Y - z - ((G(:,m) - mean(o.G(:,m),1))./sqrt(o.r(m)))*gain;
e = wo_users(d.^2 + sum(gain.^2,1),w);
end
