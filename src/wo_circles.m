function district = wo_circles(x,y,radius,least)
% Districts of wells that do not overlap. The first one is the circle with most
% wells, centred at a well; the next one is chosen among the wells that are left,
% until no circle has at least so many wells.  x, y, radius in the same unit.
% district: number of the district of every well, or 0.
near = (x(:) - x(:)').^2 + (y(:) - y(:)').^2 <= radius^2;
district = zeros(numel(x),1);  free = true(numel(x),1);  k = 0;
while true
    n = near*free.*free;
    [most,i] = max(n);
    if most < least, break, end
    k = k + 1;
    district(near(:,i) & free) = k;
    free(near(:,i)) = false;
end
end
