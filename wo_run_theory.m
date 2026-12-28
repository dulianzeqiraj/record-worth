function wo_run_theory()
% Check of the formula for the apparent price of sharing with two plans.
% Every user sees the difference between the errors of two plans with a normally
% distributed error of standard deviation 1. The formula is compared with 200,000
% simulated cases. Output: results/theory.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
s.name = {'three users who agree','two users with opposite wishes','two of three users agree'};
direction = {[1 1 1],[1 -1],[1 1 -1]};
s.difference = 0:0.25:3;  n = 200000;
s.formula = zeros(3,numel(s.difference));  s.simulated = s.formula;  s.true = s.formula;
s.met = s.formula;  s.met_simulated = s.formula;  s.met_deviation = s.formula;
s.deviation = s.formula;  s.correlated = 0.5;  s.cases = n;
for i = 1:3
    v = direction{i};  U = numel(v);  w = ones(1,U)/U;
    e = zeros(n,U);
    common = wo_normal(n,100*i,20270601);
    for u = 1:U, e(:,u) = sqrt(s.correlated)*common + sqrt(1 - s.correlated)*wo_normal(n,100*i + u,20270601); end
    C = s.correlated*ones(U) + (1 - s.correlated)*eye(U);
    for j = 1:numel(s.difference)
        d = s.difference(j)*v;
        [s.formula(i,j),s.true(i,j),s.met(i,j)] = wo_two_plans(d,C,w);
        x = d + e;
        p = (abs(x)*w' - abs(x*w'))/2;
        s.simulated(i,j) = mean(p);  s.deviation(i,j) = std(p)/sqrt(n);
        p = ((x*w' < 0) - (x < 0))*(w.*d)';                % what the two choices cost in fact
        s.met_simulated(i,j) = mean(p);  s.met_deviation(i,j) = std(p)/sqrt(n);
    end
end
s.largest = max(abs(s.formula(:) - s.simulated(:))./s.deviation(:));
k = s.met_deviation > 0;
s.met_largest = max(abs(s.met(k) - s.met_simulated(k))./s.met_deviation(k));
wo_save(fullfile(here,'results'),'theory',s);
fprintf('Largest difference between formula and simulation: %.1f and %.1f standard errors.\n',s.largest,s.met_largest);
end
