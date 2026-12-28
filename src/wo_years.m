function s = wo_years(o,w,first,most)
% Networks for every year, made with the years before it, and the errors of their
% forecasts for this year. Nothing of the year itself or of later years is used.
%   first  number of the first member that is forecast;   most  largest total cost
% Plans and amounts of money as in wo_all_plans. Results (years by ...):
%   error     error of every user (by amounts by users by plans);  alone  without record
%   seen, price, doubt   apparent and cross-validated price of sharing and standard
%             error (by amounts by shared plans)
%   advised, own   error of every user with the network that wo_plan_case would have
%             advised in this year, and with the own plan of the best size
%   step, rule, size     amount of money and kind of this network, sizes of the own plans
%   smallest  as advised, but with the network that has the smallest cross-validated error
%   mid, spread   forecast of every goal with this network and its standard deviation
%             (by goals);  real  what happened
Y = size(w.Z,1);  U = numel(w.name);  T = Y - first + 1;  M = numel(w.user);
s.year = first:Y;
s.alone = zeros(T,U);  s.advised = s.alone;  s.smallest = s.alone;  s.own = s.alone;  s.size = s.alone;
s.step = zeros(T,1);  s.rule = s.step;
s.mid = nan(T,M);  s.spread = s.mid;  s.real = w.Z(first:Y,:);
q = o;  v = w;
for i = 1:T
    in = 1:first+i-2;  new = first + i - 1;  G = o.G(new,:);  y = w.Z(new,:);
    q.G = o.G(in,:);  v.Z = w.Z(in,:);
    v.scale = wo_scale(v.Z,w.user);
    a = wo_all_plans(q,v,most);  K = numel(a.money);
    if i == 1, s.error = zeros(T,K,U,U+3);  s.seen = zeros(T,K,3);  s.price = s.seen;  s.doubt = s.seen; end
    s.alone(i,:) = wo_users((y - wo_middle_of(v.Z)).^2,v);
    for k = 1:K
        for j = 1:U+2, s.error(i,k,:,j) = wo_try(q,v.Z,v,a.list{j,k},G,y); end
        s.error(i,k,:,U+3) = wo_own_error(q,v.Z,v,a.use(k,:),G,y);
    end
    [s.price(i,:,:),s.doubt(i,:,:)] = wo_price(a.member,w.weight);
    s.seen(i,:,:) = wo_price(reshape(a.apparent,[1 size(a.apparent)]),w.weight);
    e = wo_total_error(a.member(:,:,:,U+1:U+3),w.weight);  s.advised(i,:) = s.alone(i,:);  s.smallest(i,:) = s.alone(i,:);
    [k,j] = wo_best_step(e,a.alone*w.weight',0);
    if k > 0, s.smallest(i,:) = s.error(i,k,:,U+j); end
    [k,j] = wo_best_step(e,a.alone*w.weight');  s.step(i) = k;  s.rule(i) = j;
    if k > 0, s.advised(i,:) = s.error(i,k,:,U+j); end
    for u = 1:U
        n = wo_best_step(a.member(:,:,u,u),a.alone(:,u));  s.size(i,u) = n;
        s.own(i,u) = s.alone(i,u);
        if n > 0, s.own(i,u) = s.error(i,n,u,u); end
        g = w.user == u;
        if k == 0
            [m,d] = wo_middle_of(v.Z(:,g));
            s.mid(i,g) = m;  s.spread(i,g) = sqrt(sum(d.^2,1)./(sum(~isnan(v.Z(:,g)),1) - 1));
        else
            use = a.list{U+j,k};  if j == 3, use = a.use{k,u}; end
            [m,d] = wo_forecast(q,v,use,G);  s.mid(i,g) = m(g);  s.spread(i,g) = d(g);
        end
    end
end
end
