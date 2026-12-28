% Figure 6. Coast: two networks that cost the same. Loggers chosen for all users
% together, or loggers that the users would choose alone; errors in new years (solid)
% and errors that the runs show (dotted), with 25, 100 and all 20,000 runs.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
f = wo_sheet(19,7.7);
name = {'25 runs','100 runs','20,000 runs'};  N = [25 100];
col = {c.orange,c.blue};  mark = {'o','s'};
for i = 1:3
    a = wo_panel(f,[1.7 + (i-1)*5.85, 1.45, 5.3, 5.4],char(96+i),name{i});
    set(a,'XLim',[2.6 6.4],'YLim',[0 0.42],'XTick',3:6,'YTick',0:0.1:0.4);
    if i < 3
        s = jsondecode(fileread(fullfile(here,'results',sprintf('costs_%d.json',N(i)))));
        y = {squeeze(mean(s.together,2)), squeeze(mean(s.combined,2))};  D = s.draws;
        e = {std(s.together(:,:,2),0,2)/sqrt(D), std(s.combined(:,:,2),0,2)/sqrt(D)};
    else
        s = jsondecode(fileread(fullfile(here,'results','costs_exact.json')));
        y = {s.together(:)*[1 1], s.combined(:)*[1 1]};  e = {zeros(6,1), zeros(6,1)};
    end
    for j = 1:2
        if i < 3, plot(a,3:6,y{j}(3:6,1),':','Color',col{j},'LineWidth',2.2); end
        plot(a,3:6,y{j}(3:6,2),'-','Color',col{j},'LineWidth',2.2);
        for k = 3:6, plot(a,[k k],y{j}(k,2) + 1.96*e{j}(k)*[-1 1],'-','Color',col{j},'LineWidth',1.4); end
        plot(a,3:6,y{j}(3:6,2),mark{j},'MarkerSize',7,'MarkerFaceColor',col{j},'MarkerEdgeColor','w','LineWidth',0.6);
    end
    names = {'Number of loggers','Mean square error'};
    if i ~= 2, names{1} = ''; end
    if i > 1, set(a,'YTickLabel',{});  names{2} = ''; end
    wo_axes(a,names{1},names{2});
    if i == 3
        wo_keys(a,0.10,0.92,0.095,{'smallest sum, new years',c.orange,'-','o',c.orange; 'combined, new years',c.blue,'-','s',c.blue; ...
            'smallest sum, apparent',c.orange,':','',''; 'combined, apparent',c.blue,':','',''});
    end
end
wo_print(f,fullfile(here,'figures'),'Figure_6');
