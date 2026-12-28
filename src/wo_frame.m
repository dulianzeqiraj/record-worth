function wo_frame(a,cells,dx,colour)
% Frame around the cells {first index, second index} of the aquifer, in km.
x = ([cells{1}(1)-1 cells{1}(end)])*dx/1000;  y = ([cells{2}(1)-1 cells{2}(end)])*dx/1000;
plot(a,x([1 2 2 1 1]),y([1 1 2 2 1]),'-','Color',colour,'LineWidth',2);
end
