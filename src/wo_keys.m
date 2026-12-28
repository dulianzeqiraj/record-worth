function wo_keys(a,x,y,step,rows)
% Legend inside the axes a, written by hand: x, y of the first entry and the
% distance of the rows in normalized units. rows: {label, colour, line, marker, face}.
p = get(a,'Position');  w = 0.75/p(3);              % samples of 0.75 cm
for i = 1:size(rows,1)
    yy = y - (i-1)*step;
    b = axes_point(a,[x x+w; yy yy]);
    if ~isempty(rows{i,3})
        plot(a,b(1,:),b(2,:),'LineStyle',rows{i,3},'Color',rows{i,2},'LineWidth',1.8);
    end
    if ~isempty(rows{i,4})
        b = axes_point(a,[x+w/2; yy]);
        edge = 0.4 + (rows{i,4}=='d');                  % open diamonds have a strong edge
        plot(a,b(1),b(2),'LineStyle','none','Marker',rows{i,4},'MarkerSize',6,'LineWidth',edge, ...
            'Color',rows{i,2},'MarkerFaceColor',rows{i,5});
    end
    text(x+w+0.15/p(3),yy,rows{i,1},'Parent',a,'Units','normalized','VerticalAlignment','middle');
end
end

function b = axes_point(a,n)
% From normalized units to the units of the axes, linear or logarithmic.
b = n;  L = {get(a,'XLim'),get(a,'YLim')};  S = {get(a,'XScale'),get(a,'YScale')};
D = {get(a,'XDir'),get(a,'YDir')};
for k = 1:2
    v = n(k,:);
    if strcmp(D{k},'reverse'), v = 1 - v; end
    if strcmp(S{k},'log')
        b(k,:) = exp(log(L{k}(1)) + v*log(L{k}(2)/L{k}(1)));
    else
        b(k,:) = L{k}(1) + v*(L{k}(2) - L{k}(1));
    end
end
end
