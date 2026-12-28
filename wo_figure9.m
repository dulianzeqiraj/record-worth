% Figure 9. Hessian Ried: wells of the four users, best plan of each user alone, and
% the network that the program advises for all.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
s = jsondecode(fileread(fullfile(here,'results','ried.json')));
p = jsondecode(fileread(fullfile(here,'cases','ried','plan','plan.json')));
t = wo_table(fullfile(here,'cases','ried','plan','records.csv'));
plan = wo_column(t,'plan');  step = str2double(wo_column(t,'step'));
x = str2double(wo_column(t,'x'))/1000;  y = str2double(wo_column(t,'y'))/1000;
col = {c.blue,c.purple,c.yellow,c.green};  mark = {'v','s','^','o'};
label = {'water supply','towns','farmers','forest'};
f = wo_sheet(19,13.0);
name = {'Goals of the four users','Plans of their own','Advised network'};
win = [4197 4228.4; 2935 2995];
high = 11.3;  wide = high*diff(win(1,:))/diff(win(2,:));
for i = 1:3
    a = wo_panel(f,[0.35 + (i-1)*(wide + 0.25), 1.0, wide, high],char(96+i),name{i});
    set(a,'XLim',win(1,:),'YLim',win(2,:),'XTick',[],'YTick',[]);
    set(a,'Color',[1 0.995 0.975]);
    wo_land(a,fullfile(here,'data','ried_rivers.csv'),'lines');
    if i == 1
        for u = [2 3 4 1]
            k = s.goal_place(s.goal_user == u);
            plot(a,s.x(k),s.y(k),mark{u},'MarkerSize',5 + (u == 1),'MarkerFaceColor',col{u},'MarkerEdgeColor','w','LineWidth',0.4);
        end
    else
        plot(a,s.x(s.record_place),s.y(s.record_place),'.','MarkerSize',6,'Color',[0.6 0.6 0.6]);
        if i == 2
            for u = [2 3 4 1]
                k = strcmp(plan,[s.user{u} ' alone']) & step <= p.own_step(u);
                plot(a,x(k),y(k),mark{u},'MarkerSize',9,'MarkerFaceColor',col{u},'MarkerEdgeColor','w','LineWidth',0.6);
            end
        else
            for k = find(strcmp(plan,p.plan{numel(s.user) + p.rule}) & step <= p.step)'
                plot(a,x(k),y(k),'o','MarkerSize',13,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.8);
                text(x(k),y(k),sprintf('%d',step(k)),'Parent',a,'Color','w','FontWeight','bold','FontSize',8.5, ...
                    'HorizontalAlignment','center','VerticalAlignment','middle');
            end
        end
    end
    if i == 1
        text(4199.5,2966,'Rhine','Parent',a,'Color',[0.1 0.35 0.6],'FontAngle','italic');
        text(4212,2992.8,'Main','Parent',a,'Color',[0.1 0.35 0.6],'FontAngle','italic');
    end
    if i == 3
        plot(a,[4217 4227],[2937.5 2937.5],'-','Color',c.black,'LineWidth',2);
        text(4222,2939.6,'10 km','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
    end
    set(a,'Box','on','Layer','top','XColor',c.black,'YColor',c.black);
end
b = axes('Parent',f,'Units','centimeters','Position',[0.35 0.2 18.3 0.6],'XLim',[0 18.3],'YLim',[0 1],'Visible','off');
hold(b,'on');
for u = 1:4
    plot(b,0.2 + 3.3*(u-1),0.5,mark{u},'MarkerSize',8,'MarkerFaceColor',col{u},'MarkerEdgeColor','w','LineWidth',0.4);
    text(0.5 + 3.3*(u-1),0.5,label{u},'Parent',b,'VerticalAlignment','middle');
end
plot(b,13.2,0.5,'.','MarkerSize',8,'Color',[0.6 0.6 0.6]);
text(13.5,0.5,'wells that can be read','Parent',b,'VerticalAlignment','middle');
wo_print(f,fullfile(here,'figures'),'Figure_9');
