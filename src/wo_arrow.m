function wo_arrow(a,x,y,colour)
% Line through the points x, y (cm) with an arrow head at its end.
if nargin < 4, colour = [0.25 0.25 0.25]; end
d = [x(end) - x(end-1), y(end) - y(end-1)];  d = d/sqrt(sum(d.^2));
tip = [x(end) y(end)];  back = tip - 0.26*d;  side = 0.10*[-d(2) d(1)];
plot(a,[x(1:end-1) back(1)],[y(1:end-1) back(2)],'-','Color',colour,'LineWidth',1.3);
patch([tip(1) back(1)+side(1) back(1)-side(1)],[tip(2) back(2)+side(2) back(2)-side(2)],colour,'Parent',a,'EdgeColor',colour,'LineWidth',0.4);
end
