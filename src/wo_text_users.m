function s = wo_text_users(results)
% Numbers of the article for cases with several users, derived from the result files.
get = @(name) jsondecode(fileread(fullfile(results,[name '.json'])));

% Two plans: values of the figure that are named in the text
t = get('theory');
s.theory.agree_top = max(t.formula(1,:));  [s.theory.gain,k] = min(t.met(1,:));
s.theory.gain_at = t.difference(k);
s.theory.largest = max(t.largest,t.met_largest);
k = t.difference == 1;
s.theory.oppose = [t.formula(2,k) t.true(2,k) t.met(2,k)];
s.theory.points = numel(t.formula);
t = get('pairs');                                                 % formulas against ensembles of the aquifer
s.pairs.pairs = t.pairs;  s.pairs.draws = t.draws;
s.pairs.apparent = [t.typical(:) t.typical_gap(:)];  s.pairs.real = [t.met_typical(:) t.met_typical_gap(:)];
s.pairs.agree = min([t.agree(:); t.met_agree(:)]);

% Coast: price (sizes, records, rules, apparent-real-cross-validated), its standard error,
% share of the ensembles that show a conflict, and the first record
N = [25 50 100 200 400];  e = get('users_exact');
s.coast.members = N;  s.coast.true = e.price;  x = get('costs_exact');  s.coast.best = x.price;
own = zeros(4,1);
for u = 1:3, own = own + e.left(:,u,u)/3; end
s.coast.own = own;  s.coast.shared = [mean(e.left(:,:,4),2) mean(e.left(:,:,5),2)];
s.coast.alone = squeeze(e.left(1,:,1:3));            % error of every user with the first record of a user
s.coast.shared_ratio = s.coast.shared(1,1)/own(1);
s.coast.worst = [max(e.left(1,:,4)) max(e.left(1,:,5))];      % largest error with one shared logger, both rules
s.coast.price = NaN(5,4,2,3);  s.coast.doubt = s.coast.price;
s.coast.shown = NaN(5,4,2);  s.coast.agreed = s.coast.shown;  s.coast.spread = s.coast.shown;  s.coast.error = s.coast.shown;
s.coast.same = zeros(5,2);  s.coast.right = zeros(5,3);
for q = 1:5
    a = get(sprintf('users_%d',N(q)));  D = a.draws;  s.coast.draws(q) = D;  s.coast.checked(q) = a.checked;
    for k = 1:4
        for j = 1:2
            for i = 1:3
                z = squeeze(a.price(k,j,:,i));
                if i == 3, z = z(1:a.checked); end
                if ~isempty(z), s.coast.price(q,k,j,i) = mean(z);  s.coast.doubt(q,k,j,i) = std(z)/sqrt(numel(z)); end
            end
            if a.checked > 0
                d = squeeze(a.doubt(k,j,1:a.checked));
                small = z + 3*d < 0.05;  more = z > 3*d & ~small;        % statements as in wo_advice
                f = squeeze(a.price(k,j,1:a.checked,2));  b = squeeze(a.price(k,j,1:a.checked,1));
                s.coast.shown(q,k,j) = mean(more);  s.coast.agreed(q,k,j) = mean(small);  s.coast.open(q,k,j) = mean(~small & ~more);
                s.coast.trusting(q,k,j) = mean(b < 0.05 & f > 0.05);  % small only for a reader of the apparent price
                s.coast.wrong(q,k,j) = sum(small & f > 0.05) + sum(more & f < 0);
                s.coast.looks_small(q,k,j) = mean(b < 0.05);
                s.coast.spread(q,k,j) = std(z);  s.coast.error(q,k,j) = sqrt(mean(d.^2));
            end
        end
    end
    f = a.first;
    s.coast.same(q,1) = mean([f(1,:)==f(2,:), f(1,:)==f(3,:), f(2,:)==f(3,:)]);   % two users, same runs
    for u = 1:3
        n = accumarray(f(u,:)',1);
        s.coast.same(q,2) = s.coast.same(q,2) + sum(n.*(n - 1))/(D*(D - 1))/3;    % one user, other runs
        s.coast.right(q,u) = mean(f(u,:) == e.record(u,1));
    end
end

s.coast.wrong_all = sum(sum(s.coast.wrong(:,:,1)));  s.coast.statements = 4*sum(s.coast.checked);

% One shared logger, from 2000 ensembles of every size (the numbers above for one
% logger come from the ensembles that were also used for more loggers)
for q = 1:5
    a = get(sprintf('first_%d',N(q)));
    s.first.price(q,:) = a.price(1,:);  s.first.price_error(q,:) = a.price_error(1,:);
    s.first.gap(q) = a.gap(1);  s.first.gap_error(q) = a.gap_error(1);
    s.first.shown(q) = a.shown(1);  s.first.agreed(q) = a.agreed(1);
    s.first.spread(q) = a.spread(1);  s.first.doubt(q) = a.doubt(1);
    s.first.same_runs(q) = a.same_runs;  s.first.other_runs(q) = mean(a.other_runs);
end
s.first.draws = a.draws;  s.first.all = 5*a.draws;  s.first.wrong = round(sum(s.first.agreed)*a.draws);
s.first.nearest = abs(s.first.price(:,1) - s.coast.true(1,1));

% Two networks of the same cost: chosen for all users together, or made of the loggers
% that the users would choose alone (sizes by loggers by apparent, real, cross-validated)
s.costs.exact = [x.together(:) x.combined(:)];  s.costs.best = x.best(:,4);
for q = 1:5
    a = get(sprintf('costs_%d',N(q)));  D = a.draws;  s.costs.checked(q) = a.checked;
    for i = 1:3
        k = 1:D;  if i == 3, k = 1:a.checked; end
        s.costs.together(q,:,i) = mean(a.together(:,k,i),2);  s.costs.combined(q,:,i) = mean(a.combined(:,k,i),2);
    end
    x = a.together(:,:,2) - a.combined(:,:,2);
    s.costs.gain(q,:) = mean(x,2);  s.costs.gain_error(q,:) = std(x,0,2)/sqrt(D);
    s.costs.better(q,:) = mean(x > 0,2);                          % ensembles in which the combined plan is really better
    if a.checked > 0
        k = 1:a.checked;  v = x(:,k) > 0;
        s.costs.right(q,:,1) = mean((a.together(:,k,1) > a.combined(:,k,1)) == v,2);  % choice by the apparent errors
        s.costs.right(q,:,2) = mean((a.together(:,k,3) > a.combined(:,k,3)) == v,2);  % choice by the cross-validated errors
        for i = 1:2                                       % cheapest within one standard error, or smallest error
            s.costs.rule(q,i,1:2) = mean(squeeze(a.advice([1 3],:,i)),2);      % number of loggers, real error
            s.costs.kinds(q,i,:) = sum(squeeze(a.advice(2,:,i))' == 1:3,1);    % which kind of network
        end
        x = a.advice(3,:,1) - a.advice(3,:,2);  s.costs.rule_gap(q,:) = [mean(x) std(x)/sqrt(numel(x))];
    end
end

% Districts: shares of the single districts, and differences between the countries
for name = {'germany','france'}
    a = get(['districts_' name{1}]);
    b = struct();  b.districts = numel(a.size);  b.wells = sum(a.size);  b.size = [min(a.size) median(a.size) max(a.size)];
    b.same = mean(a.again,1);  b.same_more = mean(a.again(:,2) > a.again(:,1));
    b.shown = zeros(3,2);  b.triples = zeros(1,2);  b.own = zeros(3,2,3);
    for q = 1:3
        for j = 1:2
            r = a.result(q).arm(j);
            b.shown(q,j) = mean(r.statistic(:,1,1) > 3);  b.triples(j) = size(r.statistic,1);
            b.own(q,j,:) = median(r.own(:,1,:),1);
            b.below(q,j) = mean(r.loss(:,1,1,2) < 0);
        end
        for i = 1:3                                       % chance that users far apart have the higher price
            x = a.result(q).arm(1).loss(:,1,1,i);  y = a.result(q).arm(2).loss(:,1,1,i);
            b.order(q,i) = mean(mean(y(:) > x(:)'));
        end
    end
    s.(name{1}) = b;
end

% Ried: yearly forecasts, means over the four users and the 16 years
r = get('ried');  U = numel(r.user);  T = numel(r.forecast_years);
s.ried.none = mean(r.none);  s.ried.own_best = mean(r.own);  s.ried.advised = mean(r.advised);
s.ried.own = mean(r.own_all,1);  s.ried.shared = squeeze(mean(r.shared_all,1));
x = r.shared_all(:,:,1) - r.own_all;
s.ried.paid = mean(x,1);  s.ried.paid_error = std(x,0,1)/sqrt(T);
s.ried.price = squeeze(mean(r.price(:,:,1),1));             % what cross-validation expected
s.ried.kinds = [sum(r.rule == 1) sum(r.rule == 2) sum(r.rule == 3)];
s.ried.steps = [min(r.step) max(r.step)];
v = r.smallest;  s.ried.smallest = struct('gain',v.gain,'all',v.all,'years',mean(v.years),'steps',[min(v.step) max(v.step)]);
s.ried.saved = [r.saved r.saved_unsure];  s.ried.paid_best = [r.paid r.paid_unsure];
% Plans in which one user counts as much as the others together: wells that stay,
% and the number of users whose own error became smaller by their larger weight
v = r.weights;  s.ried.common = v.common(2:end);  own = v.checked(2:end,:);
s.ried.better = sum(own(1:U+1:U*U) < v.checked(1,:));

% Networks that wo_plan_case wrote for these two cases, as shares of the error without records
for name = {'coast','ried'}
    p = jsondecode(fileread(fullfile(results,'..','cases',name{1},'plan','plan.json')));
    q = struct();
    q.members = p.members;  q.offers = p.offers;  q.goals = p.goals;  q.step = p.step;  q.rule = p.rule;
    q.own_step = p.own_step;  q.own_cost = sum(p.own_step);  q.gain = p.gain;  q.loss = p.loss;  q.unsure = p.unsure;  q.loses = p.loses;
    q.all = [p.cost_of_all p.cost_doubt];  q.most = p.cost_of_all + 3*p.cost_doubt;
    q.seen = p.seen;  q.price = p.price;  q.doubt = p.doubt;  q.verdict = p.verdict;
    q.own = p.own/p.none;  q.left = p.total/p.none;  q.largest = p.largest/p.none;
    q.simple = 1 - p.total(max(p.step,1),p.rule)/p.none;           % error removed if the choice is not repeated
    q.sizes = [min(p.repeated.step) max(p.repeated.step)];
    q.chosen = mean(p.repeated.rule(:)' == p.rule);                % the same kind of network without a member
    s.plan.(name{1}) = q;
end
end
