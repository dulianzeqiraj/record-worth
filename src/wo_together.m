function p = wo_together(o,Z,w,most)
% Combined plan: records that the users would choose alone, put into one network.
%   o, Z, w, most   as in wo_plan
% Every step takes the next record from the list of one user, the one that lowers
% the weighted sum of the errors most for its cost. If the next record of another
% user is already in the network, this user gets it without cost. Every user makes
% the forecast with the records of the own list only.
%   record, cost   records of the network and total cost after every step
%   use            records for the forecast of every user (steps by users, cell array)
%   left           apparent error of every user after every step (steps by users)
U = numel(w.name);  N = size(Z,1);
[~,D] = wo_middle_of(Z);
list = cell(1,U);  left = cell(1,U);
for u = 1:U
    a = wo_plan(o,Z,w,double(1:U == u),'sum',most);
    list{u} = a.record;
    left{u} = [sum(sum(D(:,w.user == u).^2,1).*w.scale(w.user == u))/(N - 1); a.left(:,u)];
end
n = zeros(1,U);  p.record = zeros(1,0);  p.cost = zeros(1,0);  p.use = cell(0,U);  p.left = zeros(0,U);  spent = 0;
while true
    best = -Inf;  take = 0;
    for u = 1:U
        if n(u) == numel(list{u}), continue, end
        c = o.cost(list{u}(n(u) + 1));
        if spent + c > most*(1 + 1e-12), continue, end
        gain = w.weight(u)*(left{u}(n(u) + 1) - left{u}(n(u) + 2))/c;
        if gain > best, best = gain;  take = list{u}(n(u) + 1); end
    end
    if take == 0, break, end
    p.record(end+1) = take;  spent = spent + o.cost(take);  p.cost(end+1) = spent;
    k = numel(p.record);
    for u = 1:U
        while n(u) < numel(list{u}) && any(p.record == list{u}(n(u) + 1)), n(u) = n(u) + 1; end
        p.use{k,u} = list{u}(1:n(u));  p.left(k,u) = left{u}(n(u) + 1);
    end
end
end
