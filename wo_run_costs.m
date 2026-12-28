function wo_run_costs(sizes)
% Three users of the simulated coastal aquifer: two networks that cost the same. One
% is chosen for all users together (smallest sum of the errors), the other consists
% of the loggers that the users would choose alone (combined plan).
%   sizes  numbers of members (standard: all). It needs the runs of wo_run_aquifer.
% The ensembles are those of wo_run_users. Output:
%   results/costs_exact.json   from all 20,000 runs: error (mean of the users) for one
%                              to six loggers, and the best plans: complete search for
%                              one and two loggers, search by exchange for three and four
%   results/costs_<size>.json  errors, loggers by ensembles by kinds (apparent, real,
%                              cross-validated), and standard error of the difference;
%                              advice: amount, kind and real error of the network that is
%                              chosen within one standard error of the best, or as the best
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
every = [25 50 100 200 400];  draws = [180 180 180 180 120];  checked = [100 40 16 0 0];  most = 6;
if nargin < 1, sizes = every; end
p = wo_setup();  [m,map,Z] = wo_facts(p,fullfile(here,'work'));
n = size(map,2)/12;  U = 3;
o.block = ceil((1:12*n)/12);  o.r = p.noise^2*ones(1,12*n);  o.cost = ones(1,n);
w.user = 1:U;  w.name = {'water supply','farmers','nature'};  w.weight = ones(1,U)/U;
if nargin < 1 || any(sizes == 0), exact(here,m,o,w,most,n,p); end
for N = sizes(sizes > 0)
    q = find(every == N);  D = draws(q);
    s.members = N;  s.draws = D;  s.checked = checked(q);
    s.advice = zeros(3,checked(q),2);  s.together = nan(most,D,3);  s.combined = s.together;  s.doubt = nan(most,D);
    pick = wo_sample(p.runs,N,1000*q + (1:D),20270501);
    for d = 1:D
        k = pick(:,d);
        o.G = double(map(k,:));  w.Z = Z(k,:);  w.scale = 1./m.s2;
        if d <= checked(q)
            t = wo_all_plans(o,w,most);  sum_ = t.list{U+1,most};  use = t.use;
            a = t.apparent(:,:,[U+1 U+3]);
            e = wo_total_error(t.member(:,:,:,U+1:U+3),w.weight);
            s.together(:,d,3) = wo_mean(e(:,:,1));  s.combined(:,d,3) = wo_mean(e(:,:,3));
            [~,s.doubt(:,d)] = wo_mean(e(:,:,1) - e(:,:,3));
        else
            t = wo_plan(o,w.Z,w,w.weight,'sum',most);  sum_ = t.record;  a = t.left;
            t = wo_together(o,w.Z,w,most);  use = t.use;  a(:,:,2) = t.left;
        end
        for k = 1:most
            s.together(k,d,1) = a(k,:,1)*w.weight';  s.combined(k,d,1) = a(k,:,2)*w.weight';
            s.together(k,d,2) = real_error(m,o,w,repmat({sum_(1:k)},1,U));
            s.combined(k,d,2) = real_error(m,o,w,use(k,:));
        end
        if d <= checked(q)                                   % networks that the program would advise
            for i = 1:2
                [k,j] = wo_best_step(e,t.alone*w.weight',2 - i);
                r = 1;                                        % without a record
                if k > 0 && j < 3, r = real_error(m,o,w,repmat(t.list(U+j,k),1,U)); end
                if k > 0 && j == 3, r = real_error(m,o,w,use(k,:)); end
                s.advice(:,d,i) = [k; j; r];
            end
        end
    end
    wo_save(fullfile(here,'results'),sprintf('costs_%d',N),s);
    fprintf('coast, networks of the same cost, %d members\n',N);
end
end

function exact(here,m,o,w,most,n,p)
% The same from the moments of all runs, and better plans than those of one step after the other.
[weight,rule] = wo_rules(w.weight);  U = 3;
list = zeros(U,most);  left = zeros(most+1,U);  left(1,:) = 1;
for u = 1:U
    [list(u,:),e] = wo_best_plan(m,o.block,o.r,weight(u,:),rule{u},most);  left(2:end,u) = e(:,u);
end
[~,e] = wo_best_plan(m,o.block,o.r,w.weight,'sum',most);  s.together = e*w.weight';
count = zeros(1,U);  net = [];
for k = 1:most                                               % combined plan, as in wo_together
    gain = left(sub2ind(size(left),count+1,1:U)) - left(sub2ind(size(left),count+2,1:U));
    [~,u] = max(gain);  net(end+1) = list(u,count(u)+1); %#ok<AGROW>
    for u = 1:U
        while count(u) < most - 1 && any(net == list(u,count(u)+1)), count(u) = count(u) + 1; end
    end
    s.combined(k) = left(sub2ind(size(left),count+1,1:U))*w.weight';
end
C = m.C + p.noise^2*eye(12*n);  pair = zeros(n,n,U);           % all pairs of loggers
for j = 1:n, pair(j,:,:) = reshape(wo_next_errors(C,m,12,j),[1 n U]); end
s.best = zeros(4,U+2);  s.best_record = zeros(U+2,4,4);  s.best_error = zeros(4,U,U+2);
for i = 1:U+2
    for k = 1:4
        if k == 1
            e = wo_next_errors(C,m,12,[]);  [~,r] = min(wo_total(e,weight(i,:),rule{i}));  e = e(r,:);
        elseif k == 2
            [~,o2] = sort(wo_total(reshape(pair,n*n,U),weight(i,:),rule{i}));
            [a,b] = ind2sub([n n],o2(1));  r = [a b];  e = reshape(pair(a,b,:),1,U);
            [a,b] = ind2sub([n n],o2(1:200:2000));  near = [a(:) b(:)];     % ten good pairs
        else
            some = 1 + floor(n*wo_uniform(20,10*i + k,20270701));
            near = [near, some(1:10)]; %#ok<AGROW>
            start = [near; reshape(1 + floor(n*wo_uniform(10*k,10*i + k,20270702)),10,k)];
            if k == U, start(end+1,:) = list(:,1)'; end %#ok<AGROW>
            [r,e] = wo_exchange(C,m,12,weight(i,:),rule{i},start);
        end
        s.best(k,i) = wo_total(e,weight(i,:),rule{i});  s.best_error(k,:,i) = e;  s.best_record(i,k,1:k) = sort(r);
    end
end
s.price = wo_price(reshape(s.best_error,[1 4 U U+2]),w.weight);     % true price with these plans
wo_save(fullfile(here,'results'),'costs_exact',s);
end

function e = real_error(m,o,w,use)
% Mean of the users' real errors; use holds the records with which each user forecasts.
e = 0;
for u = 1:numel(use)
    item = find(ismember(o.block,use{u}));
    if isempty(item)
        x = 1 + (m.zm(u) - mean(w.Z(:,u)))^2/m.s2(u);
    else
        x = wo_real(m,item,o.r(item),o.G(:,item),w.Z);  x = x(u);
    end
    e = e + w.weight(u)*x;
end
end
