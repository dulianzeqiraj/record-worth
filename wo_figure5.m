% Figure 5. Price of sharing at the coast against the number of runs: apparent, real,
% from cross-validation, and the true price from all 20,000 runs. One logger: 2000
% ensembles of every size; two and three loggers: the ensembles of wo_run_users.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
t = jsondecode(fileread(fullfile(here,'results','users_exact.json')));
N = [25 50 100 200 400];  m = zeros(numel(N),4,3);  d = m;
for q = 1:numel(N)
    s = jsondecode(fileread(fullfile(here,'results',sprintf('users_%d.json',N(q)))));
    for k = 1:4
        for e = 1:3
            z = squeeze(s.price(k,1,:,e));
            if e == 3, z = z(1:s.checked); end
            if isempty(z), z = NaN; end
            m(q,k,e) = mean(z);  d(q,k,e) = std(z)/sqrt(numel(z));
        end
    end
    s = jsondecode(fileread(fullfile(here,'results',sprintf('first_%d.json',N(q)))));
    m(q,1,:) = s.price(1,:);  d(q,1,:) = s.price_error(1,:);
end
f = wo_sheet(19,7.7);
name = {'One logger','Two loggers','Three loggers'};
col = {c.orange,c.blue,c.green};  mark = {'o','s','d'};  face = {c.orange,c.blue,'w'};  edge = {'w','w',c.green};  move = [1 1 1.06];
for k = 1:3
    a = wo_panel(f,[1.7 + (k-1)*5.85, 1.45, 5.3, 5.4],char(96+k),name{k});
    set(a,'XScale','log','XLim',[21 480],'YLim',[0 0.34],'XTick',N,'XTickLabel',{'25','50','100','200','400'},'XMinorTick','off','YTick',0:0.1:0.3);
    plot(a,[21 480],t.price(k,1)*[1 1],'--','Color',c.black,'LineWidth',1.6);
    for e = 1:3
        u = ~isnan(m(:,k,e))';
        if e < 3, plot(a,N(u),m(u,k,e),'-','Color',col{e},'LineWidth',2.2); end
        for q = find(u), plot(a,N(q)*move(e)*[1 1],m(q,k,e) + 1.96*d(q,k,e)*[-1 1],'-','Color',col{e},'LineWidth',1.4); end
        plot(a,N(u)*move(e),m(u,k,e),mark{e},'MarkerSize',7,'MarkerFaceColor',face{e},'MarkerEdgeColor',edge{e},'LineWidth',0.6 + (e == 3));
    end
    names = {'Number of runs','Price of sharing'};
    if k ~= 2, names{1} = ''; end
    if k > 1, set(a,'YTickLabel',{});  names{2} = ''; end
    wo_axes(a,names{1},names{2});
    if k == 3
        wo_keys(a,0.38,0.92,0.095,{'apparent',c.orange,'-','o',c.orange; 'true',c.black,'--','',''; ...
            'real',c.blue,'-','s',c.blue; 'cross-validated',c.green,'','d','w'});
    end
end
wo_print(f,fullfile(here,'figures'),'Figure_5');
