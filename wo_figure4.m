% Figure 4. Share of the error that a logger in each of 320 cells removes, for each
% user of the coastal aquifer and in the mean of the three.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
p = wo_setup();  c = wo_colors();
s = jsondecode(fileread(fullfile(here,'results','users_exact.json')));
v = 1 - [s.map, mean(s.map,2)];
name = {'Water supply','Farmers','Nature','Mean of the three users'};
f = wo_sheet(19,14.4);
high = 5.5;  wide = high*5.35/4;
lim = [0.4 1];  map = wo_shades('water',12);  dark = [0.04 0.22 0.52];
x = ((1:20)*2 - 0.5)*p.dx/1000;  y = ((1:16)*2 - 0.5)*p.dx/1000;
place = @(k) [x(mod(k-1,20)+1) y(ceil(k/20))];
for i = 1:4
    a = wo_panel(f,[1.5 + (1-mod(i,2))*8.1, 7.9 - 6.6*(i > 2), wide, high],char(96+i),name{i});
    imagesc(x - 0.0625,y - 0.0625,reshape(v(:,i),20,16)','Parent',a);
    colormap(a,map);
    patch([-0.35 0 0 -0.35],[0 0 4 4],[0.80 0.89 0.95],'Parent',a,'EdgeColor','none');
    plot(a,[0 0],[0 4],'-','Color',dark,'LineWidth',2);
    if i ~= 2 && i ~= 3
        plot(a,(p.wellx - 0.5)*p.dx/1000*ones(1,5),(p.welly - 0.5)*p.dx/1000,'v', ...
            'MarkerSize',6.5,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w','LineWidth',0.6);
    end
    if i == 2 || i == 4, wo_frame(a,p.field,p.dx,c.orange); end
    if i == 3 || i == 4, wo_frame(a,p.wetland,p.dx,c.orange); end
    q = place(s.record(i,1));
    plot(a,q(1),q(2),'o','MarkerSize',10,'MarkerEdgeColor',c.yellow,'LineWidth',2.2);
    set(a,'YDir','normal','CLim',lim,'XLim',[-0.35 5],'YLim',[0 4],'XTick',0:5,'YTick',0:4);
    names = {'Distance from the sea (km)','Along the shore (km)'};
    if i < 3, set(a,'XTickLabel',{});  names{1} = ''; end
    if mod(i,2)==0, set(a,'YTickLabel',{});  names{2} = ''; end
    wo_axes(a,names{1},names{2});  set(a,'Box','on');
    text(4.9,0.28,sprintf('%.2f',v(s.record(i,1),i)),'Parent',a,'HorizontalAlignment','right','VerticalAlignment','middle', ...
        'FontWeight','bold','FontSize',11,'BackgroundColor','w','Margin',2);
end
wo_colourbar(f,[17.3 1.3 0.35 12.1],lim,map,0.4:0.1:1,'worth');
wo_print(f,fullfile(here,'figures'),'Figure_4');
