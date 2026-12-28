% Figure 10. Hessian Ried: error against the number of wells for the plans of the
% users and for three kinds of shared networks, (a) from cross-validation, (b) from
% yearly forecasts with plans made from the years before.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
s = jsondecode(fileread(fullfile(here,'results','ried.json')));
p = jsondecode(fileread(fullfile(here,'cases','ried','plan','plan.json')));
y = {[p.own(:) p.total], [mean(s.own_all,1)' squeeze(mean(s.shared_all,1))]};
none = [p.none mean(s.none)];
name = {'Cross-validation, 1992 to 2021','Yearly forecasts, 2007 to 2022'};
col = {c.purple,c.orange,c.yellow,c.blue};  mark = {'s','o','^','d'};
f = wo_sheet(19,8.2);
for i = 1:2
    a = wo_panel(f,[1.7 + (i-1)*9.2, 1.45, 7.7, 5.9],char(96+i),name{i});
    set(a,'XLim',[0.6 6.4],'YLim',[0.4 1.3],'XTick',1:6,'YTick',0.4:0.2:1.2);
    plot(a,[0.6 6.4],none(i)*[1 1],'--','Color',c.black,'LineWidth',1.6);
    for j = [3 4 2 1]
        plot(a,1:6,y{i}(:,j),'-','Color',col{j},'LineWidth',2);
        plot(a,1:6,y{i}(:,j),mark{j},'MarkerSize',7.5,'MarkerFaceColor',col{j},'MarkerEdgeColor','w','LineWidth',0.6);
    end
    names = {'Number of wells read','Mean square error'};
    if i > 1, set(a,'YTickLabel',{});  names{2} = ''; end
    wo_axes(a,names{1},names{2});
    if i == 2
        wo_keys(a,0.05,0.95,0.075,{'no well',c.black,'--','',''; 'plans of their own',c.purple,'-','s',c.purple; ...
            'smallest sum',c.orange,'-','o',c.orange});
        wo_keys(a,0.56,0.95,0.075,{'user served worst',c.yellow,'-','^',c.yellow; 'combined',c.blue,'-','d',c.blue});
    end
end
wo_print(f,fullfile(here,'figures'),'Figure_10');
