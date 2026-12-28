function wo_run_users(sizes)
% Three users of the simulated coastal aquifer: own plans and shared plans from
% small ensembles, against the exact answer from all 20,000 runs.
%   sizes  numbers of members (standard: all). It needs the runs of wo_run_aquifer.
% Output: results/users_exact.json, results/users_<size>.json, tables of cases/coast
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
every = [25 50 100 200 400];  draws = [180 180 180 180 120];  checked = [180 90 24 0 0];
if nargin < 1, sizes = every; end
p = wo_setup();  work = fullfile(here,'work');  most = 4;
for part = 1:p.runs/500
    if ~exist(fullfile(work,sprintf('users_%02d.mat',part)),'file'), wo_area(p,work,part,p.runs/500); end
end
[m,map,Z] = wo_facts(p,work);
wo_write_coast(fullfile(here,'cases','coast'),p,map,Z,100);        % tables of the example
n = p.nx*p.ny/4;
o.block = ceil((1:12*n)/12);  o.r = p.noise^2*ones(1,12*n);  o.cost = ones(1,n);
w.user = 1:3;  w.name = {'water supply','farmers','nature'};  w.weight = ones(1,3)/3;
[weight,rule] = wo_rules(w.weight);
e.user = w.name;  e.mean = m.zm;  e.sd = sqrt(m.s2);
C = corrcoef(Z);  e.correlation = [C(1,2) C(1,3) C(2,3)];
e.map = zeros(n,3);
for j = 1:n, k = o.block == j;  e.map(j,:) = wo_true(m,k,o.r(k)); end
e.record = zeros(5,most);  e.left = zeros(most,3,5);
for i = 1:5, [e.record(i,:),e.left(:,:,i)] = wo_best_plan(m,o.block,o.r,weight(i,:),rule{i},most); end
e.price = wo_price(reshape(e.left,[1 size(e.left)]),w.weight);
wo_save(fullfile(here,'results'),'users_exact',e);
for N = sizes
    q = find(every == N);  D = draws(q);
    s.members = N;  s.draws = D;  s.checked = checked(q);
    s.price = zeros(most,2,D,3);  s.doubt = zeros(most,2,D);  s.first = zeros(5,D);
    s.apparent = zeros(most,3,5);  s.real = s.apparent;  s.cross = s.apparent;
    pick = wo_sample(p.runs,N,1000*q + (1:D),20270501);
    for d = 1:D
        k = pick(:,d);
        o.G = double(map(k,:));  w.Z = Z(k,:);  w.scale = 1./m.s2;
        a = zeros(most,3,5);  b = a;
        if d <= checked(q)
            t = wo_share(o,w,most);  a = t.apparent;  record = t.record;
            s.cross = s.cross + t.checked/checked(q);
            [s.price(:,:,d,3),s.doubt(:,:,d)] = wo_price(t.member,w.weight);
        else
            record = zeros(5,most);
            for i = 1:5, t = wo_plan(o,w.Z,w,weight(i,:),rule{i},most);  a(:,:,i) = t.left;  record(i,:) = t.record; end
        end
        for i = 1:5
            for j = 1:most
                item = find(ismember(o.block,record(i,1:j)));
                b(j,:,i) = wo_real(m,item,o.r(item),o.G(:,item),w.Z);
            end
        end
        s.apparent = s.apparent + a/D;  s.real = s.real + b/D;  s.first(:,d) = record(:,1);
        s.price(:,:,d,1) = wo_price(reshape(a,[1 most 3 5]),w.weight);
        s.price(:,:,d,2) = wo_price(reshape(b,[1 most 3 5]),w.weight);
    end
    wo_save(fullfile(here,'results'),sprintf('users_%d',N),s);
    fprintf('coast, three users, %d members\n',N);
end
end
