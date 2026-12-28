function [record,left] = wo_exchange(C,m,d,weight,rule,start)
% Best plan found by exchange from the moments of all runs. One record after the
% other is replaced by the best candidate, given the rest of the plan, until no
% exchange helps. This is repeated from several plans.
%   C       covariances of the observed records;  m  moments of all runs (wo_facts)
%   d       values of one record;  weight, rule  as in wo_plan
%   start   plans to start from (one in each row)
% left holds the true errors of the goals with the best plan; every goal is a user.
best = Inf;
for i = 1:size(start,1)
    plan = start(i,:);  old = Inf;
    if numel(unique(plan)) < numel(plan), continue, end
    while true
        for h = 1:numel(plan)
            v = wo_next_errors(C,m,d,plan([1:h-1, h+1:end]));
            [t,plan(h)] = min(wo_total(v,weight,rule));
        end
        if t >= old - 1e-10, break, end
        old = t;
    end
    if t < best, best = t;  record = plan;  left = v(plan(end),:); end
end
end
