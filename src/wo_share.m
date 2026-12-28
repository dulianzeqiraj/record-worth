function s = wo_share(o,w,most,groups)
% Plans for several users, and what they are worth.
%   o  records (wo_offers),  w  goals (wo_wishes),  most  largest total cost
%   groups  the members are left out in so many groups (standard: one by one)
% Plans 1 to U: the plan that each user would make alone. Plan U + 1: smallest
% weighted sum of the errors. Plan U + 2: smallest error of the user served worst.
% Results (steps by users by plans), all as shares of the variance of the goals:
%   apparent   error with the members that gave the plan and the weights
%   checked    leave-one-out error, with the whole plan repeated every time
%   member     the same for every member (members by steps by users by plans)
%   alone      leave-one-out error without any record
N = size(w.Z,1);  U = numel(w.name);
if nargin < 4, groups = N; end
group = ceil((1:N)'*groups/N);
[weight,rule] = wo_rules(w.weight);
P = numel(rule);  plan = cell(1,P);
K = 0;
for i = 1:P
    plan{i} = wo_plan(o,w.Z,w,weight(i,:),rule{i},most);
    K = max(K,numel(plan{i}.record));
end
s.apparent = nan(K,U,P);  s.record = nan(P,K);  s.cost = nan(P,K);
s.member = nan(N,K,U,P);  s.alone = zeros(N,U);
for i = 1:P
    k = numel(plan{i}.record);
    s.apparent(1:k,:,i) = plan{i}.left;  s.record(i,1:k) = plan{i}.record;  s.cost(i,1:k) = plan{i}.cost;
end
q = o;
for g = 1:groups
    out = group == g;  in = ~out;
    q.G = o.G(in,:);  Z = w.Z(in,:);
    s.alone(out,:) = wo_users((w.Z(out,:) - wo_middle_of(Z)).^2,w);
    for i = 1:P
        p = wo_plan(q,Z,w,weight(i,:),rule{i},most);
        for k = 1:min(K,numel(p.record))
            s.member(out,k,:,i) = wo_try(q,Z,w,p.record(1:k),o.G(out,:),w.Z(out,:));
        end
    end
end
s.checked = reshape(wo_mean(reshape(s.member,N,[])),K,U,P);
s.members = N;  s.user = w.name;
end
