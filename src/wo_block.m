function b = wo_block(p,runs)
% One block of runs of the coastal aquifer: goal, weekly records and monthly heads on a coarse grid.
n = p.nx*p.ny;  m = numel(runs);
[w,g] = wo_draw(p,runs);
id = reshape(1:n,p.nx,p.ny);
well = id(p.wellx,p.welly);
site = id(max(round(p.site*1000/p.dx + 0.5),1),p.siteline);
coarse = id(2:2:end,2:2:end);  coarse = coarse(:);
year = p.spin + (1:p.rec);  later = p.spin + p.rec + (1:p.ahead);
month = ceil((1:p.rec)*12/p.rec);
b.goal = zeros(1,m);
b.head = zeros(p.rec,numel(site),m,'single');
b.map = zeros(12,numel(coarse),m,'single');
b.summer = zeros(1,m);
for k = 1:m
    h = wo_flow(p,g.T(:,k),g.S(k),w,k);
    b.goal(k) = min(mean(h(well,later),1));
    b.summer(k) = min(mean(h(well,year),1));
    b.head(:,:,k) = h(site,year)';
    for i = 1:12
        b.map(i,:,k) = mean(h(coarse,year(month==i)),2)';
    end
end
b.sea = w.sea(year,:);
b.rain = w.rain(year,:);
b.T = g.Tmean;  b.S = g.S;  b.share = w.share;
b.runs = runs;
end
