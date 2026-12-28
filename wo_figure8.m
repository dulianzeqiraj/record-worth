% Figure 8. What the users of a district lose by sharing one well, in Germany and in
% France, for users who are neighbours and for users who live far from each other.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
name = {'Germany','France'};  file = {'germany','france'};  arm = {'users of one district','users far apart'};
col = {c.orange,c.blue,c.green};  mark = {'o','s','d'};  face = {c.orange,c.blue,'w'};  edge = {'w','w',c.green};
f = wo_sheet(19,12.6);
for i = 1:2
    s = jsondecode(fileread(fullfile(here,'results',['districts_' file{i} '.json'])));
    for j = 1:2
        a = wo_panel(f,[1.8 + (j-1)*8.7, 7.4 - (i-1)*6.0, 8.1, 4.4],char(96 + 2*(i-1) + j),[name{i} ', ' arm{j}]);
        set(a,'XLim',[0.5 3.5],'YLim',[-0.05 0.23],'XTick',1:3,'XTickLabel',{'12','16','20'},'YTick',0:0.1:0.2);
        plot(a,[0.5 3.5],[0 0],'-','Color',[0.55 0.55 0.55],'LineWidth',1);
        for q = 1:3
            m = squeeze(s.result(q).arm(j).middle(1,1,1:3,3:5));
            for e = 1:3
                x = q + (e-2)*0.17;
                plot(a,[x x],m(e,2:3),'-','Color',col{e},'LineWidth',2.4);
                plot(a,x,m(e,1),mark{e},'MarkerSize',5.5,'MarkerFaceColor',face{e},'MarkerEdgeColor',edge{e},'LineWidth',0.6 + (e == 3));
            end
        end
        names = {'Years used for the plan','Price of sharing'};
        if i == 1, set(a,'XTickLabel',{});  names{1} = ''; end
        if j == 2, set(a,'YTickLabel',{});  names{2} = ''; end
        wo_axes(a,names{1},names{2});
        if i == 1 && j == 1
            wo_keys(a,0.04,0.93,0.115,{'apparent',c.orange,'-','o',c.orange; 'real',c.blue,'-','s',c.blue; ...
                'cross-validated',c.green,'-','d','w'});
        end
    end
end
wo_print(f,fullfile(here,'figures'),'Figure_8');
