function s = wo_all_plans(o,w,most,groups,money)
% All plans that are compared, for every amount of money, and their errors.
%   o, w     records and goals;   most   largest total cost
%   groups   the members are left out in so many groups (standard: one by one)
%   money    amounts of money (standard: see below)
% Plans 1 to U: every user alone. Three shared plans follow: smallest sum of the
% errors, smallest error of the user served worst (both chosen by wo_share for all
% users together), and the combined plan of wo_together.
% If all records cost the same, the amounts pay for 1, 2, 3, ... records. Otherwise
% they are the costs of the first, second, ... step of the plan with the smallest sum.
% Results (amounts by users by plans), as shares of the variance of the goals:
%   apparent, checked    error with the members that gave the plan; leave-one-out error
%   member               leave-one-out errors of every member (members by ...)
%   alone                the same without any record (members by users)
%   list                 records of every plan (plans by amounts, cell array)
%   use                  combined plan: records that every user reads (amounts by users)
[N,~] = size(w.Z);  U = numel(w.name);  P = U + 3;
if nargin < 4 || isempty(groups), groups = N; end
same = max(o.cost) - min(o.cost) < 1e-9*max(o.cost);
if nargin < 5
    if same
        money = o.cost(1)*(1:min(numel(o.cost),floor(most/o.cost(1) + 1e-9)));
    else
        a = wo_plan(o,w.Z,w,w.weight,'sum',most);  money = a.cost;
    end
end
K = numel(money);
s.money = money;  s.members = N;  s.user = w.name;  s.list = cell(P,K);  s.use = cell(K,U);
s.apparent = nan(K,U,P);  s.member = nan(N,K,U,P);
calls = 1:K;  if same, calls = K; end                      % one call gives all steps
for b = calls
    t = wo_share(o,w,money(b),groups);
    p = wo_together(o,w.Z,w,money(b));
    s.alone = t.alone;
    take = b;  if same, take = 1:K; end
    for k = take
        for i = 1:U+2
            r = t.record(i,~isnan(t.record(i,:)));  n = numel(r);  if same, n = k; end
            s.list{i,k} = r(1:n);
            s.apparent(k,:,i) = t.apparent(n,:,i);
            for u = 1:U, s.member(:,k,u,i) = last(t.member(:,:,u,i),same,k); end
        end
        n = numel(p.record);  if same, n = k; end
        s.list{P,k} = p.record(1:n);  s.use(k,:) = p.use(n,:);  s.apparent(k,:,P) = p.left(n,:);
    end
end
group = ceil((1:N)'*groups/N);  q = o;                      % the combined plan without each group
for g = 1:groups
    out = group == g;  q.G = o.G(~out,:);  Z = w.Z(~out,:);
    for b = calls
        p = wo_together(q,Z,w,money(b));
        take = b;  if same, take = 1:K; end
        for k = take
            n = numel(p.record);  if same, n = k; end
            s.member(out,k,:,P) = wo_own_error(q,Z,w,p.use(n,:),o.G(out,:),w.Z(out,:));
        end
    end
end
s.checked = reshape(wo_mean(reshape(s.member,N,[])),K,U,P);
end

function e = last(x,same,k)
% Errors after step k or, if the costs differ, after the last step of every member.
if same, e = x(:,k);  return, end
e = nan(size(x,1),1);
for i = 1:size(x,1)
    j = find(~isnan(x(i,:)),1,'last');
    if ~isempty(j), e(i) = x(i,j); end
end
end
