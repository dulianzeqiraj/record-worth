function b = wo_colourbar(f,pos,lim,map,ticks,name)
% Colour bar drawn as axes of its own at pos = [x y width height] in cm, with the
% name of the quantity above it. A bar wider than high lies flat, ticks below.
b = axes('Parent',f,'Units','centimeters','Position',pos);
n = size(map,1);  k = [0.15 0.15 0.15];
v = lim(1) + ((1:n) - 0.5)*(lim(2) - lim(1))/n;
if pos(3) > pos(4)
    imagesc(v,[0 1],1:n,'Parent',b);
    set(b,'XLim',lim,'YLim',[0 1],'YTick',[],'XTick',ticks,'TickLength',[0.03 0.03]);
else
    imagesc([0 1],v,(1:n)','Parent',b);
    set(b,'XLim',[0 1],'YLim',lim,'XTick',[],'YTick',ticks,'YAxisLocation','right','TickLength',[0.02 0.02]);
end
colormap(b,map);
set(b,'YDir','normal','TickDir','out','FontSize',9,'Box','on','XColor',k,'YColor',k);
if nargin > 5
    up = 0.30;  if pos(3) > pos(4), up = 0.15; end
    text(0,1 + up/pos(4),name,'Parent',b,'Units','normalized','FontSize',9.5, ...
        'HorizontalAlignment','left','VerticalAlignment','baseline');
end
end
