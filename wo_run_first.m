function wo_run_first(sizes)
% One shared logger in the simulated coastal aquifer, with 2000 ensembles of every
% size: apparent price, real price in all 20,000 runs and price from cross-validation.
%   sizes  numbers of members (standard: all). It needs results/users_exact.json.
% Output: results/first_<size>.json (columns: smallest sum, best for the user served worst)
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
every = [25 50 100 200 400];  D = 2000;
if nargin < 1, sizes = every; end
p = wo_setup();  [m,map,Z] = wo_facts(p,fullfile(here,'work'));
e = jsondecode(fileread(fullfile(here,'results','users_exact.json')));
r = p.noise^2;  U = 3;  weight = ones(1,U)/U;
for N = sizes
    q = find(every == N);
    price = zeros(D,2,3);  doubt = zeros(D,2);  first = zeros(U+2,D);
    for d = 1:D
        if mod(d,200) == 1, pick = wo_sample(p.runs,N,D*(q - 1) + (d:d+199),20270601); end
        k = pick(:,mod(d - 1,200) + 1);  G = double(map(k,:));
        t = wo_first(G,Z(k,:),1./m.s2,r,12);
        b = zeros(U,U+2);
        for i = 1:U+2
            item = 12*(t.record(i) - 1) + (1:12);
            b(:,i) = wo_real(m,item,r*ones(1,12),G(:,item),Z(k,:))';
        end
        price(d,:,1) = wo_price(reshape(t.apparent,[1 1 U U+2]),weight);
        price(d,:,2) = wo_price(reshape(b,[1 1 U U+2]),weight);
        [price(d,:,3),doubt(d,:)] = wo_price(reshape(t.member,[N 1 U U+2]),weight);
        first(:,d) = t.record;
    end
    s.members = N;  s.draws = D;
    s.price = squeeze(mean(price,1));  s.price_error = squeeze(std(price,0,1))/sqrt(D);
    x = price(:,:,3) - price(:,:,2);
    s.gap = mean(x,1);  s.gap_error = std(x,0,1)/sqrt(D);
    s.shown = mean(price(:,:,3) > 3*doubt,1);  s.agreed = mean(price(:,:,3) + 3*doubt < 0.05,1);
    s.spread = std(price(:,:,3),0,1);  s.doubt = sqrt(mean(doubt.^2,1));
    s.same_runs = mean([first(1,:)==first(2,:), first(1,:)==first(3,:), first(2,:)==first(3,:)]);
    for u = 1:U
        n = accumarray(first(u,:)',1);
        s.other_runs(u) = sum(n.*(n - 1))/(D*(D - 1));  s.right(u) = mean(first(u,:) == e.record(u,1));
    end
    wo_save(fullfile(here,'results'),sprintf('first_%d',N),s);
    fprintf('coast, one logger, %d members: real price %.3f, cross-validated %.3f\n',N,s.price(1,2:3));
end
end
