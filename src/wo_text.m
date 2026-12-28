function s = wo_text(p,results)
% Numbers of the article that are derived from the result files.
get = @(name) jsondecode(fileread(fullfile(results,[name '.json'])));

% Parameters and water budget of the aquifer
s.setup = p;
s.setup.length_km = p.nx*p.dx/1000;  s.setup.width_km = p.ny*p.dx/1000;
s.setup.wells_km = (p.wellx - 0.5)*p.dx/1000;  s.setup.coarse = 2*p.dx;
s.setup.monthly_noise = p.noise/2;
w = wo_draw(p,1:500);  year = p.spin + (1:p.rec);
extent = p.nx*p.ny*p.dx^2;
rain = mean(mean(w.recharge(year,:)));  hills = mean(mean(w.inflow(year,:)))*p.ny*p.dx;
s.budget.recharge_mm = rain*1000*365.25;
s.budget.recharge = rain*extent;  s.budget.inflow = hills;
s.budget.pumping = mean(w.pump(year));
s.budget.pumped_share = s.budget.pumping/(rain*extent + hills);

% Aquifer: members, limits of the worth, agreement of theory, cross-validation and simulation
a = get('aquifer_reference');
q.member_ratio = a.record(4).members/a.record(3).members;
N = [50; 100; 200; 400];  d = a.record(4).d;
q.worth_limit = d./(N - 1 + d);  q.claim_limit = 2*d./(N - 1 + d);
name = {'logger','eight','rain','tide'};
for i = 1:4
    b = get(['aquifer_' name{i}]);
    q.law_claimed(i) = max(abs(b.law(2:4,1) - b.worth(2:4,1)));
    q.law_real(i) = max(abs(b.law(2:4,2) - b.worth(2:4,2)));
    q.normal_claimed(i) = max(abs(b.law(2:4,1) - b.normal(2:4,1)));
    q.normal_real(i) = max(abs(b.law(2:4,2) - b.normal(2:4,2)));
    q.left(i) = max(abs(b.worth(2:4,4) - b.worth(2:4,2)));
end
q.d_ratio = a.record(6).d/a.record(4).d;
b = get('aquifer_logger');
q.d_seen = (b.members - 1).*(1 - 1./b.kappa);          % independent values that the members seem to have
s.aquifer = q;

% Choice of the sites
clear q
n = [p.nx p.ny]/2;  best = a.best_sites(1);
place = @(j) [2*mod(j(:) - 1,n(1)) + 1.5, 2*floor((j(:) - 1)/n(1)) + 1.5]*p.dx/1000;       % km
q.best_km = place(best);
size_of = [50 100 200];
for i = 1:3
    b = get(sprintf('aquifer_network_%d',size_of(i)));
    u = place(b.sites(:,1)) - place(best);
    q.first_best(i) = sum(b.sites(:,1) == best);
    q.first_near(i) = mean(sqrt(sum(u.^2,2)) <= 0.5);
    [~,q.number_real(i)] = max(b.worth(:,2));
    [~,q.number_left(i)] = max(b.worth(:,3));
    [~,q.number_factor(i)] = max(b.worth(:,5));
    q.number_gap(i) = b.worth(q.number_real(i),2) - b.worth(q.number_left(i),2);
end
q.cells = numel(a.cell);
q.values = [min(a.cell_values) max(a.cell_values)];     % independent values in twelve monthly means
q.exact = [min(a.cell) median(a.cell) max(a.cell)];
q.claimed = [min(a.example_claimed) median(a.example_claimed) max(a.example_claimed)];
q.real = [min(a.example_real) median(a.example_real) max(a.example_real)];
q.left = [min(a.example_left) median(a.example_left) max(a.example_left)];
q.above = sum(a.example_claimed > a.example_real);     % cells where the apparent worth is too high
[~,j] = max(a.example_claimed);
q.chosen = j;  q.at_chosen = [a.cell(j) a.example_claimed(j) a.example_real(j) a.example_left(j)];
s.sites = q;

% Wells: difference between cross-validated and real worth for the five lengths and for the
% record of another well, single years, season
clear q
for i = 1:8
    b = get(sprintf('field_records_%d',i));
    e = abs(b.worth(:,4) - b.worth(:,2));
    q.gap(i) = max(e(1:5));  q.gap_other(i) = e(6);
end
q.gap_large = max(q.gap(2:6));
b = get('field_years');
q.years = numel(b.year);  q.above = sum(b.long(:,1) > b.long(:,2));
q.year_cases = [min(b.cases) max(b.cases)];
q.year_claimed = [min(b.long(:,1)) max(b.long(:,1))];
[x,i] = min(b.long(:,2));  [y,j] = max(b.long(:,2));
q.year_real = [x y];  q.year_real_when = [b.year(i) b.year(j)];
q.year_mean = mean(b.long(:,1:2),1);  q.year_negative = sum(b.long(:,2) < 0);
[x,i] = min(b.last(:,2));  [y,j] = max(b.last(:,2));
q.year_last = [x y];  q.year_last_when = [b.year(i) b.year(j)];
q.year_chosen = [min(b.chosen) max(b.chosen)];
q.year_gap = max(abs(b.long(:,4) - b.long(:,2)));
b = get('wells_map');
q.autumn = sum(b.lowest_month(9:11));
q.noise_cm = 100*0.05*b.standard_unit;
b = get('further_spread');
q.patterns = sum(b.part(5,:));
v = (1 - b.worth(:,2))*b.variance;  t = b.t(:,2);  n = 100;       % Eq. (7) for 100 wells, 1 to 52 weeks
q.formula = 1 - [v - t/(n - 1), (v*(1 + 1/n) + t/(n - 1))/(1 + 1/n)]/b.variance;
q.values = b.d(:,2);                                              % independent values in the record
for i = 1:6                                             % excess of the real error over its minimum, lengths by sizes
    r = get(sprintf('field_records_%d',i));
    N(i) = r.members;
    q.excess(:,i) = (1 - r.worth(1:5,2))./(1 - b.worth(:,2)) - 1;
    over(i) = r.worth(5,3) - r.worth(5,2);              % explicit correction against the real worth
    q.factor_gap(i) = r.chosen(5,2) - r.chosen(5,1);    % the same for cross-validation, factor not selected again
end
q.corrected_gap = max(over(4:6));                       % from 400 wells on
for j = 3:5                                             % members for an excess of 10 per cent, 13 to 52 weeks
    q.members(j-2) = exp(interp1(log(q.excess(j,:)),log(N(:)'),log(0.1)));
    q.per_value(j-2) = q.members(j-2)/b.d(j,2);         % the same for each independent value
end
s.wells = q;

% Substitute wells
clear q
b = get('further_example');
q.claimed_high = b.claimed_count(end)/b.wells;  q.real_high = b.real_count(end)/b.wells;
size_of = [10 15 20];
for i = 1:3
    b = get(sprintf('field_standin_%d',size_of(i)));
    q.gap(i) = max(b.random(:,3) - b.random(:,2));
    q.kept(i) = b.random(end,4) - b.random(end,2);
    [~,j] = max(b.random(:,2));  q.best(i) = b.candidates(j);
    [~,j] = max(b.random(:,3));  q.best_left(i) = b.candidates(j);
    b = get(sprintf('further_standin_%d',size_of(i)));                  % further draws
    [~,j] = max(b.worth(:,2));  q.more_best(i) = b.candidates(j);
    [~,j] = max(b.worth(:,3));  q.more_best_left(i) = b.candidates(j);
    q.more_gap(i) = max(b.worth(:,3) - b.worth(:,2));
end
q.others = b.candidates(end);
s.standin = q;
end
