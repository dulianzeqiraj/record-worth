% Figure 7. Districts of the test with measured levels in Germany and in France, with
% one example of three users far from each other.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
name = {'Germany','France'};  file = {'germany','france'};
win = {[3905 4815; 2670 3560],[3185 4215; 2137 3144]};
f = wo_sheet(19,10.2);
high = 8.7;  wide = 8.9;  t = linspace(0,2*pi,73);
for i = 1:2
    s = jsondecode(fileread(fullfile(here,'results',['districts_' file{i} '.json'])));
    a = wo_panel(f,[0.4 + (i-1)*9.2, 0.5, wide, high],char(96+i), ...
        sprintf('%s: %d districts, %d wells',name{i},numel(s.x),sum(s.size)));
    set(a,'XLim',win{i}(1,:),'YLim',win{i}(2,:),'XTick',[],'YTick',[]);
    outline = fullfile(here,'data',[file{i} '_outline.csv']);
    wo_land(a,outline,'land');
    wo_land(a,outline,'lines');
    far = wo_triples(s.x',s.y',150,wo_uniform(numel(s.x),1,20270406));
    [~,j] = max(abs((s.x(far(:,2)) - s.x(far(:,1))).*(s.y(far(:,3)) - s.y(far(:,1))) - ...
        (s.x(far(:,3)) - s.x(far(:,1))).*(s.y(far(:,2)) - s.y(far(:,1)))));
    p = far(j,[1 2 3 1]);
    plot(a,s.x(p),s.y(p),'-','Color',c.orange,'LineWidth',2);
    for k = 1:numel(s.x)
        shade = c.blue;
        if any(far(j,:) == k), shade = c.orange; end
        patch(s.x(k) + 26*cos(t),s.y(k) + 26*sin(t),0.45*shade + 0.55,'Parent',a,'EdgeColor',shade,'LineWidth',1.3);
        text(s.x(k),s.y(k),sprintf('%d',s.size(k)),'Parent',a,'FontSize',7,'HorizontalAlignment','center','VerticalAlignment','middle');
    end
    q = win{i}(:,1) + [0.72 - 0.67*(i == 2); 0.045].*diff(win{i},1,2);
    plot(a,q(1) + [0 200],q(2)*[1 1],'-','Color',c.black,'LineWidth',2);
    text(q(1) + 100,q(2) + 26,'200 km','Parent',a,'HorizontalAlignment','center','VerticalAlignment','middle');
    set(a,'Box','on','Layer','top','XColor',c.black,'YColor',c.black);
end
wo_print(f,fullfile(here,'figures'),'Figure_7');
