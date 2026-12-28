function wo_axes(a,x,y)
% Style of finished axes and the names of both axes.
k = [0.15 0.15 0.15];
set(a,'TickDir','out','XColor',k,'YColor',k,'Color','w','TickLength',[0.012 0.012],'Box','off','Layer','top');
xlabel(a,x,'FontSize',10,'Color',[0.1 0.1 0.1]);
ylabel(a,y,'FontSize',10,'Color',[0.1 0.1 0.1]);
end
