function wo_graphical_abstract()
% Graphical abstract, 26 cm wide and 10.4 cm high: figures/Graphical_abstract.png.
%   left     coastal aquifer with three users, their own loggers and the shared one (Fig. 4)
%   middle   price of sharing one logger against the number of runs (Fig. 5a)
%   right    errors with three shared loggers, chosen together or user by user (Section 5.3)
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
wide = 26;  high = 10.4;
f = wo_sheet(wide,high);
a = axes('Parent',f,'Units','centimeters','Position',[0 0 wide high],'XLim',[0 wide],'YLim',[0 high],'Visible','off');
hold(a,'on');
for x = [8.55 17.20], plot(a,[x x],[0.5 9.9],'-','Color',[0.8 0.8 0.8],'LineWidth',0.8); end
users(f,a,0.55,fullfile(here,'results'));
runs(f,a,9.00,fullfile(here,'results'));
same_cost(f,a,17.65,fullfile(here,'results'));
wo_print(f,fullfile(here,'figures'),'Graphical_abstract');
end

function users(f,a,x,folder)
c = wo_colors();  p = wo_setup();
s = jsondecode(fileread(fullfile(folder,'users_exact.json')));
heading(a,x,'Three users, one aquifer','Which well is best for all?');
b = axes('Parent',f,'Units','centimeters','Position',[x+0.05 3.20 7.10 5.31],'XLim',[-0.35 5],'YLim',[0 4],'XTick',[],'YTick',[]);
hold(b,'on');
patch([0 5 5 0],[0 0 4 4],[0.95 0.93 0.86],'Parent',b,'EdgeColor','none');
patch([-0.35 0 0 -0.35],[0 0 4 4],[0.70 0.83 0.93],'Parent',b,'EdgeColor','none');
plot(b,[0 0],[0 4],'-','Color',[0.04 0.22 0.52],'LineWidth',2);
wo_frame(b,p.field,p.dx,c.yellow);
wo_frame(b,p.wetland,p.dx,c.green);
plot(b,(p.wellx - 0.5)*p.dx/1000*ones(1,5),(p.welly - 0.5)*p.dx/1000,'v','MarkerSize',7,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.6);
col = {c.blue,c.yellow,c.green,c.black};
for i = 1:4
    k = s.record(i,1);
    u = [(mod(k-1,20)*2 + 1.5) (ceil(k/20)*2 - 0.5)]*p.dx/1000;
    if i < 4
        plot(b,u(1),u(2),'o','MarkerSize',12,'MarkerFaceColor',col{i},'MarkerEdgeColor','none');
        plot(b,u(1),u(2),'o','MarkerSize',5.5,'MarkerFaceColor','w','MarkerEdgeColor','none');
    else
        plot(b,u(1),u(2),'p','MarkerSize',15,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.8);
    end
end
words(b,-0.18,2.0,'sea','center',[0.04 0.22 0.52],11.5,90);
words(b,4.9,3.75,'hills','right',[0.32 0.32 0.32],11.5,0);
set(b,'Box','on','Layer','top','XColor',c.black,'YColor',c.black);
name = {'water supply','farmers','nature'};  at = [0.15 3.35 5.60];
for i = 1:3
    plot(a,x + at(i),2.62,'o','MarkerSize',11,'MarkerFaceColor',col{i},'MarkerEdgeColor','none');
    plot(a,x + at(i),2.62,'o','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','none');
    words(a,x + at(i) + 0.32,2.62,name{i},'left',c.black,12,0);
end
plot(a,x + 0.15,1.92,'p','MarkerSize',14,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.8);
words(a,x + 0.47,1.92,'best shared logger','left',c.black,12,0);
plot(a,x + 4.55,1.92,'v','MarkerSize',7,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.6);
words(a,x + 4.82,1.92,'pumping well','left',c.black,12,0);
dim = [0.32 0.32 0.32];
words(a,x,1.16,'Price of sharing: error with the shared plan','left',dim,11.5,0);
words(a,x,0.66,'minus the error with plans of their own.','left',dim,11.5,0);
end

function runs(f,a,x,folder)
c = wo_colors();
t = jsondecode(fileread(fullfile(folder,'users_exact.json')));
N = [25 50 100 200 400];  m = zeros(5,3);
for q = 1:5
    s = jsondecode(fileread(fullfile(folder,sprintf('first_%d.json',N(q)))));
    m(q,:) = s.price(1,:);
end
heading(a,x,'Few runs hide the cost','Simulated aquifer, one shared logger');
b = axes('Parent',f,'Units','centimeters','Position',[x+1.45 3.20 6.10 5.30]);  hold(b,'on');
set(b,'XScale','log','XLim',[21 480],'YLim',[0 0.34],'XTick',N,'XTickLabel',{'25','50','100','200','400'},'XMinorTick','off','YTick',0:0.1:0.3);
plot(b,[21 480],t.price(1,1)*[1 1],'--','Color',c.black,'LineWidth',1.6);
wo_stroke(b,N,m(:,1),2.6,c.orange);
wo_stroke(b,N,m(:,2),2.6,c.blue);
plot(b,N,m(:,1),'o','MarkerSize',8,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.6);
plot(b,N,m(:,2),'s','MarkerSize',8,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.6);
plot(b,N*1.07,m(:,3),'d','MarkerSize',8,'MarkerFaceColor','w','MarkerEdgeColor',c.green,'LineWidth',1.8);
style(b,'number of runs','price of sharing');
words(b,75,0.265,'real','left',c.blue,12.5,0);
words(b,75,0.303,'cross-validated','left',c.green,12.5,0);
words(b,75,0.058,'apparent','left',c.orange,12.5,0);
words(b,29,0.118,'true','left',c.black,12.5,0);
dim = [0.32 0.32 0.32];
words(a,x,1.16,'The program repeats the whole choice','left',dim,11.5,0);
words(a,x,0.66,'without each run to find the real price.','left',dim,11.5,0);
end

function same_cost(f,a,x,folder)
c = wo_colors();  N = [25 50 100 200 400];  m = zeros(5,2);  k = 3;
for q = 1:5
    s = jsondecode(fileread(fullfile(folder,sprintf('costs_%d.json',N(q)))));
    m(q,:) = [mean(s.together(k,:,2)) mean(s.combined(k,:,2))];
end
heading(a,x,'Same money, two networks','Three shared loggers for three users');
b = axes('Parent',f,'Units','centimeters','Position',[x+1.45 3.20 6.10 5.30]);  hold(b,'on');
set(b,'XScale','log','XLim',[21 480],'YLim',[0 0.34],'XTick',N,'XTickLabel',{'25','50','100','200','400'},'XMinorTick','off','YTick',0:0.1:0.3);
wo_stroke(b,N,m(:,1),2.6,c.purple);
wo_stroke(b,N,m(:,2),2.6,c.green);
plot(b,N,m(:,1),'^','MarkerSize',8.5,'MarkerFaceColor',c.purple,'MarkerEdgeColor','w','LineWidth',0.6);
plot(b,N,m(:,2),'v','MarkerSize',8.5,'MarkerFaceColor',c.green,'MarkerEdgeColor','w','LineWidth',0.6);
style(b,'number of runs','error in new years');
words(b,46,0.225,'chosen together','left',c.purple,12.5,0);
words(b,25,0.040,'chosen user by user','left',c.green,12.5,0);
dim = [0.32 0.32 0.32];
words(a,x,1.16,'The better network depends on the data.','left',dim,11.5,0);
words(a,x,0.66,'The program compares both kinds.','left',dim,11.5,0);
end

function style(b,x,y)
k = [0.15 0.15 0.15];
set(b,'TickDir','out','XColor',k,'YColor',k,'Color','w','TickLength',[0.012 0.012],'Box','off','Layer','top','FontSize',11.5);
xlabel(b,x,'FontSize',12.5,'Color',[0.1 0.1 0.1]);
ylabel(b,y,'FontSize',12.5,'Color',[0.1 0.1 0.1]);
end

function heading(a,x,name,below)
text(x,9.52,name,'Parent',a,'FontSize',15,'FontWeight','bold','VerticalAlignment','baseline');
words(a,x,9.00,below,'left',[0.32 0.32 0.32],11.5,0);
end

function words(a,x,y,s,align,colour,points,turn)
% Text centred at the height y, turned by an angle in degrees.
text(x,y,s,'Parent',a,'FontSize',points,'Color',colour,'HorizontalAlignment',align,'VerticalAlignment','middle','Rotation',turn);
end
