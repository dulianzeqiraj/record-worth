function h = wo_repeat(o,w,money,near)
% Test of the whole advice. The number of records and the kind of the shared plan are
% themselves chosen with the members, so this choice is repeated as well: groups of
% members are left out, everything is chosen again with the others, and the result is
% tested on the group. Up to 40 members are left out one by one, more in ten groups.
%   o, w, money   records, goals and amounts of money, as in wo_all_plans
%   near          number of standard errors for the choice, see wo_best_step (standard 1)
% Results: errors of every member (members by users)
%   shared   with the shared plan that would have been advised
%   own      with the own plan of every user, each with the best number of records
%   alone    without any record
%   step, rule, size   what was chosen in every group: amount of money and kind of the
%            shared plan (0: no record), and amount for every user alone
if nargin < 4, near = 1; end
[N,~] = size(w.Z);  U = numel(w.name);
groups = 10;  inner = 10;
if N <= 40, groups = N;  inner = N - 1; end
group = ceil((1:N)'*groups/N);  q = o;  v = w;
h.shared = zeros(N,U);  h.own = h.shared;  h.alone = h.shared;
h.step = zeros(1,groups);  h.rule = h.step;  h.size = zeros(groups,U);
for g = 1:groups
    out = group == g;  q.G = o.G(~out,:);  v.Z = w.Z(~out,:);  G = o.G(out,:);  Y = w.Z(out,:);
    t = wo_all_plans(q,v,money(end),inner,money);
    none = wo_users((Y - wo_middle_of(v.Z)).^2,w);  h.alone(out,:) = none;
    [k,j] = wo_best_step(wo_total_error(t.member(:,:,:,U+1:U+3),w.weight),t.alone*w.weight',near);  h.step(g) = k;  h.rule(g) = j;
    if k == 0
        h.shared(out,:) = none;
    elseif j == 3
        h.shared(out,:) = wo_own_error(q,v.Z,w,t.use(k,:),G,Y);
    else
        h.shared(out,:) = wo_try(q,v.Z,w,t.list{U+j,k},G,Y);
    end
    for u = 1:U
        k = wo_best_step(t.member(:,:,u,u),t.alone(:,u),near);  h.size(g,u) = k;
        if k == 0, h.own(out,u) = none(:,u);  continue, end
        a = wo_try(q,v.Z,w,t.list{u,k},G,Y);  h.own(out,u) = a(:,u);
    end
end
end
