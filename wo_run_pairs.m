function wo_run_pairs()
% Formulas for two plans (Theorem 2) against ensembles of the simulated coastal
% aquifer. 200 pairs of loggers are drawn at random. Three users choose one logger
% of a pair, alone or together, with 25, 50 or 100 runs, 1000 ensembles of each size.
% The formulas use the means and covariances of the differences between the errors.
% Output: results/pairs.json. It needs the runs of wo_run_aquifer.
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
p = wo_setup();  [m,map,Z] = wo_facts(p,fullfile(here,'work'));
n = size(map,2)/12;  U = 3;  weight = ones(1,U)/U;  r = p.noise^2;
s.members = [25 50 100];  s.draws = 1000;  s.pairs = 200;
x = wo_uniform(40,1,20270801);  some = unique(1 + floor(n*x))';  some = some(1:min(30,end));   % loggers of the pairs
x = 1 + floor(numel(some)*wo_uniform(1000,2:3,20270801));  x = x(x(:,1) < x(:,2),:);
[~,first] = unique(x,'rows','first');  x = x(sort(first),:);  x = x(1:s.pairs,:);
for q = 1:numel(s.members)
    N = s.members(q);  L = zeros(s.draws,numel(some),U);  E = L;                       % apparent and real errors
    pick = wo_sample(p.runs,N,1:s.draws,20270802 + q);
    for d = 1:s.draws
        G = double(map(pick(:,d),:));  z = Z(pick(:,d),:);  D = (z - mean(z,1))./sqrt(m.s2);
        for j = 1:numel(some)
            k = 12*(some(j) - 1) + (1:12);  A = G(:,k) - mean(G(:,k),1);  h = A'*D;
            L(d,j,:) = (sum(D.^2,1) - sum(h.*((A'*A + (N - 1)*r*eye(12))\h),1))/(N - 1);
            E(d,j,:) = wo_real(m,k,r*ones(1,12),G(:,k),z);
        end
    end
    for i = 1:s.pairs
        a = reshape(L(:,x(i,1),:) - L(:,x(i,2),:),[],U);  b = reshape(E(:,x(i,1),:) - E(:,x(i,2),:),[],U);
        [s.formula(i,q),~,s.met(i,q)] = wo_two_plans(mean(a,1),cov(a),weight,mean(b,1));
        s.simulated(i,q) = mean(abs(a)*weight' - abs(a*weight'))/2;
        first_ = @(v) double(v < 0);                                       % 1: the first logger is taken
        s.met_simulated(i,q) = mean(((first_(a*weight') - first_(a)).*b)*weight');
    end
end
s.gap = max(abs(s.formula - s.simulated),[],1);  s.met_gap = max(abs(s.met - s.met_simulated),[],1);
s.typical = mean(s.simulated,1);  s.met_typical = mean(s.met_simulated,1);
s.typical_gap = mean(abs(s.formula - s.simulated),1);  s.met_typical_gap = mean(abs(s.met - s.met_simulated),1);
for q = 1:3
    c = corrcoef(s.formula(:,q),s.simulated(:,q));  s.agree(q) = c(1,2);
    c = corrcoef(s.met(:,q),s.met_simulated(:,q));  s.met_agree(q) = c(1,2);
end
wo_save(fullfile(here,'results'),'pairs',s);
end
