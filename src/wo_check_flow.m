function s = wo_check_flow(p)
% Tests of the flow program.
%   steady   even strip with recharge and inflow: largest difference from the exact level, m
%   step     sudden rise of the sea by 1 m: largest difference from the exact level
%            after 1, 4, 13 and 26 weeks, m
%   fine     twenty runs with half the cell size and daily steps: mean, largest and
%            standard deviation of the difference of the goal, m, and spread of the
%            difference of the weekly record at 1.2 km, m (original minus finer grid)
n = p.nx*p.ny;  L = p.nx*p.dx;  x = ((1:p.nx)' - 0.5)*p.dx;
T = p.Tmed*ones(n,1);  S = p.Smed;
o = ones(p.weeks,1);
w = struct('recharge',0.0005*o,'inflow',1*o,'sea',0*o,'pump',0*o);
h = reshape(wo_flow(p,T,S,w,1),p.nx,p.ny,[]);
exact = (0.0005*(L*x - x.^2/2) + 1*x)/p.Tmed;
s.steady = max(max(max(abs(h - exact))));
w = struct('recharge',0*o,'inflow',0*o,'sea',double((1:p.weeks)' > 52),'pump',0*o);
h = reshape(wo_flow(p,T,S,w,1),p.nx,p.ny,[]);
s.step_weeks = [1 4 13 26];
k = (2*(0:200) + 1)*pi/(2*L);
for i = 1:4
    t = 7*s.step_weeks(i);
    exact = 1 - (2/L)*sin(x*k)*((1./k).*exp(-k.^2*t*p.Tmed/p.Smed))';
    s.step(i) = max(abs(h(:,1,52 + s.step_weeks(i)) - exact));
end
s.fine_runs = 20;
[w,g] = wo_draw(p,1:s.fine_runs);
later = p.spin + p.rec + (1:p.ahead);  year = p.spin + (1:p.rec);
site = round(p.site(3)*1000/p.dx + 0.5);
goal = zeros(s.fine_runs,2);  d = zeros(p.rec,s.fine_runs);
for k = 1:s.fine_runs
    h = reshape(wo_flow(p,g.T(:,k),g.S(k),w,k),p.nx,p.ny,[]);
    q = wo_fine(p,reshape(g.T(:,k),p.nx,p.ny),g.S(k),w,k,7);
    for i = 1:2
        level = reshape(h(p.wellx,p.welly,later),numel(p.welly),[]);
        goal(k,i) = min(mean(level,1));
        if i == 1, d(:,k) = squeeze(h(site,p.siteline,year)); else, d(:,k) = d(:,k) - squeeze(h(site,p.siteline,year)); end
        h = q;
    end
end
e = goal(:,1) - goal(:,2);
s.fine_goal_mean = mean(e);  s.fine_goal_largest = max(abs(e));  s.fine_goal_spread = std(e);
s.goal_spread = std(goal(:,1));
s.fine_record_spread = sqrt(mean(var(d)));
s.fine_record_mean = mean(d(:));
end
