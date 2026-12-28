% Figure 1. Price of sharing with two plans: what the runs show, what is true and what
% is paid in fact, against the difference between the plans.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
s = jsondecode(fileread(fullfile(here,'results','theory.json')));
direction = {[1 1 1],[1 -1],[1 1 -1]};
name = {'Three users agree','Two users disagree','Two of three agree'};
f = wo_sheet(19,7.7);
d = linspace(0,3,121);
for i = 1:3
    v = direction{i};  U = numel(v);  C = s.correlated*ones(U) + (1 - s.correlated)*eye(U);
    y = zeros(3,numel(d));
    for j = 1:numel(d), [y(1,j),y(2,j),y(3,j)] = wo_two_plans(d(j)*v,C,ones(1,U)/U); end
    a = wo_panel(f,[1.7 + (i-1)*5.85, 1.45, 5.3, 5.4],char(96+i),name{i});
    set(a,'XLim',[0 3],'YLim',[-0.12 1.0],'XTick',0:3,'YTick',0:0.2:1);
    plot(a,[0 3],[0 0],'-','Color',[0.7 0.7 0.7],'LineWidth',0.8);
    k = y(2,:) <= 1;  plot(a,d(k),y(2,k),'--','Color',c.black,'LineWidth',1.6);
    k = y(3,:) <= 1;  plot(a,d(k),y(3,k),'-','Color',c.blue,'LineWidth',2.2);
    k = y(1,:) <= 1;  plot(a,d(k),y(1,k),'-','Color',c.orange,'LineWidth',2.2);
    k = s.simulated(i,:) <= 1;
    plot(a,s.difference(k),s.simulated(i,k),'o','MarkerSize',5.5,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.5);
    k = s.met_simulated(i,:) <= 1;
    plot(a,s.difference(k),s.met_simulated(i,k),'s','MarkerSize',5.5,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.5);
    names = {'Difference between the plans','Price of sharing'};
    if i ~= 2, names{1} = ''; end
    if i > 1, set(a,'YTickLabel',{});  names{2} = ''; end
    wo_axes(a,names{1},names{2});
    if i == 1
        wo_keys(a,0.30,0.92,0.095,{'apparent',c.orange,'-','o',c.orange; 'true',c.black,'--','',''; 'real',c.blue,'-','s',c.blue});
    end
end
wo_print(f,fullfile(here,'figures'),'Figure_1');
