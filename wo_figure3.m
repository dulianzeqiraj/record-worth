% Figure 3. One user. (a) Worth of a logger at the coast against the number of runs, lines: Eq. (7).
% (b) Worth of the levels before 1 April for the autumn level at 2807 German wells,
% weights from 100 other wells, against the length of the record.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
c = wo_colors();
f = wo_sheet(19,8.2);
s = jsondecode(fileread(fullfile(here,'results','aquifer_logger.json')));
a = wo_panel(f,[1.6 1.45 7.6 5.9],'a','Simulated coastal aquifer');
set(a,'XScale','log','XLim',[40 480],'XTick',[50 100 200 400],'XTickLabel',{'50','100','200','400'},'XMinorTick','off', ...
    'YLim',[0.55 1],'YTick',0.6:0.1:1);
plot(a,[40 480],s.exact*[1 1],'--','Color',c.black,'LineWidth',1.6);
n = exp(linspace(log(40),log(480),200));  N = s.members(1);          % Eq. (7): both terms from their values for one size
t = (s.first(1,1) - s.exact)*(N - 1);  v = ((1 - s.first(1,2))*(1 + 1/N) - (1 - s.exact) - t/(N - 1))*N;
y = [s.exact + t./(n - 1); 1 - (1 - s.exact + t./(n - 1) + v./n)./(1 + 1./n)];
col = {c.orange,c.blue};
for j = 1:2, plot(a,n,y(j,:),'-','Color',col{j},'LineWidth',2.2); end
m = s.members;  shift = [1 1 0 1.08];  col = {c.orange,c.blue,'',c.green};
for k = 1:numel(m)
    for j = [1 2 4]
        v = s.worth(k,j) + s.spread(k,j)*[-1 1];
        plot(a,m(k)*shift(j)*[1 1],max(v,0.55),'-','Color',col{j},'LineWidth',1.4);
    end
end
plot(a,m,s.worth(:,1),'o','MarkerSize',7.5,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.6);
plot(a,m,s.worth(:,2),'s','MarkerSize',7.5,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w','LineWidth',0.6);
plot(a,m*shift(4),s.worth(:,4),'d','MarkerSize',7,'MarkerFaceColor','w','MarkerEdgeColor',c.green,'LineWidth',1.6);
wo_axes(a,'Number of runs','Worth of the record');
wo_keys(a,0.46,0.38,0.095,{'apparent',c.orange,'-','o',c.orange; 'attainable',c.black,'--','',''; ...
    'real',c.blue,'-','s',c.blue; 'cross-validated',c.green,'','d','w'});
s = jsondecode(fileread(fullfile(here,'results','field_records_2.json')));
t = jsondecode(fileread(fullfile(here,'results','further_spread.json')));
a = wo_panel(f,[11.0 1.45 7.6 5.9],'b','2807 German wells');
set(a,'XLim',[0.6 5.4],'YLim',[-0.2 0.85],'XTick',1:5,'XTickLabel',{'1','4','13','26','52'},'YTick',-0.2:0.2:0.8);
plot(a,[0.6 5.4],[0 0],'-','Color',[0.7 0.7 0.7],'LineWidth',0.8);
plot(a,1:5,t.worth(1:5,2),'--','Color',c.black,'LineWidth',1.6);
plot(a,1:5,s.worth(1:5,1),'-o','Color',c.orange,'LineWidth',2.2,'MarkerSize',7.5,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w');
plot(a,1:5,s.chosen(1:5,1),'-^','Color',c.purple,'LineWidth',2.2,'MarkerSize',7.5,'MarkerFaceColor',c.purple,'MarkerEdgeColor','w');
plot(a,1:5,s.worth(1:5,2),'-s','Color',c.blue,'LineWidth',2.2,'MarkerSize',7.5,'MarkerFaceColor',c.blue,'MarkerEdgeColor','w');
plot(a,(1:5) + 0.12,s.worth(1:5,4),'d','MarkerSize',7,'MarkerFaceColor','w','MarkerEdgeColor',c.green,'LineWidth',1.6);
wo_axes(a,'Weekly levels in the record','');
wo_keys(a,0.05,0.12,0.095,{'real, noise factor',c.purple,'-','^',c.purple});
wo_print(f,fullfile(here,'figures'),'Figure_3');
