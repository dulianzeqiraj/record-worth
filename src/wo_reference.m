function s = wo_reference(p,work)
% Results of all runs together: the goal, the worth of single records, of every
% cell and of the best network, the number of members that typical records need,
% and one ensemble of 50 members as an example.
d = wo_load(p,work);
z = d.goal;  s2 = var(z);
v = sort(z);
s.goal_mean = mean(z);  s.goal_sd = sqrt(s2);  s.goal_below_sea = mean(z < 0);
s.goal_skewness = mean((z - mean(z)).^3)/s2^1.5;
s.goal_quantiles = v(round([0.05 0.25 0.5 0.75 0.95]*p.runs))';
s.goal_bins = -6:0.5:4;                                     % for the histogram, metres
b = [-Inf s.goal_bins Inf];
for i = 1:numel(b)-1, s.goal_count(i) = sum(z > b(i) & z <= b(i+1)); end
r2 = @(x) (((x - mean(x))'*(z - mean(z)))^2)/(sum((x - mean(x)).^2)*sum((z - mean(z)).^2));
s.r2_names = {'log T','log S','share of excess rain','level of the last year'};
s.r2 = [r2(log(d.T)), r2(log(d.S)), r2(d.share), r2(d.summer)];

month = ceil((1:p.rec)*12/p.rec);
A = zeros(p.rec,12);
for i = 1:12, A(month==i,i) = 1/sum(month==i); end          % monthly means
r = p.noise^2;
s.distance_km = p.site;
for i = 1:numel(p.site)
    H = double(d.head(:,:,i));
    q = law(H,z,r*ones(1,p.rec));     s.weekly(i) = 1 - q.exact/s2;   s.weekly_d(i) = q.d;
    q = law(H*A,z,r*sum(A.^2,1));     s.monthly(i) = 1 - q.exact/s2;  s.monthly_d(i) = q.d;
    q = law(mean(H,2),z,r/p.rec);     s.yearly(i) = 1 - q.exact/s2;
    q = law(H(:,end),z,r);            s.last(i) = 1 - q.exact/s2;
end

H = double(d.head(:,:,3));  E = double(reshape(d.head,p.runs,[]));
M = zeros(p.runs,96);
for i = 1:8, M(:,12*(i-1) + (1:12)) = double(d.head(:,:,i))*A; end
name = {'logger, last level','logger, mean of the year','logger, 12 monthly means','logger, 52 weekly levels', ...
        'eight loggers, monthly means','eight loggers, weekly levels','tide gauge, 52 weekly values','rain gauge, 52 weekly values'};
G = {H(:,end), mean(H,2), H*A, H, M, E, double(d.sea), double(d.rain)};
R = {r, r/p.rec, r*sum(A.^2,1), r*ones(1,52), r*repmat(sum(A.^2,1),1,8), r*ones(1,416), p.seanoise^2*ones(1,52), p.rainnoise^2*ones(1,52)};
for i = 1:8
    [C,c] = moments(G{i},z);
    q = wo_law(C,c,s2,R{i},1000);
    a = 1;  b = 6;                                          % members (log10) for an error 10 per cent above the minimum
    for k = 1:40
        m = 10^((a + b)/2);  x = wo_law(C,c,s2,R{i},m);
        if m > 2 && x.real/((1 + 1/m)*x.exact) < 1.1, b = (a + b)/2; else, a = (a + b)/2; end
    end
    s.record(i) = struct('name',name{i},'values',numel(R{i}),'d',q.d,'worth',1 - q.exact/s2,'members',10^b,'rule',10*q.d);
    N = [50 100 200];                                       % theory for small ensembles
    for k = 1:3
        x = wo_law(C,c,s2,R{i},N(k));
        s.small_claimed(i,k) = 1 - x.claimed/s2;  s.small_real(i,k) = 1 - x.real/((1 + 1/N(k))*s2);
    end
end
clear G E M H d

a = wo_moments(p,work);  q = 12;  n = numel(a.c)/q;         % the 320 cells with monthly means
r = p.noise^2/4;
for i = 1:n
    j = (i - 1)*q + (1:q);  Q = a.C(j,j) + r*eye(q);
    s.cell(i) = 1 - (s2 - a.c(j)'*(Q\a.c(j)))/s2;
    s.cell_values(i) = trace(Q\a.C(j,j));                   % independent values
end
[t,left] = wo_best_sites(a.C,a.c,s2,r,q,6);
s.best_sites = t;  s.best_worth = 1 - left/s2;

N = 50;                                                     % the first ensemble of the network test
d = wo_load(p,work);
m = wo_sample(p.runs,N,10*N + 1001,p.first + 8);
G = double(d.map(m,:,:));  y = d.goal(m);
for i = 1:n
    j = (i - 1)*q + (1:q);
    f = wo_fit(G(:,:,i),y,r*ones(1,q));
    e = wo_truth(f,a.C(j,j),a.c(j),s2,a.gm(j),a.zm);
    s.example_claimed(i) = 1 - f.claimed/f.prior;
    s.example_real(i) = 1 - e/(s2 + (f.zm - a.zm)^2);
    s.example_left(i) = 1 - mean(wo_leftout(G(:,:,i),y,r*ones(1,q)))/(N/(N - 1)*f.prior);
end
end
function q = law(G,z,r)
[C,c] = moments(G,z);
q = wo_law(C,c,var(z),r,1000);
end
function [C,c] = moments(G,z)
A = G - mean(G,1);  n = numel(z) - 1;
C = A'*A/n;  c = A'*(z - mean(z))/n;
end
